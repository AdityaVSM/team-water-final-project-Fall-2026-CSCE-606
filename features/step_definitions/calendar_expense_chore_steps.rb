module CalendarExpenseChoreSteps
  def household_calendar_items
    JSON.parse(last_response.body).fetch("items")
  end

  def calendar_item(type, name)
    household_calendar_items.find do |item|
      item["type"] == type && item["name"] == name
    end
  end
end

World(CalendarExpenseChoreSteps)

When("I request the household calendar for the next two days") do
  from = Time.zone.today.beginning_of_day.iso8601
  to = (Time.zone.today + 2.days).end_of_day.iso8601

  get "/households/#{@expense_dashboard_household.id}/calendar",
      from: from,
      to: to

  expect(last_response.status).to eq(200)
end

Then("the calendar should include the Internet expense") do
  expect(calendar_item("expense", "Internet")).not_to be_nil
end

Then("the calendar expense should have the correct amount") do
  item = calendar_item("expense", "Internet")

  expect(item).not_to be_nil
  expect(BigDecimal(item.fetch("amount"))).to eq(BigDecimal("60.00"))
end

Given("my roommate has added an Internet expense") do
  step "my roommate adds an Internet expense for 60 dollars through the app"
end

When("both roommates mark their Internet shares paid") do
  expense = @expense_dashboard_household.expenses.find_by!(title: "Internet")

  [
    [ "bob@dashboard.example.com", "Bob" ],
    [ "alice@dashboard.example.com", "Alice" ]
  ].each do |email, name|
    step "I am logged in as \"#{email}\""

    participant = expense.expense_participants.find_by!(
      user: dashboard_expense_user(name)
    )

    patch mark_paid_household_expense_path(
      @expense_dashboard_household,
      expense
    ), participant_id: participant.id

    expect(last_response).to be_redirect
  end
end

Then("the calendar should not include the Internet expense") do
  expect(calendar_item("expense", "Internet")).to be_nil
end

Then("the calendar should include the Clean kitchen chore") do
  expect(calendar_item("chore", "Clean kitchen")).not_to be_nil
end

Given("I have added an assigned chore due tomorrow") do
  step 'I add "Clean kitchen" due in 1 days through the chores page'
end

When("I complete the calendar chore") do
  chore = @expense_dashboard_household.chores.find_by!(
    title: "Clean kitchen"
  )

  patch complete_household_chore_path(
    @expense_dashboard_household,
    chore
  )

  expect(last_response).to be_redirect
  expect(chore.chore_completions.count).to eq(1)
end

Then("the calendar should not include the Clean kitchen chore") do
  expect(calendar_item("chore", "Clean kitchen")).to be_nil
end

Given("I have a weekly recurring chore {string} due tomorrow") do |title|
  user = dashboard_expense_user("Alice")
  @expense_dashboard_household.chores.create!(
    title: title,
    frequency: "WEEKLY",
    due_at: 1.day.from_now.beginning_of_hour,
    creator: user,
    assignees: [user]
  )
end

Given("I have a monthly recurring chore {string} due tomorrow") do |title|
  user = dashboard_expense_user("Alice")
  @expense_dashboard_household.chores.create!(
    title: title,
    frequency: "MONTHLY",
    due_at: 1.day.from_now.beginning_of_hour,
    creator: user,
    assignees: [user]
  )
end

When("I request the household calendar for the next {int} days") do |days|
  from = Time.zone.today.beginning_of_day.iso8601
  to = (Time.zone.today + days.days).end_of_day.iso8601

  get "/households/#{@expense_dashboard_household.id}/calendar",
      from: from,
      to: to

  expect(last_response.status).to eq(200)
end

Then("the calendar should include multiple occurrences of {string}") do |title|
  items = household_calendar_items.select { |item| item["type"] == "chore" && item["name"] == title }
  expect(items.size).to be >= 2
end
