RSpec.describe OPDS::Link do
  describe '.new' do
    it 'has an href, and nothing else by default' do
      link = described_class.new href: '/catalog'

      expect(link.href).to eq '/catalog'
      expect(link.rels).to eq []
      expect(link.type).to be_nil
      expect(link.title).to be_nil
      expect(link).not_to be_templated
      expect(link.height).to be_nil
      expect(link.width).to be_nil
      expect(link.count).to be_nil
      expect(link.facet_group).to be_nil
      expect(link).not_to be_active_facet
      expect(link.prices).to eq []
      expect(link.indirect_acquisitions).to eq []
      expect(link.page_stream).to be_nil
    end
  end

  describe '#rel' do
    it 'is the first relation' do
      expect(described_class.new(href: '/a', rels: [OPDS::Relation::SAMPLE, 'preview']).rel).to eq OPDS::Relation::SAMPLE
    end

    it 'is nil without one' do
      expect(described_class.new(href: '/a').rel).to be_nil
    end
  end

  describe '#rel?' do
    it 'is whether any of its relations is the one given' do
      link = described_class.new href: '/a', rels: [OPDS::Relation::SAMPLE, 'preview']

      expect(link.rel?('preview')).to be true
      expect(link.rel?('self')).to be false
    end
  end

  describe '#acquisition?' do
    it 'is true for an OPDS 1.2 or 2.0 acquisition relation' do
      expect(described_class.new(href: '/a', rels: [OPDS::Relation::BUY])).to be_acquisition
      expect(described_class.new(href: '/a', rels: ['download'])).to be_acquisition
    end

    it 'is false for other relations' do
      expect(described_class.new(href: '/a', rels: ['self'])).not_to be_acquisition
      expect(described_class.new(href: '/a')).not_to be_acquisition
    end
  end

  describe '#page_href' do
    it 'puts the page number in the template' do
      link = described_class.new href: '/stream/1217?page={pageNumber}'

      expect(link.page_href(page_number: 0)).to eq '/stream/1217?page=0'
    end

    it 'puts the page number in a template whose braces are percent-encoded, as LANraragi sends them' do
      link = described_class.new href: '/api/opds/c3f5/pse?page=%7BpageNumber%7D'

      expect(link.page_href(page_number: 4)).to eq '/api/opds/c3f5/pse?page=4'
    end

    it 'reads percent-encoded braces in either case' do
      link = described_class.new href: '/pse?page=%7bpageNumber%7d&width=%7BmaxWidth%7d'

      expect(link.page_href(page_number: 2, max_width: 800)).to eq '/pse?page=2&width=800'
    end

    it 'puts the max width in the template' do
      link = described_class.new href: '/stream/1217?page={pageNumber}&width={maxWidth}'

      expect(link.page_href(page_number: 3, max_width: 1024)).to eq '/stream/1217?page=3&width=1024'
    end

    it 'leaves the max width empty when none is given, since a client must replace it' do
      link = described_class.new href: '/stream/1217?page={pageNumber}&width={maxWidth}'

      expect(link.page_href(page_number: 3)).to eq '/stream/1217?page=3&width='
    end
  end

  describe '#expand' do
    it 'expands an RFC 6570 template' do
      link = described_class.new href: 'https://catalog.feedbooks.com/search.json{?query}', templated: true

      expect(link.expand(query: 'jules verne')).to eq 'https://catalog.feedbooks.com/search.json?query=jules%20verne'
    end

    it 'leaves out variables not given' do
      link = described_class.new href: '/search{?query,page}', templated: true

      expect(link.expand(query: 'verne')).to eq '/search?query=verne'
    end
  end

  describe '#to_h' do
    it 'is a hash of everything about it' do
      link = described_class.new href:                  '/buy',
                                 rels:                  [OPDS::Relation::BUY],
                                 type:                  'text/html',
                                 prices:                [OPDS::Price.new(currency: 'USD', value: '1.99')],
                                 indirect_acquisitions: [OPDS::IndirectAcquisition.new(type: 'audio/mpeg')]

      expect(link.to_h).to eq active_facet:          false,
                              count:                 nil,
                              facet_group:           nil,
                              height:                nil,
                              href:                  '/buy',
                              indirect_acquisitions: [{ type: 'audio/mpeg', children: [] }],
                              page_stream:           nil,
                              prices:                [{ currency: 'USD', value: BigDecimal('1.99') }],
                              rels:                  [OPDS::Relation::BUY],
                              templated:             false,
                              title:                 nil,
                              type:                  'text/html',
                              width:                 nil
    end
  end

  describe '#==' do
    it 'equals a link with the same attributes' do
      link = described_class.new href: '/a', rels: ['self'], page_stream: OPDS::PageStream.new(count: 3)
      same = described_class.new href: '/a', rels: ['self'], page_stream: OPDS::PageStream.new(count: 3)

      expect(link).to eq same
      expect(link).to eql same
      expect(link.hash).to eq same.hash
      expect(link).not_to eq described_class.new(href: '/a', rels: ['self'])
    end
  end
end
