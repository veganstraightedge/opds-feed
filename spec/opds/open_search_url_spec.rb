RSpec.describe OPDS::OpenSearchURL do
  def url(template) = described_class.new(type: OPDS::MediaType::ACQUISITION_FEED, template:)

  it 'has a type, a template and no rel by default' do
    url = url 'feed.php?query={searchTerms}'

    expect(url.type).to eq OPDS::MediaType::ACQUISITION_FEED
    expect(url.template).to eq 'feed.php?query={searchTerms}'
    expect(url.rel).to be_nil
  end

  describe '#search_href' do
    it 'puts the search terms in the template, percent-encoded' do
      expect(url('feed.php?query={searchTerms}').search_href(terms: 'jules verne & co'))
        .to eq 'feed.php?query=jules%20verne%20%26%20co'
    end

    it 'keeps unreserved characters and encodes UTF-8' do
      expect(url('/s?q={searchTerms}').search_href(terms: 'a-b_c.d~é')).to eq '/s?q=a-b_c.d~%C3%A9'
    end

    it 'puts in the parameters given' do
      template = 'https://standardebooks.org/feeds/opds/all?query={searchTerms}&per-page={count}&page={startPage}'

      expect(url(template).search_href(terms: 'fiction', count: 12, startPage: 2))
        .to eq 'https://standardebooks.org/feeds/opds/all?query=fiction&per-page=12&page=2'
    end

    it 'leaves count empty and starts at page and index 1 when they are not given' do
      template = '/s?q={searchTerms}&n={count}&p={startPage}&i={startIndex}'

      expect(url(template).search_href(terms: 'robot')).to eq '/s?q=robot&n=&p=1&i=1'
    end

    it 'leaves an optional parameter that is not given empty' do
      expect(url('/s?q={searchTerms}&p={startPage?}&l={language?}').search_href(terms: 'robot')).to eq '/s?q=robot&p=&l='
    end

    it 'puts in a qualified parameter' do
      expect(url('/s?q={searchTerms}&a={atom:author?}').search_href(terms: 'robot', 'atom:author': 'Asimov'))
        .to eq '/s?q=robot&a=Asimov'
    end

    it 'leaves an unclosed brace as it is' do
      expect(url('/s?q={searchTerms}&x={oops').search_href(terms: 'robot')).to eq '/s?q=robot&x={oops'
    end
  end

  it 'is a hash of its attributes, and equals a URL with the same ones' do
    url = url 'feed.php?query={searchTerms}'

    expect(url.to_h).to eq rel: nil, template: 'feed.php?query={searchTerms}', type: OPDS::MediaType::ACQUISITION_FEED
    expect(url).to eq url('feed.php?query={searchTerms}')
    expect(url).to eql url('feed.php?query={searchTerms}')
    expect(url.hash).to eq url('feed.php?query={searchTerms}').hash
    expect(url).not_to eq url('feed.php?q={searchTerms}')
  end
end
