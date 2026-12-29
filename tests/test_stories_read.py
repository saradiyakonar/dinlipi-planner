"""Every story's words are readable over its own picture. Three apps take a third of the stories each."""
import datetime, re, sys
from concurrent.futures import ThreadPoolExecutor
from app import *
from pixels import *
NAMES = 18; INK = .87  # the paler of the two whites the words are written in
def third(k):
    a = App(sample=True, now='2027-02-27T09:00:00'); a.update(lambda p: p['settings'].update(motion='reduced')); seen, low = [], []; day = datetime.date(2027, 2, 27)
    for n in range(14):
        if len(seen) == NAMES: break
        a('clock', now=f'{day + datetime.timedelta(n)}T09:00:00'); a.wait(.4); a('wheel', dy=-20000)
        for name in [e['label'].split(', story')[0] for e in a.find(re.compile(', story'), 'Button', a.group('Stories'))]:
            if name in seen: continue
            seen.append(name)
            if (len(seen) - 1) % 3 != k: continue
            e = a.show(re.compile('^' + re.escape(name) + ', story'), 'Button'); a('click', x=e['x'] + e['w'] / 2, y=e['y'] + 35); a.get('Pause'); a.wait(.4)
            for i in range(3):
                if i: a.key('ArrowRight'); a.wait(.6 if i == 2 else .3)
                t = [x for x in a.find(None, 'StaticText', a.group(re.compile('^Story: ')))][1:]; assert t, f'{name} has no words'; l, y = min(x['x'] for x in t), min(x['y'] for x in t); r, b = max(x['x'] + x['w'] for x in t), max(x['y'] + x['h'] for x in t)
                a('bare', on=True); a.wait(.12); w, h, crop = picture(a); a('bare', on=False); m = max(light(p) for row in crop(l, y, r - l, b - y, w / 1440, 2) for p in row); c = INK / (m + .05) if INK / (m + .05) else 0
                if c < 4.5: low.append(f'{name} {i + 1}: {c:.2f}')
            a.key('Escape'); a.until(lambda: not a.group(re.compile('^Story: ')), 'the story to close'); a.wait(.15)
    same(a.stop().count('Fatal'), 0); return seen, low
def read():
    with ThreadPoolExecutor(3) as x: r = list(x.map(third, range(3)))
    for seen, _ in r: same(len(seen), NAMES, 'saw every story')
    same([x for _, low in r for x in low], [])
sys.exit(bool(steps('stories', ('words are readable over every picture', read))))
