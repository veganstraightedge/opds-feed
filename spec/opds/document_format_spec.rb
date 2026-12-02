RSpec.describe OPDS::DocumentFormat do
  it 'is :atom for XML' do
    expect(described_class.new(fixture('opds1/pse-spec-feed.xml')).name).to eq :atom
  end

  it 'is :json for a JSON object' do
    expect(described_class.new(fixture('opds2/test-catalog-navigation.json')).name).to eq :json
  end

  it 'skips whitespace and a UTF-8 byte order mark' do
    expect(described_class.new("﻿\n  <feed/>").name).to eq :atom
    expect(described_class.new("\xEF\xBB\xBF {}".b).name).to eq :json
  end

  it 'is nil for anything else' do
    expect(described_class.new('feed').name).to be_nil
    expect(described_class.new('').name).to be_nil
  end
end
