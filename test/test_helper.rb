# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "minitest/autorun"
require "webmock/minitest"
require "l_l_remote"

WebMock.disable_net_connect!

module LLRemoteTestHelper
  SERVER_URL = "http://test.logilogi.org"
  TOKEN = "s3cr3t"
  AUTHORIZATION = { "Authorization" => "Basic #{["#{TOKEN}:"].pack('m0')}" }.freeze

  def setup
    LLRemote.setup(access_token: TOKEN, server_url: SERVER_URL)
  end

  def entry_xml(link: "Interesting/New=Wybo_1", title: "My shiny new Logi",
                content: "<p>New things come about...</p>", categories: %w[Interesting New])
    LLRemote::Entry.new(title:, content:, categories:,
                        alternate_url: "#{SERVER_URL}/#{link}",
                        edit_url: "#{SERVER_URL}/#{link}/do.xml").to_xml
  end
end
