RSpec.describe OPDS::IndirectAcquisition do
  let(:zip) do
    described_class.new type:     'application/zip',
                        children: [described_class.new(type: 'application/epub+zip')]
  end

  it 'has a type and the types inside it' do
    expect(zip.type).to eq 'application/zip'
    expect(zip.children.map(&:type)).to eq ['application/epub+zip']
  end

  it 'has no children by default' do
    expect(described_class.new(type: 'audio/mpeg').children).to eq []
  end

  it 'is a hash of its type and children' do
    expect(zip.to_h).to eq type: 'application/zip', children: [{ type: 'application/epub+zip', children: [] }]
  end

  it 'equals an indirect acquisition with the same type and children' do
    same = described_class.new type:     'application/zip',
                               children: [described_class.new(type: 'application/epub+zip')]

    expect(zip).to eq same
    expect(zip).to eql same
    expect(zip.hash).to eq same.hash
    expect(zip).not_to eq described_class.new(type: 'application/zip')
  end
end
