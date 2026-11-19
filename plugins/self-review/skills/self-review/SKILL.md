---
name: self-review
description: >-
  Trigger this if the user says 'self review'. Runs blind adversarial council
  reviews of the current branch/PR/worktree and keeps fixing and re-reviewing
  until the council is satisfied, or until every member scores at least the
  user's gate (e.g. "self review until 9/10"), then posts a summary to the PR and labels it
  `ready-for-human`.
argument-hint: "[until N/10] [scope]"
---

# Self review

Arguments: $ARGUMENTS

Run review-and-fix rounds on your own work using the `council` skill
(t3dotgg/tstack). Load `council` and follow it, with the changes below. Where
this skill and `council` disagree, this skill wins. You will also need
`leaving-pr-comments` (t3dotgg/tstack) to post the summary at the end.

Check for both skills before round 1. If either is missing, stop and tell the
user to install it from https://github.com/t3dotgg/tstack. Do not improvise a
replacement.

## Parse the request

- **Gate.** The user can set a score gate, such as "until 9/10", "until 9", or
  "gate 8". It must be a whole number from 1 to 10. If the gate is unclear,
  ask. If there is no gate, use council's stop rule: keep going until every
  member is satisfied.
- **Scope.** By default, review the branch or PR this session is working in:
  the whole branch diff against its base, plus uncommitted and untracked work.
  Use the PR's base if a PR is open. Otherwise use the remote's default branch,
  diffed from the merge-base. The user can override this with a PR, branch,
  base, commit range, or paths.
- **Members.** If the user names council members, use them. Otherwise use the
  default council below.

## Default council

| Member | Model | Effort |
| --- | --- | --- |
| Opus | latest Claude Opus | medium |
| Sonnet | latest Claude Sonnet | medium |
| Sol | latest GPT Sol | high |
| Terra | latest GPT Terra | high |

This replaces council's default of three models from three providers.

## Running members

- **In T3 Code:** call `orchestrator_capabilities` to resolve each model, then
  start one `delegate_task` per member, all in parallel. Pass the effort in
  the target options.
- **Elsewhere:** use the harness's own subagents for each member it can run on
  the right model and effort.
- **A member is unavailable:** do not swap in another model. Tell the user
  which members could not run and why, and ask how to continue.

### Fresh context, every time

Every review subagent starts with fresh context: a new session that knows only
its brief. This covers every member in every round, including any extra review
subagent you start.

- Start a new session for each member in each round. Never continue, message,
  resume, or re-prompt a session or delegate thread from an earlier round,
  even the same member's. The one exception is the follow-up question in
  "Ask why not higher", which goes to the member's session from the current
  round.
- Never use a subagent type that inherits your conversation, such as a fork.
  Your conversation holds the user's request, so a fork would see the gate.
- Members do not share a session with each other.
- If the harness can only continue an existing session, it cannot give fresh
  context. Treat that member as unavailable.

Anything a member needs from an earlier round goes in its new brief. See
item 3 under "Member brief".

Reviews are read-only. Members must not edit files, commit, push, or comment
on the PR.

## Keep the gate blind

Members must never learn the gate. They should also not be able to guess it.

- Leave the gate out of every member prompt. That includes hints like "we need
  a high score", "be strict", or "this has to pass".
- Give every round the same neutral rubric and the same request: score the
  work out of 10 on its merits.
- Do not show members their own scores or anyone else's from earlier rounds.
- Do not write the gate anywhere a member could read it: commit messages, code
  comments, files in the repo, PR comments, or the PR description. The user's
  message is off limits too. Write each brief from scratch instead of
  forwarding it.
- Wait until the loop is over to write council's results table into the PR
  description, so members cannot read earlier scores during the loop.

## Ask why not higher

After a member returns its score, you can ask it plainly why it did not give a
higher score. Send this to the same member's session from the current round,
for example: "You gave this N/10. What keeps it from a higher score?" Here N is
the score that member just gave.

- Name only the member's own score from this round. Never name a target
  score, the gate, or a number to reach, and never ask "why not 9?" or
  anything else that points at the gate.
- Do not mention other members' scores or scores from earlier rounds.
- Ask the question the same way every time, whatever the score. Do not ask
  only the members who scored low, or members will learn where the bar is.
