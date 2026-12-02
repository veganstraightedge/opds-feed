module OPDS
  # Reads and writes OPDS 2.0: JSON feeds and publications
  module JSON
    # Parses a JSON document whose top is an object, so anything else raises a ParseError
    class Document
      def initialize json
        @json = json
      end

      # The top object, as a Hash with string keys
      def object
        object = ::JSON.parse @json.to_s
        raise ParseError, "The document isn't a JSON object" unless object.is_a? Hash

        object
      rescue ::JSON::ParserError => e
        raise ParseError, "The document isn't valid JSON: #{e.message}"
      end
    end
  end
end
