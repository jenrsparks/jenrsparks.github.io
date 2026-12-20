---
title: Dual-Themed Layout with a Cohesive Illustration System
published: true
date: 2026-12-14
category: Writing
layout: single_column
context_include: false
toc: true
skip_graph: true
# color definitions for card displays below
colors:
  - name: Teal
    light-hex: var(--tg-accent-teal-light)
    dark-hex: var(--tg-accent-teal-dark)
  - name: Amber
    light-hex: var(--tg-accent-amber-light)
    dark-hex: var(--tg-accent-amber-dark)
  - name: Rust
    light-hex: var(--tg-accent-rust-light)
    dark-hex: var(--tg-accent-rust-dark)
  - name: Eggplant
    light-hex: var(--tg-accent-eggplant-light)
    dark-hex: var(--tg-accent-eggplant-dark)
  - name: Surface
    light-hex: var(--tg-bg-surface-light)
    dark-hex: var(--tg-bg-surface-dark)
  - name: Background / Canvas
    light-hex: var(--tg-bg-canvas-light)
    dark-hex: var(--tg-canvas-dark)
  - name: Borders
    light-hex: var(--tg-border-light)
    dark-hex: var(--tg-border-dark)
  - name: Muted Text
    light-hex: var(--tg-text-muted-light)
    dark-hex: var(--tg-text-muted-dark)
  - name: Secondary Text
    light-hex: var(--tg-text-secondary-light)
    dark-hex: var(--tg-text-secondary-dark)
  - name: Primary Text
    light-hex: var(--tg-text-primary-light)
    dark-hex: var(--tg-text-primary-dark)

---

<script type="text/javascript" src="{{ 'assets/scripts/masonry.js' | relative_url }}" defer></script>
<script type="text/javascript" src="{{ 'assets/scripts/paint-card.js' | relative_url }}" defer></script>
<script type="text/javascript" src="{{ 'assets/scripts/tabpanel.js' | relative_url }}" defer></script>

For quite some time, I've been staring at this site, annoyed at how plain and flat it felt. Now that I've begun to find the energy to play with tech outside of my job once more, I decided to roll up my sleeves and finally get to it. As part of trying to sharpen my skills with AI (and frankly, doing more with the little coding time I have), I went ahead and employed both GitHub Copilot and Google Gemini for this one.

I'm pleased with how it came out: strong, bold colors across both warm and cool ranges; a clear title & navigation bar with an improved interactive gauge icon; a well-structured two column layout that still looks cohesive when I switch to single column layouts for specialized pages; iconography and illustration that stays consistent and scales well. I've even started building custom UI elements like tab sections & cards with consistent design elements.

### Theme Colors

I started with Gemini for the layout — in part because I've been happy with its graphics, and in part because our Google One subscription gave me fewer licensing constraints. Try as I might, though, I couldn't get one I was happy with, and the use of color was too stark, then too loud, and eventually became randomly applied on elements like bullets or words. It _did_ have some strong color suggestions, though, which eventually became the basis for my final palette.

The colors themselves have gone through several iterations since. The eggplant, for instance, was a late addition that appears seldom and hasn't made it into the illustrations. (More on those later.) The full color palette can be found below, or on a <a href="https://www.colourlovers.com/palette/4991217/jenrsparksgithubio" target="_new">colourlovers.com palette</a>.

<!-- Build each section of color cards-->
{% capture tabs_content %}
    <div class="five-column masonry-grid">
    {% for color in page.colors %}
        {% include paint-card.html 
            code=color.name
            hex=color.light-hex
            %}
    {% endfor %}
    </div>
|||
    <div class="five-column masonry-grid">
    {% for color in page.colors %}
        {% include paint-card.html 
            code=color.name
            hex=color.dark-hex
            %}
    {% endfor %}
    </div>
{% endcapture %}
<!-- Render captured per-tab content -->
{% include tabpanel.html 
   id="palette" 
   tabs="Light Palette | Dark Palette"
%}

### Layouts

After a few sessions with Gemini that all fell flat on the layout, GitHub Copilot gave me a couple options I managed to coax into a final version I was satisfied with.

There were a few important requirements:
- I didn't want to lose the ability to show contextual additions on a sidebar
- I didn't want a sidebar to make the main content feel too compressed
- I wanted to avoid big empty space where possible
- I wanted to have some fun, contextual highlights in the page header that added interest and helped provide at-a-glance information about the page.

<!-- Build each section of color cards-->
{% capture layout_content %}
  <img src="assets/images/writing/layout-2-column-light.svg" />
|||
  <img src="assets/images/writing/layout-2-column-dark.svg" />
|||
  <img src="assets/images/writing/layout-1-column-light.svg" />
