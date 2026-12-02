module OPDS
  # The media types of OPDS documents, for a link's type
  module MediaType
    ACQUISITION_FEED        = 'application/atom+xml;profile=opds-catalog;kind=acquisition'.freeze
    ENTRY                   = 'application/atom+xml;type=entry;profile=opds-catalog'.freeze
    NAVIGATION_FEED         = 'application/atom+xml;profile=opds-catalog;kind=navigation'.freeze
    OPDS_JSON               = 'application/opds+json'.freeze
    OPEN_SEARCH_DESCRIPTION = 'application/opensearchdescription+xml'.freeze
    PUBLICATION_JSON        = 'application/opds-publication+json'.freeze
  end
end
