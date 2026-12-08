# QA pass

Run it before showing a screen to anyone and before every UI commit, in this
order. Reading the code is not seeing the screen: open every screenshot you
take with your image-viewing tool and look at it.

## 1. Known totals (numbers before pixels)

Screenshots catch broken layouts, not three components agreeing on the same
wrong number.

1. Fix a small dataset: an MSW handler (`tests/unit/msw.ts` → `getJSON`)
   returning a fixture, with the expected answers worked out by hand: period
   total, previous total and delta, the top row of each ranked list and its
   share, one lower-is-better metric that got worse, one tiny base.
2. Check each component against those answers, reading what it renders
   (Testing Library queries on text and aria labels), not shared state: the
   tile's number and delta, the chart's summed series, the table's rows plus
   "Other", every tooltip or chip that repeats a number.
3. Leave it as a Vitest test that fails on a mismatch. `mise run fe:test
   <path>` runs it.

Done when every component matches the expected answers on its own.

## 2. Words audit

On data screens (widgets, analytics pages, tables), count the sentences on the
rendered screen outside tooltips and empty states. Target: zero.

- A sub-line explaining a number → the tooltip.
- A row of insight sentences → flag the problem on the data, action beside it.
- Allowed: names, numbers, units, a one- or two-word baseline, legend labels,
  button verbs, one- or two-word status chips.

Narrative surfaces (Home, Feed, AI, recommendations, report summaries) skip
the count but keep every sentence tied to a number and an action.

Done when the count is zero or each remaining sentence has a written reason.

## 3. Salience test

Look at the full screenshot for one second, or blur it. Note where the eye
lands first, second, third.

- First on the screen's answer or on the problem. A logo, a decoration or a
  healthy number landing first means the hierarchy is wrong.
- Every problem from build step 1 is visible without hovering and is the most
  salient mark in its card.

Done when the landing order matches the question and the problem list.

## 4. Screenshots

- Run the app with `mise run fe:serve` (port 8080) and drive it with
  Playwright or the browser tool you have. Log in with a dev account on seeded
  or sample data; ask the user for one rather than guessing credentials.
- Widths: **1440** (laptop), **1920+** (wide; dashboards must use the width),
  **375** (phone, full page). Plus the PDF/static rendering for anything that
  appears in reports or shared dashboards.
- Capture: each tab, a selected or hovered row, a tooltip open, the date range
  menu open, a filter applied (stale state mid-load), an empty organization, an
  error, reduced motion on, and a first capture right after load with every
  number already final.
- Crop to the component to judge detail; full page to judge balance.

## 5. Smell list (spot it → do this instead)

| Smell | Instead |
|---|---|
| Four equal, differently coloured cards in a row | One primary number at twice the area, two secondary, one hue |
| A rainbow: coloured icon squares, rainbow avatars, a different pill colour per status | Gray + purple; status as a dot + gray label; one highlighted pill per screen at most |
| A green arrow next to every number | `ChangeIndicator` coloured by meaning; neutral metrics gray |
| Red −100% on 1 → 0 | Gray "was 1" |
| A partial period drawn as a red drop | Dashed partial bar, neutral label until the period closes |
| A sentence under every KPI | Delta + one-word baseline; explanation in the tooltip |
| "Dashboard" or "Welcome back!" as the title | A specific noun, or a sentence about the data on narrative surfaces |
| Every section wrapped in its own card | Space and hairlines; cards only where a surface means something |
| Card inside a card; border plus shadow on one box | One container, one edge |
| Shadow or glow under a deep purple panel or primary button | Flat |
| Radial gauge for budget | Bullet graph |
| 2–3 slice donut as the main view | Ranked list with share bars |
| Five platform brand colours on a single-platform chart | The widget palette |
| A card repeating a tile's number | Delete the card |
| A card stretched half empty beside a tall neighbour | Restructure the row so cards hold similar content |
| Narrow centred column on a wide screen | More columns |
| Numbers counting up, bars growing on load | Final values on load; animate only later changes |
| A chart wiping to zero and redrawing on every filter | Morph from the old values |
| The same error text in every widget | One note |
| "All good" on an organization with no data | A setup step |
| A second icon style, filled or duotone icons | `<Icon>` Lucide entries, stroke 1.5 |
| Raw hex values or off-palette Tailwind colours in the diff | House classes from `house.md` |
| Badges on most nav items | A count on one item at most, as plain gray text |

## 6. Senior review

Answer each with yes, or fix it:

- **Job**: can you state the screen's question and its 3-second answer, and
  does the lead component answer it with the most area?
- **Honest**: same number everywhere; every headline number has a baseline;
  deltas coloured by meaning; no fake zeros; estimates and partial periods
  labelled.
- **Colour count**: gray + purple + at most one problem colour, outside logos
  and the user's dashboard scheme?
- **Type**: Artex only for titles; Inter for everything else; `tabular-nums`
  on numbers; medium before semibold?
- **Space**: groups at least 2× further apart than their contents; no hole;
  no half-empty card; wide screens use the width?
- **House**: existing components reused; `<Icon>` only; no new tokens, fonts
  or icon sets slipped in; code follows `frontend/AGENTS.md`?
- **States**: loading, stale, error, empty, tiny data, partial period; hover,
  focus and press on everything clickable; reduced motion?
- **Remove one thing**: did you delete an element, and keep the deletion if
  the screen improved?
