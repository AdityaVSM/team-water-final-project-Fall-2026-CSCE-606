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

Given("{string} has uploaded a class schedule from {int}:{int} to {int}:{int} on {string}") do |email, h1, m1, h2, m2, date_str|
  user = User.find_by!(email: email)
  date = Date.parse(date_str)
  user.class_schedules.create!(
    start_time: Time.zone.local(date.year, date.month, date.day, h1, m1),
    end_time: Time.zone.local(date.year, date.month, date.day, h2, m2)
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
  visible_items = page.css(".dashboard-calendar-item--class_schedule:not([hidden])")
  expect(visible_items).to be_empty
  expect(page.css("#dashboard-main.hide-class-schedules")).to be_present
end

When("I navigate to month {string} with class schedules toggled back on") do |month_str|
  get "/calendar", view: "personal", month: month_str, show_classes: "1"
end

When("I attempt to upload a class schedule without choosing a file") do
  post "/calendar/upload_schedule"
  follow_redirect! if last_response.redirect?
end

Then("I should see an alert {string}") do |msg|
  expect(last_response.body).to include(msg)
end

Then("I should see an alert containing {string}") do |snippet|
  expect(last_response.body).to include(snippet)
end

Then("I should see a notice {string}") do |msg|
  expect(last_response.body).to include(msg)
end

When("I attempt to upload a non-ics file named {string}") do |fname|
  file = Rack::Test::UploadedFile.new(StringIO.new("invalid text"), "text/plain", original_filename: fname)
  post "/calendar/upload_schedule", schedule_file: file
  follow_redirect! if last_response.redirect?
end

When("I attempt to upload an empty .ics file") do
  file = Rack::Test::UploadedFile.new(StringIO.new(""), "text/calendar", original_filename: "empty.ics")
  post "/calendar/upload_schedule", schedule_file: file
  follow_redirect! if last_response.redirect?
end

When("I attempt to upload an .ics file containing no events") do
  ics = "BEGIN:VCALENDAR\nVERSION:2.0\nEND:VCALENDAR"
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "no_events.ics")
  post "/calendar/upload_schedule", schedule_file: file
  follow_redirect! if last_response.redirect?
end

When("I attempt to upload an oversized .ics file") do
  tempfile = Tempfile.new([ "huge", ".ics" ])
  tempfile.write("X" * (5.megabytes + 10))
  tempfile.rewind
  file = Rack::Test::UploadedFile.new(tempfile.path, "text/calendar", original_filename: "huge.ics")
  post "/calendar/upload_schedule", schedule_file: file
  tempfile.close!
  follow_redirect! if last_response.redirect?
end

When("I attempt to upload an .ics file with malformed dates") do
  ics = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    BEGIN:VEVENT
    DTSTART:MALFORMED_DATE
    DTEND:20261110T100000Z
    SUMMARY:Broken Date
    END:VEVENT
    END:VCALENDAR
  ICS
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "bad_date.ics")
  post "/calendar/upload_schedule", schedule_file: file
  follow_redirect! if last_response.redirect?
end

When("I attempt to upload an .ics file with unsupported recurrence {string}") do |rrule|
  ics = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    BEGIN:VEVENT
    DTSTART:20261110T090000Z
    DTEND:20261110T100000Z
    RRULE:#{rrule}
    SUMMARY:Unsupported Recurrence
    END:VEVENT
    END:VCALENDAR
  ICS
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "unsupported.ics")
  post "/calendar/upload_schedule", schedule_file: file
  follow_redirect! if last_response.redirect?
end

Then("{string} should still have a class schedule on {string}") do |email, date_str|
  user = User.find_by!(email: email)
  date = Date.parse(date_str)
  exists = user.class_schedules.any? { |cs| cs.start_time.to_date == date }
  expect(exists).to be true
end

When("I clear my uploaded class schedule") do
  delete "/calendar/clear_schedule"
  follow_redirect! if last_response.redirect?
end

Then("{string} should have no class schedules") do |email|
  user = User.find_by!(email: email)
  expect(user.class_schedules.count).to eq(0)
end