|||
  <img src="assets/images/writing/layout-1-column-dark.svg" />
{% endcapture %}
<!-- Render captured per-tab content -->
{% include tabpanel.html 
   id="layouts" 
   tabs="2-Column, Light | 2-Column, Dark | 1-Column, Light | 1-Column, Dark"
   content=layout_content
%}

The layouts use CSS Grid's [`fr` unit](https://css-tricks.com/introduction-fr-css-unit/) to divide available space into flexible proportions. The two-column workspace uses a roughly 62% / 38% split, left and right respectively, while allowing either column to shrink to zero rather than overflow as the resolution drops. A `20px` grid gap provides a consistent gutter between the two columns, and at wider resolutions, the centered `1180px` maximum-width container also creates gutters to the sides of the layout, keeping the panels connected without stretching them across the entire viewport.

The single-column layout uses an ordinary full-width block instead of splitting the content while still keeping the same maximum width and extending sides when expanded further. This layout is mostly reserved for larger blocks of content, specialized pages, or cases where there's not enough contextual additions to justify the sidebar.

### Visual Rules & Illustrations

Because the content is so thematically different from section to section, I wanted to introduce a cohesive visual language that also communicated information in interesting way. Using copilot to build some consistent prompts, I came up with the following guidelines as a starting point:

- Matching across themes as much as possible while keeping the color variants
- Bold lines
- Minimal detail
- Cell shading
- Icons would have:
  - Transparent backgrounds
  - No drop shadows

It started with illustrations for each section of the site across crafts, programming, cocktails, writing, and so on. To get more of that color in, I really wanted to bring in more color with these, as well as fitting in naturally with the light and dark themes. 

<div class="tg-panel">
  <div class="six-column masonry-grid">
    {% assign themes = "light,dark" | split: "," %}
    <!-- Show all light images, then all dark images -->
    {% for theme in themes %}
    {% assign pages = site.pages | uniq | sort: "nav_order" %}
    {% for i in pages %}
    {% if i.navigation_include == true %}
    {% assign preview_image = i.id | themed_image_path: "/assets/images/category-previews/", theme %}
    <!-- Light image first -->
    <div class="masonry-item">
        {% if preview_image != "" %}
        <div class="custom-card__media">
          <img class="category-preview--light" src="{{ preview_image | relative_url }}" alt="" loading="lazy"
            decoding="async" />
          <img class="category-preview--dark" src="{{ preview_image | relative_url }}" alt="" loading="lazy"
            decoding="async" />
        </div>
        {% endif %}
    </div>
    {% endif %}
    {% endfor %}
    {% endfor %}
  </div>
</div>

Within the cocktails section and the crafts section, I created a set of icons to represent equipment in both spaces. 

---

// Generated Draft //

To unify those surfaces without leaning on stock icons or generic clip art, I built a custom library of transparent PNG editorial illustrations designed to pair cleanly with the site's light and dark themes.

Every asset follows a strict set of constraints so illustrations feel intentional whether they anchor a homepage card or sit inline inside a dense metadata strip:

* **Bold Linework & Minimal Detail:** Confident dark outlines paired with clean geometric shapes and restrained shading, keeping silhouettes readable at small sizes and inline scales.


* **Flat Presentation & Alpha Transparency:** No drop shadows and transparent PNG exports so artwork sits cleanly on cards and page surfaces without visual clutter.


* **Matched Light & Dark Variants:** Each illustration is authored in paired light and dark palettes with matching geometry and proportions so theme switches stay crisp and consistent across surfaces.

### Where the Artwork Lives on the Site

* **Homepage Collections Grid:** Square spot illustrations inside the **Collections** panel—such as the coupe glass with a citrus garnish for *Cocktails*, the wooden bowl with yarn and a crochet hook for *Crafts & Hobbies*, the camera and lens for *Photography*, and the laptop showing code blocks for *Programming*—paired with clean uppercase collection labels.

* **Cocktail Pages & Index:** Compact glass and bar-tool illustrations scaled to fit alongside structured specs—like the coupe and barware icons in the **Equipment** summary bar on `/daiquiri`—so visual cues reinforce the recipe details without overpowering them.

