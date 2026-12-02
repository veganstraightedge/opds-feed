RSpec.describe OPDS::ParseError do
  it 'is an OPDS::Error' do
    expect(described_class.new('Not an Atom feed')).to be_a OPDS::Error
  end

  it 'is a StandardError' do
    expect(OPDS::Error.new).to be_a StandardError
  end
end
