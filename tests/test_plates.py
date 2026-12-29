"""Putting a meal together from single things."""
import re
from app import *
a = App(sample=True, page='meals'); T, F, SA, SU = '2027-02-11', '2027-02-12', '2027-02-13', '2027-02-14'
a.update(lambda p: (p['profile'].update(diet='nonveg'), p.update(meals={}, dishes=[])))
def slot(day, name): a.click(f'Add {name} for {day}'); a.get('Search food')
def on(): g = (a.find('On the plate', 'ScrollArea') or [None])[0]; return [e['label'][9:] for e in a.find(re.compile('^Take off '), 'Button', g)] if g else []
def fits(want, why=''): a.until(lambda: on() == want, f'the plate to be {want}, not {on()}. {why}')
def chip(n): a.click(n, 'Button', i=-1 if n in on() else 0)
def food(kind, n): a.click(re.compile(f'^{kind}, {n}$'), 'Button')
def meal(d, k): return a.S['meals'].get(d, {}).get(k)
def enter(): a.key('Enter')
def tick(n): a.show(n, 'CheckBox')
def tap():
    slot('Thursday', 'lunch'); assert a.get('Add to lunch')['off']; food('Vegetarian', 'Bhat'); food('Vegetarian', 'Dal'); a.click('Fish', 'Button', 'Show'); food('Non-vegetarian', 'Lau chingri'); fits(['Bhat', 'Dal', 'Lau chingri']); a.shot('plate'); a.click('Add to lunch'); a.closed()
    m = meal(T, 'lunch'); same(m['name'], 'Bhat, dal and lau chingri'); same(len(m['parts']), 3); a.get(re.compile('Bhat, dal and lau chingri'))
def shop(): a.update(lambda p: p.update(pantry=[])); a.wait(.3); [tick(i) for i in ('rice', 'dal', 'bottle gourd', 'prawns')]
def typed(): slot('Friday', 'lunch'); a.type('bhat, dal, lau chingri, mushroom, omlette'); fits(['Bhat', 'Dal', 'Lau chingri', 'Mushroom']); enter(); fits(['Bhat', 'Dal', 'Lau chingri', 'Mushroom', 'Omelette']); enter(); a.closed(); same(meal(F, 'lunch')['name'], 'Bhat, dal, lau chingri, mushroom and omelette')
def takeoff(): a.click(re.compile('mushroom and omelette')); a.click('Take off Mushroom'); fits(['Bhat', 'Dal', 'Lau chingri', 'Omelette']); food('Vegetarian', 'Bhat'); fits(['Dal', 'Lau chingri', 'Omelette']); a.click('Search food', 'Text'); a.key('Backspace'); fits(['Dal', 'Lau chingri']); a.click('Save lunch'); a.closed(); same(meal(F, 'lunch')['name'], 'Dal and lau chingri')
def gaps():
    slot('Saturday', 'lunch'); g = lambda: a.find(None, 'Button', a.group('Goes with it')); same(g()[0]['label'], 'Bhat')
    for n in (1, 2): e = g()[0]; a('click', x=e['x'] + e['w'] / 2, y=e['y'] + e['h'] / 2); a.until(lambda: len(on()) == n, f'{n} on the plate')
    same(len(set(on())), 2)
def stray(): was = on(); a('click', x=6, y=300); a.closed(); same(meal(SA, 'lunch'), None); slot('Saturday', 'lunch'); same(on(), was)
def before(): a.click('Bhat, dal and lau chingri', 'Button', i=-1); fits(['Bhat', 'Dal', 'Lau chingri']); a.click('Plates', 'Button', 'Show'); a.get('Ready plates for lunch'); a.click('Add to lunch'); a.closed(); same(len(meal(SA, 'lunch')['parts']), 3)
def unheard(): slot('Sunday', 'dinner'); a.type('zxqv stew'); enter(); fits(['Zxqv stew']); a.click('Add to dinner'); a.closed(); same(meal(SU, 'dinner')['parts'], [{'name': 'Zxqv stew'}])
def own():
    slot('Sunday', 'lunch'); food('Vegetarian', 'Bhat'); a.click('Search food', 'Text'); a.type('Didar kakra'); a.click('Add your own dish'); same(a.value('Name', i=-1), 'Didar kakra'); a.pick('Where it belongs', 'Fish'); a.fill('What to buy', 'crab, coconut'); a.click('Add dish')
    a.until(lambda: len(a.S['dishes']) == 1, 'dish kept'); d = a.S['dishes'][0]; same((d['kind'], d['diet']), ('fish', 'nonveg')); a.wait(.3); assert a.ui['sheet'], 'the plate is still open'; fits(['Bhat', 'Didar kakra']); a.click('Add to lunch'); a.closed(); tick('crab')
    slot('Sunday', 'breakfast'); a.click('Yours', 'Button', 'Show'); a.click('Delete Didar kakra'); a.until(lambda: a.S['dishes'] == [], 'gone'); a.click('Undo', i=-1); a.until(lambda: len(a.S['dishes']) == 1, 'back'); a.key('Escape'); a.closed()
def off(): a.click(re.compile('Didar kakra'), 'Button'); a.click('Take off lunch'); a.until(lambda: not meal(SU, 'lunch'), 'off'); a.click('Undo', i=-1); a.until(lambda: len((meal(SU, 'lunch') or {}).get('parts', [])) == 2, 'back')
def older(): a.update(lambda p: p['meals'].update({D: {'lunch': {'name': 'bhat, dal, lau chingri, mushroom, omlette', 'eaten': True}}})); a.click(re.compile('omlette'), 'Button'); fits(['Bhat', 'Dal', 'Lau chingri', 'Mushroom', 'Omelette']); a.click('Save lunch'); a.closed(); same(meal(D, 'lunch')['eaten'], True)
def quick(): a.quick('dinner: ruti, alur dom tomorrow'); same(meal(T, 'dinner')['name'], 'Ruti and alur dom'); a.quick('dinner: begun bhaja tomorrow'); same(meal(T, 'dinner')['name'], 'Ruti, alur dom and begun bhaja'); a.quick('snack: cha'); same(meal(D, 'chai')['name'], 'Cha')
def shown(): a.open('today'); a.click('Cha, eaten', 'CheckBox'); same(meal(D, 'chai')['eaten'], True)
def full(): a.open('meals'); slot('Friday', 'dinner'); a('copy', text='ruti\nbhat\ndal\nalu bhaja\nbegun bhaja\npapad\nshukto\nalu posto\nmacher jhol\nkosha mangsho\ntomato chutney\nsalad\nmishti doi\nrosogolla\ncha\n'); a.key('v', 'cmd'); a.until(lambda: len(on()) == 15, 'fifteen things'); a.shot('plate-full'); b = a.get('Add to dinner'); assert b['y'] + b['h'] < 900; a.click('Add to dinner'); a.closed(); same(len(meal(F, 'dinner')['parts']), 15)
bad = steps('plates', ('tap single things, then add them as one meal', tap), ('its shopping is on the bazaar list', shop), ('type the whole meal in one go', typed), ('take one thing off, tap again, backspace', takeoff), ('suggestions fill the gaps', gaps), ('a stray click outside keeps the half-made plate', stray), ('a plate from before goes on in one tap', before), ('something it has never heard of', unheard), ('your own dish: add, find, delete, undo', own), ('take the whole meal off, undo', off), ('a meal saved by the older version opens as separate things', older), ('quick add plans a meal, and joins one that’s there', quick), ('Today shows it and ticks it as one', shown), ('a list pasted in fills the plate, and it all still fits', full))
print(a.stop()); raise SystemExit(bad)
