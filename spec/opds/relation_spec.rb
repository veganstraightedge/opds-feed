RSpec.describe OPDS::Relation do
  it 'names the OPDS 1.2 acquisition relations' do
    expect(described_class::ACQUISITION).to eq 'http://opds-spec.org/acquisition'
    expect(described_class::OPEN_ACCESS).to eq 'http://opds-spec.org/acquisition/open-access'
    expect(described_class::BORROW).to eq 'http://opds-spec.org/acquisition/borrow'
    expect(described_class::BUY).to eq 'http://opds-spec.org/acquisition/buy'
    expect(described_class::SAMPLE).to eq 'http://opds-spec.org/acquisition/sample'
    expect(described_class::SUBSCRIBE).to eq 'http://opds-spec.org/acquisition/subscribe'
  end

  it 'names the other OPDS relations' do
    expect(described_class::IMAGE).to eq 'http://opds-spec.org/image'
    expect(described_class::THUMBNAIL).to eq 'http://opds-spec.org/image/thumbnail'
    expect(described_class::FACET).to eq 'http://opds-spec.org/facet'
    expect(described_class::CRAWLABLE).to eq 'http://opds-spec.org/crawlable'
    expect(described_class::SHELF).to eq 'http://opds-spec.org/shelf'
    expect(described_class::SUBSCRIPTIONS).to eq 'http://opds-spec.org/subscriptions'
    expect(described_class::SORT_NEW).to eq 'http://opds-spec.org/sort/new'
    expect(described_class::SORT_POPULAR).to eq 'http://opds-spec.org/sort/popular'
    expect(described_class::FEATURED).to eq 'http://opds-spec.org/featured'
    expect(described_class::RECOMMENDED).to eq 'http://opds-spec.org/recommended'
  end

  it 'names the Page Streaming relation' do
    expect(described_class::PAGE_STREAM).to eq 'http://vaemendis.net/opds-pse/stream'
  end

  describe '.short_name' do
    it 'is the OPDS 2.0 name for an OPDS 1.2 acquisition relation' do
      expect(described_class.short_name(described_class::ACQUISITION)).to eq 'acquisition'
      expect(described_class.short_name(described_class::BORROW)).to eq 'borrow'
      expect(described_class.short_name(described_class::BUY)).to eq 'buy'
      expect(described_class.short_name(described_class::OPEN_ACCESS)).to eq 'download'
      expect(described_class.short_name(described_class::SAMPLE)).to eq 'preview'
      expect(described_class.short_name(described_class::SUBSCRIBE)).to eq 'subscribe'
    end

    it 'is any other relation as given' do
      expect(described_class.short_name('self')).to eq 'self'
      expect(described_class.short_name(described_class::IMAGE)).to eq described_class::IMAGE
    end
  end

  describe '.uri' do
    it 'is the OPDS 1.2 URI for an OPDS 2.0 acquisition name' do
      expect(described_class.uri('acquisition')).to eq described_class::ACQUISITION
      expect(described_class.uri('borrow')).to eq described_class::BORROW
      expect(described_class.uri('buy')).to eq described_class::BUY
      expect(described_class.uri('download')).to eq described_class::OPEN_ACCESS
      expect(described_class.uri('preview')).to eq described_class::SAMPLE
      expect(described_class.uri('subscribe')).to eq described_class::SUBSCRIBE
    end

    it 'is any other relation as given' do
      expect(described_class.uri('next')).to eq 'next'
      expect(described_class.uri(described_class::BUY)).to eq described_class::BUY
    end
  end

  describe '.acquisition?' do
    it 'is true for OPDS 1.2 acquisition relations, including ones not in the spec' do
      expect(described_class.acquisition?(described_class::SAMPLE)).to be true
      expect(described_class.acquisition?('http://opds-spec.org/acquisition/lend')).to be true
    end

    it 'is true for OPDS 2.0 acquisition names' do
      expect(described_class.acquisition?('download')).to be true
      expect(described_class.acquisition?('preview')).to be true
    end

    it 'is false for other relations' do
      expect(described_class.acquisition?('self')).to be false
      expect(described_class.acquisition?(described_class::PAGE_STREAM)).to be false
    end
  end
end
