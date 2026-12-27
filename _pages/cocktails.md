---
title: Cocktails
id: Cocktails
permalink: /cocktails
category: Cocktails
layout: page
toc: true
navigation_include: true
context_include: context/cocktails.html
subtitle: A collection of recipes and their connections to each other
---

[Death & Co: Modern Classic Cocktails](https://app.thestorygraph.com/books/cc495afc-eaa6-46f4-a182-24551b3434e4) was my first cocktail book, and I've poured over it a dozen times to try to internalize the core concepts. Where I struggled, though, was that it felt as if I needed the right brand of a given liquor, which meant getting 20-30 different bottles to be able to make the drinks I was after. Instead, I wanted to be able to take what was in my cabinet, riff something together, and understand what I was doing.

The book [Cocktail Codex: Fundamentals, Formulas, Evolutions](https://app.thestorygraph.com/books/4d477c60-4b1a-442d-9f9d-70c6f7cd0c47) by the same authors took me across the line and helped me begin my journey towards exactly that. It's arguably my favorite cocktail book, to the extent that I've gifted copies of it to fellow cocktail enthusiasts.

Leaning on the [Cocktail Codex](https://app.thestorygraph.com/books/4d477c60-4b1a-442d-9f9d-70c6f7cd0c47) model of categorization, I've created an inventory starting with the core templates. Branching off from these are variants, all of which are connected in the Relationship Visualization section in the sidebar. As this inventory expands, I may have some without relationships, though they can still be found in the full index of recipes below.

## Core Templates

{% capture core_template_contents %}

### [[Daiquiri|The Daiquiri]]

- **Defining characteristics:** Sweetener \| Lime Juice \| Rum
- **Tasting notes:** Sharp, bright, slightly viscous mouthfeel

The traditional daiquiri and most of its decendents are classics I fall back to when I can't decide or just want a bright pickup for my evening.

|||

### [[Flip|The Flip]]

- **Defining characteristics:** Spice \| Egg \| Sherry
- **Tasting notes:** Rich, creamy / velvety, sweet, with a dense frothy head

As someone who can't have egg, I miss out on a lot of the mouthfeel on this one, except for the one whiskey sour I got in Dublin where the bartender just _made it happen_ by, and I quote, "shaking the fuck out of it."

|||

### [[Gin Martini|The Gin Martini]]

- **Defining characteristics:** Vermouth \| Bitter \| Gin
- **Tasting notes:** Bitter, smooth, slick/oily mouthfeel, herbal

I must confess, I don't have much love of gin, so the traditional martini gets away from me knowledge-wise. That said, the category itself is full of some of my favorites, so it's nothing to skip over, for sure.

|||

### [[Old Fashioned|The Old Fashioned]]

- **Defining characteristics:** Sweetener \| Bitters \| Bourbon
- **Tasting notes:** Sweet, spirit-forward, carmel-like stickiness

The old fashioned family gives you boozy, wintery flavor profiles with thick mouthfeel, warming your chest and your hands at the same time.

|||

### [[Sidecar|The Sidecar]]

- Defining characteristics: Sweetener \| Lemon Juice \| Curaçao \| Cognac
- **Tasting notes:** Tart / sour, dry, oaky, citrus

The sidecar opens the door to some of the most playful, citrus-forward drinks in my repitoire.

|||

### [[Whiskey Highball|The Whiskey Highball]]

- **Defining characteristics:** Seltzer \| Whiskey
- **Tasting notes:** Spirit-forward, crisp, effervescent
{% endcapture %}

{% include tabpanel.html
   id="core_templates"
   tabs="Daiquiri | Flip | Gin Martini | Old Fashioned | Sidecar | Whiskey Highball"
    content=core_template_contents
%}

## Difficulty System

I'm a fan of simplicity to get a big bang for the buck, but sometimes, things just _can't_ be easy all the time. To try to designate that and set expectation, I've flagged each cocktail recipe with a difficulty indicator, based on several criteria:

{% include tiered-list.html criteria=site.data.cocktails.difficulty.criteria %}

You'll see this doesn't always match what's on the recipe; there are some particular exceptions I've considered here worth noting.

- **Equipment** might not be needed, such as:
  - Straining to hold back ice only can be done with a spoon, knife, etc. Get creative.
  - Shaking can be done in a jar or cup if needed.
  - Muddling can be done with a spoon if needed.
  - Stirring can be done with any long spoon.
- **Ingredients** can sometimes be swapped for things around the house, such as:
  - Garnishes can often be improvised with what you have, and some can be swapped from fresh to dried ones from your cabinets.
  - Citrus can often be replaced with botled juice, such as lemon or lime.
  - Sweeteners can be swapped for similar types you have on hand.
  - Spirits can sometimes be swapped for similar types you have.
