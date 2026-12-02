module OPDS
  # Tells OPDS 1.2's XML from OPDS 2.0's JSON by the first character that isn't whitespace,
  # after a UTF-8 byte order mark
  class DocumentFormat
    BYTE_ORDER_MARK = "\xEF\xBB\xBF".b.freeze

    def initialize text
      @text = text
    end

    # :atom when it starts with "<", :json when it starts with "{", else nil
    def name
      case @text.to_s.b.delete_prefix(BYTE_ORDER_MARK).lstrip[0]
      when '<' then :atom
      when '{' then :json
      end
    end
  end
end
