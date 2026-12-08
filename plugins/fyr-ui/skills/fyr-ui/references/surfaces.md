# Fyr surfaces

Each surface below starts from a usual question and a usual layout. They are
starting points: if a screen's real job differs (a finance-flavoured page built
around approving budgets is a queue, not an overview), follow the job.

When building several screens in a row, make each differ from the others in at
least three of: header variation, lead component, where content lives (cards,
the page, one panel), density, reading direction (across a row, down a page,
across columns). Same palette, same type, different structure.

## Custom dashboards and widgets

`views/Dashboard/`, `components/Widgets/`. The user composes the page, so
**design the widget, not the page.**

- Question: whatever the user put the widget there to answer. The widget
  title is the metric name; the number or chart is the answer.
- A widget reads at every size tier. `StatCardWidgetCore.vue` scales title,
  metric and comparison through `tierStyle` and container queries
  (`@container`, `@[260px]:`); new widgets do the same. At the smallest tier,
  keep the number and its baseline and drop everything else first.
- Colours come from the dashboard and tab colour scheme through
  `useWidgetColors` (`components/Widgets/useWidgetColors.ts`), which derives a
  nuanced single-hue palette from the chosen base (purple-500 by default).
  Widgets never hardcode series colours.
- Widget chrome (info icons, estimated marks, token warnings) stays small
  (`size-3.5`), gray or amber, top right, and only when it has something to
  say.
- Dashboards also render as shared links and PDFs; check the widget in the
  static/print rendering (`[data-static-chart]` in `assets/styles/charts.css`).

## Analytics pages

Marketing Performance, Website Analytics, Social Media, Search Term Report,
Page Insights, Competitor Monitor, Share of Search.

- Question: "how is it going, and what is driving it?"
- Header: title + action bar (variation 1), or title + key numbers
  (variation 2) when an overview leads.
- Lead: a KPI strip (at most three dominant numbers, the primary twice the
  area of the others) over the main chart (current period solid, previous
  period gray and dashed, annotations for campaigns and changes), then a
  ranked breakdown or table that gets the full width.
- Breakdown by channel or source: a ranked list with slim share bars beats a
  donut. A donut earns its place only when one share dominates.
- Problems flag in place: the row whose CPC jumped, the source that went to
  zero. Each flag carries its action (open the campaign, adjust the budget).

## Pacing, budgets and operational tools

Pacing, Budget Tool, Spending Report, UTM builder, Goals, KPIs.

- Question: "which one needs me today?"
- Header: compact title + action bar with status and 1–2 actions. The work
  starts right under it.
- Lead: the queue or table, as the widest element. Each row has its status
  (dot + label) and one action. Summary numbers go in a slim strip or column;
  charts come last or behind a tab.
- Budget against plan: a bullet graph (bar, target line, gray ranges) beats a
  gauge or a ring. Over-pacing past ~110% is the problem state.
- Spend is a neutral volume (gray delta). Cost-per-result metrics flip: lower
  is better.

## Home, Feed, AI and recommendations

Home, Feed, Recommendations, the AI agent and chat (`components/Ai/`,
`components/AIAgent/`), AI Visibility.

- Question: "what happened, and what should I do about it?"
- These are the narrative surfaces: sentences are allowed here, and the
  editorial header (variation 4) fits Home or a weekly summary.
- An insight is a sentence plus the evidence (the number, a sparkline, the
  delta) plus one action. A paragraph without the number behind it is filler.
- AI output reads in the same calm voice as the rest of the app: short,
  specific, numbers with units. A "generating" indicator stops the moment the
  content lands.
- Hold the list order while the reader hovers; new items arrive as a
  "3 new" pill rather than reshuffling under the pointer.

## Reports, PDF and email

Reporting, `views/BackendEmails/`, dashboard PDF export.

- Static: no hover, no tooltips, so the baseline and the exact value must be
  printed (they cannot hide in a tooltip). This is the one place a short
  explanatory caption under a chart is right.
- Fixed widths for email (`w-email-half`, `w-email-full` in
  `tailwind.config.ts`); page breaks fall between sections, never inside a
  chart.
- A report opens with its answer: title, period, the 2–3 numbers that matter,
  then the detail.

## Settings, forms and admin

Organization Settings, User Settings, integrations and token management.

- Header: short title only (variation 3).
- One column of grouped fields, section titles in Artex, help text in
  `text-gray-500` under the field. Destructive actions at the end of their
  section, `btn-destructive`, with a confirmation.
- Integration status: a dot + label ("Connected", "Token expired"), with the
  fix as a button on the same row.
