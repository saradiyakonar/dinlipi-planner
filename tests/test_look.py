"""Every page, light and dark, small and large: nothing sticks out, every control has a name, words are readable, and every sheet fits."""
import re, sys
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from app import *
from pixels import *
PAGES = ['today', 'calendar', 'meals', 'work', 'study', 'money', 'library', 'wellbeing', 'goals', 'journal', 'notes', 'settings', 'work:meetings', 'work:shipped', 'meals:recipes']
CASES = [('light, smallest window', '2027-02-10T10:20:00', (1080, 700)), ('dark, laptop', '2027-01-06T21:20:00', (1440, 900)), ('light, large', '2027-07-20T13:00:00', (1900, 1050)), ('dark, smallest window', '2026-10-19T20:00:00', (1080, 700))]
CONTROLS = ('AXButton', 'AXTextField', 'AXTextArea', 'AXCheckBox', 'AXSlider', 'AXPopUpButton', 'AXLink', 'AXSwitch')
said = lambda e: (e['label'] or e['value'] or e['help']).strip()
lights = lambda e: e['y'] < 40 and e['x'] < 90  # the red, yellow and green buttons are the Mac's own
def names(l): return [f'no name: {e["role"]} at {round(e["x"])}, {round(e["y"])}' for e in l if e['role'] in CONTROLS and e['w'] > 1 and not lights(e) and l[e['box']]['role'] != 'AXScrollBar' and not (e['label'] or e['help'] or e['role'] == 'AXButton' and e['value'])]
def boxes(l, e):
    while e['box'] >= 0: e = l[e['box']]; yield e
def outside(l, W):
    out = []; room = lambda e: 11 if e['role'] == 'AXCheckBox' else 1.5  # ticks take clicks from a little way around them
    for i, e in enumerate(l):
        if e['role'] not in CONTROLS + ('AXStaticText', 'AXHeading') or e['w'] <= 1 or lights(e): continue
        for b in boxes(l, e):
            if b['role'] == 'AXScrollArea' and b['w'] < W - 200: break  # it scrolls sideways or on its own
            if b['role'] == 'AXGroup' and b['label'] and b['w'] > 200 and (e['x'] + e['w'] > b['x'] + b['w'] + room(e) or e['x'] < b['x'] - room(e)): out.append(f'sticks out of {b["label"][:30]}: {said(e)[:40]} by {round(max(e["x"] + e["w"] - b["x"] - b["w"], b["x"] - e["x"]))}'); break
        else:
            if e['x'] + e['w'] > W + 1: out.append(f'wider than the window: {said(e)[:40]}')
    return out
PAINTS = {'Teal', 'Green', 'Pink', 'Red', 'Orange', 'Yellow', 'Blue', 'Purple', 'Violet', 'Lime', 'Rose', 'Indigo', 'Sky', 'Mint', 'Coral'}  # these are dabs of colour, not words
MONTHS = 'January February March April May June July August September October November December'.split()
def faint(l, now):
    """Days of the month before or after, which are meant to be paler, and what's in them."""
    out = [e for e in l if (m := re.match(r'^\w+day \d+ (\w+)\b', e['label'])) and m[1] in MONTHS and m[1] != now and e['role'] == 'AXButton']
    return lambda e: any(o['x'] - 8 <= e['x'] < o['x'] + 100 and o['y'] - 8 <= e['y'] < o['y'] + 108 for o in out)
