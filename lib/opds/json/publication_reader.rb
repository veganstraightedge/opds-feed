module OPDS
  module JSON
    # Reads an OPDS 2.0 publication document (application/opds-publication+json) as a Publication
    class PublicationReader
      def initialize json
        @json = json
      end

      def publication = PublicationObjectReader.new(Document.new(@json).object).publication
    end
  end
end
