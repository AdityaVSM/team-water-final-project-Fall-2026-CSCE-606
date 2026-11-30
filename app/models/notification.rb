class Notification < ApplicationRecord
  KINDS = %w[
    chore_assigned
    chore_due
    expense_due
    low_inventory
  ].freeze

  belongs_to :user
  belongs_to :household

  validates :kind, presence: true, inclusion: { in: KINDS }
  validates :title, presence: true, length: { maximum: 150 }
  validates :message, presence: true

  validate :recipient_belongs_to_household

  scope :unread, -> { where(read_at: nil) }
  scope :recent_first, -> { order(created_at: :desc, id: :desc) }

  def read?
    read_at.present?
  end

  def mark_as_read!
    update!(read_at: Time.current) unless read?
  end

  private

  def recipient_belongs_to_household
    return if user.blank? || household.blank?
    return if household.users.exists?(id: user.id)

    errors.add(:user, "must belong to the household")
  end
end
