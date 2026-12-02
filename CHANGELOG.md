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
