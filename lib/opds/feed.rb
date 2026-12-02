require 'addressable/template'
require 'addressable/uri'
require 'bigdecimal'
require 'date'
require 'json'
require 'nokogiri'
require 'time'

require_relative 'contributor'
require_relative 'document_format'
require_relative 'errors'
require_relative 'facet_group'
require_relative 'feed/version'
require_relative 'group'
require_relative 'indirect_acquisition'
require_relative 'link'
require_relative 'media_type'
require_relative 'open_search_description'
require_relative 'open_search_image'
require_relative 'open_search_template'
require_relative 'open_search_url'
require_relative 'page_stream'
require_relative 'price'
require_relative 'publication'
require_relative 'relation'
require_relative 'series'
require_relative 'subject'
require_relative 'text'
require_relative 'timestamp'
require_relative 'xml_document'

require_relative 'atom/namespaces'
require_relative 'atom/entry_reader'
require_relative 'atom/entry_writer'
require_relative 'atom/feed_reader'
require_relative 'atom/feed_writer'
require_relative 'atom/link_reader'
require_relative 'atom/link_writer'
require_relative 'atom/node'
require_relative 'atom/publication_reader'
require_relative 'atom/publication_writer'

require_relative 'json/document'
require_relative 'json/feed_reader'
require_relative 'json/feed_writer'
require_relative 'json/link_reader'
require_relative 'json/link_writer'
require_relative 'json/publication_object_reader'
require_relative 'json/publication_object_writer'
require_relative 'json/publication_reader'
require_relative 'json/publication_writer'
require_relative 'json/values'

require_relative 'open_search/description_reader'
require_relative 'open_search/description_writer'

module OPDS
  # An OPDS catalog feed, read from or written to OPDS 1.2 (Atom) or OPDS 2.0 (JSON)
  class Feed
    attr_reader :authors, :current_page, :facet_groups, :groups, :icon, :identifier, :items_per_page, :links,
                :navigation, :number_of_items, :publications, :start_index, :subtitle, :title, :updated

    # - identifier: 1.2 atom:id (2.0 feeds have none)
    # - updated: a Time (1.2 atom:updated, 2.0 metadata.modified)
    # - links: the feed's links, but not its facets
    # - navigation: Links to other feeds (2.0 navigation, 1.2 entries without an acquisition or Page Streaming link)
    # - publications: Publications (2.0 publications, 1.2 entries with an acquisition or Page Streaming link)
    # - groups: 2.0 Groups
    # - facet_groups: FacetGroups (2.0 facets, 1.2 facet links by opds:facetGroup)
    # - number_of_items, items_per_page: pagination (2.0 metadata, 1.2 opensearch:totalResults and itemsPerPage)
    # - current_page: 2.0 only; start_index: 1.2 opensearch:startIndex only
    def initialize title:,
                   authors: [],
                   current_page: nil,
                   facet_groups: [],
                   groups: [],
                   icon: nil,
                   identifier: nil,
                   items_per_page: nil,
                   links: [],
                   navigation: [],
                   number_of_items: nil,
                   publications: [],
                   start_index: nil,
                   subtitle: nil,
                   updated: nil
      @authors         = authors
      @current_page    = current_page
      @facet_groups    = facet_groups
      @groups          = groups
      @icon            = icon
      @identifier      = identifier
      @items_per_page  = items_per_page
      @links           = links
      @navigation      = navigation
      @number_of_items = number_of_items
      @publications    = publications
      @start_index     = start_index
      @subtitle        = subtitle
      @title           = title
      @updated         = updated
    end

    # Reads an OPDS 1.2 Atom feed. Raises ParseError when it isn't one.
    def self.from_atom(xml) = Atom::FeedReader.new(xml).feed

    # Reads an OPDS 2.0 JSON feed. Raises ParseError when it isn't one.
    def self.from_json(json) = JSON::FeedReader.new(json).feed

    # Reads an OPDS 1.2 Atom feed or an OPDS 2.0 JSON feed, whichever it is. Raises ParseError when it's neither.
    def self.parse text
      case DocumentFormat.new(text).name
      when :atom then from_atom text
      when :json then from_json text
      else raise ParseError, 'The document is neither XML nor JSON'
      end
    end

    # The feed as an OPDS 1.2 Atom feed, pretty-printed UTF-8 XML
    def to_atom = Atom::FeedWriter.new(self).to_s

    # The feed as an OPDS 2.0 JSON feed, pretty-printed
    def to_json(*) = JSON::FeedWriter.new(self).to_s

    # :acquisition when it has publications, else :navigation
    def kind = publications.empty? ? :navigation : :acquisition

    def first_link    = link_with_rel('first')
    def last_link     = link_with_rel('last')
    def next_link     = link_with_rel('next')
    def search_link   = link_with_rel('search')
    def self_link     = link_with_rel('self')
    def start_link    = link_with_rel('start')
    def up_link       = link_with_rel('up')
    def previous_link = link_with_rel('previous') || link_with_rel('prev')

    def to_h
      {
        authors:         authors.map(&:to_h),
        current_page:,
        facet_groups:    facet_groups.map(&:to_h),
        groups:          groups.map(&:to_h),
        icon:,
        identifier:,
        items_per_page:,
        links:           links.map(&:to_h),
        navigation:      navigation.map(&:to_h),
        number_of_items:,
        publications:    publications.map(&:to_h),
        start_index:,
        subtitle:,
        title:,
        updated:
      }
    end

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash

    private

    def link_with_rel(rel) = links.find { it.rel? rel }
  end
end
