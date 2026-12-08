require_relative "../../../shared/core_plugin_test_helper"
require "erb" unless defined?(Erb)
require "inspec/dependencies/cache"
require "inspec/profile"
require_relative "../../lib/inspec-compliance"
require_relative "../../lib/inspec-compliance/cli"

class ComplianceCliUploadTest < Minitest::Test
  def test_upload_url_encodes_profile_name
    config = {
      "server" => "https://example.test",
      "user" => "owner",
      "token" => "test-token",
    }
    profile = Struct.new(:name, :version) do
      def check
        { summary: { valid: true } }
      end
    end.new("test profile/name", "1.0.0")
    path = File.expand_path(__FILE__)
    cli = InspecPlugins::Compliance::CLI.allocate
    cli.instance_variable_set(:@options, { "overwrite" => false, "owner" => nil, "legacy" => false })
    upload = lambda do |actual_config, owner, profile_name, archive_path|
      assert_same config, actual_config
      assert_equal "owner", owner
      assert_equal "test%20profile%2Fname", profile_name
      assert_equal path, archive_path
      [true, ""]
    end

    InspecPlugins::Compliance::Configuration.stub :new, config do
      cli.stub :loggedin, true do
        cli.stub :configure_logger, nil do
          Inspec::Backend.stub :create, Object.new do
            Inspec::Cache.stub :new, Object.new do
              Inspec::Profile.stub :for_target, profile do
                InspecPlugins::Compliance::API.stub :exist?, false do
                  InspecPlugins::Compliance::API.stub :upload, upload do
                    stdout, stderr = capture_io { cli.upload(path) }
                    assert_includes stdout, "Successfully uploaded profile"
                    assert_empty stderr
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
