Given("a household security test group exists") do
  @security_admin = User.create!(
    name: "Security Admin",
    email: "security-admin@example.com",
    password: "password123"
  )

  @security_member = User.create!(
    name: "Security Member",
    email: "security-member@example.com",
    password: "password123"
  )

  @security_other = User.create!(
    name: "Other Member",
    email: "security-other@example.com",
    password: "password123"
  )

  @security_household = Household.create!(
    name: "Security House",
    creator: @security_admin
  )

  @admin_membership = @security_household.household_memberships.create!(
    user: @security_admin,
    role: "admin"
  )

  @member_membership = @security_household.household_memberships.create!(
    user: @security_member,
    role: "member"
  )

  @other_membership = @security_household.household_memberships.create!(
    user: @security_other,
    role: "member"
  )

  @old_invite_code = @security_household.invite_code
  step 'I am logged in as "security-admin@example.com"'
end

When("the admin removes a regular roommate") do
  delete household_household_membership_path(
    @security_household, @member_membership
  )
end

Then("the roommate should be removed and the invitation code rotated") do
  expect(last_response).to be_redirect
  expect(@security_household.household_memberships.exists?(
    id: @member_membership.id
  )).to be(false)

  expect(@security_household.reload.invite_code).not_to eq(@old_invite_code)
end

When("a regular member tries to remove another roommate") do
  step 'I am logged in as "security-member@example.com"'

  delete household_household_membership_path(
    @security_household, @other_membership
  )
end

Then("household member removal should be denied") do
  expect(last_response).to be_redirect
  expect(last_response.headers["Location"]).to include(
    "/households/#{@security_household.id}"
  )
  expect(@other_membership.reload).to be_present
  expect(@security_household.reload.invite_code).to eq(@old_invite_code)
end

When("the admin tries to remove their own membership") do
  delete household_household_membership_path(
    @security_household, @admin_membership
  )
end

Then("the administrator should remain a member") do
  expect(last_response).to be_redirect
  expect(@admin_membership.reload).to be_present
end

When("the admin tries to remove a second administrator") do
  @other_membership.update!(role: "admin")

  delete household_household_membership_path(
    @security_household, @other_membership
  )
end

Then("the second administrator should remain a member") do
  expect(last_response).to be_redirect
  expect(@other_membership.reload.role).to eq("admin")
end

When("the admin invites a new roommate by email") do
  ActionMailer::Base.deliveries.clear

  post household_invitation_path(@security_household),
       email: "new-roommate@example.com"
end

Then("the invitation should be delivered with the household code") do
  expect(last_response).to be_redirect

  mail = ActionMailer::Base.deliveries.last
  expect(mail).not_to be_nil
  expect(mail.to).to include("new-roommate@example.com")
  expect(mail.subject).to include("Security House")
  expect(mail.body.decoded).to include(@security_household.invite_code)
end

When("the admin invites an invalid email address") do
  ActionMailer::Base.deliveries.clear

  post household_invitation_path(@security_household),
       email: "not-an-email"
end

Then("the invitation should be rejected") do
  expect(last_response).to be_redirect
  expect(ActionMailer::Base.deliveries).to be_empty
end

When("the admin invites an existing roommate") do
  ActionMailer::Base.deliveries.clear

  post household_invitation_path(@security_household),
       email: @security_member.email
end

Then("the existing roommate invitation should be rejected") do
  expect(last_response).to be_redirect
  expect(ActionMailer::Base.deliveries).to be_empty
end
