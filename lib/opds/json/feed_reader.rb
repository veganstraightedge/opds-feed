module OPDS
  module JSON
    # Reads an OPDS 2.0 JSON feed as a Feed
    class FeedReader
      def initialize json
        @json = json
      end

      def feed
        Feed.new title:           Values.localized(metadata['title']) || raise(ParseError, 'The feed has no title'),
                 current_page:    Values.integer(metadata['currentPage']),
                 facet_groups:,
                 groups:,
                 items_per_page:  Values.integer(metadata['itemsPerPage']),
                 links:           links(object),
                 navigation:      navigation(object),
                 number_of_items: Values.integer(metadata['numberOfItems']),
                 publications:    publications(object),
                 subtitle:        Values.localized(metadata['subtitle']),
                 updated:         Timestamp.parse(Values.localized(metadata['modified']))
      end

      private

      def object = @object ||= Document.new(@json).object

      def metadata = metadata_of(object)

      def metadata_of(collection) = collection['metadata'].is_a?(Hash) ? collection['metadata'] : {}

      def links(collection) = Values.list(collection['links']).map { LinkReader.new(it).link }

      def navigation(collection) = Values.list(collection['navigation']).map { LinkReader.new(it).link }

      def publications collection
        Values.list(collection['publications']).map { PublicationObjectReader.new(it).publication }
      end

      def groups
        Values.list(object['groups']).map do |group|
          metadata = metadata_of group

          Group.new title:           Values.localized(metadata['title']) || raise(ParseError, 'A group has no title'),
                    links:           links(group),
                    navigation:      navigation(group),
                    number_of_items: Values.integer(metadata['numberOfItems']),
                    publications:    publications(group)
        end
      end

      # Facets, each link active when its rels include "self"
      def facet_groups
        Values.list(object['facets']).map do |facet|
          FacetGroup.new title: Values.localized(metadata_of(facet)['title']) || raise(ParseError, 'A facet has no title'),
                         links: Values.list(facet['links']).map { LinkReader.new(it, facet: true).link }
        end
      end
    end
  end
end
