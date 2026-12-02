module OPDS
  module Atom
    # Writes a Publication as an OPDS 1.2 entry document
    class PublicationWriter
      def initialize publication
        @publication = publication
      end

      # The entry as pretty-printed UTF-8 XML
      def to_s
        Nokogiri::XML::Builder.new(encoding: 'UTF-8') do |xml|
          EntryWriter.new(@publication).write xml, attributes: DECLARATIONS
        end.to_xml
      end
    end
  end
end
