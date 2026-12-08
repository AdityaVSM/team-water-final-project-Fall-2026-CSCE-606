class ShoppingItem < ApplicationRecord
  CATEGORIES = %w[Groceries Cleaning Toiletries Household Other].freeze

  belongs_to :household
  belongs_to :inventory_item, optional: true
  belongs_to :added_by, class_name: "User"
  belongs_to :purchased_by, class_name: "User", optional: true

  enum :priority, { low: 0, normal: 1, high: 2 }, validate: true

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: 100 }
  # The same name may be on the list twice only when each restocks a different inventory item.
  validates :name, uniqueness: { scope: %i[household_id inventory_item_id], case_sensitive: false,
                                 conditions: -> { where(purchased_at: nil) },
                                 message: "is already on the shopping list" },
                   if: -> { purchased_at.nil? }
  validates :quantity, numericality: { only_integer: true, greater_than_or_equal_to: 1,
                                       less_than_or_equal_to: InventoryItem::MAX_QUANTITY }
  validates :category, inclusion: { in: CATEGORIES }
  validate :inventory_item_in_same_household

  before_validation :link_matching_inventory_item, on: :create

  scope :to_buy, -> { where(purchased_at: nil).order(priority: :desc, created_at: :asc) }
  scope :purchased, -> { where.not(purchased_at: nil).order(purchased_at: :desc) }

  # Records the buyer and how many were bought, and restocks the linked inventory item, if any.
  # Returns false if a roommate already bought it.
  def purchase!(user, bought = quantity)
    with_lock do
      next false if purchased_at?

      update!(quantity: bought, purchased_by: user, purchased_at: Time.current)
      inventory_item&.with_lock do
        inventory_item.update!(quantity: [ inventory_item.quantity + quantity, InventoryItem::MAX_QUANTITY ].min)
        InventoryActivity.log_changes(inventory_item, user, "restocked")
      end
      true
    end
  end

  private

  # A typed item restocks the inventory item with the same name, when there is exactly one.
  def link_matching_inventory_item
    return if inventory_item || household.nil? || name.blank?

    matches = household.inventory_items.where("lower(name) = ?", name.downcase).limit(2).to_a
    self.inventory_item = matches.first if matches.one?
  end

  def inventory_item_in_same_household
    return if inventory_item.nil? || inventory_item.household_id == household_id

    errors.add(:inventory_item, "must belong to this household")
  end
end
