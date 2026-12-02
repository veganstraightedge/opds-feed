module OPDS
  # Facets to filter or sort a feed by, under a title such as "Language":
  # OPDS 1.2 facet links with the same opds:facetGroup, an OPDS 2.0 facet
  class FacetGroup
    attr_reader :links, :title

    def initialize title:, links: []
      @links = links
      @title = title
    end

    # The facet being shown
    def active_link = links.find(&:active_facet?)

    def to_h = { links: links.map(&:to_h), title: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
