module OPDS
  # A link: OPDS 1.2's atom:link, OPDS 2.0's Link Object
  class Link
    # The ways a Page Streaming template's braces are written: as braces, or percent-encoded in either case,
    # as LANraragi sends them
    OPENING_BRACES = ['{', '%7B', '%7b'].freeze
    CLOSING_BRACES = ['}', '%7D', '%7d'].freeze

    attr_reader :count, :facet_group, :height, :href, :indirect_acquisitions, :page_stream, :prices, :rels, :title,
                :type, :width

    # - href: the link's URL, as given (resolving a relative one is the caller's job)
    # - rels: its relations. OPDS 1.2 has one at most; an atom:link without one means "alternate", but it's left empty.
    # - count: the number of items it leads to (1.2 thr:count, 2.0 properties.numberOfItems)
    # - facet_group: the facet group it's in (1.2 opds:facetGroup)
    # - active_facet: whether it's the facet being shown (1.2 opds:activeFacet, 2.0 a facet link with rel "self")
    # - height, width: an image's size, in pixels (2.0)
    # - templated: whether href is an RFC 6570 template (2.0)
    # - prices, indirect_acquisitions: an acquisition's price and what it gives in the end
    # - page_stream: a Page Streaming link's PageStream
    def initialize href:,
                   active_facet: false,
                   count: nil,
                   facet_group: nil,
                   height: nil,
                   indirect_acquisitions: [],
                   page_stream: nil,
                   prices: [],
                   rels: [],
                   templated: false,
                   title: nil,
                   type: nil,
                   width: nil
      @active_facet          = active_facet
      @count                 = count
      @facet_group           = facet_group
      @height                = height
      @href                  = href
      @indirect_acquisitions = indirect_acquisitions
      @page_stream           = page_stream
      @prices                = prices
      @rels                  = rels
      @templated             = templated
      @title                 = title
      @type                  = type
      @width                 = width
    end

    def active_facet? = @active_facet
    def templated?    = @templated

    # The first relation, or nil
    def rel = rels.first

    def rel?(name) = rels.include?(name)

    # Whether any relation is an OPDS 1.2 or 2.0 acquisition relation
    def acquisition? = rels.any? { Relation.acquisition? it }

    # A Page Streaming page's href: the template with {pageNumber} replaced by the page number, which starts at 0,
    # and {maxWidth} by the max width. A client must replace {maxWidth} when it's there, so without a max width
    # it's left empty. Percent-encoded braces, such as %7BpageNumber%7D, are replaced too.
    def page_href page_number:, max_width: nil
      page = replace_variable href, name: 'pageNumber', value: page_number.to_s

      replace_variable page, name: 'maxWidth', value: max_width.to_s
    end

    # An RFC 6570 templated href with the variables given, such as a search link's
    # "/search{?query}" expanded with query: "verne"
    def expand **variables
      values = variables.transform_keys(&:to_s)

      Addressable::Template.new(href).expand(values).to_s
    end

    def to_h
      {
        active_facet:          active_facet?,
        count:,
        facet_group:,
        height:,
        href:,
        indirect_acquisitions: indirect_acquisitions.map(&:to_h),
        page_stream:           page_stream&.to_h,
        prices:                prices.map(&:to_h),
        rels:,
        templated:             templated?,
        title:,
        type:,
        width:
      }
    end

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash

    private

    def replace_variable template, name:, value:
      OPENING_BRACES.product(CLOSING_BRACES).reduce(template) do |replaced, (opening, closing)|
        replaced.gsub "#{opening}#{name}#{closing}", value
      end
    end
  end
end
