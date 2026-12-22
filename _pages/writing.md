---
title: Writing
id: Writing
permalink: /writing
category: Writing
layout: single_column
navigation_include: true
published: true
subtitle: Essays, field notes, and experiments across the systems we build and the worlds we live in.
---

{% assign writing_notes = site.notes
  | where: "category", "Writing"
  | where_exp: "note", "note.published != false and note.title and note.content and note.content != ''"
  | sort: "date"
  | reverse %}
<div class="writing-index">
  {% if writing_notes.size > 0 %}
  <!-- <p class="writing-index__intro"> -->
    <!-- {{ writing_notes | size }} notes -->
  <!-- </p> -->
    <section class="writing-list" aria-label="Writing notes">
      {% for note in writing_notes %}
        {% assign summary_source = note.summary | default: note.description | default: note.content %}
        {% assign summary = summary_source
          | markdownify
          | strip_html
          | normalize_whitespace
          | truncatewords: 32 %}
        <article class="writing-item">
          {% if note.kind or note.date %}
            <p class="writing-item__meta">
              {% if note.kind %}{{ note.kind }}{% else %}Uncategorized{% endif %}
            {% if note.date %}
              <time class="writing-item__date" datetime="{{ note.date | date_to_xmlschema }}">
                {{ note.date | date: "%b %-d, %Y" }}
              </time>
            {% endif %}
            </p>
          {% endif %}
          <div class="writing-item__content">
            <div class="writing-item__heading">
              <h2 class="writing-item__title">
                <a class="internal-link" href="{{ note.url | relative_url }}">{{ note.title }}</a>
              </h2>
            </div>
            {% if summary != "" %}
              <p class="writing-item__summary">{{ summary }}</p>
            {% endif %}
            {% if note.tags and note.tags.size > 0 %}
              <ul class="writing-tags" aria-label="Categories">
                {% for tag in note.tags %}
                  <li class="writing-tag">{{ tag }}</li>
                {% endfor %}
              </ul>
            {% endif %}
          </div>
        </article>
      {% endfor %}
    </section>
  {% else %}
    <p class="writing-index__note">No writing notes have been published yet.</p>
  {% endif %}
</div>

