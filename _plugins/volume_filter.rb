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
    rounded_eighths = eighths.round
    prefix = rounded_eighths == eighths ? "" : "~"
    "#{prefix}#{format_eighths(rounded_eighths)}"
  rescue ArgumentError, ZeroDivisionError
    value.to_s
  end

  def convert_volume(value, source_unit, target_unit, conversions)
    convert_volume_rational(value, source_unit, target_unit, conversions).to_f
  rescue ArgumentError, ZeroDivisionError
    begin
      Float(value)
    rescue ArgumentError, TypeError
      value
    end
  end

  def scale_volume(value, servings, recipe_servings)
    Rational(value.to_s) * Rational(servings.to_s) / Rational(recipe_servings.to_s)
  end

  def volume_parts(components, target_unit, conversions)
    converted_volumes = Array(components).map do |component|
      next if component["additive"] == true || component[:additive] == true

      volume = component["volume"] || component[:volume]
      next if volume.nil?

      unit = if component.key?("unit") || component.key?(:unit)
               component["unit"] || component[:unit]
             end
      unit = target_unit if unit.nil? || unit.to_s.empty?
      convert_volume_rational(volume, unit, target_unit, conversions)
    rescue ArgumentError, ZeroDivisionError
      nil
    end

    common_denominator = converted_volumes.compact.map(&:denominator).reduce(1, :lcm)
    integer_values = converted_volumes.map do |volume|
      next if volume.nil?

      (volume * common_denominator).numerator
    end
    divisor = integer_values.compact.map(&:abs).reject(&:zero?).reduce(&:gcd) || 1

    integer_values.map { |volume| volume.nil? ? nil : volume / divisor }
  end

  private

  def format_eighths(total_eighths)
    sign = total_eighths.negative? ? "-" : ""
    total_eighths = total_eighths.abs
    whole = total_eighths.div(8)
    remainder = total_eighths.remainder(8)

    return "#{sign}#{whole}" if remainder.zero?

    fraction = EIGHTH_FRACTIONS.fetch(remainder)
    whole.positive? ? "#{sign}#{whole}#{fraction}" : "#{sign}#{fraction}"
  end

  def volume_unit_factor(unit, conversions)
    return nil unless unit && conversions

    normalized_unit = normalize_volume_unit(unit)
    return nil if normalized_unit.empty?

    units = conversions["units"] || conversions[:units] || {}
    units.each do |canonical_unit, definition|
      canonical = canonical_unit.to_s
      aliases = definition["aliases"] || definition[:aliases] || []
      milliliters = definition["milliliters"] || definition[:milliliters]
      return Rational(milliliters.to_s) if
        normalize_volume_unit(canonical) == normalized_unit ||
        aliases.any? { |alias_unit| normalize_volume_unit(alias_unit) == normalized_unit }
    end

    nil
  end

  def convert_volume_rational(value, source_unit, target_unit, conversions)
    rational = Rational(value.to_s)
    source_factor = volume_unit_factor(source_unit, conversions)
    target_factor = volume_unit_factor(target_unit, conversions)

    return rational unless source_factor && target_factor

    rational * source_factor / target_factor
  end

  def normalize_volume_unit(unit)
    unit.to_s.downcase.strip.gsub(/[.\s_-]+/, " ").strip
  end
end

Liquid::Template.register_filter(VolumeFilter)
