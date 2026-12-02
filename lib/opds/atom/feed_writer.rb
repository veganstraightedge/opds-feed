module OPDS
  module Atom
    # Writes a Feed as an OPDS 1.2 Atom feed
    class FeedWriter
      def initialize feed
        @feed = feed
      end

      # The feed as pretty-printed UTF-8 XML. Nothing in it depends on when it's written: without an updated time,
      # no atom:updated is written, though Atom requires one.
      def to_s
        Nokogiri::XML::Builder.new(encoding: 'UTF-8') { write it }.to_xml
      end

      private

      attr_reader :feed

      def write xml
        xml.feed DECLARATIONS do
          write_metadata xml
          feed.links.each { LinkWriter.new(it).write xml }
          write_facets xml
          write_pagination xml
          feed.navigation.each { write_navigation_entry xml, it }
          feed.publications.each { EntryWriter.new(it).write xml }
          feed.groups.each { write_group xml, it }
        end
      end

      # The identifier is the feed's, else its self link's href, else its title
      def write_metadata xml
        xml.id_ feed.identifier || feed.self_link&.href || feed.title
        xml.title feed.title
        xml.subtitle feed.subtitle if feed.subtitle
        xml.updated Timestamp.format(feed.updated) if feed.updated
        xml.icon feed.icon if feed.icon

        feed.authors.each do |author|
          xml.author do
            xml.name_ author.name
            xml.uri author.uri if author.uri
          end
        end
      end

      # Each facet link with the facet rel, and its group's title as its opds:facetGroup unless that's empty
      def write_facets xml
        feed.facet_groups.each do |group|
          facet_group = group.title unless group.title.empty?

          group.links.each { LinkWriter.new(it, facet_group:, rels: [Relation::FACET]).write xml }
        end
      end

      def write_pagination xml
        xml['opensearch'].totalResults feed.number_of_items.to_s if feed.number_of_items
        xml['opensearch'].itemsPerPage feed.items_per_page.to_s if feed.items_per_page
        xml['opensearch'].startIndex feed.start_index.to_s if feed.start_index
      end

      # A navigation link as an entry titled as the link is (else its href), identified by its href, with the link,
      # whose rel is "subsection" when it has none
      def write_navigation_entry xml, link, extra_links: []
        rels = link.rels.empty? ? ['subsection'] : link.rels

        xml.entry do
          xml.title link.title || link.href
          xml.id_ link.href
          xml.updated Timestamp.format(feed.updated) if feed.updated
          LinkWriter.new(link, rels:).write xml
          extra_links.each { LinkWriter.new(it).write xml }
        end
      end

      # A group's navigation links and publications as entries, each with a collection link to the group's self link
      # when it has one (OPDS 1.2 section 5.2.3)
      def write_group xml, group
        extra_links = collection_links group

        group.navigation.each { write_navigation_entry xml, it, extra_links: }
        group.publications.each { EntryWriter.new(it, extra_links:).write xml }
      end

      def collection_links group
        return [] unless group.self_link

        [Link.new(href: group.self_link.href, rels: ['collection'], title: group.title)]
      end
    end
  end
end
