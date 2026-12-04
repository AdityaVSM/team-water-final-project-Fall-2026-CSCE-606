require "rails_helper"

RSpec.describe InAppDueReminderService do
  let!(:owner) do
    User.create!(
      name: "Reminder Owner",
      email: "reminder-owner@example.com",
      password: "password123"
    )
  end

  let!(:roommate) do
    User.create!(
      name: "Reminder Roommate",
      email: "reminder-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Reminder Home", creator: owner)
  end

  let(:today) { Date.current }
  let(:tomorrow) { today + 1.day }

  before do
    HouseholdMembership.create!(
      user: owner, household: household, role: "admin"
    )
    HouseholdMembership.create!(
      user: roommate, household: household, role: "member"
    )
  end

  def create_chore(due_at:, frequency: "NONE")
    chore = Chore.create!(
      household: household,
      creator: owner,
      title: "Clean the kitchen",
      category: "Cleaning",
      frequency: frequency,
      due_at: due_at
    )
    chore.chore_assignments.create!(user: roommate)
    chore
  end

  def create_bill(status: "pending")
    expense = Expense.create!(
      household: household,
      created_by: owner,
      title: "Electricity",
      amount: 60,
      expense_date: today,
      due_date: tomorrow
    )
    expense.expense_participants.create!(
      user: roommate,
      amount_owed: 60,
      payment_status: status
    )
    expense
  end

  it "notifies assignees about chores due tomorrow" do
    create_chore(due_at: tomorrow.to_time + 12.hours)

    expect {
      described_class.call(today: today)
    }.to change {
      roommate.notifications.where(kind: "chore_due").count
    }.by(1)
  end

  it "does not duplicate reminders when run twice" do
    create_chore(due_at: tomorrow.to_time + 12.hours)

    described_class.call(today: today)

    expect {
      described_class.call(today: today)
    }.not_to change(Notification, :count)
  end

  it "notifies roommates about unpaid bills" do
    create_bill

    expect {
      described_class.call(today: today)
    }.to change {
      roommate.notifications.where(kind: "expense_due").count
    }.by(1)
  end

  it "does not remind roommates who already paid" do
    create_bill(status: "paid")

    expect {
      described_class.call(today: today)
    }.not_to change(Notification, :count)
  end

  it "handles the next occurrence of a recurring chore" do
    create_chore(
      due_at: 7.days.ago,
      frequency: "DAILY"
    )

    expect {
      described_class.call(today: today)
    }.to change {
      roommate.notifications.where(kind: "chore_due").count
    }.by(1)
  end
end
