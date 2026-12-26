# Context and telemetry

The page header can render a compact strip of page-specific telemetry. The strip
is optional: pages or notes without a `context_include` front-matter value do not
render one.

## Rendering flow

1. Jekyll assigns `context_include` to a page or note in `_config.yml` or in
   front matter.
2. [`page-header.html`](../page-header.html) includes that template.
3. The context template creates a telemetry strip with
   [`telemetry-strip.html`](telemetry-strip.html).
4. `telemetry-strip.html` calls [`telemetry-field.html`](telemetry-field.html)
   once for each configured field.
5. Each field reads a value from the current Liquid `page` object.

For example, cocktail notes receive their context include from `_config.yml`:

```yaml
- scope:
    path: "_notes/cocktails/**/*.md"
  values:
    layout: "page"
    permalink: "/cocktails/:slug"
    category: Cocktails
    context_include: context/cocktails.html
```

The include itself binds the current page and the cocktail field configuration:

```liquid
{% include context/telemetry-strip.html
   source=page
   fields=site.data.context.cocktails.fields
   compact=true %}
```

This is the complete path for a cocktail's difficulty:

```text
Cocktail note front matter
  -> page.difficulty
  -> cocktails.yml field with key: difficulty
  -> telemetry-field.html type: scale
  -> page-header.html
```

## Field configuration

The field definitions live in
[`_data/context/cocktails.yml`](../../_data/context/cocktails.yml).
Each field uses a common structure:

```yaml
- key: difficulty
  label: Difficulty
  type: scale
  values:
    - easy
    - intermediate
    - advanced
    - expert
```

| Property | Used by | Purpose |
| --- | --- | --- |
| `key` | All types | Reads `page[key]` from the source object. |
| `label` | All types | Label shown above the value. |
| `type` | All types | Selects the renderer. |
| `label_key` | `link`, `external-link` | Optional alternate field name for the link text; defaults to `key`. |
| `url_key` | `external-link` | Field name containing the external URL. |
| `values` | `scale` | Ordered scale values, from lowest to highest. |
| `icon_directory` | `icon`, `icon-list` | Directory containing themed images. |
| `show_value` | `icon` | When true, also displays the raw text value. |
| `value_class` | `icon` | Optional CSS class for the text-and-icon wrapper. |
| `icon_class` | `icon`, `icon-list` | Optional CSS class for each icon. |
| `list_class` | `icon-list` | Optional CSS class for the icon list; defaults to `tg-equipment-icons`. |
| `sort` | `icon-list` | Sorts values naturally before rendering. |
| `sum_key` | `sum` | Property on each array item to add together. |
| `unit` | `sum` | Optional unit appended to the calculated value. |
| `volume_units` | `sum` | Optional page-level target unit for converting component volumes. |
| `volume_conversions` | `sum` | Shared unit conversion registry passed by the cocktail context include. |

The field component emits no output when `key` is missing or empty. This means
front matter can remain sparse while the strip only shows available information.
At the strip level, no wrapper is rendered when every field is empty.

## Supported field types

### `link`

Displays an internal link to a note or page. Use quoted wiki-link syntax in
front matter to include the link in backlinks and the relationship graph:

```yaml
parent: "[[Brandy Alexander]]"
```

An optional label can be written as `"[[Brandy Alexander|Alexander]]"`.
Wiki links are recognized in any front-matter field, including nested lists and
objects. Related Pages lists notes that link to the current note. Plain title
values still render as links here, but do not create backlinks.

### `text`

Displays the front-matter value as text.

```yaml
- key: method
  label: Method
  type: text
```

```yaml
method: shaken
```

### `icon`

Displays a themed image derived from the value. The value is converted to a
slug, and `themed_image_path` looks for a matching file in `icon_directory`.
For example, `glass: coupe` looks for `coupe.png` or another supported image
type in `/assets/images/cocktails/glasses/`.

