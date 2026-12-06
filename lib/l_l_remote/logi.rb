# frozen_string_literal: true

module LLRemote
  # LLRemote::Logi is a logi that can be read and saved remotely
  class Logi
    attr_accessor :link, :title, :body

    # Initializes a logi.
    #
    # Options:
    # * <tt>link</tt> = link of the logi (can have different tags for
    #   existing logis to update its tags)
    # * <tt>title</tt> = the title (optional for existing logi)
    # * <tt>body</tt> = the body (optional for existing logi)
    def initialize(link: nil, title: nil, body: nil)
      @link = link
      @title = title
      @body = body
    end

    # Loads the logi with its remote data
    def reload
      apply(LLRemote.load_entry(link))
    end

    # Saves the logi. It creates it if it doesn't exist, and updates it if
    # it does (existing logis have a = in their link).
    def save = link.to_s.include?("=") ? update : create

    private

    def create
      if [link, title, body].any? { it.nil? || it.empty? }
        raise Error, "Logi needs link, body and title to be created"
      end

      entry = Entry.new(title:, content: html_body, categories: tags)
      begin
        response = Connection.post("#{LLRemote.server_url}/do/logis/#{link}/do.xml", entry.to_xml)
      rescue StandardError
        raise Error, "Error: Could not create logi: #{link}. Wrong credentials ?"
      end
      apply(Entry.parse(response))
    end

    def update
      entry = LLRemote.load_entry(link)
      entry.title = title if title
      entry.content = html_body if body
      entry.categories = tags

      begin
        Connection.put(entry.edit_url || "#{LLRemote.server_url}/#{link}/do.xml", entry.to_xml)
      rescue StandardError
        raise Error, "Error: Could not update logi: #{link}. Wrong credentials ?"
      end
      apply(entry)
    end

    # Sets the attributes from the entry
    def apply(entry)
      self.title = entry.title
      self.body = entry.content
      self.link = entry.alternate_url.to_s.delete_prefix("#{LLRemote.server_url}/").strip
      self
    end

    # The tags are everything in the link before the =
    def tags = link.split("=").first.split("/")

    # Turns the lines of the body into html paragraphs
    def html_body = "<p>#{body.strip.split("\n").join('</p> <p>')}</p>"
  end
end
