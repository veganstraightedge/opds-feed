RSpec.describe OPDS::Text do
  describe '.present' do
    it 'is the text without its surrounding whitespace' do
      expect(described_class.present("\n   Jules Verne  \n")).to eq 'Jules Verne'
    end

    it 'is nil for blank text or anything that is not a string' do
      expect(described_class.present(" \n\t")).to be_nil
      expect(described_class.present('')).to be_nil
      expect(described_class.present(nil)).to be_nil
      expect(described_class.present(3)).to be_nil
    end
  end
end
