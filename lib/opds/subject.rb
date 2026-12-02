module OPDS
  # What a publication is about: OPDS 1.2's atom:category, OPDS 2.0's subject
  class Subject
    attr_reader :code, :name, :scheme

    # - name: 1.2 category label (or term without one), 2.0 name
    # - code: 1.2 category term, 2.0 code
    # - scheme: the vocabulary the code is from
    def initialize name:, code: nil, scheme: nil
      @code   = code
      @name   = name
      @scheme = scheme
    end

    def to_h = { code:, name:, scheme: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
