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

      # A string, or a language map's English value (else the value of its alphabetically first language, as
      # OPDS.swift reads it), without its surrounding whitespace, or nil when it's blank
      def self.localized value
        text = value.is_a?(Hash) ? value.fetch('en') { value[value.keys.min] } : value

        Text.present text
      end

      # A string without its surrounding whitespace, or nil when it's blank or not a string
      def self.text(value) = Text.present(value)

      # The value when it's an integer, else nil
      def self.integer value
        value if value.is_a? Integer
      end

      # For writing: nil for no items, the item for one, else the items, as OPDS 2.0 allows for rel, author and others
      def self.one_or_many items
        case items.size
        when 0 then nil
        when 1 then items.first
        else        items
        end
      end

      # For writing: the value with every object's keys sorted, at every level, as OPDS.swift writes them,
      # so both write the same JSON
      def self.sorted value
        case value
        when Hash  then value.sort_by { |key, _| key.to_s }.to_h { |key, item| [key, sorted(item)] }
        when Array then value.map { sorted it }
        else            value
        end
      end

      # The href of an object's first link, such as a contributor's or a series'
      def self.first_href(object) = list(object['links']).first&.fetch('href', nil)
    end
  end
end
