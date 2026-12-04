---
name: MaxNits
description: A cyanotype sun-print for a menu bar app that unlocks the XDR brightness MacBook Pro displays already have.
colors:
  prussian: "#123a7a"
  prussian-night: "#0b2557"
  prussian-lift: "#1d4f9a"
  prussian-deep: "#071a3f"
  sun-gold: "#ffc85a"
  sun-gold-deep: "#e0a12c"
  exposed-white: "#f6f4ea"
  print-ink-soft: "#c9d6ef"
  print-ink-faint: "#9fb4dc"
  print-rule: "rgba(246, 244, 234, .22)"
  print-code-bg: "rgba(7, 26, 63, .4)"
  cream-paper: "#f3efe1"
  ferric-cream: "#e9e2cb"
  paper-highlight: "#faf8ef"
  paper-ink-soft: "#1f4384"
  paper-ink-faint: "#35589a"
  paper-rule: "rgba(11, 37, 87, .22)"
  paper-code-bg: "rgba(11, 37, 87, .08)"
typography:
  display:
    fontFamily: "Bricolage, Avenir Next, system-ui, sans-serif"
    fontSize: "clamp(3.2rem, 8vw, 6rem)"
    fontWeight: 700
    lineHeight: 0.92
    letterSpacing: "-0.045em"
  headline:
    fontFamily: "Bricolage, Avenir Next, system-ui, sans-serif"
    fontSize: "clamp(2rem, 4.4vw, 3.4rem)"
    fontWeight: 700
    lineHeight: 1.04
    letterSpacing: "-0.03em"
  title:
    fontFamily: "Bricolage, Avenir Next, system-ui, sans-serif"
    fontSize: "1.3rem"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "-0.015em"
  numeral:
    fontFamily: "Bricolage, Avenir Next, system-ui, sans-serif"
    fontSize: "2.2rem"
    fontWeight: 700
    lineHeight: 1
    letterSpacing: "-0.03em"
    fontFeature: "\"tnum\""
  lede:
    fontFamily: "Hanken, system-ui, sans-serif"
    fontSize: "clamp(1.1rem, 1.6vw, 1.3rem)"
    fontWeight: 400
    lineHeight: 1.6
  body:
    fontFamily: "Hanken, system-ui, sans-serif"
    fontSize: "1.0625rem"
    fontWeight: 400
    lineHeight: 1.6
  caption:
    fontFamily: "Hanken, system-ui, sans-serif"
    fontSize: "0.88rem"
    fontWeight: 400
    lineHeight: 1.6
  code:
    fontFamily: "Atkinson Mono, ui-monospace, SF Mono, Menlo, monospace"
    fontSize: "0.92rem"
    fontWeight: 400
    lineHeight: 1.75
    fontFeature: "\"tnum\""
  label:
    fontFamily: "Atkinson Mono, ui-monospace, SF Mono, Menlo, monospace"
    fontSize: "0.72rem"
    fontWeight: 700
    lineHeight: 1
    letterSpacing: "0.06em"
rounded:
  plate: "4px"
  screen: "6px"
  well: "12px"
  pill: "999px"
spacing:
  space-1: "0.5rem"
  space-2: "1rem"
  space-3: "1.5rem"
  space-4: "2.5rem"
  space-5: "4rem"
  space-6: "clamp(5rem, 10vw, 8rem)"
  gutter: "clamp(1.25rem, 4vw, 3rem)"
  wrap: "72rem"
