RSpec.describe OPDS::JSON::PublicationReader do
  describe 'the OPDS 2.0 spec example of a publication' do
    let(:publication) { described_class.new(fixture('opds2/spec-publication.json')).publication }

    it 'reads its metadata' do
      expect(publication.identifier).to eq 'urn:isbn:9780000000002'
      expect(publication.title).to eq 'A Journey into the Center of the Earth'
      expect(publication.language).to eq 'en'
      expect(publication.publisher).to eq 'SciFi Publishing Inc.'
      expect(publication.updated).to eq Time.utc(2016, 2, 22, 11, 31, 38)
      expect(publication.summary).to start_with 'The story involves German professor Otto Lidenbrock'
    end

    it 'reads its author object, with the href of its first link as its URI' do
      expect(publication.authors).to eq [OPDS::Contributor.new(name:       'Jules Verne',
                                                               identifier: 'http://isni.org/isni/0000000121400562',
                                                               sort_as:    'Verne, Jules',
                                                               uri:        '/author/0000000121400562')]
    end

    it 'reads its translator' do
      expect(publication.contributors).to eq [OPDS::Contributor.new(name: 'Frederick Amadeus Malleson', role: 'translator')]
    end

    it 'reads the series it belongs to' do
      expect(publication.series).to eq [OPDS::Series.new(name: 'The Extraordinary Voyages', position: 3, uri: '/series/167')]
    end

    it "reads a link's price and indirect acquisition" do
      buy = publication.acquisition_links.first

      expect(buy.rels).to eq ['buy']
      expect(buy.prices).to eq [OPDS::Price.new(currency: 'USD', value: '4.99')]
      expect(buy.indirect_acquisitions).to eq [OPDS::IndirectAcquisition.new(type: 'application/epub+zip')]
    end

    it 'reads its images, with their sizes' do
      expect(publication.images.map { [it.width, it.height] }).to eq [[800, 1400], [400, 700]]
      expect(publication.cover_link.href).to eq 'http://example.org/cover.jpg'
    end
  end

  it 'raises a ParseError for a publication without a title' do
    expect { described_class.new('{"metadata": {}}').publication }.to raise_error OPDS::ParseError, /title/
  end
end
