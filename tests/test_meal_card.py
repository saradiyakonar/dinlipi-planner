"""The plate on Today draws whatever the meal is."""
import re
from app import *
a = App(sample=True); C = 'Today’s meals'
def put(m): a.update(lambda p: p.update(meals={D: m} if m else {}))
def plain(n): return {'name': n, 'eaten': False}
def drawn(want): a.until(lambda: a.state()['plate'] == want, f'{want} on the plate, not {a.state()["plate"]}')
def off(): a('move', x=4, y=4); a.wait(.2)
def row(n): e = a.show(n, 'StaticText', C); a.hover(e)
a.update(lambda p: (p['profile'].update(diet='nonveg'), p.update(dishes=[]))); put(None); a.show('Add dinner')
def older(): put({'breakfast': plain('Coffee and biscuits'), 'lunch': plain('bhat, dal, lau chingri, mushroom, omlette')}); row('Lunch'); drawn(['Bhat', 'Dal', 'Lau chingri', 'Mushroom', 'Omelette']); row('Breakfast'); drawn(['Coffee', 'Biscuits']); off()
def new(): a.click('Add dinner'); a.type('ruti, alur dom'); a.key('Enter'); a.click('Add to dinner'); a.closed(); off(); drawn(['Ruti', 'Alur dom'])
def one_thing(): a.click(re.compile('^bhat, dal'), 'Button', C); a.click('Take off Mushroom'); a.click('Search food', 'Text'); a.type('begun bhaja'); a.key('Enter'); a.click('Save lunch'); a.closed(); off(); drawn(['Bhat', 'Dal', 'Lau chingri', 'Omelette', 'Begun bhaja'])
def quick(): a.quick('snack: cha, muri'); drawn(['Cha', 'Muri'])
def ticking(): put({'breakfast': plain('Toast'), 'lunch': plain('bhat, dal')}); a.open('meals'); a.open('today'); drawn(['Toast']); a.click('Toast, eaten', 'CheckBox'); off(); drawn(['Bhat', 'Dal']); a.click('bhat, dal, eaten', 'CheckBox'); off(); drawn(['Bhat', 'Dal'])
def unknown(): put({'dinner': plain('zxqv stew')}); drawn(['Zxqv stew'])
def opens(): a.click(re.compile('^Change dinner')); a.get('Save dinner'); a.key('Escape'); a.closed()
def cleared(): put(None); drawn([])
def full(): put({'lunch': plain('bhat, dal, alu bhaja, begun bhaja, shukto, macher jhol, kosha mangsho, tomato chutney, papad, salad, mishti doi, rosogolla')}); a.until(lambda: len(a.state()['plate']) == 12, 'twelve things'); a.show(re.compile('^Change lunch')); a.wait(.6); a.shot('meal-card')
bad = steps('meal card', ('nothing planned, nothing drawn', lambda: drawn([])), ('meals typed in the older version are drawn thing by thing', older), ('a new meal turns up on the plate as soon as it’s added', new), ('adding or taking off one thing redraws it', one_thing), ('so does quick add', quick), ('ticking a meal moves on to the next one', ticking), ('something it doesn’t know still gets a bowl', unknown), ('tapping the plate opens that meal', opens), ('taking the meal off clears the plate', cleared), ('all of it fits on the plate', full))
print(a.stop()); a = App(sample=True, now='2026-12-25T10:20:00')
bad += steps('meal card', ('festival food has commas between the names', lambda: a.get('Festival plate: Plum cake, Chicken roast, Duck vindaloo, Nolen gur ice cream'))); print(a.stop()); raise SystemExit(bad)
