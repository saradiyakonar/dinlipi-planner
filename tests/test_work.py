import re, json
from app import *
a = App(sample=True, page='work'); R = re.compile; NL = '\n'
T = lambda t, x=None: one((x or a).S['tasks'], title=t)
card = lambda t: a.show(R('^' + t), 'Button')
def line(): a.fill('Add to To do', 'bug: login loops #voice ! tomorrow', enter=True); t = a.until(lambda: T('login loops'), 'the task'); same([t['kind'], t['projectId'], t['priority'], t['due']], ['bug', 'p-1', 1, '2027-02-11']); same(a.value('Add to To do'), '')
def page():
    a.click('login loops', 'Button'); w = 'Edit task'; a.fill('Notes', 'Only after a password reset.\nToken is stale.', w)
    for x in ('Reproduce it', 'Clear the token'): a.fill('Add a step', x, w, enter=True)
    a.click('Reproduce it', 'CheckBox', w); a.fill('Add a link', 'github.com/example/pull/9', w, enter=True); a.fill('Add an update', 'Found it', w, enter=True); a.click('Stuck', None, w); a.fill('Waiting on', 'API access', w); a.click('Save', 'Button', w); a.closed(); t = T('login loops')
    same(t['note'], 'Only after a password reset.\nToken is stale.'); same([[x['text'], x['done']] for x in t['steps']], [['Reproduce it', True], ['Clear the token', False]]); same(t['links'], ['github.com/example/pull/9']); same(t['updates'][0]['text'], 'Found it'); same([t['status'], t['waiting'], t['kind'], t['priority']], ['stuck', 'API access', 'bug', 1]); a.get('Waiting on API access', within='Stuck')
def cancel(): was = T('login loops'); a.click('login loops', 'Button'); a.fill('Task', 'x', 'Edit task'); a.click('Cancel', 'Button', 'Edit task'); a.closed(); same(T('login loops'), was)
def drag():
    c = card('login loops'); t = a.get('Done', 'Group'); a.drag(a.at(c, .6), (t['x'] + t['w'] / 2, c['y'] + 40)); a.until(lambda: T('login loops').get('doneAt') == D, 'done today'); a.wait(.5)
    a.over(lambda: a.show('login loops', 'Button'), 'More for login loops'); a.click('More for login loops'); a.click('Move to Doing'); a.until(lambda: not T('login loops')['done'] and not T('login loops').get('doneAt') and T('login loops')['status'] == 'doing', 'back to doing')
def cards(): return len([e for e in a.look() if e['label'].startswith('More for')])
def filters():
    n = lambda: len([x for c in ('To do', 'Doing', 'In review', 'Stuck', 'Done') for x in a.find(None, 'CheckBox', a.group(c))])
    a.fill('Search tasks', 'stale'); a.wait(.5); same(n(), 1); a.key('a', 'cmd'); a.key('Backspace'); a.click('Demo', 'Button'); a.wait(.5); same(n(), 1); a.click('Demo', 'Button'); a.click('Portfolio', 'Button'); a.wait(.5); same(n(), 1); a.click('Everything'); a.wait(.4)
def standup():
    a.click('Copy', 'Button', 'Stand-up'); t = a.copied; assert re.search(r'^Yesterday\n• Voice agent: ', t), t; assert 'login loops' in t; assert re.search(r'Stuck\n• Client dashboard: Load the November file, waiting on', t), t; assert not re.search('wifi bill|rent|jeans', t), t
