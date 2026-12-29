import re
from app import *
R = re.compile; a = App(sample=True); a.update(habits_on); top = lambda: a('wheel', dy=-9000); words = lambda: a.get(R('^(Wednesday 10 February|Day off)'))['value']; btn = lambda: a.click('Day off', 'Button')
def one_press():
    a.update(lambda s: s['tasks'].extend([{'id': 'late', 'title': 'Old report', 'priority': 1, 'done': False, 'note': '', 'createdAt': '2027-01-01', 'order': 0, 'due': '2027-02-08'}, {'id': 'wk', 'title': 'Fix the app', 'kind': 'bug', 'priority': 1, 'done': False, 'note': '', 'createdAt': D, 'order': 0, 'focus': D}, {'id': 'pick', 'title': 'Buy a cake', 'priority': 2, 'done': False, 'note': '', 'createdAt': D, 'order': 1, 'focus': D}]))
    assert re.search(r'\d+ of \d+', words()); btn(); assert a.get('Day off', 'Button')['on']; assert 'ay off' in words() and not re.search(r'\d+ of \d+', words()), words()
def wait_(): c = 'Today’s tasks'; assert not a.has(R('Old report'), within=c) and not a.has(R('Fix the app'), within=c); a.get(R('^Buy a cake'), within=c); a.get(R('can wait until tomorrow'), within=c)
def tick(): s = a.S; log = s['habitLog'].get(D, {}); h = next(h for h in s['habits'] if h['kind'] == 'check' and not h.get('link') and not log.get(h['id'])); a.click(R('^' + h['name']), within='Habits'); a.until(lambda: a.S['habitLog'].get(D, {}).get(h['id']) == 1, 'ticked'); a.click('Buy a cake', 'CheckBox', 'Today’s tasks'); top(); assert re.search(r'you still did \d+', words()), words()
def story(): top(); a.click('Your day, story'); a.get(R('A day off|day off'), wait=3); a.key('Escape'); a.closed()
def again(): top(); btn(); assert re.search(r'\d+ of \d+', words()); same(a.S['off'], {}); btn(); a.click('Undo', i=-1); same(a.S['off'], {})
def typed(): a.quick('day off tomorrow', R('^Day off')); same(a.S['off'].get('2027-02-11'), True)
def cal(): a.open('calendar'); a.get(R('^Thursday 11 February.*day off')); a.click(R('^Monday 8 February'), 'Button'); a.click('Make it a day off'); same(a.S['off'].get('2027-02-08'), True); a.click('Week'); a.wait(.4); a.shot('off-week')
def usual(): a.open('settings'); a.click('Sunday'); a.click('Wednesday'); same(a.S['settings']['offDays'], [2, 6]); same(a.S['off'].get('2027-02-07'), False); a.open('today'); top(); assert 'ay off' in words(); btn(); assert re.search(r'\d+ of \d+', words()); same(a.S['off'].get(D), False)
def dots(): a.open('wellbeing'); a.show('Consistency', 'Heading'); a.get('Day off', 'StaticText')
def narrow():
    a('size', w=1080, h=700); a.open('today'); top(); btn(); a.wait(.4); l = [a.get(n) for n in ('Day off', 'Widgets', 'Your view', 'Night')]; assert all(e['x'] >= 88 and e['x'] + e['w'] <= 1068 for e in l), l; assert max(e['y'] for e in l) - min(e['y'] for e in l) < 12; a('size', w=1440, h=900)
def reopened(): global a; dir = a.dir; a.stop(); a = App(dir); same(a.S['settings']['offDays'], [2, 6]); same(a.S['off'].get('2027-02-11'), True)
bad = steps('days off', ('one press on Today stops the counting', one_press), ('late tasks wait, picked ones stay', wait_), ('a habit can still be ticked', tick), ('the story agrees', story), ('press again and it counts, undo works too', again), ('type it in the add box', typed), ('any day in the calendar, past or coming', cal), ('usual days off in Settings, and working one of them', usual), ('consistency shows rest', dots), ('the narrowest window still fits the picture’s buttons', narrow), ('it is all there after reopening', reopened))
raise SystemExit(bad)
