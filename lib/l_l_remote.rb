# frozen_string_literal: true

#--#
# Copyright: (c) 2006-2026 Wybo Wiersma <mail@wybowiersma.net>
#
# MIT Licensed
#++#

require "active_resource"
require_relative "l_l_remote/version"

# LLRemote allows you to save logis remotely.
module LLRemote
  DEFAULT_SERVER_URL = "http://en.logilogi.org"

  # Raised when something goes wrong while talking to the server
  class Error < RuntimeError; end

  class << self
    attr_accessor :access_token, :server_url

    # Sets the api-key and other options.
    #
    # Options:
    # * <tt>access_token</tt> = the API key, required
    # * <tt>server_url</tt> = the logilogi server, defaults to
    #   http://en.logilogi.org
    def setup(access_token:, server_url: DEFAULT_SERVER_URL)
      raise ArgumentError, "Needs :access_token" if access_token.nil?

      self.access_token = access_token
      self.server_url = server_url.delete_suffix("/")
      Path.setup
      Step.setup
      self
    end

    # Loads the LLRemote::Entry for the given link.
    #
    # For internal use.
    def load_entry(link)
      Entry.parse(Connection.get("#{server_url}/#{link}/do.xml"))
    rescue StandardError
      raise Error, "Error: Can't load: #{link}. Perhaps wrong link ?"
    end
  end
end

require_relative "l_l_remote/connection"
require_relative "l_l_remote/entry"
require_relative "l_l_remote/logi"
require_relative "l_l_remote/path"
require_relative "l_l_remote/step"
