RSpec.describe OPDS::Atom::PublicationReader do
  def read(name) = described_class.new(fixture(name)).publication

  describe 'a complete entry from Feedbooks' do
    let(:publication) { read 'opds1/feedbooks-entry.xml' }

    it 'reads its metadata' do
      expect(publication.identifier).to eq 'https://www.feedbooks.com/item/7021492'
      expect(publication.title).to eq 'Broken Bond'
      expect(publication.language).to eq 'en'
      expect(publication.publisher).to eq 'Clipper Audiobooks'
      expect(publication.published).to eq '2025-06-30'
      expect(publication.updated).to eq Time.utc(2026, 9, 11, 9, 35, 26)
      expect(publication.summary).to start_with 'Bonds are tested in a gripping story'
      expect(publication.content).to start_with '<p>Bonds are tested in a gripping story'
    end

    it 'reads its author, and each contributor with its role as given' do
      author_uri      = 'https://catalog.feedbooks.com/browse/recent.atom?author_ids=1076583&languages=en'
      contributor_uri = 'https://catalog.feedbooks.com/browse/recent.atom?contributor_ids=1497477&languages=en'

      expect(publication.authors).to eq [OPDS::Contributor.new(name: 'Kerry Barnes', uri: author_uri)]
      expect(publication.contributors).to eq [
        OPDS::Contributor.new(name: 'Annie Aldington', role: 'nrt', uri: contributor_uri),
        OPDS::Contributor.new(name: 'Annie Aldington', uri: contributor_uri)
      ]
    end

    it 'reads its schema:Series' do
      expect(publication.series).to eq [OPDS::Series.new(name:     'Carrie Verne',
                                                         position: 3,
                                                         uri:      'https://catalog.feedbooks.com/series/177192')]
    end

    it 'reads its categories as subjects' do
      expect(publication.subjects.first).to eq OPDS::Subject.new(name:   'Fiction',
                                                                 code:   'FBFIC000000',
                                                                 scheme: 'http://www.feedbooks.com/categories')
      expect(publication.subjects.map(&:name)).to eq ['Fiction', 'Mystery & detective', 'Thrillers', 'General']
    end

    it 'reads it even without an acquisition link' do
      expect(publication.acquisition_links).to eq []
      expect(publication.links.map(&:rel)).to eq ['alternate', 'self', 'http://www.feedbooks.com/opds/same_series',
                                                  'http://www.feedbooks.com/opds/same_author', 'related']
      expect(publication.images.size).to eq 2
    end
  end

  describe 'the OPDS 1.2 spec example of an entry to buy' do
    let(:publication) { read 'opds1/spec-buy-entry.xml' }

    it 'reads dc: elements in the DCMI terms namespace' do
      expect(publication.language).to eq 'en'
      expect(publication.published).to eq '1917'
    end

    it 'reads its summary and content' do
      expect(publication.summary).to start_with 'The story of the son of the Bob'
      expect(publication.content).to include 'Bob begins his humble life'
    end

    it 'reads the price of each acquisition link' do
      expect(publication.acquisition_links.map(&:prices)).to eq [
        [OPDS::Price.new(currency: 'USD', value: '1.99')],
        [OPDS::Price.new(currency: 'EUR', value: '10.99')]
      ]
    end

    it 'reads nested indirect acquisitions' do
      zip = OPDS::IndirectAcquisition.new type:     'application/zip',
                                          children: [
                                            OPDS::IndirectAcquisition.new(type: 'application/epub+zip'),
                                            OPDS::IndirectAcquisition.new(type: 'application/pdf'),
                                            OPDS::IndirectAcquisition.new(type: 'application/x-mobipocket-ebook')
                                          ]

      expect(publication.acquisition_links.map(&:indirect_acquisitions)).to eq [
        [OPDS::IndirectAcquisition.new(type: 'audio/mpeg')],
        [zip]
      ]
    end
  end

  describe 'an entry from LANraragi' do
    let(:publication) { read 'opds1/lanraragi-entry.xml' }

    it 'leaves out blank elements' do
      expect(publication.authors).to eq []
      expect(publication.language).to be_nil
      expect(publication.publisher).to be_nil
    end

    it 'reads atom:published when dcterms:issued is blank' do
      expect(publication.published).to eq '2026-07-13T21:11:12Z'
    end

    it 'reads its Page Streaming link' do
      link = publication.page_stream_link

      expect(link.page_stream).to eq OPDS::PageStream.new(count: 10)
      expect(link.page_href(page_number: 9)).to eq '/api/opds/c3f5875c3ffd57a12eb17d200192b57f6638b257/pse?page=9'
    end

    it 'reads a category without a label' do
      expect(publication.subjects).to eq [OPDS::Subject.new(name: 'Archive', code: 'Archive')]
    end
  end

  describe 'what is not an Atom entry' do
    it 'raises a ParseError for an Atom feed' do
      expect { described_class.new(fixture('opds1/pse-spec-feed.xml')).publication }.to raise_error OPDS::ParseError
    end

    it 'raises a ParseError for an entry without a title' do
      xml = '<entry xmlns="http://www.w3.org/2005/Atom"><id>urn:a</id></entry>'

      expect { described_class.new(xml).publication }.to raise_error OPDS::ParseError, /title/
    end
  end
end
