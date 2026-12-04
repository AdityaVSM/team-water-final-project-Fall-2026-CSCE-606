When("I open the household selection page for notification settings") do
  get root_path
  expect(last_response.status).to eq(200)
end

Then("the home page should not display notification settings") do
  document = Nokogiri::HTML(last_response.body)

  expect(last_response.body).not_to include(
    "Email Notification Settings"
  )

  expect(
    document.at_css("#notification-settings-dialog")
  ).to be_nil

  expect(
    document.at_css(".notification-settings-trigger")
  ).to be_nil
end

When("I open the notification household dashboard") do
  get household_dashboard_path(@notification_household)
  expect(last_response.status).to eq(200)
end

Then("the notification settings modal should be available") do
  document = Nokogiri::HTML(last_response.body)

  expect(
    document.at_css(".notification-settings-trigger")
  ).not_to be_nil

  expect(
    document.css("#notification-settings-dialog").size
  ).to eq(1)
end

Then("all three email notification options should be displayed") do
  modal = Nokogiri::HTML(last_response.body)
                  .at_css("#notification-settings-dialog")

  expect(modal).not_to be_nil

  expect(modal.text).to include(
    "Bills & Expenses",
    "Chore Notifications",
    "Household Activities"
  )

  expect(
    modal.at_css('input[type="submit"][value="Save Preferences"]')
  ).not_to be_nil
end

When("I save notification preferences through the modal endpoint") do
  patch notification_preferences_path,
        {
          notification_preference: {
            email_bills: "0",
            email_chores: "1",
            email_household_activity: "0"
          }
        },
        { "HTTP_ACCEPT" => "application/json" }
end

Then("my updated notification preferences should be saved") do
  preference = @notification_admin.reload.notification_preference

  expect(preference).not_to be_nil
  expect(preference.email_bills).to be(false)
  expect(preference.email_chores).to be(true)
  expect(preference.email_household_activity).to be(false)
end

Then("the settings response should not redirect") do
  expect(last_response.status).to eq(200)

  expect(JSON.parse(last_response.body)["message"]).to eq(
    "Notification preferences saved successfully."
  )
end

Given("I have previously saved email notification preferences") do
  preference = @notification_admin.notification_preference ||
               @notification_admin.build_notification_preference

  preference.update!(
    email_bills: true,
    email_chores: false,
    email_household_activity: true
  )
end

Then("the notification modal should display my saved preferences") do
  modal = Nokogiri::HTML(last_response.body)
                  .at_css("#notification-settings-dialog")

  expect(modal).not_to be_nil

  bills = modal.at_css(
    'input[type="checkbox"][name="notification_preference[email_bills]"]'
  )

  chores = modal.at_css(
    'input[type="checkbox"][name="notification_preference[email_chores]"]'
  )

  activity = modal.at_css(
    'input[type="checkbox"][name="notification_preference[email_household_activity]"]'
  )

  expect(bills["checked"]).not_to be_nil
  expect(chores["checked"]).to be_nil
  expect(activity["checked"]).not_to be_nil
end