components:
  button-solid:
    backgroundColor: "{colors.exposed-white}"
    textColor: "{colors.prussian}"
    typography: "{typography.body}"
    rounded: "{rounded.pill}"
    padding: "0.7rem 1.25rem"
    height: "46px"
  button-solid-hover:
    backgroundColor: "transparent"
    textColor: "{colors.exposed-white}"
  button-outline:
    backgroundColor: "transparent"
    textColor: "{colors.exposed-white}"
    typography: "{typography.body}"
    rounded: "{rounded.pill}"
    padding: "0.7rem 1.25rem"
    height: "46px"
  button-outline-hover:
    backgroundColor: "{colors.exposed-white}"
    textColor: "{colors.prussian}"
  install-command:
    backgroundColor: "{colors.print-code-bg}"
    textColor: "{colors.exposed-white}"
    typography: "{typography.code}"
    rounded: "{rounded.well}"
    padding: "0.85rem 1rem"
  state-tag:
    backgroundColor: "transparent"
    textColor: "{colors.print-ink-faint}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "0.18rem 0.5rem"
  state-tag-on:
    backgroundColor: "{colors.sun-gold}"
    textColor: "{colors.prussian-deep}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "0.18rem 0.5rem"
  nav-link:
    textColor: "{colors.print-ink-soft}"
    typography: "{typography.caption}"
  nav-link-current:
    textColor: "{colors.exposed-white}"
  terminal:
    backgroundColor: "{colors.print-code-bg}"
    textColor: "{colors.print-ink-soft}"
    typography: "{typography.code}"
    rounded: "{rounded.well}"
    padding: "1.1rem 1.2rem"
---

# Design System: MaxNits

## Overview

**Creative North Star: "The Sun-Print"**

The site is a cyanotype sheet. In the default theme the visitor is looking at the exposed print: a full-bleed Prussian-blue ground with everything that caught the light rendered in exposed white. The light theme is the same sheet before exposure: cream paper printed in blue ink. Brightness is the product, so light is the material: one Boost slider sets a single `--exposure` value, and the hero screen, the readout and the test strip all develop from it.

The system is flat and printerly. Depth comes from alternating blue sheets joined by torn deckle edges, from hairline rules in the ink's own colour, and from a single fixed layer of chemical mottling, never from glow or lift. Type is a confident grotesque display (Bricolage) over a quiet humanist body (Hanken), with a monospace (Atkinson Mono) for commands, readouts and state tags. Sun-gold is the one warm note on the sheet, and it means the boost is on.

The world refuses the dark-glow Mac-utility hero with a floating screenshot. The MacBook appears as a flat silhouette laid on the sheet, not as a lit product render.

**Key Characteristics:**
- Full-bleed Prussian-blue sheets (print) or cream paper (paper), joined by deckled edges.
- One warm colour, sun-gold, carrying the "boost on" state.
- One control, the Boost slider, drives `--exposure`, and the page follows it.
- Hairline rules and tick separators instead of boxes and cards.
- Slow, ease-out developing motion (600 to 900ms); never bounces; reduced motion snaps.

**Open, not yet part of the system:** the photograms (hero MacBook, mechanism figures) ship as hard-edged flat fills, not true white-on-blue silhouettes with soft exposure edges; the direction's "MaxNits" caption block at the top of the hero's left column and brushed sensitiser borders are not built. Treat them as pending work, not precedent. Detector "cramped padding" hits on full-bleed sections and the FAQ are confirmed false positives.

## Colors

A two-ink palette: Prussian blue and its exposed white, plus one reserved warm signal.

### Primary
- **Prussian** (prussian): the print ground. Every page's base sheet in the dark theme, and the text colour on solid buttons and on gold tags.
- **Prussian Night** (prussian-night): the alternate sheet (`ground-2`) for every other section, and the paper theme's ink colour. Also the `theme-color` meta.
- **Prussian Lift** (prussian-lift): `ground-3`; the one raised blue, used for the highlighted row in the drawn menu.
- **Prussian Deep** (prussian-deep): the darkest ink, used for the photogram's screen fill, text on gold, and the code-well tint.

