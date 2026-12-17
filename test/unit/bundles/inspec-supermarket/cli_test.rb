require "helper"
require "bundles/inspec-supermarket/api"
require "bundles/inspec-supermarket/cli"

describe Supermarket::SupermarketCLI do
  describe "info" do
    let(:search_response_body) do
      {
        "start" => 0,
        "total" => 1,
        "items" => [
          {
            "tool_name" => "test_name",
            "tool_type" => "compliance_profile",
            "tool_owner" => "test_owner",
            "tool" => "#{supermarket_url}/api/v1/tools/test_name",
          },
        ],
      }
    end

    let(:info_response_body) do
      {
        "name" => "test_name",
        "slug" => "test_name",
        "type" => "compliance_profile",
        "source_url" => "https://example.com/test_owner/test_name",
        "description" => "test_description",
        "instructions" => "test_instructions",
        "owner" => "test_owner",
      }
    end

    def stub_supermarket(url)
      stub_request(:get, "#{url}/api/v1/tools-search?items=100&type=compliance_profile")
        .to_return(status: 200, body: search_response_body.to_json)
      stub_request(:get, "#{url}/api/v1/tools/test_name")
        .to_return(status: 200, body: info_response_body.to_json)
    end

    describe "with --supermarket_url" do
      let(:supermarket_url) { "https://my.custom.supermarket" }

      it "fetches the profile details from the configured Supermarket" do
        stub_supermarket(supermarket_url)

        out, _err = capture_io do
          Supermarket::SupermarketCLI.start(["info", "test_owner/test_name", "--supermarket_url", supermarket_url])
        end

        assert_requested(:get, "#{supermarket_url}/api/v1/tools/test_name")
        _(out).must_include "https://example.com/test_owner/test_name"
        _(out).must_include "test_description"
      end
    end

    describe "without --supermarket_url" do
      let(:supermarket_url) { Supermarket::API::SUPERMARKET_URL }

      it "fetches the profile details from the default Supermarket" do
        stub_supermarket(supermarket_url)

        out, _err = capture_io do
          Supermarket::SupermarketCLI.start(["info", "test_owner/test_name"])
        end

        assert_requested(:get, "#{supermarket_url}/api/v1/tools/test_name")
        _(out).must_include "test_description"
      end
    end
  end
end
