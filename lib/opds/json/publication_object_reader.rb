module OPDS
  module JSON
    # Reads an OPDS 2.0 publication object as a Publication
    class PublicationObjectReader
      # The metadata keys for contributors other than authors, each read as their role, in the order they're read
      ROLES = %w[translator editor artist illustrator letterer penciler colorist inker narrator contributor].freeze

      def initialize object
        @object = object
      end

      def publication
        Publication.new title:,
                        authors:         contributors('author', role: nil),
                        contributors:    ROLES.flat_map { contributors it, role: it },
                        identifier:      text(metadata['identifier']),
                        images:          Values.list(object['images']).map { LinkReader.new(it).link },
                        language:        text(Values.list(metadata['language']).first),
                        links:           Values.list(object['links']).map { LinkReader.new(it).link },
                        number_of_pages: Values.integer(metadata['numberOfPages']),
                        published:       text(metadata['published']),
                        publisher:       publisher,
                        series:,
                        subjects:,
                        subtitle:        Values.localized(metadata['subtitle']),
                        summary:         text(metadata['description']),
                        updated:         Timestamp.parse(text(metadata['modified']))
      end

      private

      attr_reader :object

      def metadata = object['metadata'].is_a?(Hash) ? object['metadata'] : {}

      def title = Values.localized(metadata['title']) || raise(ParseError, 'A publication has no title')

      def text(value) = Values.localized(value)

      # A contributor key's strings and objects. An object's own role, as a "contributor" object may have,
      # is kept when it has one.
      def contributors key, role:
        Values.list(metadata[key]).filter_map do |contributor|
          case contributor
          when String then text(contributor) && Contributor.new(name: contributor, role:)
          when Hash   then contributor_object contributor, role:
          end
        end
      end

      def contributor_object contributor, role:
        name = text contributor['name']
        return unless name

        Contributor.new name:,
                        identifier: text(contributor['identifier']),
                        role:       text(Values.list(contributor['role']).first) || role,
                        sort_as:    text(contributor['sortAs']),
                        uri:        Values.first_href(contributor)
      end

      def publisher
        publisher = Values.list(metadata['publisher']).first

        text(publisher.is_a?(Hash) ? publisher['name'] : publisher)
      end

      def subjects
        Values.list(metadata['subject']).filter_map do |subject|
          case subject
          when String then text(subject) && Subject.new(name: subject)
          when Hash   then subject_object subject
          end
        end
      end

      def subject_object subject
        name = text subject['name']
        return unless name

        Subject.new name:, code: text(subject['code']), scheme: text(subject['scheme'])
      end

      def series
        belongs_to = metadata['belongsTo'].is_a?(Hash) ? metadata['belongsTo'] : {}

        Values.list(belongs_to['series']).filter_map do |series|
          case series
          when String then text(series) && Series.new(name: series)
          when Hash   then series_object series
          end
        end
      end

      def series_object series
        name = text series['name']
        return unless name

        # A number, or a numeric string as Feedbooks writes it
        position = Text.number series['position']

        Series.new name:, position:, uri: Values.first_href(series)
      end
    end
  end
end
