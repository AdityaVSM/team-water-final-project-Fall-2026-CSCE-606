require "rails_helper"

RSpec.describe Household, "dependent data deletion", type: :model do
  let!(:admin) do
    User.create!(
      name: "Cleanup Admin",
      email: "cleanup-admin@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(
      name: "Cleanup Household",
      creator: admin
    )
  end

  before do
    household.household_memberships.create!(
      user: admin,
      role: "admin"
    )
  end

  it "deletes chores belonging to the household" do
    chore = household.chores.create!(
      title: "Clean kitchen",
      creator: admin,
      frequency: "NONE",
      category: "Kitchen"
    )

    household.destroy!

    expect(Chore.exists?(chore.id)).to be(false)
  end

  it "deletes expenses and expense participants" do
    expense = household.expenses.create!(
      title: "Electricity",
      amount: 100,
      expense_date: Date.current,
      created_by: admin
    )

    expense.split_equally
    participant_ids = expense.expense_participants.pluck(:id)

    expect(participant_ids).not_to be_empty

    household.destroy!

    expect(Expense.exists?(expense.id)).to be(false)
    expect(
      ExpenseParticipant.where(id: participant_ids)
    ).to be_empty
  end

  it "deletes rules, votes and revision history" do
    rule = household.rules.create!(
      title: "Quiet hours",
      description: "Keep noise low after 10 PM",
      category: "General",
      status: "proposed",
      created_by: admin
    )

    rule_id = rule.id
    expect(rule.rule_votes).not_to be_empty
    expect(rule.rule_revisions).not_to be_empty

    household.destroy!

    expect(Rule.exists?(rule_id)).to be(false)
    expect(RuleVote.where(rule_id: rule_id)).to be_empty
    expect(RuleRevision.where(rule_id: rule_id)).to be_empty
  end

  it "deletes household inventory" do
    item = household.inventory_items.create!(
      name: "Dish soap",
      room: "kitchen",
      quantity: 2,
      low_stock_threshold: 1
    )

    household.destroy!

    expect(InventoryItem.exists?(item.id)).to be(false)
  end

  it "deletes shared personal events but preserves private events" do
    shared_event = PersonalEvent.create!(
      title: "Household dinner",
      creator: admin,
      household: household,
      event_date: Date.current,
      visibility: "shared"
    )

    private_event = PersonalEvent.create!(
      title: "Personal appointment",
      creator: admin,
      event_date: Date.current,
      visibility: "private"
    )

    household.destroy!

    expect(PersonalEvent.exists?(shared_event.id)).to be(false)
    expect(PersonalEvent.exists?(private_event.id)).to be(true)
  end
end