def notes():
    a.click('Meeting notes'); a.get('Meeting title'); a.click('Client call', 'Button'); pick('Project', 'p-2', i=-1); a.fill('Who was there', 'Sana, Dev'); a.click('Notes', 'Text')
    for l in ('They like the map.', '[] send the export', '[] @Dev share the file', '! weekly calls', '? who signs off'): a.type(l); a.key('Enter')
    a.type('Last line.'); a.wait(.2); same(a.value('Notes'), 'They like the map.\nLast line.'); m = a.S['meetings'][-1]; same(m['title'], 'Client call'); same([x['text'] for x in m['decisions']], ['weekly calls']); same([x['text'] for x in m['questions']], ['who signs off']); same([[x['who'], x['text']] for x in m['others']], [['Dev', 'share the file']])
    t = T('send the export'); same([t['meetingId'], t['projectId']], [m['id'], 'p-2']); a.click('Copy notes'); w = '^Client call, 10 Feb\nWith Sana, Dev\n\nDecisions\n• weekly calls\n\nAction items\n• Riya: send the export\n• Dev: share the file'; assert re.search(w, a.copied), a.copied
def pick(label, id, within=None, i=0): a.pick(label, one(a.S['projects'], id=id)['name'], within, i)
def item(): a.click('send the export', 'Button'); a.get('From Client call, Today', within='Edit task'); a.key('Escape'); a.closed(); a.tab('Board'); a.get('send the export', 'Button', 'To do'); a.tab('Meetings')
def blank():
    n = len(a.S['meetings']); a.click('New meeting'); a.wait(.2); a.click(R('^Client call'), 'Button'); a.until(lambda: len(a.S['meetings']) == n, 'blank one gone'); a.fill('Search meetings', 'weekly calls'); a.wait(.4); same(len([m for m in a.S['meetings'] if a.has(R('^' + m['title'] + ','), 'Button')]), 1); a.key('a', 'cmd'); a.key('Backspace')
    a.click('More for this meeting'); a.click('Delete meeting'); a.until(lambda: len(a.S['meetings']) == n - 1 and T('send the export')['from'] == 'Client call' and not T('send the export').get('meetingId'), 'deleted'); a.click('Undo', i=-1); a.until(lambda: len(a.S['meetings']) == n, 'back')
def ship():
    w = 'Log something you shipped'; a.click('Log shipped work'); a.fill('What shipped', 'Export to CSV', w); a.fill('What was implemented', 'Streams rows, so big files work.', w); pick('Project', 'p-2', w); a.click('Log it', 'Button', w); a.closed(); a.tab('Shipped'); a.show(R('Streams rows, so big files work')); assert not a.has(R('wifi bill')); a.click('Copy', 'Button', 'This week'); assert 'Export to CSV. Streams rows, so big files work.' in a.copied, a.copied
def quick():
    a.quick('bug: chart blinks #client', R('Task: chart blinks')); t = T('chart blinks'); same([t['kind'], t['projectId'], t['focus']], ['bug', 'p-2', D]); a.key('n', 'cmd'); a.type('sync with Dev tomorrow 4pm'); a.click(R('Meeting notes'), 'Button', i=-1); a.get('Meeting title'); m = a.S['meetings'][-1]; same([m['title'], m['date'], m['start']], ['sync with Dev', '2027-02-11', 960])
def project(): a.click('Portfolio', 'Button'); a.click('Edit project'); a.fill('Worth remembering', 'Domain renews in May'); a.click('Personal', i=-1); a.click('Save', 'Button'); a.closed(); a.get(R('Domain renews in May')); assert one(a.S['projects'], name='Portfolio')['personal']
bad = steps('work', ('one typed line becomes a sorted task', line), ('a task page keeps notes, steps, links, updates and what it waits on', page), ('cancel changes nothing', cancel), ('drag to Done dates it; the menu moves it too', drag), ('filters and search reach inside notes and steps', filters), ('stand-up copies work, not private life', standup), ('meeting notes sort themselves while typing', notes), ('an action item is a real task that knows its meeting', item), ('empty pages vanish, search works, delete can be undone and keeps tasks', blank), ('shipped: log something by hand', ship), ('quick add knows projects, kinds and meetings', quick), ('project notes and a personal switch', project)); a.stop(); raise SystemExit(bad)
