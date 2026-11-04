# xstack

Personal plugin marketplace for **Claude Code and Codex**. Plugins live under
`plugins/<name>/`; the skill content (`skills/<skill>/SKILL.md`) is shared by both tools.

## Two manifests per thing — keep them in sync

| | Claude Code | Codex |
|---|---|---|
| Marketplace | `.claude-plugin/marketplace.json` | `.agents/plugins/marketplace.json` |
| Plugin | `plugins/<name>/.claude-plugin/plugin.json` | `plugins/<name>/.codex-plugin/plugin.json` |

Adding, renaming, or removing a plugin means touching **both** marketplace files and
**both** plugin manifests. `name`, `version`, and `description` must match across the pair.

## Versioning

When you do meaningful work on a plugin (behavior change, new feature, bug fix), bump the
`version` in **both** of that plugin's `plugin.json` files **in the same set of changes**.
Semver: patch for fixes, minor for features, major for breaking changes. Skip the bump only
for changes with no runtime effect (docs, comments, formatting).

## Keep docs in sync

When a change alters what a plugin does or how it's invoked, update in the same commit:

- the plugin's `SKILL.md` (frontmatter `description`/`argument-hint` and body),
- both `plugin.json` `description`s,
- the plugin's `description` in `.claude-plugin/marketplace.json`,
- the root `README.md` (plugin table + Usage section).

Before committing, grep the repo for the old wording to catch every stale copy.

## Portability

Skills must work in both tools. Avoid Claude-only tool names or features in `SKILL.md`
unless the skill degrades gracefully without them (e.g. describe the action — "spawn a
subagent", "read the file" — rather than naming `Agent`/`Read`).
