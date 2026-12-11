#!/bin/sh
# init.sh — install the working hierarchy into an empty repository.
#
# Scope is deliberately narrow: it creates the files the contract needs and nothing
# else. It does not detect packages, generate application code, run a check, install
# dependencies, or touch git. Detection is left out on purpose -- a guessed value looks
# finished and gets trusted, while a blank one forces a decision.
#
#   ./init.sh                      dry run: print the plan
#   ./init.sh --apply              write the files
#   ./init.sh --apply --force      consent to install alongside existing paths
#   ./init.sh --apply --tool claude    also write CLAUDE.md, pointing at AGENTS.md
#   ./init.sh --apply --tool cursor    also write .cursor/rules/sfo.mdc
#   ./init.sh --self-test          verify this script against temp directories
#
# --tool: claude cursor dsh codex antigravity other (default: other)
# Model names are never written. They are yours to choose; AGENTS.md §1 says how.
#
# Existing files are never overwritten. With --force, collisions are reported and skipped.

set -eu

HIERARCHY=h1
TARGET=.
APPLY=0
FORCE=0
TOOL=other

FILES='AGENTS.md
docs/design-notes.md
docs/plan.md
docs/memory.md
docs/known-issues.md
docs/cards/.gitkeep
checks/README.md
checks/manifest.yaml
.agents/skills/README.md'

die() { printf 'init: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

usage() {
  cat <<'EOF'
init.sh — install the working hierarchy into an empty repository.

  ./init.sh [--apply] [--force] [--tool NAME] [--self-test] [target]

  --apply       write the files; without it, only print the plan
  --force       install even when some paths already exist (existing files are skipped)
  --tool NAME   claude | cursor | dsh | codex | antigravity | other
                claude and cursor get a pointer file so the tool reads AGENTS.md;
                the others read it natively. Default: other.
  --self-test   run this script against temporary directories and report

Exit: 0 done or planned, 1 aborted or failed.
EOF
}

# put <source path in template> <destination path in target>
put() {
  dst="$target/$2"
  if [ -e "$dst" ]; then
    say "skip    $2"
    skipped=$((skipped + 1))
  elif [ "$apply" -eq 1 ]; then
    mkdir -p "$(dirname -- "$dst")"
    cp "$src/$1" "$dst"
    say "create  $2"
    created=$((created + 1))
  else
    say "would create  $2"
    created=$((created + 1))
  fi
}

install() {
  target=$1 apply=$2 force=$3 ask=$4

  [ -d "$target" ] || die "not a directory: $target"
  src=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

  conflict=
  for p in AGENTS.md docs checks .agents; do
    if [ -e "$target/$p" ]; then conflict="$conflict $p"; fi
  done

  if [ -n "$conflict" ]; then
    say "These paths already exist in $target:"
    for p in $conflict; do say "  - $p"; done
    if [ "$force" -eq 1 ]; then
      say "Continuing: existing files will be skipped."
    elif [ "$apply" -eq 0 ]; then
      say "A dry run writes nothing. Re-run with --apply to be asked before writing."
    elif [ "$ask" -eq 0 ]; then
      die "refusing to write without consent and there is no terminal to ask. Use --force."
    else
      printf 'Continue, skipping anything that already exists? [y/N] '
      read -r answer || answer=
      case $answer in
        y|Y|yes|YES) say "Continuing." ;;
        *) say "Aborted. Nothing was written."; exit 1 ;;
      esac
    fi
  fi

  created=0
  skipped=0
  for f in $FILES; do put "$f" "$f"; done

  case $TOOL in
    claude) put pointers/CLAUDE.md CLAUDE.md ;;
    cursor) put pointers/cursor.mdc .cursor/rules/sfo.mdc ;;
  esac

  if [ "$apply" -eq 1 ]; then
    mkdir -p "$target/docs"
    printf 'hierarchy: %s\ninstalled: %s\n' "$HIERARCHY" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
      > "$target/docs/.installed"
  fi

  if command -v git >/dev/null 2>&1 && ! git -C "$target" rev-parse --git-dir >/dev/null 2>&1; then
    say ""
    say "note: $target is not a git repository, or not inside one."
    say "      The agent runtime finds the project root as the nearest .git, so skills"
    say "      under .agents/ will not be discovered until you git init."
  fi

  say ""
  say "Next, by hand:"
  say "  1. Fill AGENTS.md §10 ## Project -- packages, contract, commands, databases."
  say "  2. Fill the model column in §1. Recommendations are under the table; one model"
  say "     for all four roles is fine, provided the sessions stay separate."
  say "  3. Run the design phase: docs/design-notes.md, then docs/plan.md, then one card."
  say "  4. Add package entries to checks/manifest.yaml."
  say "  5. Make each check fail once, on purpose, before you trust it."
  say "  6. Hash design-notes, plan, cards and checks. Then build."
  say ""
  say "planned: $created  skipped: $skipped"
}

