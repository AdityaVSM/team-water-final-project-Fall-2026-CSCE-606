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

    describe "time zone preservation and Daylight Saving Time (DST)" do
      it "preserves original time zone and local class time across DST transition" do
        # In US in 2026, DST ends on Sunday, November 1, 2026 (CDT -> CST)
        # Class at 09:10 America/Chicago on Tuesdays across late Oct - early Nov 2026
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART;TZID=America/Chicago:20261027T091000
          DTEND;TZID=America/Chicago:20261027T100000
          RRULE:FREQ=WEEKLY;UNTIL=20261110T235959Z;BYDAY=TU
          SUMMARY:CSCE 606 DST Test
          END:VEVENT
          END:VCALENDAR
        ICS

        events = described_class.parse(ics)
        expect(events.size).to eq(3)

        # Before DST (CDT, UTC-5): Tuesday Oct 27
        expect(events[0][:start_time].to_date).to eq(Date.new(2026, 10, 27))
        expect(events[0][:start_time].hour).to eq(9)
        expect(events[0][:start_time].min).to eq(10)
        expect(events[0][:start_time].time_zone.name).to eq("America/Chicago")
        expect(events[0][:start_time].formatted_offset).to eq("-05:00")

        # After DST (CST, UTC-6): Tuesday Nov 3
        expect(events[1][:start_time].to_date).to eq(Date.new(2026, 11, 3))
        expect(events[1][:start_time].hour).to eq(9)
        expect(events[1][:start_time].min).to eq(10)
        expect(events[1][:start_time].time_zone.name).to eq("America/Chicago")
        expect(events[1][:start_time].formatted_offset).to eq("-06:00")

        # After DST (CST, UTC-6): Tuesday Nov 10
        expect(events[2][:start_time].to_date).to eq(Date.new(2026, 11, 10))
        expect(events[2][:start_time].hour).to eq(9)
        expect(events[2][:start_time].min).to eq(10)
        expect(events[2][:start_time].time_zone.name).to eq("America/Chicago")
        expect(events[2][:start_time].formatted_offset).to eq("-06:00")
      end
    end

    describe "recurrence frequency and interval handling" do
      it "handles INTERVAL for bi-weekly classes (alternate weeks)" do
        # Alternate Mondays: Nov 2, (skip Nov 9), Nov 16, (skip Nov 23), Nov 30
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART;TZID=America/Chicago:20261102T130000
          DTEND;TZID=America/Chicago:20261102T140000
          RRULE:FREQ=WEEKLY;INTERVAL=2;UNTIL=20261201T235959Z;BYDAY=MO
          SUMMARY:Bi-weekly Seminar
          END:VEVENT
          END:VCALENDAR
        ICS

        events = described_class.parse(ics)
        dates = events.map { |e| e[:start_time].to_date }
        expect(dates).to eq([
          Date.new(2026, 11, 2),
          Date.new(2026, 11, 16),
          Date.new(2026, 11, 30)
        ])
        expect(dates).not_to include(Date.new(2026, 11, 9), Date.new(2026, 11, 23))
      end

      it "handles FREQ=DAILY with INTERVAL" do
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART:20261101T080000Z
          DTEND:20261101T090000Z
          RRULE:FREQ=DAILY;INTERVAL=3;COUNT=4
          SUMMARY:Every 3 Days
          END:VEVENT
          END:VCALENDAR
        ICS

        events = described_class.parse(ics)
        dates = events.map { |e| e[:start_time].to_date }
        expect(dates).to eq([
          Date.new(2026, 11, 1),
          Date.new(2026, 11, 4),
          Date.new(2026, 11, 7),
          Date.new(2026, 11, 10)
        ])
      end

      it "rejects unsupported recurrence frequencies with UnsupportedRecurrenceError" do
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART:20261101T080000Z
          DTEND:20261101T090000Z
          RRULE:FREQ=MONTHLY;BYMONTHDAY=1
          SUMMARY:Monthly Meeting
          END:VEVENT
          END:VCALENDAR
        ICS

        expect {
          described_class.parse(ics)
        }.to raise_error(IcsScheduleParser::UnsupportedRecurrenceError, /Unsupported recurrence frequency 'MONTHLY'/)
      end

      it "rejects missing FREQ with UnsupportedRecurrenceError" do
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART:20261101T080000Z
          DTEND:20261101T090000Z
          RRULE:INTERVAL=2;BYDAY=MO
          SUMMARY:Missing Freq
          END:VEVENT
          END:VCALENDAR
        ICS

        expect {
          described_class.parse(ics)
        }.to raise_error(IcsScheduleParser::UnsupportedRecurrenceError, /missing FREQ parameter/)
      end

      it "rejects invalid non-positive INTERVAL" do
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART:20261101T080000Z
          DTEND:20261101T090000Z
          RRULE:FREQ=WEEKLY;INTERVAL=0
          SUMMARY:Zero Interval
          END:VEVENT
          END:VCALENDAR
        ICS

        expect {
          described_class.parse(ics)
        }.to raise_error(IcsScheduleParser::UnsupportedRecurrenceError, /INTERVAL must be a positive integer/)
      end
    end

    describe "malformed date and time handling" do
      it "raises InvalidFormatError when DTSTART is invalid or unparseable" do
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART:INVALID_TIME_FORMAT
          DTEND:20261101T090000Z
          SUMMARY:Bad Date
          END:VEVENT
          END:VCALENDAR
        ICS

        expect {
          described_class.parse(ics)
        }.to raise_error(IcsScheduleParser::InvalidFormatError, /Invalid or unparseable DTSTART/)
      end

      it "raises InvalidFormatError when DTEND is before DTSTART" do
        ics = <<~ICS
          BEGIN:VCALENDAR
          VERSION:2.0
          BEGIN:VEVENT
          DTSTART:20261101T100000Z
          DTEND:20261101T090000Z
          SUMMARY:End Before Start
          END:VEVENT
          END:VCALENDAR
        ICS

        expect {
          described_class.parse(ics)
        }.to raise_error(IcsScheduleParser::InvalidFormatError, /DTEND .* must be after DTSTART/)
      end
    end
  end
end
