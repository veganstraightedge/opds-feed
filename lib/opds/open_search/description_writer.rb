module OPDS
  module OpenSearch
    # Writes an OpenSearchDescription as an OpenSearch 1.1 description document
    class DescriptionWriter
      def initialize description
        @description = description
      end

      # The description as pretty-printed UTF-8 XML
      def to_s
        Nokogiri::XML::Builder.new(encoding: 'UTF-8') { write it }.to_xml
      end

      private

      attr_reader :description

      def write xml
        xml.OpenSearchDescription xmlns: NAMESPACE do
          xml.ShortName description.short_name
          xml.Description description.description if description.description
          xml.Developer description.developer if description.developer
          xml.Language description.language if description.language
          xml.InputEncoding description.input_encoding if description.input_encoding
          xml.OutputEncoding description.output_encoding if description.output_encoding
          description.images.each { write_image xml, it }
          description.urls.each { xml.Url({ type: it.type, rel: it.rel, template: it.template }.compact) }
        end
      end

      def write_image xml, image
        attributes = { type: image.type, width: image.width&.to_s, height: image.height&.to_s }.compact

        xml.Image image.url, attributes
      end
    end
  end
end
