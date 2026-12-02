RSpec.describe OPDS::JSON::PublicationWriter do
  def write(publication) = described_class.new(publication).to_s

  it 'reads the OPDS 2.0 spec example back as it was read' do
    publication = OPDS::Publication.from_json fixture('opds2/spec-publication.json')

    expect(OPDS::Publication.from_json(write(publication))).to eq publication
  end

  it 'writes the metadata of an OPDS 1.2 entry' do
    publication = OPDS::Publication.from_atom fixture('opds1/feedbooks-entry.xml')
    metadata    = JSON.parse(write(publication))['metadata']

    expect(metadata.slice('title', 'identifier', 'language', 'publisher', 'published', 'modified')).to eq(
      'title'      => 'Broken Bond',
      'identifier' => 'https://www.feedbooks.com/item/7021492',
      'language'   => 'en',
      'publisher'  => 'Clipper Audiobooks',
      'published'  => '2025-06-30',
      'modified'   => '2026-09-11T09:35:26Z'
    )
    expect(metadata['belongsTo']).to eq 'series' => { 'name'     => 'Carrie Verne',
                                                      'position' => 3,
                                                      'links'    => [{ 'href' => 'https://catalog.feedbooks.com/series/177192' }] }
  end

  it 'writes contributors with a role OPDS 2.0 has no key for as contributor objects with that role' do
    publication = OPDS::Publication.from_atom fixture('opds1/feedbooks-entry.xml')
    contributor = JSON.parse(write(publication))['metadata']['contributor']

    expect(contributor.first).to include 'name' => 'Annie Aldington', 'role' => 'nrt'
    expect(OPDS::Publication.from_json(write(publication)).contributors.map(&:role)).to eq %w[nrt contributor]
  end

  it 'writes the summary as the description, else the content' do
    with_summary = OPDS::Publication.new title: 'A', summary: 'Short', content: 'Long'
    with_content = OPDS::Publication.new title: 'A', content: 'Long'

    expect(JSON.parse(write(with_summary))['metadata']['description']).to eq 'Short'
    expect(JSON.parse(write(with_content))['metadata']['description']).to eq 'Long'
  end

  it 'writes a contributor with only a name as a string, under its role' do
    publication = OPDS::Publication.new title:        'A',
                                        authors:      [OPDS::Contributor.new(name: 'Jules Verne')],
                                        contributors: [OPDS::Contributor.new(name: 'Hans', role: 'translator'),
                                                       OPDS::Contributor.new(name: 'Lea', role: 'translator')]
    metadata = JSON.parse(write(publication))['metadata']

    expect(metadata['author']).to eq 'Jules Verne'
    expect(metadata['translator']).to eq %w[Hans Lea]
  end

  it 'writes a contributor without a role under "contributor"' do
    publication = OPDS::Publication.new title: 'A', contributors: [OPDS::Contributor.new(name: 'Bob')]

    expect(JSON.parse(write(publication))['metadata']['contributor']).to eq 'Bob'
  end
end
