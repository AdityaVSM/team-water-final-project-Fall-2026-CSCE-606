# Fuzzy matching for chore names, so "wash dishes!" or "was the dishs" is
# treated as the same chore as "Wash the dishes".
#
# Titles are normalized (lowercase, punctuation and filler words removed) and
# then compared by edit distance. Titles whose numbers differ ("Room 1" vs
# "Room 2") never match. Keep in sync with chore_templates_controller.js.
module ChoreTitleMatcher
  THRESHOLD = 0.8
  STOP_WORDS = %w[the a an of to and my our].freeze

  module_function

  def normalize(title)
    words = title.to_s.downcase.gsub(/[^a-z0-9\s]/, " ").split
    kept = words - STOP_WORDS
    (kept.presence || words).join(" ")
  end

  def similar?(left, right)
    a = normalize(left)
    b = normalize(right)
    return false if a.empty? || b.empty?
    return true if a == b
    return false if a.scan(/\d+/) != b.scan(/\d+/)

    1.0 - (levenshtein(a, b).to_f / [ a.length, b.length ].max) >= THRESHOLD
  end

  # Returns the first candidate whose title (via &title_of) is similar to +title+.
  def find(title, candidates, &title_of)
    title_of ||= ->(candidate) { candidate }
    candidates.find { |candidate| similar?(title, title_of.call(candidate)) }
  end

  def levenshtein(a, b)
    previous = (0..b.length).to_a
    a.each_char.with_index(1) do |char_a, i|
      current = [ i ]
      b.each_char.with_index(1) do |char_b, j|
        cost = char_a == char_b ? 0 : 1
        current << [ previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost ].min
      end
      previous = current
    end
    previous.last
  end
end
