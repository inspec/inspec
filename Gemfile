source "https://rubygems.org"

gem "inspec", path: "."

# This dependency is NOT used for normal gem deployment
# - instead, inspec-bin gemspec-depends on inspec
#
# However, AppBundler requires a top-level Gemfile.lock with inspec-bin
# in it in order to package the executable. Hence the odd backwards dependency.
gem "inspec-bin", path: "./inspec-bin"

gem "ffi", ">= 1.17.0", "< 1.18.0"

# CVE-2026-41316 (CVSS 8.1): ERB @_init deserialization guard bypass via def_method/def_module/def_class.
# Versions <= 6.0.3 are affected. Fixed in 4.0.3.1, 4.0.4.1, 6.0.1.1, and 6.0.4.
gem "erb", "~> 4.0.4", ">= 4.0.4.1"

# CVE-2026-27820 (CVSS 9.8): buffer overflow in Zlib::GzipReader / zstream_buffer_ungets.
# Versions <= 3.0.0, 3.1.0-3.1.1, and 3.2.0-3.2.1 are affected. Fixed in 3.2.3.
gem "zlib", ">= 3.2.3"

# We have a build issue 2023-11-13 with unf_ext 0.0.9 so we are pinning to 0.0.8.2
# See https://github.com/knu/ruby-unf_ext/issues/74 https://buildkite.com/chef/inspec-inspec-inspec-5-omnibus-release/builds/22
gem "unf_ext", "= 0.0.8.2"

# inspec tests depend text output that changed in the 3.10 release
# but our runtime dep is still 3.9+
gem "rspec", ">= 3.10"

group :omnibus do
  gem "rb-readline"
  gem "appbundler"
  gem "ed25519" # ed25519 ssh key support done here as its a native gem we can't put in the gemspec
  gem "bcrypt_pbkdf" # ed25519 ssh key support done here as its a native gem we can't put in the gemspec
  # pinning at < 0.6, 0.6 requires ruby 3.2+, InSpec5 does not support Ruby 3.2
  gem "net-imap", ">= 0.5.14", "< 0.6"
end

group :test do
  gem "chefstyle"
  gem "concurrent-ruby"
  gem "json_schemer"
  gem "m"
  # 1.4.0+ requires min ruby 3.2, InSpec5 does not support Ruby 3.2
  gem "minitest-sprint", "~> 1.3.0" , "< 1.4.0"
  gem "minitest", "5.15.0"
  gem "mocha"
  # CVE-2026-79770 remains unresolved: the fix in Nokogiri 1.19.3 requires Ruby >= 3.2.
  # Keep Ruby 3.1 support until the test dependency or supported Ruby version can change.
  gem "nokogiri", "~> 1.18.10"
  gem "pry-byebug"
  gem "pry"
  gem "rake"
  gem "simplecov"
  gem "simplecov_json_formatter"
  gem "webmock"
  gem "signet", "< 0.22.0" # 0.20.0+ requires min ruby 3.1
  # Pinning to 1.15 as multi_json 1.16 require ruby 3.2 version
  # Ref: https://buildkite.com/chef-oss/inspec-inspec-inspec-5-verify/builds/647#019808ca-087b-43bc-b1f9-40a36f59c5f4
  gem "multi_json", "~> 1.18.0"
end

group :deploy do
  gem "inquirer"
end

# Build is failing - see: https://buildkite.com/chef-oss/inspec-inspec-inspec-5-verify/builds/442
# Error: zeitwerk-2.7.1 requires Ruby >= 3.2, which is incompatible with the current version (Ruby 3.0.7p220)
# Dependency chain:
# zeitwerk → dry-configurable, dry-struct, dry-types → k8s-ruby → train-kubernetes
# Pinning zeitwerk to ~> 2.6 to avoid Ruby >= 3.2 requirement.
# Remove this pin when upgrading to Ruby 3.2 or higher.
gem "zeitwerk", "~> 2.6.0", "< 2.7"

# Pinning connection_pool to < 3.0.0 as 3.0.0+ requires Ruby >= 3.2.0
gem "connection_pool", ">= 2.5", "< 3.0"
