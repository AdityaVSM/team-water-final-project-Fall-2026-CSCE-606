class ClassSchedulesController < ApplicationController
  MAX_FILE_SIZE = 5.megabytes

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

    file_size = file.respond_to?(:size) ? file.size : 0
    if file_size > MAX_FILE_SIZE
      return redirect_to calendar_path(calendar_redirect_params),
                         alert: "File is too large. Maximum allowed size is 5 MB."
    end

    content = file.read.to_s
    if content.blank?
      return redirect_to calendar_path(calendar_redirect_params),
                         alert: "The uploaded file is empty. Please upload a valid .ics calendar file."
    end

    content = content.force_encoding("UTF-8")
    unless content.valid_encoding?
      content = content.encode("UTF-8", invalid: :replace, undef: :replace, replace: "")
    end

    events = IcsScheduleParser.parse(content)

    if events.empty?
      return redirect_to calendar_path(calendar_redirect_params),
                         alert: "No valid class schedule events found in the uploaded file."
    end

    count = ClassSchedule.import_for_user(current_user, events)

    target_month = params[:month].presence || events.first[:start_time].strftime("%Y-%m")
    redirect_to calendar_path(calendar_redirect_params.merge(month: target_month)),
                notice: "Successfully imported #{count} class #{'occurrence'.pluralize(count)} to your schedule."
  rescue IcsScheduleParser::UnsupportedRecurrenceError => e
    redirect_to calendar_path(calendar_redirect_params),
                alert: "Unsupported recurrence rule in .ics file: #{e.message}"
  rescue IcsScheduleParser::InvalidFormatError => e
    redirect_to calendar_path(calendar_redirect_params),
                alert: "Malformed calendar data: #{e.message}"
  rescue IcsScheduleParser::ParseError => e
    redirect_to calendar_path(calendar_redirect_params),
                alert: "Could not parse .ics file: #{e.message}"
  rescue ActiveRecord::RecordInvalid => e
    redirect_to calendar_path(calendar_redirect_params),
                alert: "Invalid class schedule data: #{e.record.errors.full_messages.to_sentence}."
  rescue StandardError => e
    redirect_to calendar_path(calendar_redirect_params),
                alert: "Failed to process schedule file: #{e.message}"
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
