require "minitest/autorun"
require "jekyll"
require "nokogiri"

class CocktailInclusionsTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def setup
    @site = Jekyll::Site.new(Jekyll.configuration("source" => ROOT, "quiet" => true))
    @site.read
  end

  def test_ratio_grid_excludes_additives_and_preserves_ingredient_colors
    recipe = { "ingredients" => [
      { "name" => "Spirit", "parts" => 2 },
      { "name" => "Bitters", "parts" => 10, "additive" => true },
      { "name" => "Citrus", "parts" => 1 }
    ] }
    html = @site.liquid_renderer.file("ratio-test")
      .parse("{% include cocktails/ratio-grid.html source=recipe %}")
      .render!({ "recipe" => recipe }, registers: { site: @site })
    grid = Nokogiri::HTML.fragment(html).at_css(".tg-ratio-grid")

    assert_equal "Ratio components: Spirit: 2 parts; Citrus: 1 part", grid["aria-label"]
    assert_equal ["Spirit: 2 parts", "Citrus: 1 part"], grid.css(".tg-ratio-unit").map { |segment| segment["title"] }
    assert grid.at_css(".tg-ratio-unit--0")
    assert grid.at_css(".tg-ratio-unit--2")
    refute grid.at_css(".tg-ratio-unit--1")
  end

  def test_tiered_list_renders_criteria_and_custom_label_classes
    criteria = [{
      "title" => "Ingredients",
      "tiers" => [
        { "label" => "Easy", "description" => "Few items", "label_class" => "is-easy" },
        { "label" => "Expert", "description" => "Specialized items" }
      ]
    }]
    html = @site.liquid_renderer.file("tiered-list-test")
      .parse("{% include tiered-list.html criteria=criteria %}")
      .render!({ "criteria" => criteria }, registers: { site: @site })
    list = Nokogiri::HTML.fragment(html).at_css(".tg-tiered-list")

    assert_equal "Ingredients", list.at_css(".tg-tiered-list__heading").text.strip
    assert_equal ["Easy", "Expert"], list.css(".tg-tiered-list__label").map { |label| label.text.strip }
    assert_equal ["Few items", "Specialized items"], list.css(".tg-tiered-list__description").map { |description| description.text.strip }
    assert list.at_css(".tg-tiered-list__label.is-easy")
  end

  def test_amaretto_sour_excludes_bitters_from_totals
    note = @site.collections["notes"].docs.find { |document| document.data["title"] == "Amaretto Sour" }
    section = render_cocktail(note.data).at_css(".tg-cocktail-ingredients")
    bitters = section.css(".tg-cocktail-ingredient").find { |row| row.text.include?("Angostura bitters") }

    assert_equal "1 dash", bitters.at_css(".tg-cocktail-ingredient-volume").text.strip
    assert_equal "-", bitters.at_css(".tg-cocktail-ingredient-parts").text.strip
    assert bitters.at_css(".tg-cocktail-ingredient-marker--garnish")
    assert_equal "13 parts", section.at_css(".tg-cocktail-total-parts").text.strip
    assert_equal "3¼ oz", section.at_css(".tg-cocktail-total-volume").text.strip
    refute_includes section.at_css(".tg-ratio-grid")["aria-label"], "Angostura bitters"
    assert_equal 3, section.css(".tg-ratio-grid .tg-ratio-unit").length
  end

  def test_unit_only_and_zero_volume_additives_remain_in_order
    page = { "volume_units" => "oz", "recipes" => [{ "name" => "Base", "ingredients" => [
      { "name" => "Spirit", "volume" => 2, "parts" => 2 },
      { "name" => "Salt", "unit" => "salt rim", "additive" => true },
      { "name" => "Citrus", "volume" => 1, "parts" => 1 },
      { "name" => "Color", "volume" => 0, "unit" => "drops", "additive" => true },
      { "name" => "Spice", "additive" => true }
    ] }] }
    section = render_cocktail(page).at_css(".tg-cocktail-ingredients")
    rows = section.css(".tg-cocktail-ingredient")

    assert_equal ["Spirit", "Salt", "Citrus", "Color", "Spice"], rows.map { |row| row.at_css(".tg-cocktail-ingredient-name").text.strip }
    assert_equal ["2 oz", "salt rim", "1 oz", "0 drops", "-"], rows.map { |row| row.at_css(".tg-cocktail-ingredient-volume").text.strip }
    assert_equal ["2 parts", "-", "1 part", "-", "-"], rows.map { |row| row.at_css(".tg-cocktail-ingredient-parts").text.strip }
    assert_equal "3 oz", section.at_css(".tg-cocktail-total-volume").text.strip
    assert rows[2].at_css(".tg-cocktail-ingredient-marker.tg-ratio-unit--2")
    assert section.at_css(".tg-ratio-grid .tg-ratio-unit--2")
  end

  def test_all_additives_and_zero_parts_have_no_ratio_grid
    [
      [{ "name" => "Salt", "unit" => "pinch", "parts" => 3, "additive" => true }],
      [{ "name" => "Water", "volume" => 0, "parts" => 0 }]
    ].each do |ingredients|
      page = { "volume_units" => "oz", "recipes" => [{ "name" => "Base", "ingredients" => ingredients }] }
      section = render_cocktail(page).at_css(".tg-cocktail-ingredients")

      refute section.at_css(".tg-ratio-grid")
      assert_equal "0 oz", section.at_css(".tg-cocktail-total-volume").text.strip
      assert_equal "0 parts", section.at_css(".tg-cocktail-total-parts").text.strip
    end
  end

  def test_explicit_empty_unit_overrides_default_with_or_without_volume
    page = { "volume_units" => "oz", "recipes" => [{ "name" => "Base", "ingredients" => [
      { "name" => "Count", "volume" => 2, "unit" => "", "additive" => true },
      { "name" => "Salt", "unit" => "", "additive" => true },
      { "name" => "Default", "volume" => 1, "parts" => 1 },
      { "name" => "Null", "volume" => 1, "unit" => nil, "parts" => 1 },
      { "name" => "Custom", "volume" => 1, "unit" => "dash", "additive" => true }
    ] }] }
    rows = render_cocktail(page).css(".tg-cocktail-ingredient")

    assert_equal ["2", "", "1 oz", "1 oz", "1 dash"], rows.map { |row| row.at_css(".tg-cocktail-ingredient-volume").text }
  end

  def test_grand_marnier_margarita_salt_has_no_amount_or_unit
    note = @site.collections["notes"].docs.find { |document| document.data["title"] == "Grand Marnier Margarita" }
    row = render_cocktail(note.data).css(".tg-cocktail-ingredient")
      .find { |ingredient| ingredient.at_css(".tg-cocktail-ingredient-name").text.strip == "Salt" }

    assert_equal "", row.at_css(".tg-cocktail-ingredient-volume").text
    assert_equal "-", row.at_css(".tg-cocktail-ingredient-parts").text.strip
  end

  def test_existing_daiquiri_totals_are_unchanged
    note = @site.collections["notes"].docs.find { |document| document.data["title"] == "Daiquiri" }
    section = render_cocktail(note.data).at_css(".tg-cocktail-ingredients")

    assert_equal "15 parts", section.at_css(".tg-cocktail-total-parts").text.strip
    assert_equal "3¾ oz", section.at_css(".tg-cocktail-total-volume").text.strip
    volumes = section.css(".tg-cocktail-ingredient-volume").map { |volume| volume.text.strip }
    assert_equal ["2 oz", "1 oz", "¾ oz", ""], volumes
    assert note.data["recipes"].first["ingredients"].all? { |ingredient| !ingredient.key?("parts") }
    assert_equal 3, section.css(".tg-ratio-grid .tg-ratio-unit").length
    assert_includes section.text, "Lime wedge"
  end

  def test_bloody_mary_mixed_units_are_converted_for_total
    note = @site.collections["notes"].docs.find { |document| document.data["title"] == "Bloody Mary" }
    cocktail = render_cocktail(note.data)
    section = cocktail.at_css(".tg-cocktail-ingredients")

    assert_equal "~15½ oz", section.at_css(".tg-cocktail-total-volume").text.strip
    assert_equal "371 parts", section.at_css(".tg-cocktail-total-parts").text.strip
    assert_equal [
      "Tabasco sauce: 1 part",
      "Black pepper: 1 part",
      "Celery salt: 1 part",
      "Worcestershire sauce: 8 parts",
      "Vodka: 72 parts",
      "V8 juice: 288 parts"
    ], section.css(".tg-ratio-grid .tg-ratio-unit").map { |segment| segment["title"] }
    assert cocktail.at_css(".tg-tabs--single")
    assert cocktail.at_css(".tg-tabs--single .tg-tabpanel")
    refute cocktail.at_css(".tg-tablist")
    refute cocktail.at_css("[role='tab']")
    refute cocktail.at_css("[role='tabpanel']")
  end

  def test_multiple_recipes_render_with_tabs
    page = { "volume_units" => "oz", "recipes" => [
      { "name" => "Base", "ingredients" => [{ "name" => "Spirit", "volume" => 1 }] },
      { "name" => "Variation", "ingredients" => [{ "name" => "Spirit", "volume" => 2 }] }
    ] }
    cocktail = render_cocktail(page)

    assert_equal ["Original", "Variation"], cocktail.css("[role='tab']").map { |tab| tab.text.strip }
    assert_equal 2, cocktail.css("[role='tabpanel']").length
    assert cocktail.at_css(".tg-tabs")
  end

  def test_serving_control_renders_each_recipe_at_the_base_recipe_serving_count
    page = { "volume_units" => "oz", "recipes" => [
      {
        "name" => "Base",
        "servings" => 4,
        "ingredients" => [{ "name" => "Spirit", "volume" => 2 }]
      },
      {
        "name" => "Variation",
        "servings" => 2,
        "ingredients" => [
          { "name" => "Juice", "volume" => 0.25 },
          { "name" => "Salt", "unit" => "salt rim", "additive" => true }
        ]
      }
    ] }
    cocktail = render_cocktail(page)

    assert_equal "4", cocktail.at_css("[data-serving-input]")["value"]
    assert_equal ["4", "2"], cocktail.css("[data-recipe-serving-size]").map { |section| section["data-recipe-serving-size"] }
    amounts = cocktail.css("[data-serving-volume].tg-cocktail-ingredient-volume")
    assert_equal ["2 oz", "½ oz"], amounts.map { |amount| amount.text.strip }
    assert_equal ["2", "0.25"], amounts.map { |amount| amount["data-serving-volume"] }
    assert_equal ["2 oz", "½ oz"], cocktail.css(".tg-cocktail-total-volume").map { |total| total.text.strip }
    assert_equal "salt rim", cocktail.css(".tg-cocktail-ingredient-volume").last.text.strip
  end

  def test_serving_control_defaults_to_one_when_servings_are_omitted
    page = { "volume_units" => "oz", "recipes" => [
      { "name" => "Base", "ingredients" => [{ "name" => "Spirit", "volume" => 1 }] }
    ] }
    cocktail = render_cocktail(page)

    assert_equal "1", cocktail.at_css("[data-serving-input]")["value"]
    assert_equal "1", cocktail.at_css("[data-recipe-serving-size]")["data-recipe-serving-size"]
    assert_equal "1 oz", cocktail.at_css(".tg-cocktail-ingredient-volume").text.strip
  end

  def test_telemetry_sum_converts_mixed_units_and_excludes_additives
    source = { "ingredients" => [
      { "name" => "Spirit", "volume" => 1, "unit" => "oz" },
      { "name" => "Syrup", "volume" => 1, "unit" => "tsp" },
      { "name" => "Bitters", "volume" => 10, "unit" => "dash", "additive" => true }
    ] }
    field = { "key" => "ingredients", "label" => "Volume", "type" => "sum", "sum_key" => "volume" }
    html = @site.liquid_renderer.file("sum-test")
      .parse("{% include context/telemetry-field.html source=source field=field volume_units='oz' volume_conversions=conversions %}")
      .render!(
        {
          "source" => source,
          "field" => field,
          "conversions" => @site.data["volume_conversions"]
        },
        registers: { site: @site }
      )
    telemetry = Nokogiri::HTML.fragment(html).at_css(".tg-telemetry-val")

    assert_equal "~1⅛ oz", telemetry.text.strip
  end

  def test_telemetry_ratio_calculates_integer_parts_from_volumes
    source = { "ingredients" => [
      { "name" => "Spirit", "volume" => 1, "parts" => 10 },
      { "name" => "Syrup", "volume" => 3, "unit" => "tsp", "parts" => 1 }
    ] }
    field = { "key" => "ingredients", "label" => "Ratio", "type" => "ratio" }
    html = @site.liquid_renderer.file("ratio-telemetry-test")
      .parse("{% include context/telemetry-field.html source=source field=field volume_units='oz' volume_conversions=conversions %}")
      .render!(
        {
          "source" => source,
          "field" => field,
          "conversions" => @site.data["volume_conversions"]
        },
        registers: { site: @site }
      )
    grid = Nokogiri::HTML.fragment(html).at_css(".tg-ratio-grid")

    assert_equal "Ratio components: Spirit: 2 parts; Syrup: 1 part", grid["aria-label"]
    assert_equal ["Spirit: 2 parts", "Syrup: 1 part"], grid.css(".tg-ratio-unit").map { |segment| segment["title"] }
  end

  private

  def render_cocktail(page)
    html = @site.liquid_renderer.file("cocktail-test")
      .parse(@site.layouts["cocktails"].content)
      .render!({ "page" => page, "site" => @site.site_payload["site"], "content" => "" }, registers: { site: @site })
    Nokogiri::HTML.fragment(html)
  end
end