module OPDS
  module JSON
    # Reads the shapes OPDS 2.0 allows a value to take
    module Values
      # Its items when it's an array, else itself in one, or none when it's nil
      def self.list value
        case value
        when Array then value
        when nil   then []
        else            [value]
        end
      end

      # A string, or a language map's English value (else its first), or nil when it's blank
      def self.localized value
        text = value.is_a?(Hash) ? value.fetch('en') { value.values.first } : value

        text if text.is_a?(String) && !text.strip.empty?
      end

      # The value when it's an integer, else nil
      def self.integer value
        value if value.is_a? Integer
      end

      # The href of an object's first link, such as a contributor's or a series'
      def self.first_href(object) = list(object['links']).first&.fetch('href', nil)
    end
  end
end
