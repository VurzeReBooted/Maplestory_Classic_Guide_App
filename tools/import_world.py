"""Build local, version-checked inputs from the OSMS Explorer checkout."""
from pathlib import Path
import base64
import gzip
import hashlib
import json
import sys

root = Path(sys.argv[1])
dest = Path(__file__).resolve().parents[1] / 'data'
api = root / 'data/api/v1'
manifest = json.loads((api / 'meta.json').read_bytes())
assert manifest['client_build'] == '02576acaad3c1500e01ac72bb0418b0f2f822b36'
for group in ('items', 'monsters', 'maps', 'npcs', 'quests', 'skills', 'recipes', 'quest_chains'):
    filename = group + '.json'
    raw = (api / filename).read_bytes()
    assert hashlib.sha256(raw).hexdigest() == manifest['files'][filename]['sha256']
    rows = json.loads(raw)
    for row in rows:
        url = row.get('icon_url') or row.get('minimap_url')
        if url:
            prefix = 'https://osmsdataexplorer.com/data/'
            assert url.startswith(prefix) and '..' not in url
            png = (root / 'data' / url[len(prefix):]).read_bytes()
            assert png.startswith(b'\x89PNG\r\n\x1a\n') and png.endswith(b'IEND\xaeB`\x82')
            row['png'] = base64.b64encode(png).decode()
        for key in list(row):
            if key.endswith(('_url','_urls')) or key in ('description','level_descriptions','portals','stats','attacks','spec','scroll'):
                del row[key]
        if group in ('monsters','items'):
            for key in set(row) - {'id','name','png','spawns','level'}:
                del row[key]
    payload = json.dumps(rows, ensure_ascii=False, separators=(',', ':')).encode()
    target = dest / (filename + '.gz')
    target.write_bytes(gzip.compress(payload, mtime=0))
    print(group, len(rows), sum('png' in row for row in rows), target.stat().st_size)
