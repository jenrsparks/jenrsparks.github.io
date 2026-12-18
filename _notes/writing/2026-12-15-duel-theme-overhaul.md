---
title: Dual-Themed Layout with a Cohesive Illustration System
layout: single_column
published: true
date: 2026-12-14
category: Writing
context_include: false
# color definitions for card displays below
light-colors:
  - name: Borders
    hex: var(--tg-border-light)
  - name: Teal
    hex: var(--tg-accent-teal-light)
  - name: Amber
    hex: var(--tg-accent-amber-light)
  - name: Rust
    hex: var(--tg-accent-rust-light)
  - name: Eggplant
    hex: var(--tg-accent-eggplant-light)
  - name: Background
    hex: "#f8fafc"
    rgb: RGB f8, fa, fc
  - name: Surface
    hex: "#ffffff"
  - name: Primary Text
    hex: "#0f172a"
  - name: Secondary Text
    hex: "#475569"
  - name: Muted Text
    hex: "#64748b"
dark-colors:
  - name: Borders
    hex: var(--tg-border-dark)
  - name: Teal
    hex: var(--tg-accent-teal-dark)
  - name: Amber
    hex: var(--tg-accent-amber-dark)
  - name: Rust
    hex: var(--tg-accent-rust-dark)
  - name: Eggplant
    hex: var(--tg-accent-eggplant-dark)
  - name: Background
    hex: "#0c1117"
  - name: Surface
    hex: "#111821"
  - name: Primary Text
    hex: "#f1f5f9"
  - name: Secondary Text
    hex: "#cbd5e1"
  - name: Muted Text
    hex: "#94a3b8"



---

<script type="text/javascript" src="{{ 'assets/scripts/masonry.js' | relative_url }}" defer></script>
<script type="text/javascript" src="{{ 'assets/scripts/paint-card.js' | relative_url }}" defer></script>
<script type="text/javascript" src="{{ 'assets/scripts/tabpanel.js' | relative_url }}" defer></script>

I've been staring at this site, annoyed at how plain and devoid of real colorful splash it was. With starting to find some personal fuel to work on tech outside work again, I decided to roll up my sleeves and finally get to it. As part of trying to sharpen my skills with AI (and frankly, doing more with the little downtime I have), I went ahead and employed both GitHub Copilot and Google Gemini for this one.

Gemini was where I started - in part because I've been happy with its graphics, and in part because I knew I had less licensing constraints with our Google One subscription in play. I hammered on it for a while with different nudges towards more or less color, but it swung too little to too much, eventually just sticking it in random places on the page mockup. Then it started repeating the same elements, making the page too dense or too sparse; I felt like goldilocks yelling into the void about graphic design, which felt genuinely silly but frustrating all at once. Fortunately, I at least got some good gems out of it; specifically, the color palette.

<!-- Color swatches here -->

{% capture tabs_content %}
    <div class="five-column masonry-grid">
    {% for color in page.light-colors %}
        {% include paint-card.html 
            code=color.name
            hex=color.hex
            %}
    {% endfor %}
    </div>
|||
    <div class="five-column masonry-grid">
    {% for color in page.dark-colors %}
        {% include paint-card.html 
            code=color.name
            hex=color.hex
            %}
    {% endfor %}
    </div>
{% endcapture %}
{% include tabpanel.html 
   id="palette" 
   tabs="Light Palette | Dark Palette"
%}

Eventually, I started leaning on Copilot to make me prompts to push over to 

TO DO:
- Talk about composition of site layout (totally changes the scope of the doc)
- Cohesion across visualizations - collections, photos, crafts
- Add collection images (check Drive for backed up multi-layer images)

// Generated Draft //

A digital garden holds together better when its disparate sections share a deliberate visual rhythm instead of feeling like separate sites stitched together. On *The Tension Gauge*, one page might break down a cocktail ratio and shake method while another documents a fiber-arts project, a photo series, or an engineering experiment.

To unify those surfaces without leaning on stock icons or generic clip art, I built a custom library of transparent PNG editorial illustrations designed to pair cleanly with the site's light and dark themes.

### Visual Rules & Theme Pairing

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