When("I upload a bi-weekly .ics class schedule for Mondays starting {string}") do |_start_date_str|
  ics = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    BEGIN:VEVENT
    DTSTART;TZID=America/Chicago:20261102T130000
    DTEND;TZID=America/Chicago:20261102T140000
    RRULE:FREQ=WEEKLY;INTERVAL=2;UNTIL=20261130T235959Z;BYDAY=MO
    SUMMARY:Bi-weekly Seminar
    END:VEVENT
    END:VCALENDAR
  ICS
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "biweekly.ics")
  post "/calendar/upload_schedule", schedule_file: file, view: "personal", month: "2026-11"
  follow_redirect! if last_response.redirect?
end

Then("I should see class hours on {string} and {string}") do |d1, d2|
  get "/calendar", view: "personal", month: "2026-11"
  page = Nokogiri::HTML(last_response.body)
  cell1 = page.at_css("[aria-label*='#{Date.parse(d1).strftime('%B %-d, %Y')}']")
  cell2 = page.at_css("[aria-label*='#{Date.parse(d2).strftime('%B %-d, %Y')}']")
  expect(cell1.text).to include("Class Hours")
  expect(cell2.text).to include("Class Hours")
end

Then("I should not see class hours on {string} or {string}") do |d1, d2|
  get "/calendar", view: "personal", month: "2026-11"
  page = Nokogiri::HTML(last_response.body)
  cell1 = page.at_css("[aria-label*='#{Date.parse(d1).strftime('%B %-d, %Y')}']")
  cell2 = page.at_css("[aria-label*='#{Date.parse(d2).strftime('%B %-d, %Y')}']")
  expect(cell1.text).not_to include("Class Hours")
  expect(cell2.text).not_to include("Class Hours")
end

When("I view my personal calendar in {string} view on {string}") do |period, date_str|
  get "/calendar", view: "personal", period: period, date: date_str
end

Then("I should see the day view header for {string}") do |hdr|
  expect(last_response.body).to include(hdr)
end

Then("I should see timed class hours in the day view") do
  page = Nokogiri::HTML(last_response.body)
  expect(page.css(".dashboard-time-event-card.dashboard-calendar-item--class_schedule")).to be_present
end

Then("I should see 7 day columns in the week view") do
  page = Nokogiri::HTML(last_response.body)
  expect(page.css(".dashboard-time-grid-column").size).to eq(7)
end

Then("I should see timed class hours in the week view") do
  page = Nokogiri::HTML(last_response.body)
  expect(page.css(".dashboard-time-event-card.dashboard-calendar-item--class_schedule")).to be_present
end

When("I navigate to the calendar with period {string} and date {string}") do |period, date_str|
  get "/calendar", view: "personal", period: period, date: date_str
end

Then("the previous day link should target {string}") do |date_str|
  page = Nokogiri::HTML(last_response.body)
  prev_link = page.at_css("a[aria-label*='Previous'], .dashboard-calendar-nav-button:first-of-type")
  expect(prev_link["href"]).to include(date_str)
end

Then("the next day link should target {string}") do |date_str|
  page = Nokogiri::HTML(last_response.body)
  next_link = page.at_css("a[aria-label*='Next'], .dashboard-calendar-nav-button:last-of-type")
  expect(next_link["href"]).to include(date_str)
end

Then("the previous week link should target {string}") do |date_str|
  page = Nokogiri::HTML(last_response.body)
  prev_link = page.at_css("a[aria-label*='Previous'], .dashboard-calendar-nav-button:first-of-type")
  expect(prev_link["href"]).to include(date_str)
end

Then("the next week link should target {string}") do |date_str|
  page = Nokogiri::HTML(last_response.body)
  next_link = page.at_css("a[aria-label*='Next'], .dashboard-calendar-nav-button:last-of-type")
  expect(next_link["href"]).to include(date_str)
end

Then("the previous month link should target {string}") do |month_str|
  page = Nokogiri::HTML(last_response.body)
  prev_link = page.at_css("a[aria-label*='Previous'], .dashboard-calendar-nav-button:first-of-type")
  expect(prev_link["href"]).to include(month_str)
end

