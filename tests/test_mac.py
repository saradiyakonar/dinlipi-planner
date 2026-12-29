from app import *
a = App(sample=True, now='2027-02-10T13:15:00'); lunch = lambda: [x for x in a.state()['pings'] if x[0] == 'Lunch with Riya']
def flat(l): return [x for m in l for x in [m] + flat(m['sub'])]
def remind(): a.wait(.8); same(len(lunch()), 0); a('clock', now='2027-02-10T13:21:00'); a.until(lambda: lunch(), 'the reminder', 8); same(lunch()[0], ['Lunch with Riya', 'In 9 minutes, at 1:30 pm.']); a('clock', now='2027-02-10T13:22:00'); a.wait(1); same(len(lunch()), 1)
def hide(): a.open('goals'); a('window', what='close'); a.wait(.3); assert not a('window')['visible']; assert a('window', what='back')['visible'] or a('window')['visible']; same(a.ui['page'], 'goals')
P = [('Today', 'today', '1'), ('Calendar', 'calendar', '2'), ('Meals', 'meals', '3'), ('Work', 'work', '4'), ('Study', 'study', '5'), ('Money', 'money', '6'), ('Library', 'library', '7'), ('Wellbeing', 'wellbeing', '8'), ('Goals', 'goals', '9'), ('Journal', 'journal', '0'), ('Notes', 'notes', ''), ('Settings…', 'settings', ',')]
def menus():
    m = {x['label']: x for x in flat(a('menus')['menus'])}
    for l, id, k in P: assert l in m, l; same(m[l]['key'], k, l)
    for l in ('Quick add…', 'Copy', 'Paste', 'Undo', 'Select All', 'Minimize', 'Close Window' if 'Close Window' in m else 'Close', 'Zoom In', 'Actual Size'): assert l in m, (l, sorted(m))
def keys():
    for l, id, k in P:
        if k: a.key(k, 'cmd'); a.until(lambda: a.ui['page'] == id, id, 2)
bad = steps('mac', ('a reminder comes ten minutes before, once', remind), ('closing the window hides it, and the Dock brings it back as it was', hide), ('every menu item is there', menus), ('every keyboard shortcut for pages works', keys)); raise SystemExit(bad)
