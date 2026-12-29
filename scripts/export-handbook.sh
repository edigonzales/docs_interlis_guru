#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
format=${1:-pdf}
version=${2:-ili24}
usage() {
  echo "Usage: $0 [pdf|docx|both] [ili23|ili24|all]" >&2
  exit 2
}
[ "$#" -le 2 ] || usage
case "$format" in
  pdf|docx) formats=$format ;;
  both) formats="pdf docx" ;;
  *) usage ;;
esac
case "$version" in
  ili23|ili24) versions=$version ;;
  all) versions="ili23 ili24" ;;
  *) usage ;;
esac
jar=${BIBLIOS_JAR:-build/biblios.jar}
test -f "$jar" || { echo "Set BIBLIOS_JAR or build Biblios first" >&2; exit 1; }
source_repo=$(cd ../doc-interlis-userhb && pwd)
# Keep relative theme and font paths anchored at the portal root.
mkdir -p build
tmp=$(mktemp -d "$PWD/build/handbook.XXXXXXXX")
config=$(mktemp ./export-handbook.XXXXXXXX)
trap 'rm -f "$config"; rm -rf "$tmp"' EXIT

for branch in $versions; do
  repo=$source_repo
  # Keep the normal ili24 preview on the working tree. Comparison builds
  # always use committed sources, without switching the author's branch.
  if [ "$version" != ili24 ]; then
    repo="$tmp/$branch"
    git clone -q --no-local --single-branch --branch "$branch" "$source_repo" "$repo"
  elif [ "$(git -C "$repo" branch --show-current)" != ili24 ]; then
    echo "Check out ili24 in $repo first." >&2
    exit 1
  fi
  stand=$(python3 scripts/handbook-stand.py "$repo")
  awk -v repo="$repo" -v branch="$branch" -v stand="$stand" '
    /^content:/ { content=1; print; next }
    !content || /^  sources:/ { print; next }
    /^    - id:/ { book=($3=="userhb") }
    book && /^      url:/ { print "      url: " repo; next }
    book && /^        - name:/ { skip=($3!=branch) }
    book && /^      [^ ]/ { skip=0 }
    book && skip { next }
    book && /^      default_version:/ { print "      default_version: " branch; next }
    book && /^          version-label:/ { print "          revdate: " stand }
    book { print }
  ' biblios.yml > "$config"
  out="$tmp/out-$branch"
  set -- build --config "$config" --use-local-working-tree --output "$out" --clean
  for type in $formats; do
    set -- "$@" "--$type-version" "userhb/$branch"
  done
  java -Dthoth.work.dir="$tmp/work-$branch" -jar "$jar" "$@" --format "$(echo "$formats" | tr ' ' ',')"
  for type in $formats; do
    test -s "$out/userhb/$branch/userhb-$branch.$type"
  done
done

# Only replace the requested artifacts after all selected builds succeeded.
for branch in $versions; do
  for type in $formats; do
    file="userhb/$branch/userhb-$branch.$type"
    mkdir -p "build/handbook-$type/userhb/$branch"
    mv "$tmp/out-$branch/$file" "build/handbook-$type/$file"
    echo "build/handbook-$type/$file"
  done
done
