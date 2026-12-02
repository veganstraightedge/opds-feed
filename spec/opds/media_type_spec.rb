RSpec.describe OPDS::MediaType do
  it 'names the OPDS 1.2 feed and entry types' do
    expect(described_class::NAVIGATION_FEED).to eq 'application/atom+xml;profile=opds-catalog;kind=navigation'
    expect(described_class::ACQUISITION_FEED).to eq 'application/atom+xml;profile=opds-catalog;kind=acquisition'
    expect(described_class::ENTRY).to eq 'application/atom+xml;type=entry;profile=opds-catalog'
  end

  it 'names the OPDS 2.0 types' do
    expect(described_class::OPDS_JSON).to eq 'application/opds+json'
    expect(described_class::PUBLICATION_JSON).to eq 'application/opds-publication+json'
  end

  it 'names the OpenSearch description type' do
    expect(described_class::OPEN_SEARCH_DESCRIPTION).to eq 'application/opensearchdescription+xml'
  end
end
