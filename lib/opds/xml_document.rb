module OPDS
  # Parses XML strictly, so a document that isn't well-formed raises a ParseError
  class XMLDocument
    def initialize xml
      @xml = xml
    end

    # The root element
    def root
      document = Nokogiri::XML(@xml.to_s) { it.strict.nonet }
      raise ParseError, 'The document is empty' unless document.root

      document.root
    rescue Nokogiri::XML::SyntaxError => e
      raise ParseError, "The document isn't valid XML: #{e.message}"
    end
  end
end
