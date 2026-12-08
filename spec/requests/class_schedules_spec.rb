require "rails_helper"

RSpec.describe "Class Schedules Upload & Management", type: :request do
  let!(:user) { User.create!(name: "Alice", email: "alice@example.com", password: "password123") }
  let!(:household) { Household.create!(name: "Water House", creator: user) }

  before do
    household.household_memberships.create!(user: user, role: "member")
  end

  def login
    post login_path, params: { email: user.email, password: "password123" }
  end

  describe "POST /calendar/upload_schedule" do
    it "requires authentication" do
      post upload_class_schedule_path
      expect(response).to redirect_to(login_path)
    end

    it "rejects missing file with alert" do
      login
      post upload_class_schedule_path
      expect(response).to redirect_to(calendar_path)
      follow_redirect!
      expect(response.body).to include("Please select an .ics file to upload.")
    end

    it "rejects non-ics file with alert" do
      login
      txt_file = Rack::Test::UploadedFile.new(StringIO.new("hello"), "text/plain", original_filename: "schedule.txt")
      post upload_class_schedule_path, params: { schedule_file: txt_file }
      expect(response).to redirect_to(calendar_path)
      follow_redirect!
      expect(response.body).to include("Invalid file type. Please upload a .ics calendar file.")
    end

    it "rejects file with no valid calendar events" do
      login
      empty_ics = Rack::Test::UploadedFile.new(StringIO.new("BEGIN:VCALENDAR\nEND:VCALENDAR"), "text/calendar", original_filename: "empty.ics")
      post upload_class_schedule_path, params: { schedule_file: empty_ics }
      expect(response).to redirect_to(calendar_path)
      follow_redirect!
      expect(response.body).to include("No valid class schedule events found in the uploaded file.")
    end

    it "rejects files exceeding the 5MB size limit" do
      login
      tempfile = Tempfile.new([ "huge", ".ics" ])
      tempfile.write("X" * (5.megabytes + 10))
      tempfile.rewind
      large_file = Rack::Test::UploadedFile.new(tempfile.path, "text/calendar", original_filename: "huge.ics")

      post upload_class_schedule_path, params: { schedule_file: large_file }
      tempfile.close!
      expect(response).to redirect_to(calendar_path)
      follow_redirect!
      expect(response.body).to include("File is too large. Maximum allowed size is 5 MB.")
    end

    it "rejects empty files with a meaningful message" do
      login
      empty_file = Rack::Test::UploadedFile.new(StringIO.new(""), "text/calendar", original_filename: "zero.ics")
      post upload_class_schedule_path, params: { schedule_file: empty_file }
      expect(response).to redirect_to(calendar_path)
      follow_redirect!
      expect(response.body).to include("The uploaded file is empty.")
    end

    it "handles malformed date data and displays a meaningful error without deleting existing schedule" do
      login
      existing = user.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 2, 9, 0),
        end_time: Time.zone.local(2026, 11, 2, 10, 0)
      )

      malformed_ics = <<~ICS
        BEGIN:VCALENDAR
        VERSION:2.0
        BEGIN:VEVENT
        DTSTART:MALFORMED_TIMESTAMP
        DTEND:20261102T100000Z
        SUMMARY:Bad Date
        END:VEVENT
        END:VCALENDAR
      ICS

      bad_file = Rack::Test::UploadedFile.new(StringIO.new(malformed_ics), "text/calendar", original_filename: "bad.ics")
      post upload_class_schedule_path, params: { schedule_file: bad_file }
      expect(response).to redirect_to(calendar_path)
      follow_redirect!
      expect(response.body).to include("Malformed calendar data")
      # Existing schedule is preserved
      expect(user.reload.class_schedules).to contain_exactly(existing)
    end

    it "handles unsupported recurrence frequencies and displays a meaningful error without deleting existing schedule" do
      login
      existing = user.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 2, 9, 0),
        end_time: Time.zone.local(2026, 11, 2, 10, 0)
      )

      unsupported_ics = <<~ICS
        BEGIN:VCALENDAR
        VERSION:2.0
        BEGIN:VEVENT
        DTSTART:20261102T090000Z
        DTEND:20261102T100000Z
        RRULE:FREQ=YEARLY
        SUMMARY:Yearly Class
        END:VEVENT
        END:VCALENDAR
      ICS

      file = Rack::Test::UploadedFile.new(StringIO.new(unsupported_ics), "text/calendar", original_filename: "yearly.ics")
      post upload_class_schedule_path, params: { schedule_file: file }
      expect(response).to redirect_to(calendar_path)
      follow_redirect!
      expect(response.body).to include("Unsupported recurrence rule in .ics file")
      expect(user.reload.class_schedules).to contain_exactly(existing)
    end

    it "successfully parses Howdy ics file and imports class hours without storing the file" do
      login
      ics_content = <<~ICS
        BEGIN:VCALENDAR
        VERSION:2.0
        PRODID:-//Ellucian//Banner Student//EN
        BEGIN:VEVENT
        UID:CSCE-606@tamu.edu
        DTSTART;TZID=America/Chicago:20261102T091000
        DTEND;TZID=America/Chicago:20261102T100000
        RRULE:FREQ=WEEKLY;UNTIL=20261116T235959Z;BYDAY=MO,WE
        SUMMARY:CSCE 606 600 - Software Engineering
        LOCATION:HRBB 124
        END:VEVENT
        END:VCALENDAR
      ICS

      uploaded_file = Rack::Test::UploadedFile.new(StringIO.new(ics_content), "text/calendar", original_filename: "howdy_schedule.ics")

      expect {
        post upload_class_schedule_path, params: { schedule_file: uploaded_file, view: "personal" }
      }.to change(user.class_schedules, :count).by(5) # 5 class meetings

      expect(response).to redirect_to(calendar_path(view: "personal", month: "2026-11"))
      follow_redirect!
      expect(response.body).to include("Successfully imported 5 class occurrences to your schedule.")
      # Must NOT display class code or details
      expect(response.body).to include("Class Hours")
      expect(response.body).not_to include("CSCE 606")
      expect(response.body).not_to include("Software Engineering")
    end
  end

  describe "DELETE /calendar/clear_schedule" do
    it "clears all uploaded class schedules for current user" do
      login
      user.class_schedules.create!(
        start_time: Time.zone.local(2026, 11, 2, 9, 10),
        end_time: Time.zone.local(2026, 11, 2, 10, 0)
      )

      expect {
        delete clear_class_schedule_path, params: { view: "personal", month: "2026-11" }
      }.to change(user.class_schedules, :count).from(1).to(0)

      expect(response).to redirect_to(calendar_path(view: "personal", month: "2026-11"))
      follow_redirect!
      expect(response.body).to include("Cleared your uploaded class schedule.")
    end
  end
end
