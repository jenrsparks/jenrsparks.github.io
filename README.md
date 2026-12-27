# Jen Sparks //

This is my own version of a digital garden, forked from the [digital-garden-jekyll-template](https://github.com/maximevaillancourt/digital-garden-jekyll-template). Really, it's more a projects and landing space, but I enjoy some of the quality of life factors found within the digital garden paradigm, so it was a good a starting point as any.

**Original tutorial:** [Setting up your own digital garden with Jekyll](https://maximevaillancourt.com/blog/setting-up-your-own-digital-garden-with-jekyll)

## Features

- Original:
  - Based on Jekyll, a static website generator
  - Supports Roam-style double bracket link syntax to other notes
  - Creates backlinks to other notes automatically
  - Includes graph visualization of the notes and their links
  - Features a simple and responsive design
  - Supports Markdown or HTML notes
- New & Improved:
  - Graph visualization can be filtered to specific categories with color-coding for `placeholder` pages (grayed out)
  - Improved colors
  - Lightbox support has been added
  - GitHub Actions use Node.js 24-compatible releases

## Local development

Open the repository in its devcontainer. It installs the Ruby and Node versions used by CI, then runs `bundle install` and `npm ci`.

Note URLs use their folder and slug (for example, `/writing/dual-theme`). Add a
matching permalink default in `_config.yml` when introducing a new notes folder.
Restart Jekyll after changing `_config.yml`.

To run the build locally:

```sh
bundle exec jekyll serve --host 0.0.0.0 --port 4000
```

To validate enumerated front matter values and text-to-icon pairs:

```sh
npm test
```

To validate the production Jekyll build locally:

```sh
JEKYLL_ENV=production bundle exec jekyll build --baseurl ""
```

GitHub Actions supplies the Pages base path during deployment; the local command uses an empty base URL.

## Cocktail ingredients

Ingredients marked `additive: true` appear in the ingredient list but are
excluded from the ratio, parts, and total volume. Their parts display as `-`,
even if a `parts` value is present. For example:

```yaml
- name: Angostura bitters
  volume: 1
  unit: dash
  additive: true
- name: Salt
  unit: salt rim
  additive: true
```

An ingredient's `unit` overrides the recipe's `volume_units` when a volume is
present. Use `unit: ""` to display no unit; with a volume, an omitted or null
unit falls back to the recipe's unit. Without a volume, a specified unit is
displayed on its own. Units are shown as written; use `additive: true` for
amounts that should not be included in the recipe's total volume. The existing
recipe-level `garnish` field remains separate.

When an ingredient has a supported volume unit, its amount is converted to
`volume_units` before the total is calculated. Supported units include teaspoons,
tablespoons, fluid ounces, cups, milliliters, and liters. Unknown units preserve
their numeric amount rather than pretending they have a known conversion.

Part counts and ratio segments are derived from the converted volumes and
reduced to the smallest whole-number ratio. Recipes do not need to keep manual
`parts` values in sync with their volumes; very large part counts are supported.

Set a recipe's `servings` to the positive whole number of servings represented
by its written ingredient amounts. It defaults to `1` when omitted. The serving
control starts at the base recipe's value and scales all recipe variations to
the selected count; each variation uses its own `servings` value as its baseline.
Numeric additives scale too, but remain excluded from totals and ratios.

## License

Source code is available under the [MIT license](LICENSE.md). Please respect it.
