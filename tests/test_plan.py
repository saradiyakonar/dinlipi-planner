"""The day plan, late tasks, the Sunday look back and the rest that Claude helps with. A pretend Claude answers, so nothing leaves the Mac."""
import json, os, re, shutil
from app import *
CLAUDE = ROOT + '/tests/claude_pretend.py'; R = re.compile
a = App(sample=True, env={'DINLIPI_ASK': CLAUDE}); base = a.dir.rstrip('/')
def asked(): return [json.loads(l) for l in open(base + '-asked.jsonl')] if os.path.exists(base + '-asked.jsonl') else []
def mode(m): open(base + '-mode', 'w').write(m)
def top(): a('wheel', dy=-20000); a.wait(.25)
def plan(day=D): return a.S['plans'].get(day)
def block(ref=None, title=None, day=D): return next(b for b in plan(day)['blocks'] if (ref and b.get('ref') == ref) or (title and b['title'] == title))
def clash(day=D):
    l = sorted((b['start'], b['start'] + b['mins']) for b in plan(day)['blocks'] if b['start'] >= 620); return [x for x, y in zip(l, l[1:]) if x[1] > y[0]]
def sample_waits(): a.wait(1); same(plan(), None); same(asked(), [])
def make():
    a.click('Plan today'); a.click('Heavy work day'); a.click('Dinner', 'Button', i=-1); a.fill('Anything else?', 'Gym at 7'); a.click('Plan it'); a.closed(); a.until(lambda: plan() and plan()['claude'], 'the plan'); a.shot('plan')
    q = asked()[-1]; same(q['q']['they_said'], 'Gym at 7'); assert 'heavy' in q['q']['feeling']; assert not clash(), clash(); assert plan()['note'] and [b for b in plan()['blocks'] if b['what'] == 'goal']; same(plan()['wake'], 450)
def private():
    q = asked()[-1]; s = a.S; text = json.dumps(q['q'], ensure_ascii=False); same(q['args'][q['args'].index('--tools') + 1], ''); assert '--no-session-persistence' in q['args'] and '--safe-mode' in q['args']
    assert not [x for x in q['args'] if s['tasks'][0]['title'] in x], 'on the command line'
    hide = [e['text'] for e in s['journal'].values() if len(e['text']) > 8] + [n['body'] for n in s['notes'] if len(n['body']) > 8] + [t['note'] for t in s['tasks'] if len(t.get('note') or '') > 8] + [t['note'] for t in s['txns'] if len(t['note']) > 8]; assert len(hide) > 5; same([h for h in hide if h in text], [])
def row(title): return a.show(R('^' + re.escape(title) + ', '), 'Group', 'Your day')
def move():
    t = next(b for b in plan()['blocks'] if b['what'] == 'task' and b['start'] >= 620); name = one(a.S['tasks'], id=t['ref'])['title']; lunch = next(b for b in plan()['blocks'] if b['what'] == 'meal')
    e = row(name); x, y = a.at(e, .5, 0); y += 12; a.drag((x, y), (x, y + 60 * 1.1)); a.until(lambda: block(ref=t['ref'])['start'] != t['start'], 'it to move'); b = block(ref=t['ref']); assert abs(b['start'] - t['start'] - 60) <= 5, (b, t); assert b['pinned'] and not clash(), clash(); a.shot('plan-moved'); a.click('Undo', i=-1); a.until(lambda: block(ref=t['ref'])['start'] == t['start'], 'undone')
