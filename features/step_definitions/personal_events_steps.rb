Given("a personal event household with two roommates") do
  @event_owner = User.create!(
    name: "Alice",
    email: "personal-alice@example.com",
    password: "password123"
  )

  @event_roommate = User.create!(
    name: "Bob",
    email: "personal-bob@example.com",
    password: "password123"
  )

  @event_outsider = User.create!(
    name: "Outsider",
    email: "personal-outsider@example.com",
    password: "password123"
  )

  @event_household = Household.create!(
    name: "Personal Event House",
    creator: @event_owner
  )

  @event_household.household_memberships.create!(
    user: @event_owner,
    role: "admin"
  )

  @event_household.household_memberships.create!(
    user: @event_roommate,
    role: "member"
  )

  step 'I am logged in as "personal-alice@example.com"'
end

When("I create a private personal event") do
  post personal_events_path, personal_event: {
    title: "Study Session",
    description: "Prepare for exams",
    event_date: Date.current.to_s,
    visibility: "private"
  }

  @personal_event = PersonalEvent.find_by(title: "Study Session")
end

Given("I have created a private personal event") do
  step "I create a private personal event"
  expect(@personal_event).not_to be_nil
end

When("I create a shared personal event") do
  post personal_events_path, personal_event: {
    title: "Movie Night",
    description: "Watch a movie together",
    event_date: Date.current.to_s,
    visibility: "shared",
    household_id: @event_household.id,
    attendee_ids: [ @event_roommate.id ]
  }

  @personal_event = PersonalEvent.find_by(title: "Movie Night")
end

Given("I have created a shared personal event") do
  step "I create a shared personal event"
  expect(@personal_event).not_to be_nil
end

Then("the personal event should be saved privately") do
  expect(@personal_event).not_to be_nil
  expect(@personal_event.visibility).to eq("private")
  expect(@personal_event.household_id).to be_nil
  expect(@personal_event.attendees).to be_empty
end

Then("I should be able to view my personal event") do
  get personal_event_path(@personal_event)

  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Study Session")
end

Then("the selected roommate should be invited") do
  expect(@personal_event).not_to be_nil
  expect(@personal_event.attendees).to include(@event_roommate)
end

Then("the roommate should be able to view the event") do
  step 'I am logged in as "personal-bob@example.com"'

  get personal_event_path(@personal_event)

  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Movie Night")
end

When("I try to share an event without selecting a roommate") do
  @events_before = PersonalEvent.count

  post personal_events_path, personal_event: {
    title: "Unshared Event",
    event_date: Date.current.to_s,
    visibility: "shared",
    household_id: @event_household.id,
    attendee_ids: []
  }
end

When("I try to share an event with an outsider") do
  @events_before = PersonalEvent.count

  post personal_events_path, personal_event: {
    title: "Outsider Event",
    event_date: Date.current.to_s,
    visibility: "shared",
    household_id: @event_household.id,
    attendee_ids: [ @event_outsider.id ]
  }
end

Then("the personal event should not be created") do
  expect(last_response.status).to eq(422)
  expect(PersonalEvent.count).to eq(@events_before)
end

When("I update my personal event") do
  patch personal_event_path(@personal_event), personal_event: {
    title: "Updated Study Session",
    description: "Revised preparation plan",
    event_date: Date.current.to_s,
    visibility: "private"
  }
end

Then("the personal event should contain the updated details") do
  expect(last_response).to be_redirect

  @personal_event.reload

  expect(@personal_event.title).to eq("Updated Study Session")
  expect(@personal_event.description).to eq("Revised preparation plan")
end

When("I delete my personal event") do
  delete personal_event_path(@personal_event)
end

Then("the personal event should be removed") do
  expect(last_response).to be_redirect
  expect(PersonalEvent.exists?(@personal_event.id)).to be(false)
end

When("the invited roommate tries to edit or delete the event") do
  step 'I am logged in as "personal-bob@example.com"'

  get edit_personal_event_path(@personal_event)
  expect(last_response).to be_redirect

  patch personal_event_path(@personal_event), personal_event: {
    title: "Unauthorized Update",
    visibility: "shared",
    household_id: @event_household.id,
    event_date: Date.current.to_s,
    attendee_ids: [ @event_roommate.id ]
  }
  expect(last_response).to be_redirect

  delete personal_event_path(@personal_event)
  expect(last_response).to be_redirect
end

Then("the personal event should remain unchanged") do
  expect(PersonalEvent.exists?(@personal_event.id)).to be(true)
  expect(@personal_event.reload.title).to eq("Movie Night")
end

When("an outsider tries to view the personal event") do
  step 'I am logged in as "personal-outsider@example.com"'

  @personal_event_access_denied = false

  begin
    get personal_event_path(@personal_event)
  rescue ActiveRecord::RecordNotFound
    @personal_event_access_denied = true
  end
end

Then("the personal event should not be accessible") do
  expect(
    @personal_event_access_denied || last_response.status == 404
  ).to be(true)
end

When("I open the new personal event form") do
  get new_personal_event_path
end

Then("the personal event creation form should appear") do
  expect(last_response.status).to eq(200)
  expect(Nokogiri::HTML(last_response.body).at_css(
    'form[action="/personal_events"]'
  )).not_to be_nil
end

When("I open its edit page") do
  get edit_personal_event_path(@personal_event)
end

Then("the personal event edit form should appear") do
  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Study Session")
end

When("I submit a personal event without a title") do
  @personal_event_count_before = PersonalEvent.count

  post personal_events_path, personal_event: {
    title: "",
    event_date: Date.current.to_s,
    visibility: "private"
  }
end

Then("the invalid personal event should not be saved") do
  expect(last_response.status).to eq(422)
  expect(PersonalEvent.count).to eq(@personal_event_count_before)
end

When("I remove the title from my personal event") do
  patch personal_event_path(@personal_event), personal_event: {
    title: "",
    event_date: Date.current.to_s,
    visibility: "private"
  }
end

Then("the existing personal event should keep its original title") do
  expect(last_response.status).to eq(422)
  expect(@personal_event.reload.title).to eq("Study Session")
end

When("I change the shared event to private") do
  patch personal_event_path(@personal_event), personal_event: {
    title: "Movie Night",
    event_date: Date.current.to_s,
    visibility: "private",
    household_id: @event_household.id,
    attendee_ids: [ @event_roommate.id ]
  }
end

Then("the event should no longer be shared with roommates") do
  expect(last_response).to be_redirect

  @personal_event.reload
  expect(@personal_event.visibility).to eq("private")
  expect(@personal_event.household_id).to be_nil
  expect(@personal_event.attendees).to be_empty
end
