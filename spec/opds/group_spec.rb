RSpec.describe OPDS::Group do
  let(:self_link) { OPDS::Link.new href: '/featured.json', rels: ['self'], type: OPDS::MediaType::OPDS_JSON }
  let(:group)     { described_class.new title: 'French Classics', number_of_items: 5, links: [self_link] }

  it 'has a title, and nothing else by default' do
    group = described_class.new title: 'More Navigation'

    expect(group.title).to eq 'More Navigation'
    expect(group.number_of_items).to be_nil
    expect(group.links).to eq []
    expect(group.navigation).to eq []
    expect(group.publications).to eq []
  end

  it 'has a self link' do
    expect(group.self_link).to eq self_link
  end

  it 'is a hash of its attributes' do
    expect(group.to_h).to eq links:           [self_link.to_h],
                             navigation:      [],
                             number_of_items: 5,
                             publications:    [],
                             title:           'French Classics'
  end

  it 'equals a group with the same attributes' do
    same = described_class.new title: 'French Classics', number_of_items: 5, links: [self_link]

    expect(group).to eq same
    expect(group).to eql same
    expect(group.hash).to eq same.hash
    expect(group).not_to eq described_class.new(title: 'French Classics')
  end
end
