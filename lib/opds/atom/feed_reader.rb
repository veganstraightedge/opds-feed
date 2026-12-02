module OPDS
  module Atom
    # Reads an OPDS 1.2 Atom feed as a Feed
    class FeedReader
      def initialize xml
        @xml = xml
      end

      def feed
        Feed.new title:,
                 authors:,
                 facet_groups:,
                 icon:            node.text_at('atom:icon'),
                 identifier:      node.text_at('atom:id'),
                 items_per_page:  node.integer(node.text_at('opensearch:itemsPerPage')),
                 links:           all_links.reject { facet? it },
                 navigation:,
                 number_of_items: node.integer(node.text_at('opensearch:totalResults')),
                 publications:,
                 start_index:     node.integer(node.text_at('opensearch:startIndex')),
                 subtitle:        node.text_at('atom:subtitle'),
                 updated:         Timestamp.parse(node.text_at('atom:updated'))
      end

      private

      def node
        @node ||= begin
          root = XMLDocument.new(@xml).root
          raise ParseError, "The document isn't an Atom feed" unless atom_feed? root

          Node.new root
        end
      end

      def atom_feed?(root) = root.name == 'feed' && root.namespace&.href == ATOM

      def title = node.text_at('atom:title') || raise(ParseError, 'The feed has no title')

      def authors
        node.all('atom:author').filter_map do |author|
          name = author.text_at 'atom:name'
          next unless name

          Contributor.new name:, uri: author.text_at('atom:uri')
        end
      end

      def all_links = @all_links ||= node.all('atom:link').map { LinkReader.new(it).link }

      def facet?(link) = link.rel?(Relation::FACET)

      # Facet links grouped by opds:facetGroup, in the order each group first appears.
      # Facets without a group are in a group titled "".
      def facet_groups
        all_links.select { facet? it }
                 .group_by { it.facet_group.to_s }
                 .map { |title, links| FacetGroup.new title:, links: }
      end

      def entries = node.all('atom:entry').map { EntryReader.new it }

      def navigation = entries.reject(&:publication?).filter_map(&:navigation_link)

      def publications = entries.select(&:publication?).map(&:publication)
    end
  end
end
