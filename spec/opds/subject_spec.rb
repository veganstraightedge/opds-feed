RSpec.describe OPDS::Subject do
  let(:subject_heading) do
    described_class.new name: 'Fiction', code: 'FBFIC000000', scheme: 'http://www.feedbooks.com/categories'
  end

  it 'has a name, and no code or scheme by default' do
    fantasy = described_class.new name: 'Fantasy'

    expect(fantasy.name).to eq 'Fantasy'
    expect(fantasy.code).to be_nil
    expect(fantasy.scheme).to be_nil
  end

  it 'is a hash of its attributes' do
    expect(subject_heading.to_h).to eq code: 'FBFIC000000', name: 'Fiction', scheme: 'http://www.feedbooks.com/categories'
  end

  it 'equals a subject with the same attributes' do
    same = described_class.new name: 'Fiction', code: 'FBFIC000000', scheme: 'http://www.feedbooks.com/categories'

    expect(subject_heading).to eq same
    expect(subject_heading).to eql same
    expect(subject_heading.hash).to eq same.hash
    expect(subject_heading).not_to eq described_class.new(name: 'Fiction')
  end
end
