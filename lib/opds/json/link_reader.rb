module OPDS
  module JSON
    # Reads an OPDS 2.0 Link Object as a Link, with its properties
    class LinkReader
      # - object: the Link Object
      # - facet: whether it's in a facet, where rel "self" means it's the active one
      def initialize object, facet: false
        @facet  = facet
        @object = object
      end

      def link
        rels = Values.list object['rel']

        Link.new href:                  Values.text(object['href']).to_s,
                 active_facet:          @facet && rels.include?('self'),
                 count:                 Values.integer(properties['numberOfItems']),
                 height:                Values.integer(object['height']),
                 indirect_acquisitions: Values.list(properties['indirectAcquisition']).map { indirect_acquisition it },
                 page_stream:,
                 prices:,
                 rels:,
                 templated:             object['templated'] == true,
                 title:                 Values.localized(object['title']),
                 type:                  Values.text(object['type']),
                 width:                 Values.integer(object['width'])
      end

      private

      attr_reader :object

      def properties = object['properties'].is_a?(Hash) ? object['properties'] : {}

      # OPDS 2.0 gives one price; it's read as a list of one
      def prices
        price = properties['price']
        return [] unless price.is_a?(Hash) && price['currency'] && price['value']

        [Price.new(currency: price['currency'], value: price['value'])]
      rescue ArgumentError
        []
      end

      def indirect_acquisition indirect
        IndirectAcquisition.new type:     Values.text(indirect['type']).to_s,
                                children: Values.list(indirect['child']).map { indirect_acquisition it }
      end

      # Page Streaming properties, as opds-feed writes them: pse:count, pse:lastRead and pse:lastReadDate
      def page_stream
        count = Values.integer properties['pse:count']
        return unless count

        PageStream.new count:,
                       last_read:      Values.integer(properties['pse:lastRead']),
                       last_read_date: Timestamp.parse(properties['pse:lastReadDate'])
      end
    end
  end
end
