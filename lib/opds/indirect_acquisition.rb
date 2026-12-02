module OPDS
  # What an acquisition link's resource gives in the end, such as an EPUB inside a ZIP:
  # OPDS 1.2's opds:indirectAcquisition, OPDS 2.0's indirectAcquisition property
  class IndirectAcquisition
    attr_reader :children, :type

    def initialize type:, children: []
      @children = children
      @type     = type
    end

    def to_h = { type:, children: children.map(&:to_h) }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