### Secondary
- **Sun-Gold** (sun-gold): the boost-on signal. It fills the slider track up to the thumb and rings the thumb, fills the ON tags and the Battery Guard meters, outlines the lit test-strip step, and is the focus ring, text selection and current-nav underline.
- **Deep Sun-Gold** (sun-gold-deep): the same signal on light surfaces, used only inside the depicted Mac (the menu bar sun icon when boost is on, the drawn menu's slider fill).

### Neutral
- **Exposed White** (exposed-white): print-theme ink. Headlines, body text, photogram silhouettes, solid-button fill.
- **Print Ink Soft / Faint** (print-ink-soft, print-ink-faint): secondary copy (ledes, figure captions, FAQ answers) and tertiary metadata (facts lines, captions, the `$` prompt, unlit tags).
- **Print Rule** (print-rule): every hairline, border and inactive track on the print.
- **Cream Paper** (cream-paper): the paper-theme ground. **Ferric Cream** (ferric-cream) is its alternate sheet; **Paper Highlight** (paper-highlight) its `ground-3`.
- **Paper Ink Soft / Faint** (paper-ink-soft, paper-ink-faint) and **Paper Rule** (paper-rule): the paper theme's equivalents of the print ink ladder.

### Named Rules
**The Two Inks Rule.** Every surface is either the blue sheet or the white/cream that light exposed on it. Secondary text and rules are tints of the ink, never a third hue. The theme switch swaps the role of ground and ink and keeps the same structure.

**The Sun Means On Rule.** Sun-gold appears only where light is on or where the user's attention is: the boost state (slider fill, ON tags, meters, lit step) and the interaction highlights (focus ring, selection, current-page underline). It is never used in illustrations, figures, icons, backgrounds or section accents. When the boost is off, the lit step's outline falls back to faint ink.

## Typography

**Display Font:** Bricolage (with Avenir Next, system-ui)
**Body Font:** Hanken (with system-ui)
**Label/Mono Font:** Atkinson Mono (with ui-monospace, SF Mono, Menlo)

**Character:** A tight, heavy grotesque display, set with strong negative tracking, sits over a calm, open body face. The mono is a working face: commands, nits readouts and state tags, always with tabular figures.

### Hierarchy
- **Display**: the hero headline only, line-height under 1 so the block reads as one printed mass. Inner-page h1s use the same face at `clamp(2.6rem, 6vw, 4.5rem)`.
- **Headline**: section headlines, balanced wrap, one or two lines.
- **Title**: figure captions, safety facts, FAQ-adjacent subheads.
- **Numeral**: big nits values on test-strip steps and Battery Guard levels; tabular.
- **Lede**: the paragraph under each headline, soft ink, about 32 to 40rem wide.
- **Body**: running text, prose capped at 44rem.
- **Caption**: nav links, facts lines, strip captions, notes, in faint ink.
- **Code**: install commands, the terminal block, inline code.
- **Label**: the ON / OFF / PAUSED state tags, uppercase in source.

### Named Rules
**The Working Mono Rule.** Mono is for things the user types or reads off the instrument (commands, nits, state). It is never used for decorative headings or section labels.

## Layout

A single centred column (`wrap`, 72rem max, `gutter` side inset) inside full-bleed sheets. Sections stack with `space-6` top and bottom padding and alternate between the base sheet and the alternate sheet; each alternate sheet is bracketed by an 18px deckled edge above and its mirror below. Between non-alternating sections a hairline rule divides them. Horizontal section padding stays at zero so the sheet itself is edge to edge; content inset comes from the wrap.

The hero is a 5fr / 7fr grid (copy left, MacBook plate and Boost control right), collapsing to one column at 900px. Content grids (mechanism figures, safety facts, Battery Guard, menu plus terminal) are two or three columns divided by hairlines, collapsing to one column at 820px; the five-step test strip becomes a vertical list at 720px. At 640px the nav links hide, leaving the brand and theme toggle.

Spacing uses the six-step `space-*` scale. Inner pages (download, support, changelog, privacy, 404) use the same nav and footer with a single prose column.

## Elevation & Depth

Flat. Depth is tonal and material: alternating sheets, deckled edges, hairline rules and a fixed noise layer. The mottling is one `feTurbulence` fractal-noise SVG on `body::before`, scaled to cover the viewport (not tiled), multiplied over the ground at 0.5 opacity on the print and 0.22 on paper.

### Shadow Vocabulary
- **Depicted object** (`0 18px 40px rgba(0,0,0,.45), 0 2px 6px rgba(0,0,0,.3)`; lighter on paper): only on the drawn macOS menu, because it depicts a real floating menu.
- **Slider thumb** (`0 2px 8px rgba(0,0,0,.35)`): the one control that sits on top of the sheet.

### Named Rules
**The Flat Sheet Rule.** Nothing on the sheet floats. Shadows belong only to depicted macOS objects and the slider thumb; sections, cards, buttons and figures stay flat.

## Shapes

Mostly square. The test strip and the theme toggle use a 4px corner (`plate`); the depicted screen uses 6px (`screen`); code wells, the terminal and the drawn menu use 12px (`well`); buttons and state tags are full pills. The torn deckle edge is the signature shape and the only non-rectilinear edge between sections. Photograms are flat single-fill silhouettes in the ink colour.

## Components

### Buttons
- **Shape:** full pill, 46px minimum height, 1.5px ink border, 18px stroke icon leading.
- **Solid:** ink fill with ground-coloured text; hover inverts to outline.
- **Outline:** transparent with ink border and text; hover fills with ink.
- **Active:** 1px press down. Transitions 250ms on the shared ease.

### Install command
A 12px-cornered code well with a hairline border and a tinted fill. The command has a faint `$ ` prompt; a full-height Copy segment sits on the right, divided by a hairline. On success the label reads "Copied" in gold on the print and in Prussian on paper.

### State tag
A mono pill with a hairline border in faint ink (OFF, PAUSED). When on, it fills with sun-gold and takes Prussian Deep text.

### Navigation
A hairline-ruled row along the top edge of the sheet: brand mark and wordmark left; small caption links right, separated by 1px tick marks in rule colour; a borderless half-filled-circle theme toggle last. Links sit in soft ink; hover and current page turn full ink with a 2px gold underline. Below 640px the links hide.

### Boost slider and test strip (signature)
The hero's Boost range (0 to 100) sets `--exposure` (0 to 1) on the root and `data-boost` on/off. Its track fills with gold to the thumb; the thumb is exposed-white with a 3px gold ring. A mono readout shows `~NNN nits` (600 + 400 x exposure) with a state tag. The depicted screen's brightness and contrast rise and a glare overlay fades as exposure grows, over 600ms. The same value drives the five-step test strip below: steps run from grey to paper-white, the step nearest the readout is lit with a 3px inset gold outline and an ON/OFF tag, and steps above it render unexposed (transparent with dashed dividers).

### Battery Guard meters
Three columns under a 1.5px ink rule: a 10px rounded meter in gold on a rule-coloured track, a big numeral and a state tag.

### FAQ
Disclosure rows under a 1.5px ink top rule, divided by hairlines, with a drawn chevron that rotates on open.

### Reveal
Sections "develop" into view: from 0.25 opacity, 2px blur and 10px down to rest over 900ms. Content is visible without JS, and reduced motion shows everything at rest.

## Do's and Don'ts

### Do:
- **Do** set every surface as the blue sheet or the paper, with text and rules as tints of the one ink.
- **Do** reserve sun-gold for the boost-on state and the interaction highlights (focus, selection, current page).
- **Do** let a single value (`--exposure`) drive anything that shows brightness, and animate it with the 600ms ease-out bloom.
- **Do** join alternating sheets with the deckle edge, and divide content with hairlines and 1.5px ink rules instead of boxes.
- **Do** set commands, nits values and state tags in the mono with tabular figures.

### Don't:
- **Don't** put gold in figures, icons, illustrations, backgrounds or decorative accents.
- **Don't** add glow, halos or floating shadows to sections, buttons or figures; only depicted macOS objects and the slider thumb cast shadows.
- **Don't** set the hero as a dark-glow screenshot of a floating product render.
- **Don't** tile the mottling or add a second texture layer.
- **Don't** introduce a third hue for secondary text or rules.
