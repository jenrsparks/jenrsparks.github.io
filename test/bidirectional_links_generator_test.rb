require "minitest/autorun"
require "jekyll"
require "json"
require "nokogiri"
require "tmpdir"
require_relative "../_plugins/bidirectional_links_generator"

class BidirectionalLinksGeneratorTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_metadata_links_create_one_backlink_and_graph_edge
    site = Jekyll::Site.new(Jekyll.configuration("source" => ROOT, "quiet" => true))
    site.read
    notes = site.collections["notes"].docs
    brandy = notes.find { |note| note.data["title"] == "Brandy Alexander" }
    screaming = notes.find { |note| note.data["title"] == "Screaming Orgasm" }
    moose = notes.find { |note| note.data["title"] == "Moose Milk" }
    screaming.data["references"] = [{ "related" => ["[[Daiquiri|Daiquiri variation]]", "[[Missing]]"] }]
    screaming.data["self_reference"] = "[[Screaming Orgasm]]"

    graph = nil
    Dir.mktmpdir do |directory|
      Dir.mkdir(File.join(directory, "_includes"))
      Dir.chdir(directory) do
        BidirectionalLinksGenerator.new.generate(site)
        graph = JSON.parse(File.read("_includes/notes_graph.json"))
      end
    end

    assert_includes brandy.data["backlinks"], screaming
    assert_equal 1, brandy.data["backlinks"].count(moose)
    daiquiri = notes.find { |note| note.data["title"] == "Daiquiri" }
    assert_includes daiquiri.data["backlinks"], screaming
    refute_includes screaming.data["backlinks"], screaming
    parent_html = site.liquid_renderer.file("parent-link-test")
      .parse("{% include context/telemetry-field.html source=source field=field %}")
      .render!(
        {
          "source" => moose.data,
          "field" => { "key" => "parent", "label" => "Parent", "type" => "link" }
        },
        registers: { site: site }
      )
    parent_link = Nokogiri::HTML.fragment(parent_html).at_css("a.internal-link")
    assert_equal "/cocktails/brandy-alexander", parent_link["href"]
    assert_equal "Brandy Alexander", parent_link.text.strip
    [screaming, moose].each do |source|
      edge = { "source" => source.data["title"].bytes.join, "target" => brandy.data["title"].bytes.join }
      assert_equal 1, graph["edges"].count(edge)
    end
  end

  def test_wiki_targets_match_filenames_and_ignore_unknown_values
    site = Jekyll::Site.new(Jekyll.configuration("source" => ROOT, "quiet" => true))
    site.read
    notes = site.collections["notes"].docs
    jackies = notes.find { |note| note.basename == "Brandy Alexander Milkshake.md" }
    jackies.data["title"] = "A different title"

    targets = WikiLinks.targets({ "nested" => ["[[brandy alexander milkshake|A label]]", "[[Missing]]", nil] }, notes)

    assert_equal [jackies], targets
  end
end