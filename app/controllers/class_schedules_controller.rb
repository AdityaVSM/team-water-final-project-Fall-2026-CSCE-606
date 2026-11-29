class ClassSchedulesController < ApplicationController
  before_action :require_login

  def create
    file = params[:schedule_file]
    if file.blank?
      return redirect_to calendar_path(calendar_redirect_params),
                         alert: "Please select an .ics file to upload."
    end

    filename = file.respond_to?(:original_filename) ? file.original_filename : ""
    if filename.present? && !filename.downcase.end_with?(".ics")
      return redirect_to calendar_path(calendar_redirect_params),
                         alert: "Invalid file type. Please upload a .ics calendar file."
    end

    # The uploaded file is read in-memory and immediately discarded. It is never stored.
    content = file.read
    events = IcsScheduleParser.parse(content)

    if events.empty?
      return redirect_to calendar_path(calendar_redirect_params),
                         alert: "No valid class schedule events found in the uploaded file."
    end

    count = ClassSchedule.import_for_user(current_user, events)

    target_month = params[:month].presence || events.first[:start_time].strftime("%Y-%m")
    redirect_to calendar_path(calendar_redirect_params.merge(month: target_month)),
                notice: "Successfully imported #{count} class #{'occurrence'.pluralize(count)} to your schedule."
  end

  def destroy
    current_user.class_schedules.destroy_all
    redirect_to calendar_path(calendar_redirect_params),
                notice: "Cleared your uploaded class schedule."
  end

  private

  def calendar_redirect_params
    params.permit(:view, :household_id, :month, :show_classes, :period, :date).to_h.compact.symbolize_keys
  end
end
