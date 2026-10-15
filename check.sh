#!/usr/bin/env bash
# Check that a repo's collaboration setup is complete and plug-and-play.
#   ./check.sh <repo-dir>        exit 1 on any FAIL; WARNs are advisory.
set -uo pipefail
T=${1:?usage: check.sh <repo-dir>}
T=$(cd "$T" && pwd)
fails=0 warns=0
ok()   { echo "  ok    $*"; }
fail() { echo "  FAIL  $*"; fails=$((fails+1)); }
warn() { echo "  WARN  $*"; warns=$((warns+1)); }

echo "== required files"
for f in COLLABORATION.md CLAUDE.md CONTEXT.md ROADMAP.md \
         coordination/CLAUDE-collab.md coordination/starter-prompt.md coordination/branch-protocol.md \
         coordination/pr-review-protocol.md coordination/sprint-process.md coordination/_dor-template.md \
         coordination/_session-marker.md coordination/sessions; do
  [ -e "$T/$f" ] && ok "$f" || fail "missing $f"
done
grep -q 'coordination/CLAUDE-collab.md' "$T/CLAUDE.md" 2>/dev/null && ok "CLAUDE.md points at the collab rules" \
  || fail "CLAUDE.md does not import coordination/CLAUDE-collab.md"

echo "== unfilled template placeholders"
hits=$(grep -rn --include='*.md' --include='*.json' --include='*.sh' -E '\{\{[A-Z_]+\}\}' "$T" \
       --exclude-dir=node_modules --exclude-dir=.git 2>/dev/null | grep -v '_person-file.md' || true)
[ -z "$hits" ] && ok "no {{PLACEHOLDER}} left" || { fail "placeholders left:"; echo "$hits" | sed 's/^/        /'; }

echo "== relative links in the collab docs resolve"
lf=$fails
for f in "$T"/COLLABORATION.md "$T"/coordination/*.md "$T"/FEATURES.md "$T"/INFRASTRUCTURE.md; do
  [ -f "$f" ] || continue
  d=$(dirname "$f")
  # strip fenced code blocks, then pull ](target) links that are relative paths
  while IFS= read -r link; do
    p=${link%%#*}; [ -z "$p" ] && continue
    [ -e "$d/$p" ] || fail "${f#$T/}: broken link → $link"
  done < <(awk '/^```/{c=!c; next} !c' "$f" | grep -oE '\]\([^)#:]+(#[^)]*)?\)' | sed -E 's/^\]\(//; s/\)$//' \
           | grep -vE '^(https?|mailto):|^<|^…$|^\.\.\.$' || true)
done
[ $fails -eq $lf ] && ok "all relative links resolve"

echo "== install config (coordination/collab.conf)"
if [ -f "$T/coordination/collab.conf" ]; then
  ok "collab.conf present"
  ALWAYS_READ=$(sed -n 's/^ALWAYS_READ=//p' "$T/coordination/collab.conf")
  IFS=',' read -r -a A <<< "$ALWAYS_READ"
  for f in ${A[@]+"${A[@]}"}; do f=$(printf '%s' "$f" | sed 's/^ *//; s/ *$//'); [ -z "$f" ] && continue
    [ -e "$T/$f" ] && ok "always-read doc $f exists" || warn "always-read doc $f does not exist yet (sessions are told to read it)"; done
  ADR=$(sed -n 's/^ADR_DIR=//p' "$T/coordination/collab.conf")
  [ -f "$T/$ADR/0000-template.md" ] && ok "ADR template in $ADR/" || fail "no $ADR/0000-template.md"
else
  warn "no coordination/collab.conf (installed by hand?) — config checks skipped"
fi

echo "== settings"
if [ -f "$T/.claude/settings.json" ]; then
  if command -v python3 >/dev/null; then
    python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$T/.claude/settings.json" 2>/dev/null \
      && ok ".claude/settings.json is valid JSON" || fail ".claude/settings.json is not valid JSON"
  fi
  grep -q '"deny"' "$T/.claude/settings.json" && ok "force-push deny rules present" \
    || warn ".claude/settings.json has no deny rules (force-push to main is not blocked)"
else
  warn "no .claude/settings.json (Claude will prompt for every git command)"
fi

echo "== git state"
if git -C "$T" rev-parse --verify -q origin/main >/dev/null; then ok "origin/main exists (worktrees branch from it)"
else fail "no origin/main — commit + push the install first; Step 1's 'git worktree add … origin/main' needs it"; fi
stale=$(find "$T/coordination/sessions" -name '*.md' -mtime +2 2>/dev/null || true)
[ -z "$stale" ] && ok "no session markers older than 2 days" || { warn "stale session markers (clean up or confirm live):"; echo "$stale" | sed "s#^$T/#        #"; }
[ -e "$T/coordination/sprint-active.lock" ] && warn "coordination/sprint-active.lock is held: $(tr '\n' ' ' < "$T/coordination/sprint-active.lock")"

echo "== GitHub labels"
if command -v gh >/dev/null && repo=$(cd "$T" && gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null); then
  have=$(gh label list --repo "$repo" --limit 200 --json name --jq '.[].name' 2>/dev/null)
  for l in followup blocker urgent needs-human ci-failing skip-auto-review; do
    grep -qx "$l" <<< "$have" && ok "label $l" || warn "label $l missing — run scripts/collab/labels.sh"
  done
else
  warn "gh not available or repo not on GitHub — labels not checked"
fi

echo
echo "check: $fails FAIL, $warns WARN"
[ $fails -eq 0 ]
