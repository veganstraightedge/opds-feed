module OPDS
  # Link relations OPDS defines, and the mapping between OPDS 1.2's acquisition relations and OPDS 2.0's
  # short names (OPDS 2.0 section 5.3). Both forms are compliant in OPDS 2.0.
  module Relation
    ACQUISITION = 'http://opds-spec.org/acquisition'.freeze
    BORROW      = 'http://opds-spec.org/acquisition/borrow'.freeze
    BUY         = 'http://opds-spec.org/acquisition/buy'.freeze
    OPEN_ACCESS = 'http://opds-spec.org/acquisition/open-access'.freeze
    SAMPLE      = 'http://opds-spec.org/acquisition/sample'.freeze
    SUBSCRIBE   = 'http://opds-spec.org/acquisition/subscribe'.freeze

    CRAWLABLE     = 'http://opds-spec.org/crawlable'.freeze
    FACET         = 'http://opds-spec.org/facet'.freeze
    FEATURED      = 'http://opds-spec.org/featured'.freeze
    IMAGE         = 'http://opds-spec.org/image'.freeze
    RECOMMENDED   = 'http://opds-spec.org/recommended'.freeze
    SHELF         = 'http://opds-spec.org/shelf'.freeze
    SORT_NEW      = 'http://opds-spec.org/sort/new'.freeze
    SORT_POPULAR  = 'http://opds-spec.org/sort/popular'.freeze
    SUBSCRIPTIONS = 'http://opds-spec.org/subscriptions'.freeze
    THUMBNAIL     = 'http://opds-spec.org/image/thumbnail'.freeze

    # The OPDS Page Streaming Extension's link to a publication's pages
    PAGE_STREAM = 'http://vaemendis.net/opds-pse/stream'.freeze

    # OPDS 2.0's short name for each OPDS 1.2 acquisition relation
    SHORT_NAMES = {
      ACQUISITION => 'acquisition',
      BORROW      => 'borrow',
      BUY         => 'buy',
      OPEN_ACCESS => 'download',
      SAMPLE      => 'preview',
      SUBSCRIBE   => 'subscribe'
    }.freeze

    # OPDS 1.2's URI for each OPDS 2.0 acquisition short name
    URIS = SHORT_NAMES.invert.freeze

    # The OPDS 2.0 short name for an OPDS 1.2 acquisition relation, or the relation as given
    def self.short_name(relation) = SHORT_NAMES.fetch(relation, relation)

    # The OPDS 1.2 URI for an OPDS 2.0 acquisition short name, or the relation as given
    def self.uri(relation) = URIS.fetch(relation, relation)

    # Whether the relation is an acquisition: an OPDS 1.2 relation starting with
    # http://opds-spec.org/acquisition, or an OPDS 2.0 short name
    def self.acquisition?(relation) = relation.start_with?(ACQUISITION) || URIS.key?(relation)
  end
end
