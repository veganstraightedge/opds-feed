module OPDS
  module Atom
    # An XML element, read with the prefixes in NAMESPACES. Text and attributes are read without their surrounding
    # whitespace, and blank ones as nil.
    class Node
      attr_reader :element

      def initialize element
        @element = element
      end

      def all(path) = element.xpath(path, NAMESPACES).map { Node.new it }

      def first(path) = all(path).first

      # The text of the first element at path, or nil when there's none or it's blank
      def text_at(path) = first(path)&.text

      # Its text, or nil when it's blank
      def text = present(element.text)

      # An attribute without a namespace, or nil when it's blank
      def attribute(name) = present(element[name])

      # An attribute in a namespace, such as pse:count, or nil when it's blank
      def namespaced_attribute(name, namespace:) = present(element.attribute_with_ns(name, namespace)&.value)

      def integer(text) = text && Integer(text, 10, exception: false)

      private

      def present(text) = Text.present(text)
    end
  end
end
