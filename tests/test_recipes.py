"""The recipe journal: photos from anywhere, the bazaar list, the plate, the journal, and backups."""
import re, shutil, subprocess
from app import *
from shops import Shop, photos, png
W = Shop(photos); d, tmp = new_dir(), new_dir(); ENV = {'DINLIPI_PHOTOS': W.at, 'DINLIPI_SAVE': tmp + '/out.json'}; N = 'Riya’s banana bread'
def put(n, b): open(f'{tmp}/{n}', 'wb').write(b); return f'{tmp}/{n}'
A = put('a.png', png(900, 1200, 5)); subprocess.run(['/usr/bin/sips', '-s', 'format', 'heic', A, '--out', tmp + '/IMG_1.HEIC'], capture_output=True)
a = App(dir=d, env=ENV); a.settle()
def get(n): return one(a.S['recipes'], name=n)
def size(p): o = subprocess.run(['/usr/bin/sips', '-g', 'pixelWidth', '-g', 'pixelHeight', f'{d}/photos/{p["id"]}.jpg'], capture_output=True, text=True).stdout; return tuple(int(x) for x in re.findall(r'pixel\w+: (\d+)', o))
def kept(): return os.listdir(d + '/photos') if os.path.isdir(d + '/photos') else []
def newest(want):
    """The photo that was just brought in, by its size."""
    def look(): l = sorted(kept(), key=lambda f: -os.path.getmtime(f'{d}/photos/{f}')); return l and size({'id': l[0][:-4]}) == want
    a.until(look, f'a photo of {want}', 12)
def one_sheet(): a.gone('Search for a photo'); a.wait(.3)
def spot(n): e = a.show(re.compile(f'^{n} photo\\. ')) if a.has(re.compile(f'^{n} photo\\. ')) else a.group(f'{n} photo'); return e
def drop(n, **k): e = spot(n); r = a('drop', x=e['x'] + e['w'] / 2, y=e['y'] + min(e['h'] / 2, 70), **k); assert r['ok'], 'nowhere to drop it'; a.wait(.2)
def press(n): a.click(n, 'Button', i=-1)
def empty(): a.open('meals'); a.click('Recipes'); a.get('What do you cook on repeat?'); a.shot('recipes-empty'); a.click('Write down the first one'); assert a.get('Add recipe', 'Button')['off']; same(W.asked, [])
def online():
    a.fill('Name', N); press('Find a cover photo online'); a.get('Tap one to use it.'); assert any('q=banana+bread' in x or 'q=banana%20bread' in x for x in W.asked), W.asked; assert not any('riya' in x.lower() for x in W.asked), 'the name around it stays home'
    pics = re.compile(r', \d of 3$'); a.until(lambda: len(a.find(pics, 'Button')) == 3, 'three photos'); a.wait(.4); a.shot('recipes-finder'); a.click(pics, 'Button'); one_sheet(); newest((1200, 800)); a.get(re.compile('^Same as the cover'))
def iphone(): a('files', paths=[tmp + '/IMG_1.HEIC']); press('Upload a card photo'); newest((900, 1200)); a.until(lambda: not a.has(re.compile('^Same as the cover')), 'the card to have its own')
def dragging(): e = spot('Cover'); x, y = e['x'] + 100, e['y'] + 60; a.drag((x, y), (x, y + 30)); a.shot('recipes-dragged')
def rest():
    a.fill('Minutes', '65'); a.fill('Serves', '8'); a.fill('Where it’s from', 'https://www.photos.example/bread'); a.fill(re.compile('^Ingredients'), '• 3 ripe bananas\n- 2 eggs\n\n1 1/2 cups flour\nSalt'); a.fill(re.compile('^Method'), '1. Mash the bananas.\n2. Bake at 170 for 50 minutes.'); a.shot('recipes-form'); press('Add recipe'); a.get('What goes in')
    r = get(N); same(r['items'], ['3 ripe bananas', '2 eggs', '1 1/2 cups flour', 'Salt']); same(r['steps'], ['Mash the bananas.', 'Bake at 170 for 50 minutes.']); same(r['mins'], 65); assert r['card']['id'] != r['cover']['id']; assert r['cover']['y'] < 45 and r['cover']['x'] == 50, r['cover']; same(r['cover']['by'], 'Ria, CC BY'); same((size(r['cover']), size(r['card'])), ((1200, 800), (900, 1200))); a.get('1 hr 5 min, serves 8'); assert 'base64' not in json.dumps(r); a.shot('recipes-view')
