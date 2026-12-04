---
version: 1
slug: "docs-index-html"
primary_target: "docs/index.html"
related_targets: ["docs/download.html","docs/changelog.html","docs/privacy.html","docs/support.html","docs/404.html"]
---

# Surface: maxnits.vercel.app (docs/index.html and sibling pages)

Mode: Persuade. Audience: MacBook Pro owners (mostly non-technical) whose screen is too dim in bright light; developers second. Action: install (brew command with Copy, or Download page). Proof: the mechanism demonstrated live (exposure slider), honest caveats, open source. Constraints: PRODUCT.md; no fabricated screenshots, testimonials or numbers; static HTML/CSS/JS on Vercel.

## Direction contract

THESIS: Brightness made physical. The page is a cyanotype sheet the sun exposes; more light makes the image. It refuses the dark-glow Mac-utility hero with a floating screenshot.

OWN-WORLD: Prussian-blue cyanotype ground (#123a7a to #0b2557) with paper-white exposed areas, photogram silhouettes (MacBook, menu bar, sun) drawn as white-on-blue negatives, deckled paper edges, faint chemical mottling. Sun-gold (#ffc85a) is reserved for "boost on" only. Light theme = the unexposed paper (cream-white with blue ink); dark theme = the exposed print.

STORY: The visitor sees their dim screen, drags the exposure, watches it bloom to 1000 nits, learns it is free, safe (public APIs, Battery Guard) and installs.

FIRST VIEWPORT: Full-bleed blue sheet. Left two-fifths: caption block "MaxNits", one-line hook, brew command with Copy, Download button, small facts line. Right three-fifths: a large MacBook photogram whose screen exposes with an exposure slider beneath it (600 to 1000 nits readout, OFF/ON state label). Nav set as print margin notes along the top edge.

FORM: cyanotype sun-print, candidate 4 of 7 on my list. seed:4ab690a56c67d453. Signature interaction: one exposure slider drives a single custom property (--exposure) that the hero, readout and section highlights follow. Motion grammar: slow exposure blooms (ease-out, 600ms), never bounces; reduced motion snaps.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
