When("I upload an .ics class schedule for November 2026") do
  ics_content = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    PRODID:-//Ellucian//Banner Student//EN
    BEGIN:VEVENT
    UID:CSCE-606-600@tamu.edu
    DTSTART;TZID=America/Chicago:20261102T091000
    DTEND;TZID=America/Chicago:20261102T100000
    RRULE:FREQ=WEEKLY;UNTIL=20261116T235959Z;BYDAY=MO,WE
    SUMMARY:CSCE 606 600 - Software Engineering
    LOCATION:HRBB 124
    END:VEVENT
    END:VCALENDAR
  ICS

  uploaded_file = Rack::Test::UploadedFile.new(
    StringIO.new(ics_content),
    "text/calendar",
    original_filename: "my_schedule.ics"
  )

  post "/calendar/upload_schedule", schedule_file: uploaded_file, view: "personal", month: "2026-11"
  follow_redirect! if last_response.redirect?
end

Then("I should see {string} on my personal calendar") do |text|
  get "/calendar", view: "personal", month: "2026-11"
  expect(last_response.body).to include(text)
end

Then("I should not see course codes like {string} on the calendar") do |course_code|
  expect(last_response.body).not_to include(course_code)
end

Given("{string} has uploaded a class schedule from 9:10 to 10:00 on {string}") do |email, date_str|
  user = User.find_by!(email: email)
  date = Date.parse(date_str)
  user.class_schedules.create!(
    start_time: Time.zone.local(date.year, date.month, date.day, 9, 10),
    end_time: Time.zone.local(date.year, date.month, date.day, 10, 0)
  )
end

When("I view the household calendar for {string} for {string}") do |household_name, month_str|
  household = Household.find_by!(name: household_name)
  get "/calendar", view: "household", household_id: household.id, month: month_str
end

Then("I should see {string} on the household calendar") do |text|
  expect(last_response.body).to include(text)
end

When("I view my personal calendar for {string} with class schedules toggled off") do |month_str|
  get "/calendar", view: "personal", month: month_str, show_classes: "0"
end

Then("I should not see {string} on the calendar") do |_text|
  page = Nokogiri::HTML(last_response.body)
  expect(page.css(".dashboard-calendar-item--class_schedule")).to be_empty
end