def arrows(): y = get(N)['cover']['y']; press('Edit'); e = spot('Cover'); a('click', x=e['x'] + 100, y=e['y'] + 60); a.key('ArrowDown'); press('Save'); a.until(lambda: get(N)['cover']['y'] > y, 'the photo to move down')
def links(): press('photos.example'); a.click(re.compile('^Photo: Ria')); same(a.opened, ['https://www.photos.example/bread', 'https://photos.example/2'])
def bazaar(): press('Add to bazaar list'); a.said('3 things added'); l = lambda: [(x['name'], x['group']) for x in a.S['bazaar']['2027-02-08']['extra']]; same(l(), [('banana', 'Sabzi and fruit'), ('eggs', 'Fish, meat and eggs'), ('flour', 'Dal, rice and masala')]); press('Add to bazaar list'); a.said('already'); same(len(l()), 3)
def plan():
    at = lambda day, k: (a.S['meals'].get(day, {}).get(k) or {}).get('name'); press('Plan it'); press('Tomorrow'); press('Evening snack'); a.shot('recipes-plan'); press('Add to tomorrow’s plate'); a.until(lambda: at('2027-02-11', 'chai') == N, 'planned'); press('Undo'); a.until(lambda: not at('2027-02-11', 'chai'), 'undone'); press('Plan it'); press('Add to today’s plate'); a.until(lambda: at(D, 'dinner') == N, 'planned for today')
def making():
    a.fill('How did it turn out?', 'Office finished it before lunch'); press('I made this'); a.wait(.3); w = a.show('When'); a.click('When'); a.shot('recipes-when')
    press('Earlier') if a.has('Earlier') else None; a.click(re.compile('^(Monday )?1 February'), 'Button'); press('I made this'); a.until(lambda: len(get(N)['made']) == 2, 'two entries'); same([(m['date'], m['note']) for m in get(N)['made']], [(D, 'Office finished it before lunch'), ('2027-02-01', '')])
    a.fill('Notes to self', 'Less sugar'); press('Close'); a.closed(); same(get(N)['note'], 'Less sugar'); a.get('Kitchen journal'); same(len(a.find(re.compile(f'^{N}.*(lunch|Made it)$'), 'Button', a.group('Kitchen journal'))), 2); a.get(re.compile('1 hr 5 min, made twice')); a('wheel', dy=-9000); a.shot('recipes-page')
def from_meal(): a.open('today'); a.click(N, 'Button', 'Today’s meals'); press(f'Open the recipe for {N}'); a.get('What goes in'); a.click('Close', 'Button', N); a.gone('What goes in'); a.get('Close'); a.key('Escape'); a.closed()
def blog():
    a.key('n', 'cmd'); a.wait(.3); a.type('recipe: Lemon rice'); a.key('Enter'); a.get('Where it’s from'); same(a.value('Name'), 'Lemon rice'); press('Find a card photo online'); a.get(re.compile('^No photos of “Lemon rice”')); a.fill('Search for a photo', 'lemon'); press('Search'); a.get(re.compile('^No photos of “lemon”')); same(get('Lemon rice'), None); L = 'Link to a photo or recipe'
    a.fill(L, 'not a link'); press('Use its photo'); a.said('doesn’t look like a link'); a.fill(L, W.at + '/plain'); press('Use its photo'); a.said('No picture at that link'); a.fill(L, W.at + '/blog'); press('Use its photo'); one_sheet(); a.get(re.compile('^Same as the card')); press('Add recipe'); a.get('Just the name so far.'); same(get('Lemon rice')['card']['by'], '127.0.0.1')
def dropped():
    press('Edit'); drop('Cover', paths=[put('notes.txt', b'hello there')]); a.said('That isn’t a picture'); drop('Cover', paths=[put('bad.png', b'nope')]); a.said('bad.png couldn’t be opened'); drop('Cover', paths=[put('x.png', png(300, 200, 8))]); newest((300, 200)); drop('Cover', html=f'<img src="{W.at}/pic/3">'); newest((700, 800))
    press('Find a cover photo online'); a.get('Search for a photo'); a('copy', pic=put('p.png', png(320, 240, 6))); a.click('Search for a photo', 'Text'); a.key('v', 'cmd'); one_sheet(); newest((320, 240)); press('Take off the cover photo'); a.get(re.compile('^Same as the card')); press('Save'); a.until(lambda: get('Lemon rice').get('card') and not get('Lemon rice').get('cover'), 'cover taken off')
