module OPDS
  # An OpenSearch description's Url: a template for searching, in one type of response
  class OpenSearchURL
    # Values for required parameters that aren't given (OpenSearch 1.1 draft 6)
    DEFAULTS = { 'count' => '', 'startIndex' => '1', 'startPage' => '1' }.freeze

    attr_reader :rel, :template, :type

    def initialize template:, type:, rel: nil
      @rel      = rel
      @template = template
      @type     = type
    end

    # The template with {searchTerms} replaced by the terms, percent-encoded, and each other parameter, such as
    # {count}, {startPage?} or {atom:author}, by the value given for it. Parameters that aren't given are left empty,
    # but startPage and startIndex, when they're required, are 1.
    #
    #   url.search_href(terms: 'jules verne', count: 12)
    def search_href terms:, **parameters
      OpenSearchTemplate.new(template).expand do |name, optional:|
        value = name == 'searchTerms' ? terms : parameters[name.to_sym]

        if value.nil?
          optional ? '' : DEFAULTS.fetch(name, '')
        else
          Addressable::URI.encode_component value.to_s, Addressable::URI::CharacterClasses::UNRESERVED
        end
      end
    end

    def to_h = { rel:, template:, type: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
