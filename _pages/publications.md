---
layout: archive
title: "Academic Papers"
permalink: /publications/
author_profile: true
---

{% if site.author.googlescholar %}
  <div class="wordwrap">Listed in reverse chronological order. You can also find my articles on <a href="{{site.author.googlescholar}}"><i class="ai ai-google-scholar" aria-hidden="true"></i>&nbsp;Google Scholar</a>.</div>
{% endif %}

{% include base_path %}

{% for post in site.publications reversed %}
  {% include archive-single.html %}
{% endfor %}
