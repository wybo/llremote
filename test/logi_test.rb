# frozen_string_literal: true

require_relative "test_helper"

class LogiTest < Minitest::Test
  include LLRemoteTestHelper

  ### Initialization

  def test_initialize
    l = LLRemote::Logi.new(link: "a", title: "b", body: "c")

    assert_equal "a", l.link
    assert_equal "b", l.title
    assert_equal "c", l.body
  end

  def test_initialize_with_just_a_link
    l = LLRemote::Logi.new(link: "a")

    assert_nil l.title
    assert_nil l.body
  end

  ### Creating

  def test_save_creates_new_logis
    headers = AUTHORIZATION.merge("Content-Type" => "application/atom+xml;type=entry")
    create = stub_request(:post, "#{SERVER_URL}/do/logis/Interesting/New/do.xml")
             .with(headers:) { sent_entry(it) }.to_return(status: 201, body: entry_xml)
    logi = LLRemote::Logi.new(link: "Interesting/New", title: "My shiny new Logi",
                              body: "\n New things come about...\nAnd go.\n\n")

    assert_same logi, logi.save
    assert_requested(create)
    assert_equal "My shiny new Logi", @sent.title
    assert_equal "<p>New things come about...</p> <p>And go.</p>", @sent.content
    assert_equal %w[Interesting New], @sent.categories
    # updated with what the server made of it
    assert_equal "Interesting/New=Wybo_1", logi.link
    assert_equal "My shiny new Logi", logi.title
    assert_equal "<p>New things come about...</p>", logi.body
  end

  def test_create_needs_link_title_and_body
    [{ title: "b", body: "c" }, { link: "a", body: "c" }, { link: "a", title: "b" },
     { link: "", title: "b", body: "c" }, { link: "a", title: "", body: "c" },
     { link: "a", title: "b", body: "" }, {}].each do |attributes|
      error = assert_raises(LLRemote::Error) { LLRemote::Logi.new(**attributes).save }
      assert_equal "Logi needs link, body and title to be created", error.message
    end
    assert_not_requested :any, /.*/
  end

  def test_create_failures
    stub_request(:post, "#{SERVER_URL}/do/logis/Denied/do.xml").to_return(status: 401)
    stub_request(:post, "#{SERVER_URL}/do/logis/Broken/do.xml").to_return(status: 500)
    stub_request(:post, "#{SERVER_URL}/do/logis/Down/do.xml").to_raise(Errno::ECONNREFUSED)

    %w[Denied Broken Down].each do |link|
      logi = LLRemote::Logi.new(link:, title: "b", body: "c")
      error = assert_raises(LLRemote::Error) { logi.save }

      assert_equal "Error: Could not create logi: #{link}. Wrong credentials ?", error.message
      # left as it was
      assert_equal link, logi.link
      assert_equal "c", logi.body
    end
  end

  ### Updating

  def test_save_updates_existing_logis
    stub_request(:get, "#{SERVER_URL}/Interesting/Changed=Wybo_1/do.xml").to_return(body: entry_xml)
    update = stub_request(:put, "#{SERVER_URL}/Interesting/New=Wybo_1/do.xml")
             .with(headers: AUTHORIZATION) { sent_entry(it) }.to_return(status: 200)
    logi = LLRemote::Logi.new(link: "Interesting/Changed=Wybo_1", body: "Other things")

    assert_same logi, logi.save
    assert_requested(update)
    # the title is kept, as none was given
    assert_equal "My shiny new Logi", @sent.title
    assert_equal "<p>Other things</p>", @sent.content
    assert_equal %w[Interesting Changed], @sent.categories
    assert_equal "My shiny new Logi", logi.title
    assert_equal "<p>Other things</p>", logi.body
    assert_equal "Interesting/New=Wybo_1", logi.link
  end

  def test_update_failures
    stub_request(:get, "#{SERVER_URL}/Missing=1/do.xml").to_return(status: 404)

    error = assert_raises(LLRemote::Error) { LLRemote::Logi.new(link: "Missing=1").save }
    assert_equal "Error: Can't load: Missing=1. Perhaps wrong link ?", error.message

    stub_request(:get, "#{SERVER_URL}/Denied=1/do.xml").to_return(body: entry_xml(link: "Denied=1"))
    stub_request(:put, "#{SERVER_URL}/Denied=1/do.xml").to_return(status: 403)

    error = assert_raises(LLRemote::Error) { LLRemote::Logi.new(link: "Denied=1", title: "b").save }
    assert_equal "Error: Could not update logi: Denied=1. Wrong credentials ?", error.message
  end

  ### Reloading

  def test_reload
    stub_request(:get, "#{SERVER_URL}/Interesting/New=Wybo_1/do.xml")
      .with(headers: AUTHORIZATION).to_return(body: entry_xml)
    logi = LLRemote::Logi.new(link: "Interesting/New=Wybo_1", title: "Stale", body: "Stale")

    assert_same logi, logi.reload
    assert_equal "My shiny new Logi", logi.title
    assert_equal "<p>New things come about...</p>", logi.body
    assert_equal "Interesting/New=Wybo_1", logi.link
  end

  def test_works_over_https
    LLRemote.setup(access_token: TOKEN, server_url: "https://secure.logilogi.org")
    stub_request(:get, "https://secure.logilogi.org/A=1/do.xml").to_return(
      body: LLRemote::Entry.new(title: "Secure", content: "", alternate_url: "https://secure.logilogi.org/A=1").to_xml
    )

    assert_equal "Secure", LLRemote::Logi.new(link: "A=1").reload.title
  end

  private

  # Remembers the entry that was sent with the request
  def sent_entry(request)
    @sent = LLRemote::Entry.parse(request.body)
  end
end
