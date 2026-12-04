When("the administrator deletes the household") do
  delete household_path(@security_household)
end

Then("the household should be permanently deleted") do
  expect(last_response.status).to eq(303)

  expect(
    Household.exists?(@security_household.id)
  ).to be(false)

  expect(
    HouseholdMembership.where(
      household_id: @security_household.id
    )
  ).to be_empty

  expect(
    Household.find_by(invite_code: @old_invite_code)
  ).to be_nil
end

Then("the household users should still exist") do
  expect(User.exists?(@security_admin.id)).to be(true)
  expect(User.exists?(@security_member.id)).to be(true)
  expect(User.exists?(@security_other.id)).to be(true)
end

When("a regular member attempts to delete the household") do
  step 'I am logged in as "security-member@example.com"'

  delete household_path(@security_household)
end

Then("household deletion should be denied") do
  expect(last_response).to be_redirect

  expect(
    Household.exists?(@security_household.id)
  ).to be(true)

  expect(
    @security_household.household_memberships.count
  ).to eq(3)
end

Given("only the administrator remains in the household") do
  @member_membership.destroy!
  @other_membership.destroy!
end
