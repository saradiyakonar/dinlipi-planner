import json, re, subprocess
from app import *
PIC = new_dir() + '/pic.png'
subprocess.run(['sips', '-s', 'format', 'png', '-Z', '900', ROOT + '/icon/icon.icns', '--out', PIC], capture_output=True)
a = App(sample=True, page='study'); R = re.compile
topic = lambda n: one(a.S['topics'], name=n)
def page(**k): return one(a.S['pages'], **k)
here = lambda: one(a.S['pages'], id=a.ui['note'])
body = lambda: here()['body']
kinds = lambda: [b['k'] for b in body()]
def write(*l):
    for i, t in enumerate(l):
        if i: a.key('Enter')
        a.type(t)
def opened(): a.until(lambda: a.ui['note'], 'the page to open'); a.get('Page', 'TextArea'); a.wait(.3)
NAME = a.S['topics'][0]['name']
def topic_page():
    a.click(R('^(Write notes|Notes) on ' + re.escape(NAME)), 'Button') if a.has(R('^Notes on ' + re.escape(NAME))) else a.click(R('^' + re.escape(NAME)), 'Button', i=-1); opened(); same(here()['topic'], topic(NAME)['id']); a.shot('1-empty')
    a.key('Escape'); a.click('Back'); a.until(lambda: not a.ui['note'], 'going back'); a.until(lambda: not a.S['pages'], 'the empty page to go')
    a.click(R('^' + re.escape(NAME)), 'Button', i=-1); opened()
def blocks():
    write('# Attention', 'Every token looks at **every** other one.', '- queries', 'keys'); a.key('Tab'); a.key('Enter'); a.type('values'); a.key('Enter'); a.key('Enter'); a.key('Enter')
    write('[] read the paper', 'try it in code'); a.key('Enter'); a.key('Enter'); write('> It is all you need'); a.key('Enter'); a.key('Enter'); write('1. first', 'second'); a.key('Enter'); a.key('Enter'); write('```x = 1', 'y = 2'); a.key('Enter'); a.key('Enter'); a.type('After.')
    same(kinds(), ['h1', 'p', 'bullet', 'bullet', 'bullet', 'todo', 'todo', 'quote', 'number', 'number', 'code', 'code', 'p']); b = body(); same([x.get('n') for x in b[2:5]], [None, 1, 1]); same(b[1]['t'], 'Every token looks at every other one.'); same(b[1]['m'], [{'at': 21, 'n': 5, 'b': True}]); same(b[-1]['t'], 'After.'); a.shot('2-blocks')
def looks():
    a.key('Enter'); a.type('Marked words'); a.key('ArrowLeft', 'shift'); [a.key('ArrowLeft', 'shift') for _ in range(4)]
    a.click('Bold'); a.click('Italic'); a.click('Underline'); a.click('Highlight'); a.click('Green'); a.click('Text colour'); a.click('Violet'); same(body()[-1]['m'], [{'at': 7, 'n': 5, 'b': True, 'i': True, 'u': True, 'hi': 150, 'ink': 300}])
    a.click('Bold'); assert 'b' not in body()[-1]['m'][0]; a.key('b', 'cmd'); assert body()[-1]['m'][0]['b']
    a.click('Link'); a.type('example.com/paper'); a.key('Enter'); a.wait(.3); same(body()[-1]['m'][0]['link'], 'https://example.com/paper'); a.shot('3-looks')
    a.key('ArrowRight'); a.click('Kind of block'); a.click('Heading 2'); same(kinds()[-1], 'h2'); a.click('Kind of block'); a.click('Text', 'Button', i=-1); same(kinds()[-1], 'p')
def undo():
    was = body(); a.key('Enter'); a.type('Oops'); a('send', what='undo:'); a('send', what='undo:'); same(body(), was); a('send', what='redo:'); a('send', what='redo:'); same(body()[-1]['t'], 'Oops'); a('send', what='undo:'); a('send', what='undo:'); same(body(), was)
def slash():
    a.key('Enter'); a.type('/call'); a.get('Blocks', 'Group'); a.shot('4-slash'); a.key('Enter'); a.type('Remember this'); same(body()[-1], {'k': 'callout', 't': 'Remember this'}); a.key('Enter'); a.key('Enter'); a.type('/'); a.click('Divider', 'Button', 'Blocks'); a.wait(.2); same(kinds()[-2:], ['line', 'p']); a.type('a/b and/or'); assert not a.has('Blocks', 'Group'); same(body()[-1]['t'], 'a/b and/or')
def picture():
    a.key('Enter'); a('files', paths=[PIC]); a.click('Add a picture'); a.until(lambda: 'image' in kinds(), 'the picture'); i = kinds().index('image'); assert body()[i]['pic']['id']; same(kinds()[-1], 'p'); a.type('Under it'); same(body()[-1]['t'], 'Under it'); a.shot('5-picture')
    [a.key('ArrowLeft') for _ in 'Under it']; a.key('Backspace'); a.click('Medium', None, 'Writing tools'); a.until(lambda: body()[i].get('size') == 2, 'a smaller picture'); a.wait(.4); a.shot('6-medium')
