"""Offline browser regression. Requires Playwright and Chromium."""
import gzip
import tempfile
from pathlib import Path
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as folder, sync_playwright() as pw:
    path = Path(folder) / 'guide.html'
    path.write_bytes(gzip.decompress((root / 'Maple-Field-Atlas-R16.html.gz').read_bytes()))
    browser = pw.chromium.launch()
    for width in (390, 720, 1366):
        p = browser.new_page(viewport={'width': width, 'height': 800},
                             reduced_motion='reduce', offline=True, java_script_enabled=False)
        p.set_default_timeout(3000)
        p.goto(path.as_uri())
        p.locator('#vfields + span').click()
        assert p.locator('.field').count() == 241
        targets = p.locator('.field a').evaluate_all('(links) => links.map(a => a.hash.slice(1))')
        assert len(targets) == 822 and len(set(targets)) == 108
        assert set(targets) == set(p.locator('.mobband tr[id]:has(td:nth-child(5) details)').evaluate_all(
            '(rows) => rows.map(r => r.id)'))
        p.locator('.letters a[href="#field-h"]').click()
        field = p.locator('.field').filter(has=p.get_by_text('Henesys Hunting Ground I', exact=True))
        for key in (13, 3):
            field.locator(f'a[href="#enemy-{key}"]').click()
            row = p.locator(f'#enemy-{key}')
            assert row.is_visible() and p.locator('.mobband tbody tr:visible').count() == 1
            assert -1 <= row.bounding_box()['y'] < 800, row.bounding_box()
            row.locator('.drop-evidence summary').click()
            assert row.locator('.drop-evidence[open]').count() == 1
            p.go_back()
        assert p.locator('.mobband:visible').count() == 0
        p.locator('#v8 + span').click()
        assert p.locator('.mobband tbody tr:visible').count() == 13
        p.close()
        print('PASS', width)
    browser.close()
