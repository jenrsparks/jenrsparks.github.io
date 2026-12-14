---
title: Crafts & Hobbies
id: Crafts
permalink: /crafts
category: Crafts
layout: single_column
navigation_include: true
---

<script type="text/javascript" src="{{ 'assets/scripts/masonry.js' | relative_url }}" defer></script>
<script src="{{ 'assets/scripts/fslightbox/index.js' | relative_url }}" defer></script>

I do a _lot_ of projects in my down-time. They don't move quickly, and some of them never see the light of day (though even Ziyal was something to _someone_ I'm sure), but I love all the things I make whether they're functional, asthetic, or somewhere in between. 

Below is hardly exhaustive, but it does show off some of the pieces I'm more proud of. Click into the image preview for the full size.

{% assign crafts = site.data.crafts | sort: 'category' %}
<div class="three-column masonry-grid">
{% for type in crafts %}
{% assign category_icon = type.icon | default: type.category | slugify %}
{% assign entries = type.entries | where_exp: "project", "project.completed and project.completed != 'unknown'" | sort: 'completed' | reverse %}
{% for project in entries %}
    {% include craft-project-card.html project=project icon=category_icon %}
{% endfor %}
{% endfor %}
{% for type in crafts %}
{% assign category_icon = type.icon | default: type.category | slugify %}
{% assign undated_entries = type.entries | where_exp: "project", "project.completed == 'unknown' or project.completed == nil" %}
{% for project in undated_entries %}
    {% include craft-project-card.html project=project icon=category_icon %}
{% endfor %}
{% endfor %}
</div>
