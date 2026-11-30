class NotificationReminderJob < ApplicationJob
  queue_as :default

  def perform
    InAppDueReminderService.call
  end
end
