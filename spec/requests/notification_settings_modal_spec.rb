require "rails_helper"

RSpec.describe "Notification settings modal", type: :request do
  let!(:user) do
    User.create!(
      name: "Settings User",
      email: "settings-user@example.com",
      password: "password123"
    )
  end

  let!(:roommate) do
    User.create!(
      name: "Settings Roommate",
      email: "settings-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(
      name: "Settings Household",
      creator: user
    )
  end

  before do
    household.household_memberships.create!(
      user: user,
      role: "admin"
    )

    household.household_memberships.create!(
      user: roommate,
      role: "member"
    )
  end

  def login_as(account)
    post login_path, params: {
      email: account.email,
      password: "password123"
    }
  end

  describe "Home page navigation" do
    it "does not display the email notification settings link" do
      login_as(user)

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(
        "Email Notification Settings"
      )
    end

    it "does not render the notification settings modal" do
      login_as(user)

      get root_path

      document = Nokogiri::HTML(response.body)

      expect(
        document.at_css("#notification-settings-dialog")
      ).to be_nil
    end
  end

  describe "Household notification settings" do
    it "displays the notification settings trigger" do
      login_as(user)

      get household_dashboard_path(household)

      expect(response).to have_http_status(:ok)

      document = Nokogiri::HTML(response.body)

      expect(
        document.at_css(".notification-settings-trigger")
      ).to be_present
    end

    it "renders exactly one settings modal" do
      login_as(user)

      get household_dashboard_path(household)

      document = Nokogiri::HTML(response.body)

      expect(
        document.css("#notification-settings-dialog").size
      ).to eq(1)
    end

    it "displays all three email preference options" do
      login_as(user)

      get household_dashboard_path(household)

      modal = Nokogiri::HTML(response.body)
                      .at_css("#notification-settings-dialog")

      expect(modal).to be_present
      expect(modal.text).to include(
        "Bills & Expenses",
        "Chore Notifications",
        "Household Activities"
      )
    end

    it "allows regular household members to access settings" do
      login_as(roommate)

      get household_dashboard_path(household)

      document = Nokogiri::HTML(response.body)

      expect(
        document.at_css("#notification-settings-dialog")
      ).to be_present
    end

    it "loads previously saved notification preferences" do
      preference = user.notification_preference ||
                   user.build_notification_preference

      preference.update!(
        email_bills: true,
        email_chores: false,
        email_household_activity: true
      )

      login_as(user)

      get household_dashboard_path(household)

      modal = Nokogiri::HTML(response.body)
                      .at_css("#notification-settings-dialog")

      bills = modal.at_css(
        'input[type="checkbox"][name="notification_preference[email_bills]"]'
      )

      chores = modal.at_css(
        'input[type="checkbox"][name="notification_preference[email_chores]"]'
      )

      activity = modal.at_css(
        'input[type="checkbox"][name="notification_preference[email_household_activity]"]'
      )

      expect(bills["checked"]).to be_present
      expect(chores["checked"]).to be_nil
      expect(activity["checked"]).to be_present
    end
  end

  describe "PATCH /notification_preferences JSON" do
    it "saves preferences without redirecting" do
      login_as(user)

      patch notification_preferences_path,
            params: {
              notification_preference: {
                email_bills: false,
                email_chores: true,
                email_household_activity: false
              }
            },
            as: :json

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/json")

      expect(JSON.parse(response.body)["message"]).to eq(
        "Notification preferences saved successfully."
      )

      preference = user.reload.notification_preference

      expect(preference.email_bills).to be(false)
      expect(preference.email_chores).to be(true)
      expect(preference.email_household_activity).to be(false)
    end

    it "does not allow users to modify another user's preferences" do
      roommate_preference = roommate.notification_preference ||
                            roommate.build_notification_preference

      roommate_preference.update!(email_bills: true)

      login_as(user)

      patch notification_preferences_path,
            params: {
              notification_preference: {
                user_id: roommate.id,
                email_bills: false
              }
            },
            as: :json

      expect(response).to have_http_status(:ok)
      expect(roommate_preference.reload.email_bills).to be(true)
      expect(user.reload.notification_preference.email_bills).to be(false)
    end

    it "requires authentication before saving preferences" do
      expect {
        patch notification_preferences_path,
              params: {
                notification_preference: {
                  email_bills: false
                }
              },
              as: :json
      }.not_to change(NotificationPreference, :count)

      expect(response).to redirect_to(login_path)
    end
  end
end
