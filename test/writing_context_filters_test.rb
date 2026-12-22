require "minitest/autorun"
require "liquid"
require_relative "../_plugins/writing_context_filters"

class WritingContextFiltersTest < Minitest::Test
  include WritingContextFilters

  def test_calculates_read_time_from_article_content
    assert_equal 1, writing_read_time("word " * 200)
    assert_equal 2, writing_read_time("word " * 201)
  end

  def test_ignores_liquid_and_html_markup_when_counting_words
    assert_equal 1, writing_read_time('{% assign value = "ignored words" %}<p>only visible words</p>')
  end

  def test_counts_toc_heading_levels_but_not_code_examples
    content = <<~MARKDOWN
      # Article title
      ## Overview
      ### Details
      <h2>Markup heading</h2>

      ```
      ## Code sample
      ```
    MARKDOWN

    assert_equal 3, writing_section_count(content)
  end

  def test_rejects_an_invalid_reading_speed_with_a_safe_default
    assert_equal 1, writing_read_time("word " * 200, 0)
  end
end
