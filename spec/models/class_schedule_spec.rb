require "rails_helper"

RSpec.describe ClassSchedule, type: :model do
  let(:user) { User.create!(name: "Student", email: "student@example.com", password: "password123") }

  describe "validations" do
    it "is valid with user, start_time, and end_time" do
      schedule = described_class.new(
        user: user,
        start_time: Time.zone.local(2026, 11, 10, 9, 0),
        end_time: Time.zone.local(2026, 11, 10, 10, 0)
      )
      expect(schedule).to be_valid
    end

    it "requires start_time and end_time" do
      schedule = described_class.new(user: user)
      expect(schedule).not_to be_valid
      expect(schedule.errors[:start_time]).to be_present
      expect(schedule.errors[:end_time]).to be_present
    end

    it "requires end_time to be greater than start_time" do
      schedule = described_class.new(
        user: user,
        start_time: Time.zone.local(2026, 11, 10, 10, 0),
        end_time: Time.zone.local(2026, 11, 10, 9, 0)
      )
      expect(schedule).not_to be_valid
      expect(schedule.errors[:end_time]).to include("must be after start time")
    end
  end

  describe ".import_for_user" do
    it "clears previous schedule and imports new occurrences" do
      described_class.create!(
        user: user,
        start_time: Time.zone.local(2026, 11, 1, 9, 0),
        end_time: Time.zone.local(2026, 11, 1, 10, 0)
      )

      new_events = [
        { start_time: Time.zone.local(2026, 11, 10, 9, 0), end_time: Time.zone.local(2026, 11, 10, 10, 0) },
        { start_time: Time.zone.local(2026, 11, 12, 9, 0), end_time: Time.zone.local(2026, 11, 12, 10, 0) }
      ]

      count = described_class.import_for_user(user, new_events)
      expect(count).to eq(2)
      expect(user.reload.class_schedules.count).to eq(2)
      expect(user.class_schedules.pluck(:start_time)).to contain_exactly(
        Time.zone.local(2026, 11, 10, 9, 0),
        Time.zone.local(2026, 11, 12, 9, 0)
      )
    end

    it "returns 0 when events array is empty" do
      expect(described_class.import_for_user(user, [])).to eq(0)
    end

    it "validates events and does not remove existing schedule when any event is invalid" do
      existing = described_class.create!(
        user: user,
        start_time: Time.zone.local(2026, 11, 1, 9, 0),
        end_time: Time.zone.local(2026, 11, 1, 10, 0)
      )

      invalid_events = [
        { start_time: Time.zone.local(2026, 11, 10, 9, 0), end_time: Time.zone.local(2026, 11, 10, 10, 0) },
        { start_time: Time.zone.local(2026, 11, 12, 10, 0), end_time: Time.zone.local(2026, 11, 12, 9, 0) } # end before start
      ]

      expect {
        described_class.import_for_user(user, invalid_events)
      }.to raise_error(ActiveRecord::RecordInvalid, /must be after start time/)

      # Existing schedule is completely preserved
      expect(user.reload.class_schedules).to contain_exactly(existing)
    end
  end
end
