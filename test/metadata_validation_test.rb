require "date"
require "minitest/autorun"
require "yaml"

class MetadataValidationTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  CONTENT_DIRECTORIES = %w[_notes _pages].freeze
  DIFFICULTY_VALUES = %w[easy intermediate advanced expert].freeze
  GLASS_ICON_DIRECTORY = File.join(ROOT, "assets/images/cocktails/glasses")
  GLASS_ICON_NAMES = Dir.glob(File.join(GLASS_ICON_DIRECTORY, "*.png"))
    .map { |path| File.basename(path, ".png") }
    .sort
    .freeze
  LIGHT_GLASS_VALUES = GLASS_ICON_NAMES.reject { |name| name.end_with?("-dark") }.freeze
  DARK_GLASS_VALUES = GLASS_ICON_NAMES
    .filter_map { |name| name.delete_suffix("-dark") if name.end_with?("-dark") }
    .freeze
  GLASS_VALUES = (LIGHT_GLASS_VALUES & DARK_GLASS_VALUES).sort.freeze
  GLASS_ICON_MISMATCHES =
    (LIGHT_GLASS_VALUES - DARK_GLASS_VALUES).map { |name| "#{name}.png is missing #{name}-dark.png" } +
    (DARK_GLASS_VALUES - LIGHT_GLASS_VALUES).map { |name| "#{name}-dark.png is missing #{name}.png" }
  EQUIPMENT_ICON_DIRECTORY = File.join(ROOT, "assets/images/cocktails/equipment")
  EQUIPMENT_ICON_NAMES = Dir.glob(File.join(EQUIPMENT_ICON_DIRECTORY, "*.png"))
    .map { |path| File.basename(path, ".png") }
    .sort
    .freeze
  LIGHT_EQUIPMENT_VALUES = EQUIPMENT_ICON_NAMES.reject { |name| name.end_with?("-dark") }.freeze
  DARK_EQUIPMENT_VALUES = EQUIPMENT_ICON_NAMES
    .filter_map { |name| name.delete_suffix("-dark") if name.end_with?("-dark") }
    .freeze
  EQUIPMENT_VALUES = (LIGHT_EQUIPMENT_VALUES & DARK_EQUIPMENT_VALUES).sort.freeze
  EQUIPMENT_ICON_MISMATCHES =
    (LIGHT_EQUIPMENT_VALUES - DARK_EQUIPMENT_VALUES).map { |name| "#{name}.png is missing #{name}-dark.png" } +
    (DARK_EQUIPMENT_VALUES - LIGHT_EQUIPMENT_VALUES).map { |name| "#{name}-dark.png is missing #{name}.png" }
  CRAFT_ICON_DIRECTORY = File.join(ROOT, "assets/images/crafts/icons")
  CRAFT_ICON_NAMES = Dir.glob(File.join(CRAFT_ICON_DIRECTORY, "*.png"))
    .map { |path| File.basename(path, ".png") }
    .sort
    .freeze
  LIGHT_CRAFT_VALUES = CRAFT_ICON_NAMES.reject { |name| name.end_with?("-dark") }.freeze
  DARK_CRAFT_VALUES = CRAFT_ICON_NAMES
    .filter_map { |name| name.delete_suffix("-dark") if name.end_with?("-dark") }
    .freeze
  CRAFT_VALUES = (LIGHT_CRAFT_VALUES & DARK_CRAFT_VALUES).sort.freeze
  CRAFT_ICON_MISMATCHES =
    (LIGHT_CRAFT_VALUES - DARK_CRAFT_VALUES).map { |name| "#{name}.png is missing #{name}-dark.png" } +
    (DARK_CRAFT_VALUES - LIGHT_CRAFT_VALUES).map { |name| "#{name}-dark.png is missing #{name}.png" }
  ACCEPTED_VALUES = {
    "difficulty" => DIFFICULTY_VALUES,
    "glass" => GLASS_VALUES
  }.freeze
  FRONT_MATTER_PATTERN = /\A---[ \t]*\r?\n(.*?)\r?\n---[ \t]*(?:\r?\n|\z)/m

  def test_accepts_each_declared_enum_value
    ACCEPTED_VALUES.each do |attribute, values|
      refute_empty values, "No accepted values configured for #{attribute}"

      values.each do |value|
        assert_empty validate_metadata(attribute => value), "#{attribute}=#{value}"
      end
    end
  end

  def test_rejects_unsupported_enum_values
    assert_match(/difficulty/, validate_metadata("difficulty" => "novice").first)
    assert_match(/glass/, validate_metadata("glass" => "tumbler").first)
    assert_match(/glass/, validate_metadata("glass" => "Nora and Nick").first)
  end

  def test_human_readable_glass_name_resolves_to_icon_slug
    assert_empty validate_metadata("glass" => "Nick and Nora")
  end

  def test_each_glass_icon_has_a_light_and_dark_pair
    assert_empty GLASS_ICON_MISMATCHES, "Glass icon mismatches:\n#{GLASS_ICON_MISMATCHES.join("\n")}"
  end

  def test_each_equipment_icon_has_a_light_and_dark_pair
    assert_empty EQUIPMENT_ICON_MISMATCHES, "Equipment icon mismatches:\n#{EQUIPMENT_ICON_MISMATCHES.join("\n")}"
  end

  def test_each_craft_icon_has_a_light_and_dark_pair
    assert_empty CRAFT_ICON_MISMATCHES, "Craft icon mismatches:\n#{CRAFT_ICON_MISMATCHES.join("\n")}"
  end

  def test_craft_categories_resolve_to_paired_icons
    groups = YAML.safe_load(
      File.read(File.join(ROOT, "_data/crafts.yaml"), encoding: "UTF-8"),
      permitted_classes: [Date, Time],
      aliases: true
    )
    errors = groups.filter_map do |group|
      icon = group["icon"] || normalize_value("craft_icon", group["category"])
      next if CRAFT_VALUES.include?(icon)

      "#{group["category"].inspect} must resolve to a paired craft icon; got #{icon.inspect}"
    end

    assert_empty errors, "Craft icon mismatches:\n#{errors.join("\n")}"
  end

  def test_equipment_metadata_is_a_list_of_paired_icon_names
    assert_empty validate_metadata("equipment" => [])
    assert_match(/equipment must be a list/, validate_metadata("equipment" => "Shaker").first)
    assert_match(/paired icon/, validate_metadata("equipment" => ["unlisted tool"]).first)
    EQUIPMENT_VALUES.each do |value|
      assert_empty validate_metadata("equipment" => [value]), value
    end
  end

  def test_repository_front_matter_uses_supported_enum_values
    content_files = CONTENT_DIRECTORIES.flat_map do |directory|
      Dir.glob(File.join(ROOT, directory, "**", "*.{md,markdown,html}"))
    end
    refute_empty content_files, "No content files found to validate"

    errors = content_files.flat_map do |path|
      metadata = load_metadata(path)
      validate_metadata(metadata).map do |error|
        "#{path.delete_prefix("#{ROOT}/")}: #{error}"
      end
    rescue StandardError => e
      ["#{path.delete_prefix("#{ROOT}/")}: #{e.message}"]
    end

    assert_empty errors, "Invalid front matter:\n#{errors.join("\n")}"
  end

  def test_recipe_variations_require_unique_names
    assert_empty validate_metadata(
      "recipes" => [
        { "name" => "Base", "ingredients" => [{ "name" => "Rum", "parts" => 2, "volume" => 1 }] },
        { "name" => "Spiced", "ingredients" => [{ "name" => "Rum", "parts" => 2, "volume" => 1 }] }
      ]
    )

    duplicate_names = validate_metadata(
      "recipes" => [
        { "name" => "Spiced", "ingredients" => [] },
        { "name" => "Spiced", "ingredients" => [] }
      ]
    )
    assert_match(/recipe names must be unique/, duplicate_names.join)
  end

  def test_recipe_structure_requires_names_ingredients_and_base_or_first_recipe
    assert_match(/recipes must be a list/, validate_metadata("recipes" => "Base").join)
    assert_match(/recipe name is required/, validate_metadata("recipes" => [{ "ingredients" => [] }]).join)
    assert_match(/ingredients must be a list/, validate_metadata(
      "recipes" => [{ "name" => "Base", "ingredients" => "Rum" }]
    ).join)
  end

  def test_recipe_servings_must_be_a_positive_whole_number
    [1, 4].each do |servings|
      assert_empty validate_metadata("recipes" => [{ "name" => "Base", "ingredients" => [], "servings" => servings }])
    end
    [0, -1, 1.5, "2", [], 9_007_199_254_740_992].each do |servings|
      errors = validate_metadata("recipes" => [{ "name" => "Base", "ingredients" => [], "servings" => servings }])
      assert_match(/servings must be a positive whole number/, errors.join)
    end
  end

  private

  def validate_metadata(metadata)
    errors = ACCEPTED_VALUES.flat_map do |attribute, accepted_values|
      next [] unless metadata.key?(attribute)

      value = metadata[attribute]
      normalized_value = normalize_value(attribute, value)
      next [] if accepted_values.include?(normalized_value)

      if attribute == "glass"
        ["glass must slugify to a paired icon name (#{accepted_values.join(', ')}); got #{value.inspect}"]
      else
        ["#{attribute} must be one of #{accepted_values.join(', ')}; got #{value.inspect}"]
      end
    end

    errors += validate_recipes(metadata["recipes"]) if metadata.key?("recipes")

    unless metadata.key?("equipment")
      return errors
    end

    equipment = metadata["equipment"]
    return errors + ["equipment must be a list of tool names; got #{equipment.inspect}"] unless equipment.is_a?(Array)

    errors + equipment.flat_map do |name|
      slug = normalize_value("equipment", name)
      next [] if EQUIPMENT_VALUES.include?(slug)

      ["equipment item must slugify to a paired icon name (#{EQUIPMENT_VALUES.join(', ')}); got #{name.inspect}"]
    end
  end

  def validate_recipes(recipes)
    return ["recipes must be a list; got #{recipes.inspect}"] unless recipes.is_a?(Array)
    return ["recipes must contain at least one recipe"] if recipes.empty?

    names = recipes.filter_map { |recipe| recipe["name"] if recipe.is_a?(Hash) }
    if names.uniq.length != names.length
      return ["recipe names must be unique; got #{names.join(", ")}"]
    end

    recipes.flat_map do |recipe|
      unless recipe.is_a?(Hash)
        next ["recipe entry must be a mapping; got #{recipe.inspect}"]
      end

      errors = []
      name = recipe["name"]
      errors << "recipe name is required" unless name.is_a?(String) && !name.strip.empty?

      ingredients = recipe["ingredients"]
      unless ingredients.is_a?(Array)
        errors << "ingredients must be a list for #{name.inspect}; got #{ingredients.inspect}"
        next errors
      end

      ingredients.each do |ingredient|
        unless ingredient.is_a?(Hash)
          errors << "ingredient entry must be a mapping in #{name.inspect}; got #{ingredient.inspect}"
          next
        end

        ingredient_name = ingredient["name"]
        errors << "ingredient name is required in #{name.inspect}" unless ingredient_name.is_a?(String) && !ingredient_name.strip.empty?
        ["parts", "volume"].each do |attribute|
          next unless ingredient.key?(attribute)

          value = ingredient[attribute]
          unless value.is_a?(Numeric)
            errors << "#{attribute} must be numeric in #{name.inspect}; got #{value.inspect}"
          end
        end
      end

      if recipe.key?("servings")
        servings = recipe["servings"]
        unless servings.is_a?(Integer) && servings.between?(1, 9_007_199_254_740_991)
          errors << "servings must be a positive whole number up to 9007199254740991 for #{name.inspect}; got #{servings.inspect}"
        end
      end

      errors
    end
  end

  def normalize_value(attribute, value)
    return value unless value.is_a?(String)

    case attribute
    when "difficulty"
      value.strip.downcase
    when "glass", "equipment", "craft_icon"
      value.strip.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-+|-+\z/, "")
    else
      value
    end
  end

  def load_metadata(path)
    contents = File.read(path, encoding: "UTF-8")
    match = FRONT_MATTER_PATTERN.match(contents)
    return {} unless match

    metadata = YAML.safe_load(match[1], permitted_classes: [Date, Time], aliases: true)
    return {} if metadata.nil?
    raise "front matter must be a mapping" unless metadata.is_a?(Hash)

    metadata
  rescue Psych::Exception => e
    raise "invalid front matter YAML: #{e.message}"
  end
end
