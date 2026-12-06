# frozen_string_literal: true

require_relative "test_helper"

class EntryTest < Minitest::Test
  ATOM = <<~XML
    <?xml version="1.0" encoding="UTF-8"?>
    <entry xmlns="http://www.w3.org/2005/Atom">
      <id>tag:logilogi.org,2009:Interesting/New=Wybo_1</id>
      <title>A &amp; B</title>
      <content type="html">&lt;p&gt;Body &amp;amp; soul&lt;/p&gt;</content>
      <category term="Interesting"/>
      <category term="New"/>
      <link rel="alternate" href="http://en.logilogi.org/Interesting/New=Wybo_1"/>
      <link rel="edit" href="http://en.logilogi.org/Interesting/New=Wybo_1/do.xml"/>
    </entry>
  XML

  def test_parse
    entry = LLRemote::Entry.parse(ATOM)

    assert_equal "A & B", entry.title
    assert_equal "<p>Body &amp; soul</p>", entry.content
    assert_equal %w[Interesting New], entry.categories
    assert_equal "http://en.logilogi.org/Interesting/New=Wybo_1", entry.alternate_url
    assert_equal "http://en.logilogi.org/Interesting/New=Wybo_1/do.xml", entry.edit_url
  end

  def test_parse_minimal_entry
    entry = LLRemote::Entry.parse('<entry xmlns="http://www.w3.org/2005/Atom"/>')

    assert_nil entry.title
    assert_equal "", entry.content
    assert_empty entry.categories
    assert_nil entry.alternate_url
    assert_nil entry.edit_url
  end

  def test_parse_treats_links_without_rel_as_alternate
    entry = LLRemote::Entry.parse(
      '<entry xmlns="http://www.w3.org/2005/Atom"><link href="http://a.org/B=1"/></entry>'
    )

    assert_equal "http://a.org/B=1", entry.alternate_url
  end

  def test_parse_refuses_anything_else
    ["", "not xml", "<html/>", "<entry/>", '<feed xmlns="http://www.w3.org/2005/Atom"/>'].each do |xml|
      assert_raises(LLRemote::Error, REXML::ParseException, "for #{xml.inspect}") do
        LLRemote::Entry.parse(xml)
      end
    end
  end

  def test_to_xml_round_trips
    entry = LLRemote::Entry.new(title: "A & <B>", content: "<p>Ünïcode &amp; \"quotes\"</p>",
                                categories: %w[One Two], alternate_url: "http://a.org/One/Two=1",
                                edit_url: "http://a.org/One/Two=1/do.xml")
    parsed = LLRemote::Entry.parse(entry.to_xml)

    %i[title content categories alternate_url edit_url].each do |attribute|
      assert_equal entry.public_send(attribute), parsed.public_send(attribute)
    end
  end

  def test_to_xml
    xml = LLRemote::Entry.new(title: "T", content: "<p>C</p>", categories: ["One"]).to_xml

    assert_includes xml, "xmlns='http://www.w3.org/2005/Atom'"
    assert_includes xml, "<title>T</title>"
    assert_includes xml, "<content type='html'>&lt;p&gt;C&lt;/p&gt;</content>"
    assert_includes xml, "<category term='One'/>"
    refute_includes xml, "<link"
  end
end
