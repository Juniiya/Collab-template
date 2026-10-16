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
kb()   { echo $(( ($(wc -c < "$1") + 1023) / 1024 )); }

echo "== required files"
for f in COLLABORATION.md CLAUDE.md CONTEXT.md ROADMAP.md coordination/collab.conf \
         coordination/CLAUDE-collab.md coordination/starter-prompt.md coordination/sprint-process.md \
         coordination/_dor-lite.md coordination/_dor-template.md scripts/collab/session.sh scripts/collab/labels.sh; do
  [ -e "$T/$f" ] && ok "$f" || fail "missing $f"
done
[ -x "$T/scripts/collab/session.sh" ] && ok "session.sh is executable" || fail "scripts/collab/session.sh is not executable (chmod +x)"
grep -q '^@coordination/CLAUDE-collab.md' "$T/CLAUDE.md" 2>/dev/null && ok "CLAUDE.md imports the collab loop" \
  || fail "CLAUDE.md has no line '@coordination/CLAUDE-collab.md'"

echo "== unfilled template placeholders"
hits=$(grep -rn --include='*.md' --include='*.json' --include='*.sh' --include='*.conf' -E '\{\{[A-Z_]+\}\}' "$T" \
       --exclude-dir=node_modules --exclude-dir=.git 2>/dev/null || true)
[ -z "$hits" ] && ok "no {{PLACEHOLDER}} left" || { fail "placeholders left:"; echo "$hits" | sed 's/^/        /'; }

echo "== relative links in the collab docs resolve"
lf=$fails
for f in "$T"/COLLABORATION.md "$T"/coordination/*.md "$T"/coordination/optional/*.md "$T"/FEATURES.md "$T"/INFRASTRUCTURE.md; do
  [ -f "$f" ] || continue
  d=$(dirname "$f")
  while IFS= read -r link; do
    p=${link%%#*}; [ -z "$p" ] && continue
    [ -e "$d/$p" ] || fail "${f#$T/}: broken link → $link"
  done < <(awk '/^```/{c=!c; next} !c' "$f" | grep -oE '\]\([^)#:]+(#[^)]*)?\)' | sed -E 's/^\]\(//; s/\)$//' \
           | grep -vE '^(https?|mailto):|^<|^…$|^\.\.\.$' || true)
done
[ $fails -eq $lf ] && ok "all relative links resolve"

echo "== config (coordination/collab.conf)"
CONF="$T/coordination/collab.conf"
val() { sed -n "s/^$1=//p" "$CONF" 2>/dev/null | head -1; }
BASE=$(val BASE); BASE=${BASE:-main}
if [ -f "$CONF" ]; then
  [ -n "$(val PEOPLE)" ] && ok "PEOPLE=$(val PEOPLE)" || fail "collab.conf has no PEOPLE"
  [ -n "$(val HUMAN_ONLY)" ] && ok "HUMAN_ONLY has $(val HUMAN_ONLY | wc -w | tr -d ' ') glob(s)" || warn "HUMAN_ONLY is empty — flush will fast-forward every change"
  ok "base branch: $BASE"
  if [ -n "$(val ADR_LOG)" ]; then ADR=$(val ADR_LOG); [ -f "$T/$ADR" ] && ok "ADRs go in the decision log $ADR" || fail "no $ADR (ADR_LOG)"
  else ADR=$(val ADR_DIR); [ -f "$T/$ADR/0000-template.md" ] && ok "ADR template in $ADR/" || fail "no $ADR/0000-template.md"; fi
  IFS=',' read -r -a A <<< "$(val ALWAYS_READ)"
  for f in ${A[@]+"${A[@]}"}; do f=$(printf '%s' "$f" | sed 's/^ *//; s/ *$//'); [ -z "$f" ] && continue
    [ -e "$T/$f" ] && ok "always-read doc $f exists" || warn "always-read doc $f does not exist yet (sessions are told to read it)"; done
fi

echo "== context budget (read by every session)"
if [ -f "$T/ROADMAP.md" ]; then
  n=$(awk '/^## Status/{f=1;next} f&&/^## /{exit} f&&/<!--/{c=1} f&&!c&&NF{n++} f&&/-->/{c=0} END{print n+0}' "$T/ROADMAP.md")
  [ "$n" -le 20 ] && ok "ROADMAP.md status block: $n line(s) (≤ 20)" || warn "ROADMAP.md status block is $n lines — compact it to ≤ 20 at the next sprint exit"
