require "minitest/autorun"
require "liquid"
require_relative "../_plugins/volume_filter"

class VolumeFilterTest < Minitest::Test
  include VolumeFilter

  CONVERSIONS = {
    "units" => {
      "tsp" => { "aliases" => ["tsp", "teaspoon", "teaspoons"], "milliliters" => "4.92892159375" },
      "tbsp" => { "aliases" => ["tbsp", "tablespoon", "tablespoons"], "milliliters" => "14.78676478125" },
      "oz" => { "aliases" => ["oz", "ounce", "ounces", "fl oz"], "milliliters" => "29.5735295625" },
      "ml" => { "aliases" => ["ml", "milliliter", "milliliters"], "milliliters" => "1" }
    }
  }.freeze

  def test_formats_whole_numbers_without_decimal_trailing
    assert_equal "8", format_volume("8.0")
  end

  def test_formats_half_fraction
    assert_equal "½", format_volume("0.5")
  end

  def test_formats_mixed_and_eighth_fractions
    assert_equal "¾", format_volume("0.75")
    assert_equal "1⅛", format_volume("1.125")
    assert_equal "2⅞", format_volume("2.875")
  end

  def test_rounds_to_nearest_eighth_and_marks_approximation
    assert_equal "~1¼", format_volume("1.300")
    assert_equal "~1⅜", format_volume("1.3125")
    assert_equal "~15½", format_volume("15.458333333333332")
  end

  def test_rounds_negative_values_to_nearest_eighth
    assert_equal "~-½", format_volume("-0.51")
  end

  def test_preserves_unrecognized_input
    assert_equal "unknown", format_volume("unknown")
  end

  def test_converts_mixed_volume_units
    assert_in_delta 0.5, convert_volume(3, "tsp", "oz", CONVERSIONS), 0.000001
    assert_in_delta 1.5, convert_volume(3, "tbsp", "oz", CONVERSIONS), 0.000001
    assert_in_delta 29.5735295625, convert_volume(1, "oz", "ml", CONVERSIONS), 0.000001
  end

  def test_normalizes_unit_aliases
    assert_in_delta 1.0, convert_volume(6, "teaspoons", "oz", CONVERSIONS), 0.000001
  end

  def test_identity_and_unknown_units_preserve_numeric_value
    assert_in_delta 2.5, convert_volume(2.5, "oz", "oz", CONVERSIONS), 0.000001
    assert_in_delta 2.5, convert_volume(2.5, "dash", "oz", CONVERSIONS), 0.000001
  end

  def test_scales_from_the_authored_serving_count_without_float_rounding
    assert_equal "2", format_volume(scale_volume(1.5, 4, 3))
    assert_equal "~⅝", format_volume(scale_volume(0.5, 4, 3))
  end

  def test_calculates_reduced_integer_parts_from_mixed_units
    components = [
      { "name" => "Seasoning", "volume" => 0.25, "unit" => "tsp" },
      { "name" => "Spirit", "volume" => 3 },
      { "name" => "Juice", "volume" => 12 },
      { "name" => "Garnish", "volume" => 20, "additive" => true }
    ]

    assert_equal [1, 72, 288, nil], volume_parts(components, "oz", CONVERSIONS)
  end

  def test_calculates_integer_parts_without_fractional_parts
    components = [
      { "volume" => 0.1 },
      { "volume" => 0.25 },
      { "volume" => 0.75 }
    ]

    assert_equal [2, 5, 15], volume_parts(components, "oz", CONVERSIONS)
  end
end
