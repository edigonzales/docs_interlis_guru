#!/bin/sh
# Build from one immutable checkout per branch, also used for the revision labels.
set -eu
cd "$(dirname "$0")/.."
repo=$PWD/build/handbook
node scripts/check-handbook.mjs "$repo"
config=$(mktemp ./publication.XXXXXXXX)
trap 'rm "$config"' EXIT
git -C "$repo" worktree add --detach "$repo-ili23" ili23
trap 'rm "$config"; git -C "$repo" worktree remove "$repo-ili23"' EXIT
stand23=$(python3 scripts/handbook-stand.py "$repo-ili23")
stand24=$(python3 scripts/handbook-stand.py "$repo")
awk -v repo="$repo" -v a="$stand23" -v b="$stand24" -v site_url="${BIBLIOS_SITE_URL:-}" '
  site_url != "" && /^  url:/ {print "  url: " site_url; next}
  /^    - id:/ {book=($3=="userhb")}
  book && /^      url:/ {print "      url: " repo; next}
  {print}
  book && /^        - name: ili23$/ {print "          revdate: " a}
  book && /^        - name: ili24$/ {print "          revdate: " b}
' biblios.yml > "$config"
java -jar build/biblios.jar build --config "$config" --format html,pdf,docx \
  --pdf-version userhb/ili24 --pdf-version userhb/ili23 \
  --docx-version userhb/ili24 --docx-version userhb/ili23
test -s site/index.html
