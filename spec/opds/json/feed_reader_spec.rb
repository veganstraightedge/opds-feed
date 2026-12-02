RSpec.describe OPDS::JSON::FeedReader do
  def read(name) = described_class.new(fixture(name)).feed

  describe 'a navigation feed' do
    let(:feed) { read 'opds2/test-catalog-navigation.json' }

    it 'reads its metadata and links' do
      expect(feed.title).to eq 'OPDS 2.0 Test Navigation'
      expect(feed.identifier).to be_nil
      expect(feed.self_link).to eq OPDS::Link.new(href: 'https://test.opds.io/2.0/navigation.json',
                                                  rels: ['self'],
                                                  type: OPDS::MediaType::OPDS_JSON)
    end

    it 'reads its navigation links' do
      expect(feed.kind).to eq :navigation
      expect(feed.navigation.map(&:title)).to eq ['Best Selling (Absolute URI)', 'New Releases (Relative URI)',
                                                  'Staff Picks (Also Relative)', 'Categories (404)',
                                                  'Explore (Navigation Feed)']
      expect(feed.navigation.first.rels).to eq [OPDS::Relation::SORT_POPULAR]
      expect(feed.navigation[2].rels).to eq []
    end
  end

  describe 'a feed with groups' do
    let(:feed) { read 'opds2/test-catalog-home.json' }

    it 'reads its navigation, publications and groups' do
      expect(feed.navigation.size).to eq 8
      expect(feed.publications.map(&:title)).to eq ['Moby-Dick', 'Le Mystère de la chambre jaune']
      expect(feed.groups.map(&:title)).to eq ['French Classics', 'More Navigation', 'English Classics']
    end

    it "reads each group's metadata, links, publications and navigation" do
      french, more, english = feed.groups

      expect(french.number_of_items).to eq 5
      expect(french.self_link.href).to eq 'https://test.opds.io/2.0/publications.json'
      expect(french.publications.size).to eq 5
      expect(more.navigation.map(&:title)).to eq ['French Books', 'English Books']
      expect(more.number_of_items).to be_nil
      expect(english.links).to eq []
      expect(english.publications.size).to eq 3
    end

    it "reads a publication's metadata" do
      publication = feed.groups.first.publications.first

      expect(publication.identifier).to eq 'http://fr.feedbooks.com/book/1474/voyage-au-centre-de-la-terre'
      expect(publication.title).to eq 'Voyage au centre de la Terre'
      expect(publication.authors).to eq [OPDS::Contributor.new(name: 'Jules Verne', sort_as: 'Verne, Jules')]
      expect(publication.language).to eq 'fr'
      expect(publication.updated).to eq Time.utc(2018, 4, 23, 22, 15)
      expect(publication.published).to eq '1864-01-01'
      expect(publication.publisher).to eq 'Feedbooks'
      expect(publication.number_of_pages).to eq 251
      expect(publication.summary).to start_with 'Le professeur Lidenbrock trouve un document'
      expect(publication.content).to be_nil
      expect(publication.subjects).to eq [OPDS::Subject.new(name: 'Science Fiction', code: 'FBFIC028000'),
                                          OPDS::Subject.new(name: 'Action & Aventure', code: 'FBFIC002000')]
    end

    it "reads a publication's links and images" do
      publication = feed.groups.first.publications.first

      expect(publication.acquisition_links.map(&:href)).to eq ['https://test.opds.io/assets/centredelaterre/file.epub']
      expect(publication.images.first).to eq OPDS::Link.new(href:   'https://test.opds.io/assets/centredelaterre/small.jpg',
                                                            type:   'image/jpeg',
                                                            height: 110,
                                                            width:  146)
    end
  end

  describe 'a feed of publications written every way OPDS 2.0 allows' do
    let(:feed) { read 'opds2/test-catalog-publications.json' }

    def publication(title) = feed.publications.find { it.title == title }

    it 'reads its number of items' do
      expect(feed.number_of_items).to eq 14
    end

    it 'reads a title in several languages in English' do
      expect(feed.publications.map(&:title)).to include 'Title in multiple languages'
    end

    it 'reads authors as strings or objects, one or many' do
      expect(publication('Multiple Authors').authors.map(&:name)).to eq ['Jules Verne', 'Second Author']
      expect(publication('Multiple Authors Using Objects').authors.map(&:name)).to eq ['Jules Verne', 'Second Author']
      expect(publication('Author Using an Object').authors).to eq [
        OPDS::Contributor.new(name:       'Jules Verne',
                              identifier: 'http://www.isni.org/isni/0000000121400562',
                              sort_as:    'Verne, Jules',
                              uri:        'https://test.opds.io/2.0/publications.json')
      ]
    end

    it 'reads every other contributor with its role, or a "contributor" object with its own role' do
      expect(publication('All Contributors').contributors.map(&:role)).to eq %w[translator editor artist illustrator
                                                                                letterer penciler colorist inker
                                                                                narrator sng]
    end

    it 'reads subjects as strings, one or many' do
      expect(publication('Subject Using a Single String').subjects.map(&:name)).to eq ['Science Fiction']
      expect(publication('Subject Using an Array of Strings').subjects.size).to be > 1
    end

    it 'reads series as strings or objects, one or many' do
      expect(publication('Voyage au centre de la Terre').series).to eq [
        OPDS::Series.new(name: 'Les classiques SF de Verne', position: 5)
      ]
      expect(publication('Multiple Series as Strings').series).to eq [OPDS::Series.new(name: 'First Series'),
                                                                      OPDS::Series.new(name: 'Second Series')]
      expect(publication('Multiple Series as Objects').series.map(&:position)).to eq [0.2, 5]
    end

    it 'reads a link with several relations' do
      expect(publication('Sample').links.first.rels).to eq [OPDS::Relation::SAMPLE, 'preview']
    end
  end

  describe "Feedbooks' catalog" do
    let(:feed) { read 'opds2/feedbooks-catalog.json' }

    it 'reads its templated search link' do
      expect(feed.search_link).to be_templated
      expect(feed.search_link.expand(query: 'verne')).to eq 'https://catalog.feedbooks.com/search.json?query=verne'
    end

    it 'reads its groups' do
      expect(feed.groups.map(&:title)).to eq ['New & noteworthy', 'Featured picks']
      expect(feed.groups.map(&:number_of_items)).to eq [2, 0]
    end
  end

  describe "Feedbooks' search" do
    let(:feed) { read 'opds2/feedbooks-search-verne.json' }

    it 'reads its pagination' do
      expect(feed.number_of_items).to eq 3853
      expect(feed.items_per_page).to eq 50
      expect(feed.current_page).to eq 1
      expect(feed.start_index).to be_nil
      expect(feed.next_link.href).to eq 'https://catalog.feedbooks.com/search.json?page=2&query=verne'
      expect(feed.last_link.href).to eq 'https://catalog.feedbooks.com/search.json?query=verne'
    end

    it 'reads its facets, with the one whose rel is "self" active' do
      expect(feed.facet_groups.map(&:title)).to eq %w[Sort Language]
      expect(feed.facet_groups.first.active_link).to be_nil
      expect(feed.facet_groups.last.active_link.title).to eq 'English'
    end

    it 'reads a series position written as a string as a number' do
      publication = feed.publications.find { it.title == 'Broken Bond' }

      expect(publication.series).to eq [
        OPDS::Series.new(name:     'Carrie Verne',
                         position: 3,
                         uri:      'https://catalog.feedbooks.com/series/177192.json?languages=en')
      ]
    end

    it "reads a publication's narrator, publisher object and modified time with an offset" do
      publication = feed.publications.first

      expect(publication.subtitle).to eq 'An Autobiographical Fiction of Prophetic Sorts'
      expect(publication.contributors.map { [it.name, it.role] }).to eq [['Gabriel Meyer', 'narrator']]
      expect(publication.publisher).to eq 'Monkfish Book Publishing'
      expect(publication.updated).to eq Time.utc(2026, 8, 28, 15, 34)
      expect(publication.subjects.first.scheme).to eq 'http://www.feedbooks.com/categories'
    end
  end

  describe 'what is not an OPDS 2.0 feed' do
    it 'raises a ParseError for JSON that is not valid' do
      expect { described_class.new('{"metadata": ').feed }.to raise_error OPDS::ParseError
    end

    it 'raises a ParseError for JSON that is not an object' do
      expect { described_class.new('[]').feed }.to raise_error OPDS::ParseError
    end

    it 'raises a ParseError for a feed without a title' do
      expect { described_class.new('{"metadata": {}, "links": []}').feed }.to raise_error OPDS::ParseError, /title/
    end

    it 'raises a ParseError for a group or facet without a title' do
      group = '{"metadata": {"title": "A"}, "groups": [{"metadata": {}, "navigation": []}]}'
      facet = '{"metadata": {"title": "A"}, "facets": [{"metadata": {}, "links": []}]}'

      expect { described_class.new(group).feed }.to raise_error OPDS::ParseError, /title/
      expect { described_class.new(facet).feed }.to raise_error OPDS::ParseError, /title/
    end
  end
end
