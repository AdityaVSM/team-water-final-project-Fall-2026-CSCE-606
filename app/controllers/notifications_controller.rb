class NotificationsController < ApplicationController
  before_action :require_login

  def update
    notification = accessible_notifications.find(params[:id])
    notification.mark_as_read!

    respond_to do |format|
      format.json { render json: { success: true } }
      format.html do
        redirect_to household_dashboard_path(notification.household),
                    notice: "Notification marked as read."
      end
    end
  end

  private

  def accessible_notifications
    current_user.notifications.where(
      household_id: current_user.household_memberships.select(:household_id)
    )
  end
end
