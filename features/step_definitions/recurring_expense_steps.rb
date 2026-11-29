Given("a recurring expense household with two roommates") do
  @recurring_owner = User.create!(
    name: "Recurring Alice",
    email: "recurring-alice@example.com",
    password: "password123"
  )

  @recurring_roommate = User.create!(
    name: "Recurring Bob",
    email: "recurring-bob@example.com",
    password: "password123"
  )

  @recurring_household = Household.create!(
    name: "Recurring Bills House",
    creator: @recurring_owner
  )

  @recurring_household.household_memberships.create!(
    user: @recurring_owner, role: "admin"
  )

  @recurring_household.household_memberships.create!(
    user: @recurring_roommate, role: "member"
  )

  step 'I am logged in as "recurring-alice@example.com"'
end

Given("a {string} recurring bill exists") do |frequency|
  start_date = case frequency
               when "weekly" then Date.current
               when "biweekly" then Date.current - 7.days
               when "monthly" then Date.current.prev_month
               when "yearly" then Date.current.prev_year
               end

  @recurring_expense = @recurring_household.expenses.create!(
    title: "Recurring Internet",
    amount: 60,
    expense_date: start_date,
    due_date: start_date,
    recurrence: frequency,
    created_by: @recurring_owner
  )

  expect(@recurring_expense.split_equally).to be(true)
  expect(@recurring_expense.recurrence_next_on).not_to be_nil
end

When("I open the household expenses page") do
  get household_expenses_path(@recurring_household)
  expect(last_response.status).to eq(200)
end

When("I open the household expenses page twice") do
  2.times do
    get household_expenses_path(@recurring_household)
    expect(last_response.status).to eq(200)
  end
end

Then("the bill should generate its next occurrence") do
  @generated_bills = @recurring_expense.occurrences.reload.to_a

  expect(@generated_bills).not_to be_empty
  expect(@generated_bills.map(&:due_date)).to include(
    @recurring_expense.reload.due_date + 7.days
  ) if @recurring_expense.recurrence == "weekly"

  @generated_bills.each do |bill|
    expect(bill.recurring_parent_id).to eq(@recurring_expense.id)
  end
end

Then("the generated bill should preserve the amount and participant shares") do
  @generated_bills.each do |bill|
    expect(bill.amount).to eq(@recurring_expense.amount)
    expect(bill.expense_participants.count).to eq(2)
    expect(bill.expense_participants.sum(:amount_owed)).to eq(bill.amount)
    expect(bill.expense_participants.pluck(:payment_status).uniq).to eq(["pending"])
  end
end

Then("the generated recurring bills should have unique due dates") do
  dates = @recurring_expense.occurrences.pluck(:due_date)

  expect(dates).not_to be_empty
  expect(dates.uniq.size).to eq(dates.size)
end

When("I submit a recurring bill without a due date") do
  post household_expenses_path(@recurring_household),
       expense: {
         title: "Invalid Recurring Bill",
         amount: "60.00",
         expense_date: Date.current.to_s,
         recurrence: "weekly",
         due_date: ""
       },
       split_type: "equal",
       selected_members: [
         @recurring_owner.id.to_s,
         @recurring_roommate.id.to_s
       ]
end

Then("the invalid recurring bill should not be saved") do
  expect(last_response.status).to eq(422)

  expect(
    @recurring_household.expenses.exists?(
      title: "Invalid Recurring Bill"
    )
  ).to be(false)
end
