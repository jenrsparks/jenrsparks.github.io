# frozen_string_literal: true

require "rational"

module VolumeFilter
  EIGHTH_FRACTIONS = {
    1 => "⅛",
    2 => "¼",
    3 => "⅜",
    4 => "½",
    5 => "⅝",
    6 => "¾",
    7 => "⅞"
  }.freeze

  def format_volume(value)
    rational = Rational(value.to_s)
    eighths = rational * 8
    return format_decimal(rational) unless eighths.denominator == 1

    total_eighths = eighths.numerator
    whole = total_eighths.div(8)
    remainder = total_eighths.remainder(8)

    return whole.to_s if remainder.zero?

    fraction = EIGHTH_FRACTIONS.fetch(remainder)
    whole.positive? ? "#{whole}#{fraction}" : fraction
  rescue ArgumentError, ZeroDivisionError
    value.to_s
  end

  private

  def format_decimal(rational)
    format("%.4f", rational.to_f).sub(/\.?0+\z/, "")
  end
end

Liquid::Template.register_filter(VolumeFilter)
