# frozen_string_literal: true

require_relative "lib/siftly/identity/version"

Gem::Specification.new do |spec|
  spec.name = "siftly-identity"
  spec.version = Siftly::Identity::VERSION
  spec.authors = ["Tomos Rees"]

  spec.summary = "Cross-field identity filters for the Siftly spam filtering core."
  spec.description = "Siftly::Identity provides garbage-name, name-email consistency, and repeated-contact-detail filters."
  spec.homepage = "https://github.com/tomosjohnrees/siftly-identity"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.glob("{lib,test}/**/*") + %w[Gemfile LICENSE README.md Rakefile siftly-identity.gemspec]
  spec.require_paths = ["lib"]

  spec.add_dependency "siftly", "~> 0.1.0"

  spec.add_development_dependency "minitest", "= 6.0.2"
  spec.add_development_dependency "rake", "~> 13.0"
end
