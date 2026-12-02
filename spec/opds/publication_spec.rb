RSpec.describe OPDS::Publication do
  let(:cover)     { OPDS::Link.new href: '/cover.jpg', rels: [OPDS::Relation::IMAGE], type: 'image/jpeg' }
  let(:thumbnail) { OPDS::Link.new href: '/thumbnail.jpg', rels: [OPDS::Relation::THUMBNAIL], type: 'image/jpeg' }
  let(:download)  { OPDS::Link.new href: '/download', rels: [OPDS::Relation::ACQUISITION], type: 'application/x-cbz' }
  let(:stream)    { OPDS::Link.new href: '/pse?page={pageNumber}', rels: [OPDS::Relation::PAGE_STREAM] }
  let(:alternate) { OPDS::Link.new href: '/reader', rels: ['alternate'], type: 'text/html' }

  describe '.new' do
    it 'has a title, and nothing else by default' do
      publication = described_class.new title: 'Moby-Dick'

      expect(publication.title).to eq 'Moby-Dick'
      expect(publication.to_h.except(:title).values).to all(be_nil.or(eq([])))
    end
  end

  describe '.from_atom' do
    it 'reads an OPDS 1.2 entry document' do
      expect(described_class.from_atom(fixture('opds1/spec-buy-entry.xml')).title).to eq 'Bob, Son of Bob'
    end
  end

  describe '.from_json' do
    it 'reads an OPDS 2.0 publication document' do
      publication = described_class.from_json fixture('opds2/spec-publication.json')

      expect(publication.title).to eq 'A Journey into the Center of the Earth'
    end
  end

  describe '#to_atom' do
    it 'writes an OPDS 1.2 entry document' do
      publication = described_class.from_atom fixture('opds1/spec-buy-entry.xml')

      expect(described_class.from_atom(publication.to_atom)).to eq publication
    end
  end

  describe '#to_json' do
    it 'writes an OPDS 2.0 publication document' do
      publication = described_class.from_json fixture('opds2/spec-publication.json')

      expect(described_class.from_json(publication.to_json)).to eq publication
    end
  end

  describe '#acquisition_links' do
    it 'is its acquisition links' do
      publication = described_class.new title: 'Fate GO MEMO 3', links: [alternate, download, stream]

      expect(publication.acquisition_links).to eq [download]
    end
  end

  describe '#page_stream_link' do
    it 'is its first Page Streaming link' do
      publication = described_class.new title: 'Fate GO MEMO 3', links: [download, stream]

      expect(publication.page_stream_link).to eq stream
    end

    it 'is nil without one' do
      expect(described_class.new(title: 'Moby-Dick', links: [download]).page_stream_link).to be_nil
    end
  end

  describe '#cover_link' do
    it 'is the image with the image rel' do
      expect(described_class.new(title: 'A', images: [thumbnail, cover]).cover_link).to eq cover
    end

    it 'is the first image that is not a thumbnail without one' do
      large = OPDS::Link.new href: '/large.jpg', type: 'image/jpeg'

      expect(described_class.new(title: 'A', images: [thumbnail, large]).cover_link).to eq large
    end
  end

  describe '#thumbnail_link' do
    it 'is the image with the thumbnail rel' do
      expect(described_class.new(title: 'A', images: [cover, thumbnail]).thumbnail_link).to eq thumbnail
    end

    it 'is the cover without one' do
      expect(described_class.new(title: 'A', images: [cover]).thumbnail_link).to eq cover
    end
  end

  describe '#==' do
    it 'equals a publication with the same attributes' do
      publication = described_class.new title: 'A', links: [download], authors: [OPDS::Contributor.new(name: 'B')]
      same        = described_class.new title: 'A', links: [download], authors: [OPDS::Contributor.new(name: 'B')]

      expect(publication).to eq same
      expect(publication).to eql same
      expect(publication.hash).to eq same.hash
      expect(publication).not_to eq described_class.new(title: 'A', links: [download])
    end
  end
end
