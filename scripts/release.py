"""Bundle the prepared website dependencies for distribution as one immutable release."""
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import sys
import tarfile

site = Path(__file__).resolve().parents[1]
lab = Path(sys.argv[1])
jar, = Path(sys.argv[2]).glob('*-all.jar')
registration = site / 'web-components.yml'
version, = set(re.findall(r'module: (v[0-9a-f]{16})/', registration.read_text()))
components = site / 'components' / version
files = {'web-components.yml': registration, 'build/biblios.jar': jar}
for name in ('check-lessons.mjs', 'validate.mjs'):
    files['build/' + name] = lab / 'scripts' / name
packages = {}
for path in components.rglob('*'):
    if path.is_symlink():
        raise ValueError(path)
    if path.is_file():
        files[path.relative_to(site).as_posix()] = path
        if path.name == 'component.json':
            packages[path.parent.name] = json.loads(path.read_bytes())
if set(packages) != {'lab', 'diagram', 'runtime'}:
    raise ValueError('Incomplete distribution')
dest = site / 'build/releases'
dest.mkdir(exist_ok=True, parents=True)
archive = dest / ('biblios-' + version + '.tar.gz')
hashes = {}
with archive.open('wb') as raw, gzip.GzipFile(filename='', fileobj=raw, mode='wb', mtime=0, compresslevel=1) as gz:
    with tarfile.open(fileobj=gz, mode='w|') as tar:
        for name, source in sorted(files.items()):
            data = source.read_bytes()
            hashes[name] = hashlib.sha256(data).hexdigest()
            entry = tarfile.TarInfo(name)
            entry.size = len(data)
            tar.addfile(entry, io.BytesIO(data))
digest = hashlib.sha256(archive.read_bytes()).hexdigest()
archive = archive.rename(dest / ('biblios-' + digest[:16] + '.tar.gz'))
lock = dict(archive=archive.name, sha256=digest, packages=packages, files=hashes)
(site / 'components.lock.json').write_text(json.dumps(lock, sort_keys=True, indent=2) + '\n')
print(archive)
