module OPDS
  # A publication: an OPDS 1.2 entry with an acquisition or Page Streaming link, or an OPDS 2.0 publication
  class Publication
    attr_reader :authors, :content, :contributors, :identifier, :images, :language, :links, :number_of_pages,
                :published, :publisher, :series, :subjects, :subtitle, :summary, :title, :updated

    # - identifier: 1.2 atom:id, 2.0 metadata.identifier
    # - authors: Contributors; contributors: the other Contributors, each with its role
    # - published: as given, since a partial date like "1917" is valid (1.2 dcterms:issued, else atom:published)
    # - updated: a Time (1.2 atom:updated, 2.0 metadata.modified)
    # - summary: 1.2 atom:summary, 2.0 description; content: 1.2 atom:content
    # - links: every link but images, including acquisition and Page Streaming links
    # - images: covers and thumbnails, with their rels
    def initialize title:,
                   authors: [],
                   content: nil,
                   contributors: [],
                   identifier: nil,
                   images: [],
                   language: nil,
                   links: [],
                   number_of_pages: nil,
                   published: nil,
                   publisher: nil,
                   series: [],
                   subjects: [],
                   subtitle: nil,
                   summary: nil,
                   updated: nil
      @authors         = authors
      @content         = content
      @contributors    = contributors
      @identifier      = identifier
      @images          = images
      @language        = language
      @links           = links
      @number_of_pages = number_of_pages
      @published       = published
      @publisher       = publisher
      @series          = series
      @subjects        = subjects
      @subtitle        = subtitle
      @summary         = summary
      @title           = title
      @updated         = updated
    end

    # Reads an OPDS 1.2 entry document. Raises ParseError when it isn't one.
    def self.from_atom(xml) = Atom::PublicationReader.new(xml).publication

    # Reads an OPDS 2.0 publication document. Raises ParseError when it isn't one.
    def self.from_json(json) = JSON::PublicationReader.new(json).publication

    # The publication as an OPDS 1.2 entry document, pretty-printed UTF-8 XML
    def to_atom = Atom::PublicationWriter.new(self).to_s

    # The publication as an OPDS 2.0 publication document, pretty-printed JSON
    def to_json(*) = JSON::PublicationWriter.new(self).to_s

    def acquisition_links = links.select(&:acquisition?)

    # The first Page Streaming link
    def page_stream_link = links.find { it.rel? Relation::PAGE_STREAM }

    # The image with rel http://opds-spec.org/image, else the first that isn't a thumbnail
    def cover_link
      images.find { it.rel? Relation::IMAGE } || images.find { !it.rel? Relation::THUMBNAIL }
    end

    # The image with rel http://opds-spec.org/image/thumbnail, else the cover
    def thumbnail_link = images.find { it.rel? Relation::THUMBNAIL } || cover_link

    def to_h
      {
        authors:         authors.map(&:to_h),
        content:,
        contributors:    contributors.map(&:to_h),
        identifier:,
        images:          images.map(&:to_h),
        language:,
        links:           links.map(&:to_h),
        number_of_pages:,
        published:,
        publisher:,
        series:          series.map(&:to_h),
        subjects:        subjects.map(&:to_h),
        subtitle:,
        summary:,
        title:,
        updated:
      }
    end

    def ==(other) = other.instance_of?(self.class) && other.to_h == to_h
    alias eql? ==

    def hash = [self.class, to_h].hash
  end
end
