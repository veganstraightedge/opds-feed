require_relative 'lib/opds/feed/version'

Gem::Specification.new do |spec|
  spec.name    = 'opds-feed'
  spec.version = OPDS::Feed::VERSION
  spec.authors = ['Shane Becker']
  spec.email   = ['veganstraightedge@gmail.com']

  spec.summary     = 'Reads and writes OPDS catalog feeds: OPDS 1.2 (Atom), OPDS 2.0 (JSON) and Page Streaming'
  spec.description = <<~DESCRIPTION
    A feed model for OPDS catalogs, with navigation, publications, groups, facets, pagination,
    OpenSearch search and the OPDS Page Streaming Extension, read from and written to
    OPDS 1.2 (Atom XML) and OPDS 2.0 (JSON)
  DESCRIPTION

  spec.homepage = 'https://github.com/veganstraightedge/opds-feed'
  spec.license  = 'MIT'

  spec.required_ruby_version = '>= 4.0.10'

  spec.metadata['allowed_push_host'] = 'https://rubygems.org'
  spec.metadata['homepage_uri']      = spec.homepage
  spec.metadata['source_code_uri']   = 'https://github.com/veganstraightedge/opds-feed'
  spec.metadata['changelog_uri']     = 'https://github.com/veganstraightedge/opds-feed/blob/main/CHANGELOG.md'

  spec.metadata['rubygems_mfa_required'] = 'true'

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename __FILE__

  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |file|
      ignored_files = %w[
        bin/
        Gemfile
        .gitignore
        .rspec
        script/
        spec/
        .github/
        .rubocop.yml
        .rubocop_todo.yml
      ]

      (file == gemspec) || file.start_with?(*ignored_files)
    end
  end

  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']
  spec.bindir        = 'exe'

  spec.add_dependency 'addressable', '~> 2.10'
  spec.add_dependency 'bigdecimal', '~> 4.1'
  spec.add_dependency 'nokogiri', '~> 1.19'
end
