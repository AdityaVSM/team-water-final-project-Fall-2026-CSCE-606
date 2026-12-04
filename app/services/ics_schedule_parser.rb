class IcsScheduleParser
  class ParseError < StandardError; end
  class UnsupportedRecurrenceError < ParseError; end
  class InvalidFormatError < ParseError; end

  DAY_MAP = {
    "SU" => 0, "MO" => 1, "TU" => 2, "WE" => 3, "TH" => 4, "FR" => 5, "SA" => 6
  }.freeze

  SUPPORTED_FREQUENCIES = %w[DAILY WEEKLY].freeze

  def self.parse(ics_content)
    new(ics_content).parse
  end

  def initialize(ics_content)
    @raw = ics_content.to_s
  end

  def parse
    return [] if @raw.blank?

    unfolded = unfold(@raw)
    events = []

    # Scan all VEVENT blocks
    unfolded.scan(/BEGIN:VEVENT\r?\n(.*?)\r?\nEND:VEVENT/m) do |match|
      event_body = match.first
      parsed_events = parse_vevent(event_body)
      events.concat(parsed_events)
    end

    events.sort_by { |e| [ e[:start_time], e[:end_time] ] }
  end

  private

  def unfold(text)
    # Remove UTF-8 BOM if present
    cleaned = text.sub(/\A\xEF\xBB\xBF/, "")
    # Join folded lines (lines starting with space or tab)
    cleaned.gsub(/\r\n[ \t]/, "").gsub(/\n[ \t]/, "")
  end

  def parse_vevent(body)
    dtstart_line = body[/^DTSTART.*?:([^\r\n]+)/m, 1]
    dtstart_prop = body[/^(DTSTART[^:\r\n]*):/m, 1]
    return [] if dtstart_line.blank?

    tzid = dtstart_prop[/TZID=([^;:\r\n]+)/, 1]
    dtstart = parse_time(dtstart_line.strip, tzid)
    raise InvalidFormatError, "Invalid or unparseable DTSTART: #{dtstart_line.strip}" unless dtstart

    dtend_line = body[/^DTEND.*?:([^\r\n]+)/m, 1]
    dtend_prop = body[/^(DTEND[^:\r\n]*):/m, 1]
    end_tzid = dtend_prop ? dtend_prop[/TZID=([^;:\r\n]+)/, 1] : tzid
    dtend = nil
    if dtend_line.present?
      dtend = parse_time(dtend_line.strip, end_tzid)
      raise InvalidFormatError, "Invalid or unparseable DTEND: #{dtend_line.strip}" unless dtend
    end

    duration_line = body[/^DURATION.*?:([^\r\n]+)/m, 1]
    duration = parse_duration(duration_line) || (dtend ? (dtend - dtstart) : 50.minutes)
    dtend ||= (dtstart + duration)

    if dtend <= dtstart
      raise InvalidFormatError, "DTEND (#{dtend}) must be after DTSTART (#{dtstart})"
    end

    rrule_line = body[/^RRULE.*?:([^\r\n]+)/m, 1]

    exdates = []
    body.scan(/^EXDATE.*?:([^\r\n]+)/) do |ex_match|
      ex_match.first.split(",").each do |ex_val|
        t = parse_time(ex_val.strip, tzid)
        exdates << t.to_date if t
      end
    end

    if rrule_line.present?
      expand_rrule(dtstart, dtend, duration, rrule_line.strip, exdates, tzid)
    else
      [ { start_time: dtstart, end_time: dtend } ]
    end
  end

  def parse_time(str, tzid = nil)
    clean = str.to_s.strip
    if clean =~ /^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})(\d{2})(Z?)$/
      y, m, d, h, min, s, utc = $1.to_i, $2.to_i, $3.to_i, $4.to_i, $5.to_i, $6.to_i, $7 == "Z"
      if utc
        Time.utc(y, m, d, h, min, s).in_time_zone
      elsif tzid.present? && (zone = Time.find_zone(tzid))
        zone.local(y, m, d, h, min, s)
      else
        Time.zone.local(y, m, d, h, min, s)
      end
    elsif clean =~ /^(\d{4})(\d{2})(\d{2})$/
      y, m, d = $1.to_i, $2.to_i, $3.to_i
      if tzid.present? && (zone = Time.find_zone(tzid))
        zone.local(y, m, d, 9, 0, 0)
      else
        Time.zone.local(y, m, d, 9, 0, 0)
      end
    else
      Time.zone.parse(clean) rescue nil
    end
  end

  def parse_duration(str)
    return nil if str.blank?
    mins = 0
    mins += $1.to_i * 60 if str =~ /(\d+)H/
    mins += $1.to_i if str =~ /(\d+)M/
    mins.positive? ? mins.minutes : nil
  end

  def expand_rrule(dtstart, dtend, duration, rrule_str, exdates, tzid)
    params = rrule_str.split(";").map { |pair| pair.split("=", 2) }.to_h

    freq = params["FREQ"]&.upcase
    if freq.blank?
      raise UnsupportedRecurrenceError, "RRULE is missing FREQ parameter: #{rrule_str}"
    end

    unless SUPPORTED_FREQUENCIES.include?(freq)
      raise UnsupportedRecurrenceError, "Unsupported recurrence frequency '#{freq}'. Only DAILY and WEEKLY are supported."
    end

    interval_raw = params["INTERVAL"]
    interval = 1
    if interval_raw.present?
      interval = interval_raw.to_i
      if interval < 1
        raise UnsupportedRecurrenceError, "INTERVAL must be a positive integer, got '#{interval_raw}'"
      end
    end

    count_raw = params["COUNT"]
    count = nil
    if count_raw.present?
      count = count_raw.to_i
      if count < 1
        raise UnsupportedRecurrenceError, "COUNT must be a positive integer, got '#{count_raw}'"
      end
    end

    until_str = params["UNTIL"]
    until_time = until_str ? parse_time(until_str, tzid) : nil

    byday = params["BYDAY"]&.split(",")&.map { |d| d.gsub(/[^A-Z]/, "") }

    event_zone = dtstart.time_zone || Time.zone
    max_date = until_time&.to_date || (dtstart.to_date + 18.weeks)
    occurrences = []
    current_count = 0
    max_occurrences = count || 250

    if freq == "WEEKLY"
      start_week_date = dtstart.to_date.beginning_of_week(:monday)
      target_wdays = byday.present? ? byday.map { |d| DAY_MAP[d] }.compact : [ dtstart.wday ]
      current_date = dtstart.to_date

      while current_date <= max_date && current_count < max_occurrences
        current_week_date = current_date.beginning_of_week(:monday)
        weeks_diff = ((current_week_date - start_week_date).to_i / 7)

        if (weeks_diff % interval).zero?
          if target_wdays.include?(current_date.wday) && !exdates.include?(current_date)
            # Preserve event's original time zone across DST transitions
            start_time = event_zone.local(current_date.year, current_date.month, current_date.day, dtstart.hour, dtstart.min, dtstart.sec)
            if until_time.nil? || start_time <= until_time
              end_time = start_time + duration
              occurrences << { start_time: start_time, end_time: end_time }
              current_count += 1
            end
          end
        end
        current_date += 1.day
      end
    elsif freq == "DAILY"
      current_date = dtstart.to_date
      while current_date <= max_date && current_count < max_occurrences
        days_diff = (current_date - dtstart.to_date).to_i
        if (days_diff % interval).zero? && !exdates.include?(current_date)
          start_time = event_zone.local(current_date.year, current_date.month, current_date.day, dtstart.hour, dtstart.min, dtstart.sec)
          if until_time.nil? || start_time <= until_time
            end_time = start_time + duration
            occurrences << { start_time: start_time, end_time: end_time }
            current_count += 1
          end
        end
        current_date += 1.day
      end
    end

    occurrences
  end
end
