"""Offline browser regression. Requires Playwright and Chromium."""
import gzip
import os
import tempfile
from pathlib import Path
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as folder, sync_playwright() as pw:
    path = Path(folder) / 'guide.html'
    path.write_bytes(gzip.decompress((root / 'Maple-Field-Atlas-R20.html.gz').read_bytes()))
    browser = pw.chromium.launch(executable_path=os.getenv('ATLAS_CHROME'))
    for width in (390, 720, 1366):
        p = browser.new_page(viewport={'width': width, 'height': 880}, offline=True, reduced_motion='reduce')
        p.set_default_timeout(12000)
        errors = []
        p.on('pageerror', lambda error: errors.append(str(error)))
        p.goto(path.as_uri())
        p.locator('.landscape img').evaluate('img => img.decode()')
        if os.getenv('CI'):
            p.screenshot(path=f'atlas-{width}.jpg', type='jpeg', quality=85)
        assert not errors, errors
        assert p.evaluate('document.documentElement.scrollWidth <= innerWidth'), width
        assert p.locator('#trail button strong').count() == 3
        assert p.locator('.record-symbol img[alt="Crafted item"]').count() > 0
        assert p.locator('.record-symbol img[alt="Quest contact"]').count() > 0
        p.locator('#branch-filters button', has_text='Thief').click()
        assert p.locator('.job-branch:visible').count() == 2
        p.locator('.job-branch[for="vba"]').click()
        p.locator('#view-job-vba').wait_for()
        p.keyboard.press('/')
        p.keyboard.type('Green Mushroom')
        p.keyboard.press('Enter')
        p.locator('#enemy-13.search-hit').wait_for()
        p.locator('.profile-shortcut').click()
        p.locator('#pname').wait_for()
        p.locator('#qmode').select_option('done')
        p.locator('#qrows .guide-hint').wait_for()
        p.locator('#qrows button').first.click()
        p.locator('button[data-tab="apPanel"]').click()
        p.locator('#right').select_option('1332009')
        p.locator('#rightPreview img').wait_for()
        assert p.evaluate('document.documentElement.scrollWidth <= innerWidth'), width
        if os.getenv('CI'):
            p.screenshot(path=f'atlas-gear-{width}.jpg', type='jpeg', quality=85)
        assert not errors, errors
        p.close()
        print('PASS interactive', width, flush=True)
    for width in (390, 720, 1366):
        p = browser.new_page(viewport={'width': width, 'height': 800},
                             reduced_motion='reduce', offline=True, java_script_enabled=False)
        p.set_default_timeout(10000)
        p.goto(path.as_uri())
        if width <= 1000: p.locator('.nav-trigger').click()
        p.locator('#vfields + span').click()
        if width <= 1000: p.locator('.shade').click(position={'x':width-10,'y':100})
        assert p.locator('article.field').count() == 241
        targets = p.locator('article.field a').evaluate_all('(links) => links.map(a => a.hash.slice(1))')
        assert len(targets) == 822 and len(set(targets)) == 108
        assert set(targets) == set(p.locator('.mobband tr[id]:has(td:nth-child(5) details)').evaluate_all(
            '(rows) => rows.map(r => r.id)'))
        p.locator('.letters a[href="#field-h"]').click()
        field = p.locator('article.field').filter(has=p.get_by_text('Henesys Hunting Ground I', exact=True))
        for key in (13, 3):
            field.locator(f'a[href="#enemy-{key}"]').click()
            row = p.locator(f'#enemy-{key}')
            assert row.is_visible() and p.locator('.mobband tbody tr:visible').count() == 1
            assert -1 <= row.bounding_box()['y'] < 800, row.bounding_box()
            row.locator('.drop-evidence summary').click()
            assert row.locator('.drop-evidence[open]').count() == 1
            p.go_back()
        assert p.locator('.mobband:visible').count() == 0
        if width <= 1000: p.locator('.nav-trigger').click()
        p.locator('#v8 + span').click()
        if width <= 1000: p.locator('.shade').click(position={'x':width-10,'y':100})
        assert p.locator('.mobband tbody tr:visible').count() == 13
        p.close()
        print('PASS', width)
    browser.close()
