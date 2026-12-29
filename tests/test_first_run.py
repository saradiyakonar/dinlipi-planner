import re, sqlite3
from app import *
dir = new_dir(); a = None
def welcome():
    global a; a = App(dir); a.fill('What should I call you?', 'Maya'); a.click('Veg', 'Button'); a.pick('Nearest city', 'Kolkata'); a.click('Next'); a.get('Tell me about yourself', 'Heading'); a.click('Skip for now'); a.click('Vitamins'); a.click('Start my planner'); a.get('Good morning, Maya', 'Heading'); s = a.S; same(len(s['habits']), 7); same(s['profile']['diet'], 'veg'); assert s['profile']['onboarded']
def empty():
    for g in ('Calendar', 'Meals', 'Work', 'Study', 'Money', 'Library', 'Wellbeing', 'Goals', 'Journal', 'Notes', 'Settings', 'Today'): a.click(g, 'Button', 'Sections'); same(a.ui['page'], g.lower()); assert a.find(None, 'Heading'), g
def shelf():
    for g, t in (('library', 'Normal People'), ('today', 'Aranyak')):
        a.open(g); a.click(re.compile('Add (a|your first) book|first book', re.I)); a.fill('Title', t); a.fill('Author', 'Someone'); a.fill('Pages', '200'); a.click('Add to shelf'); a.until(lambda: one(a.S['books'], title=t), t); a.closed()
        if g == 'library': a.update(lambda s: s.update(books=[]))
def quick():
    a.quick('call Baba tomorrow 7pm', re.compile('Event: call Baba')); a.quick('fish 380 upi', re.compile('Spent: ₹380')); a.quick('buy stamps', re.compile('Task: buy stamps')); s = a.S; same([s['events'][0]['date'], s['events'][0]['start']], ['2027-02-11', 1140]); same([s['txns'][0]['amount'], s['txns'][0]['cat']], [380, 'groceries']); same(s['tasks'][0]['title'], 'buy stamps')
def keys():
    for k, g in (('2', 'calendar'), ('6', 'money'), (',', 'settings'), ('1', 'today')): a.key(k, 'cmd'); a.until(lambda: a.ui['page'] == g, g)
def quit(): a.update(lambda s: s['water'].update({D: 5})); a.stop()
def again(): global a; a = App(dir); s = a.S; same(s['water'][D], 5); same(len(s['tasks']), 1); a.get('Good morning, Maya', 'Heading'); a.stop()
def file(): return next(f for f in os.listdir(dir) if f.endswith('.sqlite'))
def damaged():
    global a; import shutil; f = os.path.join(dir, file()); os.makedirs(dir + '/backups', exist_ok=True); shutil.copy(f, dir + '/backups/planner-2027-02-09.sqlite')
    for x in ('-wal', '-shm'):
        if os.path.exists(f + x): os.remove(f + x)
    open(f, 'w').write('not a database at all ' * 400); a = App(dir); same(a.S['water'][D], 5); assert any('unreadable' in x for x in os.listdir(dir)), os.listdir(dir); a.stop()
def fresh():
    global a; d = new_dir(); open(d + '/planner.sqlite', 'w').write('not a database ' * 400); a = App(d); a.get('What should I call you?', 'Text'); a.stop()
bad = steps('first run', ('welcome, name, diet, habits, start', welcome), ('an empty planner opens every section', empty), ('an empty shelf takes its first book, from the library and from Today', shelf), ('quick add reads plain words', quick), ('keyboard moves around', keys), ('quitting straight after a change still saves it', quit), ('everything is there after reopening', again), ('a damaged file falls back to the backup and says so', damaged), ('a damaged file with no backup starts fresh without crashing', fresh))
raise SystemExit(bad)
