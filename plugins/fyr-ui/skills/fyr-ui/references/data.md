# Data: numbers, charts and states

Charts are Chart.js 4 (`components/Charts/`, `components/Widgets/*ChartWidgetCore.vue`).
Number formatting has helpers in `utils/`; search there before formatting by
hand.

## Encoding ladder

Pick the highest rung that fits the number:

| Rung | Encoding | Use for |
|---|---|---|
| 1 | Position on a common scale | Lines, dots, bars on one axis: trends and comparisons |
| 2 | Length | Bars, bullet graphs, share bars along a row |
| 3 | Intensity of one hue | Matrices only (heatmaps), where the grid takes position |
| 4 | Area, angle | Almost never: a donut only for one dominant share |
| — | Hue | Categories, never magnitude |

Gauges, dials and 3D are off the ladder. A budget against its plan is a
bullet graph. A 2–3 slice donut as the main view becomes a ranked list with
share bars.

## Numbers

- `tabular-nums` on every number that changes or sits in a column;
  right-aligned in tables.
- As precise as the decision needs: `1.2M` on a tile, the exact value in the
  tooltip. Compact values truncate, never round up (999 999 is `999.9K`, not
  `1M`). Axes use round compact ticks (`1k`, `2k`) from a zero baseline for
  bars.
- `—` for no data. A fake `0`, `0%` or `kr 0,00` claims something that isn't
  known.
- Never render `NaN`, `Infinity`, `-0%`, `−kr 0,00`, `1 clicks`.
- Locale: follow the existing formatters for the organization's locale and
  currency; don't hand-roll separators.

## Baselines and deltas

- Every headline number has one baseline: the previous period of the same
  elapsed length (Monday–Wednesday against last Monday–Wednesday, not against
  a whole week), a target, or its history. Say it with an arrow and one or two
  words ("▲ 12% vs prev."); the exact baseline goes in the tooltip.
- Deltas render through `components/DataPresentation/ChangeIndicator.vue`.
  It reads `invertedPositive` / `invertedDirection` from the metric details,
  so lower-is-better metrics (CPC, CPA, CPM, bounce rate) turn red when they
  rise. If a metric is missing that flag, fix the metric definition rather
  than overriding the colour in one component.
- Neutral volumes (spend, impressions, sessions on their own) have gray
  deltas: going up is neither good nor bad.
- Tiny bases: below ~5, show "was 1" in gray, never a red −100%. Percent
  changes on bases under ~20 get the absolute change in the tooltip.
- An unfinished period (today, this week) is drawn dashed and never reads as
  a drop.
- A number shown twice agrees in both places, and is claimed once.

## Chart colour and form

- Series colours come from `useWidgetColors` in widgets, and from the purple
  ramp on fixed pages. One hue in a few steps; a second hue only for a second
  kind of thing (money vs people).
- Three intensities, three jobs: pale for non-data (grid, tracks, the
  comparison series), medium for data, dark or warm only for what needs
  attention. The previous period is gray and dashed.
- Platform brand colours mark a platform (Google, Meta, LinkedIn, TikTok) only
  where the platform is the category, and next to its logo. A chart of five
  campaigns on one platform uses the widget palette, not five brand colours.
- Heatmaps: classed tiers with intensity growing toward the problem, healthy
  values palest. A sequential scale where the worst cell is the palest hides
  the problem.
- Red and green never carry meaning alone: pair with ▲/▼, an icon or a label.
- Gridlines faint or absent; axis labels `text-xs text-gray-500`; at most ~12
  points on a small chart.
- Annotations (`chartjs-plugin-annotation`, `components/Core/Annotations/`)
  mark campaigns, launches and tracking changes on time series.
- Tooltips: one style for the screen. They lead with the exact value, then a
  muted line (period, "partial period", "estimated"). Every icon-only control
  and every compact number has one, also on keyboard focus.

## Attention and actions

- Flag the problem where the data is: the red chip on the row, the warm cell,
  the over-pacing bar. The flag is the most salient mark in its card.
- Put the action on or beside the flag (open the campaign, refresh the token,
  adjust the budget). After the action, the flag changes state and a toast
  confirms in one line.
- A separate attention row is the last resort, for a problem with no home on
  the screen: noun + number + action ("3 tokens expired · Fix"), at most
  three.
- Healthy data is quiet. If more than a few marks per card are bright, nothing
  is.

## States

- **Loading**: skeleton blocks the size and shape of the final content.
- **Stale** (a new range, resource or filter loading): keep the old data
  visible but dimmed (`opacity-40 pointer-events-none`). Nothing flashes to
  zero. TanStack Query's `placeholderData`/`isPlaceholderData` is the usual
  way to keep the previous payload.
- **Error**: one note at page or widget level, shown even while old data is
  on screen. Not the same message repeated in every card.
- **Empty**: no data is not good news. Keep the structure and show what to do
  (connect a source, pick a wider range), using the existing
  `components/EmptyStates/` patterns (`SetupPrompt.vue`, `DataOverlay.vue`):
  sample data under a soft overlay with one call to action, or a short hint.
- **Tiny data**: gray "was N" deltas, no percentages on bases under ~5.
- **Estimated or partial**: labelled where the number is (the amber estimated
  mark, a dashed partial bar), with the detail in the tooltip.
- **Inactive token or disconnected source**: the widget says so in place,
  with the fix one click away (Organization Settings).
