"""Making it yours: income, pages on and off, and the widgets on Today."""
import re
from app import *
a = App(sample=True, page='money')
def last(): return a.S['txns'][-1]
def today(): return a.S['settings']['today']
def edit(): a('wheel', dy=-20000); a.click('Widgets', 'Button'); a.get('What’s on Today')
def done(): a.click('Done', 'Button', i=-1); a.closed()
def side(n): return any(e['x'] < 100 for e in a.find(n, 'Button'))
def widget(n, wait=5): return a.get(n, 'Group', wait=wait)
def income():
    n = len(a.S['txns']); a.shot('money'); a.click('Add income', 'Button'); assert a.get('Add income', 'Button', i=-1)['off']
    a.fill('How much (₹)', '48k', i=-1); a.get(re.compile('₹48,000')); a.click('Salary', i=-1); a.shot('income'); a.click('Add income', 'Button', i=-1); a.closed()
    t = last(); same([t['amount'], t['type'], t['cat'], t['note'], t['date'], t['mode']], [48000, 'in', 'income', 'Salary', D, 'bank']); a.click('Undo', i=-1); a.until(lambda: len(a.S['txns']) == n, 'undone')
def either():
    def got(way, amount): a.until(lambda: (last()['type'], last()['amount']) == (way, amount), f'{amount} {way}')
    a.fill('Add a spend', 'freelance 5000'); a.get('Add money that came in'); a.key('Enter'); got('in', 5000)
    a.click('Came in'); a.fill('Add money that came in', 'Priya 700', enter=True); got('in', 700); a.fill('Add a spend', 'coffee 180', enter=True); got('out', 180)
def off():
    a.open('settings'); a.click('Money', 'CheckBox'); a.until(lambda: not side('Money'), 'Money to leave the side'); assert not a.has('Today', 'CheckBox'); a.click('Calendar', 'CheckBox'); a.shot('pages'); assert not side('Calendar') and side('Meals')
    a.open('today'); widget('Goals'); assert not [n for n in ('Money', 'Coming up', 'Countdown') if a.has(n, 'Group')]
    a.key('2', 'cmd'); a.wait(.2); same(a.ui['page'], 'meals'); a.key('n', 'cmd'); a.wait(.3); a.type('coffee 180'); a.wait(.3); assert not a.has(re.compile('^(Spend|Spent)')); a.key('Escape'); a.closed()
    go = [m['label'] for m in next(m for m in a('menus')['menus'] if m['label'] == 'Go')['sub']]; assert 'Money' not in go and 'Meals' in go, go
def on(): a.open('settings'); a.click('Money', 'CheckBox'); a.click('Calendar', 'CheckBox'); assert side('Money') and a.S['txns']; a.open('today'); widget('Money'); widget('Coming up')
def change(): edit(); a.shot('widgets'); a.click('Add Bills due'); same(today()[-1], 'bills'); a.click('Move Bills due up'); same(today()[-2], 'bills'); a.click('Take Breathe off Today'); assert 'breathe' not in today(); done(); widget('Bills due'); assert not a.has('Breathe', 'Group')
def drag():
    edit(); g = lambda n: a.show(f'Take {n} off Today'); t = g('Today’s tasks')
    # The handle sits at the left of its row.
    b = a.get('Take Goals off Today'); left = a.get('On Today', 'Group')['x'] + 16; a.drag((left, b['y'] + b['h'] / 2), (left, t['y'] - 8)); a.until(lambda: today().index('goals') < today().index('tasks'), 'goals first'); done()
def every():
    a.open('today')
    a.update(lambda p: p.update(marks=[]))
    a.update(lambda p: p['settings'].update(today=['week', 'habits', 'heatwork', 'upcoming', 'prs', 'doing', 'cook', 'month', 'bills', 'heatmine', 'line', 'exams', 'revise', 'pinned', 'stories', 'water', 'schedule', 'tasks', 'meals', 'mood', 'money', 'library', 'sleep', 'tree', 'breathe', 'countdown', 'consistency', 'balance', 'goals', 'bazaar'])); widget('Goals'); a.wait(1.2)
    named = lambda e: e['role'] == 'AXGroup' and e['label'] and e['w'] > 250 and e['x'] > 90
    def outer(l, e):
        while e['box'] >= 0:
            e = l[e['box']]
            if named(e): return False
        return True
    try:
        # Cards keep their own heights and pack into columns: none on top of another, and no hole another card could have gone in, however wide the window.
        for w, z in ((1440, 0), (1080, 0), (1893, 3)):  # the widest is zoomed out, so it still fits on the laptop's screen
            k = 1.2 ** (-z / 2); a('menu', what='zoom0'); [a('menu', what='zoom-') for _ in range(z)]; a('size', w=round(w * k), h=900); a.wait(.9); l = a.look(); [e.update({f: e[f] / k for f in 'xywh'}) for e in l]; cards = [e for e in l if named(e) and outer(l, e) and e['label'] not in ('Pages',)]; assert len(cards) >= 27, [e['label'] for e in cards]
            # Library's own frame counts wallpaper that's cut off at its edges, so sideways it's given a little slack.
            slack = lambda e: 50 if e['label'] == 'Library' else 2
            for n, p in enumerate(cards):
                for q in cards[n + 1:]: s = max(slack(p), slack(q)); assert min(p['x'] + p['w'], q['x'] + q['w']) - max(p['x'], q['x']) < s or min(p['y'] + p['h'], q['y'] + q['h']) - max(p['y'], q['y']) < 2, (w, p['label'], 'is over', q['label'])
            left, right = min(e['x'] for e in cards if e['label'] != 'Library'), max(e['x'] + e['w'] for e in cards if e['label'] != 'Library'); assert right <= w + 2; top = min(e['y'] for e in cards if e['label'] == 'Habits')
            # The countdown is a picture with no heading, so it's looked for by its words.
            count = lambda x, y0, y1: any(e['label'] == 'Countdown to' or re.search(r'days?( to .*)?$', e['label'] + e['value']) for e in l if y0 < e['y'] < y1 and abs(e['x'] - x) < 420)
            for x in [left + (right - left) * (k + .5) / 12 for k in range(12)]:
                down = sorted((e for e in cards if e['x'] <= x <= e['x'] + e['w'] and e['y'] >= top), key=lambda e: e['y'])
                for p, q in zip(down, down[1:]): y0, y1 = p['y'] + p['h'], q['y']; assert y1 - y0 < 150 or count(x, y0, y1), (w, round(y1 - y0), 'empty between', p['label'], q['label'])
    finally: a('menu', what='zoom0'); a('size', w=1440, h=900); a.wait(.6)
    if os.environ.get('SHOTS'):
        a('wheel', dy=-20000)
        for i in range(7): a.shot(f'all-{i}'); a('wheel', dy=760)
def nothing(): a.update(lambda p: p['settings'].update(today=[])); a('wheel', dy=-20000); a.click('Choose widgets'); a.click('Back to how it was'); done(); same(len(today()), 17); widget('Goals')
def kept():
    global a
    edit(); a.click('Take Stories off Today'); done(); a.wait(.9); d = a.dir; a.stop(); a = App(dir=d); widget('Goals'); assert not a.has('Stories', 'Group')
bad = steps('yours', ('income has its own button', income), ('the box takes either, and knows which', either), ('turning a page off takes it, and everything of it, away', off), ('and turning it back on brings it all back', on), ('add, move and take off widgets', change), ('drag one to the top', drag), ('every widget there is, packed with no holes', every), ('nothing at all, then back to how it was', nothing), ('your Today is remembered', kept))
print(a.stop()); raise SystemExit(bad)
