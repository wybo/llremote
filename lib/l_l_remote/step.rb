# frozen_string_literal: true

module LLRemote
  # The steps on the server, as an ActiveResource
  class Step < ActiveResource::Base
    self.format = :xml

    def self.setup
      self.site = "#{LLRemote.server_url}/do/"
      self.user = LLRemote.access_token
      self.element_name = "step"
    end
  end
end
