# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- The gem's scaffolding: `OPDS::Feed`, scripts, RSpec and RuboCop
- `OPDS::Error` and `OPDS::ParseError`: a document that isn't an OPDS feed, publication or OpenSearch description
- `OPDS::MediaType`: the OPDS 1.2 feed and entry types, OPDS 2.0's `application/opds+json` and `application/opds-publication+json`, and the OpenSearch description type
- `OPDS::Relation`: OPDS's link relations, the Page Streaming relation, and `short_name` and `uri` to map between OPDS 1.2's acquisition relations and OPDS 2.0's short names, such as `http://opds-spec.org/acquisition/open-access` and `download`
- `OPDS::Price`: an acquisition's currency and value, as a `BigDecimal`
- `OPDS::IndirectAcquisition`: what an acquisition gives in the end, such as an EPUB inside a ZIP, with its nested types as `children`
- `OPDS::PageStream`: a Page Streaming link's `count`, `last_read` and `last_read_date`
- `OPDS::Link`: an href with its `rels`, `type`, `title`, size, item `count`, facet, `prices`, `indirect_acquisitions` and `page_stream`, with `rel`, `rel?` and `acquisition?`
- `OPDS::Link#page_href(page_number:, max_width:)`: a Page Streaming page's href, with `{pageNumber}` and `{maxWidth}` replaced, percent-encoded braces too
- `OPDS::Link#expand(**variables)`: an OPDS 2.0 templated href expanded as RFC 6570 says, such as a search link
- `OPDS::Contributor`: an author or another contributor's `name`, `sort_as`, `identifier`, `uri` and `role`
- `OPDS::Subject`: what a publication is about: a `name`, `code` and `scheme`
- `OPDS::Series`: a series a publication belongs to: a `name`, `position` and `uri`
- `OPDS::Publication`: a publication's metadata, `links` and `images`, with `acquisition_links`, `page_stream_link`, `cover_link` and `thumbnail_link`
- `OPDS::Group`: an OPDS 2.0 group's `title`, `number_of_items`, `links`, `navigation` and `publications`
- `OPDS::FacetGroup`: a facet group's `title` and `links`, with its `active_link`
- `OPDS::Feed`: a feed's metadata, `links`, `navigation`, `publications`, `groups`, `facet_groups` and pagination, with its `kind` and its links by relation, such as `next_link` and `search_link`
- `OPDS::Feed.from_atom(xml)`: reads an OPDS 1.2 Atom feed: its metadata, links, and each entry without an acquisition or Page Streaming link as a navigation link, titled as the entry is. Raises `OPDS::ParseError` for XML that isn't valid, isn't an Atom feed, or has no title
- `OPDS::Feed.from_atom` reads each entry with an acquisition or Page Streaming link as a publication: its authors, contributors with their `opf:role`, `dcterms:` (or `dc:`) language, publisher and issued date, categories as subjects, Feedbooks' `schema:Series`, summary, content as text, links and images. Blank elements are left out
- `OPDS::Feed.from_atom` reads facet links into facet groups by `opds:facetGroup`, with `opds:activeFacet` and `thr:count`, OpenSearch's `totalResults`, `itemsPerPage` and `startIndex`, and Page Streaming links' `pse:count`, `pse:lastRead` and `pse:lastReadDate`. A Page Streaming link is templated, as it is read from OPDS 2.0
- `OPDS::Publication.from_atom(xml)`: reads an OPDS 1.2 entry document, with or without an acquisition link, including each link's `opds:price` and nested `opds:indirectAcquisition`
- `OPDS::Feed.from_json(json)`: reads an OPDS 2.0 JSON feed: its metadata and pagination, links, navigation, publications, groups, and facets, each facet link with rel `self` active. Publications' titles in several languages are read in English, else in the alphabetically first language, contributors as strings or objects, one or many, with each role's key as its role, and subjects and series as strings or objects, with a series position from a number or a numeric string. Raises `OPDS::ParseError` for JSON that isn't valid, isn't an object, or has no title, or a group or facet without one
- Every text value read, from Atom or JSON, has its surrounding whitespace removed, and a whitespace-only value is blank
- `OPDS::Feed.parse(text)`: reads an OPDS 1.2 or OPDS 2.0 feed, whichever it is, by its first character after whitespace and a byte order mark
- `OPDS::OpenSearchDescription.from_xml(xml)`: reads an OpenSearch 1.1 description: its `short_name`, `description`, `developer`, `language`, encodings, `images` and `urls`, with `url_for(type)` and `atom_url`, the URL for OPDS catalog feeds, else for any Atom feed
- `OPDS::OpenSearchDescription#to_xml`: writes the description as an OpenSearch 1.1 description document
- `OPDS::OpenSearchURL#search_href(terms:, **parameters)`: an OpenSearch URL template with `{searchTerms}` and its other parameters replaced, percent-encoded, as OpenSearch 1.1 says. Parameters not given are empty, but a required `startPage` or `startIndex` is 1
- `OPDS::Feed#to_atom`: writes the feed as OPDS 1.2 Atom, pretty-printed UTF-8 XML declaring every namespace it may use. OPDS 2.0 acquisition short names are written as OPDS 1.2 URIs, a link's first rel only, navigation links as entries (rel `subsection` when they have none), facets with their group's title, groups' navigation and publications as entries with a `collection` link to the group, and images without an image rel as `http://opds-spec.org/image`. Without an updated time, no `updated` element is written, so the same feed always writes the same XML
- `OPDS::Feed#to_json`: writes the feed as OPDS 2.0 JSON, pretty-printed with keys sorted at every level, as OPDS.swift writes it, without blank values. OPDS 1.2 acquisition relations are written as OPDS 2.0 short names, one rel as a string and several as an array, facets without the facet rel and the active one with rel `self`, a link's first price, and Page Streaming links as templated, with their attributes as `pse:count`, `pse:lastRead` and `pse:lastReadDate` properties. Contributors are written under their role's key, or under `contributor` with their `role` when OPDS 2.0 has no key for it, and a contributor, subject or series with only a name as a string
- `OPDS::Publication#to_json`: writes the publication as an OPDS 2.0 publication document, with keys sorted, and its summary, else its content, as its description
- `OPDS::Publication#to_atom`: writes the publication as an OPDS 1.2 entry document, with its contributors' `opf:role`, `dcterms:` language, publisher and issued date, categories, `schema:Series`, summary and content as text, prices and indirect acquisitions. Without an identifier, it's identified by its self link's href, else its title
- `OPDS::Publication.from_json(json)`: reads an OPDS 2.0 publication document, with its belongsTo series, and each link's price and indirect acquisition
