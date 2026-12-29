"""Painted illustrations for a recipe's card and cover."""
import re, subprocess
from app import *
d = new_dir(); a = App(dir=d, size=(1280, 820)); a.settle()
def r(): return a.S['recipes'][0]
def size(p): o = subprocess.run(['/usr/bin/sips', '-g', 'pixelWidth', '-g', 'pixelHeight', f'{d}/photos/{p["id"]}.jpg'], capture_output=True, text=True).stdout; return [int(x) for x in re.findall(r'pixel\w+: (\d+)', o)]
def kept(): return len(os.listdir(d + '/photos')) if os.path.isdir(d + '/photos') else 0
def press(n): a.click(n, 'Button', i=-1)
def all_(n): a.until(lambda: len(a.find(re.compile(r'^Illustration \d+$'))) == n, f'{n} illustrations', 8)
def gone(): a.gone(re.compile(r'^Illustration \d+$'), wait=20); a.wait(.3)
def cover():
    a.open('meals', 'recipes'); a.click('Write down the first one'); a.fill('Name', 'Banana bread'); a.fill(re.compile('^Ingredients'), '3 bananas\n2 eggs\n100 g butter'); press('Paint a cover illustration'); all_(6); same(a.get('It’s a picture of', 'Button')['value'], 'Loaf cake or bread'); assert a.get('Make a matching card too')['on'] or a.get('Make a matching card too')['value'] == '1'; a.wait(4); a.shot('paint-cover'); press('Illustration 2'); gone(); same(kept(), 2); a.shot('paint-form')
def saved(): press('Add recipe'); a.get('What goes in'); a.until(lambda: r().get('cover') and r().get('card'), 'saved'); same((size(r()['cover']), size(r()['card'])), ([1800, 643], [1440, 1800])); same(kept(), 2); a.shot('paint-recipe')
def card():
    was = r()['cover']['id'], r()['card']['id']; press('Edit'); press('Paint a card illustration'); all_(8); e = a.get('Make a matching cover too'); assert not e['on'] and e['value'] != '1', 'the cover has its own already'; press('Paint more'); all_(16); a.pick('It’s a picture of', re.compile('^Cupcake')); a.click('Tomato red'); all_(8); a.wait(4); a.shot('paint-card'); press('Illustration 3'); gone(); press('Save'); a.until(lambda: r()['card']['id'] != was[1], 'a new card'); same(r()['cover']['id'], was[0])
def back(): was, n = r(), kept(); press('Edit'); press('Paint a cover illustration'); all_(6); a.key('Escape'); gone(); press('Cancel'); same(r(), was); same(kept(), n); press('Close'); a.closed()
def dark(): global a; a.update(lambda p: p['settings'].update(appearance='dark')); a.wait(.6); a.shot('paint-list'); a.click(re.compile('^Banana bread'), 'Button'); press('Edit'); press('Paint a card illustration'); all_(8); a.wait(4); a.shot('paint-dark'); a.stop(); a = App(dir=d); a.open('meals', 'recipes'); a.get(re.compile('^Banana bread')); a.shot('paint-reopened')
bad = steps('paint', ('a cover is painted from the name, and the card matches', cover), ('only the one picked is kept, and it’s saved with the recipe', saved), ('the card can be changed on its own: more, another dish, a colour', card), ('backing out changes nothing', back), ('it shows in the list, in the dark, and after reopening', dark))
print(a.stop()); raise SystemExit(bad)
