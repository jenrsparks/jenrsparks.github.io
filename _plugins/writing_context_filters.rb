# frozen_string_literal: true

module WritingContextFilters
  WORD_PATTERN = /[[:alnum:]]+(?:['’-][[:alnum:]]+)*/u
  FENCED_CODE_PATTERN = /^[ \t]*(?:```|~~~).*?(?:^[ \t]*(?:```|~~~)[ \t]*$)/m

  def writing_read_time(content, words_per_minute = 200)
    words_per_minute = Integer(words_per_minute)
    words_per_minute = 200 unless words_per_minute.positive?

    text = content.to_s
      .gsub(/{%.*?%}|{{.*?}}/m, " ")
      .gsub(/<[^>]+>/, " ")
      .gsub(/!?\[([^\]]+)\]\([^)]+\)/, '\1')

    [((text.scan(WORD_PATTERN).length).fdiv(words_per_minute)).ceil, 1].max
  rescue ArgumentError, TypeError
    1
  end

  def writing_section_count(content)
    text = content.to_s.gsub(FENCED_CODE_PATTERN, " ")
    markdown_headings = text.scan(/^[ \t]{0,3}[#]{2,6}[ \t]+\S.*$/)
    html_headings = text.scan(/<h[2-6](?:\s[^>]*)?>/i)

    markdown_headings.length + html_headings.length
  end
end

Liquid::Template.register_filter(WritingContextFilters)
