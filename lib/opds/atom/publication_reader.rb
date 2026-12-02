module OPDS
  module Atom
    # Reads an OPDS 1.2 entry document as a Publication, whether or not it has an acquisition link
    class PublicationReader
      def initialize xml
        @xml = xml
      end

      def publication
        root = XMLDocument.new(@xml).root
        raise ParseError, "The document isn't an Atom entry" unless atom_entry? root

        EntryReader.new(Node.new(root)).publication
      end

      private

      def atom_entry?(root) = root.name == 'entry' && root.namespace&.href == ATOM
    end
  end
end
