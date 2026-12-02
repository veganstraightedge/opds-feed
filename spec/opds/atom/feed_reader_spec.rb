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
