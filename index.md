---
layout: default
title: Home
---

{% for post in site.posts %}
<article class="post">
  <h2><a href="{{ post.url | relative_url }}">{{ post.title }}</a></h2>
  <div class="post-meta">
    {{ post.date | date: "%b %-d, %Y" }}
    <span class="post-tags">
      {% for tag in post.tags %}
        <a>{{ tag }}</a>
      {% endfor %}
    </span>
  </div>
  <p class="post-excerpt">{{ post.excerpt | strip_html | truncate: 160 }}</p>
</article>
{% endfor %}

