require "rails_helper"

RSpec.describe ExpenseAnalytics do
  let(:alice) { User.create!(name: "Alice", email: "alice@example.com", password: "password123") }
  let(:bob)   { User.create!(name: "Bob",   email: "bob@example.com",   password: "password123") }
  let(:household) do
    Household.create!(name: "Apartment", creator: alice).tap do |h|
      [ alice, bob ].each { |u| HouseholdMembership.create!(household: h, user: u) }
    end
  end

  around { |example| travel_to(Date.new(2026, 6, 15)) { example.run } }

  def add_expense(title, amount, paid_by, date)
    Expense.create!(household: household, title: title, amount: amount, created_by: paid_by, expense_date: date)
           .tap { |e| e.split_equally([ alice.id, bob.id ]) }
  end

  before do
    add_expense("Rent",      100, alice, Date.new(2026, 4, 10))
    add_expense("Groceries",  60, bob,   Date.new(2026, 6, 5))
    dinner = add_expense("Dinner", 40, alice, Date.new(2026, 6, 6))
    dinner.expense_participants.find_by(user: bob).mark_as_paid!
    add_expense("Old bill", 999, alice, Date.new(2025, 11, 1))   # outside the 6 month window
  end

  subject(:analytics) { described_class.new(household, alice) }

  it "totals only expenses inside the period" do
    expect(analytics.summary).to include(total: 200, count: 3, this_month: 100, last_month: 0, change_pct: nil)
  end

  it "buckets spending by month, oldest first" do
    expect(analytics.monthly_totals.map { |m| [ m[:label], m[:total] ] })
      .to eq([ [ "Jan", 0 ], [ "Feb", 0 ], [ "Mar", 0 ], [ "Apr", 100 ], [ "May", 0 ], [ "Jun", 100 ] ])
    expect(analytics.monthly_totals.map { |m| m[:pct] }).to eq([ 0, 0, 0, 100, 0, 100 ])
  end

  it "compares what each member paid with their share" do
    rows = analytics.member_rows.to_h { |r| [ r[:user], [ r[:paid], r[:share], r[:net] ] ] }

    expect(rows[alice]).to eq([ 140, 100, 40 ])
    expect(rows[bob]).to eq([ 60, 100, -40 ])
  end

  it "tracks repayments owed to whoever paid" do
    expect(analytics.reimbursements).to include(paid: 20, pending: 80, total: 100, paid_pct: 20)
  end

  it "lists the largest expense first" do
    expect(analytics.top_expenses.first.title).to eq("Rent")
  end

  it "falls back to 6 months for unsupported periods" do
    expect(described_class.new(household, alice, months: "99").months).to eq(6)
    expect(described_class.new(household, alice, months: "3").months).to eq(3)
  end

  it "converts recurring bills to a monthly cost" do
    Expense.create!(household: household, title: "Internet", amount: 90, created_by: alice,
                    expense_date: Date.new(2026, 6, 1), due_date: Date.new(2026, 6, 20), recurrence: "monthly")
    Expense.create!(household: household, title: "Insurance", amount: 120, created_by: alice,
                    expense_date: Date.new(2026, 6, 1), due_date: Date.new(2026, 6, 20), recurrence: "yearly")

    expect(analytics.recurring_monthly_total).to eq(100)
  end
end