module OPDS
  # An OpenSearch URL template, scanned character by character for its {parameters}
  class OpenSearchTemplate
    def initialize template
      @template = template
    end

    # The template with each parameter replaced by what the block returns for its name, without a trailing "?",
    # and whether it's optional. An unclosed brace and what follows it are kept as they are.
    def expand
      expanded  = +''
      parameter = nil

      @template.each_char do |character|
        if parameter.nil?
          character == '{' ? parameter = +'' : expanded << character
        elsif character == '}'
          optional = parameter.end_with? '?'
          expanded << yield(parameter.delete_suffix('?'), optional:)
          parameter = nil
        else
          parameter << character
        end
      end

      parameter ? expanded << '{' << parameter : expanded
    end
  end
end