def stray(): I = re.compile('^Ingredients'); press('Edit'); a.fill(I, '1 lemon'); a('click', x=6, y=300); a.gone('Edit recipe'); press('Edit'); same(a.value(I), '1 lemon'); a.key('Escape'); a.gone('Edit recipe'); press('Edit'); same(a.value(I), '1 lemon'); press('Cancel'); a.gone('Edit recipe'); press('Edit'); same(a.value(I), ''); press('Cancel'); a.gone('Edit recipe'); press('Close'); a.closed()
def offline(): a.open('meals', 'recipes'); a.click(re.compile('^Lemon rice'), 'Button'); press('Edit'); W.up = False; press('Find a cover photo online'); a.fill('Search for a photo', 'curd rice'); press('Search'); a.get(re.compile('^Couldn’t reach the photo collections'), wait=6); a('files', paths=[A]); press('Upload your own'); one_sheet(); newest((900, 1200)); press('Save'); W.up = True; press('Close'); a.closed()
def search():
    tiles = lambda: a.find(re.compile(f'^({N}|Lemon rice), .*made'), 'Button'); a.fill('Search your recipes', 'flour'); a.until(lambda: len(tiles()) == 1, 'one recipe'); a.key('a', 'cmd'); a.key('Backspace'); a.click('Want to try'); a.until(lambda: len(tiles()) == 1, 'one to try'); a.click(re.compile('^Lemon rice'), 'Button'); press('More for this recipe'); press('Delete recipe'); a.closed(); a.until(lambda: len(a.S['recipes']) == 1, 'deleted'); press('Undo'); a.until(lambda: len(a.S['recipes']) == 2, 'back'); a.click('All')
def backup():
    global a
    was = a.S['recipes']; a.open('settings'); a.click('Save a backup'); a.said('Backup saved'); a.wait(.4); a.stop(); b = App(env={**ENV, 'DINLIPI_OPEN': tmp + '/out.json'}); b.settle(); b.open('settings'); b.click('Open a backup'); b.click('Replace', i=-1); b.until(lambda: len(b.S['recipes']) == 2, 'restored'); same(b.S['recipes'], was); assert 'photos' not in b.S
    for r in was:
        for p in (r.get('card'), r.get('cover')): assert not p or os.path.exists(f'{b.dir}/photos/{p["id"]}.jpg'), p
    b.open('meals', 'recipes'); b.shot('recipes-restored'); b.stop()
def reopen(): global a; W.up = False; n = len(W.asked); a = App(dir=d, env=ENV); a.open('meals', 'recipes'); a.shot('recipes-reopened'); same(len(W.asked), n)
def missing(): global a; a.stop(); shutil.rmtree(d + '/photos'); a = App(dir=d, env=ENV); a.open('meals', 'recipes'); a.get(re.compile('^Lemon rice')); a.shot('recipes-drawn')
bad = steps('recipes', ('the empty page invites a first recipe', empty), ('a cover photo found online also becomes the card', online), ('the card gets its own photo from an iPhone file', iphone), ('dragging chooses what shows', dragging), ('the rest is filled in, saved, and opens', rest), ('the arrow keys move a photo too', arrows), ('links open in the browser', links), ('ingredients go on the bazaar list once', bazaar), ('it goes on a day’s plate, and can be undone', plan), ('every time you make it is kept', making), ('a planned recipe opens from the meal', from_meal), ('a link to a recipe page gives its photo', blog), ('pictures can be dropped or pasted, and other files are refused', dropped), ('a stray click keeps what was typed', stray), ('offline: it says so, and a photo can still be uploaded', offline), ('search, filters, delete and undo', search), ('a backup carries the photos to another Mac', backup), ('photos are there after reopening, without the internet', reopen), ('a photo file that went missing falls back to a drawing', missing))
print(a.stop()); raise SystemExit(bad)
