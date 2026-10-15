#!/usr/bin/env bash
# Install the collaboration template into a target git repo. Never overwrites an existing file.
#
#   ./install.sh --target ../MyGame --people "Alice,Bob" [options]
#
# Options (defaults in brackets):
#   --target DIR          repo to install into (required; must be a git repo)
#   --people "A,B"        collaborators, comma-separated, display names (required)
#   --project NAME        display name                              [basename of target]
#   --slug SLUG           worktree prefix: ../SLUG-<session-slug>   [basename of target]
#   --repo OWNER/NAME     GitHub repo                               [parsed from target's origin]
#   --adr-dir DIR         ADR folder                                [docs/adr]
#   --migrations-dir DIR  schema-migration folder (human-only)      [migrations/]
#   --always-read "A.md,B.md"  extra docs every session must read   [none]
#   --on-demand "TEXT"    docs read only when the task touches them [FEATURES.md, INFRASTRUCTURE.md, design / architecture docs]
#   --toolchain "TEXT"    toolchain line for SETUP.md               [see the project README]
#   --stale-hours N       a session with no activity for N hours is STALE     [24]
#   --no-claude-md        don't create/append CLAUDE.md
#   --dry-run             show what would be written, write nothing
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
SRC="$HERE/template"
TARGET= PEOPLE= PROJECT= SLUG= REPO= ADR_DIR=docs/adr MIGRATIONS_DIR=migrations/ ALWAYS= TOOLCHAIN="see the project README"
ON_DEMAND="\`FEATURES.md\`, \`INFRASTRUCTURE.md\`, the design / architecture docs"
CLAUDE_MD=1 DRY=0 STALE_HOURS=24

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET=$2; shift 2;; --people) PEOPLE=$2; shift 2;; --project) PROJECT=$2; shift 2;;
    --slug) SLUG=$2; shift 2;; --repo) REPO=$2; shift 2;; --adr-dir) ADR_DIR=${2%/}; shift 2;;
    --migrations-dir) MIGRATIONS_DIR=$2; shift 2;; --always-read) ALWAYS=$2; shift 2;;
    --on-demand) ON_DEMAND=$2; shift 2;; --toolchain) TOOLCHAIN=$2; shift 2;;
    --no-claude-md) CLAUDE_MD=0; shift;; --dry-run) DRY=1; shift;; --stale-hours) STALE_HOURS=$2; shift 2;;
    -h|--help) sed -n '2,21p' "$0"; exit 0;;
    *) echo "unknown option: $1" >&2; exit 2;;
  esac
done

die() { echo "install: $*" >&2; exit 1; }
[ -n "$TARGET" ] || die "--target is required"
[ -n "$PEOPLE" ] || die "--people is required (e.g. --people \"Alice,Bob\")"
git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1 || die "$TARGET is not a git repo"
TARGET=$(cd "$TARGET" && pwd)
command -v perl >/dev/null || die "perl is required (ships with Git for Windows, macOS and most Linux)"
[ -n "$PROJECT" ] || PROJECT=$(basename "$TARGET")
[ -n "$SLUG" ] || SLUG=$(basename "$TARGET")
if [ -z "$REPO" ]; then
  url=$(git -C "$TARGET" remote get-url origin 2>/dev/null || true)
  REPO=$(printf '%s' "$url" | sed -E 's#^(git@[^:]+:|https?://[^/]+/)##; s#\.git$##')
  [ -n "$REPO" ] || die "no origin remote — pass --repo OWNER/NAME"
fi
printf '%s' "$REPO" | grep -Eq '^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$' \
  || die "'$REPO' is not a GitHub OWNER/NAME (origin isn't on GitHub?) — pass --repo OWNER/NAME"

