"""Validate the released directory against the actual rendered bestiary."""
import gzip
from collections import Counter
import html
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
page = gzip.decompress((root / 'Maple-Field-Atlas-R20.html.gz').read_bytes()).decode()
expected = set()
for key, row in re.findall(r'<tr id="enemy-(\d+)">(.*?)</tr>', page, re.S):
    maps = re.search(r'Show map references</summary>(.*?)</details>', row)
    if maps:
        expected.update((field, key) for field in html.unescape(maps[1]).split(' · '))
actual = []
for name, links in re.findall(r'<article class="field"><h4>(.*?)</h4>(.*?)</article>', page, re.S):
    actual.extend((html.unescape(name), key) for key in re.findall(r'href="#enemy-(\d+)"', links))
assert set(actual) == expected and len(actual) == len(expected) == 822
assert len({name for name, key in actual}) == 241
assert len({key for name, key in actual}) == 108
ids = Counter(re.findall(r' id="([^"]+)"', page))
for target in set(re.findall('href="#(.*?)"', page)):
    assert ids[target] == 1, target
print('PASS: 241 map names, 822 unique references, 108 enemies, all fragment destinations')
