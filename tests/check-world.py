"""Check the shipped reference pages and every PNG against the imported records."""
import base64
import gzip
import json
from pathlib import Path
import re
import struct
import zlib

root = Path(__file__).resolve().parents[1]
page = gzip.decompress((root/'Maple-Field-Atlas-R20.html.gz').read_bytes()).decode()
images = dict(re.findall(r'data-snapshot="([^"]+)" loading="lazy" alt="" src="data:image/png;base64,([^"]+)"', page))
assert len(images) == 3288
assert page.count('<img ') == 3288 + 30 + 93 + 1
assert base64.b64encode(gzip.decompress((root/'data/canopy.webp.gz').read_bytes())).decode() in page
for group, size in [('items',2451),('monsters',135),('quests',433),('npcs',319),('maps',396),('skills',99),('recipes',380)]:
    rows = json.load(gzip.open(root/'data'/f'{group}.json.gz'))
    prefix = {'items':'catalog','monsters':'enemy'}.get(group,group)
    keys = re.findall(fr' id="{prefix}-(\d+)"',page)
    assert len(keys) == len(rows) == size
    assert set(map(int,keys)) == {r['id'] for r in rows}
    for row in rows:
        if 'png' not in row:
            continue
        img = images.pop(f'{group}-{row["id"]}')
        assert img == row['png']
        raw = base64.b64decode(img,validate=True)
        assert raw.startswith(b'\x89PNG\r\n\x1a\n')
        pos = 8
        while pos < len(raw):
            length = struct.unpack_from('>I', raw, pos)[0]
            end = pos + 8 + length
            assert zlib.crc32(raw[pos+4:end]) == struct.unpack_from('>I',raw,end)[0]
            pos = end + 4
        assert pos == len(raw) and raw[-8:-4] == b'IEND'
assert not images
assert 'href="#quests-80117"' not in page and '#80117 (unlisted)' in page
assert 'Random pool' in page and 'Choose one' in page
print('PASS: 7 directories, 3288 exact PNG matches with valid chunk checksums')

assert '<p class="proof"></p>' not in page
assert '<ul class="drop-list"></ul>' not in page
assert page.count('Classic Maple Wiki · community export · CC BY-NC-SA 4.0') == 118
assert page.count('class="record-symbol" data-art-source=""') == 112
assert page.count('class="record-symbol"') == 112+433+380
print('PASS: source lines, drop lists and World guide category artwork')
