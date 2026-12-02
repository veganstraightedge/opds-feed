# TODO

## Decisions to review

- **A new gem, named `opds-feed`.** The `opds` gem (zetaben/opds 0.4.1, last released 2011-12-23) only reads OPDS 1.x, is coupled to its own HTTP browser, can't write feeds, and knows nothing of OPDS 2.0 or Page Streaming, with no activity in over a decade, so using it or sending it a pull request made less sense than a new gem. `opds-feed` was free on rubygems.org.
- **The `OPDS` namespace is shared with the old `opds` gem.** Both define `OPDS::Feed` and `lib/opds/feed.rb`, so the two gems can't be loaded together.
- **Plain classes, not `Data.define` or `Struct`.** `OPDS::Feed` is already a class (it holds `VERSION`), and there's no metaprogramming: each model class has `attr_reader`s, an `initialize` with keyword arguments and defaults, and `to_h`, `==`, `eql?` and `hash` written out.
- **Page Streaming in OPDS 2.0 JSON.** OPDS 2.0 has no mapping, so a Page Streaming link is written and read as a Link Object with rel `http://vaemendis.net/opds-pse/stream`, its href as given, `"templated": true`, and `pse:count`, `pse:lastRead` and `pse:lastReadDate` properties. Reading Atom also marks a Page Streaming link templated, so it reads the same from either format. Its href is still meant for `page_href`, not RFC 6570 `expand`, since LANraragi's percent-encoded braces aren't an RFC 6570 template.
- **`pse:lastRead` is kept as given.** The PSE spec numbers it from 1, but pages in the href from 0. `page_href` leaves `{maxWidth}` empty when no max width is given, since the spec says a client must replace it.
- **A navigation entry's content and summary are dropped.** An OPDS 1.2 entry without an acquisition or Page Streaming link becomes a navigation `Link`, titled as the entry is, and `Link` has nowhere for the entry's text. Its thumbnail links are dropped too. Its href is the entry's first link to an Atom document, else its first link.
- **Entries without an acquisition link are navigation, even partial catalog entries.** Feedbooks' search feed has entries with only an `alternate` link to their complete entry (`type=entry`), and 33 of its 50 entries become navigation links. Treating an entry with an `alternate` entry link as a publication would read it better; this follows the design so OPDS.swift reads the same, and both should change together if it changes.
- **Contributor roles are kept as given.** An OPDS 1.2 `opf:role` such as `nrt` isn't mapped from MARC relator codes to OPDS 2.0 roles such as `narrator`. Writing OPDS 2.0, a role OPDS 2.0 has a key for is written under that key; any other role is written under `contributor` as an object with its `role`; a contributor without a role is written under `contributor`, and so is read back with role `contributor`. Reading OPDS 2.0, an object's own `role` wins over the key it's under (the test catalog has `"contributor": {"name": "Janet Singer", "role": "sng"}`). OPDS 2.0 contributors are read in the order translator, editor, artist, illustrator, letterer, penciler, colorist, inker, narrator, contributor, not the document's order, so it's the same in Ruby and Swift.
- **Relations are kept as read, and translated when written.** Writing JSON turns OPDS 1.2 acquisition relations into OPDS 2.0 short names; writing Atom turns short names into URIs. An atom:link has one `rel`, so only a link's first (translated) rel is written to Atom. A feed whose OPDS 2.0 links use 1.2 URIs (the test catalog, Feedbooks) doesn't read back identically from JSON for that reason.
- **No `updated` element without an updated time.** Atom requires one, but writing the current time would make output depend on when it's written. A feed or entry without an identifier is identified by its self link's href, else its title, so output is deterministic.
- **Images without an image rel are written to Atom with `http://opds-spec.org/image`.** OPDS 2.0 images often have no rel, and without one they'd be read back from Atom as ordinary links.
- **A missing title raises `OPDS::ParseError` for a feed, group, facet group, entry or publication**, in either format, as both specs require one. One untitled entry makes a whole feed unreadable. An OPDS 1.2 facet without an `opds:facetGroup` is in a group titled "".
- **`schema:Series` is read in `http://schema.org/` and `http://schema.org`.** Feedbooks declares the namespace without its trailing slash in its search feed. It's always written with the slash.
- **`atom:subtitle` is read and written on entries**, as Feedbooks writes it, though Atom only defines it for feeds.
- **Facet links keep `opds:facetGroup` as read.** When written to Atom, a facet's `opds:facetGroup` is its group's title instead, and its rel is the facet rel; when written to JSON the facet rel is dropped and an active facet gets rel `self`.
- **Atom categories without a code are written with the name as the term**, so they're read back with that code.
- **JSON keys are written sorted**, at every level, as OPDS.swift's `.sortedKeys` writes them, so both libraries write the same JSON. Rels are de-duplicated after translation, so `[".../sample", "preview"]` becomes `"preview"`. One rel, author, subject or series is written as a single value, several as an array. A price's value is written as a JSON number.
- **OpenSearch.** `atom_url` prefers a URL whose type is Atom with `profile=opds-catalog`, whatever its kind, then any Atom type. Search terms and parameter values are percent-encoded, keeping only RFC 3986's unreserved characters. `Query` elements and `SyndicationRight` are ignored. A description without a `ShortName` raises `OPDS::ParseError`.
- **Text is trimmed.** Every text value read, in either format, has its surrounding whitespace removed (Unicode whitespace, such as a no-break space, as OPDS.swift does), and whitespace-only values are blank. HTML and XHTML content is read as its text content: markup inside `type="xhtml"` (or COPS' unescaped `type="text/html"`) is dropped, while escaped HTML in `type="html"` stays as its markup text.
- **Language maps.** A title written as a language map reads as its "en" value, else the value of its alphabetically first language, since OPDS.swift's decoded JSON objects have no order.
- **Series positions** are read from numbers or numeric strings (Feedbooks writes `"position": "3"`), and written to JSON as numbers.
- **Unparseable dates are nil**, not an error. A date without a time is midnight UTC.
- **`OPDS::JSON` shadows `::JSON` inside the gem**, so the gem's code says `::JSON` for the standard library.

## TODO

- OPDS Authentication 1.0
- OPDS Progression
- ODL (Open Distribution to Libraries), such as Feedbooks' `licenses`
- An HTTP client to fetch feeds, and a Rack app to serve them
- Helpers to resolve relative hrefs against a feed's URL
- PSE 2.0, if the Anansi Project publishes one
- Contributor and subject `links` beyond the first, and `sortAs` on titles and subjects
- Atom link `hreflang` and `length`, and `atom:rights`
- RBS signatures in `sig/` for the public API
