Given("a settings household with an admin and a roommate") do
  @settings_admin = User.create!(
    name: "Settings Admin",
    email: "settings-admin@example.com",
    password: "password123"
  )

  @settings_roommate = User.create!(
    name: "Settings Roommate",
    email: "settings-roommate@example.com",
    password: "password123"
  )

  @settings_household = Household.create!(
    name: "Settings House",
    creator: @settings_admin
  )

  @settings_household.household_memberships.create!(
    user: @settings_admin, role: "admin"
  )

  @settings_household.household_memberships.create!(
    user: @settings_roommate, role: "member"
  )

  step 'I am logged in as "settings-admin@example.com"'
end

When("the settings admin regenerates the invitation code") do
  @previous_code = @settings_household.invite_code
  patch regenerate_invite_code_household_path(@settings_household)
end

Then("the old invitation code should be revoked") do
  expect(last_response).to be_redirect
  expect(@settings_household.reload.invite_code).not_to eq(@previous_code)
end

When("the settings roommate tries to regenerate the invitation code") do
  @previous_code = @settings_household.invite_code
  step 'I am logged in as "settings-roommate@example.com"'
  patch regenerate_invite_code_household_path(@settings_household)
end

Then("the settings invitation code should remain unchanged") do
  expect(last_response).to be_redirect
  expect(@settings_household.reload.invite_code).to eq(@previous_code)
end

When("the settings roommate leaves the household") do
  step 'I am logged in as "settings-roommate@example.com"'
  delete leave_household_path(@settings_household)
end

Then("that roommate should no longer be a member") do
  expect(last_response).to be_redirect
  expect(@settings_household.users).not_to include(@settings_roommate)
end

When("the settings admin tries to leave without a successor") do
  step 'I am logged in as "settings-admin@example.com"'
  delete leave_household_path(@settings_household)
end

Then("the settings admin should remain in the household") do
  expect(last_response).to be_redirect
  expect(@settings_household.reload.users).to include(@settings_admin)
end

When("the settings admin leaves with a valid successor") do
  delete leave_household_path(@settings_household),
         successor_user_id: @settings_roommate.id
end

Then("the settings roommate should become an admin") do
  membership = @settings_household.household_memberships.find_by!(
    user: @settings_roommate
  )

  expect(last_response).to be_redirect
  expect(membership.role).to eq("admin")
  expect(@settings_household.reload.users).not_to include(@settings_admin)
end

Given("the settings household has only its administrator") do
  @settings_household.household_memberships.find_by!(
    user: @settings_roommate
  ).destroy!
end

When("the settings admin updates email notification preferences") do
  patch notification_preferences_path, notification_preference: {
    email_bills: "0",
    email_chores: "1",
    email_household_activity: "0"
  }
end

Then("the notification preferences should be saved") do
  expect(last_response).to be_redirect

  preferences = @settings_admin.reload.notification_preference
  expect(preferences).not_to be_nil
  expect(preferences.email_bills).to be(false)
  expect(preferences.email_chores).to be(true)
  expect(preferences.email_household_activity).to be(false)
end

When("the settings admin opens notification preferences") do
  get notification_preferences_path
end

Then("the email notification settings should appear") do
  expect(last_response.status).to eq(200)

  page = Nokogiri::HTML(last_response.body)
  expect(page.text).to include("Bills & Expenses")
  expect(page.text).to include("Chore Notifications")
end

When("the settings admin changes their avatar") do
  patch profile_path, user: { avatar_key: "cat" }
end

Then("the avatar selection should be saved") do
  expect(last_response).to be_redirect
  expect(@settings_admin.reload.avatar_key).to eq("cat")
end

Given("the settings roommate has saved a common chore") do
  @settings_template = @settings_household.chore_templates.create!(
    creator: @settings_roommate,
    title: "Clean the hallway",
    description: "Sweep and mop",
    category: "Cleaning",
    frequency: "WEEKLY"
  )
end

Given("the settings admin has saved a common chore") do
  @settings_template = @settings_household.chore_templates.create!(
    creator: @settings_admin,
    title: "Clean the hallway",
    description: "Sweep and mop",
    category: "Cleaning",
    frequency: "WEEKLY"
  )
end

When("the settings roommate removes the saved common chore") do
  step 'I am logged in as "settings-roommate@example.com"'
  delete household_chore_template_path(
    @settings_household, @settings_template
  )
end

When("the settings roommate tries to remove the saved common chore") do
  step 'I am logged in as "settings-roommate@example.com"'
  delete household_chore_template_path(
    @settings_household, @settings_template
  )
end

Then("the common chore should be removed") do
  expect(last_response).to be_redirect
  expect(ChoreTemplate.exists?(@settings_template.id)).to be(false)
end

Then("the common chore should remain available") do
  expect(last_response).to be_redirect
  expect(ChoreTemplate.exists?(@settings_template.id)).to be(true)
end