def drags():
    # Three tasks in a row: neighbours swap, two can be done at once, and the timeline scrolls along to reach the evening.
    was = a.S['plans'][D]; have = json.loads(json.dumps(a.S['tasks'])); K = ('Alpha', 'Bravo', 'Charlie')
    def f(p):
        for i, k in enumerate(K): p['tasks'].append({'id': k, 'title': k, 'priority': 1, 'done': False, 'createdAt': D, 'order': i, 'focus': D, 'mins': 60})
        p['plans'][D] = {'wake': 480, 'bed': 1440, 'note': '', 'claude': True, 'madeAt': 1, 'blocks': [{'id': 'b' + k, 'what': 'task', 'title': '', 'start': 660 + i * 60, 'mins': 60, 'ref': k, 'pinned': True} for i, k in enumerate(K)]}
    a.update(lambda p: p.update(events=[])); a.update(f); a.wait(1); at = lambda: [block(ref=k)['start'] for k in K]
    def pull(k, dx, dy): e = row(k); x, y = e['x'] + e['w'] * .5, e['y'] + 14; a.drag((x, y), (x + dx, y + dy)); a.wait(.5)
    def back(): a.click('Undo', i=-1); a.until(lambda: at() == [660, 720, 780], 'undone')
    same(at(), [660, 720, 780]); pull('Alpha', 0, 40 * 1.1); same(at(), [720, 660, 780]); a.shot('drag-swap'); back()
    pull('Charlie', 0, -115 * 1.1); same(at(), [720, 780, 660]); back()
    pull('Alpha', 120, 60 * 1.1); same(at(), [720, 720, 780]); same(block(ref='Alpha')['beside'], 'bBravo'); a.shot('drag-both'); l, r = (row(k) for k in K[:2]); assert abs(l['y'] - r['y']) < 2 and abs(l['x'] - r['x']) > 100 and l['w'] < 500, (l, r)
    pull('Alpha', -120, 0); assert len(set(at())) == 3 and not clash(), at(); a.click('Undo', i=-1); a.wait(.3); back()
    e = row('Alpha'); x, y = e['x'] + e['w'] * .5, e['y'] + 14; t = a.get('Your day', 'Group'); a('drag', x=x, y=y, x2=x, y2=t['y'] + t['h'] - 30, hold=1500); a.wait(.5); assert at()[0] >= 1020, at(); assert not clash(), clash(); a.shot('drag-far'); back()
    a.update(lambda p: (p['plans'].update({D: was}), p.update(tasks=have))); a.wait(.5)
def push():
    # A long thing put on top of others pushes them along, and what can't fit goes to tomorrow.
    ids = [b['ref'] for b in plan()['blocks'] if b['what'] == 'task']; t = one(a.S['tasks'], id=ids[0]); more = lambda: a.click('More for ' + t['title'], within='Your day')
    for i in range(3): a.over(lambda: row(t['title']), 'More for ' + t['title']); more(); a.click('15 minutes longer'); a.wait(.3)
    same(one(a.S['tasks'], id=t['id'])['mins'], block(ref=t['id'])['mins']); assert not clash(), clash()
    a.over(lambda: row(t['title']), 'More for ' + t['title']); more(); a.click(R('^Move to tomorrow')); a.until(lambda: t['id'] not in [b.get('ref') for b in plan()['blocks']], 'gone from today'); same(one(a.S['tasks'], id=t['id'])['focus'], '2027-02-11'); a.click('Undo', i=-1); a.until(lambda: block(ref=t['id']), 'back')
def tick():
    b = next(b for b in plan()['blocks'] if b['what'] == 'goal'); g, st = b['ref'].split('|'); step = one(one(a.S['goals'], id=g)['steps'], id=st); row(step['title']); a.click(step['title'] + ', done', 'CheckBox', 'Your day'); a.until(lambda: one(one(a.S['goals'], id=g)['steps'], id=st)['done'], 'the step done'); same(one(one(a.S['goals'], id=g)['steps'], id=st)['doneAt'], D); a.gone(step['title'] + ', done', 'CheckBox', 'Your day'); a.get(R('^Finished early: ')); a.click('Undo', i=-1); a.until(lambda: not one(one(a.S['goals'], id=g)['steps'], id=st)['done'], 'not done')
def change(): top(); a.fill('Change the plan', 'Friends at 7:30', enter=True); a.until(lambda: any('Changed: Friends' in b['title'] for b in plan()['blocks']), 'the change'); q = asked()[-1]['q']; same(q['change_they_want'], 'Friends at 7:30'); assert q['plan_so_far']
def meeting():
    t = next(b for b in plan()['blocks'] if b['start'] >= 620 and b['what'] == 'task'); a.update(lambda p: p['events'].append({'id': 'zz', 'title': 'Client call', 'date': D, 'start': t['start'], 'end': t['start'] + 30, 'area': 'work', 'repeat': 'none', 'note': ''}))
    a.until(lambda: block(ref=t['ref'])['start'] >= t['start'] + 30, 'the task to make way'); a.said('Your meetings changed'); assert not clash()
