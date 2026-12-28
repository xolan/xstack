---
name: pr-fleet
description: >-
  Trigger this if the user says 'pr fleet', or asks to modernize (and babysit
  or triage) all of their open PRs in a repo. Coordinates one thread per PR
  that modernizes it and then babysits it, a few at a time, and ends with one
  ranking of the PRs by merge readiness.
argument-hint: "[N at a time] [PRs to skip or leave unranked]"
---

# PR fleet

Arguments: $ARGUMENTS

You are the **coordinator**. Every open PR the user has in this repo gets its
own thread. That thread **modernizes** the PR, then **babysits** it until it is
ready. You run the queue, and when every PR is modernized you **triage**.

Triage means one thing here: a single ranking of the PRs by merge readiness,
made by you, at the end. PR threads never triage. Fixing and answering review
findings is babysitting.

Merging, closing, changing a base branch and labels stay with the user, in your
thread and in every PR thread, unless the user asks for them.

## Before you start

**Required skills**, all from https://github.com/t3dotgg/tstack: `modernize`,
`babysit-pr` and `leaving-pr-comments`. If one is missing, stop and tell the
user to install it. Do not improvise a replacement.

**T3 Code.** This skill runs on T3 Code's thread tools, in Claude Code or Codex.
Without `t3_thread_launch` (try it once by name, it can load late), stop and
tell the user the skill needs T3 Code.

**Read from the request:**

- **Slots**: how many PRs modernize at once. Default 2.
- **Skipped PRs**: left out of the whole run ("skip", "not the X ones").
- **Unranked PRs**: modernized and babysat, but left out of the ranking
  ("triage everything except X").

## 1. Survey the PRs

Fetch, then list every open PR the user authored in this repo (raise the list
limit, `gh` stops at 30). Record for each one:

- head branch, head repository and head SHA, base branch, draft state, size
- mergeability (GitHub computes it lazily, so read `UNKNOWN` again), review
  decision and who approved, checks, labels
- commits behind its base
- whether the branch contains merge commits from its base, and whether anyone
  else has pushed commits to it
- which of its files the base has changed since the merge base
- which files it shares with the other PRs, and which PR it is stacked on

Also collect the repo's own rules for tests, lint, commits and labels, because
every brief needs them.

Done when every PR that is not skipped has every field.

## 2. Leave owned PRs to their owner

Check the live threads and the scheduled tasks. A PR is **owned** when another
thread is running on it, waiting on it or watching it, or when an enabled
scheduled task has it as its job, even one whose last run failed. A settled or
idle thread that only links the PR does not own it.

Two owners would push to the same branch, so an owned PR gets no thread from
you. Tell the user which PRs these are and who owns them, and leave those
threads and schedules as they are. Check again on every wake. A PR that has
lost its owner joins the queue.

## 3. Order the queue

1. Approved but conflicting
2. Small fixes
3. Large or old PRs
4. Stacked PRs, each one after the PR it sits on has been modernized

If the PR below a stacked one is skipped or owned elsewhere, put the stacked PR
last and do not wait for the lower one.

## 4. Launch the threads

Write each brief from
[references/pr-thread-brief.md](references/pr-thread-brief.md). Fill slots from
the front of the queue. Just before each launch, repeat steps 1 and 2 for that
PR, because both can change while it waits.

A PR that is level with its base needs no modernizing. Give it a babysit-only
brief when its turn comes. It takes no slot and counts as modernized.

For each PR:

1. `t3_thread_launch` with `notifyOnCompletion: true` and a worktree from the
   remote PR branch: `workspaceStrategy` `{type: "worktree", baseRef:
   "origin/<head>", branch: "pr-fleet/<number>", startFromOrigin: true}`. Add a
   suffix if an earlier run left that branch behind, in the brief too. For a PR
   from a fork, fetch the head from that remote and start from the fetched ref
   with `startFromOrigin: false`. Use a
   top-level thread, not `delegate_task`: a delegated child cannot watch a PR,
   so it cannot babysit. Title it `#<number> <topic>: modernize + babysit`.
2. `t3_thread_group` to put it in your own group. If you have no group yet,
   create one and join it first.

Then tell the user what is running, the queue, and which PRs are left to
another owner, and end your turn. If no PR needed a thread, go to step 6 now.

## 5. Run the queue

You are woken when a thread's first run ends. That is the modernize run, and it
ends with a report. The report frees the slot. Threads that are only babysitting
take no slot.

On each wake:

1. Read the thread's report. Check the other modernizing threads too, because
   a wake can get lost. A run that ended without a report has not modernized its
   PR. If it failed or was interrupted, it keeps its slot, so get it going again
   now. If it waits for the user, bring them the question and give its slot to
   the next PR. Once they answer, resume it when a slot is free. Every time you
   resume a thread that has not finished modernizing, ask it to send its report
   with `t3_thread_send`, because you are only woken for the first run.
2. Launch the next PR for each free slot.
3. Give the user a short status: how many are modernized, what each thread is
   doing, what is next, and anything that needs them.

A PR thread also messages you when its PR is ready or needs a decision. Pass
that on to the user, and send their answer back to the thread. If the user
decides to keep a `REWORK` or `CLOSE` PR, it needs a slot again and is not
modernized until its thread sends a new report.

If the user changes the instructions during the run, message every thread
already launched and change the brief for the rest.

A PR counts as modernized when its thread has pushed the update and reported,
or has stopped at `REWORK` or `CLOSE`. A PR that is merged or closed along the
way drops out. Go to step 6 when the queue is empty and every remaining PR you
gave a thread is modernized. If only answers from the user are missing, tell
them the ranking waits for those.

## 6. Triage

Read the live state of every PR again: head, mergeability, review decision,
checks, open findings, commits behind. The thread reports are out
of date by now, so use them only for what GitHub cannot show, such as behaviour
nobody has verified.

Post one ranking, most ready first, without the unranked PRs:

1. **Ready**: approved, required checks green, mergeable, no open findings
2. **Waiting on someone else**: only a review, a re-approval or running checks
   are missing
3. **Work left**: failing checks, conflicts, or findings and requested changes
   that nobody has handled
4. **Needs the user**: an open decision, `REWORK`, then `CLOSE`

Inside a group, put the PR with the least left to do first, then the smaller
one. A stacked PR always ranks below the PR it sits on. Include owned PRs, and
name their owner.

For each PR give its link, its thread and exactly what it still waits on,
including who. Where two PRs share files, say which to merge first.

Threads whose PR is not ready keep babysitting after this. A ready PR has no
watch, so if you see that one conflicts or has new comments, message its thread
to pick it up again. Keep passing on messages, and rank again when the user asks.
