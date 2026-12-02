module OPDS
  # A series a publication belongs to: OPDS 2.0's belongsTo.series, or schema:Series in OPDS 1.2 (as Feedbooks writes it)
  class Series
    attr_reader :name, :position, :uri

    # - position: where the publication is in it, a number as read, such as 3 or 0.2
    # - uri: 1.2 schema:url, or the first of a 2.0 series object's links
    def initialize name:, position: nil, uri: nil
      @name     = name
      @position = position
      @uri      = uri
    end

    def to_h = { name:, position:, uri: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
