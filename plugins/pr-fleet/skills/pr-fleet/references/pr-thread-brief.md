# Brief for a PR thread

The PR thread sees only this brief, so fill every `{...}` and delete the lines
that do not apply. Keep the wording of the rest.

Filling it in:

- **What was seen**: the survey facts that change how the thread works. For
  example the head SHA, commits behind, who approved, files the base has changed
  that this PR also touches, other open PRs that touch the same files, or a
  title that does not match the diff.
- **Update method**: keep one of the `[rebase]` and `[merge]` lines, without the
  marker. Rebase is the default. Use merge when the branch
  already takes its base by merge commit, or when someone else pushes to it.
- **Stacked PR**: the base is the lower PR's branch. If that branch was rebased
  in this run, add its old head SHA, so the thread can use
  `git rebase --onto {base remote}/{base} {old lower head}` and leave the lower PR's
  old commits behind.
- **Repo rules**: the repo's own test, lint and commit rules, plus what you know
  about this machine. If heavy test runs cannot run side by side, give every
  thread the same lock. Name any label that a bot or the user owns.
- **Remotes**: `{head remote}` is the remote of the repository that holds the head
  branch, which is a different one for a PR from a fork. `{base remote}` holds
  the base branch.
- **Babysit-only** (the PR is level with its base): open with "Babysit PR ...",
  and remove part 1 and the words about the modernized branch. Keep "Updating the
  branch". The first line of the report is then
  `#{number} BABYSITTING: <what it waits on>`.

## Template

```md
Modernize PR #{number} ({url}), then babysit it. It is {user}'s own PR. Head branch `{head}`, base `{base}`. This thread owns this one PR. The coordinator is thread `{coordinator thread id}`. It runs {user}'s other open PRs and does the ranking by merge readiness at the end, so leave that to it.

Seen on {date}, check it again: {what was seen}.

Link the PR to this thread first.

## Updating the branch
- [rebase] Rebase onto `{base remote}/{base}` and push with `--force-with-lease` tied to the head SHA you observed.
- [merge] This branch takes its base by merge commit. Merge `{base remote}/{base}` in and push without force, also where a skill says to rebase.
- Your worktree is on the local branch `pr-fleet/{number}`. The push target is `{head remote} HEAD:{head}`.

## 1. Modernize
Load the `modernize` skill and follow it, including its MODERNIZE / REWORK / CLOSE gate. On REWORK or CLOSE, report before pushing anything and stop there. If {user} decides to keep the PR, do what they decided and then the rest of this brief.
- Update the branch as described above.
- Correct the PR description where modernizing shows it is untrue.
- Done when the PR is 0 commits behind `{base}` and mergeable, its intent survived, and nothing that landed on `{base}` was undone.

## 2. Babysit
Load the `babysit-pr` skill and follow it from here on.
- Handle existing and incoming review findings and CI failures. Open findings from before your modernize push still count. Check each one against the updated code. Fix the real ones in the PR, and reply with a written reason to the ones you decline. Name CI failures that also happen on `{base}` and leave those alone.
- Update from `{base}` only when the PR conflicts or when `{base}` changes files this PR touches. Check this on every wake. Being behind is no reason to push, because a push can dismiss approvals. If neither is true but the repo requires up-to-date branches and the PR is behind, report that and leave the update to {user}.
- If your push dismissed an approval, post one comment that mentions that approver, names the new head and what changed, and asks them to re-approve. Do the same for a reviewer who requested changes, once you have handled all of them.
- Keep the PR watch on while it waits for CI, reviews or approval, and end your turn in between.
- Ready means approved, required checks green, mergeable and no open findings. Then stop the watch and send the coordinator one line with `t3_thread_send`. Do the same when you need a decision from {user}, and turn the watch back on once you have it.

## First report
End your first turn once the modernized branch is pushed, the findings that were already there are handled, and the watch is on. Leave the watch off if the PR is already ready or waits for a decision from {user}. CI can still be running. The coordinator starts the next PR when this turn ends.
First line: `#{number} <MODERNIZE, REWORK or CLOSE>: <one-sentence reason>`. Then the new head SHA, what changed, the checks you ran with their results, and what still stands between this PR and merge: open findings, missing approvals, CI, decisions for {user}, behaviour nobody has verified.
If you resume modernizing in a later turn, for example because {user} answered you here, tell the coordinator with `t3_thread_send` when you start, and send it this report the same way when you finish.

## Rules
- {repo rules}
- Do the work in this thread, without subagents, so the coordinator's limit on parallel work holds.
- Load the `leaving-pr-comments` skill before you post anything on the PR. {user} has asked for the replies and re-approval requests above, and for no other comments.
- Merging, closing, changing the base and labels stay with {user}.
- Where this brief and a skill disagree, follow the brief.
```
