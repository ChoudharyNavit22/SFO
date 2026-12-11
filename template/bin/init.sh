#!/bin/sh
# init.sh — install the working hierarchy into an empty repository.
#
# Scope is deliberately narrow: it creates the files the contract needs and nothing
# else. It does not detect packages, generate application code, run a check, install
# dependencies, or touch git. Detection is left out on purpose -- a guessed value looks
# finished and gets trusted, while a blank one forces a decision.
#
#   ./init.sh                    dry run: print the plan
#   ./init.sh --apply            write the files
#   ./init.sh --apply --force    consent to install alongside existing paths
#   ./init.sh --self-test        verify this script against temp directories
#
# Existing files are never overwritten. With --force, collisions are reported and skipped.

set -eu

HIERARCHY=h1
TARGET=.
APPLY=0
FORCE=0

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

  ./init.sh [--apply] [--force] [--self-test] [target]

  --apply      write the files; without it, only print the plan
  --force      install even when some paths already exist (existing files are skipped)
  --self-test  run this script against temporary directories and report

Exit: 0 done or planned, 1 aborted or failed.
EOF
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
  for f in $FILES; do
    dst="$target/$f"
    if [ -e "$dst" ]; then
      say "skip    $f"
      skipped=$((skipped + 1))
    elif [ "$apply" -eq 1 ]; then
      mkdir -p "$(dirname -- "$dst")"
      cp "$src/$f" "$dst"
      say "create  $f"
      created=$((created + 1))
    else
      say "would create  $f"
      created=$((created + 1))
    fi
  done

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
  say "  2. Check the model IDs in §1. One model for all roles is fine; keep the sessions"
  say "     separate instead."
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

  mkdir "$tmp/empty"
  install "$tmp/empty" 1 0 0 >/dev/null
  found=$(find "$tmp/empty" -type f | wc -l | tr -d ' ')
  [ "$found" -eq 10 ] || die "self-test: expected 10 files, found $found"

  if install "$tmp/empty" 1 1 0 | grep -q '^create'; then
    die "self-test: re-run created files"
  fi

  mkdir "$tmp/taken" "$tmp/taken/docs"
  if ( install "$tmp/taken" 1 0 0 ) >/dev/null 2>&1; then
    die "self-test: wrote into a taken directory without consent"
  fi

  install "$tmp/taken" 1 1 0 >/dev/null
  [ -f "$tmp/taken/AGENTS.md" ] || die "self-test: --force did not install AGENTS.md"
  [ -f "$tmp/taken/docs/design-notes.md" ] || die "self-test: --force clobbered existing docs"

  say "self-test: 4 checks passed"
}

for arg in "$@"; do
  case $arg in
    --apply) APPLY=1 ;;
    --dry-run) APPLY=0 ;;
    --force) FORCE=1 ;;
    --self-test) self_test; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; die "unknown option: $arg" ;;
    *) TARGET=$arg ;;
  esac
done

ask=0
if [ -t 0 ] && [ -t 1 ]; then ask=1; fi

install "$TARGET" "$APPLY" "$FORCE" "$ask"
