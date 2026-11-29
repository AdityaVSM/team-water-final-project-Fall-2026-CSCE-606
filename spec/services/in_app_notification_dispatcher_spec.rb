require "rails_helper"

RSpec.describe InAppNotificationDispatcher do
  let!(:creator) do
    User.create!(
      name: "Creator",
      email: "inapp-creator@example.com",
      password: "password123"
    )
  end

  let!(:roommate) do
    User.create!(
      name: "Roommate",
      email: "inapp-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Shared Home", creator: creator)
  end

  let!(:chore) do
    Chore.create!(
      household: household,
      creator: creator,
      title: "Clean the Kitchen",
      frequency: "NONE",
      category: "Cleaning"
    )
  end

  before do
    HouseholdMembership.create!(
      user: creator,
      household: household,
      role: "admin"
    )

    HouseholdMembership.create!(
      user: roommate,
      household: household,
      role: "member"
    )
  end

  it "notifies the assigned roommate" do
    chore.chore_assignments.create!(user: roommate)

    expect {
      described_class.chore_assigned(chore: chore, actor: creator)
    }.to change(Notification, :count).by(1)

    notification = roommate.notifications.last

    expect(notification.kind).to eq("chore_assigned")
    expect(notification.title).to eq("New chore assigned")
    expect(notification.message).to include("Clean the Kitchen")
    expect(notification.household).to eq(household)
    expect(notification.read_at).to be_nil
  end

  it "notifies the actor when assigned to their own chore" do
    chore.chore_assignments.create!(user: creator)

    expect {
      described_class.chore_assigned(chore: chore, actor: creator)
    }.to change(Notification, :count).by(1)

    notification = creator.notifications.last

    expect(notification.kind).to eq("chore_assigned")
    expect(notification.message).to include("Clean the Kitchen")
    expect(notification.read_at).to be_nil
  end

  it "works even when email notifications are disabled" do
    chore.chore_assignments.create!(user: roommate)
    roommate.create_notification_preference!(email_chores: false)

    expect {
      described_class.chore_assigned(chore: chore, actor: creator)
    }.to change(Notification, :count).by(1)
  end
end
