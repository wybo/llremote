# frozen_string_literal: true

require "rexml/document"

module LLRemote
  # A minimal Atom entry: just the things that logis need.
  #
  # For internal use.
  class Entry
    ATOM_NAMESPACE = "http://www.w3.org/2005/Atom"

    attr_accessor :title, :content, :categories, :alternate_url, :edit_url

    def initialize(title: nil, content: nil, categories: [], alternate_url: nil, edit_url: nil)
      @title = title
      @content = content
      @categories = categories
      @alternate_url = alternate_url
      @edit_url = edit_url
    end

    # Parses an entry from the XML of an Atom entry document
    def self.parse(xml)
      root = REXML::Document.new(xml).root
      raise Error, "Not an Atom entry" unless root&.name == "entry" && root.namespace == ATOM_NAMESPACE

      links = root.get_elements("link").to_h do |link|
        [link.attributes["rel"] || "alternate", link.attributes["href"]]
      end
      new(title: root.elements["title"]&.text,
          content: root.elements["content"]&.text.to_s,
          categories: root.get_elements("category").map { it.attributes["term"] },
          alternate_url: links["alternate"],
          edit_url: links["edit"])
    end

    # Returns the entry as the XML of an Atom entry document
    def to_xml
      document = REXML::Document.new
      document << REXML::XMLDecl.new("1.0", "UTF-8")
      entry = document.add_element("entry", "xmlns" => ATOM_NAMESPACE)
      entry.add_element("title").text = title
      entry.add_element("content", "type" => "html").text = content
      categories.each { entry.add_element("category", "term" => it) }
      entry.add_element("link", "rel" => "alternate", "href" => alternate_url) if alternate_url
      entry.add_element("link", "rel" => "edit", "href" => edit_url) if edit_url
      document.to_s
    end
  end
end
