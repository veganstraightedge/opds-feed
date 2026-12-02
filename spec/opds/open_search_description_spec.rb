RSpec.describe OPDS::OpenSearchDescription do
  describe '.from_xml' do
    describe "Standard Ebooks' description" do
      let(:description) { described_class.from_xml fixture('opensearch/standard-ebooks.xml') }

      it 'reads its metadata' do
        expect(description.short_name).to eq 'Standard Ebooks'
        expect(description.description).to eq 'Search the Standard Ebooks catalog.'
        expect(description.developer).to eq 'Standard Ebooks'
        expect(description.language).to eq 'en-US'
        expect(description.input_encoding).to eq 'UTF-8'
        expect(description.output_encoding).to eq 'UTF-8'
      end

      it 'reads its images' do
        expect(description.images.first).to eq OPDS::OpenSearchImage.new(
          url:    'https://standardebooks.org/images/favicons/favicon-16x16.svg',
          height: 16,
          type:   'image/svg+xml',
          width:  16
        )
        expect(description.images.size).to eq 3
      end

      it 'reads its urls' do
        expect(description.urls.map(&:type)).to eq ['application/opensearchdescription+xml', 'text/html',
                                                    'application/xhtml+xml', 'application/atom+xml',
                                                    OPDS::MediaType::ACQUISITION_FEED, OPDS::MediaType::OPDS_JSON]
        expect(description.urls.first.rel).to eq 'self'
      end

      it 'has the URL for OPDS acquisition feeds, to search with' do
        expect(description.atom_url.search_href(terms: 'jane austen', count: 12, startPage: 1))
          .to eq 'https://standardebooks.org/feeds/opds/all?query=jane%20austen&per-page=12&page=1'
      end

      it 'finds a URL by its type' do
        expect(description.url_for(OPDS::MediaType::OPDS_JSON).template)
          .to eq 'https://standardebooks.org/feeds/opds/all?query={searchTerms}&per-page={count}&page={startPage}'
        expect(description.url_for('application/rss+xml')).to be_nil
      end
    end

    it "reads Feedbooks' description, preferring its OPDS acquisition URL" do
      description = described_class.from_xml fixture('opensearch/feedbooks.xml')

      expect(description.short_name).to eq 'Cantook Market'
      expect(description.atom_url.type).to eq OPDS::MediaType::ACQUISITION_FEED
    end

    it "reads COPS' description, using its plain Atom URL" do
      description = described_class.from_xml fixture('opensearch/cops.xml')

      expect(description.atom_url.search_href(terms: 'robot')).to eq 'feed.php?query=robot'
    end

    it 'raises a ParseError for another kind of document' do
      expect { described_class.from_xml fixture('opds1/pse-spec-feed.xml') }.to raise_error OPDS::ParseError
    end
  end

  describe '#atom_url' do
    it 'prefers an Atom URL with the OPDS catalog profile, whatever its kind, to plain Atom' do
      plain   = OPDS::OpenSearchURL.new type: 'application/atom+xml', template: '/atom?q={searchTerms}'
      catalog = OPDS::OpenSearchURL.new type: 'application/atom+xml;profile=opds-catalog', template: '/opds?q={searchTerms}'

      expect(described_class.new(short_name: 'Comics', urls: [plain, catalog]).atom_url).to eq catalog
      expect(described_class.new(short_name: 'Comics', urls: [plain]).atom_url).to eq plain
    end
  end

  describe '#to_xml' do
    it 'writes an OpenSearch description' do
      description = described_class.from_xml fixture('opensearch/standard-ebooks.xml')

      expect(described_class.from_xml(description.to_xml)).to eq description
    end
  end

  it 'is a hash of its attributes, and equals a description with the same ones' do
    description = described_class.new short_name: 'My catalog'

    expect(description.to_h).to eq description: nil, developer: nil, images: [], input_encoding: nil, language: nil,
                                   output_encoding: nil, short_name: 'My catalog', urls: []
    expect(description).to eq described_class.new(short_name: 'My catalog')
    expect(description).to eql described_class.new(short_name: 'My catalog')
    expect(description.hash).to eq described_class.new(short_name: 'My catalog').hash
    expect(description).not_to eq described_class.new(short_name: 'My catalog', language: 'en')
  end
end