def words(a, own, W, H, seen, top=0, l=None):
    """Measures each bit of text on the screen now against the colour behind it. Text over a picture has no one colour behind it, so it's left to the eye."""
    w, h, crop = picture(a); k, out = w / W, []; l = l or own; pale = faint(l, MONTHS[int(a.ui['day'][5:7]) - 1])
    for e in own:
        t = said(e)
        if e['role'] not in ('AXStaticText', 'AXHeading', 'AXButton') or not t or e['off'] or e['w'] < 6 or e['h'] > 120 or lights(e) or e['y'] < top or e['y'] + e['h'] > H - 2 or e['x'] < 0 or e['x'] + e['w'] > W: continue
        if t in PAINTS or pale(e) or any(b['role'] == 'AXScrollArea' and not b['y'] - 1 <= e['y'] <= e['y'] + e['h'] <= b['y'] + b['h'] + 1 for b in boxes(l, e)): continue
        if e['role'] == 'AXButton' and (e['w'] > 420 or e['h'] > 60): continue
        i = (t, round(e['x']), e['role'])
        if i in seen: continue
        rows = crop(e['x'] + 1, e['y'] + 1, e['w'] - 2, e['h'] - 2, k); c = Counter(p for r in rows for p in r); n = sum(c.values())
        if not n: continue
        seen.add(i); bg, m = c.most_common(1)[0]
        if m < n * .42: continue
        L = light(bg); ink = max((contrast(light(p), L) for p, q in c.items() if q >= 2), default=1)
        if ink < 1.15: continue  # nothing is written here yet, or it is only a space
        tall = [any(contrast(light(p), L) > 1 + (ink - 1) / 2 for p in r) for r in rows]; run = best = 0
        for x in tall: run = run + 1 if x else 0; best = max(best, run)
        if ink < (3 if best / k >= 17 else 4.45): out.append(f'contrast {ink:.2f}: {e["role"][2:]} “{t[:40]}” at {round(e["x"])}, {round(e["y"])}')
    return out
def page(a, g, W, H):
    p, _, t = g.partition(':'); a('hush'); a('wheel', dy=-90000)
    if W == 1080: a('size', w=1440, h=900)  # made smaller while it's open, the way a hand would
    a.open(p, t or None); a.wait(.3)
    if W == 1080: a('size', w=W, h=H); a.wait(.4)
    out, seen, was = [], set(), None
    for n in range(14):
        l = a.look(); now = [(e['label'], round(e['y'])) for e in l]
        if now == was: break
        was = now
        if not n: out += names(l) + outside(l, W)
        out += words(a, l, W, H, seen, 250 if not n else 8); a('wheel', dy=H - 160); a.wait(.35)
    same(sorted(set(out))[:20], []); assert len(seen) > 5, 'read hardly any words'
B = lambda n, w=None: lambda a: a.click(n, 'Button', w)
def story(i):
    def f(a): e = a.show(a.find(re.compile(', story'), 'Button', a.group('Stories'))[i]['label'], 'Button'); a('click', x=e['x'] + e['w'] / 2, y=e['y'] + 35); a.get('Pause')
    return f
