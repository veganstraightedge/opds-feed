module OPDS
  # Reads and writes OpenSearch 1.1 description documents
  module OpenSearch
    NAMESPACE = 'http://a9.com/-/spec/opensearch/1.1/'.freeze

    # Reads an OpenSearch description document as an OpenSearchDescription
    class DescriptionReader
      def initialize xml
        @xml = xml
      end

      def description
        OpenSearchDescription.new short_name:,
                                  description:     text_at('Description'),
                                  developer:       text_at('Developer'),
                                  images:,
                                  input_encoding:  text_at('InputEncoding'),
                                  language:        text_at('Language'),
                                  output_encoding: text_at('OutputEncoding'),
                                  urls:
      end

      private

      def node
        @node ||= begin
          root = XMLDocument.new(@xml).root
          raise ParseError, "The document isn't an OpenSearch description" unless description? root

          Atom::Node.new root
        end
      end

      def description?(root) = root.name == 'OpenSearchDescription' && root.namespace&.href == NAMESPACE

      def text_at(name) = node.text_at("opensearch:#{name}")&.strip

      def short_name = text_at('ShortName') || raise(ParseError, 'The description has no ShortName')

      def urls
        node.all('opensearch:Url').map do |url|
          OpenSearchURL.new template: url.attribute('template').to_s, type: url.attribute('type'), rel: url.attribute('rel')
        end
      end

      def images
        node.all('opensearch:Image').map do |image|
          OpenSearchImage.new url:    image.text.to_s.strip,
                              height: image.integer(image.attribute('height')),
                              type:   image.attribute('type'),
                              width:  image.integer(image.attribute('width'))
        end
      end
    end
  end
end