Then("the next month link should target {string}") do |month_str|
  page = Nokogiri::HTML(last_response.body)
  next_link = page.at_css("a[aria-label*='Next'], .dashboard-calendar-nav-button:last-of-type")
  expect(next_link["href"]).to include(month_str)
end

When("I attempt to upload an .ics file with DTEND before DTSTART") do
  ics = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    BEGIN:VEVENT
    DTSTART:20261110T100000Z
    DTEND:20261110T090000Z
    SUMMARY:Invalid Dates
    END:VEVENT
    END:VCALENDAR
  ICS
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "invalid_end.ics")
  post "/calendar/upload_schedule", schedule_file: file
  follow_redirect! if last_response.redirect?
end

When("I upload a schedule for Mondays and Wednesdays with Wednesday {string} excluded") do |exdate_str|
  date = Date.parse(exdate_str)
  ex_ts = "#{date.strftime('%Y%m%d')}T091000"
  ics = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    BEGIN:VEVENT
    DTSTART;TZID=America/Chicago:20261102T091000
    DTEND;TZID=America/Chicago:20261102T100000
    RRULE:FREQ=WEEKLY;UNTIL=20261116T235959Z;BYDAY=MO,WE
    EXDATE;TZID=America/Chicago:#{ex_ts}
    SUMMARY:Class with Exdate
    END:VEVENT
    END:VCALENDAR
  ICS
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "exdate.ics")
  post "/calendar/upload_schedule", schedule_file: file, view: "personal", month: "2026-11"
  follow_redirect! if last_response.redirect?
end

Then("I should see class hours on {string}") do |date_str|
  get "/calendar", view: "personal", month: "2026-11"
  page = Nokogiri::HTML(last_response.body)
  cell = page.at_css("[aria-label*='#{Date.parse(date_str).strftime('%B %-d, %Y')}']")
  expect(cell.text).to include("Class Hours")
end

Then("I should not see class hours on {string}") do |date_str|
  get "/calendar", view: "personal", month: "2026-11"
  page = Nokogiri::HTML(last_response.body)
  cell = page.at_css("[aria-label*='#{Date.parse(date_str).strftime('%B %-d, %Y')}']")
  expect(cell.text).not_to include("Class Hours")
end

When("I upload a single class event with duration of 50 minutes on {string}") do |date_str|
  date = Date.parse(date_str)
  start_ts = "#{date.strftime('%Y%m%d')}T110000Z"
  ics = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    BEGIN:VEVENT
    DTSTART:#{start_ts}
    DURATION:PT50M
    SUMMARY:Single Class
    END:VEVENT
    END:VCALENDAR
  ICS
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "single.ics")
  post "/calendar/upload_schedule", schedule_file: file, view: "personal", month: "2026-11"
  follow_redirect! if last_response.redirect?
end

When("I upload a daily class schedule with interval 2 on {string}") do |date_str|
  date = Date.parse(date_str)
  start_ts = "#{date.strftime('%Y%m%d')}T080000Z"
  ics = <<~ICS
    BEGIN:VCALENDAR
    VERSION:2.0
    BEGIN:VEVENT
    DTSTART:#{start_ts}
    DTEND:#{date.strftime('%Y%m%d')}T090000Z
    RRULE:FREQ=DAILY;INTERVAL=2;COUNT=3
    SUMMARY:Every 2 Days Class
    END:VEVENT
    END:VCALENDAR
  ICS
  file = Rack::Test::UploadedFile.new(StringIO.new(ics), "text/calendar", original_filename: "daily.ics")
  post "/calendar/upload_schedule", schedule_file: file, view: "personal", month: "2026-11"
  follow_redirect! if last_response.redirect?
end

When("I view my personal calendar in {string} view") do |period|
  get "/calendar", view: "personal", period: period
end

Then("I should see today in the calendar period title") do
  expect(last_response.body).to include("Today")
end

Then("I should see multiple event clusters in the day view") do
  page = Nokogiri::HTML(last_response.body)
  cards = page.css(".dashboard-time-event-card.dashboard-calendar-item--class_schedule")
  expect(cards.size).to be >= 2
end

Then("I should see a cross-month week header") do
  expect(last_response.body).to include("–")
end