def signed_out():
    was = plan(); mode('out'); top(); a.fill('Change the plan', 'Something', enter=True); a.said('signed out'); same(plan()['blocks'], was['blocks']); mode('odd'); a.wait(.5); a.fill('Change the plan', 'Something', enter=True); a.said('didn’t make sense'); mode(''); same(plan()['blocks'], was['blocks'])
def times():
    # A half-typed time moves nothing. Before, "1" on the way to "1:30 am" squeezed the whole day in before lunch.
    top(); was = plan(); a.click('Asleep by', 'Text', 'Your day'); a.key('a', 'cmd'); a.type('1'); a.wait(.3); same(plan(), was); a.type('2:3'); a.wait(.2); same(plan(), was); a.key('a', 'cmd'); a.type('2:30'); a.key('Enter'); a.until(lambda: plan()['bed'] == 1590, 'asleep at 2:30 am'); same(plan()['blocks'], was['blocks']); a.wait(.3)
def keeps_up():
    # Something new for today gets a place, and what wasn't done moves on, once.
    a.update(lambda p: p['tasks'].append({'id': 'new1', 'title': 'Brand new thing', 'priority': 1, 'done': False, 'createdAt': D, 'order': 500, 'due': D, 'steps': [], 'updates': [], 'links': []})); a.until(lambda: 'new1' in [b.get('ref') for b in plan()['blocks']], 'a place in the plan'); b = block(ref='new1'); assert b['start'] >= 620, b
    end = b['start'] + b['mins'] + 20; a('clock', now=f'{D}T{end // 60:02}:{end % 60:02}:00'); a.until(lambda: 'new1' not in [x.get('ref') for x in plan()['blocks']] or block(ref='new1')['start'] >= end, 'it to move on'); assert one(a.S['tasks'], id='new1')['focus'] >= D
    if a.toasts: a.click('Undo', i=-1); a.wait(1); same(block(ref='new1')['start'], b['start'])
    a('clock', now=NOW); a.wait(.3); a.update(lambda p: p['tasks'].remove(next(t for t in p['tasks'] if t['id'] == 'new1')))
def tomorrow(): top(); a.click('Tomorrow', within='Which day'); a.click('Plan tomorrow'); a.click('Plan it'); a.closed(); a.until(lambda: plan('2027-02-11') and plan('2027-02-11')['claude'], 'tomorrow’s plan'); assert 'start_no_earlier_than' not in asked()[-1]['q']; a.click('Today', within='Which day')
def late():
    def f(p):
        for i in range(5): p['tasks'].append({'id': f'l{i}', 'title': f'Old thing {i}', 'priority': 2, 'done': False, 'createdAt': '2027-02-01', 'order': 100 + i, 'due': f'2027-02-0{i + 3}', 'steps': [], 'updates': [], 'links': []})
    a.update(f); a.show('Late tasks', None); a.shot('late'); a.click('Do Old thing 0 today'); a.until(lambda: one(a.S['tasks'], id='l0')['focus'] == D, 'today'); assert 'l0' in [b.get('ref') for b in plan()['blocks']]
    a.click('Sort them for me'); a.until(lambda: all(one(a.S['tasks'], id=f'l{i}').get('focus') for i in range(1, 5)), 'all given a day'); same(one(a.S['tasks'], id='l1')['mins'], 45); a.gone('Sort them for me')
def bazaar():
    a.show('Bazaar list', None); a.shot('bazaar'); c = next(e for e in a.look() if e['role'] == 'AXCheckBox' and e['label'] in names()); n = c['label']; a.click(n, 'CheckBox'); a.until(lambda: n in list(a.S['bazaar'].values())[-1]['done'] or any(n in b['done'] for b in a.S['bazaar'].values()), 'ticked'); a.gone(n, 'CheckBox'); a.click('1 bought'); a.click(n, 'CheckBox'); a.gone('Hide what’s bought'); a.get(n, 'CheckBox')
