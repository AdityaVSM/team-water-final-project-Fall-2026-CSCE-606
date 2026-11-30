class ClassSchedule < ApplicationRecord
  belongs_to :user

  validates :start_time, :end_time, presence: true
  validate :end_time_after_start_time

  scope :overlapping, ->(from, to) {
    where("start_time <= ? AND end_time >= ?", to, from)
  }

  def self.import_for_user(user, events)
    return 0 if events.blank?

    # Validate each schedule event before touching the database
    instances = events.map do |event|
      user.class_schedules.build(
        start_time: event[:start_time],
        end_time: event[:end_time]
      ).tap do |schedule|
        unless schedule.valid?
          raise ActiveRecord::RecordInvalid.new(schedule)
        end
      end
    end

    transaction do
      user.class_schedules.destroy_all
      records = instances.map do |schedule|
        {
          user_id: user.id,
          start_time: schedule.start_time,
          end_time: schedule.end_time,
          created_at: Time.current,
          updated_at: Time.current
        }
      end
      insert_all(records)
      user.class_schedules.reset
    end

    instances.size
  end

  private

  def end_time_after_start_time
    return if start_time.blank? || end_time.blank?
    return if end_time > start_time

    errors.add(:end_time, "must be after start time")
  end
end
