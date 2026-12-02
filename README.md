# opds-feed

Reads and writes [OPDS](https://opds.io) catalog feeds: OPDS 1.2 (Atom XML), OPDS 2.0 (JSON), and the [OPDS Page Streaming Extension](https://anansi-project.github.io/docs/category/opds-pse).

It's the Ruby counterpart of [OPDS.swift](https://github.com/veganstraightedge/OPDS.swift), with the same model and behavior.

## Why not the `opds` gem

The [`opds`](https://rubygems.org/gems/opds) gem ([zetaben/opds](https://github.com/zetaben/opds)) was last released as 0.4.1 on 2011-12-23. It only reads OPDS 1.x, it's coupled to its own HTTP browser, it can't write feeds, and it knows nothing of OPDS 2.0 or Page Streaming. With no activity in over a decade, a new gem made more sense than a pull request.

Both gems use the `OPDS` module and both have an `OPDS::Feed` in `lib/opds/feed.rb`, so they can't be loaded together.

## Installation

```ruby
gem 'opds-feed'
```

## Usage

### Reading

```ruby
require 'opds/feed'

feed = OPDS::Feed.parse body     # OPDS 1.2 Atom or OPDS 2.0 JSON, whichever it is
feed = OPDS::Feed.from_atom xml  # or say which
feed = OPDS::Feed.from_json json

feed.title
feed.kind         # :navigation or :acquisition
feed.navigation   # OPDS::Links to other feeds
feed.publications # OPDS::Publications
feed.groups       # OPDS 2.0 OPDS::Groups
feed.facet_groups # OPDS::FacetGroups, such as "Language", with each one's active_link
feed.next_link    # and self_link, start_link, search_link, previous_link, first_link, last_link, up_link

publication = feed.publications.first
publication.title
publication.authors.map(&:name)
publication.acquisition_links.map { [it.rel, it.type, it.prices] }
publication.cover_link&.href
```

A navigation feed's OPDS 1.2 entries become `navigation` links, titled as the entry is. An entry with an acquisition or Page Streaming link becomes a publication.

An entry or publication document on its own:

```ruby
OPDS::Publication.from_atom xml  # application/atom+xml;type=entry;profile=opds-catalog
OPDS::Publication.from_json json # application/opds-publication+json
```

What isn't a feed raises `OPDS::ParseError`. Hrefs are kept as given: resolving a relative one against the feed's URL is up to you.

### Writing

```ruby
feed = OPDS::Feed.new title:        'Comics',
                      updated:      Time.now,
                      links:        [OPDS::Link.new(href: '/opds', rels: ['self'], type: OPDS::MediaType::ACQUISITION_FEED)],
                      publications: [
                        OPDS::Publication.new(
                          title:      'Saga #1',
                          identifier: 'urn:uuid:6409a00b-7bf2-405e-826c-3fdff0fd0734',
                          authors:    [OPDS::Contributor.new(name: 'Brian K. Vaughan')],
                          links:      [OPDS::Link.new(href: '/comics/1.cbz', rels: [OPDS::Relation::ACQUISITION], type: 'application/vnd.comicbook+zip')]
                        )
                      ]

feed.to_atom # OPDS 1.2
feed.to_json # OPDS 2.0
```

Each format is written in its own vocabulary: OPDS 1.2 acquisition relations such as `http://opds-spec.org/acquisition/open-access` are written to JSON as OPDS 2.0's short names, such as `download`, and back again to Atom. Blank values aren't written. Without an `updated` time, no Atom `updated` element is written, so the same feed always writes the same XML.

### Page Streaming

A Page Streaming link has the page count, and the last page read when the server knows it:

```ruby
link = publication.page_stream_link
link.page_stream.count     # 35
link.page_stream.last_read # 10

link.page_href(page_number: 0)                  # "/stream/1217?page=0&width="
link.page_href(page_number: 0, max_width: 1080) # "/stream/1217?page=0&width=1080"
```

Pages are numbered from 0 in the href. The spec says `last_read` is numbered from 1, so it's kept as given. Templates with their braces percent-encoded, as LANraragi sends them (`?page=%7BpageNumber%7D`), work too. A client must replace `{maxWidth}`, so without a max width it's left empty.

OPDS 2.0 has no Page Streaming. In JSON, opds-feed writes and reads it as a templated link with the Page Streaming rel and `pse:count`, `pse:lastRead` and `pse:lastReadDate` properties.

### Search

An OPDS 2.0 search link is an RFC 6570 template:

```ruby
feed.search_link.expand(query: 'jules verne') # "https://catalog.feedbooks.com/search.json?query=jules%20verne"
```

An OPDS 1.2 search link leads to an OpenSearch description:

```ruby
description = OPDS::OpenSearchDescription.from_xml xml
description.atom_url.search_href(terms: 'jules verne', count: 12)
# "https://standardebooks.org/feeds/opds/all?query=jules%20verne&per-page=12&page=1"
```

`atom_url` is the URL for OPDS acquisition feeds, else for any Atom feed. `url_for(type)` finds another. Parameters not given are left empty, but a required `startPage` or `startIndex` is 1.

## Development

```sh
script/bootstrap # install dependencies
script/test      # RSpec, then RuboCop
script/console   # an IRB session with the gem loaded
```

The fixtures in `spec/fixtures` are real feeds, saved 2026-12-02 from:

- the [COPS](https://github.com/seblucas/cops) demo, cops-demo.slucas.fr
- the Feedbooks (Cantook) catalog, catalog.feedbooks.com
- the [LANraragi](https://github.com/Difegue/LANraragi) demo, lrr.tvc-16.science
- the OPDS 2.0 test catalog, test.opds.io
- Standard Ebooks' OpenSearch description, standardebooks.org/opensearch. Its OPDS feeds now need a patron login, so only its OpenSearch description is used.

The `spec-*` fixtures are the examples in the [OPDS 1.2](https://specs.opds.io/opds-1.2), [OPDS 2.0](https://specs.opds.io/opds-2.0) and [OPDS-PSE 1.2](https://anansi-project.github.io/docs/opds-pse/specs/v1.2) specs. Specs never touch the network.

## License

[MIT](LICENSE.md)
