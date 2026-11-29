module ExtraChoreSteps
  def extra_household
    @expense_dashboard_household
  end

  def extra_bob
    dashboard_expense_user("Bob")
  end

  def extra_alice
    dashboard_expense_user("Alice")
  end

  def extra_chore_params(title)
    {
      title: title,
      description: "Household cleaning",
      category: "Cleaning",
      frequency: "NONE",
      due_at: 1.day.from_now.iso8601,
      assignee_ids: [ extra_bob.id.to_s ]
    }
  end
end

World(ExtraChoreSteps)

When("I open the chores page with the trash template") do
  get household_chores_path(extra_household), template: "trash"
end

Then("the trash template should be available") do
  expect(last_response.status).to eq(200)
  expect(Nokogiri::HTML(last_response.body).text).to include(
    "Take out the trash"
  )
end

When("I create and save a custom common chore") do
  post household_chores_path(extra_household),
       chore: extra_chore_params("Polish the hallway"),
       save_as_template: "1"

  expect(last_response).to be_redirect
end

Then("the saved common chore should be reusable") do
  template = extra_household.chore_templates.find_by!(
    title: "Polish the hallway"
  )

  get household_chores_path(extra_household),
      template: "saved-#{template.id}"

  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Polish the hallway")
end

When("I create a chore matching a built-in template") do
  post household_chores_path(extra_household),
       chore: extra_chore_params("Take out the trash"),
       save_as_template: "1"
end

Then("no duplicate saved common chore should exist") do
  expect(last_response).to be_redirect
  expect(extra_household.chores.where(
    title: "Take out the trash"
  ).count).to eq(1)

  expect(extra_household.chore_templates.where(
    title: "Take out the trash"
  )).to be_empty
end

When("I submit a chore without a title") do
  @extra_chore_count = extra_household.chores.count

  post household_chores_path(extra_household),
       chore: extra_chore_params("")
end

Then("the invalid chore should not be saved") do
  expect(last_response).to be_redirect
  expect(extra_household.chores.count).to eq(@extra_chore_count)
end

Given("I have a chore for editing") do
  post household_chores_path(extra_household),
       chore: extra_chore_params("Clean the balcony")

  expect(last_response).to be_redirect

  @extra_chore = extra_household.chores.find_by!(
    title: "Clean the balcony"
  )
end

When("I update the chore with an invalid assignee") do
  patch household_chore_path(extra_household, @extra_chore),
        chore: {
          title: "Changed balcony",
          assignee_ids: [ "invalid-user" ]
        }
end

Then("the chore assignment should remain unchanged") do
  expect(last_response).to be_redirect
  expect(@extra_chore.reload.title).to eq("Clean the balcony")
  expect(@extra_chore.assignees.reload).to contain_exactly(extra_bob)
end

When("I update the chore with an empty title") do
  patch household_chore_path(extra_household, @extra_chore),
        chore: {
          title: "",
          assignee_ids: [ extra_bob.id.to_s ]
        }
end

Then("the original chore title should remain") do
  expect(last_response).to be_redirect
  expect(@extra_chore.reload.title).to eq("Clean the balcony")
end

Given("the household admin owns a chore") do
  @admin_chore = extra_household.chores.create!(
    creator: extra_alice,
    title: "Admin private task",
    category: "Cleaning",
    frequency: "NONE",
    due_at: 1.day.from_now
  )

  @admin_chore.chore_assignments.create!(user: extra_alice)
end

When("I try to delete the admin's chore") do
  delete household_chore_path(extra_household, @admin_chore)
end

Then("the admin's chore should still exist") do
  expect(last_response).to be_redirect
  expect(Chore.exists?(@admin_chore.id)).to be(true)
end
