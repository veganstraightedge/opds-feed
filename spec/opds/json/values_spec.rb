RSpec.describe OPDS::JSON::Values do
  describe '.localized' do
    it "is a language map's English value" do
      expect(described_class.localized('fr' => 'Titre', 'en' => 'Title')).to eq 'Title'
    end

    it "is the value of the alphabetically first language without English, whatever the map's order" do
      expect(described_class.localized('fr' => 'Titre', 'de' => 'Titel')).to eq 'Titel'
    end

    it 'is a string without its surrounding whitespace' do
      expect(described_class.localized(' Title ')).to eq 'Title'
    end
  end
end
