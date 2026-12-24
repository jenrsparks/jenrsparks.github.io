require "minitest/autorun"
require "liquid"
require_relative "../_plugins/volume_filter"

class VolumeFilterTest < Minitest::Test
  include VolumeFilter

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

  def test_trims_fallback_decimal_trailing_zeroes
    assert_equal "1.3", format_volume("1.300")
  end

  def test_preserves_unrecognized_input
    assert_equal "unknown", format_volume("unknown")
  end
end
