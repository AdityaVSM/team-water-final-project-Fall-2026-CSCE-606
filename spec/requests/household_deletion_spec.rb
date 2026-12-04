require "rails_helper"

RSpec.describe "Household deletion", type: :request do
  let!(:admin) do
    User.create!(
      name: "Deletion Admin",
      email: "deletion-admin@example.com",
      password: "password123"
    )
  end

  let!(:member) do
    User.create!(
      name: "Deletion Member",
      email: "deletion-member@example.com",
      password: "password123"
    )
  end

  let!(:outsider) do
    User.create!(
      name: "Outsider",
      email: "deletion-outsider@example.com",
      password: "password123"
    )
  end

  let!(:household) do
    Household.create!(
      name: "Deletion Test Household",
      creator: admin
    )
  end

  before do
    household.household_memberships.create!(
      user: admin,
      role: "admin"
    )

    household.household_memberships.create!(
      user: member,
      role: "member"
    )
  end

  def login_as(user)
    post login_path, params: {
      email: user.email,
      password: "password123"
    }
  end

  describe "DELETE /households/:id" do
    it "allows an admin to delete the household" do
      login_as(admin)

      expect {
        delete household_path(household)
      }.to change(Household, :count).by(-1)

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(root_path)

      follow_redirect!
      expect(response.body).to include(
        "Household deleted successfully."
      )
    end

    it "allows a current admin who is not the creator to delete it" do
      household.household_memberships
               .find_by!(user: member)
               .update!(role: "admin")

      household.household_memberships
               .find_by!(user: admin)
               .update!(role: "member")

      login_as(member)

      expect {
        delete household_path(household)
      }.to change(Household, :count).by(-1)
    end

    it "allows the last remaining admin to delete the household" do
      household.household_memberships
               .find_by!(user: member)
               .destroy!

      login_as(admin)

      expect {
        delete household_path(household)
      }.to change(Household, :count).by(-1)
    end

    it "prevents regular members from deleting the household" do
      login_as(member)

      expect {
        delete household_path(household)
      }.not_to change(Household, :count)

      expect(response).to redirect_to(
        household_rules_path(household)
      )

      follow_redirect!
      expect(response.body).to include(
        "Only an admin can delete the household."
      )
    end

    it "prevents outsiders from deleting the household" do
      login_as(outsider)

      expect {
        delete household_path(household)
      }.not_to change(Household, :count)

      expect(response).to have_http_status(:not_found)
    end

    it "requires authentication" do
      expect {
        delete household_path(household)
      }.not_to change(Household, :count)

      expect(response).to redirect_to(login_path)
    end

    it "removes memberships without deleting user accounts" do
      login_as(admin)

      expect {
        delete household_path(household)
      }.to change(HouseholdMembership, :count).by(-2)
       .and change(User, :count).by(0)

      expect(User.exists?(admin.id)).to be(true)
      expect(User.exists?(member.id)).to be(true)
    end

    it "preserves other households and their memberships" do
      other_household = Household.create!(
        name: "Other Household",
        creator: admin
      )

      other_household.household_memberships.create!(
        user: admin,
        role: "admin"
      )

      login_as(admin)
      delete household_path(household)

      expect(Household.exists?(other_household.id)).to be(true)
      expect(other_household.admin?(admin)).to be(true)
    end

    it "invalidates the deleted household's invitation code" do
      invite_code = household.invite_code

      login_as(admin)
      delete household_path(household)

      expect(
        Household.find_by(invite_code: invite_code)
      ).to be_nil
    end
  end

  describe "Delete Household controls" do
    it "shows the delete button and confirmation to admins" do
      login_as(admin)
      get household_rules_path(household)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Danger Zone")

      form = Nokogiri::HTML(response.body)
                     .at_css(".household-danger-zone form")

      expect(form).to be_present
      expect(form["data-turbo-confirm"]).to include(
        "cannot be undone"
      )
    end

    it "hides deletion controls from regular members" do
      login_as(member)
      get household_rules_path(household)

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Danger Zone")
      expect(response.body).not_to include("Delete Household")
    end
  end
end
