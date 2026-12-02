RSpec.describe OPDS::OpenSearch::DescriptionWriter do
  %w[opensearch/cops.xml opensearch/feedbooks.xml opensearch/standard-ebooks.xml].each do |name|
    it "reads #{name} back as it was read" do
      description = OPDS::OpenSearchDescription.from_xml fixture(name)

      expect(OPDS::OpenSearchDescription.from_xml(described_class.new(description).to_s)).to eq description
    end
  end

  it 'writes an OpenSearch description in its namespace, without what is not given' do
    description = OPDS::OpenSearchDescription.new short_name: 'Comics',
                                                  urls:       [OPDS::OpenSearchURL.new(type:     OPDS::MediaType::ACQUISITION_FEED,
                                                                                       template: '/search?q={searchTerms}')]
    document = Nokogiri::XML described_class.new(description).to_s

    expect(document.root.name).to eq 'OpenSearchDescription'
    expect(document.root.namespace.href).to eq 'http://a9.com/-/spec/opensearch/1.1/'
    expect(document.root.element_children.map(&:name)).to eq %w[ShortName Url]
  end
end
