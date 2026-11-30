require "rails_helper"

RSpec.describe "In-app low inventory notifications" do
  let!(:owner) do
    User.create!(
      name: "Inventory Owner",
      email: "low-stock-owner@example.com",
      password: "password123"
    )
  end

  let!(:roommate) do
    User.create!(
      name: "Inventory Roommate",
      email: "low-stock-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Shared Home", creator: owner)
  end

  let!(:item) do
    InventoryItem.create!(
      household: household,
      room: "kitchen",
      name: "Dish soap",
      quantity: 2,
      low_stock_threshold: 2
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
  end

  it "notifies roommates when stock becomes low" do
    expect {
      InAppNotificationDispatcher.low_inventory(
        item: item,
        actor: owner,
        previously_low: false
      )
    }.to change(Notification, :count).by(1)

    notification = roommate.notifications.last
    expect(notification.kind).to eq("low_inventory")
    expect(notification.message).to include("Dish soap")
    expect(notification.read_at).to be_nil
  end

  it "does not notify when stock was already low" do
    expect {
      InAppNotificationDispatcher.low_inventory(
        item: item,
        actor: owner,
        previously_low: true
      )
    }.not_to change(Notification, :count)
  end

  it "does not notify when stock is sufficient" do
    item.update!(quantity: 5)

    expect {
      InAppNotificationDispatcher.low_inventory(
        item: item,
        actor: owner,
        previously_low: false
      )
    }.not_to change(Notification, :count)
  end

  it "does not notify the person making the change" do
    InAppNotificationDispatcher.low_inventory(
      item: item,
      actor: owner,
      previously_low: false
    )

    expect(owner.notifications).to be_empty
    expect(roommate.notifications.count).to eq(1)
  end
end