fi
[ -f "$T/CONTEXT.md" ] && { k=$(kb "$T/CONTEXT.md"); [ "$k" -le 15 ] && ok "CONTEXT.md ${k} KB (≤ 15)" || warn "CONTEXT.md is ${k} KB — keep it an index (≤ ~15 KB)"; }
tot=0; for f in CLAUDE.md coordination/CLAUDE-collab.md CONTEXT.md $(val ALWAYS_READ | tr ',' ' '); do [ -f "$T/$f" ] && tot=$((tot + $(kb "$T/$f"))); done
[ "$tot" -le 60 ] && ok "session-start reading ≈ ${tot} KB (≤ 60)" || warn "session-start reading ≈ ${tot} KB — trim the always-read docs"

echo "== settings + hook"
if [ -f "$T/.claude/settings.json" ]; then
  if command -v python3 >/dev/null; then
    python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$T/.claude/settings.json" 2>/dev/null \
      && ok ".claude/settings.json is valid JSON" || fail ".claude/settings.json is not valid JSON"
  fi
  grep -q 'session.sh status --hook' "$T/.claude/settings.json" && ok "SessionStart hook prints the status" \
    || warn "no SessionStart hook — sessions won't see who else is working until they run session.sh status"
  grep -q '"deny"' "$T/.claude/settings.json" && ok "force-push deny rules present" \
    || warn "no deny rules — force-push to $BASE is not blocked"
  if [ "$BASE" != main ]; then
    grep -q 'git push \* main)' "$T/.claude/settings.json" && ok "pushes to main are denied (base is $BASE)" \
      || fail "base is $BASE but .claude/settings.json does not deny pushes to main"
  fi
else
  warn "no .claude/settings.json (no hook, and Claude will prompt for every git command)"
fi

echo "== git + identity"
if git -C "$T" rev-parse --verify -q "origin/$BASE" >/dev/null; then ok "origin/$BASE exists (sessions branch from it)"
else fail "no origin/$BASE — commit + push the install first ('session.sh start' branches from origin/$BASE)"; fi
name=$(git -C "$T" config collab.name 2>/dev/null || git -C "$T" config user.name 2>/dev/null | awk '{print $1}')
name=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')
slugs=$(val PEOPLE | tr ',' '\n' | sed 's/^ *//; s/ *$//' | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
if [ -n "$name" ] && printf '%s\n' "$slugs" | grep -qx "$name"; then ok "this machine is '$name'"
else warn "this machine's name '${name:-unset}' isn't in PEOPLE — git config --global collab.name <$(printf '%s' "$slugs" | tr '\n' '|' | sed 's/|$//')>"; fi
if ls "$T"/coordination/sessions/*.md >/dev/null 2>&1; then
  warn "coordination/sessions/*.md found — v1 marker files; v2 derives sessions from branches (delete them)"; fi
if [ -x "$T/scripts/collab/session.sh" ]; then
  out=$("$T/scripts/collab/session.sh" -C "$T" status 2>&1); rc=$?
  [ $rc -eq 0 ] && ok "session.sh status runs" || fail "session.sh status failed: $(printf '%s' "$out" | tail -1)"
  st=$(printf '%s\n' "$out" | grep -c 'STALE(' || true); [ "$st" -eq 0 ] || warn "$st stale session(s) — see session.sh status"
  printf '%s\n' "$out" | grep -q '^Leftovers' && warn "leftovers on this machine — run session.sh cleanup"
fi
[ -e "$T/coordination/sprint-active.lock" ] && warn "sprint lock is held: $(tr '\n' ' ' < "$T/coordination/sprint-active.lock")"

echo "== GitHub labels"
if command -v gh >/dev/null && repo=$(cd "$T" && gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null); then
  have=$(gh label list --repo "$repo" --limit 200 --json name --jq '.[].name' 2>/dev/null)
  for l in followup blocker urgent handoff needs-human; do
    grep -qx "$l" <<< "$have" && ok "label $l" || warn "label $l missing — run scripts/collab/labels.sh"
  done
else
  warn "gh not available or repo not on GitHub — labels not checked"
fi

echo
echo "check: $fails FAIL, $warns WARN"
[ $fails -eq 0 ]
