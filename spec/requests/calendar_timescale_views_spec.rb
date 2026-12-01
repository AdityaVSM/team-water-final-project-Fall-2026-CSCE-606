require "rails_helper"

RSpec.describe "Calendar Timescale Views (Day, Week, Month)", type: :request do
  let!(:user) { User.create!(name: "Test Roommate", email: "roommate@example.com", password: "password123") }
  let!(:household) { Household.create!(name: "College Flat", creator: user) }

  before do
    household.household_memberships.create!(user: user, role: "admin")
    post login_path, params: { email: user.email, password: "password123" }
  end

  describe "Period toggle and options" do
    it "renders Today, 1 Week, and Month toggle options on the calendar page" do
      get calendar_path

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      period_toggle = page.at_css(".dashboard-calendar-period-toggle")
      expect(period_toggle).not_to be_nil
      expect(period_toggle.text).to include("Today")
      expect(period_toggle.text).to include("1 Week")
      expect(period_toggle.text).to include("Month")
    end

    it "defaults to Month view when no period is specified" do
      get calendar_path

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      expect(page.at_css(".dashboard-calendar-grid")).not_to be_nil
      expect(page.at_css(".dashboard-calendar-time-view")).to be_nil
    end
  end

  describe "Day View (Today)" do
    before do
      user.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 10, 20),
        end_time: Time.zone.local(2026, 11, 10, 11, 10)
      )
      household.expenses.create!(
        title: "Wifi bill",
        amount: 50.0,
        due_date: Date.new(2026, 11, 10),
        expense_date: Date.new(2026, 11, 1),
        created_by: user
      )
    end

    it "renders the 24-hour scrollable time grid for a single day" do
      get calendar_path, params: { period: "day", date: "2026-11-10" }

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      expect(page.at_css(".dashboard-calendar-time-view--day")).not_to be_nil
      scroll_container = page.at_css(".dashboard-calendar-time-scroll")
      expect(scroll_container).not_to be_nil
      expect(scroll_container["role"]).to eq("region")

      # Time gutter labels
      gutter = page.at_css(".dashboard-time-gutter")
      expect(gutter.text).to include("12 AM")
      expect(gutter.text).to include("10 AM")
      expect(gutter.text).to include("11 PM")

      # Timed event card
      timed_card = page.at_css(".dashboard-time-event-card")
      expect(timed_card).not_to be_nil
      expect(timed_card.text).to include("Class Hours")
      expect(timed_card.text).to include("10:20 AM - 11:10 AM")
      expect(timed_card["role"]).to eq("button")
      expect(timed_card["tabindex"]).to eq("0")
      expect(timed_card["data-action"]).to include("click->calendar-scroll#toggleCard")
      expect(timed_card["title"]).to include("Class Hours")
      expect(timed_card["title"]).to include("10:20 AM - 11:10 AM")
      # top offset: 10 * 60 + 20 = 620px
      expect(timed_card["style"]).to include("top: 620px")
      # height: 50px
      expect(timed_card["style"]).to include("height: 50px")

      # All-day section for expenses
      allday_section = page.at_css(".dashboard-time-allday-row")
      expect(allday_section).not_to be_nil
      expect(allday_section.text).to include("Wifi bill")
      expect(allday_section.text).to include("$50.00")
    end

    it "navigates previous and next days" do
      get calendar_path, params: { period: "day", date: "2026-11-10" }

      page = Nokogiri::HTML(response.body)
      nav_buttons = page.css(".dashboard-calendar-nav-button")
      expect(nav_buttons[0]["href"]).to include("date=2026-11-09")
      expect(nav_buttons[1]["href"]).to include("date=2026-11-11")
    end
  end

  describe "Week View (1 Week)" do
    before do
      user.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 14, 0),
        end_time: Time.zone.local(2026, 11, 10, 15, 15)
      )
    end

    it "renders 7 day columns in the 24-hour scrollable time grid" do
      get calendar_path, params: { period: "week", date: "2026-11-10" }

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      expect(page.at_css(".dashboard-calendar-time-view--week")).not_to be_nil
      expect(page.at_css(".dashboard-calendar-time-scroll")).not_to be_nil

      day_columns = page.css(".dashboard-time-grid-column")
      expect(day_columns.size).to eq(7)
      expect(day_columns.map { |col| col["data-date"] }).to eq(
        (Date.new(2026, 11, 8)..Date.new(2026, 11, 14)).map(&:iso8601)
      )

      header_days = page.css(".dashboard-time-header-day")
      expect(header_days.size).to eq(7)
      expect(header_days.map { |h| h["data-date"] }).to eq(
        (Date.new(2026, 11, 8)..Date.new(2026, 11, 14)).map(&:iso8601)
      )
      expect(header_days.map { |h| h.at_css(".dashboard-time-header-weekday").text }).to eq(
        %w[Sun Mon Tue Wed Thu Fri Sat]
      )

      # Timed event appears in the week grid
      timed_card = page.at_css(".dashboard-time-event-card")
      expect(timed_card).not_to be_nil
      expect(timed_card.text).to include("Class Hours")
      expect(timed_card.text).to include("2:00 PM - 3:15 PM")
      # top offset: 14 * 60 = 840px
      expect(timed_card["style"]).to include("top: 840px")
      # height: 75px
      expect(timed_card["style"]).to include("height: 75px")
    end

    it "navigates previous and next weeks" do
      get calendar_path, params: { period: "week", date: "2026-11-10" }

      page = Nokogiri::HTML(response.body)
      nav_buttons = page.css(".dashboard-calendar-nav-button")
      expect(nav_buttons[0]["href"]).to include("date=2026-11-03")
      expect(nav_buttons[1]["href"]).to include("date=2026-11-17")
    end
  end

  describe "Today button" do
    it "renders a Today button that links back to current date" do
      get calendar_path, params: { period: "week", date: "2026-11-10" }

      page = Nokogiri::HTML(response.body)
      today_button = page.at_css(".dashboard-calendar-today-button")
      expect(today_button).not_to be_nil
      expect(today_button["href"]).to include("date=#{Date.current.iso8601}")
    end
  end
end
