# frozen_string_literal: true

module LLRemote
  # The paths on the server, as an ActiveResource
  class Path < ActiveResource::Base
    self.format = :xml

    def self.setup
      self.site = "#{LLRemote.server_url}/do/"
      self.user = LLRemote.access_token
      self.element_name = "path"
    end
  end
end