# ---- derived values --------------------------------------------------------------------------------------
IFS=',' read -r -a P <<< "$PEOPLE"
for i in "${!P[@]}"; do P[$i]=$(printf '%s' "${P[$i]}" | sed 's/^ *//; s/ *$//'); done
n=${#P[@]}
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr ' ' '-'; }
PEOPLE_AND=${P[0]}; PEOPLE_OR=${P[0]}; PEOPLE_SLUGS="\`$(lower "${P[0]}")\`"; ACKS="- **${P[0]} (pending):** ___"
for ((i=1; i<n; i++)); do
  sep=", "; [ $i -eq $((n-1)) ] && sep=" and "
  PEOPLE_AND+="$sep${P[$i]}"; PEOPLE_OR+=" | ${P[$i]}"
  osep=", "; [ $i -eq $((n-1)) ] && osep=" or "
  PEOPLE_SLUGS+="$osep\`$(lower "${P[$i]}")\`"
  ACKS+=$'\n'"- **${P[$i]} (pending):** ___"
done
ALWAYS_LIST= ALWAYS_COMMA= HUMAN_EXTRA= ENG_REF= ALWAYS_GLOBS= ALWAYS_SUMMARY=
if [ -n "$ALWAYS" ]; then
  IFS=',' read -r -a A <<< "$ALWAYS"
  for f in "${A[@]}"; do f=$(printf '%s' "$f" | sed 's/^ *//; s/ *$//')
    ALWAYS_LIST+="${ALWAYS_LIST:+, }**\`$f\`**"; ALWAYS_COMMA+=", \`$f\`"; HUMAN_EXTRA+="- \`$f\`"$'\n'
    ALWAYS_GLOBS+=" $f"; ALWAYS_SUMMARY+=", \`$f\`"; done
  ENG_REF=" ($(printf '%s' "$ALWAYS_COMMA" | sed 's/^, //'))"
fi

export V_PROJECT="$PROJECT" V_PROJECT_SLUG="$SLUG" V_REPO="$REPO" V_ADR_DIR="$ADR_DIR" \
  V_MIGRATIONS_DIR="$MIGRATIONS_DIR" V_PEOPLE_AND="$PEOPLE_AND" V_PEOPLE_OR="$PEOPLE_OR" \
  V_PEOPLE_SLUGS="$PEOPLE_SLUGS" V_ACK_LINES="$ACKS" V_ALWAYS_READ_EXTRA="$ALWAYS_LIST" \
  V_ALWAYS_READ_EXTRA_COMMA="$ALWAYS_COMMA" V_HUMAN_ONLY_EXTRA="$HUMAN_EXTRA" V_ENGINEERING_REF="$ENG_REF" \
  V_ON_DEMAND_DOCS="$ON_DEMAND" V_TOOLCHAIN="$TOOLCHAIN" V_HUMAN_ONLY_SUMMARY="$ALWAYS_SUMMARY"

render() {  # render SRC_FILE > stdout
  perl -pe '
    if (/\{\{ALWAYS_READ_EXTRA\}\}/ && $ENV{V_ALWAYS_READ_EXTRA} eq "") { $_ = ""; next }
    s/\{\{([A-Z_]+)\}\}/exists $ENV{"V_$1"} ? $ENV{"V_$1"} : "{{$1}}"/ge;
    ' "$1"
}

written=() skipped=()
put() {  # put DEST_REL CONTENT_CMD...
  local dest=$1; shift
  if [ -e "$TARGET/$dest" ]; then skipped+=("$dest"); return; fi
  written+=("$dest")
  [ $DRY -eq 1 ] && return
  mkdir -p "$(dirname "$TARGET/$dest")"
  "$@" > "$TARGET/$dest"
}

