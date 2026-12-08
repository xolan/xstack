# House design language (lightkeeper)

Paths are relative to `frontend/`. The files named here are the source of
truth; this page records the conventions and the reasons the files don't say.
If a file disagrees with this page, the file wins: follow it and tell the user
this page is stale.

## Colour

Palette: `tailwind.config.ts` (`theme.colors`). It replaces Tailwind's default
`gray`, `purple`, `green`, `red`, `blue` and others with Fyr's own values, so
`purple-700` here is Fyr purple, not Tailwind's.

| Role | Classes | Notes |
|---|---|---|
| Ink (titles, numbers, primary text) | `text-gray-900` | |
| Body | `text-gray-700` | The most used text colour in the app. |
| Labels, meta, axis text | `text-gray-500` | `gray-600` for widget titles. |
| Hairlines, card borders | `border-gray-200` | |
| Quiet fills (row hover, inputs, skeleton) | `bg-gray-50`, `bg-gray-100` | |
| Accent: primary action, active, focus | `bg-purple-700`, `ring-purple-700`, `text-purple-800` | See `assets/styles/btn.css`. |
| Accent: soft fill, selected row, pill | `bg-purple-50`, `bg-purple-100` | Selection is a soft tint plus a faint ring. |
| Deep brand ink | `burgundy-900` | Near-black brand colour for hover ink and the rare deep surface. |
| Problem | `red-600` text, `red-50` fill | Only on something that needs action. |
| Caution, estimated | `amber-500` | Estimated metrics already use it (see `StatCardWidgetCore.vue`). |
| Platform identity | `google-blue`, `facebook-blue`, `linkedin-blue`, `tik-tok-pink` … | Only beside that platform's logo or name. |

Count the hues on a finished screen, outside logos and the user's dashboard
colour scheme: gray, purple, and at most one problem colour. A screen with
more is decorating.

There is no dark mode. Don't add `dark:` variants.

## Type

Two families, both self-hosted in `assets/styles/fonts.css`:

- **Artex** (`font-artex`, the display face): page titles, section titles,
  modal and drawer titles, empty-state titles. Use
  `font-artex font-medium tracking-tight text-gray-900`.
- **Inter** (default `font-sans`): everything else, including every number.

**Weight direction.** Existing code mixes `font-medium` and `font-bold` on
Artex titles, and stat-card numbers are `font-bold`. New and redesigned
screens use medium: a large number or title is already loud from its size,
and bold on top of size is what makes a dashboard shout. Leave existing bold
alone in unrelated changes; converge when a screen is redesigned.

| Role | Classes |
|---|---|
| Page title | `font-artex text-3xl font-medium tracking-tight` |
| Section title | `font-artex text-xl font-medium tracking-tight` |
| Hero number | `text-4xl`–`text-5xl font-medium tabular-nums tracking-tight` |
| Secondary number | `text-2xl font-medium tabular-nums` |
| Card or widget title | `text-sm font-semibold text-gray-600` (widgets) or `text-base font-medium text-gray-900` |
| Body | `text-sm text-gray-700` |
| Label, meta | `text-xs text-gray-500` |

- Every number that can change or sits in a column: `tabular-nums`,
  right-aligned in tables.
- Currency and units sit beside the number, smaller and in `text-gray-500`.
- Weights: Inter 400, 500 and 600. Reach for 500 before 600; 700 and above
  are for nothing.
- Headlines: `text-balance`; paragraphs: `text-pretty`, measure under 65ch.

## Icons

One component: `<Icon name="…" />` from `components/Core/Icon.vue`, with the
registry in `services/icons.ts`.

- Prefer entries marked `lucide: true`: stroke only, 1.5 px, round caps. That
  is the house icon style going forward.
- A missing icon is added to `services/icons.ts` as a Lucide entry (copy the
  paths from lucide.dev). The older FontAwesome-style entries stay where they
  are, but new screens use Lucide entries.
- Sizes: `size-5` in navigation, `size-4` in buttons and inline, `size-3.5`
  for widget info icons.
- Colour: `text-gray-500` by default, `text-gray-900` on hover,
  `text-purple-700` when active.
- Icons label things that need a label. A row of decorative icons in coloured
  squares is the AI-dashboard look; leave it out.

