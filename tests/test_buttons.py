"""Presses every button on every page, in an empty planner and a full one. A button that changes nothing fails."""
import copy, sys
from concurrent.futures import ThreadPoolExecutor
from app import *
# Today has the most to press, so it's shared out between three apps.
PAGES = ['today#0', 'today#1', 'today#2', 'calendar', 'meals', 'work', 'study', 'money', 'library', 'wellbeing', 'goals', 'journal', 'notes', 'settings', 'work:meetings', 'work:shipped', 'meals:recipes', 'work:code', 'work:mine']
def go(a, g): p, _, t = g.partition(':'); a('ui', page=p, tab=t if t and t not in ('recipes', 'mine') else 'board', meals='recipes' if t == 'recipes' else 'week', side='mine' if t == 'mine' else 'team', book=None, recipe=None)
def buttons(a): l = a.look(); return [e for e in l if e['role'] in ('AXButton', 'AXCheckBox', 'AXSwitch', 'AXPopUpButton') and e['w'] > 2 and not e['off'] and not (e['y'] < 40 and e['x'] < 90 and not e['label']) and l[e['box']]['role'] != 'AXScrollBar']
def key(e): return e['role'], e['label'], round(e['w']), round(e['h'])
def face(a): s = a.state(); s['ui'].pop('min'); return json.dumps([s[k] for k in ('planner', 'ui', 'toasts', 'opened', 'copied', 'work', 'pings', 'asked')], sort_keys=True), [(e['role'], e['label'], e['value'], e['on'], e['off'], round(e['x']), round(e['y'])) for e in a.look()]
def still(a):
    was = None
    for _ in range(30):
        x = face(a)
        if x == was: return x
        was = x; a.wait(.06)
    return was
def reset(a, saved, g):
    for _ in range(5):
        if not a.ui['sheet']: break
        a.key('Escape'); a.wait(.15)
    a.key('Escape'); a('hush'); a('plan', planner=saved); go(a, g); a('wheel', dy=-20000); a.wait(.1)
def press(a, saved, g):
    g, _, share = g.partition('#')
    reset(a, saved, g); a.wait(.5); todo, seen, dead = [key(e) for e in buttons(a)], set(), []; assert len(todo) > 5, 'found no buttons'; todo = todo[int(share)::3] if share else todo
    for k in todo:
        if k in seen: continue
        seen.add(k); reset(a, saved, g); still(a); e = next((e for e in buttons(a) if key(e) == k), None)
        if not e or e['on'] and 'Check' not in e['role'] and 'Switch' not in e['role']: continue
        for go_ in range(4):
            if e['y'] < 70 and e['x'] > 100 or e['y'] + e['h'] > 780 or e['y'] < 0 or a.hidden(e, e['y'] + e['h'] / 2): a.reveal(e); a.wait(.15); e = next((e for e in buttons(a) if key(e) == k), e)
        # A real hand passes over it first, and that alone may light something up.
        x, y = e['x'] + e['w'] / 2, e['y'] + e['h'] / 2; a('move', x=x, y=y); a.wait(.1); was = still(a); a('click', x=x, y=y); ok = False
        for _ in range(12):
            a.wait(.06)
            if face(a) != was: ok = True; break
        if not ok: dead.append(f'{e["label"] or "(no name)"} at {round(x)}, {round(y)}')
    reset(a, saved, g); same(dead, [], 'these do nothing'); return len(seen)
def one_app(c):
    full, part = c; a = App(sample=True); bad = 0
    def empty(p):
        for k, v in p.items():
            if isinstance(v, list): p[k] = []
            elif isinstance(v, dict) and k not in ('profile', 'settings'): p[k] = {}
    if not full: a.update(empty)
    a.update(lambda p: (p['settings'].update(motion='reduced'), habits_on(p), planned(p) if full else None, p['tasks'].append({**p['tasks'][0], 'id': 'old', 'title': 'An old one', 'done': False, 'doneAt': None, 'due': '2027-02-03', 'focus': None}) if full else None)); saved = a.S
    for g in [g for i, g in enumerate(PAGES) if i % 3 == part and (len(sys.argv) < 2 or g.partition('#')[0] in sys.argv[1:])]:
        t = time.time()
        try: n = press(a, saved, g); print(f'ok   buttons, {"full" if full else "empty"}: {g}, {n} pressed ({round((time.time() - t) * 1000)}ms)', flush=True)
        except (AssertionError, SystemExit) as e:
            bad += 1; print(f'FAIL buttons, {"full" if full else "empty"}: {g}\n      {e}', flush=True)
            if isinstance(e, SystemExit): return bad
    a.stop(); return bad
with ThreadPoolExecutor(6) as x: sys.exit(bool(sum(x.map(one_app, [(f, i) for f in (False, True) for i in range(3)]))))
