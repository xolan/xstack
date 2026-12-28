# xstack

A personal plugin **marketplace for Claude Code and Codex**. Each plugin ships one
shared `skills/` directory plus a manifest for each tool.

## Layout

```
.claude-plugin/marketplace.json        # Claude Code marketplace manifest
.agents/plugins/marketplace.json       # Codex marketplace manifest
plugins/
  self-review/
    .claude-plugin/plugin.json         # Claude Code plugin manifest
    .codex-plugin/plugin.json          # Codex plugin manifest
    skills/self-review/SKILL.md        # the skill (shared by both)
  review-watch/
    .claude-plugin/plugin.json
    .codex-plugin/plugin.json
    skills/review-watch/SKILL.md       # plus references/ and scripts/
  fyr-ui/
    .claude-plugin/plugin.json
    .codex-plugin/plugin.json
    skills/fyr-ui/SKILL.md             # plus references/ and NOTICE.md
  pr-fleet/
    .claude-plugin/plugin.json
    .codex-plugin/plugin.json
    skills/pr-fleet/SKILL.md           # plus references/
```

| Plugin | What it does |
|--------|--------------|
| `self-review` | Blind adversarial council reviews of the current branch/PR/worktree, fixing and re-reviewing until the council is satisfied or every member clears a score gate, then posting a summary to the PR and labeling it `ready-for-human`. Requires `council` and `leaving-pr-comments`. |
| `review-watch` | Council reviews of other people's PRs labeled `ready-for-human`, one at a time. Posts one review each on your behalf, remembers the reviewed commit, and reviews again when new commits or replies arrive. Requires `leaving-pr-comments`. |
| `fyr-ui` | Design rules for Fyr's lightkeeper frontend: calm, honest dashboards, widgets, analytics pages and reports built on lightkeeper's own tokens and components, with a build flow, a critique flow and a QA pass. Adapted from [joy-dashboards](https://github.com/masudurui/joy-dashboards-skill) and [dashboard-design](https://github.com/abdiraimov-otabek/dashboard-design-skill) (both MIT). |
| `pr-fleet` | One coordinator takes all of your open PRs in a repo, gives each its own thread that modernizes it and then babysits it, a few at a time, ranks them by merge readiness, and has the rest modernized again after each merge. Merging stays with you. Requires T3 Code, `modernize`, `babysit-pr` and `leaving-pr-comments`. |

## Requirements

- `self-review` uses two skills from t3dotgg/tstack:
  [`council`](https://github.com/t3dotgg/tstack/tree/main/skills/council) and
  [`leaving-pr-comments`](https://github.com/t3dotgg/tstack/tree/main/skills/leaving-pr-comments).
  Install them separately:
  ```bash
  git clone https://github.com/t3dotgg/tstack
  cp -R tstack/skills/{council,leaving-pr-comments} ~/.claude/skills/   # Claude Code
  cp -R tstack/skills/{council,leaving-pr-comments} ~/.codex/skills/    # Codex
  ```
  Or install them with [xolkit](#xolkit). Pick the `t3dotgg/tstack/...`
  versions, because other skills on skills.sh have the same names.
- `pr-fleet` uses three skills from the same repo:
  [`modernize`](https://github.com/t3dotgg/tstack/tree/main/skills/modernize),
  [`babysit-pr`](https://github.com/t3dotgg/tstack/tree/main/skills/babysit-pr) and
  [`leaving-pr-comments`](https://github.com/t3dotgg/tstack/tree/main/skills/leaving-pr-comments).
  Install them the same way:
  ```bash
  cp -R tstack/skills/{modernize,babysit-pr,leaving-pr-comments} ~/.claude/skills/   # Claude Code
  cp -R tstack/skills/{modernize,babysit-pr,leaving-pr-comments} ~/.codex/skills/    # Codex
  ```
  It only runs in [T3 Code](https://github.com/pingdotgg/t3code), with Claude
  Code or Codex, because every PR gets its own thread. It also needs the GitHub
  CLI (`gh`), signed in.
- The default council (Opus and Sonnet at medium effort, GPT Sol and GPT Terra
  at high) spans Claude and OpenAI. That works best in
  [T3 Code](https://github.com/pingdotgg/t3code) via `delegate_task`.
  Elsewhere, the skill uses native subagents and asks you about any member the
  harness can't run.

- `review-watch` uses `leaving-pr-comments` from the same place. Its script needs
  `gh` (signed in), `jq` and `git`.

## Install

### Claude Code

```
/plugin marketplace add xolan/xstack
/plugin install self-review@xstack
/plugin install review-watch@xstack
/plugin install fyr-ui@xstack
/plugin install pr-fleet@xstack
```

### Codex

```bash
codex plugin marketplace add https://github.com/xolan/xstack.git
codex plugin add self-review@xstack
codex plugin add review-watch@xstack
codex plugin add fyr-ui@xstack
codex plugin add pr-fleet@xstack
```

### xolkit

[xolkit](https://github.com/xolan/xolkit) is a desktop app that manages
plugins, skills, and MCP servers across harnesses (Claude Code and Codex) from
one place. Use it instead of the commands above to install and update xstack's
plugins and their dependencies, and to turn them on or off for each harness.

## Usage

- **`self-review`** — say "self review". This reviews the whole branch diff
  against its base plus uncommitted work, and loops until the council is
  satisfied. Add a gate to loop until every member scores at least N in the
  same round: "self review until 9/10". Members never learn the gate.
  Every reviewer runs in a fresh session with no earlier context, every round.
  The orchestrator may ask a member plainly why it did not score higher, but
  never names a target score.
  Reviewers treat coverage-padding tests as findings, and the loop only adds
  tests that guard a real failure. When the council passes, it posts a summary
  comment to the PR on your behalf (without the gate) and adds the
  `ready-for-human` label. You can
  name a different scope (PR, branch, range, or paths) or different council
  members.
- **`review-watch`**: say "set up a review watch" in a checkout of the repo. It
  asks who sits on the council, how often to look, and whether it may approve and
  request changes under your name or only comment. Then it creates a watch folder
  (`~/work/<repo>-reviews`) and schedules a tick, if the harness can. Each tick
  reviews what is new and stays quiet when nothing is. Say "review watch" to run
  one by hand, or "do 123" for a single PR. The council, house rules and
  authority live in the watch folder's `config.json`.
- **`fyr-ui`**: loads on its own when you build, redesign or critique a
  lightkeeper screen (a view, a dashboard widget, an analytics page, a report
  or PDF/email layout), or type `/fyr-ui`. Building runs seven steps, from
  naming the screen's question to a QA pass with known totals and
  screenshots. Asking "does this look right?" gets a ranked critique:
  honesty first, then salience, hierarchy, house drift, words, polish. The
  lightkeeper codebase wins over the skill where they disagree.
- **`pr-fleet`**: say "pr fleet", or ask to modernize all your open PRs. The
  thread you say it in becomes the coordinator. It lists your open PRs, leaves
  alone any that another thread or schedule already works on, and starts one
  thread per PR, two modernizing at a time. Each thread rebases (or merges the
  base in, where the branch already works that way), then stays on its PR and
  handles reviews and CI until it merges or closes. When all of them are
  modernized you get one ranking by merge readiness, with what each PR still
  waits on, and an offer to request reviewers where nobody has been asked. Each
  time one of the PRs merges, the other threads modernize again. PRs that are
  approved, green and mergeable are left alone if the merge touched none of
  their files, because a push can dismiss the approval. Say so if you want
  those updated too.
  Change the pace or the set in the same message: "pr fleet, 3 at a time, skip
  the docs PRs, don't rank the migration". It never merges, closes, retargets
  or labels a PR unless you ask.

## Update

Edit, commit, push. Then on each machine:

```
/plugin marketplace update xstack                # Claude Code
codex plugin marketplace upgrade xstack          # Codex
```

## License

[MIT](LICENSE). `fyr-ui` adapts two MIT-licensed skills; their notices are in
[`plugins/fyr-ui/skills/fyr-ui/NOTICE.md`](plugins/fyr-ui/skills/fyr-ui/NOTICE.md).
