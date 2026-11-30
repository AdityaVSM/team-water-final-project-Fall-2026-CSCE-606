require "rails_helper"

RSpec.describe "Inventory in-app notifications", type: :request do
  let!(:owner) do
    User.create!(
      name: "Inventory Owner",
      email: "inventory-http-owner@example.com",
      password: "password123"
    )
  end

  let!(:roommate) do
    User.create!(
      name: "Inventory Roommate",
      email: "inventory-http-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(
      name: "Inventory Test Home",
      creator: owner
    )
  end

  before do
    HouseholdMembership.create!(
      user: owner,
      household: household,
      role: "admin"
    )

    HouseholdMembership.create!(
      user: roommate,
      household: household,
      role: "member"
    )

    post login_path, params: {
      email: owner.email,
      password: "password123"
    }
  end

  def create_item(quantity: 5, threshold: 2)
    InventoryItem.create!(
      household: household,
      room: "kitchen",
      name: "Dish soap",
      quantity: quantity,
      low_stock_threshold: threshold
    )
  end

  def low_stock_notifications
    roommate.notifications.where(kind: "low_inventory")
  end

  it "notifies a roommate when a new item is already low" do
    expect {
      post household_inventory_items_path(household), params: {
        inventory_item: {
          name: "Paper towels",
          room: "kitchen",
          quantity: 1,
          low_stock_threshold: 2
        }
      }
    }.to change { low_stock_notifications.count }.by(1)

    expect(response).to have_http_status(:redirect)
    expect(low_stock_notifications.last.message).to include("Paper towels")
  end

  it "notifies when an item is updated below its threshold" do
    item = create_item

    expect {
      patch household_inventory_item_path(household, item), params: {
        inventory_item: {
          quantity: 2,
          low_stock_threshold: 2
        }
      }
    }.to change { low_stock_notifications.count }.by(1)

    expect(response).to have_http_status(:redirect)
  end

  it "notifies when decreasing quantity causes low stock" do
    item = create_item(quantity: 3)

    expect {
      patch adjust_household_inventory_item_path(household, item),
            params: { delta: "-1" }
    }.to change { low_stock_notifications.count }.by(1)

    expect(item.reload.quantity).to eq(2)
  end

  it "does not send duplicate alerts while stock stays low" do
    item = create_item(quantity: 3)

    patch adjust_household_inventory_item_path(household, item),
          params: { delta: "-1" }

    expect {
      patch adjust_household_inventory_item_path(household, item),
            params: { delta: "-1" }
    }.not_to change { low_stock_notifications.count }

    expect(item.reload.quantity).to eq(1)
  end

  it "sends a new alert after restocking and becoming low again" do
    item = create_item(quantity: 3)

    patch adjust_household_inventory_item_path(household, item),
          params: { delta: "-1" }

    patch household_inventory_item_path(household, item), params: {
      inventory_item: { quantity: 5 }
    }

    expect {
      patch household_inventory_item_path(household, item), params: {
        inventory_item: { quantity: 2 }
      }
    }.to change { low_stock_notifications.count }.by(1)

    expect(low_stock_notifications.count).to eq(2)
  end
end