## Surfaces and depth

- **Card**: `components/Core/Card.vue`. White, `border-gray-200`, flat,
  `rounded-md` by default, `radius="xl"` for large hero surfaces, padding
  `sm`/`md`/`lg`. Dashboard widgets use the `chart-card` class
  (`assets/styles/charts.css`): 10 px radius, gray-200 border, no shadow.
- **Elevation**: `--elevation-*` tokens in `assets/styles/index.css`.
  Floating things float (popovers, dropdowns, toasts, modals: `shadow-lg`);
  things in the page flow sit flat with a border.
- One edge per element: a border or a shadow, never both on the same box.
- Deep surfaces (a `purple-700`+ or `burgundy-900` panel, a primary button, a
  dark tooltip) are flat: no outer shadow, no coloured glow.
- Radius family: controls `rounded-md`, cards `rounded-md`/`rounded-xl`,
  pills and avatars `rounded-full`. One family per screen.
- Z-order uses the `--z-*` tokens in `assets/styles/index.css`.

## Spacing

Tailwind's scale (`tailwind.config.ts` → `sizes`). Fyr is denser than a
lifestyle app, so hold the ratios rather than big absolute numbers:

| Where | Default |
|---|---|
| Page padding | `p-6` (`lg:p-8` on wide pages) |
| Grid gutter between cards | `gap-4` (dashboards) to `gap-6` (pages) |
| Card padding | `p-4`; `p-6` for hero or large chart cards |
| Section header to content | `mb-4` |
| Between sections | `mt-10`–`mt-12` |
| Table or list row | `h-12`–`h-14` |

- The gap between groups is at least twice the gap inside a group.
- Cards in one row share a height, and their content starts on the same line.
  A card with a big empty area gets shorter or gets content.
- A gap that reads as a hole is too big; two unrelated things that read as
  one group are too close.
- Wide screens get more columns (`3xl`, `4xl` breakpoints exist), never a
  narrow column floating in white.

## Headers

Page titles render through `components/Core/HeaderSection.vue`; filters and
the date range live in the action bar (`components/Core/ActionBarV2/`). Pick
one variation per screen from its job:

| # | Variation | Use when |
|---|---|---|
| 1 | Title + action bar (filters, date, 1–2 actions) | The default for analytics and operational pages: Marketing Performance, Website Analytics, Pacing, Budget, UTM builder. |
| 2 | Title + up to 3 key numbers directly under it | The numbers are the point: an overview, a client summary, a report cover. |
| 3 | Short title only, optional `text-gray-500` meta line | Settings, lists, catalogues: the content speaks. |
| 4 | Editorial line: an Artex sentence about the data, one short paragraph beside it | Narrative surfaces only: Home, a weekly/monthly summary, a report intro. |

Variation 4 is the expressive one, which is why it appears rarely. Titles
are specific nouns ("Pacing · Q4 budgets", "Website analytics"), never
"Dashboard" or "Welcome back!".

## Motion

Existing transitions: `assets/styles/transitions.css` and
`assets/styles/animations.css`. Reuse a named transition (`fade-100`,
`fade-250`, `slide-up`, `panel-switch`, `collapse`) before writing a new one.

| What moves | Duration | Easing |
|---|---|---|
| Hover colour or fill, selected state | 150 ms (`duration-150`) | ease-out |
| Tooltip | appears at once, ~100 ms fade | ease-out |
| Light card hover (if clickable) | lift 1–2 px + border to `gray-300`, 200 ms | ease-out |
| Tabs and panel switches | ~160 ms (`panel-switch`) | ease-out |
| Chart update after a filter or range change | 300–450 ms morph from the old value | ease-in-out |
| Drawer or slideover | 250–300 ms | ease-out |

- Values are final on load: no count-up, no bars growing from zero, no
  staggered entrance the reader has to wait for.
- Deep surfaces don't lift on hover; they brighten slightly in place.
- Nothing loops on a settled screen. Skeleton shimmer is the only loop, and it
  stops when data lands.
- New motion gets a `prefers-reduced-motion` fallback, like the existing ones
  in `transitions.css`.
- Focus: `focus:ring-2 focus:ring-purple-700` (offset where the element has a
  fill), on every interactive element.
