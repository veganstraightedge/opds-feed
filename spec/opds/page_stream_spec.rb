RSpec.describe OPDS::PageStream do
  let(:last_read_date) { Time.utc 2010, 1, 10, 10, 1, 11 }
  let(:page_stream)    { described_class.new count: 35, last_read: 10, last_read_date: }

  it 'has a page count, the last page read and when' do
    expect(page_stream.count).to eq 35
    expect(page_stream.last_read).to eq 10
    expect(page_stream.last_read_date).to eq last_read_date
  end

  it 'has no last page read by default' do
    page_stream = described_class.new count: 10

    expect(page_stream.last_read).to be_nil
    expect(page_stream.last_read_date).to be_nil
  end

  it 'is a hash of its count, last page read and when' do
    expect(page_stream.to_h).to eq count: 35, last_read: 10, last_read_date: last_read_date
  end

  it 'equals a page stream with the same count, last page read and when' do
    same = described_class.new count: 35, last_read: 10, last_read_date: last_read_date

    expect(page_stream).to eq same
    expect(page_stream).to eql same
    expect(page_stream.hash).to eq same.hash
    expect(page_stream).not_to eq described_class.new(count: 35)
  end
end
