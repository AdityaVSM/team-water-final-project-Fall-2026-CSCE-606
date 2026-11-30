When("I submit an empty household invitation code") do
  post join_household_path, invite_code: ""
end

Then("the household join form should reject the empty code") do
  expect(last_response.status).to eq(422)
  expect(last_response.body).to include(
    "Please enter an invitation code."
  )

  household = Household.find_by!(name: "Invite Test House")
  user = User.find_by!(email: "invite-test@example.com")
  expect(household.users).not_to include(user)
end

When("I open an invalid household invitation link") do
  get join_household_path, code: "EXPIRED-INVITATION-CODE"
end

Then("I should see the expired invitation message") do
  expect(last_response.status).to eq(200)
  expect(last_response.body).to include(
    "This invite link is invalid or has expired."
  )
end
