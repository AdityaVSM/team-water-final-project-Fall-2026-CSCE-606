require "rails_helper"

RSpec.describe "Chore completion calendar integration" do
  let!(:user) do
    User.create!(
      name: "Calendar Roommate",
      email: "completion-calendar@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Calendar Home", creator: user)
  end

  let!(:chore) do
    Chore.create!(
      household: household,
      creator: user,
      title: "Take out the trash",
      category: "Trash",
      frequency: "WEEKLY",
      due_at: Time.zone.local(2026, 11, 29, 10)
    )
  end

  before do
    HouseholdMembership.create!(
      household: household,
      user: user,
      role: "admin"
    )

    chore.chore_assignments.create!(user: user)
  end

  def occurrences
    CalendarService.new.chores_for(
      household,
      from: Time.zone.local(2026, 11, 29).beginning_of_day,
      to: Time.zone.local(2026, 12, 13).end_of_day
    )
  end

  it "shows scheduled occurrences before completion" do
    expect(occurrences.map(&:start_timestamp).map(&:to_date)).to include(
      Date.new(2026, 11, 29),
      Date.new(2026, 12, 6)
    )
  end

  it "hides a completed occurrence but preserves future recurring dates" do
    chore.chore_completions.create!(
      completed_by: user,
      occurrence_on: Date.new(2026, 11, 29),
      completed_at: Time.zone.local(2026, 11, 29, 11)
    )

    dates = occurrences.map(&:start_timestamp).map(&:to_date)

    expect(dates).not_to include(Date.new(2026, 11, 29))
    expect(dates).to include(Date.new(2026, 12, 6))
  end

  it "resets an undated weekly chore in the next week" do
    chore.update!(due_at: nil)

    first_week = Time.zone.local(2026, 11, 29, 12)
    next_week = Time.zone.local(2026, 12, 6, 12)

    first_occurrence = chore.completion_occurrence_on(first_week)

    chore.chore_completions.create!(
      completed_by: user,
      occurrence_on: first_occurrence,
      completed_at: first_week
    )

    expect(chore.completed_for_current_occurrence?(first_week)).to be(true)
    expect(chore.completed_for_current_occurrence?(next_week)).to be(false)
  end
end
