"""Real book covers, from a pretend catalogue."""
import re
from app import *
from shops import Shop, catalogue
W = Shop(catalogue); ENV = {'DINLIPI_COVERS': W.at}; d = new_dir(); a = App(dir=d, env=ENV, sample=True)
def book(t): return one(a.S['books'], title=t)
def add(): a.click('Add a book', 'Button'); a.get('Add to shelf')
def hits(): g = a.group('Add a book'); return [e for e in a.find(re.compile(' by '), 'Button', g)] if g else []
def row(n=1): a.until(lambda: len(hits()) >= n, f'{n} covers', 9); return hits()
def tap(e): a('click', x=e['x'] + e['w'] / 2, y=e['y'] + 50); a.wait(.3)
def press(n): a.click(n, 'Button', i=-1)
def cancel(): press('Cancel'); a.closed()
def b(id, title, author, pages, page, status, hue, **k): return {'id': id, 'title': title, 'author': author, 'lang': 'English', 'pages': pages, 'page': page, 'status': status, 'note': '', 'hue': hue, 'design': 1, 'addedAt': '2027-02-01', **k}
def sample(): a.wait(.5); same(W.asked, [])
def shelf():
    a.update(lambda p: (p['profile'].update(sample=False), p.update(books=[b('k1', 'normal people', 'Sally Rooney', 300, 40, 'reading', 20, startedAt='2027-02-01'), b('k2', 'My own zine', 'Me', 30, 0, 'want', 90), b('k3', 'Yellowface', 'R. F. Kuang', 336, 336, 'finished', 85, finishedAt='2027-02-02', cover=0)])))
    a.open('library'); a.until(lambda: book('normal people').get('cover') == 101, 'cover for the first', 9); a.wait(1.2); same(book('My own zine').get('cover'), None); same(book('Yellowface')['cover'], 0); assert os.path.exists(d + '/covers/101.jpg'); a.shot('covers-shelf')
def half():
    add(); a.fill('Title', 'fourth wi'); same(len(row()), 1); tap(row()[0]); same([a.value(n) for n in ('Title', 'Author', 'Pages')], ['Fourth Wing', 'Rebecca Yarros', '522']); s = lambda: len([x for x in W.asked if x.startswith('/search')]); n = s(); a.wait(1.1); same(s(), n, 'no second search after picking'); a.shot('covers-add'); press('Add to shelf'); a.closed(); same(book('Fourth Wing')['cover'], 401)
def square(): add(); a.fill('Title', 'Yellowface'); row(2); a.until(lambda: any('/202' in x for x in W.asked), 'the proper cover', 6); a.wait(.4); a.shot('covers-square'); tap(row(2)[0]); cancel()
def typed(): add(); a.fill('Pages', '77'); a.fill('Title', 'normal people'); tap(row()[0]); same(a.value('Pages'), '77'); a.fill('Title', 'Something else entirely'); a.get(re.compile('^No real cover found'), wait=6); assert not a.has('Use a drawn one'), 'a new title drops the old cover'; cancel()
def saving(): a.update(lambda p: p.update(books=[x for x in p['books'] if x['id'] != 'k1'])); add(); a.fill('Title', 'Normal People'); a.fill('Author', 'Sally Rooney'); press('Add to shelf'); a.closed(); a.until(lambda: (book('Normal People') or {}).get('cover') == 101, 'cover after saving', 9)
def other():
    a.click(re.compile('^Normal People by'), 'Button'); a.wait(.5); press('Edit book'); press('Other covers'); a.get('Cover 2', wait=6); a.until(lambda: len(a.find(re.compile(r'^Cover \d$'))) == 3, 'three that work', 6); a.click('Cover 2'); a.shot('covers-edit'); press('Save'); a.until(lambda: book('Normal People')['cover'] == 102, 'the second cover'); a.wait(.6); a.shot('covers-open')
    press('Edit book'); press('Use a drawn one'); press('Save'); a.wait(1); same(book('Normal People')['cover'], 0); press('Close'); a.closed()
def offline(): W.up = False; add(); a.fill('Title', 'Fourth Wing two'); a.get(re.compile('^Couldn’t reach'), wait=9); W.up = True; press('Try again'); a.get(re.compile('^No real cover found'), wait=9); press('Add to shelf'); a.closed(); assert book('Fourth Wing two')
def switch(): a.open('settings'); a.click('Real book covers', 'CheckBox'); a.get(re.compile('Dinlipi only goes online for recipe photos, and what you connect below')); a.open('library'); n = len(W.asked); add(); a.fill('Title', 'Yellowface'); a.wait(1.1); same(len(W.asked), n); assert not hits(); cancel()
def reopen(): global a; a.wait(.4); a.stop(); W.up = False; a = App(dir=d, env=ENV); a.open('library'); a.get(re.compile('^Fourth Wing by')); a.wait(.5); a.shot('covers-reopened')
def small(): W.up = True; a('size', w=1080, h=700); a.update(lambda p: p['settings'].update(bookCovers=True)); add(); a.fill('Title', 'yellowface'); row(2); a.wait(.4); e = a.get('Add to shelf'); assert e['y'] + e['h'] < 700, e; a.shot('covers-small'); cancel()
bad = steps('covers', ('sample books are never looked up', sample), ('books already on the shelf find their covers on their own', shelf), ('typing half a title shows covers, and picking one fills the rest', half), ('a square cover is swapped for the proper one', square), ('pages you typed are kept', typed), ('saving without picking still gets the cover', saving), ('change to another cover, then to a drawn one', other), ('offline: it says so, and the book still saves', offline), ('the switch in Settings stops all lookups', switch), ('covers are there after reopening, without the internet', reopen), ('the smallest window fits the add sheet', small))
print(a.stop()); raise SystemExit(bad)
