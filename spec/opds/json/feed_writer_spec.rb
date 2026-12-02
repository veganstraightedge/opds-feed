RSpec.describe OPDS::JSON::FeedWriter do
  def write(feed) = described_class.new(feed).to_s

  # The hash with every link's rels as OPDS 2.0 short names, as they're written
  def with_short_rels value
    case value
    when Hash  then value.to_h { |key, item| [key, key == :rels ? item.map { OPDS::Relation.short_name it }.uniq : with_short_rels(item)] }
    when Array then value.map { with_short_rels it }
    else            value
    end
  end

  describe 'round trips' do
    %w[opds2/feedbooks-catalog.json opds2/feedbooks-search-verne.json opds2/test-catalog-home.json
       opds2/test-catalog-navigation.json opds2/test-catalog-publications.json].each do |name|
      it "reads #{name} back as it was read, with acquisition relations as OPDS 2.0 short names" do
        feed    = OPDS::Feed.from_json fixture(name)
        written = OPDS::Feed.from_json write(feed)

        expect(written.to_h).to eq with_short_rels(feed.to_h)
      end
    end

    it 'reads a feed whose relations are short names back as it was read' do
      feed = OPDS::Feed.from_json fixture('opds2/test-catalog-navigation.json')

      expect(OPDS::Feed.from_json(write(feed))).to eq feed
    end

    it 'writes OPDS 1.2 acquisition relations as OPDS 2.0 short names' do
      feed    = OPDS::Feed.from_json fixture('opds2/test-catalog-home.json')
      written = OPDS::Feed.from_json write(feed)

      expect(written.groups.first.publications.first.links.first.rels).to eq ['download']
    end
  end

  describe 'the JSON' do
    let(:feed) { OPDS::Feed.new title: 'Comics', links: [OPDS::Link.new(href: '/comics.json', rels: ['self'])] }

    it 'leaves out blank values' do
      expect(JSON.parse(write(feed))).to eq 'metadata' => { 'title' => 'Comics' },
                                            'links'    => [{ 'href' => '/comics.json', 'rel' => 'self' }]
    end

    it 'writes several rels as an array, and a templated link' do
      links = [OPDS::Link.new(href: '/a', rels: %w[first self]), OPDS::Link.new(href: '/s{?query}', templated: true)]
      json  = JSON.parse write(OPDS::Feed.new(title: 'Comics', links:))

      expect(json['links']).to eq [{ 'href' => '/a', 'rel' => %w[first self] },
                                   { 'href' => '/s{?query}', 'templated' => true }]
    end

    it 'writes a link whose rels translate to the same short name with that one rel' do
      feed   = OPDS::Feed.from_json fixture('opds2/test-catalog-publications.json')
      sample = JSON.parse(write(feed))['publications'].find { it['metadata']['title'] == 'Sample' }

      expect(sample['links'].first['rel']).to eq 'preview'
    end

    it 'sorts keys at every level, as OPDS.swift does, so both write the same JSON' do
      feed        = OPDS::Feed.from_json fixture('opds2/test-catalog-home.json')
      json        = JSON.parse write(feed)
      publication = json['publications'].first

      expect(json.keys).to eq %w[groups links metadata navigation publications]
      expect(publication.keys).to eq %w[images links metadata]
      expect(publication['metadata'].keys).to eq publication['metadata'].keys.sort
      expect(publication['images'].first.keys).to eq %w[height href type width]
    end

    it 'does not escape slashes' do
      expect(write(feed)).to include '"/comics.json"'
    end
  end

  describe 'a feed read from OPDS 1.2' do
    let(:feed)    { OPDS::Feed.from_atom fixture('opds1/lanraragi-page-2.xml') }
    let(:json)    { JSON.parse write(feed) }
    let(:written) { OPDS::Feed.from_json write(feed) }

    it 'writes Page Streaming links with their attributes as properties' do
      stream = json['publications'].first['links'].find { it['rel'] == OPDS::Relation::PAGE_STREAM }

      expect(stream['properties']).to eq 'pse:count' => 30, 'pse:lastRead' => 21
      expect(stream['templated']).to be true
      page_stream = feed.publications.first.page_stream_link.page_stream

      expect(written.publications.first.page_stream_link.page_stream).to eq page_stream
    end

    it 'writes acquisition relations as OPDS 2.0 short names' do
      expect(written.publications.first.acquisition_links.first.rels).to eq ['acquisition']
    end

    it 'writes facets without the facet rel, the active one with rel "self"' do
      facets = json['facets'].first

      expect(facets['metadata']).to eq 'title' => 'Categories'
      expect(facets['links'].first).to eq 'href' => '/api/opds', 'rel' => 'self', 'title' => 'All Archives'
      expect(facets['links'][1]['properties']).to eq 'numberOfItems' => 2
      expect(written.facet_groups.first.active_link.title).to eq 'All Archives'
    end

    it 'writes its pagination and metadata that OPDS 2.0 has' do
      search = OPDS::Feed.from_atom fixture('opds1/feedbooks-search-verne.xml')

      expect(JSON.parse(write(search))['metadata']).to eq 'title'         => 'verne',
                                                          'modified'      => '2026-12-02T12:26:08Z',
                                                          'numberOfItems' => 3853,
                                                          'itemsPerPage'  => 50
    end

    it "keeps each publication's metadata" do
      original    = feed.publications.first
      publication = written.publications.first

      expect(publication.to_h.except(:links)).to eq original.to_h.except(:links)
    end
  end

  describe 'groups' do
    it 'writes their metadata, links, navigation and publications' do
      feed  = OPDS::Feed.from_json fixture('opds2/test-catalog-home.json')
      group = JSON.parse(write(feed))['groups'].first

      expect(group['metadata']).to eq 'title' => 'French Classics', 'numberOfItems' => 5
      expect(group['links'].size).to eq 1
      expect(group['publications'].size).to eq 5
    end
  end
end
