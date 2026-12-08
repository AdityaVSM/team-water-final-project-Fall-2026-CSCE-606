require "rails_helper"

RSpec.describe HomeHelper, type: :helper do
  describe "#calendar_hour_label" do
    it "formats midnight as 12 AM" do
      expect(helper.calendar_hour_label(0)).to eq("12 AM")
    end

    it "formats morning hours with AM" do
      expect(helper.calendar_hour_label(9)).to eq("9 AM")
    end

    it "formats noon as 12 PM" do
      expect(helper.calendar_hour_label(12)).to eq("12 PM")
    end

    it "formats afternoon hours with PM" do
      expect(helper.calendar_hour_label(15)).to eq("3 PM")
    end
  end

  describe "#calendar_period_title" do
    it "returns month title when period is month" do
      assign(:calendar_period, "month")
      assign(:calendar_month, Date.new(2026, 11, 1))

      expect(helper.calendar_period_title).to eq("November 2026")
    end

    it "returns single day title when period is day and not today" do
      assign(:calendar_period, "day")
      assign(:calendar_date, Date.new(2026, 11, 10))

      expect(helper.calendar_period_title).to eq("Tuesday, November 10, 2026")
    end

    it "returns Today prefix when period is day and is today" do
      assign(:calendar_period, "day")
      assign(:calendar_date, Date.current)

      expect(helper.calendar_period_title).to include("Today — ")
    end

    it "returns formatted week range within same month" do
      assign(:calendar_period, "week")
      assign(:calendar_start, Date.new(2026, 11, 8))
      assign(:calendar_end, Date.new(2026, 11, 14))

      expect(helper.calendar_period_title).to eq("November 8 – 14, 2026")
    end

    it "returns formatted week range across different months in same year" do
      assign(:calendar_period, "week")
      assign(:calendar_start, Date.new(2026, 11, 29))
      assign(:calendar_end, Date.new(2026, 12, 5))

      expect(helper.calendar_period_title).to eq("Nov 29 – Dec 5, 2026")
    end

    it "returns formatted week range across different years" do
      assign(:calendar_period, "week")
      assign(:calendar_start, Date.new(2026, 12, 27))
      assign(:calendar_end, Date.new(2027, 1, 2))

      expect(helper.calendar_period_title).to eq("Dec 27, 2026 – Jan 2, 2027")
    end
  end

  describe "#calendar_nav_prev_params and #calendar_nav_next_params" do
    before do
      assign(:calendar_params, { view: "personal", household_id: "all" })
      assign(:calendar_date, Date.new(2026, 11, 10))
      assign(:calendar_month, Date.new(2026, 11, 1))
    end

    it "steps by 1 day when in day view" do
      assign(:calendar_period, "day")

      expect(helper.calendar_nav_prev_params[:date]).to eq("2026-11-09")
      expect(helper.calendar_nav_next_params[:date]).to eq("2026-11-11")
    end

    it "steps by 1 week when in week view" do
      assign(:calendar_period, "week")

      expect(helper.calendar_nav_prev_params[:date]).to eq("2026-11-03")
      expect(helper.calendar_nav_next_params[:date]).to eq("2026-11-17")
    end

    it "steps by 1 month when in month view" do
      assign(:calendar_period, "month")

      expect(helper.calendar_nav_prev_params[:month]).to eq("2026-10")
      expect(helper.calendar_nav_next_params[:month]).to eq("2026-12")
    end
  end

  describe "#timed_calendar_event?" do
    it "is true for class schedules" do
      item = CalendarService::CalendarItem.new(
        type: :class_schedule,
        start_timestamp: Time.zone.local(2026, 11, 10, 9, 0),
        end_timestamp: Time.zone.local(2026, 11, 10, 10, 0)
      )
      expect(helper.timed_calendar_event?(item)).to be true
    end

    it "is false for expenses and personal events" do
      expense = CalendarService::CalendarItem.new(
        type: :expense,
        start_timestamp: Time.zone.local(2026, 11, 10, 0, 0)
      )
      expect(helper.timed_calendar_event?(expense)).to be false

      personal_event = CalendarService::CalendarItem.new(
        type: :personal_event,
        start_timestamp: Time.zone.local(2026, 11, 10, 0, 0)
      )
      expect(helper.timed_calendar_event?(personal_event)).to be false
    end

    it "is true for chores with non-midnight due time" do
      chore = CalendarService::ChoreOccurrence.new(
        type: :chore,
        start_timestamp: Time.zone.local(2026, 11, 10, 15, 30)
      )
      expect(helper.timed_calendar_event?(chore)).to be true
    end

    it "is false for chores at midnight" do
      chore = CalendarService::ChoreOccurrence.new(
        type: :chore,
        start_timestamp: Time.zone.local(2026, 11, 10, 0, 0),
        end_timestamp: Time.zone.local(2026, 11, 10, 0, 0)
      )
      expect(helper.timed_calendar_event?(chore)).to be false
    end
  end

  describe "#calendar_event_top_offset and #calendar_event_height" do
    it "calculates correct top offset in pixels from midnight" do
      item = CalendarService::CalendarItem.new(
        type: :class_schedule,
        start_timestamp: Time.zone.local(2026, 11, 10, 10, 20),
        end_timestamp: Time.zone.local(2026, 11, 10, 11, 10)
      )
      # 10 * 60 + 20 = 620
      expect(helper.calendar_event_top_offset(item)).to eq(620)
      # 50 minutes duration
      expect(helper.calendar_event_height(item)).to eq(50)
    end
  end

  describe "#layout_timed_events" do
    it "splits overlapping timed events into side-by-side columns" do
      event1 = CalendarService::CalendarItem.new(
        type: :class_schedule,
        start_timestamp: Time.zone.local(2026, 11, 10, 9, 0),
        end_timestamp: Time.zone.local(2026, 11, 10, 10, 0)
      )
      event2 = CalendarService::CalendarItem.new(
        type: :class_schedule,
        start_timestamp: Time.zone.local(2026, 11, 10, 9, 30),
        end_timestamp: Time.zone.local(2026, 11, 10, 10, 30)
      )

      layout = helper.layout_timed_events([ [ event1, "Household 1" ], [ event2, "Household 2" ] ])
      expect(layout.size).to eq(2)
      # Event 1 takes left 0%, width 50%
      expect(layout[0][2]).to eq(0.0)
      expect(layout[0][3]).to eq(50.0)
      # Event 2 takes left 50%, width 50%
      expect(layout[1][2]).to eq(50.0)
      expect(layout[1][3]).to eq(50.0)
    end

    it "gives non-overlapping events 100% width" do
      event1 = CalendarService::CalendarItem.new(
        type: :class_schedule,
        start_timestamp: Time.zone.local(2026, 11, 10, 9, 0),
        end_timestamp: Time.zone.local(2026, 11, 10, 10, 0)
      )
      event2 = CalendarService::CalendarItem.new(
        type: :class_schedule,
        start_timestamp: Time.zone.local(2026, 11, 10, 13, 0),
        end_timestamp: Time.zone.local(2026, 11, 10, 14, 0)
      )

      layout = helper.layout_timed_events([ [ event1, "Household 1" ], [ event2, "Household 2" ] ])
      expect(layout.size).to eq(2)
      expect(layout[0][3]).to eq(100.0)
      expect(layout[1][3]).to eq(100.0)
    end
  end
end
