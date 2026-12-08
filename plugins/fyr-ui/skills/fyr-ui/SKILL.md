---
name: fyr-ui
description: >-
  Design rules for Fyr's lightkeeper frontend (Vue 3 + Tailwind v4): calm, honest
  dashboards and screens built on the house tokens and components. Use when
  building, redesigning or critiquing a lightkeeper view, dashboard widget,
  analytics page, report or PDF/email layout, or when asked whether a Fyr
  screen looks right.
---

# Fyr UI

Fyr is a marketing analytics product. Its screens answer questions like "is my
marketing working, and what needs me today?" for people who are not analysts.
This skill makes those screens **calm**, **honest** and **house-made**:

- **Calm**: one dominant thing per screen, neutrals plus one accent, quiet
  motion, nothing decorative. Bright or warm colour only where something needs
  attention.
- **Honest**: every number has a baseline, agrees everywhere it appears, and is
  coloured by what it means. No data reads as "no data", never as zero or good
  news.
- **House-made**: built from lightkeeper's own tokens and components. The
  screen looks like the rest of Fyr, only better.

Precedence when sources disagree: the lightkeeper codebase (its components,
tokens and `frontend/AGENTS.md`) > this skill > the upstream skills it was
adapted from (see `NOTICE.md`). Code conventions (runtime `defineProps`,
`@/` imports, service composables, Tailwind utilities over scoped styles) live
in `frontend/AGENTS.md`; follow them as written there.

## Reference files

Read the ones the current branch needs, in this folder:

- `references/house.md`: the lightkeeper design language. Colour, type,
  icons, surfaces, spacing, motion, headers, with the source file for each.
  **Read before writing any markup.**
- `references/surfaces.md`: each Fyr surface (custom dashboards and widgets,
  analytics pages, pacing and budget tools, Home/Feed/AI, reports and
  PDF/email, settings) with its question, lead component, header and layout.
- `references/data.md`: numbers, deltas, baselines, chart forms and colour,
  every data state. Read when the screen shows metrics.
- `references/qa.md`: known totals, words audit, salience test, screenshots,
  smell list, senior review. Read before calling any screen done.

## Build or redesign

1. **Name the job.** Find the surface in `references/surfaces.md`, then write
   one line each: the screen's one question, what the reader must get in the
   first 3 seconds (the **first glance**), the 3–6 numbers that answer it, the
   problems as numeric rules ("CPC above 1.2× last period on a base ≥ 50
   clicks", "pacing over 110% of budget"), and the action beside each
   problem. Done when all five are written down.
2. **Pick the lead component and its form.** The lead is whatever answers the
   question (a table, a chart, a queue, a KPI strip). It gets the most area on
   the page. Give each number a form from `references/data.md` (encoding
   ladder) with a one-line reason. Done when every number has a form and the
   lead is named.
3. **Pick the header and layout.** Header variation and layout come from the
   job (`references/house.md` → Headers; `references/surfaces.md`). For a new
   screen, propose two layouts in one line each and let the user choose. Lay
   out: header → key numbers → lead component → at most two supporting
   sections. Done when the eye has one obvious path and no card is half empty.
4. **Reuse before you make.** Search `frontend/src/components/` for an existing
   component (Card, Icon, HeaderSection, ActionBarV2, ChangeIndicator, the
   Widgets, the Tables) before writing a new one. Extend it with a prop when
   it is close. A new shared primitive, token, font or icon set is a separate
   decision: raise it with the user rather than slipping it into a feature
   change. Done when every new component has a written reason it could not be
   an existing one.
5. **Build on house tokens.** Every colour, radius, shadow and font comes from
   `references/house.md`. Done when the diff has no raw hex values and no
   classes outside the house palette.
6. **Design every state**: loading, stale, error, empty, tiny data, partial
   period, and the hover/focus/press of everything clickable
   (`references/data.md` → States). Done when each panel has been seen in
   each state.
7. **Run the QA pass** in `references/qa.md`. Done when the numbers match, the
   words audit and salience test pass, and you have looked at real
   screenshots at every width it lists.

## Critique ("does this look right?")

Look at the screen itself (a screenshot or the running app), then answer in
this order:

1. **Verdict** in one plain line ("Better, not good yet").
2. **What works**: 2–4 specifics.
3. **Issues ranked by harm**: honesty (numbers that disagree, deltas coloured
   by direction instead of meaning, a red −100% on a base of 1) → salience
   (does the eye land on the answer or the problem?) → hierarchy (what leads,
   what competes) → house drift (off-palette colour, a second icon style, a
   border plus a shadow) → words (sentences that should be a tooltip or a
   flag) → polish. Each issue names the element, what the reader sees, and the
   fix.
4. Offer to fix them in one pass, with before and after screenshots.

## Rules that apply everywhere

- **One accent.** Purple is the brand accent: active states, primary actions,
  the key series, focus rings. Everything else is gray. Other hues appear only
  with a meaning: a problem (red/amber), a platform's own brand colour next to
  its logo, or the user's dashboard colour scheme in widgets.
- **One dominant thing.** Blur the screen: there is exactly one first read,
  then a clear second and third. The primary number gets at least twice the
  area of each secondary one, and there are at most three key numbers up top.
- **Compared to what?** Every headline number carries one baseline (previous
  period of the same elapsed length, a target, or its history) said in an arrow
  and one or two words ("▲ 12% vs prev."), with the exact baseline in the
  tooltip.
- **Colour by meaning.** Deltas use `ChangeIndicator`, which already flips
  good and bad for lower-is-better metrics (CPC, CPA, bounce rate). Neutral
  volumes such as spend stay gray. Red and green always travel with an arrow,
  icon or label.
- **Wordless on data screens.** Widgets, analytics pages and tables show
  names, numbers, units, short baselines, legend labels, button verbs and
  one- or two-word status chips. Explanations go in tooltips. Sentences
  belong on narrative surfaces (Home, Feed, AI answers, recommendations, a
  report's summary block) and in empty states.
- **Space before boxes.** Separate groups with space first, a gray-50 tint
  second, a gray-200 hairline last. A list or chart on a white page needs no
  card. One container per thing: a card holds its content directly, with no
  card inside it.
- **Final numbers on load.** Values render final. Motion shows what you point
  at, that a value changed, or where something went; it is 150–300 ms ease-out
  and respects `prefers-reduced-motion`.
- **Real content.** Design and test with plausible marketing data:
  real-looking campaign and page names, amounts in the organization's currency
  (often NOK) with decimals, uneven numbers, long names that wrap. Lorem ipsum
  and round fake totals hide exactly the problems this pass is for.
- **Remove one thing.** Before finishing, delete one element (a badge, a
  divider, an icon, a label, a section) and keep the deletion if the screen
  got better. It usually does.
