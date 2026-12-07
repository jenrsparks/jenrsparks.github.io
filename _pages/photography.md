---
title: Photography
id: Photography
permalink: /photography
category: Photography
layout: default
navigation_include: true
---

<link rel="stylesheet" href="{{ 'assets/styles/masonry.css' | relative_url }}"/>
<script type="text/javascript" src="{{ 'assets/scripts/masonry.js' | relative_url }}" defer></script>
<script src="{{ 'assets/scripts/fslightbox/index.js' | relative_url }}" defer></script>

# Photography

Growing up, my grandfather was a beloved figure, far away in the Pacific Northwest for as long as I knew, and a great photographer. One summer, I had a two-week trip to stay with him, where I discovered my love for the camera, and that love has never left me. Over the years it comes and goes in frequency, sometimes with the intent to share, and others, to keep for the family.

Not all of them are particularly good, but that's why we take a lot. Below, you'll find those that I feel are worth your (or at least my) time.

{% assign photo_types = 'digital,film' | split: ','%}
{% for type in photo_types %}
{% assign photos = site.static_files | where: "photo_type", type | sort: "name" | reverse %}

## {{ type | capitalize }} Photographs
&nbsp;
<div class="four-column masonry-grid">
  {% for photo in photos %}
  {% assign date = photo.basename | split: '_' | first | replace: '-xx-xx', '' | replace: '-', '/' %}
  {% assign lowerwords = 'in,on,the,a,and,at,of,or' | split: ',' %}
  {% assign acronyms = 'omg,stl' | split: ',' %}
  {% assign title = photo.basename | split: '_' | last | replace: '-', ' ' | split: ' '  %}
  {% capture title %}
    {% for word in title %}
      {% if lowerwords contains word %}
        {{ word }}
      {% else %}
        {% if acronyms contains word %}
          {{ word | upcase }}
        {% else %}
          {{ word | capitalize }}
        {% endif %}
      {% endif %}
    {% endfor %}
  {% endcapture %}
  {% assign title = title | strip | split: ' ' | join: ' ' %}

  {%- assign key_stem = photo.basename | replace: ' ', '-' | replace: '(', '' | replace: ')', '' | replace: '#', '' | replace: '?', '' | replace: '&', '' | replace: '%', '' -%}
  {%- assign key = type | append: '--' | append: key_stem -%}
  {%- assign d = site.data.photo_dimensions[key] -%}
  {%- assign derived = '/assets/images/derived-photography/' | relative_url -%}
  {%- assign base = derived | append: key -%}

  <div class="masonry-item">
    <a class="internal-link" data-fslightbox href="{% if d and d.widths.size > 0 %}{{ base }}-{{ d.widths | last }}.webp{% else %}{{ photo.path | relative_url }}{% endif %}" data-alt="{{ date }}: {{ title }}" data-type="image" >
      {% if d and d.widths.size > 0 %}
      {% capture srcset %}{% for w in d.widths %}{{ base }}-{{ w }}.webp {{ w }}w{% unless forloop.last %}, {% endunless %}{% endfor %}{% endcapture %}
      <img src="{{ base }}-{{ d.widths | first }}.webp"
           srcset="{{ srcset }}"
           sizes="(max-width: 640px) 50vw, (max-width: 1024px) 33vw, 25vw"
           width="{{ d.w }}" height="{{ d.h }}"
           loading="lazy" decoding="async"
           alt="{{ date }}: {{ title }}" />
      {% else %}
      <img src="{{ photo.path | relative_url }}" alt="{{ date }}: {{ title }}"{% if d %} width="{{ d.w }}" height="{{ d.h }}"{% endif %} />
      {% endif %}
      <div class="masonry-label">
          <span class="image-title">{{ date }}: {{ title }}</span>
      </div>
    </a>
  </div>
{% endfor %}
</div>
{% endfor %}
