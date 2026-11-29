class NotificationsController < ApplicationController
  before_action :require_login

  def index
    @notifications = accessible_notifications
                       .recent_first
                       .limit(50)

    @unread_count = accessible_notifications.unread.count
  end

  def update
    notification = accessible_notifications.find(params[:id])
    notification.mark_as_read!

    redirect_to notifications_path, notice: "Notification marked as read."
  end

  private

  def accessible_notifications
    current_user.notifications.where(
      household_id: current_user.household_memberships.select(:household_id)
    )
  end
end
