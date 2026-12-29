import re
from app import *
a = App(sample=True); a.update(habits_on)
def tile(n): return a.show(re.compile('^' + re.escape(n) + r'\. '), 'Button', 'Habits')
def log(): return a.S['habitLog'].get(D, {})
def tick():
    was = log(); h = next(h for h in a.S['habits'] if h['kind'] == 'check' and not h.get('link') and not was.get(h['id']))
    a.click(re.compile('^' + h['name']), within='Habits'); a.until(lambda: log().get(h['id']) == 1, 'ticked'); assert tile(h['name'])['on']; a.click(re.compile('^' + h['name']), within='Habits'); same(log(), was)
def habit():
    a.click('Add a habit'); a.fill('Name', 'Sketch'); a.click('Add habit', 'Button', i=-1); a.closed()
    for old, do in (('Sketch', 'Edit'), ('Sketchbook', 'Remove')):
        m = re.compile('^More for ' + old); a.over(lambda: tile(old), m); a.click(m); a.click(do, i=-1)
        if do == 'Edit': a.fill('Name', 'Sketchbook'); a.click('Save'); a.closed(); tile('Sketchbook')
    a.gone(re.compile('^Sketchbook'), 'Button', 'Habits'); a.click('Undo', i=-1); tile('Sketchbook')
def water():
    n = a.S['water'].get(D, 0); a.click('Pour a glass', pause=.05); a.click('Pour a glass'); a.until(lambda: a.S['water'][D] == n + 2, 'two more'); a.click('Take back a glass'); same(a.S['water'][D], n + 1)
def level(): e = a.show('Glasses of water'); a.drag(a.at(e, .5, .9), a.at(e, .5, .2)); assert a.S['water'][D] >= 7, a.S['water'][D]
def tasks():
    a.fill('Add a task for today', 'Post the parcel', enter=True); a.click('Post the parcel', 'CheckBox'); same(one(a.S['tasks'], title='Post the parcel')['doneAt'], D); a.click('Post the parcel', 'CheckBox'); same(one(a.S['tasks'], title='Post the parcel')['done'], False)
def feel(): a.click('Good', 'Button', 'How do you feel?'); a.until(lambda: a.S['journal'].get(D, {}).get('mood') == 4, 'mood')
def sleep(): n = a.S['sleep'].get(D); a.click('Hours slept last night'); a.key('ArrowRight'); assert a.S['sleep'].get(D) != n, n
def book():
    b = sorted((b for b in a.S['books'] if b['status'] == 'reading'), key=lambda b: b['startedAt'])[-1]; a.click(re.compile('^' + b['title']), 'Button', 'Library'); a.wait(.6); a.click(re.compile(r'^\+10$|10 pages')); same(one(a.S['books'], id=b['id'])['page'], b['page'] + 10); a.key('Escape'); a.closed()
def view():
    a('wheel', dy=-9000); a.click('Your view'); a.wait(.5); a.click(re.compile('^Lotus pond')); same(a.S['settings']['scene'], 'pond'); a.click('A new one daily'); same(a.S['settings']['scene'], 'auto'); a.key('Escape'); a.closed()
def tod():
    for n in ('Night', 'Evening', 'Afternoon', 'Morning'): a.click(n, within='Time of day'); assert a.get(n, within='Time of day')['on']
def breathe(): a.click('Begin'); a.wait(.9); a.click(re.compile('^(Stop|End)'))
def timer():
    h = next(h for h in a.S['habits'] if h['kind'] == 'timer' and not log().get(h['id'])); a.click(f'Start {h["name"]} timer'); a.get('Pause'); a('timer', back=125); a.wait(.4); a.click('Pause'); a.click('Carry on'); a.click('Timer options'); a.click('Finish and save'); a.until(lambda: log().get(h['id']) == 2, 'two minutes')
words = lambda: a.get(re.compile('^Wednesday 10 February'))['value']
def all_():
    def f(s): s['water'][D] = 30; s['sleep'][D] = {'hours': 9}; s['reading'][D] = 500; s['journal'][D] = {'good': ['', '', ''], 'text': 'x', 'mood': 5}; s['sessions'].append({'id': 'z', 'kind': 'work', 'label': 'x', 'date': D, 'at': 1, 'minutes': 500}); s['habitLog'][D] = {h['id']: 999 for h in s['habits']}; [t.update(done=True, doneAt=D) for t in s['tasks']]
    a('wheel', dy=-9000); a.update(f); assert not re.search(r'\d+ of \d+', words()) and 'Everything for today is done' in words(), words()
def level_up():
    def f(s):
        s['books'] += [{'id': i, 'title': i, 'author': '', 'lang': '', 'pages': 1, 'page': 1, 'status': 'finished', 'finishedAt': '2027-01-01', 'note': '', 'hue': 1, 'design': 0, 'addedAt': '2027-01-01'} for i in ('L1', 'L2', 'L3')]; s['seenLevel'] = 2
        s['goals'] += [{'id': f'g{i}', 'title': 'g', 'why': '', 'area': 'mind', 'hue': 1, 'steps': [], 'createdAt': '2027-01-01', 'doneAt': '2027-01-01'} for i in range(40)]
    a.update(f); a.get('Lovely', 'Button', i=-1); a.wait(.7); a.shot('party'); a.click('Lovely', 'Button', i=-1); a.closed(); a.wait(1.4); assert not a.ui['sheet']
bad = steps('today', ('tick and untick a habit from its tile', tick), ('add, edit and remove a habit, then undo', habit), ('pour a glass, twice quickly, and take one back', water), ('drag the water level', level), ('tasks: add, finish, unfinish', tasks), ('feelings', feel), ('sleep by keyboard', sleep), ('open a book from the shelf, read on', book), ('choose another picture, then go back to daily', view), ('time of day switch', tod), ('breathing starts and stops', breathe), ('a habit timer runs, pauses and saves', timer), ('finishing everything lights the whole picture', all_), ('going up a level is celebrated once', level_up))
print(a.stop()[-800:]); raise SystemExit(bad)
