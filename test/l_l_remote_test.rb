# frozen_string_literal: true

require_relative "test_helper"

class LLRemoteTest < Minitest::Test
  include LLRemoteTestHelper

  def test_setup
    LLRemote.setup(access_token: "Moo", server_url: "http://bod.com")

    assert_equal "Moo", LLRemote.access_token
    assert_equal "http://bod.com", LLRemote.server_url
  end

  def test_setup_defaults_to_logilogi_org
    LLRemote.setup(access_token: "Moo")

    assert_equal "http://en.logilogi.org", LLRemote.server_url
  end

  def test_setup_strips_a_trailing_slash
    LLRemote.setup(access_token: "Moo", server_url: "https://bod.com/")

    assert_equal "https://bod.com", LLRemote.server_url
  end

  def test_setup_needs_an_access_token
    assert_raises(ArgumentError) { LLRemote.setup }
    assert_raises(ArgumentError) { LLRemote.setup(server_url: "http://bod.com") }
    assert_raises(ArgumentError) { LLRemote.setup(access_token: nil) }
    # nothing changed
    assert_equal TOKEN, LLRemote.access_token
    assert_equal SERVER_URL, LLRemote.server_url
  end

  def test_setup_sets_up_the_resources
    assert_equal "#{SERVER_URL}/do/", LLRemote::Path.site.to_s
    assert_equal TOKEN, LLRemote::Path.user
    assert_equal "/do/paths.xml", LLRemote::Path.collection_path
    assert_equal "/do/steps/3.xml", LLRemote::Step.element_path(3)

    LLRemote.setup(access_token: "Moo", server_url: "http://bod.com")

    assert_equal "http://bod.com/do/", LLRemote::Step.site.to_s
    assert_equal "Moo", LLRemote::Step.user
  end

  def test_resources_talk_xml_to_the_server
    stub_request(:get, "#{SERVER_URL}/do/paths/3.xml").with(headers: AUTHORIZATION).to_return(
      body: "<path><id type=\"integer\">3</id><name>Walk</name></path>",
      headers: { "Content-Type" => "application/xml" }
    )

    path = LLRemote::Path.find(3)

    assert_equal 3, path.id
    assert_equal "Walk", path.name
  end

  def test_load_entry
    stub_request(:get, "#{SERVER_URL}/Interesting/New=Wybo_1/do.xml")
      .with(headers: AUTHORIZATION).to_return(body: entry_xml)

    entry = LLRemote.load_entry("Interesting/New=Wybo_1")

    assert_equal "My shiny new Logi", entry.title
    assert_equal "<p>New things come about...</p>", entry.content
  end

  def test_load_entry_errors
    stub_request(:get, "#{SERVER_URL}/Missing=1/do.xml").to_return(status: 404)
    stub_request(:get, "#{SERVER_URL}/Broken=1/do.xml").to_return(body: "<html>Oops</html>")
    stub_request(:get, "#{SERVER_URL}/Down=1/do.xml").to_timeout

    %w[Missing=1 Broken=1 Down=1].each do |link|
      error = assert_raises(LLRemote::Error) { LLRemote.load_entry(link) }
      assert_equal "Error: Can't load: #{link}. Perhaps wrong link ?", error.message
      assert_kind_of RuntimeError, error
    end
  end
end
