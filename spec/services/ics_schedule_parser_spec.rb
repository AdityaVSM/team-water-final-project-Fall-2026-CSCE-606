require "rails_helper"

RSpec.describe IcsScheduleParser do
  describe ".parse" do
    it "returns an empty array for blank or empty content" do
      expect(described_class.parse("")).to eq([])
      expect(described_class.parse(nil)).to eq([])
    end

    it "parses single non-recurring VEVENTs" do
      ics = <<~ICS
        BEGIN:VCALENDAR
        VERSION:2.0
        PRODID:-//Test//EN
        BEGIN:VEVENT
        DTSTART:20261110T090000Z
        DTEND:20261110T100000Z
        SUMMARY:CSCE 606 Software Engineering
        END:VEVENT
        END:VCALENDAR
      ICS

      events = described_class.parse(ics)
      expect(events.size).to eq(1)
      expect(events.first[:start_time]).to eq(Time.utc(2026, 11, 10, 9, 0, 0))
      expect(events.first[:end_time]).to eq(Time.utc(2026, 11, 10, 10, 0, 0))
    end

    it "parses recurring Howdy-style weekly class schedules with RRULE" do
      ics = <<~ICS
        BEGIN:VCALENDAR
        VERSION:2.0
        PRODID:-//Ellucian//Banner Student//EN
        BEGIN:VEVENT
        UID:CSCE-606-600@tamu.edu
        DTSTART;TZID=America/Chicago:20260901T091000
        DTEND;TZID=America/Chicago:20260901T100000
        RRULE:FREQ=WEEKLY;UNTIL=20260915T235959Z;BYDAY=TU,TH
        SUMMARY:CSCE 606 600 - Software Engineering
        LOCATION:HRBB 124
        END:VEVENT
        END:VCALENDAR
      ICS

      events = described_class.parse(ics)
      # TU 9/1, TH 9/3, TU 9/8, TH 9/10, TU 9/15 -> 5 meetings
      expect(events.size).to eq(5)
      expect(events.map { |e| e[:start_time].strftime("%Y-%m-%d %H:%M") }).to eq([
        "2026-09-01 09:10",
        "2026-09-03 09:10",
        "2026-09-08 09:10",
        "2026-09-10 09:10",
        "2026-09-15 09:10"
      ])
    end

    it "respects EXDATE exceptions for holidays" do
      ics = <<~ICS
        BEGIN:VCALENDAR
        VERSION:2.0
        BEGIN:VEVENT
        DTSTART;TZID=America/Chicago:20261123T100000
        DTEND;TZID=America/Chicago:20261123T110000
        RRULE:FREQ=WEEKLY;UNTIL=20261128T235959Z;BYDAY=MO,WE,FR
        EXDATE;TZID=America/Chicago:20261127T100000
        SUMMARY:CSCE 629 Analysis of Algorithms
        END:VEVENT
        END:VCALENDAR
      ICS

      events = described_class.parse(ics)
      # Mon 11/23, Wed 11/25, Fri 11/27 (excluded) -> 2 meetings
      dates = events.map { |e| e[:start_time].to_date }
      expect(dates).to include(Date.new(2026, 11, 23), Date.new(2026, 11, 25))
      expect(dates).not_to include(Date.new(2026, 11, 27))
    end

    it "handles line unfolding and UTF-8 BOM" do
      ics = "\xEF\xBB\xBFBEGIN:VCALENDAR\r\n" \
            "BEGIN:VEVENT\r\n" \
            "DTSTART:20261102T14\r\n" \
            " 0000Z\r\n" \
            "DTEND:20261102T15\r\n" \
            " 1500Z\r\n" \
            "SUMMARY:Very Long Course Title That Spans\r\n" \
            "  Multiple Folded Lines In RFC 5545\r\n" \
            "END:VEVENT\r\n" \
            "END:VCALENDAR\r\n"

      events = described_class.parse(ics)
      expect(events.size).to eq(1)
      expect(events.first[:start_time]).to eq(Time.utc(2026, 11, 2, 14, 0, 0))
      expect(events.first[:end_time]).to eq(Time.utc(2026, 11, 2, 15, 15, 0))
    end
  end
end
