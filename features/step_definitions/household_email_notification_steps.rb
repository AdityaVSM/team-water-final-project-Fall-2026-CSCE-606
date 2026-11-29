Before("@notification_delivery") do
  @previous_job_adapter = ActiveJob::Base.queue_adapter
  ActiveJob::Base.queue_adapter = :inline
  ActionMailer::Base.deliveries.clear
end

After("@notification_delivery") do
  ActiveJob::Base.queue_adapter = @previous_job_adapter
  ActionMailer::Base.deliveries.clear
end

Given("a household for notification delivery testing") do
  @notification_admin = User.create!(
    name: "Notification Admin",
    email: "notification-admin@example.com",
    password: "password123"
  )

  @notification_member = User.create!(
    name: "Notification Member",
    email: "notification-member@example.com",
    password: "password123"
  )

  @notification_household = Household.create!(
    name: "Notification House",
    creator: @notification_admin
  )

  @notification_household.household_memberships.create!(
    user: @notification_admin,
    role: "admin"
  )

  @notification_household.household_memberships.create!(
    user: @notification_member,
    role: "member"
  )

  step 'I am logged in as "notification-admin@example.com"'
end

When("the notification admin creates a shared expense") do
  post household_expenses_path(@notification_household),
       expense: {
         title: "Electricity Bill",
         amount: "80.00",
         expense_date: Date.current.to_s,
         due_date: (Date.current + 7).to_s
       },
       split_type: "equal",
       selected_members: [
         @notification_admin.id.to_s,
         @notification_member.id.to_s
       ]

  expect(last_response).to be_redirect
  expect(
    @notification_household.expenses.find_by(title: "Electricity Bill")
  ).not_to be_nil
end

Then("the roommate should receive a new expense email") do
  mail = ActionMailer::Base.deliveries.find do |message|
    message.to.include?(@notification_member.email) &&
      message.subject.include?("New shared expense")
  end

  expect(mail).not_to be_nil
  expect(mail.subject).to include("Electricity Bill")
  expect(mail.body.decoded).to include("Electricity Bill")
end

When("the notification admin assigns a chore to a roommate") do
  post household_chores_path(@notification_household),
       chore: {
         title: "Clean Shared Kitchen",
         description: "Wipe counters and clean the sink",
         category: "Kitchen",
         frequency: "NONE",
         due_at: (Time.current + 1.day).iso8601,
         assignee_ids: [ @notification_member.id.to_s ]
       }

  expect(last_response).to be_redirect
  expect(
    @notification_household.chores.find_by(title: "Clean Shared Kitchen")
  ).not_to be_nil
end

Then("the roommate should receive a chore assignment email") do
  mail = ActionMailer::Base.deliveries.find do |message|
    message.to.include?(@notification_member.email) &&
      message.subject.include?("New chore assignment")
  end

  expect(mail).not_to be_nil
  expect(mail.subject).to include("Clean Shared Kitchen")
  expect(mail.body.decoded).to include("Clean Shared Kitchen")
end

When("the notification admin proposes a household rule") do
  post household_rules_path(@notification_household),
       rule: {
         title: "Quiet Evenings",
         category: "Noise & Quiet Hours",
         description: "Keep noise low after 10 PM"
       }

  expect(last_response).to be_redirect
  expect(
    @notification_household.rules.find_by(title: "Quiet Evenings")
  ).not_to be_nil
end

Then("the roommate should receive a rule proposal email") do
  mail = ActionMailer::Base.deliveries.find do |message|
    message.to.include?(@notification_member.email) &&
      message.subject.include?("New household rule proposed")
  end

  expect(mail).not_to be_nil
  expect(mail.subject).to include("Quiet Evenings")
  expect(mail.body.decoded).to include("Quiet Evenings")
end

When("a new roommate joins the notification household") do
  @joining_user = User.create!(
    name: "New Notification Roommate",
    email: "notification-new@example.com",
    password: "password123"
  )

  step 'I am logged in as "notification-new@example.com"'

  post join_household_path,
       invite_code: @notification_household.invite_code

  expect(last_response).to be_redirect
  expect(
    @notification_household.users.reload
  ).to include(@joining_user)
end

Then("the existing members should receive joining emails") do
  recipients = ActionMailer::Base.deliveries
                                  .flat_map(&:to)

  expect(recipients).to include(
    @notification_admin.email,
    @notification_member.email
  )

  emails = ActionMailer::Base.deliveries.select do |message|
    message.subject.include?("New roommate joined")
  end

  expect(emails.length).to eq(2)

  emails.each do |mail|
    expect(mail.body.decoded).to include("Notification House")
  end
end
