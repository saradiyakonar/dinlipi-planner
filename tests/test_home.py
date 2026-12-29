"""The kitchen, cooking, the house, telling it anything, the week ahead, the evening, and how it's dressed. A pretend Claude answers."""
import json, os, re, sqlite3
from app import *
CLAUDE = ROOT + '/tests/claude_pretend.py'; R = re.compile
a = App(sample=True, env={'DINLIPI_ASK': CLAUDE}); base = a.dir.rstrip('/')
def asked(): return [json.loads(l) for l in open(base + '-asked.jsonl')] if os.path.exists(base + '-asked.jsonl') else []
def have(n): return next((x for x in a.S['pantry'] if x['name'].lower() == n.lower()), None)
def kitchen():
    a.open('meals'); a.click('Kitchen', within='Meals view'); a.shot('kitchen'); a.fill('Add what’s at home', 'half a cabbage, curd, paratha', enter=True); a.until(lambda: have('Paratha') and have('Cabbage'), 'it to be there'); same(len([x for x in a.S['pantry'] if x['name'] == 'Curd']), 1)
    a.click('Give me ideas'); a.get('Dim posto', None); q = asked()[-1]['q']; assert 'Spinach' in q['use_soon'] and 'Eggs' in q['at_home']; a.shot('ideas'); a.click('Get the recipe', i=0); a.until(lambda: one(a.S['recipes'], name='Dim posto'), 'the recipe'); a.until(lambda: a.has('How it’s done', None), 'it to open'); a.shot('recipe-new')
def cook():
    a.click('Cook it'); a.get('Step 1 of 3', None); a.click('More, people'); a.get('6 eggs', 'CheckBox'); a.click('Start 8 min'); a.get(R('^7:5'), None); a.shot('cook'); a.key('ArrowRight'); a.get('Step 2 of 3', None); a.click('Next'); a.click('It’s ready'); a.click('Eggs', 'Button', i=-1); a.shot('cooked'); a.click('I made this'); a.closed()
    a.until(lambda: one(a.S['recipes'], name='Dim posto')['made'], 'the journal'); assert not have('Eggs'); a.click('This week’s meals'); a.show('Take eggs off the list') if a.has('Take eggs off the list') else a.show(R('^eggs$', re.I), 'CheckBox')
def bazaar():
    a.open('meals'); a.click('This week’s meals'); a.show('Bazaar list', None); a.fill('Add something to buy', 'Oat milk', enter=True); a.click('Oat milk', 'CheckBox'); a.until(lambda: have('Oat milk'), 'it to reach the kitchen'); a.click('Undo', i=-1); a.until(lambda: not have('Oat milk'), 'undone'); a.show(R('already at home$')); a.shot('bazaar-home')
def write():
    a.open('meals', 'recipes'); a.click('Add a recipe'); a.fill('Name', 'Egg curry'); a.click('Write it for me'); a.until(lambda: 'Boil the eggs' in a.value('Method, one step on each line'), 'the steps'); a.shot('recipe-write'); a.click('Add recipe'); a.until(lambda: one(a.S['recipes'], name='Egg curry'), 'saved'); a.get('How it’s done', None); a.key('Escape'); a.closed()
def house():
    a.open('home'); a.shot('home'); c = one(a.S['cares'], name='Monstera'); a.click('Monstera, done', 'CheckBox'); a.until(lambda: one(a.S['cares'], name='Monstera')['last'] == D, 'watered'); a.click('Monstera, done', 'CheckBox'); a.until(lambda: one(a.S['cares'], name='Monstera')['last'] == c['last'], 'taken back')
    a.click('Change the bedsheets, later'); a.until(lambda: one(a.S['cares'], name='Change the bedsheets').get('wait'), 'put off'); a.click('Add a plant'); a.fill('Name', 'Fern'); a.click('Every 2 days'); a.shot('care'); a.click('Add', 'Button', i=-1); a.until(lambda: one(a.S['cares'], name='Fern'), 'the fern'); same(one(a.S['cares'], name='Fern')['every'], 2)
