#!/usr/bin/env bash
# Zip skills into dist/ for import (e.g. Claude Desktop).
#
# Usage:
#   ./zip-skills.sh            # zip every skill folder (any top-level dir with a SKILL.md)
#   ./zip-skills.sh council    # zip just one
#   ./zip-skills.sh council feature
#
# Each zip holds the skill folder as its top-level entry: dist/<skill>.zip -> <skill>/SKILL.md

set -euo pipefail

cd "$(dirname "$0")"
command -v zip >/dev/null || { echo "error: zip is not installed" >&2; exit 1; }

if [ $# -eq 0 ]; then
  set --
  for f in */SKILL.md; do
    [ -e "$f" ] && set -- "$@" "$(dirname "$f")"
  done
  [ $# -gt 0 ] || { echo "error: no skills found" >&2; exit 1; }
fi

mkdir -p dist

for skill in "$@"; do
  skill="${skill%/}"
  if [ ! -f "$skill/SKILL.md" ]; then
    echo "error: '$skill' is not a skill folder (no $skill/SKILL.md)" >&2
    exit 1
  fi
  rm -f "dist/$skill.zip"  # zip would otherwise update in place and keep stale files
  zip -rq "dist/$skill.zip" "$skill" -x '*.DS_Store'
  echo "dist/$skill.zip"
done
