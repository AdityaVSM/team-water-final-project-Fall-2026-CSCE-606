class ClassSchedule < ApplicationRecord
  belongs_to :user

  validates :start_time, :end_time, presence: true
  validate :end_time_after_start_time

  scope :overlapping, ->(from, to) {
    where("start_time <= ? AND end_time >= ?", to, from)
  }

  def self.import_for_user(user, events)
    return 0 if events.empty?

    records = events.map do |event|
      {
        user_id: user.id,
        start_time: event[:start_time],
        end_time: event[:end_time],
        created_at: Time.current,
        updated_at: Time.current
      }
    end

    transaction do
      user.class_schedules.destroy_all
      insert_all(records)
      user.class_schedules.reset
    end

    records.size
  end

  private

  def end_time_after_start_time
    return if start_time.blank? || end_time.blank?
    return if end_time > start_time

    errors.add(:end_time, "must be after start time")
  end
end
