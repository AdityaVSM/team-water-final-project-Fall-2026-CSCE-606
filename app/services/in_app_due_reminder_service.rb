class InAppDueReminderService
  def self.call(today: Date.current)
    tomorrow = today + 1.day
    reminder_time = Time.zone.local(
      tomorrow.year, tomorrow.month, tomorrow.day
    )

    Chore.includes(:household, :assignees).find_each do |chore|
      next_due = chore.next_due_at(reminder_time)
      next unless next_due&.to_date == tomorrow

      chore.assignees.distinct.each do |recipient|
        next unless chore.household.users.exists?(id: recipient.id)

        create_reminder(
          recipient: recipient,
          household: chore.household,
          kind: "chore_due",
          title: "Chore due tomorrow",
          message: "\"#{chore.title}\" is due tomorrow.",
          key: "chore_due:#{chore.id}:#{tomorrow.iso8601}:#{recipient.id}"
        )
      end
    end

    Expense.includes(:household).where(due_date: tomorrow).find_each do |expense|
      expense.expense_participants.pending.includes(:user).each do |share|
        recipient = share.user
        next unless expense.household.users.exists?(id: recipient.id)

        create_reminder(
          recipient: recipient,
          household: expense.household,
          kind: "expense_due",
          title: "Bill due tomorrow",
          message: "\"#{expense.title}\" is due tomorrow.",
          key: "expense_due:#{expense.id}:#{tomorrow.iso8601}:#{recipient.id}"
        )
      end
    end
  end

  def self.create_reminder(recipient:, household:, kind:, title:, message:, key:)
    Notification.create_or_find_by!(dedupe_key: key) do |notification|
      notification.user = recipient
      notification.household = household
      notification.kind = kind
      notification.title = title
      notification.message = message
    end
  end

  private_class_method :create_reminder
end
