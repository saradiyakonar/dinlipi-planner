"""Stories: open, read, plan, keep."""
import re
from app import *
a = App(sample=True)
def bubs(): return a.find(re.compile(', story'), 'Button', a.group('Stories'))
def names(): return [e['label'].split(', story')[0] for e in bubs()]
def seen(): return len([e for e in bubs() if e['label'].endswith('seen')])
def tap(i): a('wheel', dy=-20000); e = a.show(bubs()[i]['label'], 'Button'); a('click', x=e['x'] + e['w'] / 2, y=e['y'] + 35); a.get('Pause'); a.wait(.5)
def words(): g = a.group(re.compile('^Story: ')); return [e['value'] or e['label'] for e in a.find(None, 'StaticText', g)][1:] if g else []
def head(): return (words() or [''])[0]
def turned(was, wait=2): a.until(lambda: head() != was, 'the next one', wait); return head()
def left(): a.until(lambda: not a.group(re.compile('^Story: ')), 'the story to close'); a.closed()
def count(): return len(a.S['events']) + len(a.S['tasks'])
def spot(fx): b = a.get('Skip ahead'); l = a.get('Back'); w = l['w'] + b['w']; return l['x'] + w * fx, l['y'] + 260
def row(): same(len(bubs()), 6); same(names()[0], 'Your day'); same(seen(), 0)
def day(): tap(0); assert re.match(r'^\d+ of \d+ done\.$', head()), words(); a.click('Next', 'Button'); a.until(lambda: head() == 'Next up: Lunch with Riya', 'the next slide'); a.shot('story-day'); a.key('Escape'); left(); assert 'day' in a.S['storySeen'][D]; same(seen(), 1)
def fits(): tap(1); l, r = a.get('Back'), a.get('Skip ahead'); assert abs((l['x'] + r['x'] + r['w']) / 2 - 720) < 1.5 and l['y'] >= 0 and l['y'] + l['h'] <= 900 and l['h'] > 500, (l, r); a.shot('story')
def alone(): turned(head(), 8)
def paused():
    run = lambda: a.state()['story']; a.click('Pause'); x = run(); a.wait(.6); same(run(), x); a.click('Play'); a.wait(.4); assert run() != x; h = head(); x, y = spot(.7); a('hold', x=x, y=y); a.wait(.12); r = run(); a.wait(.6); same(run(), r); a('letgo', x=x, y=y); a.wait(.25); same(head(), h, 'letting go after a hold doesn’t skip')
def skip(): a.key('ArrowLeft'); one = head(); x, y = spot(.7); a('click', x=x, y=y); two = turned(one); x, y = spot(.12); a('click', x=x, y=y); same(turned(two), one)
def plan():
    n = count(); a.key('ArrowRight'); a.key('ArrowRight'); add = re.compile('^Add to '); a.get(add, 'Button'); a.click(add, 'Button'); same(count(), n + 1); a.click('Added. Tap to undo'); same(count(), n); a.click(add, 'Button'); same(count(), n + 1)
def keep(): h = head(); a.click('Did this today'); a.type('best day in a while'); a.key('ArrowLeft'); a.key('ArrowRight'); a.wait(.3); same(head(), h); m = a.S['moments'][-1]; same((m['note'], m['date']), ('best day in a while', D)); a.shot('story-kept'); a.key('Escape'); a.wait(.5); a.ui['sheet'] and a.key('Escape'); left(); a('wheel', dy=-20000); a.click('5 moments kept'); same(a.ui['page'], 'journal')
def journal():
    notes = re.compile('^Note for '); a.show('Moments', 'Group'); same(len(a.find(notes)), 5); same(a.get(notes)['value'], 'best day in a while'); a.click(notes); a.key('a', 'cmd'); a.type('best day in ages'); same(a.S['moments'][-1]['note'], 'best day in ages'); a.shot('moments'); a.click(re.compile('^Options for ')); a.click('Remove', i=-1); a.until(lambda: len(a.S['moments']) == 4, 'removed'); a.click('Undo', i=-1); a.until(lambda: len(a.S['moments']) == 5, 'back')
def ends(): a.open('today'); tap(5); [a.key('ArrowRight') for _ in range(3)]; left()
def tomorrow(): was = names(); a('clock', now='2027-02-11T09:00:00'); a.wait(.5); same([n for n in names()[1:] if n in was], []); same(seen(), 0)
bad = steps('stories', ('a row of them, your own day first', row), ('your day tells what really happened', day), ('it opens out of its bubble and fits the window', fits), ('moves on by itself', alone), ('stops while paused, and while held', paused), ('a quick tap skips, and the left side goes back', skip), ('add it to the week, and take it back', plan), ('keep it with a line; typing never skips', keep), ('the journal keeps it, edits it, removes it, brings it back', journal), ('after the last one it closes by itself', ends), ('a new day brings new ones, none seen', tomorrow))
print(a.stop()); raise SystemExit(bad)
