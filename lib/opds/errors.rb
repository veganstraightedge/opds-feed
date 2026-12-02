module OPDS
  # Anything opds-feed raises
  class Error < StandardError; end

  # A document that isn't an OPDS feed, publication or OpenSearch description, such as invalid XML or JSON,
  # the wrong root element, or a feed without a title
  class ParseError < Error; end
end
