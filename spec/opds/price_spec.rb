RSpec.describe OPDS::Price do
  let(:price) { described_class.new currency: 'USD', value: BigDecimal('1.99') }

  it 'has a currency and a value' do
    expect(price.currency).to eq 'USD'
    expect(price.value).to eq BigDecimal('1.99')
  end

  it 'reads its value as a BigDecimal from a string or a number' do
    expect(described_class.new(currency: 'EUR', value: '20.99').value).to eq BigDecimal('20.99')
    expect(described_class.new(currency: 'USD', value: 4.99).value).to eq BigDecimal('4.99')
  end

  it 'is a hash of its currency and value' do
    expect(price.to_h).to eq currency: 'USD', value: BigDecimal('1.99')
  end

  it 'equals a price with the same currency and value' do
    same = described_class.new currency: 'USD', value: '1.99'

    expect(price).to eq same
    expect(price).to eql same
    expect(price.hash).to eq same.hash
    expect(price).not_to eq described_class.new(currency: 'EUR', value: '1.99')
  end
end
