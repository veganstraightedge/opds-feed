module OPDS
  # An author or another contributor: OPDS 1.2's atom:author and atom:contributor, OPDS 2.0's Contributor Object
  class Contributor
    attr_reader :identifier, :name, :role, :sort_as, :uri

    # - role: what they did, as the feed says: an OPDS 2.0 role such as "translator", or a 1.2 opf:role
    #   such as "nrt", kept as given
    # - uri: 1.2 atom:uri, or the first of a 2.0 Contributor Object's links
    def initialize name:, identifier: nil, role: nil, sort_as: nil, uri: nil
      @identifier = identifier
      @name       = name
      @role       = role
      @sort_as    = sort_as
      @uri        = uri
    end

    def to_h = { identifier:, name:, role:, sort_as:, uri: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
