module OPDS
  # A Page Streaming link's attributes (OPDS-PSE 1.2): how many pages there are, and the last one read
  class PageStream
    attr_reader :count, :last_read, :last_read_date

    # - count: the number of pages (pse:count)
    # - last_read: the last page read (pse:lastRead). The spec says its numbering starts at 1, though the
    #   href's {pageNumber} starts at 0. It's kept as given.
    # - last_read_date: when it was read, as a Time (pse:lastReadDate)
    def initialize count:, last_read: nil, last_read_date: nil
      @count          = count
      @last_read      = last_read
      @last_read_date = last_read_date
    end

    def to_h = { count:, last_read:, last_read_date: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
