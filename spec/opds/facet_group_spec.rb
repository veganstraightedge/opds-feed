RSpec.describe OPDS::FacetGroup do
  let(:german)      { OPDS::Link.new href: '/search?languages=de', title: 'German' }
  let(:english)     { OPDS::Link.new href: '/search?languages=en', title: 'English', active_facet: true }
  let(:facet_group) { described_class.new title: 'Language', links: [german, english] }

  it 'has a title and links' do
    expect(facet_group.title).to eq 'Language'
    expect(facet_group.links).to eq [german, english]
  end

  it 'has the active facet' do
    expect(facet_group.active_link).to eq english
  end

  it 'is a hash of its attributes' do
    expect(facet_group.to_h).to eq links: [german.to_h, english.to_h], title: 'Language'
  end

  it 'equals a facet group with the same attributes' do
    same = described_class.new title: 'Language', links: [german, english]

    expect(facet_group).to eq same
    expect(facet_group).to eql same
    expect(facet_group.hash).to eq same.hash
    expect(facet_group).not_to eq described_class.new(title: 'Language')
  end
end
