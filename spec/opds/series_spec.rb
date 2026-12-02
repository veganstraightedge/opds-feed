RSpec.describe OPDS::Series do
  let(:series) { described_class.new name: 'Carrie Verne', position: 3, uri: 'https://catalog.feedbooks.com/series/177192' }

  it 'has a name, and no position or URI by default' do
    series = described_class.new name: 'First Series'

    expect(series.name).to eq 'First Series'
    expect(series.position).to be_nil
    expect(series.uri).to be_nil
  end

  it 'keeps its position as the number given' do
    expect(described_class.new(name: 'Prequel Series', position: 0.2).position).to eq 0.2
  end

  it 'is a hash of its attributes' do
    expect(series.to_h).to eq name: 'Carrie Verne', position: 3, uri: 'https://catalog.feedbooks.com/series/177192'
  end

  it 'equals a series with the same attributes' do
    same = described_class.new name: 'Carrie Verne', position: 3, uri: 'https://catalog.feedbooks.com/series/177192'

    expect(series).to eq same
    expect(series).to eql same
    expect(series.hash).to eq same.hash
    expect(series).not_to eq described_class.new(name: 'Carrie Verne')
  end
end
