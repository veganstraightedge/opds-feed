RSpec.describe OPDS::Contributor do
  let(:contributor) do
    described_class.new name:       'Jules Verne',
                        identifier: 'http://isni.org/isni/0000000121400562',
                        sort_as:    'Verne, Jules',
                        uri:        '/author/0000000121400562'
  end

  it 'has a name, and nothing else by default' do
    contributor = described_class.new name: 'Stendhal'

    expect(contributor.name).to eq 'Stendhal'
    expect(contributor.identifier).to be_nil
    expect(contributor.role).to be_nil
    expect(contributor.sort_as).to be_nil
    expect(contributor.uri).to be_nil
  end

  it 'is a hash of its attributes' do
    expect(contributor.to_h).to eq identifier: 'http://isni.org/isni/0000000121400562',
                                   name:       'Jules Verne',
                                   role:       nil,
                                   sort_as:    'Verne, Jules',
                                   uri:        '/author/0000000121400562'
  end

  it 'equals a contributor with the same attributes' do
    same = described_class.new name:       'Jules Verne',
                               identifier: 'http://isni.org/isni/0000000121400562',
                               sort_as:    'Verne, Jules',
                               uri:        '/author/0000000121400562'

    expect(contributor).to eq same
    expect(contributor).to eql same
    expect(contributor.hash).to eq same.hash
    expect(contributor).not_to eq described_class.new(name: 'Jules Verne', role: 'translator')
  end
end
