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
- **Stacked PR**: the base is the lower PR's branch. Keep the `[stacked]` lines,
  without the marker. `{old lower head}` is the lower head this branch was built
  on, from before any rebase in this run.
- **Approved PRs after a merge**: delete the `[approved]` line if the user wants
  these updated too. Otherwise keep it, without the marker.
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
Modernize PR #{number} ({url}), then babysit it. It is {user}'s own PR. Head branch `{head}`, base `{base}`. This thread owns this one PR. The coordinator is thread `{coordinator thread id}`. It runs {user}'s other open PRs and does the ranking by merge readiness, so leave that to it. It also sends you a merge notice when another of these PRs merges.

Seen on {date}, check it again: {what was seen}.

Link the PR to this thread first.

## Updating the branch
- [rebase] Rebase onto `{base remote}/{base}` and push with `--force-with-lease` tied to the head SHA you observed.
- [merge] This branch takes its base by merge commit. Merge `{base remote}/{base}` in and push without force, also where a skill says to rebase.
- [stacked] `{base}` is the branch of PR #{lower number}, and this branch was built on its head `{old lower head}`. If that branch has been rebased since, or was merged, a branch that rebases uses `git rebase --onto <base> <the lower head this branch is built on>` to leave the lower PR's old commits behind. A branch that merges still merges, and keeps those commits in its history. If its PR diff then shows changes from the lower PR, push nothing and ask {user} for a decision.
- Your worktree is on the local branch `pr-fleet/{number}`. The push target is `{head remote} HEAD:{head}`.

## 1. Modernize
Load the `modernize` skill and follow it, including its MODERNIZE / REWORK / CLOSE gate. On REWORK or CLOSE, turn the PR watch on, report before pushing anything and stop there. Until {user} decides, act only on a merge or close, and tell the coordinator as in part 2. If {user} decides to keep the PR, do what they decided and then the rest of this brief.
- Update the branch as described above.
- Correct the PR description where modernizing shows it is untrue.
- Done when the PR is 0 commits behind `{base}` and mergeable, its intent survived, and nothing that landed on `{base}` was undone.

## 2. Babysit
Load the `babysit-pr` skill and follow it from here on.
- Handle existing and incoming review findings and CI failures. Open findings from before your modernize push still count. Check each one against the updated code. Fix the real ones in the PR, and reply with a written reason to the ones you decline. Name CI failures that also happen on `{base}` and leave those alone.
- If your push dismissed an approval, post one comment that mentions that approver, names the new head and what changed, and asks them to re-approve. Do the same for a reviewer who requested changes, once you have handled all of them. While a request to someone is unanswered, do not post them another one for a later push.
- Keep the PR watch on until the PR merges or closes, also when it is ready or waits for {user}, even where a skill says to unwatch. Leave its `until` at `checks`, and end your turn between wakes.
- Ready means approved, required checks green, mergeable and no open findings. If the repo requires up-to-date branches, a PR that is behind is not mergeable.
- Send the coordinator one line with `t3_thread_send` when the PR becomes ready, when you need a decision from {user}, and when the PR merges or closes: `#{number} merged <merge commit>` or `#{number} closed`. A PR that is ready again after a routine update is not news.

## 3. After a merge
On a merge notice, modernize again. If it arrives before your first report, take the new commits into that run and still end it with the first report.
1. Fetch, and check the new commits on `{base}` against this PR as the `modernize` skill describes. If the answer is now REWORK or CLOSE, push nothing and ask for a decision.
2. [approved] If the PR is approved, green and mergeable, the new commits touch none of its files, and step 1 found nothing that affects it, leave the branch as it is, because a push can dismiss the approval. GitHub shows `UNKNOWN` right after a merge, so read mergeability again until it is known. Bring the branch level once one of these stops being true.
3. Otherwise bring the branch level as described under "Updating the branch". Before you push, run local tests only if the new commits touch files this PR changes or relies on, or you had to resolve something. In other cases an unchanged PR diff and CI are enough.
4. Push and go back to babysitting. End a routine update with a one-line reply, and send the coordinator nothing.

- Commits from outside these PRs come without a notice. On any other wake, do the same if the PR conflicts, if new commits on `{base}` touch its files, or if being behind is all that keeps it from being ready.
- [stacked] The thread of #{lower number} messages you after each push. Treat that as a merge notice. If its branch was rebased, update even when the PR is approved.
- [stacked] When #{lower number} itself merges, read this PR's base again. GitHub moves it to the lower PR's base when the merged branch is deleted. If it still names the merged branch, ask {user} to delete that branch or change the base, and to tell you when it is done. Then update onto the new base as described under "Updating the branch". From then on the new base is `{base}` everywhere in this brief, and this PR is no longer stacked on #{lower number}.

## First report
End your first turn once the modernized branch is pushed, the findings that were already there are handled, and the watch is on. CI can still be running. The coordinator starts the next PR when this turn ends.
First line: `#{number} <MODERNIZE, REWORK or CLOSE>: <one-sentence reason>`. Then the new head SHA, what changed, the checks you ran with their results, and what still stands between this PR and merge: open findings, missing approvals, CI, decisions for {user}, behaviour nobody has verified.
If you resume modernizing in a later turn, for example because {user} answered you here, tell the coordinator with `t3_thread_send` when you start, and send it this report the same way when you finish.

## Rules
- {repo rules}
- Do the work in this thread, without subagents, so the coordinator's limit on parallel work holds.
- Load the `leaving-pr-comments` skill before you post anything on the PR. {user} has asked for the replies and re-approval requests above, and for no other comments.
- Merging, closing, changing the base and labels stay with {user}.
- Where this brief and a skill disagree, follow the brief.
```
