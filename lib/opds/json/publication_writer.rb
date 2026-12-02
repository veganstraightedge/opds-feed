module OPDS
  module JSON
    # Writes a Publication as an OPDS 2.0 publication document (application/opds-publication+json)
    class PublicationWriter
      def initialize publication
        @publication = publication
      end

      # The publication as pretty-printed JSON
      def to_s = "#{::JSON.pretty_generate PublicationObjectWriter.new(@publication).object}\n"
    end
  end
end
