module OPDS
  module Atom
    # Reads an atom:link element as a Link, with its OPDS, thr and Page Streaming attributes
    class LinkReader
      # - node: the atom:link Node
      # - title: the title to give it instead of its own, such as a navigation entry's title
      def initialize node, title: nil
        @node  = node
        @title = title
      end

      # A Page Streaming link is templated, so it reads the same as from OPDS 2.0 JSON
      def link
        Link.new href:                  node.attribute('href').to_s,
                 active_facet:          node.namespaced_attribute('activeFacet', namespace: OPDS_CATALOG) == 'true',
                 count:                 node.integer(node.namespaced_attribute('count', namespace: THR)),
                 facet_group:           node.namespaced_attribute('facetGroup', namespace: OPDS_CATALOG),
                 indirect_acquisitions: node.all('opds:indirectAcquisition').map { indirect_acquisition it },
                 page_stream:,
                 prices:,
                 rels:,
                 templated:             rels.include?(Relation::PAGE_STREAM),
                 title:                 @title || node.attribute('title'),
                 type:                  node.attribute('type')
      end

      private

      attr_reader :node

      def rels = [node.attribute('rel')].compact

      def prices
        node.all('opds:price').filter_map do |price|
          currency = price.attribute 'currencycode'
          value    = price.text
          next unless currency && value

          Price.new currency:, value: value.strip
        rescue ArgumentError
          nil
        end
      end

      def indirect_acquisition indirect
        IndirectAcquisition.new type:     indirect.attribute('type').to_s,
                                children: indirect.all('opds:indirectAcquisition').map { indirect_acquisition it }
      end

      def page_stream
        count = node.integer node.namespaced_attribute('count', namespace: PSE)
        return unless count

        last_read      = node.integer node.namespaced_attribute('lastRead', namespace: PSE)
        last_read_date = Timestamp.parse node.namespaced_attribute('lastReadDate', namespace: PSE)

        PageStream.new count:, last_read:, last_read_date:
      end
    end
  end
end
