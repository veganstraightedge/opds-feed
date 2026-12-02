module OPDS
  # An OpenSearch description's Image, such as a favicon
  class OpenSearchImage
    attr_reader :height, :type, :url, :width

    def initialize url:, height: nil, type: nil, width: nil
      @height = height
      @type   = type
      @url    = url
      @width  = width
    end

    def to_h = { height:, type:, url:, width: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
