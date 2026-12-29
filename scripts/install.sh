#!/bin/sh
# Resolve the latest published executable directly from Maven.
set -eu
cd "$(dirname "$0")/.."
base=https://jars.interlis.guru/snapshots/guru/interlis/thoth-biblios/0.0.1-SNAPSHOT
mkdir -p build
tmp=$(mktemp -d build/biblios.XXXXXXXX)
trap 'rm -f "$tmp/metadata.xml" "$tmp/biblios.jar" "$tmp/sha256"; rmdir "$tmp"' EXIT
fetch() {
  curl --proto '=https' --proto-redir '=https' --retry 3 -fsSL "$base/$1" -o "$tmp/$2"
}
fetch maven-metadata.xml metadata.xml
version=$(python3 - "$tmp/metadata.xml" <<'PY'
import re
import sys
from xml.etree import ElementTree

root = ElementTree.parse(sys.argv[1])
value, = [entry.findtext("value") for entry in root.findall("./versioning/snapshotVersions/snapshotVersion")
          if entry.findtext("classifier") == "all" and entry.findtext("extension") == "jar"]
if not re.fullmatch(r"0\.0\.1-\d{8}\.\d{6}-\d+", value):
    raise SystemExit("Invalid Biblios snapshot version")
print(value)
PY
)
name="thoth-biblios-$version-all.jar"
echo "Installing $base/$name"
fetch "$name.sha256" sha256
fetch "$name" biblios.jar
python3 - "$tmp" <<'PY'
import hashlib
from pathlib import Path
import sys
from zipfile import ZipFile

folder = Path(sys.argv[1])
jar = folder / "biblios.jar"
digest = hashlib.sha256(jar.read_bytes()).hexdigest()
if digest != (folder / "sha256").read_text().strip().lower():
    raise SystemExit("Invalid Biblios SHA-256")
print("SHA-256", digest)
with ZipFile(jar) as archive:
    if b"document-downloads" not in archive.read("templates/page.ftl"):
        raise SystemExit("Biblios snapshot lacks download links. Publish an updated snapshot before deployment.")
PY
mv "$tmp/biblios.jar" build/biblios.jar