- Treat the answer as more findings for this round. It does not change the
  score. Only the `Score: N/10` line from the review counts.
- If the harness cannot send a message to a running or finished session,
  skip the follow-up. Do not start a new session to ask it, because that
  session has not seen the review.

## Member brief

Each member gets:

1. The scope: base, head, and how to get the diff (for example
   `git diff <merge-base>` plus `git status` for untracked files). Point them
   at the checkout; do not paste a stale copy of the diff.
2. What the change is for, in one or two sentences, and any decisions that
   were made on purpose.
3. From round 2 on: the earlier findings and what happened to each one (fixed,
   or rejected and why). Ask them to check the fixes and push back on
   rejections they disagree with. No scores.
4. The task: look adversarially for correctness bugs, regressions, missed edge
   cases, and design problems in the change. Each finding gives a location,
   the problem, a concrete failure case, and a severity. End with a line in
   exactly this form: `Score: N/10`.
5. The test policy below, word for word.

## Test policy

Tests are worth having when they are focused and have real impact. A test
that exists for coverage is waste: it costs time to write, read, run, and
maintain, and it protects nothing.

- Ask for a missing test only when you can name a realistic failure that the
  test would catch and nothing else catches today. The number of tests is
  never a finding, and neither is the coverage percentage.
- Flag low-value tests as findings, and say which ones to delete or merge:
  - tests that duplicate other tests,
  - tests of the language, framework, or a library rather than this code,
  - tests where mocks only check that other mocks were called,
  - tests of trivial getters, constants, or pass-through code,
  - snapshot or golden tests that nobody will read,
  - many cases that all exercise the same path.
- Count test bloat against the score, the same way you count bloat in the
  rest of the code.

## Each round

1. Before round 1, do council's setup: deal with outstanding PR comments, fix
   known issues, and run the relevant checks.
2. Run every member in parallel and collect what they return. Read the score
   from each `Score: N/10` line. A missing or unreadable score counts as a
   failed gate. Never invent a score. If you want to know what holds a score
   back, ask the member as "Ask why not higher" describes.
3. Check whether you are done:
   - **With a gate:** done when every member scored at least the gate in the
     same round.
   - **Without a gate:** done when every member is satisfied, as council
     defines it.
4. If you are not done, check each finding yourself. Fix the real ones. Reject
   the wrong ones and the scope creep, and write down why. Run the checks
   again, then start a new round.

   The test policy binds you too. Add a test only for a real failure case,
   and use the smallest test that would catch it. Never add tests to win back
   score. Deleting or merging low-value tests is a valid fix, including tests
   that earlier rounds added.

Rounds have no cap. If scores stop improving for two rounds in a row, and the
open findings are only ones you rejected or ones you cannot fix, stop. Tell the
user and ask how to proceed.

Do not commit or push fixes unless the user asked for that or this session
already commits as it works.

## Report

When the loop ends, report to the user:

- the number of rounds and council's per-member score table,
- the fixes you made,
- the findings you rejected, and why,
- anything still open.

You can mention the gate to the user here.

## Post to the PR

Post only when the loop passed: every member cleared the gate, or, without a
gate, every member was satisfied. If the loop stopped any other way, do not
post anything.

The PR is the one you reviewed: an open PR for the branch in scope, or the PR
the user named. If there is no PR, skip this section and give the table in the
reply only.

1. Follow council's rule and edit the PR description to add its results table.
2. Load `leaving-pr-comments` and post one top-level PR comment on the user's
   behalf, using its attribution and style. Do not open a review. The comment
   covers:
   - that the council passed, in how many rounds, and the commit it reviewed,
   - council's per-member score table,
   - the main fixes, in one line each,
   - rejected findings and why, in one line each,
   - anything still open.

   Council's rule against posting a comment applies to its table. It does not
   stop this summary.

   Confirm that GitHub returned the comment URL, and give it to the user.
3. Once the comment is posted, add the `ready-for-human` label to the PR. If
   the repo does not have that label yet, create it first. Then check that the
   PR shows the label. If posting the comment failed, do not add the label.

Leave the gate out of the comment and the description. A later self review of
the same PR would let members read it.
