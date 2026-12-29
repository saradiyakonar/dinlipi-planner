"""Making the cards on Today bigger and smaller."""
import re
from app import *
a = App(sample=True); NAMES = {'water': 'Water', 'mood': 'How do you feel?', 'tasks': 'Today’s tasks', 'house': 'Round the house', 'money': 'Money', 'sleep': 'Sleep'}
a.update(lambda p: p['settings'].update(today=list(NAMES))); a.wait(.8); a('click', x=500, y=20); a.wait(.3)
def box(n): return a.show(n, 'Group')
def sizes(): return a.S['settings'].get('sizes') or {}
def up(n): e = box(n); a('wheel', dy=e['y'] - 120); a.wait(.35); return a.get(n, 'Group')
def corner(n, dx, dy): e = up(n); x, y = e['x'] + e['w'] - 12, e['y'] + e['h'] - 12; a.drag((x, y), (x + dx, y + dy)); a.wait(.7); return e, a.get(n, 'Group')
def taller(): was, now = corner('Water', 0, 90); assert abs(now['h'] - was['h'] - 90) <= 12 and abs(now['w'] - was['w']) < 3, (was, now); same(sizes()['water'].get('span'), None); a.shot('taller')
def wider(): was, now = corner('Water', 330, 0); assert now['w'] > was['w'] * 1.8, (was, now); same(sizes()['water']['span'], 8); a.shot('wider')
def undo(): a.click('Undo', i=-1); a.wait(.6); same(sizes()['water'].get('span'), None); assert sizes()['water']['h']
def shorter():
    was, now = corner('Today’s tasks', 0, -400); same(sizes()['tasks']['h'], 150); assert abs(now['h'] - 150) < 3, now; a.shot('shorter')
def edge():
    e = up('Sleep'); y = e['y'] + e['h'] / 2; a.drag((e['x'] + e['w'] - 4, y), (e['x'] + e['w'] + 330, y)); a.wait(.7); same(sizes()['sleep'], {'span': 8}); assert a.get('Sleep', 'Group')['w'] > e['w'] * 1.8
def apart():
    l = [(n, a.get(n, 'Group')) for n in NAMES.values() if a.has(n, 'Group')]
    for i, (n, p) in enumerate(l):
        for m, q in l[i + 1:]: assert min(p['x'] + p['w'], q['x'] + q['w']) - max(p['x'], q['x']) < 2 or min(p['y'] + p['h'], q['y'] + q['h']) - max(p['y'], q['y']) < 2, (n, 'is over', m)
def carried(): was = a.S['settings']['today']; w = up('Water'); m = a.get('How do you feel?', 'Group'); a.drag((w['x'] + w['w'] * .6, w['y'] + 14), (m['x'] + m['w'] / 2, m['y'] + 60)); a.wait(.8); assert a.S['settings']['today'] != was; assert sizes()['water']['h']; apart()
def day():
    e = up('Your day'); x, y = e['x'] + e['w'] / 2, e['y'] + e['h'] - 4; a.drag((x, y), (x, y + 120)); a.wait(.6); n = a.get('Your day', 'Group'); assert abs(n['h'] - e['h'] - 120) <= 12, (e['h'], n['h']); a.shot('day'); assert sizes()['day']['h'] > 300
def kept():
    global a
    a.wait(.6); was = sizes(); d = a.dir; a.stop(); a = App(dir=d); a.wait(.6); same(sizes(), was); assert abs(a.show('Today’s tasks', 'Group')['h'] - 150) < 3
def usual(): e = up('Today’s tasks'); a.click('Today’s tasks', 'Group', fx=(e['w'] - 12) / e['w'], fy=(e['h'] - 12) / e['h'], n=2); a.wait(.6); assert 'tasks' not in sizes(), sizes(); assert a.get('Today’s tasks', 'Group')['h'] > 160
bad = steps('sizes', ('taller by the corner', taller), ('wider by the corner', wider), ('undo', undo), ('shorter than what’s in it', shorter), ('wider by the side', edge), ('nothing on top of anything', apart), ('still carried about', carried), ('the timeline too', day), ('twice on the corner', usual) , ('remembered', lambda: (corner('Today’s tasks', 0, -400), kept())))
print(a.stop()[-600:]); raise SystemExit(bad)
