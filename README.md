# xstack

A private plugin **marketplace for Claude Code and Codex**. Each plugin ships one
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
```

| Plugin | What it does |
|--------|--------------|
| `self-review` | Have the agent critically review its own work before handing it back. *(WIP)* |

## Install

This is a **private** repo, so both tools clone it with your own git credentials.
If you clone over SSH by default, set this once per machine so the `owner/repo`
shorthand doesn't hang:

```bash
git config --global url."https://github.com/".insteadOf git@github.com:
```

### Claude Code

```
/plugin marketplace add xolan/xstack
/plugin install self-review@xstack
```

### Codex

```bash
codex plugin marketplace add https://github.com/xolan/xstack.git
codex plugin add self-review@xstack
```

## Usage

- **`self-review`** — run `/self-review` (Claude Code) or `$self-review` (Codex),
  or ask the agent to "self review" its work.

## Update

Edit, commit, push. Then on each machine:

```
/plugin marketplace update xstack                # Claude Code
codex plugin marketplace upgrade xstack          # Codex
```
