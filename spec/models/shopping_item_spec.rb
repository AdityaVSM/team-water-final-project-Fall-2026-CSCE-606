require "rails_helper"

RSpec.describe ShoppingItem, type: :model do
  let(:alice) { User.create!(name: "Alice", email: "alice@example.com", password: "password123") }
  let(:bob) { User.create!(name: "Bob", email: "bob@example.com", password: "password123") }
  let(:household) { Household.create!(name: "Stock House", creator: alice) }
  let(:soap) { household.inventory_items.create!(room: "kitchen", name: "Dish soap", quantity: 1) }

  def build_item(**attrs)
    household.shopping_items.new({ name: "Milk", quantity: 2, added_by: alice }.merge(attrs))
  end

  describe "validations" do
    it "is valid with a name, quantity, and the default priority and category" do
      item = build_item
      expect(item).to be_valid
      expect([ item.priority, item.category ]).to eq([ "normal", "Groceries" ])
    end

    it "requires a name and a quantity from 1 to the maximum" do
      expect(build_item(name: " ")).not_to be_valid
      expect(build_item(quantity: 0)).not_to be_valid
      expect(build_item(quantity: InventoryItem::MAX_QUANTITY + 1)).not_to be_valid
    end

    it "rejects unknown priorities and categories" do
      expect(build_item(priority: "urgent")).not_to be_valid
      expect(build_item(category: "Toys")).not_to be_valid
    end

    it "allows an item on the list only once until it is bought" do
      first = build_item.tap(&:save!)
      duplicate = build_item(name: "MILK")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to include("is already on the shopping list")

      first.purchase!(bob)
      expect(build_item(name: "milk")).to be_valid
    end

    it "allows the same name twice when each restocks a different inventory item" do
      bedroom_towels = household.inventory_items.create!(room: "bedroom", name: "Towels", quantity: 0)
      bathroom_towels = household.inventory_items.create!(room: "bathroom", name: "Towels", quantity: 0)
      build_item(name: "Towels", inventory_item: bedroom_towels).save!

      expect(build_item(name: "Towels", inventory_item: bathroom_towels)).to be_valid
      expect(build_item(name: "towels", inventory_item: bedroom_towels)).not_to be_valid
    end

    it "keeps list entries when their inventory items are removed, even with the same name" do
      bedroom_towels = household.inventory_items.create!(room: "bedroom", name: "Towels", quantity: 0)
      bathroom_towels = household.inventory_items.create!(room: "bathroom", name: "Towels", quantity: 0)
      build_item(name: "Towels").save!
      build_item(name: "Towels", inventory_item: bedroom_towels).save!
      build_item(name: "Towels", inventory_item: bathroom_towels).save!

      expect { [ bedroom_towels, bathroom_towels ].each(&:destroy!) }.not_to raise_error
      expect(household.shopping_items.to_buy.pluck(:name, :inventory_item_id)).to all(eq([ "Towels", nil ]))
    end

    it "only links inventory items from the same household" do
      other = Household.create!(name: "Other House", creator: alice)
      other_soap = other.inventory_items.create!(room: "kitchen", name: "Dish soap", quantity: 1)

      expect(build_item(inventory_item: soap)).to be_valid
      expect(build_item(inventory_item: other_soap)).not_to be_valid
    end
  end

  describe "#purchase!" do
    it "records who bought it and restocks the linked inventory item" do
      item = build_item(name: "Dish soap", quantity: 3, inventory_item: soap).tap(&:save!)

      item.purchase!(bob)

      expect(item.reload.purchased_by).to eq(bob)
      expect(item.purchased_at).to be_present
      expect(soap.reload.quantity).to eq(4)
    end

    it "does not change inventory for an unlinked item" do
      build_item.tap(&:save!).purchase!(bob)
      expect(soap.reload.quantity).to eq(1)
    end

    it "records and restocks the amount actually bought" do
      item = build_item(name: "Dish soap", quantity: 3, inventory_item: soap).tap(&:save!)

      expect(item.purchase!(bob, "5")).to be true
      expect(item.reload.quantity).to eq(5)
      expect(soap.reload.quantity).to eq(6)
    end

    it "does nothing when a roommate already bought it" do
      item = build_item(name: "Dish soap", quantity: 3, inventory_item: soap).tap(&:save!)
      stale_copy = ShoppingItem.find(item.id)
      item.purchase!(alice)

      expect(stale_copy.purchase!(bob)).to be false
      expect(stale_copy.purchased_by).to eq(alice)
      expect(soap.reload.quantity).to eq(4)
    end

    it "rejects an invalid bought amount without restocking" do
      item = build_item(name: "Dish soap", inventory_item: soap).tap(&:save!)

      expect { item.purchase!(bob, 0) }.to raise_error(ActiveRecord::RecordInvalid)
      expect(item.reload.purchased_at).to be_nil
      expect(soap.reload.quantity).to eq(1)
    end
  end

  describe "linking a typed item to inventory" do
    it "links the only inventory item with the same name" do
      soap
      expect(build_item(name: "dish SOAP").tap(&:save!).inventory_item).to eq(soap)
    end

    it "stays unlinked when no item or several items share the name" do
      household.inventory_items.create!(room: "bedroom", name: "Towels", quantity: 1)
      household.inventory_items.create!(room: "bathroom", name: "Towels", quantity: 1)

      expect(build_item(name: "Towels").tap(&:save!).inventory_item).to be_nil
      expect(build_item(name: "Milk").tap(&:save!).inventory_item).to be_nil
    end
  end

  it "lists items to buy by priority and keeps bought items as history" do
    low = build_item(name: "Napkins", priority: "low").tap(&:save!)
    high = build_item(name: "Bread", priority: "high").tap(&:save!)
    bought = build_item(name: "Eggs").tap(&:save!).tap { _1.purchase!(alice) }

    expect(household.shopping_items.to_buy).to eq([ high, low ])
    expect(household.shopping_items.purchased).to eq([ bought ])
  end
end
