module OPDS
  module JSON
    # Writes a Feed as an OPDS 2.0 JSON feed
    class FeedWriter
      def initialize feed
        @feed = feed
      end

      # The feed as pretty-printed JSON with sorted keys, without blank values. OPDS 2.0 feeds have no identifier,
      # icon, authors or start index, so those aren't written.
      def to_s = "#{::JSON.pretty_generate Values.sorted(object)}\n"

      private

      attr_reader :feed

      def object
        {
          metadata:     metadata,
          links:        links(feed.links),
          facets:       facets,
          navigation:   links(feed.navigation),
          publications: publications(feed.publications),
          groups:       groups
        }.compact
      end

      def metadata
        {
          title:         feed.title,
          subtitle:      feed.subtitle,
          modified:      (Timestamp.format feed.updated if feed.updated),
          numberOfItems: feed.number_of_items,
          itemsPerPage:  feed.items_per_page,
          currentPage:   feed.current_page
        }.compact
      end

      def links(links) = (links.map { LinkWriter.new(it).object } unless links.empty?)

      def publications publications
        publications.map { PublicationObjectWriter.new(it).object } unless publications.empty?
      end

      # Each facet link without the OPDS 1.2 facet rel, and with rel "self" when it's active
      def facets
        return if feed.facet_groups.empty?

        feed.facet_groups.map do |group|
          links = group.links.map { LinkWriter.new(it, rels: facet_rels(it)).object }

          { metadata: { title: group.title }, links: }
        end
      end

      def facet_rels link
        rels = link.rels - [Relation::FACET]

        link.active_facet? && !rels.include?('self') ? rels + ['self'] : rels
      end

      def groups
        return if feed.groups.empty?

        feed.groups.map do |group|
          {
            metadata:     { title: group.title, numberOfItems: group.number_of_items }.compact,
            links:        links(group.links),
            navigation:   links(group.navigation),
            publications: publications(group.publications)
          }.compact
        end
      end
    end
  end
end