def subtopic():
    top = a.ui['note']; a.click('Add a subtopic', 'Button', 'Writing tools'); a.until(lambda: a.ui['note'] != top, 'the subtopic'); a.wait(.3); a.type('Multi-head'); a.key('Enter'); a.type('Many at once'); k = here(); same([k['title'], k['parent'], k['body'][0]['t']], ['Multi-head', top, 'Many at once']); a.shot('7-subtopic')
    a.click('New subtopic'); a.until(lambda: a.ui['note'] != k['id'], 'one inside it'); a.wait(.3); a.type('Heads'); a.wait(.2); same(here()['parent'], k['id']); a.click('Back'); a.until(lambda: a.ui['note'] == k['id'], 'up one'); a.click(NAME, 'Button', 'Subtopics'); a.until(lambda: a.ui['note'] == top, 'the top'); assert k['id'] in [b.get('page') for b in body()]; a.wait(.3); a.shot('8-tree')
def tick():
    e = a.get('Page', 'TextArea'); n = len(a.S['pages']); a('reveal', x=e['x'], y=e['y'], w=10, h=10); a.wait(.3); e = a.get('Page', 'TextArea'); hit = False
    for y in range(8, 420, 8):
        a('click', x=e['x'] + 10, y=e['y'] + y); 
        if any(b.get('done') for b in body()): hit = True; break
    assert hit, 'no box to tick'; same([b['t'] for b in body() if b.get('done')], ['read the paper'])
def dress():
    a.click('Page look'); a.click('Bookish'); a.click('Full width', i=-1); a.click('Colour', 'Button'); a.click('Icon: brain'); a.click('Sky'); a.key('Escape'); a.wait(.3); p = here(); same([p['letters'], p['wide'], p['icon'], p['hue'], p['band']], ['book', True, 'brain', 235, 235]); a.shot('9-dressed')
def rename(): a.fill('Page title', 'Attention, properly'); a.wait(.2); same(one(a.S['topics'], id=here()['topic'])['name'], 'Attention, properly')
def into():
    e = a.get('Page', 'TextArea'); a('reveal', x=e['x'], y=e['y'], w=10, h=10); a.wait(.3); e = a.get('Page', 'TextArea'); a('click', x=e['x'] + 220, y=e['y'] + 16); a.wait(.2)
def paste():
    into(); a.key('a', 'cmd'); n = len(body()); a('copy', text='## Plan\n\n- [x] one\n- two\n\nSome `code` here'); a('send', what='paste:'); a.wait(.3); same([(b['k'], b['t']) for b in body()[:4]], [('h2', 'Plan'), ('todo', 'one'), ('bullet', 'two'), ('p', 'Some code here')]); a('send', what='undo:'); same(len(body()), n)
    a.key('a', 'cmd'); was = body(); a('send', what='copy:'); a('send', what='paste:'); a.wait(.3); l = body(); same([b['k'] for b in l if b['t'] or b['k'] in ('line', 'image', 'page')], [b['k'] for b in was if b['t'] or b['k'] in ('line', 'image', 'page')]); same([b.get('m') for b in l][:13], [b.get('m') for b in was][:13]); a('send', what='undo:'); same(body(), was)
def reopen():
    global a; was = a.S['pages']; d = a.dir; a.stop(); a = App(dir=d, page='study'); same(a.S['pages'], was)
def task():
    a.open('work'); t = next(t for t in a.S['tasks'] if not t['done'] and t.get('status') == 'doing'); a.click(t['title'], 'Button'); a.fill('Notes', 'Ask **Dev** first', 'Edit task'); a.click('Turn into a page'); opened(); same(here()['body'], [{'k': 'p', 't': 'Ask Dev first', 'm': [{'at': 4, 'n': 3, 'b': True}]}]); a.click('Page', 'TextArea', fx=.9, fy=.05); a.key('Enter'); a.type('[] and test it'); a.wait(.2); same(one(a.S['tasks'], id=t['id'])['note'], 'Ask Dev first\n[ ] and test it'); a.shot('a-task')
    a.click('Task details'); a.get(R('^Open its page'), None, 'Edit task'); a.shot('b-sheet'); a.click('Save', 'Button', 'Edit task'); a.closed(); same(one(a.S['tasks'], id=t['id'])['note'], 'Ask Dev first\n[ ] and test it')
    a.tab('Work'); a.until(lambda: not a.ui['note'], 'the board again'); a.fill('Search tasks', 'and test it'); a.wait(.4); a.get(t['title'], 'Button'); a.shot('c-board')
def delete():
    a.open('study'); n = len(a.S['pages']); p = page(topic=one(a.S['topics'], name='Attention, properly')['id']); a.click('Notes on Attention, properly', i=-1); opened(); a.click('More for this page'); a.click('Delete page'); a.until(lambda: len(a.S['pages']) == n - 3, 'the page and both inside it to go'); a.click('Undo', i=-1); a.until(lambda: len(a.S['pages']) == n, 'them back'); same(page(id=p['id'])['body'], p['body'])
bad = steps('pages', ('a topic opens as a page, and an empty one isn’t kept', topic_page), ('headings, lists, quotes and code as you type', blocks), ('bold, italic, highlight, colour and links', looks), ('undo and redo', undo), ('the / menu', slash), ('pictures, and their size', picture), ('subtopics inside subtopics', subtopic), ('ticking a box', tick), ('letters, width, icon and colour', dress), ('renaming the page renames the topic', rename), ('paste and copy', paste), ('all there after closing the app', reopen), ('a task becomes a page', task), ('delete takes it all, undo brings it back', delete)); print(a.stop()[-600:]); raise SystemExit(bad)