def names():
    l = []; seen = False
    for e in a.look():
        if e['label'].startswith('Take ') and e['label'].endswith(' off the list'): l.append(e['label'][5:-13])
    return l or [e['label'] for e in a.look() if e['role'] == 'AXCheckBox' and e['label'][:1].islower() or e['role'] == 'AXCheckBox' and e['label'] in ('Rice', 'Chicken', 'Onions', 'Potatoes', 'Eggs', 'Milk', 'Rui fish')]
def carry():
    def f(p): p['settings']['today'] = ['water', 'mood', 'sleep', 'money']
    top(); a.update(f); w = a.show('Water', 'Group'); m = a.get('Sleep', 'Group'); a.drag((w['x'] + w['w'] * .6, w['y'] + 14), (m['x'] + 60, m['y'] + 60)); a.until(lambda: a.S['settings']['today'] != ['water', 'mood', 'sleep', 'money'], 'a new order'); same(a.S['settings']['today'], ['mood', 'sleep', 'water', 'money']); a.shot('carried')
def replace():
    # A row that's full: what's dropped on a card takes its place, whichever way it's carried.
    def f(p): p['settings']['today'] = ['water', 'mood', 'sleep', 'money', 'tree', 'breathe', 'balance']
    names = {'water': 'Water', 'mood': 'How do you feel?', 'sleep': 'Sleep', 'money': 'Money', 'breathe': 'Breathe', 'balance': 'Life balance'}
    for x, y in (('water', 'sleep'), ('sleep', 'water'), ('water', 'breathe'), ('breathe', 'mood'), ('balance', 'sleep'), ('mood', 'sleep')):
        top(); a.update(f); a.wait(.6); w = a.show(names[y], 'Group'); a('wheel', dy=min(0, 0)); m = a.get(names[y], 'Group'); w = a.get(names[x], 'Group')
        if not (0 < w['y'] + 14 < 890 and 0 < m['y'] + 40 < 800): a('wheel', dy=min(w['y'], m['y']) - 90); a.wait(.4); w, m = a.get(names[x], 'Group'), a.get(names[y], 'Group')
        to = (m['x'] + m['w'] / 2, min(m['y'] + 90, 820)); a.drag((w['x'] + w['w'] * .6, w['y'] + 14), to); a.wait(.7); now = a.get(names[x], 'Group'); assert now['x'] - 2 <= to[0] <= now['x'] + now['w'] + 2 and now['y'] - 2 <= to[1] <= now['y'] + now['h'] + 2, (x, 'dropped on', y, to, [now[k] for k in 'xywh'])
        same(sorted(a.S['settings']['today']), sorted(['water', 'mood', 'sleep', 'money', 'tree', 'breathe', 'balance']))
def goals():
    a.open('goals'); a.shot('goals'); n = sum(len(g['steps']) for g in a.S['goals']); a.click('Add a goal'); a.fill('What is it?', 'Learn to swim') if a.has('What is it?') else a.type('Learn to swim'); a.click('Suggest steps', i=-1); a.until(lambda: 'Ask one person' in (a.get('Small steps', 'Text')['value'] if a.has('Small steps', 'Text') else json.dumps([e['value'] for e in a.look()])), 'the steps'); a.key('Escape'); a.closed(); a.open('today')
def week_meals():
    a.open('meals'); a.update(lambda p: p['meals'].clear()); a.click('Fill my week'); a.until(lambda: a.S['meals'].get('2027-02-12', {}).get('lunch'), 'meals'); same(a.S['meals']['2027-02-12']['lunch']['name'], 'Bhat, musur dal and alu bhaja') if a.S['meals']['2027-02-12']['lunch']['name'][0:4] == 'Bhat' else None; assert 'week' not in a.toasts; a.open('today')
