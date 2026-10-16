#!/usr/bin/env bash
# session.sh — the collaboration mechanics, so nobody (human or Claude) does them by hand. See COLLABORATION.md.
#
#   session.sh start <slug> "<intent>"     new worktree ../<SLUG>-<slug> on branch <you>/<slug>, from origin/<BASE>
#   session.sh note "<intent>"             change what this session says it is doing (no commit)
#   session.sh save                        push your session branch (backup / visibility); <BASE> untouched
#   session.sh status [--hook]             live sessions, sprint lock, flagged issues/PRs, roadmap status, leftovers
#   session.sh flush [--pr] [--human-ok "<who>"]   rebase on origin/<BASE>, then fast-forward <BASE> (or open a PR)
#   session.sh end [--keep] [--handoff "<text>"]   check nothing is unflushed, remove worktree + branches + session ref
#   session.sh cleanup [--remote]          remove merged leftovers on this machine (--remote: your stale merged branches)
#   session.sh lock show | take "<sprint>" "<action>" | release
#
# Global option: -C <dir> runs as if started in <dir> (any checkout of the repo).
# Live sessions are the remote branches named <person>/<slug>; their intent lives in refs/sessions/<person>/<slug>.
# <BASE> is BASE in coordination/collab.conf (default main); no other shared branch is ever touched.
# Nothing here commits to <BASE> except flush (your commits) and lock take/release (the lock file).
set -euo pipefail

die()  { echo "session: $*" >&2; exit 1; }
info() { echo "session: $*"; }
with_timeout() { local s=$1; shift; if timeout --version >/dev/null 2>&1; then timeout "$s" "$@"; else "$@"; fi; }

[ "${1:-}" = "-C" ] && { cd "${2:?-C needs a directory}"; shift 2; }
CMD=${1:-help}; shift || true

git rev-parse --git-dir >/dev/null 2>&1 || die "not inside a git repo"
TOP=$(git rev-parse --show-toplevel)
MAIN_ROOT=$(dirname "$(cd "$(git rev-parse --git-common-dir)" && pwd)")

# ---- config (coordination/collab.conf, written by the template's install.sh) ----------------------------
PROJECT= SLUG= REPO= BASE=main PEOPLE= ADR_DIR=docs/adr ADR_LOG= MIGRATIONS_DIR= ALWAYS_READ= HUMAN_ONLY= STALE_HOURS=24
CONF="$TOP/coordination/collab.conf"; [ -f "$CONF" ] || CONF="$MAIN_ROOT/coordination/collab.conf"
if [ -f "$CONF" ]; then
  while IFS='=' read -r k v; do
    case "$k" in PROJECT|SLUG|REPO|BASE|PEOPLE|ADR_DIR|ADR_LOG|MIGRATIONS_DIR|ALWAYS_READ|HUMAN_ONLY|STALE_HOURS) printf -v "$k" '%s' "$v";; esac
  done < <(grep -E '^[A-Z_]+=' "$CONF")