def setup():
    a.click('Suggest more'); a.click('Suggest a rhythm'); a.click('Keep Wipe the kitchen', 'CheckBox'); a.shot('setup'); a.click(R('^Add \\d$')); a.closed(); n = [c['name'] for c in a.S['cares']]; assert 'Wipe the kitchen' not in n and n.count('Change the bedsheets') == 1, n
def dates():
    a.open('home'); a.show('Dates to remember', None); a.shot('dates'); a.click('Add a date to remember'); a.click('Document'); a.fill('Name', 'Driving licence'); a.click('On', 'Button'); a.fill('Type a day', '20 feb', enter=True); a.shot('date'); a.click('Add', 'Button', i=-1); a.closed(); m = one(a.S['marks'], name='Driving licence'); same((m['kind'], m['on'], m['ahead'], m.get('every')), ('paper', '2027-02-20', 60, None))
    a.click('What to do about Bike insurance'); a.click('It’s taken care of'); a.until(lambda: one(a.S['marks'], name='Bike insurance').get('seen'), 'it to move on'); a.gone('What to do about Bike insurance'); a.click('What to do about Riya'); a.click('Make it a task for today'); a.until(lambda: one(a.S['tasks'], title='Something for Riya'), 'the task'); same(one(a.S['tasks'], title='Something for Riya')['due'], '2027-02-15')
def lists():
    a.open('home'); a.click('Open Weekend bag'); a.click('Book', 'CheckBox'); a.fill('Add to the list', 'Socks, medicines', enter=True); a.until(lambda: len(one(a.S['lists'], name='Weekend bag')['items']) == 8, 'both on it'); a.click('More ideas'); a.until(lambda: any(i['text'] == 'Warm jacket' for i in one(a.S['lists'], name='Weekend bag')['items']), 'more'); a.shot('list'); a.click('Start over'); a.until(lambda: not any(i['done'] for i in one(a.S['lists'], name='Weekend bag')['items']), 'a clean start'); a.click('Done', 'Button', i=-1); a.closed()
    a.click('Make a list'); a.fill('What is it for?', 'three days in darjeeling'); a.click('Write it for me'); a.until(lambda: a.has('Warm jacket', 'CheckBox'), 'the new list'); same(len(a.S['lists']), 2); a.key('Escape'); a.closed()
def hints():
    a.open('today'); a.shot('today-dates'); a.click('Plan today'); a.click('Cook something with spinach'); a.shot('plan-hints'); same(a.value('Anything else?'), 'Cook something with spinach'); a.gone('Cook something with spinach', 'Button'); a.click('Cancel'); a.closed()
def tell():
    a.open('today'); a.key('j', 'cmd'); a.fill('What’s on your mind?', 'dentist thursday 5pm, eggs, finish the deck by friday, momos 120 upi, learn to swim'); a.click('Sort it out'); a.get('Dentist', None); a.shot('tell'); q = json.dumps(asked()[-1]['q'], ensure_ascii=False); assert 'momos 120' not in q; a.click('Keep Learn to swim', 'CheckBox'); n = len(a.S['txns']); a.click(R('^Put in \\d$')); a.closed(); s = a.S
    same(one(s['events'], title='Dentist')['start'], 1020); same(one(s['tasks'], title='Finish the deck')['mins'], 90); same(len(s['txns']), n + 1); assert not one(s['goals'], title='Learn to swim'); assert [c['every'] for c in s['cares'] if c['name'] == 'Monstera'].count(4) == 1
    hide = [e['text'] for e in s['journal'].values() if len(e['text']) > 8] + [x['body'] for x in s['notes'] if len(x['body']) > 8] + [t['note'] for t in s['txns'] if len(t['note']) > 8]; same([h for h in hide if h in q and h not in [t['title'] for t in s['tasks']]], [])
