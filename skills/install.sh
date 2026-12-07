#!/usr/bin/env bash
# install.sh — link the skills in this folder into Claude Code's skills folder.
#
#   ./install.sh              link every skill
#   ./install.sh visualize    link only the skills named
#
# Safe to run again: it only adds what's missing, and repoints a link left
# dangling by a moved folder. A skill already installed as a plain folder is
# swapped for a link only when its files match this one exactly.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P) # this package's folder: one folder per skill
dest=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills

say() { printf '→ %s\n' "$*"; }
warn() { printf 'install: %s\n' "$*" >&2; }

case ${1:-} in -h | --help) sed -n '4,9s/^# \{0,1\}//p' "$0"; exit 0 ;; esac

names=("$@")
if [ ${#names[@]} -eq 0 ]; then
  for f in "$here"/*/SKILL.md; do names+=("$(basename "$(dirname "$f")")"); done
fi

mkdir -p "$dest"
failed=0
for name in "${names[@]}"; do
  src=$here/$name target=$dest/$name
  if [ ! -f "$src/SKILL.md" ]; then
    warn "there's no skill called $name in $here"; failed=1; continue
  fi
  if [ -L "$target" ]; then
    if [ "$(readlink "$target")" = "$src" ]; then
      say "$name is already linked"; continue
    elif [ -e "$target" ]; then
      warn "$target links to $(readlink "$target"), so $name was left alone"; failed=1; continue
    fi
    # A dangling link, e.g. from before this folder moved: repoint it below.
  elif [ -e "$target" ]; then
    if diff -rq -x __pycache__ -x .DS_Store "$src" "$target" >/dev/null 2>&1; then
      rm -rf "$target"
      say "replaced the identical copy of $name in $dest"
    else
      warn "$target is a folder that differs from $src, so $name was left alone"
      warn "compare them with: diff -r \"$src\" \"$target\""
      failed=1; continue
    fi
  fi
  ln -sfn "$src" "$target"
  say "linked $target"
done

if [ "$failed" = 0 ]; then
  echo "✓ Skills linked into $dest. Restart Claude Code to pick up new ones."
else
  exit 1
fi