fi
[ -n "$BASE" ] || BASE=main
[ -n "$SLUG" ] || SLUG=$(basename "$MAIN_ROOT")
[ -n "$PROJECT" ] || PROJECT=$SLUG

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed 's/^ *//; s/ *$//' | tr ' ' '-'; }
people_slugs() { local IFS=','; for p in $PEOPLE; do lower "$p"; echo; done | grep -v '^$' || true; }
is_session_branch() {  # <person>/<slug> of one of PEOPLE (any <x>/<y> when PEOPLE is unset); never BASE
  case "$1" in "$BASE"|HEAD|*/HEAD|"") return 1;; */*) ;; *) return 1;; esac
  [ -z "$PEOPLE" ] || people_slugs | grep -qx "${1%%/*}"
}
whoami_collab() {
  local n
  n=${COLLAB_NAME:-$(git config collab.name 2>/dev/null || true)}
  [ -n "$n" ] || n=$(git config user.name 2>/dev/null | awk '{print $1}')
  n=$(lower "$n")
  [ -n "$n" ] || return 1
  if [ -n "$PEOPLE" ] && ! people_slugs | grep -qx "$n"; then return 2; fi
  printf '%s' "$n"
}
need_me() {
  ME=$(whoami_collab) || case $? in
    2) die "'$(lower "${COLLAB_NAME:-$(git config collab.name || git config user.name | awk '{print $1}')}")' is not one of: $(people_slugs | tr '\n' ' ')— set yours: git config --global collab.name <name>";;
    *) die "who are you? git config --global collab.name <name>   (one of: $(people_slugs | tr '\n' ' '))";;
  esac
}

fetch() {  # branches + session refs, pruned; quiet; returns non-zero when offline
  with_timeout 20 git fetch -q --prune origin '+refs/heads/*:refs/remotes/origin/*' \
    '+refs/sessions/*:refs/remotes/origin-sessions/*' 2>/dev/null
}
branch_now() { git symbolic-ref --short -q HEAD || true; }
in_session() {  # sets BRANCH, SESSION_SLUG; dies unless this is one of your session worktrees
  need_me
  BRANCH=$(branch_now)
  [ "$TOP" != "$MAIN_ROOT" ] || die "this is the main checkout — run this inside a session worktree (session.sh start <slug> \"<intent>\")"
  case "$BRANCH" in "$ME"/*) SESSION_SLUG=${BRANCH#"$ME"/};; *) die "branch '$BRANCH' is not one of your sessions ($ME/<slug>)";; esac
}
empty_tree() { git hash-object -t tree /dev/null; }
set_intent() {  # set_intent <branch> <text>
  local obj; obj=$(printf '%s\n' "$2" | git commit-tree "$(empty_tree)")
  git push -q --force origin "$obj:refs/sessions/$1" 2>/dev/null || info "(could not publish the session note — offline?)"
}
is_human_only() {  # is_human_only <path>
  local f=$1 g
  for g in $HUMAN_ONLY; do
    # shellcheck disable=SC2254
    case "$f" in $g) return 0;; esac
  done
  return 1
}
is_merged() { git merge-base --is-ancestor "$1" origin/$BASE 2>/dev/null; }
roadmap_status() {
  git show "origin/$BASE:ROADMAP.md" 2>/dev/null | awk '
    /^## Status/ {f=1; next}  f && /^## / {exit}
    f && /<!--/ {c=1}  f && !c && NF {print}  f && /-->/ {c=0}' | head -20
}

# ---- commands --------------------------------------------------------------------------------------------
cmd_start() {
  local slug=${1:-} intent=${2:-}
  [ -n "$slug" ] && [ -n "$intent" ] || die 'usage: session.sh start <slug> "<what this session is for>"'
  printf '%s' "$slug" | grep -Eq '^[a-z0-9][a-z0-9-]*$' || die "slug must be kebab-case (a-z, 0-9, -)"
  need_me
  local branch="$ME/$slug" wt
  wt="$(dirname "$MAIN_ROOT")/$SLUG-$slug"
  fetch || die "cannot reach origin — sessions need the remote"
  git rev-parse --verify -q origin/$BASE >/dev/null || die "origin/$BASE does not exist — push $BASE first"
  git show-ref -q --verify "refs/heads/$branch" && die "local branch $branch exists — pick another slug (or session.sh cleanup)"
  git show-ref -q --verify "refs/remotes/origin/$branch" && die "$branch is live on origin — pick another slug"
  [ -e "$wt" ] && die "$wt already exists — pick another slug (or session.sh cleanup)"
  git worktree add -q --no-track -b "$branch" "$wt" origin/$BASE
  git -C "$wt" push -q -u origin "$branch" 2>/dev/null || die "could not push $branch"
  set_intent "$branch" "$intent"
  info "started $branch — $intent"
  echo "WT=$wt"
  echo "Work ONLY in $wt from now on (absolute paths). Flush with: $wt/scripts/collab/session.sh flush"
}

cmd_note() {
  local intent=${1:-}; [ -n "$intent" ] || die 'usage: session.sh note "<what this session is doing now>"'
  in_session; set_intent "$BRANCH" "$intent"; info "$BRANCH — $intent"
}

cmd_save() {
  in_session
  git push -q --force-with-lease origin "HEAD:refs/heads/$BRANCH" 2>/dev/null || die "could not push $BRANCH"
  info "saved $BRANCH — $(git rev-list --count origin/$BASE..HEAD) commit(s) ahead of $BASE; $BASE untouched"
}

cmd_status() {
  local hook=0; [ "${1:-}" = "--hook" ] && hook=1
  local me; me=$(whoami_collab) || me=
  [ $hook -eq 1 ] && echo "## Collaboration status — $PROJECT (you: ${me:-unknown — git config --global collab.name <name>})"
  fetch || echo "(offline — last known state)"
  echo "Live sessions:"
  local any=0 b owner ahead intent idate tdate last now age stale files
  now=$(date +%s)
  while IFS= read -r b; do
    is_session_branch "$b" || continue
    any=1; owner=${b%%/*}
    ahead=$(git rev-list --count "origin/$BASE..origin/$b" 2>/dev/null || echo "?")
    tdate=$(git log -1 --format=%ct "origin/$b" 2>/dev/null || echo 0)
    intent=$(git log -1 --format=%s "refs/remotes/origin-sessions/$b" 2>/dev/null || echo "(no note)")
    idate=$(git log -1 --format=%ct "refs/remotes/origin-sessions/$b" 2>/dev/null || echo 0)
    last=$(( tdate > idate ? tdate : idate )); age=$(( (now - last) / 3600 ))
    stale=""; [ "$age" -ge "$STALE_HOURS" ] && stale=" STALE(${age}h)"
    files=$(git diff --name-only "origin/$BASE...origin/$b" 2>/dev/null | head -4 | tr '\n' ' ' || true)
    printf '  %-28s %s · +%s unmerged%s · "%s"%s\n' "$b" "$( [ "$owner" = "$me" ] && echo "(you)" || echo "($owner)")" \
      "$ahead" "$stale" "$intent" "${files:+ · touching: $files}"
  done < <(git for-each-ref --format='%(refname:strip=3)' refs/remotes/origin/)
  [ $any -eq 1 ] || echo "  (none)"
  local lock; lock=$(git show origin/$BASE:coordination/sprint-active.lock 2>/dev/null | tr '\n' ' ' || true)
  echo "Sprint lock: ${lock:-free}"
  if command -v gh >/dev/null 2>&1; then
    local flagged="" gh_ok=1
    with_timeout 10 gh repo view --json name >/dev/null 2>&1 || gh_ok=0
    [ $gh_ok -eq 1 ] && flagged=$(with_timeout 15 gh issue list --state open --limit 100 --json number,title,labels --jq '.[]
      | select([.labels[].name] | any(. == "blocker" or . == "urgent" or . == "needs-human" or . == "handoff"))
      | "  issue #\(.number) [\([.labels[].name] | join(","))] \(.title)"' 2>/dev/null || true)
    [ $gh_ok -eq 1 ] && flagged+=$(with_timeout 15 gh pr list --state open --limit 50 --json number,title,labels,headRefName --jq '.[]
      | "\n  PR #\(.number) [\([.labels[].name] | join(","))] \(.headRefName): \(.title)"' 2>/dev/null || true)
    echo "Flagged issues / open PRs:"
    if [ $gh_ok -eq 0 ]; then echo "  (gh can't reach this repo — not checked)"
    elif [ -n "$(printf '%s' "$flagged" | tr -d '[:space:]')" ]; then printf '%s\n' "$flagged" | grep -v '^$' | head -15
    else echo "  (none)"; fi
  fi
  local rs; rs=$(roadmap_status || true)
  [ -n "$rs" ] && { echo "Roadmap status (ROADMAP.md, top):"; printf '%s\n' "$rs" | sed 's/^/  /'; }
  local left=""; while IFS= read -r line; do left+="  $line"$'\n'; done < <(leftovers)
  [ -n "$left" ] && { echo "Leftovers on this machine (session.sh cleanup):"; printf '%s' "$left"; }
  if [ $hook -eq 1 ]; then
    echo
    echo "Before editing anything: scripts/collab/session.sh start <slug> \"<what this session is for>\" (coordination/starter-prompt.md)."
  fi
  return 0
}

leftovers() {  # prints one line per removable leftover on this machine
  local path= br= line
  while IFS= read -r line; do
    case "$line" in
      worktree\ *) path=${line#worktree }; br=;;
      branch\ *) br=${line#branch refs/heads/};;
      detached) br="(detached)";;
      "") if [ -n "$path" ] && [ "$path" != "$MAIN_ROOT" ]; then
            local tip; tip=$(git -C "$path" rev-parse HEAD 2>/dev/null || true)
            if [ -n "$tip" ] && is_merged "$tip" && [ -z "$(git -C "$path" status --porcelain 2>/dev/null)" ]; then
              if [ "$br" = "(detached)" ] || ! git show-ref -q --verify "refs/remotes/origin/$br"; then echo "worktree $path ($br, merged, remote gone)"; fi
            fi
          fi; path=;;
    esac
  done < <(git worktree list --porcelain; echo)
  local b used
  used=$(git worktree list --porcelain | sed -n 's#^branch refs/heads/##p')
  while IFS= read -r b; do
    is_session_branch "$b" || continue
    printf '%s\n' "$used" | grep -qx "$b" && continue
    git show-ref -q --verify "refs/remotes/origin/$b" && continue
    is_merged "$b" && echo "branch $b (merged, no worktree, remote gone)"
  done < <(git for-each-ref --format='%(refname:strip=2)' refs/heads/)
}

open_pr() {
  local why=$1
  git push -q --force-with-lease origin "HEAD:refs/heads/$BRANCH" 2>/dev/null || die "could not push $BRANCH"
  if ! command -v gh >/dev/null 2>&1; then
    info "$why — pushed $BRANCH; open a PR for it by hand (gh not installed). $BASE is unchanged."; exit 3
  fi
  if ! with_timeout 10 gh repo view --json name >/dev/null 2>&1; then
    info "$why — pushed $BRANCH, but gh can't reach this repo: open the PR by hand. $BASE is unchanged."; exit 3
  fi
  local url
  url=$(gh pr view "$BRANCH" --json url,state --jq 'select(.state=="OPEN") | .url' 2>/dev/null || true)
  if [ -z "$url" ]; then
    local body
    body="$(git log --format='- %s' origin/$BASE..HEAD)"$'\n\n'"$why. Opened by \`session.sh flush\`."
    url=$(gh pr create --head "$BRANCH" --base "$BASE" --title "$(git log -1 --format=%s)" --body "$body" --label needs-human 2>/dev/null \
       || gh pr create --head "$BRANCH" --base "$BASE" --title "$(git log -1 --format=%s)" --body "$body" 2>/dev/null) \
       || { info "$why — pushed $BRANCH, but the PR could not be created: open it by hand. $BASE is unchanged."; exit 3; }
  fi
  info "$why — PR: $url"
  info "announce it; it merges when another collaborator approves (or the owner OKs it in chat → flush --human-ok \"<name>\")."
  exit 3
}

cmd_flush() {
  local pr=0 ok_by=""
  while [ $# -gt 0 ]; do case "$1" in --pr) pr=1; shift;; --human-ok) ok_by=${2:?--human-ok needs a name}; shift 2;; *) die "flush: unknown option $1";; esac; done
  in_session
  [ -z "$(git status --porcelain)" ] || die "uncommitted changes — commit them first (flush only moves commits)"
  fetch || die "cannot reach origin"
  git rebase -q origin/$BASE || die "rebase conflict — resolve, 'git rebase --continue', then flush again (or 'git rebase --abort'). Unclear intent? Ask the human."
  local n; n=$(git rev-list --count origin/$BASE..HEAD)
  if [ "$n" -eq 0 ]; then git push -q --force-with-lease origin "HEAD:refs/heads/$BRANCH" 2>/dev/null || true; info "nothing to flush (in sync with $BASE)"; return 0; fi
  local hits="" f
  while IFS= read -r f; do is_human_only "$f" && hits+="$f "; done < <(git diff --name-only origin/$BASE..HEAD)
  if [ -n "$hits" ] && [ -z "$ok_by" ]; then open_pr "human-only files changed: $hits"; fi
  [ $pr -eq 1 ] && [ -z "$ok_by" ] && open_pr "review requested"
  if [ -n "$hits" ] && [ -n "$ok_by" ]; then
    git commit -q --amend --no-edit --trailer "Approved-by: $ok_by" && info "human-only change approved by $ok_by (trailer added)"
  fi
  local i
  for i in 1 2 3 4 5; do
    if git push -q origin "HEAD:$BASE" 2>/dev/null; then
      git push -q --force-with-lease origin "HEAD:refs/heads/$BRANCH" 2>/dev/null || true
      info "landed $n commit(s) on $BASE @ $(git rev-parse --short HEAD)"; return 0
    fi
    info "$BASE moved — rebasing again ($i/5)"
    fetch || die "cannot reach origin"
    git rebase -q origin/$BASE || die "rebase conflict — resolve, 'git rebase --continue', then flush again"
  done
  die "$BASE kept moving — try flush again in a minute"
}

cmd_end() {
  local keep=0 handoff=""
  while [ $# -gt 0 ]; do case "$1" in --keep) keep=1; shift;; --handoff) handoff=${2:?--handoff needs text}; shift 2;; *) die "end: unknown option $1";; esac; done
  in_session
  [ -z "$(git status --porcelain)" ] || die "uncommitted changes — commit + flush first"
  fetch || die "cannot reach origin"
  local n; n=$(git rev-list --count origin/$BASE..HEAD)
  [ "$n" -eq 0 ] || die "$n commit(s) not on $BASE yet — flush first (an open PR? wait for it, or end --keep)"
  if [ -n "$handoff" ]; then
    if command -v gh >/dev/null 2>&1 && url=$(gh issue create --label handoff --title "Handoff: $BRANCH — $(printf '%s' "$handoff" | head -1 | cut -c1-60)" \
         --body "$handoff"$'\n\n'"Recent $BASE: "$'\n'"$(git log --oneline -5 origin/$BASE)" 2>/dev/null); then
      info "handoff filed: $url"
    else
      info "could not file the handoff issue — put this in the next session's prompt or ROADMAP.md:"; echo "  $handoff"
    fi
  fi
  git push -q origin --delete "refs/sessions/$BRANCH" 2>/dev/null || true
  if [ $keep -eq 1 ]; then info "kept $BRANCH and $TOP (session note removed)"; return 0; fi
  local wt=$TOP
  cd "$MAIN_ROOT"
  git worktree remove "$wt"
  git push -q origin --delete "$BRANCH" 2>/dev/null || true
  fetch || true
  is_merged "$BRANCH" && git branch -q -D "$BRANCH"
  info "ended $BRANCH — worktree, branch, remote branch and session note removed. cd $MAIN_ROOT"
}

cmd_cleanup() {
  local remote=0; [ "${1:-}" = "--remote" ] && remote=1
  fetch || die "cannot reach origin"
  local line kind rest
  while IFS= read -r line; do
    kind=${line%% *}; rest=${line#* }
    case "$kind" in
      worktree) local p=${rest%% (*} wb=${rest#* (}; wb=${wb%%,*}
                git worktree remove "$p" && info "removed worktree $p"
                if [ "$wb" != "(detached)" ] && is_merged "$wb" && ! git show-ref -q --verify "refs/remotes/origin/$wb"; then
                  git branch -q -D "$wb" && info "deleted local branch $wb"; fi;;
      branch)   local b=${rest%% (*}; git branch -q -D "$b" && info "deleted local branch $b";;
    esac
  done < <(leftovers)
  git worktree prune
  if [ $remote -eq 1 ]; then
    need_me
    local b now last; now=$(date +%s)
    while IFS= read -r b; do
      case "$b" in "$ME"/*) ;; *) continue;; esac
      is_merged "origin/$b" || continue
      last=$(git log -1 --format=%ct "origin/$b"); [ $(( (now - last) / 3600 )) -ge "$STALE_HOURS" ] || continue
      git worktree list --porcelain | grep -qx "branch refs/heads/$b" && continue
      git push -q origin --delete "$b" "refs/sessions/$b" 2>/dev/null || git push -q origin --delete "$b" 2>/dev/null || true
      info "deleted your stale merged remote branch $b"
    done < <(git for-each-ref --format='%(refname:strip=3)' refs/remotes/origin/)
    while IFS= read -r b; do
      case "$b" in "$ME"/*) ;; *) continue;; esac
      git show-ref -q --verify "refs/remotes/origin/$b" && continue
      git push -q origin --delete "refs/sessions/$b" 2>/dev/null && info "deleted orphan session note $b"
    done < <(git for-each-ref --format='%(refname:strip=3)' refs/remotes/origin-sessions/)
    local others; others=$(git for-each-ref --format='%(refname:strip=3)' refs/remotes/origin/ | while IFS= read -r b; do
      is_session_branch "$b" && [ "${b%%/*}" != "$ME" ] && echo "$b"; done || true)
    [ -n "$others" ] && info "other people's branches are theirs to clean: $(printf '%s' "$others" | tr '\n' ' ')"
  fi
  info "cleanup done"
}

cmd_lock() {
  local sub=${1:-show}; shift || true
  case "$sub" in
    show) fetch || true; git show origin/$BASE:coordination/sprint-active.lock 2>/dev/null || echo "free";;
    take)
      local sprint=${1:?usage: lock take \"<sprint>\" \"<action>\"} action=${2:?usage: lock take \"<sprint>\" \"<action>\"}
      in_session; fetch || die "cannot reach origin"
      git show origin/$BASE:coordination/sprint-active.lock >/dev/null 2>&1 && die "lock is held: $(git show origin/$BASE:coordination/sprint-active.lock | tr '\n' ' ')"
      [ -z "$(git status --porcelain)" ] || die "commit your work first"
      git rebase -q origin/$BASE
      printf 'Sprint: %s\nAction: %s\nHeld by: %s\nSince: %s\nNotes:\n' "$sprint" "$action" "$ME" "$(date '+%Y-%m-%d %H:%M %Z')" > coordination/sprint-active.lock
      git add coordination/sprint-active.lock && git commit -q -m "coord: take sprint-active lock — $action"
      cmd_flush;;
    release)
      in_session; fetch || die "cannot reach origin"; git rebase -q origin/$BASE
      [ -e coordination/sprint-active.lock ] || die "the lock is not held"
      grep -q "^Held by: $ME$" coordination/sprint-active.lock || die "the lock is held by someone else: $(tr '\n' ' ' < coordination/sprint-active.lock)"
      git rm -q coordination/sprint-active.lock && git commit -q -m "coord: release sprint-active lock"
      cmd_flush;;
    *) die "usage: session.sh lock show | take \"<sprint>\" \"<action>\" | release";;
  esac
}

case "$CMD" in
  start) cmd_start "$@";; note) cmd_note "$@";; save) cmd_save;; flush) cmd_flush "$@";; end) cmd_end "$@";;
  cleanup) cmd_cleanup "$@";; lock) cmd_lock "$@";;
  status) if [ "${1:-}" = "--hook" ]; then cmd_status --hook 2>/dev/null || true; exit 0; else cmd_status "$@"; fi;;
  help|-h|--help) sed -n '2,16p' "$0";;
  *) die "unknown command '$CMD' — try: session.sh help";;
esac
