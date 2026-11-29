require "rails_helper"

RSpec.describe "Notifications", type: :request do
  let!(:user) do
    User.create!(
      name: "Test Roommate",
      email: "inapp-test@example.com",
      password: "password123"
    )
  end

  let!(:other_user) do
    User.create!(
      name: "Other Roommate",
      email: "inapp-other@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Test Household", creator: user)
  end

  let!(:other_household) do
    Household.create!(name: "Other Household", creator: other_user)
  end

  before do
    HouseholdMembership.create!(
      user: user, household: household, role: "admin"
    )
    HouseholdMembership.create!(
      user: other_user, household: other_household, role: "admin"
    )
  end

  def login
    post login_path, params: {
      email: user.email,
      password: "password123"
    }
  end

  def create_notification(recipient:, household:, title:)
    Notification.create!(
      user: recipient,
      household: household,
      kind: "chore_assigned",
      title: title,
      message: "A new chore has been assigned."
    )
  end

  describe "household notification dropdown" do
    it "requires login to view the household dashboard" do
      get household_dashboard_path(household)

      expect(response).to redirect_to(login_path)
    end

    it "shows notifications for the current household" do
      create_notification(
        recipient: user,
        household: household,
        title: "Clean the kitchen"
      )

      login
      get household_dashboard_path(household)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Clean the kitchen")
    end

    it "does not show another household's notifications" do
      create_notification(
        recipient: other_user,
        household: other_household,
        title: "Private notification"
      )

      login
      get household_dashboard_path(household)

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Private notification")
    end

    it "shows the unread notification count" do
      create_notification(
        recipient: user,
        household: household,
        title: "New assignment"
      )

      login
      get household_dashboard_path(household)

      expect(response.body).to include("1 unread")
    end
  end

  describe "PATCH /notifications/:id" do
    it "requires login" do
      notification = create_notification(
        recipient: user,
        household: household,
        title: "Assignment"
      )

      patch notification_path(notification)

      expect(response).to redirect_to(login_path)
      expect(notification.reload.read_at).to be_nil
    end

    it "marks a notification as read using JSON without redirecting" do
      notification = create_notification(
        recipient: user,
        household: household,
        title: "Assignment"
      )

      login

      patch notification_path(notification),
            headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["success"]).to eq(true)
      expect(notification.reload.read_at).not_to be_nil
    end

    it "redirects HTML requests to the correct household dashboard" do
      notification = create_notification(
        recipient: user,
        household: household,
        title: "Assignment"
      )

      login
      patch notification_path(notification)

      expect(response).to redirect_to(household_dashboard_path(household))
      expect(notification.reload.read_at).not_to be_nil
    end

    it "prevents updating another user's notification" do
      notification = create_notification(
        recipient: other_user,
        household: other_household,
        title: "Private assignment"
      )

      login
      patch notification_path(notification)

      expect(response).to have_http_status(:not_found)
      expect(notification.reload.read_at).to be_nil
    end

    it "prevents updating notifications from a former household" do
      notification = create_notification(
        recipient: user,
        household: household,
        title: "Former household"
      )

      HouseholdMembership.find_by!(
        user: user, household: household
      ).destroy!

      login
      patch notification_path(notification)

      expect(response).to have_http_status(:not_found)
      expect(notification.reload.read_at).to be_nil
    end
  end
end
