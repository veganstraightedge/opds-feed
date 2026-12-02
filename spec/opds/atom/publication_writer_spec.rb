RSpec.describe OPDS::Atom::PublicationWriter do
  %w[opds1/feedbooks-entry.xml opds1/lanraragi-entry.xml opds1/spec-buy-entry.xml].each do |name|
    it "reads #{name} back as it was read" do
      publication = OPDS::Publication.from_atom fixture(name)
      written     = described_class.new(publication).to_s

      expect(OPDS::Publication.from_atom(written)).to eq publication
    end
  end

  it "is identified by the publication's identifier, else its self link's href, else its title" do
    self_link     = OPDS::Link.new href: '/entries/1.xml', rels: ['self']
    with_self     = OPDS::Publication.new title: 'A', links: [self_link]
    without_links = OPDS::Publication.new title: 'Moby-Dick'

    expect(OPDS::Publication.from_atom(described_class.new(with_self).to_s).identifier).to eq '/entries/1.xml'
    expect(OPDS::Publication.from_atom(described_class.new(without_links).to_s).identifier).to eq 'Moby-Dick'
  end

  it 'writes an entry document declaring every namespace' do
    publication = OPDS::Publication.new title: 'Moby-Dick'
    document    = Nokogiri::XML described_class.new(publication).to_s

    expect(document.root.name).to eq 'entry'
    expect(document.root.namespaces.keys).to eq %w[xmlns xmlns:dcterms xmlns:opds xmlns:opensearch xmlns:opf xmlns:pse
                                                   xmlns:schema xmlns:thr]
  end

  it "writes the OPDS 2.0 spec example's metadata that OPDS 1.2 has" do
    publication = OPDS::Publication.from_json fixture('opds2/spec-publication.json')
    written     = OPDS::Publication.from_atom described_class.new(publication).to_s

    expect(written.title).to eq publication.title
    expect(written.contributors).to eq [OPDS::Contributor.new(name: 'Frederick Amadeus Malleson', role: 'translator')]
    expect(written.series).to eq publication.series
    expect(written.acquisition_links.first.rels).to eq [OPDS::Relation::BUY]
    expect(written.acquisition_links.first.prices).to eq publication.acquisition_links.first.prices
  end
end
