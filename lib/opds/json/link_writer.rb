module OPDS
  module JSON
    # Writes a Link as an OPDS 2.0 Link Object
    class LinkWriter
      # - link: the Link
      # - rels: the relations to write instead of its own, such as a facet's
      def initialize link, rels: link.rels
        @link = link
        @rels = rels
      end

      # The Link Object, without blank values. OPDS 1.2 acquisition relations are written as OPDS 2.0 short names;
      # one rel is written as a string, several as an array.
      def object
        {
          href:       link.href,
          rel:        rel,
          type:       link.type,
          title:      link.title,
          templated:  (true if link.templated? || link.rel?(Relation::PAGE_STREAM)),
          height:     link.height,
          width:      link.width,
          properties: (properties unless properties.empty?)
        }.compact
      end

      private

      attr_reader :link

      def rel = Values.one_or_many(@rels.map { Relation.short_name it }.uniq)

      # Its item count, its first price (OPDS 2.0 has one), its indirect acquisitions and its Page Streaming
      # attributes, as pse:count, pse:lastRead and pse:lastReadDate
      def properties
        @properties ||= {
          numberOfItems:       link.count,
          price:,
          indirectAcquisition: indirect_acquisitions,
          'pse:count':         link.page_stream&.count,
          'pse:lastRead':      link.page_stream&.last_read,
          'pse:lastReadDate':  last_read_date
        }.compact
      end

      def indirect_acquisitions
        indirect_acquisitions = link.indirect_acquisitions.map { indirect_acquisition it }

        indirect_acquisitions unless indirect_acquisitions.empty?
      end

      def price
        price = link.prices.first
        return unless price

        { currency: price.currency, value: price.value.to_f }
      end

      def indirect_acquisition indirect
        children = indirect.children.map { indirect_acquisition it }

        { type: indirect.type, child: (children unless children.empty?) }.compact
      end

      def last_read_date
        date = link.page_stream&.last_read_date

        Timestamp.format date if date
      end
    end
  end
end
