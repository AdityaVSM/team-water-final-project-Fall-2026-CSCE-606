require "rails_helper"

RSpec.describe "Chore in-app notifications", type: :request do
  let!(:creator) do
    User.create!(
      name: "Chore Creator",
      email: "chore-notify-creator@example.com",
      password: "password123"
    )
  end

  let!(:roommate) do
    User.create!(
      name: "Assigned Roommate",
      email: "chore-notify-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(
      name: "Notification Test Home",
      creator: creator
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

    post login_path, params: {
      email: creator.email,
      password: "password123"
    }
  end

  it "creates an in-app notification for the assigned roommate" do
    expect {
      post household_chores_path(household), params: {
        chore: {
          title: "Wash the dishes",
          frequency: "NONE",
          category: "Kitchen",
          assignee_ids: [ roommate.id.to_s ]
        }
      }
    }.to change {
      roommate.notifications.where(kind: "chore_assigned").count
    }.by(1)

    expect(response).to redirect_to(household_chores_path(household))

    notification = roommate.notifications.last

    expect(notification.title).to eq("New chore assigned")
    expect(notification.message).to include("Wash the dishes")
    expect(notification.read_at).to be_nil
  end

  it "notifies the creator when they assign a chore to themselves" do
    expect {
      post household_chores_path(household), params: {
        chore: {
          title: "Take out trash",
          frequency: "NONE",
          category: "Trash",
          assignee_ids: [ creator.id.to_s ]
        }
      }
    }.to change {
      creator.notifications.where(kind: "chore_assigned").count
    }.by(1)

    expect(response).to redirect_to(household_chores_path(household))

    notification = creator.notifications.last
    expect(notification.message).to include("Take out the trash")
    expect(notification.read_at).to be_nil
  end
  it "notifies only newly assigned roommates when editing a chore" do
    chore = Chore.create!(
      household: household,
      creator: creator,
      title: "Clean the kitchen",
      frequency: "NONE",
      category: "Kitchen"
    )

    chore.chore_assignments.create!(user: creator)

    expect {
      patch household_chore_path(household, chore), params: {
        chore: {
          title: "Clean the kitchen",
          frequency: "NONE",
          category: "Kitchen",
          assignee_ids: [ creator.id.to_s, roommate.id.to_s ]
        }
      }
    }.to change {
      roommate.notifications.where(kind: "chore_assigned").count
    }.by(1)

    expect(response).to redirect_to(household_chores_path(household))
  end

  it "does not create duplicate notifications for unchanged assignments" do
    chore = Chore.create!(
      household: household,
      creator: creator,
      title: "Wash the dishes",
      frequency: "NONE",
      category: "Kitchen"
    )

    chore.chore_assignments.create!(user: roommate)

    expect {
      patch household_chore_path(household, chore), params: {
        chore: {
          title: "Wash the dishes",
          frequency: "NONE",
          category: "Kitchen",
          assignee_ids: [ roommate.id.to_s ]
        }
      }
    }.not_to change(Notification, :count)

    expect(response).to redirect_to(household_chores_path(household))
  end
end
