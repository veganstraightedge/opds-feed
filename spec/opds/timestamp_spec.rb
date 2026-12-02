RSpec.describe OPDS::Timestamp do
  describe '.parse' do
    it 'reads an ISO 8601 time in UTC' do
      expect(described_class.parse('2010-01-10T10:01:11Z')).to eq Time.utc(2010, 1, 10, 10, 1, 11)
    end

    it 'reads a time with an offset' do
      expect(described_class.parse('2026-12-02T13:25:14+01:00')).to eq Time.utc(2026, 12, 2, 12, 25, 14)
    end

    it 'reads a time with fractional seconds' do
      expect(described_class.parse('2024-12-06T19:27:19.000+01:00')).to eq Time.utc(2024, 12, 6, 18, 27, 19)
    end

    it 'reads a date as midnight UTC' do
      expect(described_class.parse('2025-06-30')).to eq Time.utc(2025, 6, 30)
    end

    it 'is nil for what is not a time' do
      expect(described_class.parse('C95')).to be_nil
      expect(described_class.parse('')).to be_nil
      expect(described_class.parse(nil)).to be_nil
    end
  end

  describe '.format' do
    it 'writes a time in UTC, as RFC 3339 says' do
      time = Time.new 2026, 12, 2, 13, 25, 14, '+01:00'

      expect(described_class.format(time)).to eq '2026-12-02T12:25:14Z'
    end
  end
end
