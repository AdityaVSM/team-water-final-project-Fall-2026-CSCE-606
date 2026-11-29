require "rails_helper"

RSpec.describe "Completed chore history", type: :request do
  let!(:user) do
    User.create!(
      name: "Roommate",
      email: "history-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "History Home", creator: user)
  end

  before do
    HouseholdMembership.create!(
      user: user, household: household, role: "admin"
    )

    post login_path, params: {
      email: user.email,
      password: "password123"
    }
  end

  def make_chore(title:, frequency: "NONE", completed_at: nil)
    chore = Chore.create!(
      household: household,
      creator: user,
      title: title,
      category: "Cleaning",
      frequency: frequency
    )
    chore.chore_assignments.create!(user: user)

    if completed_at
      chore.chore_completions.create!(
        completed_by: user,
        occurrence_on: chore.completion_occurrence_on,
        completed_at: completed_at
      )
    end

    chore
  end

  def card_titles
    Nokogiri::HTML(response.body)
            .css("#all-chores .chore-card-title")
            .map(&:text)
  end

  def completed_history_titles
    Nokogiri::HTML(response.body)
            .css("#all-chores .chore-history-item strong")
            .map { |node| node.text.delete("✓").strip }
  end

  it "shows incomplete and recently completed chores by default" do
    make_chore(title: "Active task")
    make_chore(title: "Recently done", completed_at: 2.days.ago)
    make_chore(title: "Old completed task", completed_at: 10.days.ago)

    get household_chores_path(household)

    expect(card_titles).to include("Active task", "Recently done")
    expect(card_titles).not_to include("Old completed task")
  end

  it "shows completed one-time chores in history" do
    make_chore(title: "Active task")
    make_chore(title: "Recently done", completed_at: 2.days.ago)
    make_chore(title: "Old completed task", completed_at: 10.days.ago)

    get household_chores_path(household), params: { show_completed: "1" }

    expect(completed_history_titles).to include(
      "Recently done",
      "Old completed task"
    )
    expect(completed_history_titles).not_to include("Active task")
  end

  it "keeps recurring chores in the active view" do
    make_chore(
      title: "Weekly cleaning",
      frequency: "WEEKLY",
      completed_at: 10.days.ago
    )

    get household_chores_path(household)

    expect(card_titles).to include("Weekly cleaning")
  end
  it "shows recurring chore completions in history" do
    chore = make_chore(
      title: "Take out recycling",
      frequency: "WEEKLY",
      completed_at: 2.days.ago
    )

    get household_chores_path(household), params: { show_completed: "1" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Take out recycling")
    expect(response.body).to include("Completed by")
    expect(response.body).to include("Weekly")
  end

  it "lists active chores before recently completed chores" do
    make_chore(title: "A completed task", completed_at: 1.day.ago)
    make_chore(title: "Z active task")

    get household_chores_path(household)

    expect(card_titles).to eq([ "Z active task", "A completed task" ])
  end

  it "does not display the placeholder date for unscheduled recurring chores" do
    make_chore(
      title: "Weekly cleaning",
      frequency: "WEEKLY",
      completed_at: 1.day.ago
    )

    get household_chores_path(household), params: { show_completed: "1" }

    expect(response.body).to include("No scheduled due date")
    expect(response.body).not_to include("January 01, 1970")
  end
end
