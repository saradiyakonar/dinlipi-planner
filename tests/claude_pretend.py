#!/usr/bin/env python3
"""Stands in for Claude in tests. Answers in the right shape, writes down what it was asked, and can be told to fail."""
import json, os, sys, time
a = sys.argv[1:]; at = os.path.dirname(os.environ['DINLIPI_DATA'].rstrip('/')) or '.'; log = os.environ['DINLIPI_DATA'].rstrip('/') + '-asked.jsonl'; mode = os.environ['DINLIPI_DATA'].rstrip('/') + '-mode'
text = sys.stdin.read(); q = json.loads(text); role = a[a.index('--system-prompt') + 1]
open(log, 'a').write(json.dumps({'args': a, 'q': q, 'cwd': os.getcwd()}) + '\n')
m = open(mode).read().strip() if os.path.exists(mode) else ''
if m == 'out': print(json.dumps({'is_error': True, 'result': 'Not logged in · Please run /login'})); sys.exit(1)
if m == 'odd': print(json.dumps({'is_error': False, 'result': 'Sure! Here is your plan.'})); sys.exit(0)
if m == 'slow': time.sleep(2)
def hm(t): return f'{t // 60:02}:{t % 60:02}'
def mins(s): h, n = s.split(':'); return int(h) * 60 + int(n)
if role.strip().startswith('You plan one day'):
    lo = mins(q.get('start_no_earlier_than', '08:30')); t = max(lo, 510); bl = []
    def put(id, n, title='', why=''):
        global t; bl.append({'id': id, 'title': title, 'start': hm(t), 'minutes': n, 'why': why}); t += n
    if lo < 540: put('meal:breakfast', 20)
    ts = [x for x in q.get('tasks', []) if x.get('picked_for_this_day') or x.get('days_late') or x.get('due') == q['day']]
    for i, x in enumerate(ts[:4]):
        put(x['id'], x.get('minutes', 60), why='The most important thing today' if i == 0 else '')
        if i == 1: put('rest', 10, 'Break')
    bl.append({'id': 'meal:lunch', 'title': '', 'start': '13:15', 'minutes': 45, 'why': ''})
    if q.get('goals'): bl.append({'id': 'G1', 'title': '', 'start': '18:30', 'minutes': 45, 'why': 'A step this week'})
    bl += [{'id': 'life', 'title': 'A walk', 'start': '17:45', 'minutes': 30, 'why': ''}, {'id': 'meal:dinner', 'title': '', 'start': '20:30', 'minutes': 45, 'why': ''}, {'id': 'read', 'title': '', 'start': '22:45', 'minutes': 30, 'why': ''}]
    if q.get('change_they_want'): bl.append({'id': 'life', 'title': 'Changed: ' + q['change_they_want'][:30], 'start': '19:30', 'minutes': 30, 'why': ''})
    r = {'wake': '07:30', 'bed': '23:45', 'note': 'A steady day. Get the big one done before lunch and the evening is yours.', 'blocks': bl, 'later': [{'id': x['id'], 'day': ''} for x in ts[4:]]}
