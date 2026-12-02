module OPDS
  # Reads and writes the times in feeds: Atom dates, OPDS 2.0 modified, and pse:lastReadDate
  module Timestamp
    # An ISO 8601 time, with or without fractional seconds and with any offset, or a date as midnight UTC.
    # Anything else is nil, since a feed's bad date shouldn't stop it being read.
    def self.parse text
      return if text.nil? || text.strip.empty?
      return Time.iso8601(text) if text.include? 'T'

      date = Date.iso8601 text
      Time.utc date.year, date.month, date.day
    rescue ArgumentError
      nil
    end

    # The time in UTC, such as "2010-01-10T10:01:11Z"
    def self.format(time) = time.getutc.iso8601
  end
end
