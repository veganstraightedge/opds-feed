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

      # The entry as a Publication. Blank elements are left out.
      def publication
        Publication.new title:        title || raise(ParseError, 'An entry has no title'),
                        authors:      contributors('atom:author'),
                        content:      node.text_at('atom:content'),
                        contributors: contributors('atom:contributor'),
                        identifier:   node.text_at('atom:id'),
                        images:       links.select { image? it },
                        language:     dublin_core('language'),
                        links:        links.reject { image? it },
                        published:    dublin_core('issued') || node.text_at('atom:published'),
                        publisher:    dublin_core('publisher'),
                        series:,
                        subjects:,
                        subtitle:     node.text_at('atom:subtitle'),
                        summary:      node.text_at('atom:summary'),
                        updated:      Timestamp.parse(node.text_at('atom:updated'))
      end

      private

      attr_reader :node

      def title = node.text_at('atom:title')

      def link_nodes = node.all('atom:link')

      def links = @links ||= link_nodes.map { LinkReader.new(it).link }

      def image?(link) = link.rel?(Relation::IMAGE) || link.rel?(Relation::THUMBNAIL)

      # A DCMI term, such as dcterms:language, or else the same Dublin Core element, such as dc:language
      def dublin_core(name) = node.text_at("dcterms:#{name}") || node.text_at("dc:#{name}")

      # atom:author or atom:contributor elements, with each contributor's opf:role. Ones without a name are left out.
      def contributors path
        node.all(path).filter_map do |contributor|
          name = contributor.text_at 'atom:name'
          next unless name

          Contributor.new name:,
                          role: contributor.namespaced_attribute('role', namespace: OPF),
                          uri:  contributor.text_at('atom:uri')
        end
      end

      # atom:category elements: the label, or the term without one, as the name, and the term as the code
      def subjects
        node.all('atom:category').filter_map do |category|
          code = category.attribute 'term'
          name = category.attribute('label') || code
          next unless name

          Subject.new name:, code:, scheme: category.attribute('scheme')
        end
      end

      # schema:Series elements, as Feedbooks writes them, with schema.org declared with or without its trailing slash
      def series
        node.all('schema:Series | schemaorg:Series').filter_map do |series|
          namespace = series.element.namespace.href
          name      = series.namespaced_attribute 'name', namespace: namespace
          next unless name

          Series.new name:,
                     position: number(series.namespaced_attribute('position', namespace:)),
                     uri:      series.namespaced_attribute('url', namespace:)
        end
      end

      def number text
        return unless text

        Integer(text, 10, exception: false) || Float(text, exception: false)
      end

      def feed_type?(type) = type && FEED_TYPES.any? { type.start_with? it }
    end
  end
end
