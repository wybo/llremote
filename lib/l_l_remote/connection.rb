# frozen_string_literal: true

require "net/http"
require "uri"

module LLRemote
  # Talks the Atom Publishing Protocol with the server, authenticating with
  # the access token.
  #
  # For internal use.
  module Connection
    CONTENT_TYPE = "application/atom+xml;type=entry"
    READ_TIMEOUT = 60

    class << self
      # Returns the body of the response
      def get(url) = request(Net::HTTP::Get, url)

      # Posts the body, and returns the body of the response
      def post(url, body) = request(Net::HTTP::Post, url, body)

      # Puts the body, and returns the body of the response
      def put(url, body) = request(Net::HTTP::Put, url, body)

      private

      def request(request_class, url, body = nil)
        uri = URI.parse(url)
        request = request_class.new(uri)
        request.basic_auth(LLRemote.access_token, "") if LLRemote.access_token
        if body
          request.body = body
          request.content_type = CONTENT_TYPE
        end

        response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                                       read_timeout: READ_TIMEOUT) do |http|
          http.request(request)
        end
        return response.body.to_s if response.is_a?(Net::HTTPSuccess)

        raise Error, "#{request.method} #{url} failed: #{response.code} #{response.message}"
      end
    end
  end
end
