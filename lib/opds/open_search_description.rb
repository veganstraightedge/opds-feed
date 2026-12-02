module OPDS
  # An OpenSearch 1.1 description document, which an OPDS 1.2 feed's search link leads to
  class OpenSearchDescription
    attr_reader :description, :developer, :images, :input_encoding, :language, :output_encoding, :short_name, :urls

    def initialize short_name:,
                   description: nil,
                   developer: nil,
                   images: [],
                   input_encoding: nil,
                   language: nil,
                   output_encoding: nil,
                   urls: []
      @description     = description
      @developer       = developer
      @images          = images
      @input_encoding  = input_encoding
      @language        = language
      @output_encoding = output_encoding
      @short_name      = short_name
      @urls            = urls
    end

    # Reads an OpenSearch description. Raises ParseError when it isn't one.
    def self.from_xml(xml) = OpenSearch::DescriptionReader.new(xml).description

    # The description as an OpenSearch 1.1 description document, pretty-printed UTF-8 XML
    def to_xml = OpenSearch::DescriptionWriter.new(self).to_s

    # The first Url with exactly that type
    def url_for(type) = urls.find { it.type == type }

    # The first Url for Atom with the OPDS catalog profile, else the first for any Atom feed
    def atom_url
      atom_urls = urls.select { it.type.to_s.start_with? 'application/atom+xml' }

      atom_urls.find { it.type.include? 'profile=opds-catalog' } || atom_urls.first
    end

    def to_h
      {
        description:,
        developer:,
        images:          images.map(&:to_h),
        input_encoding:,
        language:,
        output_encoding:,
        short_name:,
        urls:            urls.map(&:to_h)
      }
    end

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
