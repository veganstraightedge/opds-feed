module OPDS
  # An OPDS 2.0 group: a titled set of navigation links or publications in a feed
  class Group
    attr_reader :links, :navigation, :number_of_items, :publications, :title

    def initialize title:, links: [], navigation: [], number_of_items: nil, publications: []
      @links           = links
      @navigation      = navigation
      @number_of_items = number_of_items
      @publications    = publications
      @title           = title
    end

    # Its link with rel "self", where the whole group is
    def self_link = links.find { it.rel? 'self' }

    def to_h
      {
        links:           links.map(&:to_h),
        navigation:      navigation.map(&:to_h),
        number_of_items:,
        publications:    publications.map(&:to_h),
        title:
      }
    end

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
