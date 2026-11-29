Given("a rules security household with two roommates") do
  @rules_admin = User.create!(
    name: "Rules Admin",
    email: "rules-security-admin@example.com",
    password: "password123"
  )

  @rules_member = User.create!(
    name: "Rules Member",
    email: "rules-security-member@example.com",
    password: "password123"
  )

  @rules_household = Household.create!(
    name: "Rules Security House",
    creator: @rules_admin
  )

  @rules_household.household_memberships.create!(
    user: @rules_admin, role: "admin"
  )

  @rules_household.household_memberships.create!(
    user: @rules_member, role: "member"
  )

  step 'I am logged in as "rules-security-admin@example.com"'
end

Given("a rules security proposal exists") do
  post household_rules_path(@rules_household),
       rule: {
         title: "Quiet Nights",
         category: "Noise & Quiet Hours",
         description: "Keep noise low after 10 PM"
       }

  expect(last_response).to be_redirect

  @rules_proposal = @rules_household.rules.find_by!(
    title: "Quiet Nights"
  )

  expect(@rules_proposal.status).to eq("proposed")
end

When("the rules admin opens the new rule form") do
  get new_household_rule_path(@rules_household)
end

Then("the rule proposal form should be available") do
  expect(last_response.status).to eq(200)

  page = Nokogiri::HTML(last_response.body)
  expect(page.css("form")).not_to be_empty
end

When("the rules admin views the proposal") do
  get household_rule_path(@rules_household, @rules_proposal)
end

Then("the proposed rule details should be visible") do
  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Quiet Nights")
end

When("the other roommate submits an invalid vote") do
  step 'I am logged in as "rules-security-member@example.com"'

  post vote_household_rule_path(@rules_household, @rules_proposal),
       decision: "maybe"
end

Then("the proposal should remain open without their vote") do
  expect(last_response).to be_redirect
  expect(@rules_proposal.reload.status).to eq("proposed")
  expect(
    @rules_proposal.rule_votes.exists?(user: @rules_member)
  ).to be(false)
end

Given("the other roommate approves the proposal") do
  step 'I am logged in as "rules-security-member@example.com"'

  post vote_household_rule_path(@rules_household, @rules_proposal),
       decision: "approve"

  expect(last_response).to be_redirect
  expect(@rules_proposal.reload.status).to eq("approved")
end

When("that roommate votes again on the approved proposal") do
  @votes_before = @rules_proposal.rule_votes.count

  post vote_household_rule_path(@rules_household, @rules_proposal),
       decision: "reject"
end

Then("the closed proposal should reject another vote") do
  expect(last_response).to be_redirect
  expect(@rules_proposal.reload.status).to eq("approved")
  expect(@rules_proposal.rule_votes.count).to eq(@votes_before)
end

When("the rules admin tries to amend the proposed rule") do
  get amend_household_rule_path(@rules_household, @rules_proposal)
end

Then("the amendment request should be rejected") do
  expect(last_response).to be_redirect
  expect(@rules_proposal.reload.status).to eq("proposed")
end

When("the rules roommate changes household vault details") do
  step 'I am logged in as "rules-security-member@example.com"'

  patch vault_household_rules_path(@rules_household),
        household: { wifi_ssid: "Unauthorized Network" }
end

Then("the unauthorized vault update should be rejected") do
  expect(last_response).to be_redirect
  expect(@rules_household.reload.wifi_ssid).not_to eq(
    "Unauthorized Network"
  )
end

When("the rules admin updates household vault details") do
  patch vault_household_rules_path(@rules_household),
        household: { wifi_ssid: "Roommate WiFi" }
end

Then("the household vault details should be saved") do
  expect(last_response).to be_redirect
  expect(@rules_household.reload.wifi_ssid).to eq("Roommate WiFi")
end

When("the rules admin opens its revision history") do
  step 'I am logged in as "rules-security-admin@example.com"'
  get history_household_rule_path(@rules_household, @rules_proposal)
end

Then("the approved rule history should be available") do
  expect(last_response.status).to eq(200)
  expect(@rules_proposal.rule_revisions.count).to be >= 1
end
