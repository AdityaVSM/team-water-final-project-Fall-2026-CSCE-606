class ChoreCompletion < ApplicationRecord
  belongs_to :chore
  belongs_to :completed_by, class_name: "User"

  validates :occurrence_on, presence: true
  validates :completed_at, presence: true
  validates :chore_id, uniqueness: { scope: :occurrence_on }

  validate :completed_by_is_assigned

  private

  def completed_by_is_assigned
    return if chore.blank? || completed_by.blank?
    return if chore.assignees.exists?(id: completed_by.id)

    errors.add(:completed_by, "must be assigned to this chore")
  end
end