# ---- copy the template -----------------------------------------------------------------------------------
while IFS= read -r f; do
  rel=${f#"$SRC"/}
  case "$rel" in
    docs/adr/*) dest="$ADR_DIR/${rel#docs/adr/}";;
    *) dest=$rel;;
  esac
  case "$rel" in *.sh) put "$dest" cat "$f";; *) put "$dest" render "$f";; esac
done < <(find "$SRC" -type f | sort)
[ $DRY -eq 1 ] || chmod +x "$TARGET/scripts/collab/"*.sh 2>/dev/null || true


# ---- the install config (lets check.sh verify, and a re-install reuse the same values) ----------------------
MIG=${MIGRATIONS_DIR%/}
HUMAN_ONLY="CLAUDE.md COLLABORATION.md coordination/CLAUDE-collab.md coordination/starter-prompt.md coordination/sprint-process.md coordination/collab.conf coordination/optional/* .claude/settings.json scripts/collab/* $ADR_DIR/*${MIG:+ $MIG/*}$ALWAYS_GLOBS"
conf() { printf '%s\n' "# Written by Collab-template install.sh. session.sh and check.sh read it; edit by hand if needed." \
  "PROJECT=$PROJECT" "SLUG=$SLUG" "REPO=$REPO" "PEOPLE=$PEOPLE" "ADR_DIR=$ADR_DIR" "MIGRATIONS_DIR=$MIGRATIONS_DIR" \
  "ALWAYS_READ=$ALWAYS" "STALE_HOURS=$STALE_HOURS" \
  "# Changes to these paths never fast-forward main: flush opens a PR that another collaborator approves." \
  "HUMAN_ONLY=$HUMAN_ONLY" \
  "TEMPLATE_VERSION=$(git -C "$HERE" rev-parse --short HEAD 2>/dev/null || echo unknown)"; }
put coordination/collab.conf conf

# ---- CLAUDE.md -------------------------------------------------------------------------------------------
claude_note=
if [ $CLAUDE_MD -eq 1 ]; then
  block=$'\n## Collaboration\n\nSeveral people (and their Claudes) work in this repo at once. Follow coordination/CLAUDE-collab.md\n(the rules: COLLABORATION.md; the mechanics: scripts/collab/session.sh).\n\n@coordination/CLAUDE-collab.md\n'
  if [ ! -e "$TARGET/CLAUDE.md" ]; then
    written+=("CLAUDE.md")
    [ $DRY -eq 1 ] || printf '# %s — Claude project instructions\n\n<One paragraph: what this project is.>\n%s' "$PROJECT" "$block" > "$TARGET/CLAUDE.md"
  elif grep -q 'coordination/CLAUDE-collab.md' "$TARGET/CLAUDE.md"; then
    skipped+=("CLAUDE.md (already imports the collab rules)")
  else
    claude_note="CLAUDE.md (appended the Collaboration import)"
    [ $DRY -eq 1 ] || printf '%s' "$block" >> "$TARGET/CLAUDE.md"
  fi
fi

# ---- report ----------------------------------------------------------------------------------------------
[ $DRY -eq 1 ] && echo "DRY RUN — nothing written."
echo "Target:  $TARGET   ($PROJECT · $REPO · worktrees ../$SLUG-<slug> · people: $PEOPLE_AND)"
[ $DRY -eq 1 ] && verb="Would write" || verb="Written"
echo "$verb: ${#written[@]} file(s)"; for f in ${written[@]+"${written[@]}"}; do echo "  + $f"; done
[ -n "$claude_note" ] && echo "  ~ $claude_note"
if [ ${#skipped[@]} -gt 0 ]; then
  echo "Skipped (already exist — merge by hand if you want the template version):"
  for f in ${skipped[@]+"${skipped[@]}"}; do echo "  = $f"; done
  case " ${skipped[*]} " in *" .claude/settings.json "*)
    echo "  ! your own .claude/settings.json is kept, so there's no SessionStart status hook and no force-push deny rules."
    echo "    Merge the \"hooks\" and \"deny\" blocks from $SRC/.claude/settings.json into it to get them.";; esac
fi
cat <<EOF

Next:
  1. Review the files (fill the <…> slots in CONTEXT.md / ROADMAP.md / SETUP.md), then check:
       $HERE/check.sh "$TARGET"
  2. Commit + push on main:  git -C "$TARGET" add -A && git -C "$TARGET" commit -m "collab: adopt Collab-template" && git -C "$TARGET" push
  3. Create the labels:       (cd "$TARGET" && scripts/collab/labels.sh)
  4. Every collaborator, once per machine:  git config --global collab.name <name>   ($PEOPLE_SLUGS)
     and appends an ack line in COLLABORATION.md §9.
  5. Open Claude Code at the repo root — the SessionStart hook prints the status; then just ask for the task.
EOF
