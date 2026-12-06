# frozen_string_literal: true

require_relative "lib/l_l_remote/version"

Gem::Specification.new do |spec|
  spec.name = "llremote"
  spec.version = LLRemote::VERSION
  spec.authors = ["Wybo Wiersma"]
  spec.email = ["mail@wybowiersma.net"]

  spec.summary = "A gem wrapping the LogiLogi API"
  spec.description = "LogiLogi API wrapper that allows you to update and create Logis on " \
                     "http://www.LogiLogi.org from any application."
  spec.homepage = "https://github.com/wybo/llremote"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/master/CHANGELOG"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "CHANGELOG", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "activeresource", ">= 6.1"
  spec.add_dependency "rexml", ">= 3.2"
end
