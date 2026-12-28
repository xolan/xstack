#!/usr/bin/env bash
# Bookkeeping for the review-watch skill. Run it from the watch folder (the one with config.json).
# shellcheck disable=SC2016 # the $names in single quotes belong to jq and GraphQL
set -euo pipefail

usage() {
  cat <<'USAGE'
usage: review-watch.sh <command>     (run from the watch folder)
  queue            list labeled PRs that need a look; prints nothing when there are none
  prepare N        write pr-N/context.md and check the PR head out at pr-N/src
  brief N          read the scope from stdin, write pr-N/brief-<head>.md
  record N "note"  store the review just posted, with the head that was reviewed
  seen N           mark new comments as handled, or skip a PR that was never reviewed
  prune            remove checkouts of closed and merged PRs
USAGE
}
die() { echo "review-watch: $*" >&2; exit 1; }

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[ $# -ge 1 ] || { usage; exit 1; }
cmd=$1; shift
case $cmd in -h|--help|help) usage; exit 0 ;; esac

[ -f config.json ] || die "no config.json in $PWD (cd to the watch folder, or run setup)"
[ -f state.json ] || echo '{}' > state.json
repo=$(jq -er .repo config.json) || die "config.json has no repo"
label=$(jq -r '.label // "ready-for-human"' config.json)
clone=$(jq -er .clone config.json) || die "config.json has no clone"
clone=${clone/#\~/$HOME}

gh() { # stderr only when it fails, so hints do not flood the agent's context
  local err rc=0
  err=$(mktemp)
  command gh "$@" 2>"$err" || rc=$?
  [ "$rc" -eq 0 ] || cat "$err" >&2
  rm -f "$err"
  return "$rc"
}
need_pr() { [[ ${1:-} =~ ^[0-9]+$ ]] || die "$cmd needs a PR number"; }
whoami_gh() {
  local me want
  me=$(gh api user -q .login) || die "gh is not signed in"
  want=$(jq -r '.login // empty' config.json)
  [ -z "$want" ] || [ "$me" = "$want" ] || die "gh is signed in as $me, but this watch posts as $want"
  echo "$me"
}
list() { gh api --paginate "$1" | jq -s 'add // []'; }
council_out() { # is a council still reading pr-N/src? After 2 hours assume it died.
  [ -f "pr-$1/pending" ] && jq -e '(now - (.at | fromdate)) < 7200' "pr-$1/pending" >/dev/null
}
last_head() { jq -r --arg n "$1" '.[$n] // {} | select(.verdict != "SKIPPED") | .head // empty' state.json; }
save_state() { # jq args...
  jq "$@" state.json > state.json.tmp && mv state.json.tmp state.json
}

queue() {
  local me prs n head activity title last
  me=$(whoami_gh)
  # One query for everything. An inline comment or reply always belongs to a review, so
  # comments plus reviews cover all activity.
  prs=$(gh api graphql --paginate -f owner="${repo%/*}" -f name="${repo#*/}" -f label="$label" -f query='
    query($owner: String!, $name: String!, $label: String!, $endCursor: String) {
      repository(owner: $owner, name: $name) {
        pullRequests(states: OPEN, labels: [$label], first: 50, after: $endCursor) {
          pageInfo { hasNextPage endCursor }
          nodes {
            number title headRefOid author { login }
            comments(last: 50) { nodes { createdAt author { login __typename } } }
            reviews(last: 50) { nodes { submittedAt author { login __typename } } }
          }
        }
      }
    }') || die "could not list PRs"
  prs=$(jq -rs --arg me "$me" --slurpfile c config.json --slurpfile s state.json '
    .[].data.repository.pullRequests.nodes[]
    | select(.author.login != $me or (.number as $x | ($c[0].include // []) | index($x)))
    | ($s[0][.number | tostring].at // "") as $at
    | (.comments.nodes, .reviews.nodes) |= map(select(.author.login != $me and .author.__typename != "Bot"
        and (.author.login as $l | ($c[0].ignore // []) | index($l) | not)
        and ((.createdAt // .submittedAt // "") > $at)))
    | [.number, .headRefOid, (.comments.nodes + .reviews.nodes | length), .title] | @tsv' <<<"$prs")
  while IFS=$'\t' read -r n head activity title; do
    [ -n "$n" ] || continue
    last=$(last_head "$n")
    if council_out "$n"; then # even if the head has moved since
      echo "$n PENDING since $(jq -r .at "pr-$n/pending")  $title"
    elif jq -e --arg n "$n" --arg head "$head" '.[$n] | .verdict == "SKIPPED" and .head == $head' state.json >/dev/null; then :
    elif [ -z "$last" ]; then echo "$n NEW ${head:0:10}  $title"
    elif [ "$last" != "$head" ]; then echo "$n MOVED ${last:0:10}->${head:0:10}  $title"
    elif [ "$activity" -gt 0 ]; then echo "$n ACTIVITY $activity  $title"
    fi
  done <<<"$prs"
}

prepare() {
  need_pr "${1:-}"
  local n=$1 pr head base last at src was
  whoami_gh >/dev/null
  at=$(date -u +%Y-%m-%dT%H:%M:%SZ) # before any read, so a comment landing mid-review stays new
  pr=$(gh api "repos/$repo/pulls/$n") || die "could not read #$n"
  head=$(jq -r .head.sha <<<"$pr"); base=$(jq -r .base.ref <<<"$pr")
  last=$(last_head "$n")
  mkdir -p "pr-$n"; src=$PWD/pr-$n/src
  was=$(jq -r .head "pr-$n/pending" 2>/dev/null) || was=

  git -C "$clone" fetch -q origin "refs/pull/$n/head" "+refs/heads/$base:refs/remotes/origin/$base"
  # No hooks: with a committed hooks folder, a PR could run its own post-checkout here.
  if [ -e "$src" ]; then git -C "$src" -c core.hooksPath=/dev/null checkout -q --detach "$head"
  else
    git -C "$clone" worktree prune
    git -C "$clone" -c core.hooksPath=/dev/null worktree add -q --detach "$src" "$head"
  fi

  if [ -n "$last" ] && ! git -C "$clone" cat-file -e "$last" 2>/dev/null; then
    git -C "$clone" fetch -q origin "$last" 2>/dev/null || true
  fi

  {
    jq -r --arg at "$at" '"# PR #\(.number): \(.title)\n\nGathered \($at)\nAuthor: \(.user.login)\nBase: \(.base.ref)\nHead: \(.head.ref) @ \(.head.sha)\nMergeable: \(.mergeable_state)\n\n## Description\n\n\(.body // "")"' <<<"$pr"
    printf '\n## Reviews, oldest first\n\n'
    list "repos/$repo/pulls/$n/reviews" | jq -r '.[] | "### \(.user.login) \(.state) id=\(.id) commit=\((.commit_id // "-")[0:10]) at \(.submitted_at)\n\(.body)\n"'
    printf '\n## Inline comments, oldest first\n\n'
    list "repos/$repo/pulls/$n/comments" | jq -r '.[] | "### \(.user.login) id=\(.id) reply_to=\(.in_reply_to_id // "-") \(.path):\(.line // .original_line) at \(.created_at)\n\(.body)\n"'
    printf '\n## PR comments, oldest first\n\n'
    list "repos/$repo/issues/$n/comments" | jq -r '.[] | "### \(.user.login) at \(.created_at)\n\(.body)\n"'
    printf '\n## Checks on the head\n\n'
    gh pr view "$n" -R "$repo" --json statusCheckRollup \
      | jq -r '(.statusCheckRollup // [])[] | "- \(.name // .context): \(if (.conclusion // "") != "" then .conclusion else (.state // .status) end) \(.detailsUrl // .targetUrl // "")"' | sort -u
    if [ -n "$last" ] && [ "$last" != "$head" ]; then
      printf '\n## Commits since the last reviewed head %s\n\n' "$last"
      if git -C "$src" merge-base --is-ancestor "$last" "$head" 2>/dev/null; then
        git -C "$src" log --oneline "$last..$head" "^origin/$base"
      else
        echo "The branch was rewritten. Compare with: git range-diff origin/$base $last $head"
      fi
    fi
  } > "pr-$n/context.md" # no "|| die" here: it would switch off set -e inside the block

  jq -n --arg head "$head" --arg base "$base" --arg at "$at" '{head: $head, base: $base, at: $at}' > "pr-$n/pending"
  echo "#$n by $(jq -r .user.login <<<"$pr"): $(jq -r .title <<<"$pr")"
  echo "head     $head"
  echo "base     origin/$base"
  echo "last     ${last:-never reviewed}"
  if [ -n "$was" ] && [ "$was" != "$head" ]; then echo "was      $was (the head at the previous prepare)"; fi
  echo "context  $PWD/pr-$n/context.md"
  echo "src      $src"
  git -C "$src" diff --shortstat "origin/$base...HEAD"
}

brief() {
  need_pr "${1:-}"
  local n=$1 head out
  [ -f "pr-$n/pending" ] || die "run prepare $n first"
  head=$(jq -r .head "pr-$n/pending"); out=$PWD/pr-$n/brief-${head:0:10}.md
  jq -Rrs --rawfile t "$here/../references/brief.md" --slurpfile c config.json \
    --arg n "$n" --arg head "$head" --arg base "$(jq -r .base "pr-$n/pending")" --arg dir "$PWD/pr-$n" '
      . as $scope
      | if ($scope | test("\\S")) then . else error("the scope on stdin is empty") end
      | def fill($k; $v): split("{\($k)}") | join($v);
      $t | fill("N"; $n) | fill("HEAD"; $head) | fill("BASE"; $base) | fill("DIR"; $dir)
      | fill("RULES"; ($c[0].houseRules // []) | map("- \(.)") | join("\n"))
      | fill("SCOPE"; $scope)' > "$out.tmp" || { rm -f "$out.tmp"; die "no brief written"; }
  mv "$out.tmp" "$out"
  echo "$out"
}

record() {
  need_pr "${1:-}"
  local n=$1 note=${2:-} me at head reviews review
  [ -f "pr-$n/pending" ] || die "run prepare $n first"
  me=$(whoami_gh); at=$(jq -r .at "pr-$n/pending")
  head=$(git -C "pr-$n/src" rev-parse HEAD)
  reviews=$(list "repos/$repo/pulls/$n/reviews") || die "could not read the reviews of #$n; run record again"
  # An inline reply also shows up as a review, but with an empty body.
  review=$(jq -e --arg me "$me" --arg at "$at" --arg head "$head" \
    'map(select(.user.login == $me and .commit_id == $head and (.submitted_at // "") >= $at and (.body // "") != "")) | last // empty' <<<"$reviews") \
    || die "no review by $me of #$n at ${head:0:10} since $at; nothing recorded"
  save_state --arg n "$n" --arg head "$head" --arg at "$at" --arg note "$note" --argjson r "$review" \
    '.[$n] = {head: $head, verdict: $r.state, review: $r.id, at: $at, url: $r.html_url, note: $note}'
  rm "pr-$n/pending"
  jq -r --arg n "$n" --arg head "${head:0:10}" --arg note "$note" --arg day "$(date +%F)" \
    '"- \($day) #\($n) \($head) \(.state) \(.html_url) \($note)"' <<<"$review" | tee -a log.md
}

seen() {
  need_pr "${1:-}"
  local n=$1 at head
  at=$(jq -r .at "pr-$n/pending" 2>/dev/null) || at=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  head=$(jq -r --arg n "$n" '.[$n].head // empty' state.json)
  [ -n "$head" ] || head=$(gh api "repos/$repo/pulls/$n" -q .head.sha) || die "could not read #$n"
  save_state --arg n "$n" --arg at "$at" --arg head "$head" \
    '.[$n] = ({verdict: "SKIPPED"} + .[$n] + {head: $head, at: $at})'
  rm -f "pr-$n/pending"
}

prune() {
  local src n state
  for src in pr-*/src; do
    [ -e "$src" ] || continue
    n=${src#pr-}; n=${n%/src}
    council_out "$n" && continue
    state=$(gh pr view "$n" -R "$repo" --json state -q .state) || die "could not read #$n"
    case $state in CLOSED|MERGED)
      git -C "$clone" worktree remove --force "$PWD/$src"
      rm -f "pr-$n/pending"; echo "removed the checkout of #$n ($state)" ;;
    esac
  done
}

case $cmd in
  queue|prepare|brief|record|seen|prune) "$cmd" "$@" ;;
  *) usage; exit 1 ;;
esac
