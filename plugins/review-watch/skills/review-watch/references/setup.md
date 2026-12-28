# Set up a watch

One watch folder per repo. It holds the config, the memory of what was
reviewed, and the PR checkouts.

1. **Find what you can yourself.** `gh api user -q .login` gives the account the
   reviews will come from. It goes in `login`. Take the repo from the current
   checkout or the user's message. `jq`, `git` and the `leaving-pr-comments`
   skill (t3dotgg/tstack) must be installed, and `clone` must be a checkout
   whose `origin` is that repo.
2. **Ask the user** for whatever their message leaves open, in one go:
   - **Authority.** The watch posts reviews publicly under their name while
     they are away. `full` lets it approve, request changes, and dismiss its
     own outdated change requests. `comment` limits it to comments that name
     the verdict in the text. Never assume `full`.
   - **Council.** Default: Claude Opus and the latest GPT flagship, both at
     high effort. One member is fine. Ask what to do when a member is down:
     a named fallback, or continue without it.
   - **How often.** Default: every 30 minutes.
3. **Create the folder**, by default `~/work/<repo>-reviews`. Put it on disk,
   not in `/tmp`, because every open PR gets a full checkout there. Write
   `config.json`:

   ```json
   {
     "repo": "owner/name",
     "login": "octocat",
     "label": "ready-for-human",
     "clone": "~/work/name",
     "authority": "comment",
     "council": [
       { "name": "Claude Opus", "model": "latest Claude Opus", "effort": "high" },
       {
         "name": "GPT",
         "model": "latest GPT flagship",
         "effort": "high",
         "note": "Stay practical. Skip far-fetched edge cases.",
         "fallback": { "name": "Claude Sonnet", "model": "latest Claude Sonnet", "effort": "high" }
       }
     ],
     "houseRules": [],
     "include": [],
     "ignore": []
   }
   ```

   | Key | Meaning |
   | --- | --- |
   | `login` | The GitHub account the user agreed to post from. The watch stops if `gh` is signed in as anyone else. |
   | `clone` | An existing local clone whose `origin` is the repo. Checkouts are git worktrees of it. |
   | `council[].model` | A model name, or the exact provider target once you have resolved it. |
   | `council[].note` | Added to that member's task only. |
   | `houseRules` | Lines every member must follow, such as commands they may never run. |
   | `include` | Numbers of the user's own PRs to review anyway, for example one a colleague took over. |
   | `ignore` | Logins whose comments never count as activity, such as a review bot on a normal user account. |

4. **Try it.** Run `queue` from the folder and show the user what it lists.
   Setup is done when it exits 0. A long first list means councils on every
   tick until it is empty, so ask the user where to start. `seen N` skips a PR
   until it gets new commits.
5. **Schedule it** with whatever the harness has: a scheduled task bound to
   this thread in T3 Code, `/loop 30m` in Claude Code, an automation in Codex.
   Use one short prompt and leave the procedure to the skill:

   > Use the review-watch skill to run one tick in `<watch folder>`.

   With no scheduler, tell the user to say "review watch" when they want a
   tick.

If the folder already has a `state.json` from an earlier watch, keep it. The
heads in it stop the watch from reviewing those PRs again.
