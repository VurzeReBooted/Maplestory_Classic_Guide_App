"""Check both directions of each community match in the release."""
import csv
import gzip
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
page = gzip.decompress((root / 'Maple-Field-Atlas-R16.html.gz').read_bytes()).decode()
mobs = dict(re.findall(r'<tr id="enemy-(\d+)">(.*?)</tr>',page,re.S))
items = dict(re.findall(r'id="catalog-(\d+)"><summary>(.*?)</details>',page,re.S))
assert page.count('class="community-loot"') == 92
assert page.count('class="community-sources"') == 293
assert page.count('class="block dropmatch reports"') == 93
matches = 0
with (root / 'data/community.tsv').open() as stream:
    rows = list(csv.DictReader(stream,delimiter='\t'))
assert len(rows) == 641
for row in rows:
    mid = row['enemy_id']
    key = row['candidate_item_ids']
    assert 'No local drop evidence' not in mobs[mid]
    loot = mobs[mid].split('class="community-loot">')[1].split('</li>')[0]
    if key.isdigit():
        matches += 1
        assert f'<small>#{key}</small>' in loot
        sources = items[key].split('class="community-sources">')[1].split('</p>')[0]
        assert f'#{mid} ' in sources
    elif key.startswith('name:'):
        assert key[5:] + ' (no catalog match)' in loot
    else:
        for candidate in key.split(','):
            assert 'class="community-sources"' not in items[candidate]
assert matches == 565
print('PASS: 641 community pairs, 565 unique-name joins, 76 unresolved names kept off exact cards')
