Given("a registered user for password recovery") do
  ActionMailer::Base.deliveries.clear

  @recovery_user = User.create!(
    name: "Recovery User",
    email: "password-recovery@example.com",
    password: "oldpassword123"
  )
end

When("the user opens the password recovery page") do
  get new_password_reset_path

  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Forgot your password?")
end

When("requests a password reset using their registered email") do
  post password_reset_path, email: @recovery_user.email

  expect(last_response).to be_redirect
end

Then("the user should receive a password reset email") do
  email = ActionMailer::Base.deliveries.find do |message|
    message.to.include?(@recovery_user.email)
  end

  expect(email).not_to be_nil
  expect(email.subject).to eq("Reset your Roommate OS password")
end

When("the user requests a password reset using an unknown email") do
  post password_reset_path, email: "unknown-recovery@example.com"
end

Then("no password recovery email should be sent") do
  expect(ActionMailer::Base.deliveries).to be_empty
end

Then("the response should not disclose whether the account exists") do
  expect(last_response).to be_redirect

  follow_redirect!

  expect(last_response.body).to include("If an account exists")
end

When("the user opens a valid password reset link") do
  @recovery_token = @recovery_user.password_reset_token

  get edit_password_reset_path(token: @recovery_token)

  expect(last_response.status).to eq(200)
  expect(last_response.body).to include("Create a new password")
end

When("submits a valid new password") do
  patch password_reset_path(token: @recovery_token),
        user: {
          password: "newpassword123",
          password_confirmation: "newpassword123"
        }

  expect(last_response).to be_redirect
end

Then("the user's password should be updated") do
  expect(
    @recovery_user.reload.authenticate("newpassword123")
  ).to eq(@recovery_user)

  expect(
    @recovery_user.authenticate("oldpassword123")
  ).to be_falsey
end

Then("the used password reset token should become invalid") do
  expect(
    User.find_by_password_reset_token(@recovery_token)
  ).to be_nil
end

When("the user submits mismatched reset passwords") do
  patch password_reset_path(
    token: @recovery_user.password_reset_token
  ), user: {
    password: "newpassword123",
    password_confirmation: "differentpassword123"
  }
end

Then("the password reset should be rejected") do
  expect(last_response.status).to eq(422)
end

Then("the user's original password should remain valid") do
  expect(
    @recovery_user.reload.authenticate("oldpassword123")
  ).to eq(@recovery_user)
end

When("the user opens an invalid password reset link") do
  get edit_password_reset_path(token: "invalid-recovery-token")
end

Then("the user should be redirected to password recovery") do
  expect(last_response).to be_redirect

  follow_redirect!

  expect(last_request.path).to eq(new_password_reset_path)
end
