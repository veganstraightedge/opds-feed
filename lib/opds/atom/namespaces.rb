module OPDS
  # Reads and writes OPDS 1.2: Atom feeds and entries
  module Atom
    ATOM        = 'http://www.w3.org/2005/Atom'.freeze
    DC_ELEMENTS = 'http://purl.org/dc/elements/1.1/'.freeze
    DCTERMS     = 'http://purl.org/dc/terms/'.freeze
    OPDS_CATALOG = 'http://opds-spec.org/2010/catalog'.freeze
    OPENSEARCH   = 'http://a9.com/-/spec/opensearch/1.1/'.freeze
    OPF          = 'http://www.idpf.org/2007/opf'.freeze
    PSE          = 'http://vaemendis.net/opds-pse/ns'.freeze
    SCHEMA       = 'http://schema.org/'.freeze
    THR          = 'http://purl.org/syndication/thread/1.0'.freeze

    # Feedbooks declares schema.org without its trailing slash in some feeds
    SCHEMA_WITHOUT_SLASH = 'http://schema.org'.freeze

    # The prefixes XPath queries use, whatever prefixes a document uses
    NAMESPACES = {
      'atom'       => ATOM,
      'dc'         => DC_ELEMENTS,
      'dcterms'    => DCTERMS,
      'opds'       => OPDS_CATALOG,
      'opensearch' => OPENSEARCH,
      'opf'        => OPF,
      'pse'        => PSE,
      'schema'     => SCHEMA,
      'schemaorg'  => SCHEMA_WITHOUT_SLASH,
      'thr'        => THR
    }.freeze

    # The namespaces written on every feed and entry document's root element
    DECLARATIONS = {
      'xmlns'            => ATOM,
      'xmlns:dcterms'    => DCTERMS,
      'xmlns:opds'       => OPDS_CATALOG,
      'xmlns:opensearch' => OPENSEARCH,
      'xmlns:opf'        => OPF,
      'xmlns:pse'        => PSE,
      'xmlns:schema'     => SCHEMA,
      'xmlns:thr'        => THR
    }.freeze
  end
end