self_test() {
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT

  TOOL=other
  mkdir "$tmp/empty"
  install "$tmp/empty" 1 0 0 >/dev/null
  found=$(find "$tmp/empty" -type f | wc -l | tr -d ' ')
  [ "$found" -eq 10 ] || die "self-test: expected 10 files, found $found"
  [ ! -e "$tmp/empty/CLAUDE.md" ] || die "self-test: pointer written without --tool"

  if install "$tmp/empty" 1 1 0 | grep -q '^create'; then
    die "self-test: re-run created files"
  fi

  TOOL=claude
  mkdir "$tmp/claude"
  install "$tmp/claude" 1 0 0 >/dev/null
  [ -f "$tmp/claude/CLAUDE.md" ] || die "self-test: --tool claude wrote no CLAUDE.md"
  found=$(find "$tmp/claude" -type f | wc -l | tr -d ' ')
  [ "$found" -eq 11 ] || die "self-test: claude expected 11 files, found $found"

  TOOL=cursor
  mkdir "$tmp/cursor"
  install "$tmp/cursor" 1 0 0 >/dev/null
  [ -f "$tmp/cursor/.cursor/rules/sfo.mdc" ] || die "self-test: --tool cursor wrote no rule"

  TOOL=dsh
  mkdir "$tmp/dsh"
  install "$tmp/dsh" 1 0 0 >/dev/null
  [ ! -e "$tmp/dsh/CLAUDE.md" ] || die "self-test: dsh wrote a pointer it does not need"

  mkdir "$tmp/taken" "$tmp/taken/docs"
  if ( install "$tmp/taken" 1 0 0 ) >/dev/null 2>&1; then
    die "self-test: wrote into a taken directory without consent"
  fi

  TOOL=other
  install "$tmp/taken" 1 1 0 >/dev/null
  [ -f "$tmp/taken/AGENTS.md" ] || die "self-test: --force did not install AGENTS.md"
  [ -f "$tmp/taken/docs/design-notes.md" ] || die "self-test: --force clobbered existing docs"

  say "self-test: 8 checks passed"
}

while [ $# -gt 0 ]; do
  case $1 in
    --apply) APPLY=1 ;;
    --dry-run) APPLY=0 ;;
    --force) FORCE=1 ;;
    --tool) shift; [ $# -gt 0 ] || die "--tool needs a value"; TOOL=$1 ;;
    --tool=*) TOOL=${1#--tool=} ;;
    --self-test) self_test; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; die "unknown option: $1" ;;
    *) TARGET=$1 ;;
  esac
  shift
done

case $TOOL in
  claude|cursor|dsh|codex|antigravity|other) ;;
  *) die "unknown --tool: $TOOL (claude cursor dsh codex antigravity other)" ;;
esac

ask=0
if [ -t 0 ] && [ -t 1 ]; then ask=1; fi

install "$TARGET" "$APPLY" "$FORCE" "$ask"
