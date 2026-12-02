module OPDS
  module JSON
    # Writes a Publication as an OPDS 2.0 publication document (application/opds-publication+json)
    class PublicationWriter
      def initialize publication
        @publication = publication
      end

      # The publication as pretty-printed JSON with sorted keys
      def to_s
        object = PublicationObjectWriter.new(@publication).object

        "#{::JSON.pretty_generate Values.sorted(object)}\n"
      end
    end
  end
end
