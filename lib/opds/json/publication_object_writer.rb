module OPDS
  module JSON
    # Writes a Publication as an OPDS 2.0 publication object
    class PublicationObjectWriter
      # The roles OPDS 2.0 has a metadata key for. Other roles are written as "contributor" objects with their role.
      ROLES = PublicationObjectReader::ROLES

      def initialize publication
        @publication = publication
      end

      # The publication object, without blank values
      def object
        {
          metadata:,
          links:    links(publication.links),
          images:   links(publication.images)
        }.compact
      end

      private

      attr_reader :publication

      def metadata
        {
          title:         publication.title,
          subtitle:      publication.subtitle,
          identifier:    publication.identifier,
          modified:      (Timestamp.format publication.updated if publication.updated),
          published:     publication.published,
          language:      publication.language,
          publisher:     publication.publisher,
          description:   publication.summary || publication.content,
          numberOfPages: publication.number_of_pages,
          author:        Values.one_or_many(publication.authors.map { contributor it }),
          **contributors_by_role,
          subject:       Values.one_or_many(publication.subjects.map { subject it }),
          belongsTo:     belongs_to
        }.compact
      end

      def links(links) = (links.map { LinkWriter.new(it).object } unless links.empty?)

      # Contributors under their role's key, in the order of ROLES; those with no role, or one OPDS 2.0 has no key
      # for, under "contributor"
      def contributors_by_role
        grouped = publication.contributors.group_by { ROLES.include?(it.role) ? it.role : 'contributor' }

        ROLES.filter_map do |role|
          next unless grouped[role]

          [role.to_sym, Values.one_or_many(grouped[role].map { contributor it })]
        end.to_h
      end

      # A string when only its name is known, else an object, with its role when OPDS 2.0 has no key for it
      def contributor contributor
        role = contributor.role unless contributor.role.nil? || ROLES.include?(contributor.role)
        object = {
          name:       contributor.name,
          identifier: contributor.identifier,
          sortAs:     contributor.sort_as,
          role:       role,
          links:      ([{ href: contributor.uri }] if contributor.uri)
        }.compact

        object.keys == [:name] ? contributor.name : object
      end

      def subject subject
        object = { name: subject.name, code: subject.code, scheme: subject.scheme }.compact

        object.keys == [:name] ? subject.name : object
      end

      def belongs_to
        series = Values.one_or_many(publication.series.map { series it })

        { series: } if series
      end

      def series series
        object = {
          name:     series.name,
          position: series.position,
          links:    ([{ href: series.uri }] if series.uri)
        }.compact

        object.keys == [:name] ? series.name : object
      end
    end
  end
end
