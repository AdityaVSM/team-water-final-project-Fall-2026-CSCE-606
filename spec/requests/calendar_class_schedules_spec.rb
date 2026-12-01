require "rails_helper"

RSpec.describe "Calendar Class Schedules Display", type: :request do
  let!(:alice) { User.create!(name: "Alice", email: "alice@example.com", password: "password123") }
  let!(:bob) { User.create!(name: "Bob", email: "bob@example.com", password: "password123") }
  let!(:household) { Household.create!(name: "Shared House", creator: alice) }

  before do
    household.household_memberships.create!(user: alice, role: "admin")
    household.household_memberships.create!(user: bob, role: "member")
  end

  def login_as(user)
    post login_path, params: { email: user.email, password: "password123" }
  end

  describe "Personal Calendar View" do
    before do
      # Alice has class Nov 10, 2026 from 9:00 AM to 10:00 AM
      alice.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )
    end

    it "displays 'Class Hours' without class code or course name" do
      login_as(alice)
      get calendar_path, params: { view: "personal", month: "2026-11" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Class Hours")
      expect(response.body).to include("9:00 AM - 10:00 AM")
      expect(response.body).not_to include("CSCE")
    end

    it "does not display Bob's class hours on Alice's personal calendar" do
      bob.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 12, 14, 0),
        end_time: Time.zone.local(2026, 11, 12, 15, 0)
      )

      login_as(alice)
      get calendar_path, params: { view: "personal", month: "2026-11" }

      expect(response).to have_http_status(:ok)
      # On Nov 12, Alice should not see Bob's classes
      expect(response.body).not_to include("2:00 PM - 3:00 PM")
      expect(response.body).not_to include("Class Hours - Bob")
    end
  end

  describe "Household Calendar View" do
    it "displays 'Class Hours - Alice' when only one roommate has class" do
      alice.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )

      login_as(bob)
      get calendar_path, params: { view: "household", household_id: household.id, month: "2026-11" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Class Hours - Alice")
      expect(response.body).to include("9:00 AM - 10:00 AM")
    end

    it "displays 'Class Hours - Alice, Bob' when two roommates share the same class hours" do
      # Both Alice and Bob have class Nov 10, 2026 from 9:00 AM to 10:00 AM
      alice.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )
      bob.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )

      login_as(alice)
      get calendar_path, params: { view: "household", household_id: household.id, month: "2026-11" }

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      items = page.css(".dashboard-calendar-item--class_schedule")
      expect(items.size).to eq(1)
      expect(items.first.text).to include("Class Hours - Alice, Bob")
    end

    it "displays separate entries when roommates have different class hours on the same day" do
      alice.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )
      bob.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 14, 0),
        end_time: Time.zone.local(2026, 11, 10, 15, 15)
      )

      login_as(alice)
      get calendar_path, params: { view: "household", household_id: household.id, month: "2026-11" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Class Hours - Alice")
      expect(response.body).to include("Class Hours - Bob")
      expect(response.body).to include("9:00 AM - 10:00 AM")
      expect(response.body).to include("2:00 PM - 3:15 PM")
    end

    it "includes class schedules in household calendar JSON API" do
      alice.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )

      login_as(bob)
      get "/households/#{household.id}/calendar", params: {
        from: "2026-11-01T00:00:00Z",
        to: "2026-11-30T23:59:59Z"
      }

      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)
      class_items = data["items"].select { |i| i["type"] == "class_schedule" }
      expect(class_items.size).to eq(1)
      expect(class_items.first["name"]).to eq("Class Hours - Alice")
    end

    it "does not duplicate class schedules when user belongs to multiple households and views all households" do
      second_household = Household.create!(name: "Second Flat", creator: alice)
      second_household.household_memberships.create!(user: alice, role: "admin")

      alice.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )

      login_as(alice)
      get calendar_path, params: { view: "household", month: "2026-11" }

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      items = page.css(".dashboard-calendar-item--class_schedule")
      expect(items.size).to eq(1)
      expect(items.first.text).to include("Class Hours - Alice")
    end
  end

  describe "Class Schedule Visibility Toggle" do
    before do
      alice.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )
    end

    it "renders the toggle switch beside the upload button" do
      login_as(alice)
      get calendar_path, params: { month: "2026-11" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("class-schedule-toggle")
      expect(response.body).to include("toggle-class-schedule")
      expect(response.body).to include("Imported Schedules")
      expect(response.body).to include("Imported schedule")
      expect(response.body).to include("open-upload-schedule-btn")
      expect(response.body).to include("Upload Schedule (.ics)")
    end

    it "hides class schedules when show_classes=0 is passed in personal view" do
      login_as(alice)
      get calendar_path, params: { view: "personal", show_classes: "0", month: "2026-11" }

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      # Main container has the CSS hide class
      expect(page.css("#dashboard-main.hide-class-schedules")).to be_present
      # Toggle switch is unchecked
      expect(page.css("#toggle-class-schedule[checked]")).to be_empty
      # Elements are rendered in the DOM with hidden attribute so turning toggle on reveals them without re-fetching
      class_items = page.css(".dashboard-calendar-item--class_schedule")
      expect(class_items).to be_present
      class_items.each do |item|
        expect(item.has_attribute?("hidden")).to be true
        expect(item["aria-hidden"]).to eq("true")
      end
    end

    it "hides class schedules when show_classes=0 is passed in household view" do
      login_as(alice)
      get calendar_path, params: { view: "household", show_classes: "0", month: "2026-11" }

      expect(response).to have_http_status(:ok)
      page = Nokogiri::HTML(response.body)
      expect(page.css("#dashboard-main.hide-class-schedules")).to be_present
      expect(page.css("#toggle-class-schedule[checked]")).to be_empty
      class_items = page.css(".dashboard-calendar-item--class_schedule")
      expect(class_items).to be_present
      class_items.each do |item|
        expect(item.has_attribute?("hidden")).to be true
        expect(item["aria-hidden"]).to eq("true")
      end
    end
  end
end
