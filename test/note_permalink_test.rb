require "minitest/autorun"
require "jekyll"

class NotePermalinkTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def setup
    config = Jekyll.configuration("source" => ROOT, "quiet" => true)
    @site = Jekyll::Site.new(config)
  end

  def test_notes_use_their_folder_and_existing_slug
    {
      "_notes/cocktails/Daiquiri.md" => "/cocktails/daiquiri",
      "_notes/observability/seeds.md" => "/observability/seeds",
      "_notes/programming/hades2.md" => "/programming/hades2",
      "_notes/writing/2026-11-18-signal-choice.md" => "/writing/signal-choice"
    }.each do |path, expected_url|
      assert_equal expected_url, document(path).url
    end
  end

  def test_note_can_override_its_default_permalink
    note = document("_notes/cocktails/Daiquiri.md")
    note.data["permalink"] = "/custom-url"

    assert_equal "/custom-url", note.url
  end

  private

  def document(path)
    doc = Jekyll::Document.new(
      File.join(ROOT, path),
      :site => @site,
      :collection => @site.collections["notes"]
    )
    doc.read
    doc
  end
end