```yaml
- key: glass
  label: Glass
  type: icon
  icon_directory: /assets/images/cocktails/glasses/
  show_value: true
  value_class: tg-glass-value
```

Icon rendering supplies separate light and dark files. A `*-dark` file is used
as the dark-theme variant; the filter falls back to the opposite variant when
the matching themed file is absent.

### `icon-list`

Renders an array as a list of themed icons.

```yaml
- key: equipment
  label: Equipment
  type: icon-list
  icon_directory: /assets/images/cocktails/equipment/
  icon_class: tg-equipment-icon
  list_class: tg-equipment-icons
  sort: true
```

```yaml
equipment:
  - shaker
  - strainer
```

### `scale`

Maps a case-insensitive value to an ordered meter. The value must match an entry
in `values`.

```yaml
- key: difficulty
  label: Difficulty
  type: scale
  values:
    - easy
    - intermediate
    - advanced
    - expert
```

```yaml
difficulty: intermediate
```

A valid value is shown as a capitalized label and a four-step (or
`values.size`-step) meter. An unknown value renders an explicit warning listing
the accepted values.

### `ratio`

Renders a proportional bar from a list of components. Each component supplies a
name and a volume. Volumes are converted to the passed target unit and reduced
to the smallest whole-number ratio. Existing `parts` values are used as a
fallback for components without volumes.

```yaml
- key: ingredients
  label: Ratio
  type: ratio
```

```yaml
ingredients:
  - name: White rum
    volume: 2
    parts: 8
  - name: Lime juice
    volume: 1
    parts: 4
  - name: Simple syrup
    volume: 0.75
    parts: 3
```

The resulting bar is an 8:4:3 ratio. Component names and calculated parts are
also exposed through the bar's accessible description and individual segment
titles.

Note that specifying `parts` is optional; volumes alone are enough for the ratio.

### `sum`

Adds a numeric property across an array of components. Missing component values
are ignored, and no output is rendered when no values are found.

```yaml
- key: ingredients
  label: Volume
  type: sum
  sum_key: volume
  unit: oz
```

```yaml
ingredients:
  - name: White rum
    volume: 2
    parts: 8
    unit: oz
  - name: Lime juice
    volume: 1
    parts: 4
    unit: oz
  - name: Simple syrup
    volume: 0.75
    parts: 3
    unit: oz
```

For mixed-unit sums, set `volume_units` on the page and pass
`volume_conversions` through the context include. Each component's `unit`
overrides the target unit for conversion; omitted units use `volume_units`.

This example calculates `2 + 1 + 0.75` and displays `3¾ oz`. Do not add a
separate front-matter `volume` field for contexts using this renderer.

Calculated sums are formatted without unnecessary trailing decimals. Whole
numbers display as whole numbers (`8` instead of `8.0`), and eighth-based
fractions use Unicode fraction glyphs:

| Calculated value | Display |
| --- | --- |
| `8.0` | `8` |
| `0.5` | `½` |
| `0.75` | `¾` |
| `1.125` | `1⅛` |

## Adding telemetry to another context

To add telemetry to a new page type:

1. Create a context include in `_includes/context/`, for example
   `_includes/context/recipes.html`.
2. Add field configuration in `_data/context/`, for example
   `_data/context/recipes.yml`.
3. In the include, pass `page` and the field array to `telemetry-strip.html`:

```liquid
{% include context/telemetry-strip.html
   source=page
   fields=site.data.context.recipes.fields
   compact=true %}
```

4. Assign `context_include: context/recipes.html` in `_config.yml` for the
   relevant page or notes scope, or put it in a page's front matter.
5. Add matching keys to the page or note front matter.
6. Add any icon assets and matching slugs for `icon` and `icon-list` fields.
7. Run `npm test` to validate enumerated front matter and text-to-icon pairs.

For example, a generic call can pass a different source object or omit
`compact`:

```liquid
{% include context/telemetry-strip.html
   source=page
   fields=site.data.context.recipes.fields %}
```
