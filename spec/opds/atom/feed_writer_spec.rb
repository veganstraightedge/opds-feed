RSpec.describe OPDS::Atom::FeedWriter do
  def write(feed) = described_class.new(feed).to_s

  def round_trip name
    feed = OPDS::Feed.from_atom fixture(name)

    [feed, OPDS::Feed.from_atom(write(feed))]
  end

  describe 'round trips' do
    %w[opds1/cops-recent-additions.xml opds1/feedbooks-search-verne.xml opds1/lanraragi-page-2.xml
       opds1/pse-spec-feed.xml].each do |name|
      it "reads #{name} back as it was read" do
        feed, written = round_trip name

        expect(written).to eq feed
      end
    end

    it 'reads a navigation feed back, each link without a rel given "subsection"' do
      feed, written = round_trip 'opds1/cops-navigation.xml'

      expect(written.navigation.map(&:href)).to eq feed.navigation.map(&:href)
      expect(written.navigation.map(&:title)).to eq feed.navigation.map(&:title)
      expect(written.navigation.map(&:rels)).to all eq ['subsection']
      expect(written.to_h.except(:navigation)).to eq feed.to_h.except(:navigation)
    end
  end

  describe 'the XML' do
    let(:feed) { OPDS::Feed.new title: 'Comics', links: [OPDS::Link.new(href: '/comics', rels: ['self'])] }

    it 'is UTF-8 and declares every namespace on the feed element' do
      document = Nokogiri::XML write(feed)

      expect(document.encoding).to eq 'UTF-8'
      expect(document.root.namespaces).to eq 'xmlns'            => 'http://www.w3.org/2005/Atom',
                                             'xmlns:dcterms'    => 'http://purl.org/dc/terms/',
                                             'xmlns:opds'       => 'http://opds-spec.org/2010/catalog',
                                             'xmlns:opensearch' => 'http://a9.com/-/spec/opensearch/1.1/',
                                             'xmlns:opf'        => 'http://www.idpf.org/2007/opf',
                                             'xmlns:pse'        => 'http://vaemendis.net/opds-pse/ns',
                                             'xmlns:schema'     => 'http://schema.org/',
                                             'xmlns:thr'        => 'http://purl.org/syndication/thread/1.0'
    end

    it 'writes no updated element without an updated time, rather than the time it is written' do
      expect(write(feed)).not_to include '<updated>'
    end

    it 'writes the updated time in UTC' do
      feed = OPDS::Feed.new title: 'Comics', updated: Time.new(2026, 12, 2, 13, 25, 14, '+01:00')

      expect(write(feed)).to include '<updated>2026-12-02T12:25:14Z</updated>'
    end

    it "is identified by the feed's identifier, else its self link's href, else its title" do
      expect(OPDS::Feed.from_atom(write(feed)).identifier).to eq '/comics'
      expect(OPDS::Feed.from_atom(write(OPDS::Feed.new(title: 'Comics'))).identifier).to eq 'Comics'
    end
  end

  describe 'a feed read from OPDS 2.0' do
    let(:feed)    { OPDS::Feed.from_json fixture('opds2/test-catalog-publications.json') }
    let(:written) { OPDS::Feed.from_atom write(feed) }

    it 'writes acquisition short names as OPDS 1.2 relations, one per link' do
      sample = written.publications.find { it.title == 'Sample' }

      expect(sample.links.first.rels).to eq [OPDS::Relation::SAMPLE]
    end

    it "keeps each publication's metadata that OPDS 1.2 has" do
      original    = feed.publications.first
      publication = written.publications.first

      expect(publication.title).to eq original.title
      expect(publication.identifier).to eq original.identifier
      expect(publication.authors.map(&:name)).to eq original.authors.map(&:name)
      expect(publication.language).to eq original.language
      expect(publication.publisher).to eq original.publisher
      expect(publication.published).to eq original.published
      expect(publication.updated).to eq original.updated
      expect(publication.summary).to eq original.summary
      expect(publication.series).to eq original.series
      expect(publication.subjects).to eq original.subjects
      expect(publication.images.map(&:href)).to eq original.images.map(&:href)
    end
  end

  describe 'a feed with groups' do
    let(:feed)    { OPDS::Feed.from_json fixture('opds2/test-catalog-home.json') }
    let(:written) { OPDS::Feed.from_atom write(feed) }

    it "writes groups' navigation links and publications as entries" do
      expect(written.groups).to eq []
      expect(written.publications.size).to eq 2 + 5 + 3
      expect(written.navigation.size).to eq 8 + 2
    end

    it 'gives each entry in a group with a self link a collection link to it' do
      collection = written.publications[2].links.find { it.rel? 'collection' }

      expect(collection).to eq OPDS::Link.new(href:  'https://test.opds.io/2.0/publications.json',
                                              rels:  ['collection'],
                                              title: 'French Classics')
      expect(written.publications.last.links.find { it.rel? 'collection' }).to be_nil
    end
  end

  describe 'facets read from OPDS 2.0' do
    it 'writes each facet with the facet rel and its group, active when its rel was "self"' do
      feed    = OPDS::Feed.from_json fixture('opds2/feedbooks-search-verne.json')
      written = OPDS::Feed.from_atom write(feed)
      english = written.facet_groups.last.active_link

      expect(written.facet_groups.map(&:title)).to eq %w[Sort Language]
      expect(english.title).to eq 'English'
      expect(english.rels).to eq [OPDS::Relation::FACET]
      expect(english.facet_group).to eq 'Language'
    end
  end
end
