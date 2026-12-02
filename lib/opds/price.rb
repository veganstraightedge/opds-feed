module OPDS
  # What an acquisition costs: OPDS 1.2's opds:price, OPDS 2.0's price property
  class Price
    attr_reader :currency, :value

    # - currency: an ISO 4217 code, such as "USD"
    # - value: a BigDecimal, or a string or number read as one
    def initialize currency:, value:
      @currency = currency
      @value    = BigDecimal(value.to_s)
    end

    def to_h = { currency:, value: }

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
