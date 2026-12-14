"""Shared offline navigation, icon set and illustrated class landing page."""
import base64
import gzip

icons = {
'v7':'M12 6Q7 3 2 5v14q5-2 10 1 5-3 10-1V5q-5-2-10 1v14',
'vplan':'M16 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21v-2a6 6 0 0 1 6-5h4a6 6 0 0 1 6 5v2',
'vjournal':'M9 5H5v16h14V5h-4M9 3h6v4H9zM8 13l3 3 5-6',
'v8':'M4 12C4 3 20 3 20 12H4ZM8 12l-1 5q0 4 5 4t5-4l-1-5M9 9h.3M15 8h.3M11 16v1M14 16v1',
'vfields':'M3 6l6-3 6 3 6-3v15l-6 3-6-3-6 3ZM9 3v15M15 6v15',
'vdirectory':'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0ZM16 8l-2.5 5.5L8 16l2.5-5.5Z',
'v9':'M12 2C10 6 5 10 5 14a7 7 0 0 0 14 0c0-4-5-8-7-12ZM9 14q0 3 3 3',
'vitem':'M9 3h6M10 3v6L4 18q-1 3 2 3h12q3 0 2-3l-6-9V3M7 14h10',
'vcatalog':'M3 8h18v13H3zM7 8V6a5 4 0 0 1 10 0v2M3 13h18M10 13v2h4v-2',
'v5':'M4 4l4 1 12 13-2 2L5 8ZM20 4l-4 1-3 4M4 18l5-5m6 5 4-4M5 14l5 5',
'v6':'M12 3l10 5-10 5L2 8zM2 12l10 5 10-5M2 16l10 5 10-5',
'search':'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0ZM15 15l6 6',
'menu':'M3 6h18M3 12h18M3 18h18',
'arrow':'M4 12h16m-6-6 6 6-6 6',
'pin':'M19 10q0 5-7 11-7-6-7-11a7 7 0 0 1 14 0ZM14 10a2 2 0 1 1-4 0 2 2 0 1 1 4 0',
'star':'M12 2l2.4 7.5L22 12l-7.6 2.5L12 22l-2.4-7.5L2 12l7.6-2.5z'}
def icon(key):
    return f'<svg class="glyph" viewBox="0 0 24 24" aria-hidden="true"><path d="{icons[key]}"/></svg>'

def generate(root,jobs,output,emit):
    def start(name):
        output.append('fn '+name+'(f: *u8) {')
    start('canopy_style')
    emit((root/'source/canopy.css').read_text())
    output.append('}')
    start('canopy_nav')
    logo='<svg viewBox="0 0 40 42" class="leaf" aria-hidden="true"><path fill="#ff984c" d="M20 0l5 10 6-3-3 13 7-6 1 5 4 1-11 11 2 4-10-2 1 8h-4l1-8-10 2 2-4L0 20l5-1 1-5 7 6L10 7l6 3z"/><path fill="#ffd17d" d="M20 8v21L9 21l10 5z"/></svg>'
    emit('<input type="checkbox" id="open-nav" aria-label="Open menu"><div class="workspace"><aside class="rail" aria-label="Atlas navigation">')
    emit(f'<label class="brand" for="v7">{logo}<span>Maple Field Atlas<small>Classic World</small></span></label>')
    def nav(key,title):
        check=' checked' if key=='v7' else ''
        emit(f'<label class="control"><input type="radio" name="view" id="{key}"{check}><span>{icon(key)}{title}</span></label>')
    emit('<p class="sidehead">Adventure</p>')
    nav('v7','Class guides')
    nav('vplan','Character planner')
    nav('vjournal','Quest journal')
    emit('<p class="sidehead">Explore</p>')
    nav('v8','Bestiary')
    nav('vfields','Hunting maps')
    nav('vdirectory','World guide')
    nav('v5','Quests &amp; bosses')
    emit('<p class="sidehead">Loot &amp; gear</p>')
    nav('vcatalog','Item catalog')
    nav('v9','Drop chances')
    nav('vitem','Item guide')
    nav('v6','World systems')
    emit('<details class="job-index"><summary>Jump to a job</summary>')
    for job in jobs:
        output.append(f'  radio(f,"view","{job["key"]}","{job["name"]}",false)')
    emit('</details><details class="credits"><summary>About this guide</summary><a href="#sources">Sources and coverage</a><p>R20 • Dec 9 patch</p></details></aside><label for="open-nav" class="shade" aria-label="Close menu"></label>')
    emit('<main class="content" id="atlas-reference" tabindex="-1"><div class="toolbar">')
    emit(f'<label class="nav-trigger" for="open-nav" aria-label="Menu">{icon("menu")}</label>')
    emit(f'<div class="finder" hidden>{icon("search")}<input id="atlas-search" type="search" aria-label="Search the atlas" placeholder="Search jobs, monsters, items, quests…" autocomplete="off"><kbd>/</kbd><div id="matches" hidden></div></div>')
    emit(f'<label class="profile-shortcut" aria-label="Open character planner" for="vplan">{icon("vplan")}<span id="active-name">My character</span></label></div>')
    output.append('}')
    start('canopy_banner')
    picture=base64.b64encode(gzip.decompress((root/'data/canopy.webp.gz').read_bytes())).decode()
    emit('<div class="landscape"><img alt="" width="2172" height="724" src="data:image/webp;base64,')
    for i in range(0,len(picture),8000):
        emit(picture[i:i+8000])
    emit('"><div><p>MapleStory Classic World</p><h1>Choose your path</h1><span>Explore all 15 jobs, from your first skill to level 100.</span>')
    emit(f'<label for="vplan">Plan a character {icon("arrow")}</label></div></div>')
    output.append('}')
