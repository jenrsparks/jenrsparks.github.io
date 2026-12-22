---
title: Dual-Themed Layout with a Cohesive Illustration Collection
published: true
date: 2026-12-2
category: Writing
kind: Project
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

For quite some time, I've been staring at this site, annoyed at how plain and flat it felt. Now that I've begun to find the energy to play with tech outside of my job once more, I decided to roll up my sleeves and finally get to it. As part of trying to sharpen my skills with AI (and frankly, doing more with the little coding time I have), I employed both GitHub Copilot and Google Gemini for this one.

I'm pleased with how it came out: strong, bold colors across both warm and cool ranges; a clear title & navigation bar with an improved interactive gauge icon; a well-structured two column layout that still looks cohesive when I switch to single column layouts for specialized pages; iconography and illustration that stays consistent and scales well. I've even started building custom UI elements like tab sections & cards with consistent design elements.

## Theme Colors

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

## Layouts

After a few sessions with Gemini that all fell flat on the layout, GitHub Copilot gave me a couple options I managed to coax into a final version I was satisfied with.

There were a few important requirements:
- I didn't want to lose the ability to show contextual additions on a sidebar
- I didn't want a sidebar to make the main content feel too compressed
- I wanted to avoid big empty space where possible
- I wanted to have some fun, contextual highlights in the page header that added interest and helped provide at-a-glance information about the page.

<!-- Build each section of color cards-->
{% capture layout_content %}
  <img src="{% link assets/images/writing/layout-2-column-light.svg %}" />
|||
  <img src="{% link assets/images/writing/layout-2-column-dark.svg %}" />
|||
  <img src="{% link assets/images/writing/layout-1-column-light.svg %}" />
|||
  <img src="{% link assets/images/writing/layout-1-column-dark.svg %}" />
{% endcapture %}
<!-- Render captured per-tab content -->
{% include tabpanel.html 
   id="layouts" 
   tabs="2-Column, Light | 2-Column, Dark | 1-Column, Light | 1-Column, Dark"
   content=layout_content
%}

The layouts use CSS Grid's [`fr` unit](https://css-tricks.com/introduction-fr-css-unit/) to divide available space into flexible proportions. The two-column workspace uses a roughly 62% / 38% split, left and right respectively, while allowing either column to shrink to zero rather than overflow as the resolution drops. A `20px` grid gap provides a consistent gutter between the two columns, and at wider resolutions, the centered `1180px` maximum-width container also creates gutters to the sides of the layout, keeping the panels connected without stretching them across the entire viewport.

The single-column layout uses an ordinary full-width block instead of splitting the content while still keeping the same maximum width and extending sides when expanded further. This layout is mostly reserved for larger blocks of content, specialized pages, or cases where there's not enough contextual additions to justify the sidebar.

## Visual Rules & Illustrations

Because the content is so thematically different from section to section, I wanted to introduce a cohesive visual language that also communicated information in interesting way. Using copilot to build some consistent prompts, I came up with the following guidelines as a starting point:

- Matching across themes as much as possible while keeping the color variants
- Bold lines
- Minimal detail
- Cell shading
- Icons would have:
  - Transparent backgrounds
  - No drop shadows

It started with illustrations for each section of the site across crafts, programming, cocktails, writing, and so on. To get more of that color in, I really wanted to bring in more color with these, as well as fitting in naturally with the light and dark themes. 

{% capture collections_content %}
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
|||
Each collection illustration began with the same base prompt, which kept things cohesive from one to the next:

