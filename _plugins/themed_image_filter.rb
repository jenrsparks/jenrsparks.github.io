module ThemedImageFilter
  SUPPORTED_EXTENSIONS = %w[.webp .jpg .jpeg .png .svg].freeze

  def themed_image_path(identifier, directory, theme = "light")
    unless %w[light dark].include?(theme)
      raise ArgumentError, "theme must be \"light\" or \"dark\"; got #{theme.inspect}"
    end

    slug = Jekyll::Utils.slugify(identifier_for_image(identifier).to_s)
    return "" if slug.empty?

    directory = "/#{directory.to_s.strip.sub(%r{\A/+}, "").sub(%r{/+\z}, "")}/"
    site = @context.registers[:site]
    requested_stem = theme == "dark" ? "#{slug}-dark" : slug
    fallback_stem = theme == "dark" ? slug : "#{slug}-dark"

    match = find_image(site, directory, requested_stem) ||
      find_image(site, directory, fallback_stem)

    match ? relative_asset_path(match) : ""
  end

  private

  def identifier_for_image(identifier)
    return identifier if identifier.nil? || identifier.is_a?(String) || identifier.is_a?(Symbol)

    identifier["id"] || identifier[:id]
  end

  def relative_asset_path(file)
    file.respond_to?(:relative_path) ? file.relative_path : file.path
  end

  def find_image(site, directory, filename_stem)
    site.static_files
      .filter do |file|
        asset_path = relative_asset_path(file)

        asset_path.start_with?(directory) &&
          File.dirname(asset_path) == directory.delete_suffix("/") &&
          File.basename(asset_path, ".*") == filename_stem &&
          SUPPORTED_EXTENSIONS.include?(file.extname.downcase)
      end
      .min_by { |file| SUPPORTED_EXTENSIONS.index(file.extname.downcase) }
  end
end

Liquid::Template.register_filter(ThemedImageFilter)
