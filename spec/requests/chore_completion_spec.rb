require "rails_helper"

RSpec.describe "Chore completion", type: :request do
  let!(:creator) do
    User.create!(
      name: "Admin",
      email: "completion-admin@example.com",
      password: "password123"
    )
  end

  let!(:roommate) do
    User.create!(
      name: "Roommate",
      email: "completion-roommate@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(name: "Completion Home", creator: creator)
  end

  let!(:chore) do
    Chore.create!(
      household: household,
      creator: creator,
      title: "Take out the trash",
      category: "Trash",
      frequency: "NONE"
    )
  end

  before do
    HouseholdMembership.create!(
      household: household, user: creator, role: "admin"
    )
    HouseholdMembership.create!(
      household: household, user: roommate, role: "member"
    )
  end

  def sign_in(user)
    post login_path, params: {
      email: user.email,
      password: "password123"
    }
  end

  it "allows an assigned roommate to complete a chore" do
    chore.chore_assignments.create!(user: roommate)
    sign_in(roommate)

    expect {
      patch complete_household_chore_path(household, chore)
    }.to change(ChoreCompletion, :count).by(1)

    completion = chore.chore_completions.last

    expect(completion.completed_by).to eq(roommate)
    expect(response).to redirect_to(
      household_chores_path(household, anchor: "all-chores")
    )
  end

  it "allows either assigned roommate to complete the whole chore" do
    chore.chore_assignments.create!(user: creator)
    chore.chore_assignments.create!(user: roommate)

    sign_in(roommate)
    patch complete_household_chore_path(household, chore)

    expect(chore.chore_completions.count).to eq(1)
    expect(chore.chore_completions.last.completed_by).to eq(roommate)
  end

  it "does not allow an unassigned admin to complete a chore" do
    chore.chore_assignments.create!(user: roommate)
    sign_in(creator)

    expect {
      patch complete_household_chore_path(household, chore)
    }.not_to change(ChoreCompletion, :count)

    expect(response).to have_http_status(:forbidden)
  end

  it "prevents duplicate completion records" do
    chore.chore_assignments.create!(user: roommate)
    sign_in(roommate)

    patch complete_household_chore_path(household, chore)

    expect {
      patch complete_household_chore_path(household, chore)
    }.not_to change(ChoreCompletion, :count)
  end

  it "requires login" do
    chore.chore_assignments.create!(user: roommate)

    patch complete_household_chore_path(household, chore)

    expect(response).to redirect_to(login_path)
    expect(ChoreCompletion.count).to eq(0)
  end

  it "allows a new completion for the next recurring occurrence" do
    travel_to Time.zone.local(2026, 11, 29, 12) do
      chore.update!(
        frequency: "WEEKLY",
        due_at: Time.zone.local(2026, 11, 29, 9)
      )
      chore.chore_assignments.create!(user: roommate)

      sign_in(roommate)
      patch complete_household_chore_path(household, chore)

      expect(chore.chore_completions.count).to eq(1)
    end

    travel_to Time.zone.local(2026, 12, 6, 12) do
      patch complete_household_chore_path(household, chore)

      expect(chore.chore_completions.count).to eq(2)
      expect(chore.chore_completions.pluck(:occurrence_on).uniq.size).to eq(2)
    end
  end

  it "removes a completed chore from Pending but keeps its completion card" do
    travel_to Time.zone.local(2026, 11, 29, 12) do
      chore.update!(due_at: Time.zone.local(2026, 11, 29, 9))
      chore.chore_assignments.create!(user: roommate)

      sign_in(roommate)
      patch complete_household_chore_path(household, chore)
      get household_chores_path(household)

      expect(response).to have_http_status(:ok)

      page = Nokogiri::HTML(response.body)

      pending_titles = page.css(".chore-schedule-item .chore-schedule-title")
                           .map(&:text)

      expect(pending_titles).not_to include("Take out the trash")

      card = page.at_css("#chore-#{chore.id}")

      expect(card).not_to be_nil
      expect(card.text).to include("Completed by")
    end
  end

end