elif role.strip().startswith('Someone just told'): r = {'wake': '08:30', 'bed': '01:00', 'work_from': '11:00', 'work_to': '20:00', 'best_time': 'evening', 'stretch': 60, 'breakfast': '', 'lunch': '14:00', 'snack': '', 'dinner': '', 'skips': ['breakfast'], 'habits': [h for h in q['habits_to_choose_from'] if h.startswith(('Vitamins', 'Walk', 'Workout'))][:3], 'items': [{'type': 'plant', 'title': 'Money plant', 'every_days': 5, 'minutes': 5, 'day': ''}, {'type': 'goal', 'title': 'Learn to swim', 'every_days': 0, 'minutes': 0, 'day': ''}], 'say': 'Hard work goes in the evening, after your calls.'}
elif 'nutritionist' in role: r = {'how': 'mostly', 'head': 'Yes, you ate well today, with plenty of vegetables.', 'good': ['Dal and egg gave you solid protein.'], 'more': ['There was no fruit.'], 'next': 'Have a guava with breakfast.', 'week': 'Vegetables turn up most days.', 'groups': ['protein', 'veg', 'grain']}
elif role.strip().startswith('You look back'): r = {'head': f"You finished {q['tasks_finished']} tasks in a busy week.", 'went': ['The release went out on time.', 'You kept your evenings free.'], 'slipped': ['Two small bugs went past their day.'], 'next': ['Start Monday with the late ones.']}
elif role.strip().startswith('You sort out'): d = q['days_open']; r = {'tasks': [{'id': x['id'], 'day': d[i % 3]['day'], 'minutes': 45} for i, x in enumerate(q['late'])], 'say': 'The oldest ones come first.'}
elif role.strip().startswith('You break a goal'): r = {'steps': ['Write down what done looks like', 'Set aside an hour on Saturday', 'Ask one person who has done it']}
elif role.strip().startswith('You plan a week'): r = {'meals': [{'day': f['day'], 'slot': f['slot'], 'plate': 'Bhat, Musur dal, Alu bhaja' if f['slot'] in ('lunch', 'dinner') else 'Muri'} for f in q['fill']]}
elif role.strip().startswith('You suggest what to cook'): r = {'ideas': [{'name': 'Dim posto', 'minutes': 25, 'uses': q.get('at_home', [])[:3], 'buy': ['Posto'], 'why': 'The eggs are here and it is quick.', 'recipe': ''}, {'name': q['their_recipes'][0]['name'] if q.get('their_recipes') else 'Khichuri', 'minutes': 40, 'uses': q.get('at_home', [])[:2], 'buy': [], 'why': 'You have everything for it.', 'recipe': 'R1' if q.get('their_recipes') else ''}, {'name': 'Tomato pasta', 'minutes': 30, 'uses': [], 'buy': ['Pasta', 'Cheese'], 'why': 'Something different.', 'recipe': ''}]}
elif role.strip().startswith('You write recipes'): r = {'name': q.get('name') or 'Pasted dal', 'minutes': 25, 'serves': 2, 'items': ['4 eggs', '2 tbsp posto paste', '1 onion, sliced', 'Salt to taste'], 'steps': ['Boil the eggs for 8 minutes.', 'Fry the onion until golden.', 'Add the paste and the eggs, and simmer for 5 to 6 minutes.']}
elif role.strip().startswith('You write a short, practical checklist'): r = {'items': ['Warm jacket', 'Woollen socks', 'Tickets and ID']}
elif role.strip().startswith('You set up a gentle'): r = {'items': [{'type': 'chore', 'title': 'Change the bedsheets', 'every_days': 10, 'minutes': 10}, {'type': 'chore', 'title': 'Wipe the kitchen', 'every_days': 2, 'minutes': 10}, {'type': 'chore', 'title': 'Air the mattress', 'every_days': 30, 'minutes': 5}, {'type': 'plant', 'title': 'Monstera', 'every_days': 7, 'minutes': 5}]}
elif role.strip().startswith('You spread someone'): d = q['days_open']; r = {'tasks': [{'id': x['id'], 'day': d[i % len(d)]['day'], 'minutes': 30} for i, x in enumerate(q['tasks'])], 'say': 'Two a day, with Friday left lighter.'}
elif role.strip().startswith('You are inside one person'):
    import re
    said = q['they_said']; blank = {'title': '', 'day': '', 'start': '', 'end': '', 'minutes': 0, 'every_days': 0, 'important': False, 'slot': '', 'project': '', 'area': '', 'repeat': '', 'amount': 0}
    key = lambda l, t: next(re.match(r'\[(X\d+)\]', x)[1] for x in l if t in x)
    if 'cooking' in said: r = {'answer': '', 'items': [dict(blank, type='meal', title='Khichuri', day=q['today'], slot='lunch')], 'changes': []}
    elif 'studying' in said: r = {'answer': '', 'items': [dict(blank, type='event', title='Study statistics', day=q['today'], start='18:00', end='20:00', area='study')], 'changes': []}
    elif said.startswith('move all'): r = {'answer': 'I left the rest alone.', 'items': [], 'changes': [{'id': key(q['open_tasks'], f'Late job {i}'), 'do': 'move', 'day': q['today'], 'start': f'{22 + i // 2}:{i % 2 * 30:02}', 'minutes': 0, 'title': ''} for i in range(4)]}
    elif said.startswith('move'): r = {'answer': '', 'items': [], 'changes': [{'id': key(q['open_tasks'], 'Bar thing'), 'do': 'move', 'day': '2027-02-12', 'start': '', 'minutes': 0, 'title': ''}]}
    elif said.startswith('cancel'): r = {'answer': '', 'items': [], 'changes': [{'id': key(q['events'], 'Bar call'), 'do': 'remove', 'day': '', 'start': '', 'minutes': 0, 'title': ''}]}
    elif q['they_said'].endswith('?'): r = {'answer': 'Thursday evening is free after 6 pm.', 'items': []}
    else: r = {'answer': '', 'items': [dict({'title': '', 'day': '', 'start': '', 'end': '', 'minutes': 0, 'every_days': 0, 'important': False, 'slot': '', 'project': ''}, **x) for x in ({'type': 'event', 'title': 'Dentist', 'day': '2027-02-11', 'start': '17:00'}, {'type': 'buy', 'title': 'Eggs'}, {'type': 'task', 'title': 'Finish the deck', 'day': '2027-02-12', 'minutes': 90}, {'type': 'goal', 'title': 'Learn to swim'}, {'type': 'plant', 'title': 'Monstera', 'every_days': 4})]}
else: sys.exit(3)
print(json.dumps({'type': 'result', 'is_error': False, 'result': '', 'structured_output': r}))
