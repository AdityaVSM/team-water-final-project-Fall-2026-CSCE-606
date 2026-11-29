class InAppNotificationDispatcher
  def self.chore_assigned(chore:, actor:, recipient_ids: nil)
    recipients = chore.assignees.distinct
    recipients = recipients.where(id: recipient_ids) unless recipient_ids.nil?

    recipients.each do |recipient|
      next if recipient.id == actor.id
      next unless chore.household.users.exists?(id: recipient.id)

      Notification.create!(
        user: recipient,
        household: chore.household,
        kind: "chore_assigned",
        title: "New chore assigned",
        message: "You've been assigned \"#{chore.title}\"."
      )
    end
  end

  def self.low_inventory(item:, actor:, previously_low:)
    return if previously_low
    return unless item.low_stock?

    item.household.users.where.not(id: actor.id).find_each do |recipient|
      Notification.create!(
        user: recipient,
        household: item.household,
        kind: "low_inventory",
        title: "Low inventory alert",
        message: "#{item.name} is running low in #{item.room_label}."
      )
    end
  end
end