<details markdown="1">
  <summary><i>Base prompt:</i></summary>
  > Create a matched pair of 1:1 square (1000 x 1000 px) editorial illustrations for the \[category\] collection of a personal digital garden website. Use the attached category illustrations as style references.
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
  </details>

  Then, each collection got its own prompt, some with help from Copilot and others, after a few attempts with the generated description, were wholly mine.

  <details markdown="1">
  <summary>Cocktails</summary>
  > Make a large, easy to recognize coupe glass, filling about 70% of the image with little excess empty space. Use rich golden amber for the cocktail and vivid lemon-yellow with a small rust-orange accent for the garnish. Add only a subtle teal detail in the glass reflection or base to connect it to the palette. Keep the drink transparent enough to read as a cocktail, but avoid washed-out pastel colors.
  </details>

  <details markdown="1">
  <summary>Craft & Hobbies</summary>
  > Show a yarn bowl (see attached reference image) with a yarn ball inside of it and the crochet hook sticking out. No in-progress project should be shown.
  </details>

  <details markdown="1">
  <summary>Photography</summary>
  > Show a simple, recognizable camera body as the main subject, with a separate interchangeable lens placed beside it. Make both objects distinct and clearly readable at small thumbnail size. Use a subtle aperture shape in the lens glass as a visual detail, without adding a photographed scene inside it. Rotate the camera to show a 30 degree rotation, pointed to the left, with the lens on backwards and somewhat behind the camera.
  </details>

  <details markdown="1">
  <summary>Observability</summary>
  > A dense field of raw telemetry (thousands of tiny ticks and log lines) with a clean, bright waveform line emerging; no devices; no words or recognizable icons.
  </details>

  <details markdown="1">
  <summary>Programming</summary>
  > A streamlined laptop at a 30 degree rotation towards the left (similar to the photography illustration); Abstract code-like blocks displayed on the screen; no external peripherals.
  </details>

  <details markdown="1">
  <summary>Writing</summary>
  > A short squat glass ink bottle with a heavy faceted base, filled two-thirds with amber ink; the ink surface catches a thin white specular highlight and a faint horizon line, the way liquid reads in flat vector. A slate-grey screw cap sits slightly askew on the rim. One nibbed dip pen rests against the bottle at a slight isometric angle, its metal nib glossy slate and chrome, a single amber bead of ink gathering at the tip and about to fall. Two or three small amber droplets on the surface below. Soft round drop shadow directly beneath, generous negative space, centered square composition, palette limited to amber, cream, burnt orange, teal, slate navy, small white specular highlights. 
  </details>
{% endcapture %}
<!-- Render captured per-tab content -->
{% include tabpanel.html 
   id="collections" 
   tabs="Imagery | Prompts"
   content=collections_content
%}

Within the cocktails section and the crafts section, I created a set of icons to represent equipment in both spaces:

<!-- Build each section of color cards-->
{% capture icon_content %}
  <div><img src="{% link assets/images/writing/cocktail-glassware-icons.png %}" /></div>
  <div><sub><i>A big shout-out to <a href="https://drinksworld.com/types-of-cocktail-glasses/">drinksworld.com</a> for their incredible inventory & profiles of glassware, as well as inspiring the imagery used here.</i></sub></div>
|||
  <img src="{% link assets/images/writing/cocktail-equipment-icons.png %}" />
|||
  <img src="{% link assets/images/writing/crafts-and-hobbies-icons.png %}" />
{% endcapture %}
<!-- Render captured per-tab content -->
{% include tabpanel.html 
   id="icons" 
   tabs="Glassware | Cocktail Equipment | Crafts & Hobbies"
   content=icon_content
%}

## UX Elements

While writing this article, I found myself in need of a few things, which ultimately resulted in several reusable components. I can now create tab panels (as above), paint chip cards (as above), dynamic context headers for the kind of section we're in, and even a reusable 'retrieve image' methods by name that don't need a file extension (for page-to-image associations).

It's gotten my gears turning, too. Next on my list is a context bar in the header for the writing pages. I'm also hoping to convert the cocktails pages to have a data-driven content view per page. This will be leveraging the same page metadata used on the context header, letting me focus on getting the right details documented and not worrying about the formatting.

## Wrap-Up

This was a wildly enjoyable exercise, and it's gotten me excited for writing content and enhancing the site again. It never ceases to amaze me how a little bit of visual interest motivates me to do the things that I already want to do, but somehow never find the energy for.

I'm looking forward to getting more content out here soon. There are plenty of topics bouncing around in my head, and with each little feature I add, I find it more satisfying to engage with content creation, enabling me to get it down in writing.