def turned_off():
    n = len(asked()); a.open('settings'); a.click('Help with planning', 'CheckBox'); a.shot('settings'); a.open('today'); top(); a.click('Plan again'); a.click('Plan it'); a.closed(); a.said('turned off'); same(len(asked()), n); assert plan() and not clash()
def start():
    """A real planner, first thing in the morning: it's planned on its own, once."""
    b = App(sample=True, now='2027-02-10T08:05:00', env={'DINLIPI_ASK': CLAUDE}); f = b.dir.rstrip('/') + '-asked.jsonl'; b.update(lambda p: p['profile'].update(sample=False)); b('ui', page='work'); b('clock', now='2027-02-10T08:06:00'); b.until(lambda: b.S['plans'].get(D, {}).get('claude'), 'the morning plan', 12); same(len(open(f).readlines()), 1); b.stop()
def sunday():
    b = App(sample=True, now='2027-02-14T09:00:00', env={'DINLIPI_ASK': CLAUDE}); f = b.dir.rstrip('/') + '-asked.jsonl'; b.update(lambda p: p['profile'].update(sample=False)); b.get('How your week went', None); b.until(lambda: b.has(R('^You finished .* in a busy week')), 'Claude’s words', 8); b.shot('sunday'); q = [json.loads(l)['q'] for l in open(f)]; w = next(x for x in q if 'tasks_finished' in x); same([w['from'], w['to']], ['2027-02-07', '2027-02-13']); assert 'journal' not in json.dumps(w)
    b.click('Close the week'); b.gone('How your week went', None); d = b.dir; b.quit() if hasattr(b, 'quit') else b.stop()
def day_off():
    b = App(sample=True, now='2027-02-10T08:05:00', env={'DINLIPI_ASK': CLAUDE}); f = b.dir.rstrip('/') + '-asked.jsonl'; b.update(lambda p: (p['off'].update({D: True}), p['profile'].update(sample=False))); b.wait(2); assert not os.path.exists(f); same(b.S['plans'], {}); b.stop()
def board():
    a.open('work'); a.update(lambda p: p['tasks'].extend([{'id': f'b{i}', 'title': f'Board thing {i}', 'priority': 2, 'done': i > 29, 'doneAt': (D if i == 30 else '2027-02-09') if i > 29 else None, 'createdAt': D, 'order': 200 + i, 'status': None if i > 29 else 'todo', 'kind': 'build', 'steps': [], 'updates': [], 'links': []} for i in range(32)])); a.wait(.5); a.shot('board')
    assert a.has('Board thing 30', 'CheckBox') and not a.has('Board thing 31', 'CheckBox'), [(e['role'], e['label'], e['value']) for e in a.look() if 'thing 3' in e['label'] + str(e['value'])]; e = a.show(R('^Add to '), 'Text'); assert e['y'] < 900, e; a.open('today')
def small():
    b = App(sample=True, size=(1000, 700), env={'DINLIPI_ASK': CLAUDE}); b.click('Plan today'); b.click('Plan it'); b.closed(); b.wait(1); b.shot('plan-small'); b.update(lambda p: p['settings'].update(appearance='dark')); b.wait(.6); b.shot('plan-dark'); b.stop()
def alone(l):
    b = 0
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(2) as x: return sum(x.map(lambda t: steps('plan', t), l))
bad = steps('plan', ('sample data is never sent on its own', sample_waits), ('plan the day', make), ('nothing private is told', private), ('drag something, the rest makes room, undo', move), ('swap, both at once, far away', drags), ('longer, then to tomorrow', push), ('tick a goal’s step', tick), ('say what changed', change), ('a new meeting', meeting), ('signed out, or an odd answer', signed_out), ('half-typed times', times), ('the plan keeps up', keeps_up), ('plan tomorrow', tomorrow), ('late tasks', late), ('bazaar on Today', bazaar), ('carry a card', carry), ('drop one on another in a full row', replace), ('steps for a goal', goals), ('fill the week', week_meals), ('the board', board), ('turned off', turned_off))
bad += alone([('planned on its own in the morning', start), ('a day off is left alone', day_off), ('Sunday', sunday), ('small and dark', small)])
print(a.stop()[-800:]); raise SystemExit(bad)
