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

  private

  def render_header(page)
    html = @site.liquid_renderer.file("header-test").parse("{% include page-header.html %}")
      .render!({ "page" => page }, registers: { site: @site })
    Nokogiri::HTML.fragment(html)
  end
end
