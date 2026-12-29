"""Uses the Swift app the way a person does: finds things by the name a screen reader says, then clicks and types.
Every app here runs on its own made-up planner in its own folder, and never touches the real one."""
import json, os, re, subprocess, tempfile, threading, time, traceback
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN = os.environ.get('DINLIPI_SWIFT') or ROOT + '/.build/debug/Dinlipi'
NOW, D = '2027-02-10T10:20:00', '2027-02-10'
new_dir = lambda: tempfile.mkdtemp(prefix='dinlipi-swift-')
HERE = threading.local()  # the app each thread is using, as some tests run several at once
WIDEST = 1440  # tests stay on the laptop's own screen, so a wider window is shown zoomed out to fit

class App:
    def __init__(s, dir=None, now=NOW, env={}, sample=False, page=None, tab=None, size=(1440, 900), name='Riya'):
        s.dir = dir or new_dir(); s.high, s.wide = size[1], size[0]; s.err = open(s.dir + '/err.txt', 'a'); s.n = 0
        fonts = {} if '.app/' in BIN else {'DINLIPI_FONTS': ROOT + '/Fonts'}
        s.p = subprocess.Popen([BIN, '--dinlipi-test'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=s.err, text=True, env={**os.environ, 'DINLIPI_DATA': s.dir, **fonts, 'TZ': 'Asia/Kolkata', **env})
        HERE.app = s; s.k = 1; s.p.stdout.readline(); s('clock', now=now)
        for _ in range(4):
            if size[0] * s.k <= WIDEST + 10: break
            s('menu', what='zoom-'); s.k /= 1.2 ** .5
        s('size', w=size[0], h=size[1])
        if sample: s('sample', name=name)
        if page or tab: s.open(page, tab)
        s.wait(.4); s.filled()
    def filled(s):
        """Waits for the cards on Today, which come in one by one."""
        t = time.time()
        while not s('state').get('filled', True) and time.time() - t < 4: time.sleep(.05)
    def __call__(s, op, **k):
        if s.k != 1: k = {a: v * s.k if a in ('x', 'y', 'x2', 'y2', 'w', 'h', 'dy') else [[n * s.k for n in b] for b in v] if a == 'in' else v for a, v in k.items()}
        s.n += 1; s.p.stdin.write(json.dumps({'id': s.n, 'op': op, **k}) + '\n'); s.p.stdin.flush(); l = s.p.stdout.readline()
        if not l: raise SystemExit('the app stopped: ' + open(s.dir + '/err.txt').read()[-1500:])
        return json.loads(l)
    wait = staticmethod(time.sleep)
    def stop(s): s.p.stdin.close(); s.p.wait(10); return open(s.dir + '/err.txt').read()
    # What's on the page
    def look(s):
        s.seen = s('look')['seen']
        if s.k != 1: [e.update({f: e[f] / s.k for f in 'xywh'}) for e in s.seen]
        return s.seen
    def find(s, label, role=None, box=None, value=None, l=None):
        l = l or s.look(); hit = lambda t: label is None or (label.search(t) is not None if isinstance(label, re.Pattern) else t == label)
        def inside(e):
            while e['box'] >= 0:
                if e['box'] == box['i']: return True
                e = l[e['box']]
            return False
        for i, e in enumerate(l): e['i'] = i
        return [e for e in l if e['w'] > 0 and (hit(e['label']) or (e['role'] in ('AXStaticText', 'AXTextField', 'AXTextArea') and e['value'] and hit(e['value']))) and (not role or role in e['role']) and (not box or inside(e))]
    def group(s, label, l=None, last=True):
        """The card, sheet or list with this name, to look inside of."""
        g = s.find(label, 'Group', l=l); return g[-1 if last else 0] if g else None
    def get(s, label, role=None, within=None, i=0, wait=3):
        t = time.time()
        while True:
            l = s.look(); box = s.group(within, l) if within else None
            if not within or box:
                e = s.find(label, role, box, l=l)
                if len(e) > (i if i >= 0 else -i - 1): return e[i]
            if time.time() - t > wait: raise AssertionError(f'nothing called {getattr(label, "pattern", label)}' + (f' in {within}' if within else '') + ('' if not within or box else ' (nor that part of the page)'))
            time.sleep(.05)
    def has(s, label, role=None, within=None, wait=0):
        try: s.get(label, role, within, wait=wait); return True
        except AssertionError: return False
    def gone(s, label, role=None, within=None, wait=5): s.until(lambda: not s.has(label, role, within), f'{getattr(label, "pattern", label)} to go', wait)
    def hidden(s, e, y):
        """Scrolled out of sight, behind the edge of the list or sheet it's in."""
        while e['box'] >= 0:
            e = s.seen[e['box']]
            if e['role'] == 'AXScrollArea' and e['h'] > 60: return not e['y'] + 6 < y < e['y'] + e['h'] - 6
        return False
    def reveal(s, e):
        """Scrolls it into the middle of the list, sheet or page it's in."""
        b, o = e, []
        while b['box'] >= 0:
            b = s.seen[b['box']]
            if b['role'] == 'AXScrollArea': o.append([b['x'], b['y'], b['w'], b['h']])
        # Already in view in its own small list? Then it's the page around that list that has to move.
        m = e['y'] + e['h'] / 2
        while len(o) > 1 and o[0][1] + 6 < m < o[0][1] + o[0][3] - 6: o.pop(0)
        s('reveal', x=e['x'], y=e['y'], w=e['w'], h=e['h'], **{'in': o})
    def show(s, label, role=None, within=None, i=0, wait=3):
        e = s.get(label, role, within, i, wait); y = e['y'] + e['h'] / 2
        said = label != 'Undo' and s.state()['toasts'] and abs(e['x'] + e['w'] / 2 - s.wide / 2 - 30) < 370
        if y < 70 or y > s.high - (220 if said else 120) or s.hidden(e, y):
            s.reveal(e); time.sleep(.12); e = s.get(label, role, within, i, wait)
            if said and e['y'] + e['h'] / 2 > s.high - 220: s.until(lambda: not s.state()['toasts'], 'the message in the way to go', 12); s.wait(.3)
        return e
    # Doing things
    def at(s, e, fx=.5, fy=.5): return e['x'] + e['w'] * fx, e['y'] + e['h'] * fy
    def click(s, label, role=None, within=None, i=0, wait=3, fx=.5, fy=.5, n=1, pause=.3):
        e = s.show(label, role, within, i, wait); a = time.time()
        while time.time() - a < 1:  # let it stop moving first
            time.sleep(.05); b = s.get(label, role, within, i, wait)
            if abs(b['x'] - e['x']) + abs(b['y'] - e['y']) < .5: break
            e = b
        if b['off']: raise AssertionError(f'{label} is greyed out')
        x, y = s.at(b, fx, fy); s('click', x=x, y=y, n=n); time.sleep(pause); return b
    def hover(s, e): x, y = s.at(e); s('move', x=x, y=y); time.sleep(.25)
    def over(s, find, shows):
        """Rests the pointer on something until what it brings up is there."""
        t = time.time()
        while not s.has(shows):
            if time.time() - t > 4: raise AssertionError(f'{getattr(shows, "pattern", shows)} never came up')
            s.hover(find())
    def drag(s, a, b): s('drag', x=a[0], y=a[1], x2=b[0], y2=b[1]); time.sleep(.45)
    def type(s, t): s('type', text=t); time.sleep(.12)
    def key(s, k, mods=''): s('key', key=k, mods=mods); time.sleep(.2)
    def fill(s, label, text, within=None, i=0, enter=False):
        s.click(label, 'Text', within, i, pause=.12); 
        if s.value(label, within, i): s.key('a', 'cmd'); s.key('Backspace')
        s.type(text)
        if enter: s.key('Enter')
    def value(s, label, within=None, i=0): return s.get(label, 'Text', within, i)['value']
    def pick(s, label, choice, within=None, i=0):
        """Chooses from a drop-down."""
        d = s.click(label, 'Button', within, i); o = [e for e in s.find(choice, 'Button') if e['x'] > d['x'] - 30 and e['x'] < d['x'] + d['w'] and not (abs(e['x'] - d['x']) < 1 and abs(e['y'] - d['y']) < 1)]
        assert o, f'{getattr(choice, "pattern", choice)} isn’t offered: ' + ', '.join(e['label'] for e in s.look()[-25:] if e['role'] == 'AXButton')
        e = min(o, key=lambda e: abs(e['y'] - d['y'])); s('click', x=e['x'] + e['w'] / 2, y=e['y'] + e['h'] / 2); s.wait(.3)
    # The planner itself
    def state(s): return s('state')
    @property
    def S(s): return s.state()['planner']
    @property
    def ui(s): return s.state()['ui']
    @property
    def toasts(s): return [x[0] for x in s.state()['toasts']]
    @property
    def copied(s): return s.state()['copied']
    @property
    def opened(s): return s.state()['opened']
    def settle(s): s.update(lambda p: p['profile'].update(onboarded=True, name='Maya')); s.wait(.3)
    def tab(s, n): s.click(n, i=0); s.wait(.25)
    def said(s, t, wait=5): s.until(lambda: any(t in ' '.join(x) for x in s.state()['toasts']), f'the message “{t}”', wait)
    def update(s, f): p = s.S; f(p); assert not s('plan', planner=p).get('bad'), 'that planner couldn’t be read'; s.wait(.25); s.filled()
    def open(s, page, tab=None): s('ui', **({'page': page} if page else {}), tab=tab if tab and tab != 'recipes' else 'board', meals='recipes' if tab == 'recipes' else 'week'); s.wait(.45); s.filled()
    def until(s, f, msg, wait=5):
        t = time.time()
        while True:
            r = f()
            if r: return r
            if time.time() - t > wait: raise AssertionError('waited for ' + msg)
            time.sleep(.05)
    def closed(s): s.until(lambda: not s.ui['sheet'], 'the sheet to close'); s.wait(.15)
    def shot(s, name):
        d = os.environ.get('SHOTS')
        if d: s.wait(.4); s('shot', path=f'{d}/{name}.png')
    def away(s):
        """Clicks an empty bit of the page, so whatever was being typed is finished with."""
        s('click', x=1429, y=450); s.wait(.25)
    def quick(s, text, option=None):
        s.key('n', 'cmd'); s.wait(.25); s.type(text)
        if option: s.get(option)
        s.wait(.1); s.key('Enter'); s.closed()

def habits_on(p): p['settings']['today'] = ['habits'] + [t for t in p['settings']['today'] if t != 'habits']
def planned(p, day=D):
    """A day with a bit of everything in its plan."""
    t = [t for t in p['tasks'] if not t['done']]; g = next(g for g in p['goals'] if not g.get('doneAt') and [s for s in g['steps'] if not s['done']]); st = next(s for s in g['steps'] if not s['done']); b = lambda i, what, start, mins, ref=None, title='', **k: {'id': f'p{i}', 'what': what, 'title': title, 'start': start, 'mins': mins, 'ref': ref, **k}
    p['plans'] = {day: {'wake': 450, 'bed': 1425, 'note': 'A steady day. Get the big one done before lunch.', 'claude': True, 'madeAt': 1, 'blocks': [b(1, 'meal', 500, 20, 'breakfast'), b(2, 'task', 640, 60, t[0]['id'], why='The most important thing today'), b(3, 'rest', 700, 10, title='Break'), b(4, 'task', 710, 45, t[1]['id'], pinned=True), b(5, 'meal', 765, 45, 'lunch'), b(6, 'out', 990, 60, title='Market'), b(7, 'cook', 1140, 40, 'dinner', 'Cook dinner'), b(8, 'goal', 1180, 30, g['id'] + '|' + st['id']), b(9, 'read', 1380, 30, title='Read')]}}
def same(a, b, why=''): assert a == b, f'{why + ": " if why else ""}got {a!r}, wanted {b!r}'
def one(l, **k): return next((x for x in l if all(x.get(a) == b for a, b in k.items())), None)
def tidy(n):
    """After a failed step, closes whatever it left open so the next one starts clean."""
    a = HERE.app
    try:
        if os.environ.get('FAILS'): a('shot', path=f'{os.environ["FAILS"]}/{n[:60]}.png')
        for _ in range(4):
            if not a.ui['sheet']: break
            a.key('Escape'); a.wait(.3)
    except (SystemExit, OSError, ValueError): pass
def steps(name, *list):
    """Runs named steps, reporting every one that fails rather than stopping at the first."""
    only, bad = os.environ.get('ONLY'), 0
    for n, f in list:
        if only and only not in n: continue
        t = time.time()
        try: f(); print(f'ok   {name}: {n} ({round((time.time() - t) * 1000)}ms)', flush=True)
        except (AssertionError, KeyError, TypeError, IndexError, StopIteration, ValueError) as e:
            bad += 1; w = traceback.extract_tb(e.__traceback__); w = next((x for x in reversed(w) if 'app.py' not in x.filename), w[-1]); print(f'FAIL {name}: {n}\n     {type(e).__name__ if not isinstance(e, AssertionError) else ""} {e}\n     line {w.lineno}: {w.line[:200]}', flush=True); tidy(f'{name}-{n}'.replace(' ', '-').replace(',', '').replace('/', ''))
            if os.environ.get('STOP'): break
    return bad
