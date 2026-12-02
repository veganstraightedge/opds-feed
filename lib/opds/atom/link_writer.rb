module OPDS
  module Atom
    # Writes a Link as an atom:link element
    class LinkWriter
      # - link: the Link
      # - rels: the relations to write instead of its own, such as a facet's
      # - facet_group: the opds:facetGroup to write
      def initialize link, facet_group: nil, rels: link.rels
        @facet_group = facet_group
        @link        = link
        @rels        = rels
      end

      # Writes the element with the builder. An atom:link has one rel, so OPDS 2.0 short names are written as their
      # OPDS 1.2 URIs and only the first is written.
      def write xml
        xml.link attributes do
          link.prices.each { xml['opds'].price it.value.to_s('F'), currencycode: it.currency }
          link.indirect_acquisitions.each { write_indirect_acquisition xml, it }
        end
      end

      private

      attr_reader :link

      def attributes
        page_stream = link.page_stream

        {
          'href'             => link.href,
          'rel'              => @rels.map { Relation.uri it }.first,
          'type'             => link.type,
          'title'            => link.title,
          'thr:count'        => link.count&.to_s,
          'opds:facetGroup'  => @facet_group,
          'opds:activeFacet' => ('true' if link.active_facet?),
          'pse:count'        => page_stream&.count&.to_s,
          'pse:lastRead'     => page_stream&.last_read&.to_s,
          'pse:lastReadDate' => page_stream&.last_read_date && Timestamp.format(page_stream.last_read_date)
        }.compact
      end

      def write_indirect_acquisition xml, indirect
        xml['opds'].indirectAcquisition type: indirect.type do
          indirect.children.each { write_indirect_acquisition xml, it }
        end
      end
    end
  end
end
