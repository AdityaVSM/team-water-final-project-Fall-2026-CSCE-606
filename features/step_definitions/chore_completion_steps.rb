Given("a chore completion household with two roommates") do
  @completion_assignee = User.create!(
    name: "Completion Alice",
    email: "completion-alice@example.com",
    password: "password123"
  )

  @completion_outsider = User.create!(
    name: "Completion Bob",
    email: "completion-bob@example.com",
    password: "password123"
  )

  @completion_household = Household.create!(
    name: "Completion House",
    creator: @completion_assignee
  )

  @completion_household.household_memberships.create!(
    user: @completion_assignee, role: "admin"
  )

  @completion_household.household_memberships.create!(
    user: @completion_outsider, role: "member"
  )

  step 'I am logged in as "completion-alice@example.com"'
end

Given("an unfinished one-time chore exists") do
  @completion_chore = @completion_household.chores.create!(
    title: "Clean the dining table",
    description: "Wipe the table",
    creator: @completion_assignee,
    category: "Cleaning",
    frequency: "NONE",
    due_at: Date.current.in_time_zone.change(hour: 18)
  )

  @completion_chore.chore_assignments.create!(
    user: @completion_assignee
  )
end

Given("a daily recurring chore exists") do
  @completion_chore = @completion_household.chores.create!(
    title: "Wash shared dishes",
    creator: @completion_assignee,
    category: "Kitchen",
    frequency: "DAILY",
    due_at: Date.current.in_time_zone.change(hour: 18)
  )

  @completion_chore.chore_assignments.create!(
    user: @completion_assignee
  )
end

When("the assigned roommate completes the chore") do
  patch complete_household_chore_path(
    @completion_household, @completion_chore
  )

  expect(last_response).to be_redirect
end

When("the assigned roommate completes the chore twice") do
  2.times do
    patch complete_household_chore_path(
      @completion_household, @completion_chore
    )
    expect(last_response).to be_redirect
  end
end

When("an unassigned roommate attempts to complete it") do
  step 'I am logged in as "completion-bob@example.com"'

  patch complete_household_chore_path(
    @completion_household, @completion_chore
  )
end

When("the roommate opens the completed chores history") do
  get household_chores_path(
    @completion_household, show_completed: "1"
  )
end

Then("one completion record should be saved for that roommate") do
  completions = @completion_chore.chore_completions

  expect(completions.count).to eq(1)
  expect(completions.first.completed_by).to eq(@completion_assignee)
  expect(completions.first.completed_at).not_to be_nil
end

Then("only one chore completion should exist") do
  expect(@completion_chore.chore_completions.count).to eq(1)
end

Then("the request should be forbidden and the chore remain unfinished") do
  expect(last_response.status).to eq(403)
  expect(@completion_chore.chore_completions).to be_empty
end

Then("the completed chore should appear in history") do
  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Clean the dining table")
end

Then("its completed occurrence should disappear from the calendar") do
  occurrences = CalendarService.new.chores_for(
    @completion_household,
    from: Date.current.beginning_of_day.in_time_zone,
    to: Date.current.end_of_day.in_time_zone
  )

  expect(occurrences.map(&:chore_id)).not_to include(
    @completion_chore.id
  )
end

Then("the current occurrence should be completed") do
  expect(
    @completion_chore.completed_for_current_occurrence?
  ).to be(true)
end

Then("a future recurring occurrence should remain scheduled") do
  tomorrow = Date.tomorrow

  occurrences = CalendarService.new.chores_for(
    @completion_household,
    from: tomorrow.beginning_of_day.in_time_zone,
    to: tomorrow.end_of_day.in_time_zone
  )

  expect(occurrences.map(&:chore_id)).to include(
    @completion_chore.id
  )
end
