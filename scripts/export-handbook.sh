#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
format=${1:-pdf}
case "$format" in pdf|docx) ;; *) echo "Usage: $0 [pdf|docx]" >&2; exit 2;; esac
jar=${BIBLIOS_JAR:-build/biblios.jar}
test -f "$jar" || { echo "Set BIBLIOS_JAR or run scripts/install.sh first" >&2; exit 1; }
repo=$(cd ../doc-interlis-userhb && pwd)
if [ "$(git -C "$repo" branch --show-current)" != ili24 ]; then
  echo "Check out ili24 in $repo first." >&2
  exit 1
fi
# Keep relative theme and font paths anchored at the portal root.
config=$(mktemp ./export-handbook.XXXXXXXX)
trap 'rm -f "$config"' EXIT
stand=$(python3 scripts/handbook-stand.py "$repo")
awk -v repo="$repo" -v stand="$stand" '
  /^content:/ { content=1; print; next }
  !content || /^  sources:/ { print; next }
  /^    - id:/ { book=($3=="userhb") }
  book && /^      url:/ { print "      url: " repo; next }
  book && /^          version-label:/ { print "          revdate: " stand }
  book { print }
' biblios.yml > "$config"
out="build/handbook-$format"
java -Dthoth.work.dir=.thoth/export -jar "$jar" build --config "$config" --use-local-working-tree \
  --output "$out" --clean --format "$format" "--$format-version" userhb/ili24
test -s "$out/userhb/ili24/userhb-ili24.$format"