* **Crafts & Hobbies (`/crafts`):** Project cards showcase real photography of finished pieces (such as *Harvest Hands*, *Spiderweb*, *Kuzko's Poison*, *Fox in Leaves*, *Celeste Sunset*, and *Raccoons*), while small craft-type icons sit right beside project titles and dedicated tool/concept sets support craft categorizations across the section.

### Production Workflow

Authoring related items in structured sets and splitting them into individual transparent PNGs kept stroke weights, proportions, and color balance aligned across each collection. It also made it straightforward to maintain matched light and dark versions with consistent framing as the site's layout and components evolved.

---

_Credit to:_
- _`https://drinksworld.com/types-of-cocktail-glasses/` for their inventory & profiles of glasses_
- _github copilot + gemini as sources_
- _who else?_

### Prompts

#### For Collections

> Create a matched pair of 1:1 square (1000 x 1000 px) editorial illustrations for the programming collection of a personal digital garden website. Use the attached category illustrations as style references.
> 
> First establish one clean, centered composition for this subject, then create two versions by adapting its colors for light and dark themes. Output two separate images, not a split image or contact sheet. Preserve exactly the same objects, positions, proportions, scale, crop, linework, and details in both versions. Do not add, remove, rotate, or rearrange anything between them.
> 
> LIGHT version:
> - Flat, cool off-white background: #F1F5F9
> - Dark ink outlines: #0F172A
> - Teal #0E7490, amber #D97706, and rust #C2410C accents
> 
> DARK version:
> - Flat, deep slate background: #111821, matching the site’s dark surfaces
> - Dark ink outlines: #0F172A
> - Brighter teal #22D3EE, amber #F59E0B, and rust #EA580C accents
> 
> Keep the same confident outlines, simple geometric forms, and restrained shading in both. Make the subject large and immediately recognizable at thumbnail size, with a little breathing room near the edges. No words, letters, numbers, logos, watermarks, or photorealistic effects.

> Photography: Show a simple, recognizable camera body as the main subject, with a separate interchangeable lens placed beside it. Make both objects distinct and clearly readable at small thumbnail size. Use a subtle aperture shape in the lens glass as a visual detail, without adding a photographed scene inside it.
> 
> ...
> 
> rotate the camera to show a 30 degree rotation. place the lens on a plane further back from the camera to create more dimension
> 
> ...
> 
> rotate the camera in the opposite direction, pointed to the left, and move the lens backwards and somewhat behind the camera
> 
> ...
> 
> move the lens to the right side, still in the same depth.

> Observability: A dense field of raw telemetry (thousands of tiny ticks and log lines) with a clean, bright waveform line emerging; no devices; no words or recognizable icons.

> Programming: streamlined laptop at a 30 degree rotation towards the left (similar to the photography illustration); Abstract code-like blocks displayed on the screen; no external peripherals.

> Craft & Hobbies: Show a tidy maker’s work surface with two clearly separate groups of objects. In the foreground, make a skein of yarn, a crochet hook, and a small, neat crocheted swatch the main focus. In the background or to one side, include a simplified desktop 3D printer making one small geometric object. Keep the printer and fiber-craft items distinct and recognizable, with clear space between them.
> 
> ...
> 
> how about we focus on just crochet - change to a yarn bowl (see attached reference image) with a yarn ball inside of it and the crochet hook sticking out.

> Cocktails: Make the coupe glass large and easy to recognize, filling about 70% of the image with little excess empty space. Use rich golden amber for the cocktail and vivid lemon-yellow with a small rust-orange accent for the garnish. Add only a subtle teal detail in the glass reflection or base to connect it to the palette. Keep the drink transparent enough to read as a cocktail, but avoid washed-out pastel colors.

> Writing: A short squat glass ink bottle with a heavy faceted base, filled two-thirds with amber ink; the ink surface catches a thin white specular highlight and a faint horizon line, the way liquid reads in flat vector. A slate-grey screw cap sits slightly askew on the rim. One nibbed dip pen rests against the bottle at a slight isometric angle, its metal nib glossy slate and chrome, a single amber bead of ink gathering at the tip and about to fall. Two or three small amber droplets on the surface below. Soft round drop shadow directly beneath, generous negative space, centered square composition, palette limited to amber, cream, burnt orange, teal, slate navy, small white specular highlights. 

#### For icons:

> Create a matched pair of editorial illustrations for the [category] collection.
> 
> First establish one clean composition for this subject, then create two versions by adapting its colors for light and dark themes. Both should be created on a transparent background in PNG format. Output two separate images, not a split image or contact sheet. Preserve exactly the same objects, positions, proportions, scale, crop, linework, and details in both versions. Do not add, remove, rotate, or rearrange anything between them.
> 
> LIGHT version:
> - expect them to be presented against a flat, cool off-white background: #F1F5F9
> - Dark ink outlines: #0F172A
> - Teal #0E7490, amber #D97706, and rust #C2410C accents
> 
> DARK version:
> - expect them to be presented against a flat, deep slate background: #111821, matching the site’s dark surfaces
> - Dark ink outlines: #0F172A
> - Brighter teal #22D3EE, amber #F59E0B, and rust #EA580C accents
> 
> Keep the same confident outlines, simple geometric forms, and restrained shading in both. Make the subject large and immediately recognizable at thumbnail size, with a little breathing room near the edges. Each individual illustration should be exactly 500px tall. No words, letters, numbers, logos, watermarks, or photorealistic effects. Exclude drop shadows.
> 
> Craft & Hobby types: This should be a collection representative of the concepts of the crafts themselves, minimizing detail with the expectation to render clearly even when displayed at a small size.
