#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
root=$(cd .. && pwd)
site=${1:-$PWD}
lab="$root/interlis-lab-web-component"
web="$root/interlis-web"
(cd "$web" && node components/package.mjs)
(cd "$lab" && npm run build)
if [ "$site" = "$PWD" ]; then
  node scripts/check-handbook.mjs "$root/doc-interlis-userhb"
  node "$lab/scripts/check-lessons.mjs" "$root"/doc-interlis-userhb/docs/labs/*/lab.json
else
  for lesson in "$site"/docs-src/labs/*.json; do
    node "$lab/scripts/check-lessons.mjs" "$lesson"
  done
fi
node scripts/components.mjs "$lab/dist" "$web/build/components" "$site"
(cd "$root/thoth" && ./gradlew :thoth-biblios:fatJar)
