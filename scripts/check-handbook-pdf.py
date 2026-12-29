"""Check the printed scale, including the SVG unit conversion in Asciidoctor."""
import re
from pathlib import Path

import pymupdf

OUTPUT = Path(__file__).resolve().parents[1] / 'build/handbook-pdf/userhb'
# Caption number, class name, full box dimensions in PDF points.
BOXES = {
    3: [('Bahngesellschaft', 93.6, 21.6)],
    4: [('Bahngesellschaft', 93.6, 21.6)],
    6: [('Bahngesellschaft', 97.2, 55.2)],
    13: [('Bergbahn', 97.2, 68.4), ('IhBBergbahn', 114, 55.2)],
    14: [('Bergbahn', 97.2, 68.4), ('IhBBergbahn', 114, 55.2),
         ('Zustandsmeldung', 122.4, 94.8)],
    30: [('Skilift', 60, 21.6)],
}


def check_figure(page, number, caption_y):
    boxes = [d['rect'] for d in page.get_drawings()
             if d['items'] and d['items'][0][0] == 're']
    spans = [s for b in page.get_text('dict', flags=0)['blocks']
             for line in b.get('lines', []) for s in line['spans']
             if s['origin'][1] < caption_y]
    for name, width, height in BOXES[number]:
        # A class can occur twice on one page. Use the one nearest this caption.
        titles = [s for s in spans if s['text'] == name and 'SourceSans3' in s['font']]
        if not titles:
            raise SystemExit(f'Abb. {number}: {name} fehlt')
        title = max(titles, key=lambda s: s['origin'][1])
        matches = [r for r in boxes if r.contains(pymupdf.Point(title['origin']))]
        if not matches:
            raise SystemExit(f'Abb. {number}: Rahmen um {name} fehlt')
        box = max(matches, key=lambda r: r.height)
        actual = tuple(round(v, 1) for v in (box.width, box.height, title['size']))
        if actual != (width, height, 10.2) or title['color'] != 0:
            raise SystemExit(f'Abb. {number}: {name} hat falsche Masse {actual}')
        if height > 21.6:
            fields = [s for s in spans if s['text'].startswith('+')
                      and box.contains(pymupdf.Point(s['origin']))]
            if not fields or any('JetBrainsMono' not in s['font'] or
                                 round(s['size'], 1) != 9 or
                                 s['bbox'][2] >= box.x1 for s in fields):
                raise SystemExit(f'Abb. {number}: Attribute von {name} prüfen')
        print(f'Abb. {number} – {name}  {width} × {height} pt')


for branch in ('ili23', 'ili24'):
    with pymupdf.open(OUTPUT / branch / f'userhb-{branch}.pdf') as pdf:
        fonts = {f[0]: f[3] for p in pdf for f in p.get_fonts()}
        mono = [xref for xref, name in fonts.items() if 'JetBrainsMono' in name]
        if not mono or any('DotMatrix' in name for name in fonts.values()):
            raise SystemExit(f'{branch}: Monospace-Schrift prüfen')
        if not all(pdf.extract_font(xref)[3] for xref in mono):
            raise SystemExit(f'{branch}: JetBrains Mono ist nicht eingebettet')
        captions = set()
        for page in pdf:
            for block in page.get_text('dict', flags=0)['blocks']:
                for line in block.get('lines', []):
                    text = ''.join(s['text'] for s in line['spans'])
                    match = re.match(r'Abbildung (\d+)\.', text)
                    if match:
                        n = int(match[1])
                        captions.add(n)
                        if branch == 'ili24' and n in BOXES:
                            check_figure(page, n, line['bbox'][1])
        missing = set(range(1, 69)) - captions
        if missing:
            raise SystemExit(f'{branch}: Fehlende Legenden {sorted(missing)}')
        print(f'{branch} – JetBrains Mono, 68 Abbildungen')
