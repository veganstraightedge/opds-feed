module OPDS
  module Atom
    # Reads an atom:entry: a publication when it has an acquisition or Page Streaming link, else a navigation link
    class EntryReader
      # The types of links to other feeds, for a navigation entry's link
      FEED_TYPES = ['application/atom+xml', MediaType::OPDS_JSON].freeze

      def initialize node
        @node = node
      end

      def publication? = links.any? { it.acquisition? || it.rel?(Relation::PAGE_STREAM) }

      # The entry as a Link to another feed: its first link to a feed (else its first link), titled as the entry is.
      # The entry's content and summary are left out. Nil when the entry has no links.
      def navigation_link
        link_node = link_nodes.find { feed_type? it.attribute('type') } || link_nodes.first
        return unless link_node

        LinkReader.new(link_node, title: title).link
      end

      private

      attr_reader :node

      def title = node.text_at('atom:title')

      def link_nodes = node.all('atom:link')

      def links = link_nodes.map { LinkReader.new(it).link }

      def feed_type?(type) = type && FEED_TYPES.any? { type.start_with? it }
    end
  end
end
