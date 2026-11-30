require "rails_helper"

RSpec.describe Notification, type: :model do
  let(:user) do
    User.create!(
      name: "Aditi",
      email: "notification-test@example.com",
      password: "password123"
    )
  end

  let(:household) do
    Household.create!(name: "Test Household", creator: user)
  end

  let(:notification) do
    described_class.new(
      user: user,
      household: household,
      kind: "chore_assigned",
      title: "New chore assigned",
      message: "You have been assigned a chore."
    )
  end

  before do
    HouseholdMembership.create!(
      user: user,
      household: household,
      role: "admin"
    )
  end

  describe "validations" do
    it "accepts a valid notification" do
      expect(notification).to be_valid
    end

    it "requires a supported notification kind" do
      notification.kind = "unknown"

      expect(notification).not_to be_valid
    end

    it "requires a title" do
      notification.title = nil

      expect(notification).not_to be_valid
    end

    it "rejects recipients outside the household" do
      other_user = User.create!(
        name: "Other User",
        email: "outside-household@example.com",
        password: "password123"
      )

      notification.user = other_user

      expect(notification).not_to be_valid
    end
  end

  describe "read status" do
    it "starts unread" do
      notification.save!

      expect(notification.read?).to be false
      expect(described_class.unread).to include(notification)
    end

    it "can be marked as read" do
      notification.save!

      notification.mark_as_read!

      expect(notification.reload.read?).to be true
      expect(described_class.unread).not_to include(notification)
    end

    it "does not overwrite an existing read timestamp" do
      notification.save!
      notification.mark_as_read!

      original_read_at = notification.read_at
      notification.mark_as_read!

      expect(notification.reload.read_at).to eq(original_read_at)
    end
  end
end
