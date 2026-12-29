# What waits to be chosen, starting from everything the older app had.
import json
from app import *
T = lambda t: one(a.S['tasks'], title=t)
d = new_dir(); json.dump({'source': 'Tracker', 'at': D, 'items': [{'ref': 'A-1', 'title': 'Fix the login', 'project': 'Alpha', 'from': 'Weekly call, 9 Feb'}, {'ref': 'A-2', 'title': 'Build the page', 'project': 'Beta', 'status': 'doing'}, {'ref': 'A-3', 'title': 'Old thing', 'project': 'Beta'}]}, open(d + '/inbox.json', 'w'))
a = App(); a.settle(); json.dump(a.S, open(d + '/planner.json', 'w')); a.stop(); was = sorted(os.listdir(d)), open(d + '/planner.json').read(); mine = new_dir(); a = App(mine, env={'DINLIPI_OLDER': d})
def bring(): a.open('work'); a.get('3 open tasks of yours from Tracker'); same(len(a.S['tasks']), 0); a.click('Choose'); a.click('Old thing', 'CheckBox'); a.click('Bring in 2'); a.until(lambda: len(a.S['tasks']) == 2 and len(a.S['projects']) == 2, 'two in'); same([[x['title'], x['kind'], x.get('status', 'todo'), x['ref'], x.get('from', '')] for x in a.S['tasks']], [['Fix the login', 'bug', 'todo', 'A-1', 'Weekly call, 9 Feb'], ['Build the page', 'build', 'doing', 'A-2', '']]); a.closed(); assert not a.has('Choose')
def back():
    global a
    a.click('Undo'); a.until(lambda: not a.S['tasks'], 'undone'); a.click('Not now'); a.gone('Choose'); a.wait(.9); a.stop(); a = App(mine, page='work', env={'DINLIPI_OLDER': d}); same((sorted(os.listdir(d)), open(d + '/planner.json').read()), was, 'the older app’s folder is only read'); a.wait(.5); assert not a.has('Choose')
bad = steps('inbox', ('waits to be asked, then brings in only what was picked', bring), ('undo puts them back, and they are not offered twice', back)); a.stop(); raise SystemExit(bad)