def did(a): story(1)(a); a.key('ArrowRight'); a.key('ArrowRight'); a.click('Did this today', 'Button')
def recipe(a): e = a.find(re.compile(', (made|not made)|want to try', re.I), 'Button')[0]; a('click', x=e['x'] + e['w'] / 2, y=e['y'] + 60)
def task(a): t = next(t for t in a.S['tasks'] if not t.get('done') and a.has(re.compile(re.escape(t['title'])), 'Button')); a.click(re.compile(re.escape(t['title'])), 'Button', fx=.4)
def meal(a): a.click(a.S['meals'][a.ui['day']]['dinner']['name'], 'Button')
def book(a): b = a.S['books'][0]['title']; a.click(re.compile('^' + re.escape(b)), 'Button')
def online(a): a.click('Add a recipe', 'Button'); a.click('Find a cover photo online', 'Button', i=-1)
SHEETS = [('today', 'did this today', did), ('today', 'story', story(0)), ('today', 'quick add', lambda a: a.key('n', 'cmd')), ('today', 'habit', B('Add a habit')), ('today', 'plan', B('Plan again')), ('today', 'widgets', B('Widgets')), ('work', 'project', B('Project')), ('work', 'task', task), ('work', 'shipped', B('Log shipped work')), ('study', 'subject', B('Subject')), ('study', 'exam', B('Add an exam')), ('money', 'budget', B('Edit budget')), ('money', 'bill', B('Add', 'Bills, SIPs and EMIs')), ('money', 'gullak', B('Add a gullak')), ('library', 'add a book', B('Add a book')), ('library', 'line', B('Line')), ('library', 'book', book), ('goals', 'goal', B('Add a goal')), ('notes', 'note', B('Write a note')), ('calendar', 'event', B('Event')), ('meals', 'meal', meal), ('settings', 'erase', B('Erase')), ('meals:recipes', 'recipe', recipe), ('meals:recipes', 'add a recipe', B('Add a recipe')), ('meals:recipes', 'photo finder', online)]
def sheet(a, g, f, W, H, name):
    p, _, t = g.partition(':'); a('hush'); a('wheel', dy=-90000); a.open(p, t or None); was = {e['label'] for e in a.look() if e['role'] == 'AXGroup'}; f(a); a.until(lambda: a.ui['sheet'] or a.ui['add'], 'it to open'); a.wait(.7); a.shot(f'sheet-{W}-{name}'.replace(' ', '-')); l = a.look(); out = names(l)
    # The sheet is the outermost named group that isn't a part of the page behind it.
    G = [e for e in l if e['role'] == 'AXGroup' and e['label'] and e['label'] not in was and 200 < e['w'] < W - 20 and abs(e['x'] + e['w'] / 2 - W / 2) < 60 and e['h'] > 100]
    if name in ('story', 'did this today'): G = []; x, y = a.get('Back'), a.get('Skip ahead'); out += [] if x['x'] >= 0 and x['y'] >= 0 and y['x'] + y['w'] <= W and y['y'] + y['h'] <= H else ['the story does not fit the window']
    elif not G and name != 'quick add': out.append('no named sheet')
    if G:
        s = max(G, key=lambda e: e['h'] * e['w']); i = l.index(s); own = [e for e in l if any(b is s for b in boxes(l, e))]
        if s['x'] < 0 or s['y'] < 0 or s['x'] + s['w'] > W + 1 or s['y'] + s['h'] > H + 1: out.append(f'does not fit the window: {round(s["x"])}, {round(s["y"])}, {round(s["w"])} by {round(s["h"])}')
        for e in own:
            if e['role'] in CONTROLS and e['w'] > 1 and (e['x'] + e['w'] > s['x'] + s['w'] + 1 or e['x'] < s['x'] - 1) and name not in ('story', 'did this today'): out.append(f'sticks out: {said(e)[:40]}')
        h = next((e for e in own if e['role'] == 'AXHeading'), None)
        if h and name not in ('story', 'did this today', 'book', 'recipe') and h['x'] - s['x'] < 18: out.append(f'the heading has no room beside it: {round(h["x"] - s["x"])}')
        out += words(a, own, W, H, set(), 0, l)
    for _ in range(4):
        if not (a.ui['sheet'] or a.ui['add']): break
        a.key('Escape'); a.wait(.35)
    a.closed(); same(sorted(set(out)), [])
def one_case(c):
    name, now, size = c; a = App(sample=True, now=now, size=size); a.update(lambda p: (p['settings'].update(motion='reduced'), habits_on(p), planned(p, now[:10]))); same(a.ui['dark'], name.startswith('dark'))
    n = steps(name, *[(g, lambda g=g: page(a, g, *size)) for g in PAGES]) + steps(name + ', sheets', *[(f'{g} {n}', lambda g=g, n=n, f=f: sheet(a, g, f, *size, n)) for g, n, f in SHEETS]); a.stop(); return n
want = sys.argv[1:]
with ThreadPoolExecutor(4) as x: sys.exit(bool(sum(x.map(one_case, [c for i, c in enumerate(CASES) if not want or str(i) in want]))))
