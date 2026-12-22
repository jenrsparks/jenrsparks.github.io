require "minitest/autorun"
require "jekyll"
require "fileutils"
require "open3"
require "tmpdir"
require_relative "../_plugins/themed_image_filter"

class ThemedImageFilterTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  StaticFile = Struct.new(:path, :extname)

  def setup
    @site = Struct.new(:static_files).new([
      StaticFile.new("/assets/images/category-previews/crafts.jpeg", ".jpeg"),
      StaticFile.new("/assets/images/category-previews/crafts-dark.png", ".png"),
      StaticFile.new("/assets/images/category-previews/light-only.jpeg", ".jpeg"),
      StaticFile.new("/assets/images/category-previews/dark-only-dark.png", ".png"),
      StaticFile.new("/assets/images/category-previews/crafts-hobbies.jpeg", ".jpeg"),
      StaticFile.new("/assets/images/category-previews/crafts-hobbies-dark.png", ".png"),
      StaticFile.new("/assets/images/category-previews/multi.png", ".png"),
      StaticFile.new("/assets/images/category-previews/multi.webp", ".webp"),
      StaticFile.new("/assets/images/crafts/icons/crochet-hook.png", ".png"),
      StaticFile.new("/assets/images/crafts/icons/crochet-hook-dark.png", ".png"),
      StaticFile.new("/assets/images/other/crafts.webp", ".webp")
    ])
    @filter = Object.new.extend(ThemedImageFilter)
    context = Struct.new(:registers).new({ site: @site })
    @filter.instance_variable_set(:@context, context)
  end

  def test_finds_light_and_dark_paths_from_an_identifier
    assert_equal(
      "/assets/images/category-previews/crafts-hobbies.jpeg",
      @filter.themed_image_path("Crafts & Hobbies", "assets/images/category-previews", "light")
    )
    assert_equal(
      "/assets/images/category-previews/crafts-hobbies-dark.png",
      @filter.themed_image_path("Crafts & Hobbies", "assets/images/category-previews", "dark")
    )
  end

  def test_finds_a_path_from_a_raw_identifier
    assert_equal(
      "/assets/images/crafts/icons/crochet-hook-dark.png",
      @filter.themed_image_path("Crochet Hook", "/assets/images/crafts/icons/", "dark")
    )
  end

  def test_only_matches_files_in_the_exact_directory
    assert_equal(
      "/assets/images/category-previews/crafts.jpeg",
      @filter.themed_image_path("crafts", "/assets/images/category-previews/", "light")
    )
  end

  def test_prefers_supported_extensions_in_priority_order
    assert_equal(
      "/assets/images/category-previews/multi.webp",
      @filter.themed_image_path("multi", "/assets/images/category-previews/", "light")
    )
  end

  def test_falls_back_to_light_when_dark_is_missing
    assert_equal(
      "/assets/images/category-previews/light-only.jpeg",
      @filter.themed_image_path("light-only", "/assets/images/category-previews/", "dark")
    )
  end

  def test_falls_back_to_dark_when_light_is_missing
    assert_equal(
      "/assets/images/category-previews/dark-only-dark.png",
      @filter.themed_image_path("dark-only", "/assets/images/category-previews/", "light")
    )
  end

  def test_returns_empty_when_no_image_matches
    assert_empty @filter.themed_image_path("missing", "/assets/images/category-previews/", "light")
  end

  def test_rejects_unknown_themes
    error = assert_raises(ArgumentError) do
      @filter.themed_image_path("crafts", "/assets/images/category-previews/", "sepia")
    end

    assert_match(/light.*dark/, error.message)
  end

  def test_full_build_renders_image_paths
    destination = File.join(Dir.tmpdir, "themed-image-filter-site")
    FileUtils.rm_rf(destination)
    output, status = Open3.capture2e(
      "bundle", "exec", "jekyll", "build",
      "--source", ROOT,
      "--destination", destination,
      "--quiet",
      chdir: ROOT
    )
    assert status.success?, output

    home = File.read(File.join(destination, "index.html"))
    daiquiri = File.read(File.join(destination, "cocktails/daiquiri.html"))

    assert_includes home, 'src="/assets/images/category-previews/cocktails-dark.jpeg"'
    assert_includes daiquiri, 'src="/assets/images/cocktails/glasses/coupe-dark.png"'
  ensure
    FileUtils.rm_rf(destination) if destination
  end
end
