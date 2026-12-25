require "minitest/autorun"
require "jekyll"
require "nokogiri"

class PageHeaderTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def setup
    @site = Jekyll::Site.new(Jekyll.configuration("source" => ROOT, "quiet" => true))
    @site.read
  end

  def test_subtitle_fills_empty_context
    header = render_header("title" => "Writing", "subtitle" => "A subtitle")

    assert_equal "A subtitle", header.at_css(".tg-page-header-subtitle--context").text.strip
    assert header.at_css(".tg-page-header-layout--no-context.tg-page-header-layout--subtitle-context")
    assert header.at_css(".tg-page-header-copy .tg-page-header-subtitle--context")
  end

  def test_context_takes_precedence_over_subtitle
    header = render_header(
      "title" => "Writing", "subtitle" => "A subtitle",
      "context_include" => "context/writing.html", "content" => "## Heading"
    )

    assert header.at_css(".tg-page-header-context")
    assert_equal "A subtitle", header.at_css(".tg-page-header-copy .tg-page-header-subtitle").text.strip
    refute header.at_css(".tg-page-header-subtitle--context")
  end

  def test_subtitle_fills_context_include_with_no_fields
    header = render_header(
      "title" => "Cocktails", "subtitle" => "A subtitle",
      "context_include" => "context/cocktails.html"
    )

    assert_equal "A subtitle", header.at_css(".tg-page-header-subtitle--context").text.strip
    refute header.at_css(".tg-page-header-context")
  end

  def test_header_without_context_or_subtitle_remains_single_column
    header = render_header("title" => "Writing", "subtitle" => " ")

    assert header.at_css(".tg-page-header-layout--no-context")
    refute header.at_css(".tg-page-header-subtitle")
  end

  def test_external_link_field_links_separate_label_and_url
    fragment = render_telemetry(
      { "source" => "Cocktail Codex", "source_url" => "https://cocktailcodex.com" },
      { "key" => "source", "label" => "Source", "type" => "external-link", "url_key" => "source_url" }
    )

    link = fragment.at_css("a.external-link")
    assert_equal "Cocktail Codex", link.text.strip
    assert_equal "https://cocktailcodex.com", link["href"]
  end

  def test_external_link_field_without_url_is_plain_text
    fragment = render_telemetry(
      { "source" => "Original" },
      { "key" => "source", "label" => "Source", "type" => "external-link", "url_key" => "source_url" }
    )

    assert_equal "Original", fragment.at_css(".tg-telemetry-val").text.strip
    refute fragment.at_css("a")
  end

  private

  def render_header(page)
    html = @site.liquid_renderer.file("header-test").parse("{% include page-header.html %}")
      .render!({ "page" => page }, registers: { site: @site })
    Nokogiri::HTML.fragment(html)
  end

  def render_telemetry(source, field)
    html = @site.liquid_renderer.file("telemetry-test").parse("{% include context/telemetry-field.html source=source field=field %}")
      .render!({ "source" => source, "field" => field }, registers: { site: @site })
    Nokogiri::HTML.fragment(html)
  end
end