def ask(): a.key('n', 'cmd'); a.wait(.25); a.type('Which evening is free?'); a.key('Enter'); a.click('Sort it out'); a.get('Thursday evening is free after 6 pm.', None); a.shot('answer'); a.key('Escape'); a.closed()
def ahead():
    a.update(lambda p: p['tasks'].extend([{'id': f'w{i}', 'title': f'Loose thing {i}', 'priority': 2, 'done': False, 'createdAt': D, 'order': 300 + i, 'steps': [], 'updates': [], 'links': []} for i in range(4)])); a.key('n', 'cmd'); a.click(R('^The week ahead')); a.get('The week ahead', None); a.shot('ahead'); a.click('Spread them for me'); a.until(lambda: all(one(a.S['tasks'], id=f'w{i}').get('focus') for i in range(4)), 'a day for each'); a.shot('ahead-spread'); a.click('Done'); a.closed()
def dress():
    a.open('settings'); a.shot('settings-look')
    for t in ('Matcha', 'Ink and paper', 'Rani pink'): a.click(t); a.wait(.6); a.shot('theme-' + t.split()[0].lower())
    a.click('Crisp'); a.click('Rounded'); a.click('Slim'); a.open('today'); a.shot('dressed'); same(a.S['settings']['style'], {'theme': 'rani', 'corners': 'crisp', 'letters': 'round', 'picture': 'slim'}); a.open('settings'); a.click('Your own'); a.get('Colour', None); a.click('From the picture'); a.click('Round'); a.click('Handsome'); a.click('Usual'); a.until(lambda: not a.S['settings'].get('style'), 'back to how it came')
    a.click('Move Meals up'); same(a.S['settings']['order'][:3], ['today', 'meals', 'calendar']); a.click('Move Meals down'); assert not a.S['settings'].get('order')
def evening():
    b = App(sample=True, now='2027-02-10T21:05:00', env={'DINLIPI_ASK': CLAUDE}); b.click('Look back', 'Button'); b.get('Still open', None); b.shot('evening'); b.update(lambda p: p['settings'].update(appearance='dark', style={'black': True, 'theme': 'sea', 'letters': 'book'})); b.wait(.6); b.shot('evening-dark'); b.click('Close the day'); b.closed(); b.gone('How today went', None); s = b.S; assert not [t for t in s['tasks'] if not t['done'] and t.get('focus') == D]; b.stop()
def news():
    d = new_dir(); b = App(dir=d); b.update(lambda p: p['profile'].update(onboarded=True)); b.stop(); q = sqlite3.connect(d + '/planner.sqlite'); q.execute("UPDATE settings SET value = '2' WHERE name = 'layout'") if 'name' in [c[1] for c in q.execute('PRAGMA table_info(settings)')] else q.execute("UPDATE settings SET value = '2' WHERE key = 'layout'"); q.commit(); q.close(); b = App(dir=d); b.get('New in Dinlipi', None); b.shot('news'); b.click('Set up your home'); b.get('Home', None); b.open('today'); b.click('Close what’s new'); b.gone('New in Dinlipi', None); b.stop(); b = App(dir=d); assert not b.has('New in Dinlipi', None); b.stop()
def plain():
    b = App(sample=True, env={'DINLIPI_ASK': '/nowhere'}); b.key('j', 'cmd'); b.fill('What’s on your mind?', 'buy eggs and curd\nCall the bank tomorrow'); b.click('Sort it out'); b.get('Keep Eggs', 'CheckBox'); b.click('Put in 3'); b.closed(); assert one(b.S['tasks'], title='Call the bank'); b.open('home'); b.shot('home-plain'); b.stop()
which = os.environ.get('ONLY', '')
from concurrent.futures import ThreadPoolExecutor
def main(): return steps('home', *[x for x in (('the kitchen, and ideas', kitchen), ('cook, step by step', cook), ('ticked things reach the kitchen', bazaar), ('a recipe written out', write), ('chores and plants', house), ('a rhythm for the house', setup), ('dates to remember', dates), ('lists', lists), ('things to put in the day', hints), ('tell it everything', tell), ('ask it something', ask), ('the week ahead', ahead), ('colours, corners, titles, pages', dress)) if which in x[0]])
def side(): return steps('home', *[x for x in (('closing the day', evening), ('without Claude', plain), ('what’s new', news)) if which in x[0]])
with ThreadPoolExecutor(1) as x: s = x.submit(side); bad = main() + s.result()
print(a.stop()[-800:]); raise SystemExit(bad)
