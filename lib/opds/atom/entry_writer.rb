module OPDS
  module Atom
    # Writes a Publication as an atom:entry
    class EntryWriter
      # - publication: the Publication
      # - extra_links: links to write after its own, such as a group's collection link
      def initialize publication, extra_links: []
        @extra_links = extra_links
        @publication = publication
      end

      # Writes the entry with the builder, with attributes such as namespace declarations for an entry document
      def write xml, attributes: {}
        xml.entry attributes do
          write_metadata xml
          write_contributors xml
          write_dublin_core xml
          write_subjects xml
          write_series xml
          write_text xml
          publication.links.each { LinkWriter.new(it).write xml }
          publication.images.each { LinkWriter.new(it, rels: image_rels(it)).write xml }
          @extra_links.each { LinkWriter.new(it).write xml }
        end
      end

      private

      attr_reader :publication

      # The publication's identifier, else its self link's href, else its title, as Atom requires an id
      def identifier
        publication.identifier || publication.links.find { it.rel? 'self' }&.href || publication.title
      end

      # An image's rels, or the image rel when it has neither OPDS image rel, as OPDS 2.0 images often don't,
      # so it's read back as an image
      def image_rels image
        return image.rels if image.rel?(Relation::IMAGE) || image.rel?(Relation::THUMBNAIL)

        [Relation::IMAGE]
      end

      def write_metadata xml
        xml.title publication.title
        xml.subtitle publication.subtitle if publication.subtitle
        xml.id_ identifier
        xml.updated Timestamp.format(publication.updated) if publication.updated
      end

      def write_contributors xml
        publication.authors.each do |author|
          xml.author do
            xml.name_ author.name
            xml.uri author.uri if author.uri
          end
        end

        publication.contributors.each do |contributor|
          xml.contributor({ 'opf:role' => contributor.role }.compact) do
            xml.name_ contributor.name
            xml.uri contributor.uri if contributor.uri
          end
        end
      end

      def write_dublin_core xml
        xml['dcterms'].language publication.language if publication.language
        xml['dcterms'].publisher publication.publisher if publication.publisher
        xml['dcterms'].issued publication.published if publication.published
      end

      # atom:category elements: the code (or the name without one) as the term, and the name as the label
      def write_subjects xml
        publication.subjects.each do |subject|
          xml.category({ term: subject.code || subject.name, label: subject.name, scheme: subject.scheme }.compact)
        end
      end

      def write_series xml
        publication.series.each do |series|
          attributes = {
            'schema:name'     => series.name,
            'schema:position' => series.position&.to_s,
            'schema:url'      => series.uri
          }

          xml['schema'].Series attributes.compact
        end
      end

      def write_text xml
        xml.summary publication.summary, type: 'text' if publication.summary
        xml.content publication.content, type: 'text' if publication.content
      end
    end
  end
end
