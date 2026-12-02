RSpec.describe OPDS::Feed do
  it 'has a version number' do
    expect(OPDS::Feed::VERSION).not_to be_nil
  end

  describe '.new' do
    it 'has a title, and nothing else by default' do
      feed = described_class.new title: 'COPS demo'

      expect(feed.title).to eq 'COPS demo'
      expect(feed.to_h.except(:title).values).to all(be_nil.or(eq([])))
    end
  end

  describe '.from_atom' do
    it 'reads an OPDS 1.2 Atom feed' do
      expect(described_class.from_atom(fixture('opds1/cops-navigation.xml')).title).to eq 'COPS demo'
    end
  end

  describe '.from_json' do
    it 'reads an OPDS 2.0 JSON feed' do
      expect(described_class.from_json(fixture('opds2/test-catalog-home.json')).title).to eq 'OPDS 2.0 Test Catalog'
    end
  end

  describe '.parse' do
    it 'reads an OPDS 1.2 Atom feed' do
      expect(described_class.parse(fixture('opds1/lanraragi-page-2.xml')).title).to eq 'LANraragi Demo'
    end

    it 'reads an OPDS 2.0 JSON feed' do
      expect(described_class.parse(fixture('opds2/feedbooks-catalog.json')).title).to eq 'Cantook Market'
    end

    it 'raises a ParseError for anything else' do
      expect { described_class.parse('Not Found') }.to raise_error OPDS::ParseError
    end
  end

  describe '#to_atom' do
    it 'writes an OPDS 1.2 Atom feed' do
      feed = described_class.from_atom fixture('opds1/pse-spec-feed.xml')

      expect(described_class.from_atom(feed.to_atom)).to eq feed
    end
  end

  describe '#to_json' do
    it 'writes an OPDS 2.0 JSON feed' do
      feed = described_class.from_json fixture('opds2/test-catalog-navigation.json')

      expect(described_class.from_json(feed.to_json)).to eq feed
    end
  end

  describe 'between OPDS 1.2 and 2.0' do
    it 'keeps a Page Streaming feed through JSON and back to Atom, but for what OPDS 2.0 has no place for' do
      feed  = described_class.from_atom fixture('opds1/pse-spec-feed.xml')
      again = described_class.from_atom described_class.from_json(feed.to_json).to_atom

      expect(again.publications).to eq feed.publications
      expect(again.links).to eq feed.links
      expect(again.title).to eq feed.title
      expect(again.updated).to eq feed.updated
      expect(again.identifier).to eq '/opds-comics/recent'
    end

    it 'keeps an OPDS 2.0 navigation feed through Atom and back to JSON, each link without a rel given "subsection"' do
      feed  = described_class.from_json fixture('opds2/test-catalog-navigation.json')
      again = described_class.from_json described_class.from_atom(feed.to_atom).to_json

      expect(again.links).to eq feed.links
      expect(again.navigation.map(&:href)).to eq feed.navigation.map(&:href)
      expected_rels = feed.navigation.map { it.rels.empty? ? ['subsection'] : it.rels }

      expect(again.navigation.map(&:rels)).to eq expected_rels
    end
  end

  describe '#kind' do
    it 'is :acquisition with publications' do
      feed = described_class.new title: 'Recent', publications: [OPDS::Publication.new(title: 'Moby-Dick')]

      expect(feed.kind).to eq :acquisition
    end

    it 'is :navigation without' do
      feed = described_class.new title: 'Home', navigation: [OPDS::Link.new(href: '/recent', title: 'Recent')]

      expect(feed.kind).to eq :navigation
    end
  end

  describe 'links by relation' do
    let(:feed) do
      links = %w[self start search next first last up].map { OPDS::Link.new href: "/#{it}", rels: [it] }

      described_class.new title: 'Recent', links: links + [OPDS::Link.new(href: '/prev', rels: ['prev'])]
    end

    it 'finds each link by its rel' do
      expect(feed.self_link.href).to eq '/self'
      expect(feed.start_link.href).to eq '/start'
      expect(feed.search_link.href).to eq '/search'
      expect(feed.next_link.href).to eq '/next'
      expect(feed.first_link.href).to eq '/first'
      expect(feed.last_link.href).to eq '/last'
      expect(feed.up_link.href).to eq '/up'
    end

    it 'finds the previous link by "prev" or "previous"' do
      previous = described_class.new title: 'Recent', links: [OPDS::Link.new(href: '/previous', rels: ['previous'])]

      expect(feed.previous_link.href).to eq '/prev'
      expect(previous.previous_link.href).to eq '/previous'
    end

    it 'is nil without one' do
      expect(described_class.new(title: 'Home').next_link).to be_nil
    end
  end

  describe '#==' do
    it 'equals a feed with the same attributes' do
      feed = described_class.new title: 'Home', links: [OPDS::Link.new(href: '/', rels: ['self'])]
      same = described_class.new title: 'Home', links: [OPDS::Link.new(href: '/', rels: ['self'])]

      expect(feed).to eq same
      expect(feed).to eql same
      expect(feed.hash).to eq same.hash
      expect(feed).not_to eq described_class.new(title: 'Home')
    end
  end
end
