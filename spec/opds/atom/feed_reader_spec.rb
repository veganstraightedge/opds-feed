RSpec.describe OPDS::Atom::FeedReader do
  def read(name) = described_class.new(fixture(name)).feed

  describe 'a navigation feed' do
    let(:feed) { read 'opds1/cops-navigation.xml' }

    it 'reads its metadata' do
      expect(feed.identifier).to eq 'cops:catalog'
      expect(feed.title).to eq 'COPS demo'
      expect(feed.updated).to eq Time.utc(2026, 12, 2, 12, 25, 14)
      expect(feed.icon).to eq 'favicon.ico'
      expect(feed.authors).to eq [OPDS::Contributor.new(name: 'Sébastien Lucas', uri: 'http://blog.slucas.fr')]
    end

    it 'reads its links' do
      expect(feed.links.map(&:rels)).to eq [['start'], ['self'], ['search']]
      expect(feed.start_link).to eq OPDS::Link.new(href:  'feed.php',
                                                   rels:  ['start'],
                                                   title: 'Home',
                                                   type:  OPDS::MediaType::NAVIGATION_FEED)
      expect(feed.search_link.type).to eq OPDS::MediaType::OPEN_SEARCH_DESCRIPTION
    end

    it 'reads each entry without an acquisition link as a navigation link, titled as the entry is' do
      expect(feed.kind).to eq :navigation
      expect(feed.publications).to eq []
      expect(feed.navigation.map(&:title)).to eq ['Authors', 'Series', 'Publishers', 'Tags', 'Ratings', 'Languages',
                                                  'All books', 'Recent additions']
      expect(feed.navigation.first).to eq OPDS::Link.new(href:  'feed.php?page=1',
                                                         title: 'Authors',
                                                         type:  OPDS::MediaType::NAVIGATION_FEED)
    end

    it 'has no facets, groups or pagination' do
      expect(feed.facet_groups).to eq []
      expect(feed.groups).to eq []
      expect(feed.number_of_items).to be_nil
      expect(feed.items_per_page).to be_nil
      expect(feed.start_index).to be_nil
    end
  end

  describe 'an acquisition feed' do
    let(:feed)        { read 'opds1/cops-recent-additions.xml' }
    let(:publication) { feed.publications.first }

    it 'reads each entry with an acquisition link as a publication' do
      expect(feed.kind).to eq :acquisition
      expect(feed.navigation).to eq []
      expect(feed.publications.size).to eq 14
    end

    it "reads a publication's metadata" do
      expect(publication.identifier).to eq 'urn:uuid:d74fec58-06bc-4ba8-b8b4-24a91a58e6f9'
      expect(publication.title).to eq "Alice's Adventures in Wonderland"
      expect(publication.updated).to eq Time.utc(2026, 12, 2, 12, 25, 25)
      expect(publication.authors).to eq [OPDS::Contributor.new(name: 'Lewis Carroll', uri: 'feed.php?page=3&id=3')]
      expect(publication.language).to eq 'English'
      expect(publication.subjects).to eq [OPDS::Subject.new(name: 'Fantasy', code: 'Fantasy'),
                                          OPDS::Subject.new(name: 'Fiction', code: 'Fiction'),
                                          OPDS::Subject.new(name: 'Juvenile', code: 'Juvenile')]
    end

    it 'reads dcterms:issued as when it was published, as given' do
      expect(publication.published).to eq '1897-04-10'
    end

    it 'reads its content as text, whatever its type' do
      expect(publication.content).to start_with "Alice's Adventures in Wonderland (1865) is a novel"
      expect(publication.summary).to be_nil
    end

    it 'reads its images apart from its other links' do
      expect(publication.images.map(&:rels)).to eq [[OPDS::Relation::IMAGE], [OPDS::Relation::THUMBNAIL]]
      expect(publication.cover_link.href).to eq 'fetch.php?id=17'
      expect(publication.thumbnail_link.href).to eq 'fetch.php?height=164&id=17'
      expect(publication.links.map(&:title)).to eq ['MOBI', 'PDF', 'EPUB', 'Other books by Lewis Carroll']
    end

    it 'reads its acquisition links' do
      expect(publication.acquisition_links.map(&:type)).to eq ['application/x-mobipocket-ebook', 'application/pdf',
                                                               'application/epub+zip']
    end
  end

  describe 'a search feed with facets' do
    let(:feed) { read 'opds1/feedbooks-search-verne.xml' }

    it 'reads its OpenSearch pagination' do
      expect(feed.number_of_items).to eq 3853
      expect(feed.items_per_page).to eq 50
      expect(feed.start_index).to eq 1
      expect(feed.current_page).to be_nil
      expect(feed.next_link.href).to eq 'https://catalog.feedbooks.com/search.atom?page=2&query=verne'
    end

    it 'reads its facet links into groups by opds:facetGroup, in order, apart from its other links' do
      expect(feed.facet_groups.map(&:title)).to eq %w[Sort Language]
      expect(feed.facet_groups.last.links.map(&:title)).to eq %w[German English Spanish French Italian Portuguese]
      expect(feed.links.map(&:rel)).to eq %w[self start search next]
    end

    it 'reads which facet is active' do
      expect(feed.facet_groups.first.active_link).to be_nil
      expect(feed.facet_groups.last.active_link).to eq OPDS::Link.new(
        href:         'https://catalog.feedbooks.com/search.atom?languages=en&query=verne',
        active_facet: true,
        facet_group:  'Language',
        rels:         [OPDS::Relation::FACET],
        title:        'English',
        type:         OPDS::MediaType::ACQUISITION_FEED
      )
    end

    it 'reads the series in schema.org declared without its trailing slash' do
      expect(feed.publications.flat_map(&:series)).to include OPDS::Series.new(
        name:     'The Adventures of Captain Hatteras',
        position: 2,
        uri:      'https://catalog.feedbooks.com/series/72586'
      )
    end

    it 'reads text without its surrounding whitespace' do
      summaries = feed.publications.select { it.title.start_with? 'Jules Verne' }.map(&:summary)

      expect(summaries).to include start_with('This volume is a fresh examination')
      expect(summaries).to include start_with('Jules Verne was the prophet')
      expect(summaries.compact).to eq summaries.compact.map(&:strip)
    end

    it 'reads an entry without an acquisition link as a navigation link, even with an alternate entry link' do
      expect(feed.publications.size).to eq 17
      expect(feed.navigation.size).to eq 33
      expect(feed.navigation.first).to eq OPDS::Link.new(href:  'https://catalog.feedbooks.com/item/6385087.atom',
                                                         rels:  ['alternate'],
                                                         title: 'On the Verge of the Verb',
                                                         type:  'application/atom+xml;profile=opds-catalog;type=entry')
    end
  end

  describe 'a feed with facet counts and Page Streaming' do
    let(:feed) { read 'opds1/lanraragi-page-2.xml' }

    it "reads a facet's thr:count" do
      expect(feed.facet_groups.first.links.map(&:count)).to eq [nil, 2, nil, nil, 2, nil]
    end

    it 'reads its subtitle' do
      expect(feed.subtitle).to eq 'LANraragi Demo, running in Docker @ TVC-16'
    end

    it "reads a publication's Page Streaming link, with its percent-encoded template" do
      link = feed.publications.first.page_stream_link

      expect(link.type).to eq 'image/jpeg'
      expect(link.page_stream).to eq OPDS::PageStream.new(count: 30, last_read: 21)
      expect(link).to be_templated
      expect(link.page_href(page_number: 0)).to eq '/api/opds/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/pse?page=0'
    end

    it 'leaves out blank elements' do
      publication = feed.publications.first

      expect(publication.language).to be_nil
      expect(publication.publisher).to eq 'wadamemo'
      expect(publication.published).to eq 'C95'
      expect(feed.publications[1].publisher).to be_nil
      expect(feed.publications[1].published).to eq '1970-01-01T00:00:00Z'
    end
  end

  describe 'the Page Streaming spec example' do
    let(:feed) { read 'opds1/pse-spec-feed.xml' }

    it "reads a Page Streaming link's count, last page read and when" do
      link = feed.publications.first.page_stream_link

      expect(link.page_stream).to eq OPDS::PageStream.new(count:          35,
                                                          last_read:      10,
                                                          last_read_date: Time.utc(2010, 1, 10, 10, 1, 11))
      expect(link.page_href(page_number: 9, max_width: 1080)).to eq '/opds-comics/stream/1217?page=9&width=1080'
    end
  end

  describe 'what is not an Atom feed' do
    it 'raises a ParseError for XML that is not valid' do
      expect { described_class.new('<feed><title>').feed }.to raise_error OPDS::ParseError
    end

    it 'raises a ParseError for another kind of XML document' do
      expect { described_class.new(fixture('opensearch/cops.xml')).feed }.to raise_error OPDS::ParseError
    end

    it 'raises a ParseError for an Atom entry' do
      expect { described_class.new(fixture('opds1/spec-buy-entry.xml')).feed }.to raise_error OPDS::ParseError
    end

    it 'raises a ParseError for a feed without a title' do
      xml = '<feed xmlns="http://www.w3.org/2005/Atom"><id>urn:a</id></feed>'

      expect { described_class.new(xml).feed }.to raise_error OPDS::ParseError, /title/
    end
  end
end
