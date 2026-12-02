module OPDS
  # Cleans up text read from feeds
  module Text
    # Matches Unicode whitespace at either end, such as a no-break space, as OPDS.swift trims it
    SURROUNDING_WHITESPACE = /\A[[:space:]]+|[[:space:]]+\z/

    # The text without its surrounding whitespace, or nil when that leaves nothing
    def self.present text
      return unless text.is_a? String

      stripped = text.gsub SURROUNDING_WHITESPACE, ''
      stripped unless stripped.empty?
    end

    # A number as given, or read from a string as an Integer, else a Float, such as a series position. Else nil.
    def self.number value
      return value if value.is_a? Numeric

      text = present value
      return unless text

      Integer(text, 10, exception: false) || Float(text, exception: false)
    end
  end
end
