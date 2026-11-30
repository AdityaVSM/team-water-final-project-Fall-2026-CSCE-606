require "rails_helper"

RSpec.describe "Calendar category filters", type: :request do
  let!(:user) { User.create!(name: "Calendar User", email: "filters@example.com", password: "password123") }
  let!(:other) { User.create!(name: "Other", email: "other-filters@example.com", password: "password123") }
  let!(:household) { Household.create!(name: "Filter Home", creator: user) }
  let!(:expense) do
    household.expenses.create!(title: "Unpaid utilities", amount: 50, expense_date: "2026-11-01",
                              due_date: "2026-11-12", created_by: user)
  end
  let!(:personal) do
    PersonalEvent.create!(title: "Private study time", creator: user, visibility: "private", event_date: "2026-11-12")
  end

  before do
    household.household_memberships.create!(user: user)
    household.household_memberships.create!(user: other)
    household.events.create!(name: "Shared dinner", creator: user, recurring: "NONE",
                             start_timestamp: Time.zone.parse("2026-11-12 18:00"),
                             end_timestamp: Time.zone.parse("2026-11-12 19:00"))
    chore = household.chores.create!(title: "Assigned cleanup", creator: user, frequency: "NONE",
                                     due_at: Time.zone.parse("2026-11-12 17:00"))
    chore.chore_assignments.create!(user: user)
    other_chore = household.chores.create!(title: "Other cleanup", creator: other, frequency: "NONE",
                                           due_at: Time.zone.parse("2026-11-12 16:00"))
    other_chore.chore_assignments.create!(user: other)
    post login_path, params: { email: user.email, password: "password123" }
  end

  def items
    Nokogiri::HTML(response.body).css(".dashboard-calendar-item").text
  end

  it "includes expenses and personal events by default" do
    get calendar_path, params: { month: "2026-11" }
    expect(response).to have_http_status(:ok)
    expect(items).to include("Unpaid utilities", "Private study time", "Shared dinner", "Assigned cleanup")
    expect(items).not_to include("Other cleanup")
  end

  it "maps bills to expense records and preserves their detail links" do
    get calendar_path, params: { month: "2026-11", categories: [ "bill" ] }
    expect(items).to include("Unpaid utilities")
    expect(items).not_to include("Private study time", "Shared dinner", "Assigned cleanup")
    expect(response.body).to include(household_expense_path(household, expense))
  end

  it "includes both household events and visible personal events under Events" do
    get calendar_path, params: { month: "2026-11", categories: [ "event" ] }
    expect(items).to include("Private study time", "Shared dinner")
    expect(items).not_to include("Unpaid utilities", "Assigned cleanup")
    expect(response.body).to include(personal_event_path(personal))
  end

  it "combines category selection with the household view" do
    get calendar_path, params: { month: "2026-11", categories: [ "chore" ], view: "household", household_id: household.id }
    expect(items).to include("Assigned cleanup", "Other cleanup")
    expect(items).not_to include("Shared dinner", "Unpaid utilities", "Private study time")
  end

  it "preserves categories, household and view across month navigation and Today" do
    get calendar_path, params: { month: "2026-11", categories: [ "bill", "chore" ], view: "household", household_id: household.id }
    document = Nokogiri::HTML(response.body)
    links = document.css('a[aria-label="Next month"], a[aria-label="Previous month"]').to_a
    links += document.css("a").select { |link| link.text == "Today" }
    expect(links.size).to eq(3)
    links.each do |link|
      query = Rack::Utils.parse_nested_query(URI.parse(link["href"]).query)
      expect(query).to include("categories" => [ "bill", "chore" ], "view" => "household", "household_id" => household.id.to_s)
      get link["href"]
      expect(response).to have_http_status(:ok)
    end
    form = document.at_css("form.dashboard-calendar-filters")
    expect(form.css('input[name="categories[]"][checked]').map { |input| input["value"] }).to eq([ "bill", "chore" ])
    expect(form.at_css('input[name="household_id"]')["value"]).to eq(household.id.to_s)
  end

  it "allows no categories and resets only categories with Show all" do
    get calendar_path, params: { month: "2026-11", categories: [ "" ], view: "household", household_id: household.id }
    expect(items).to be_empty
    expect(response.body).to include("No calendar items match")
    document = Nokogiri::HTML(response.body)
    query = Rack::Utils.parse_nested_query(URI.parse(document.at_css('a[aria-label="Next month"]')["href"]).query)
    expect(query["categories"]).to eq([ "" ])
    show_all = document.css("a").find { |link| link.text == "Show all" }
    get show_all["href"]
    expect(items).to include("Unpaid utilities", "Other cleanup")
    expect(response.body).to include("Household calendar")
  end

  it "does not allow category filters to bypass household membership" do
    outsider_home = Household.create!(name: "Restricted", creator: other)
    get calendar_path, params: { month: "2026-11", categories: [ "bill" ], household_id: outsider_home.id }
    expect(response).to have_http_status(:not_found)
  end
end
