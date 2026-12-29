"""The bar on Today that takes anything, and GitHub over SSH. Claude, ssh, git and GitHub are all pretend."""
import http.server, os, threading
from app import *
CLAUDE = ROOT + '/tests/claude_pretend.py'; a = App(sample=True, env={'DINLIPI_ASK': CLAUDE}); BAR = 'Tell your planner anything'
def say(t): a('wheel', dy=-20000); a.wait(.2); a.fill(BAR, t, enter=True)
def meal(): say('I will be cooking khichuri for lunch today'); a.until(lambda: 'Khichuri' in a.S['meals'].get(D, {}).get('lunch', {}).get('name', ''), 'lunch'); a.get('Meal, Today, lunch', None); same(a.value(BAR), ''); a.shot('bar')
def study(): say('studying statistics 6 to 8'); a.until(lambda: one(a.S['events'], title='Study statistics'), 'the event'); e = one(a.S['events'], title='Study statistics'); same((e['start'], e['end'], e['area']), (1080, 1200, 'study'))
def undo(): a.click('Undo', i=-1); a.until(lambda: not one(a.S['events'], title='Study statistics'), 'gone')
def change():
    a.update(lambda p: (p['tasks'].append({'id': 'bt', 'title': 'Bar thing', 'priority': 1, 'done': False, 'createdAt': D, 'order': 1, 'due': D, 'focus': D}), p['events'].append({'id': 'bc', 'title': 'Bar call', 'date': D, 'start': 900, 'end': 930, 'area': 'work', 'repeat': 'none', 'note': ''})))
    say('move bar thing to friday'); a.until(lambda: one(a.S['tasks'], id='bt')['focus'] == '2027-02-12', 'the move'); same(one(a.S['tasks'], id='bt')['due'], '2027-02-12'); say('cancel the bar call'); a.until(lambda: not one(a.S['events'], id='bc'), 'the call to go'); a.get('Taken off', None)
def many():
    # Four things that need more time than there is before midnight. All of them go after ten, one after another, and it says where.
    def f(p):
        b = []
        for i, m in enumerate((85, 60, 30, 75)): p['tasks'].append({'id': f'j{i}', 'title': f'Late job {i}', 'priority': 1, 'done': False, 'createdAt': D, 'order': i, 'due': D, 'focus': D, 'mins': m}); b.append({'id': f'jb{i}', 'what': 'task', 'title': '', 'start': 840 + i * 90, 'mins': m, 'ref': f'j{i}', **({'pinned': True} if i % 2 else {})})
        p['plans'] = {D: {'wake': 480, 'bed': 1440, 'note': 'Late job 0 comes first.', 'claude': True, 'madeAt': 1, 'blocks': b}}
    a.update(f); a.wait(1); at = lambda: {b['ref']: (b['start'], b['start'] + b['mins']) for b in a.S['plans'][D]['blocks'] if (b.get('ref') or '').startswith('j')}; was = at(); say('move all work after 10 pm')
    a.until(lambda: at()['j0'][0] >= 1320, 'the move'); l = sorted(at().values()); same([x[0] for x in l], [1320, 1405, 1465, 1495]); assert all(x[1] <= y[0] for x, y in zip(l, l[1:])), l; same(a.S['plans'][D]['bed'], 1570)
    a.get('Moved to today, 12:55 am to 2:10 am', None); a.get(re.compile('That runs until 2:10 am'), None); a.shot('bar-many'); a.gone('Late job 0 comes first.', None); a.click('Undo', i=-1); a.until(lambda: at() == was, 'undone')
def dots():
    # The three dots are there without hovering, and the menu stays when the pointer moves on to it.
    a('move', x=2, y=2); a.show(re.compile('^Late job 0, '), 'Group', 'Your day'); a('move', x=2, y=2); a.wait(.3); a.click('More for Late job 0', within='Your day'); e = a.get('15 minutes longer', 'Button'); a('move', x=e['x'] + 20, y=e['y'] + 10); a.wait(.6); a.shot('dots'); a.click('15 minutes longer'); a.until(lambda: one(a.S['tasks'], id='j0')['mins'] == 100, 'longer')
def ask(): n = len(a.S['tasks']); say('Which evening is free?'); a.get('Thursday evening is free after 6 pm.', None); same(len(a.S['tasks']), n); a.shot('bar-answer'); a.click('Clear what was said'); a.gone('Thursday evening is free after 6 pm.', None)
def money(): n = len(a.S['txns']); say('momos 120 upi'); a.until(lambda: len(a.S['txns']) == n + 1, 'the payment')
def plain(): b = App(sample=True, env={'DINLIPI_ASK': '/nowhere'}); b.fill(BAR, 'cooking khichuri for lunch today', enter=True); b.until(lambda: 'Khichuri' in b.S['meals'].get(D, {}).get('lunch', {}).get('name', ''), 'lunch without Claude'); b.get(re.compile('Check it’s right'), None); b.stop()
def ssh():
    d = new_dir(); f = d + '/ssh'; open(f, 'w').write('#!/bin/sh\nfor h; do :; done\ncase "$h" in *home) n=maya-home;; *) n=maya;; esac\necho "Hi $n! You\'ve successfully authenticated, but GitHub does not provide shell access." >&2; exit 1\n'); os.chmod(f, 0o755)
    class H(http.server.BaseHTTPRequestHandler):
        def log_message(s, *x): pass
        def do_GET(s): b = (json.dumps([{'full_name': 'maya-home/garden', 'name': 'garden', 'html_url': 'https://github.com/maya-home/garden', 'pushed_at': '2027-02-01T00:00:00Z'}]) if '/repos' in s.path else '<td data-date="2027-02-09" id="c-1"></td><tool-tip for="c-1">4 contributions on</tool-tip>').encode(); s.send_response(200); s.end_headers(); s.wfile.write(b)
    w = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H); threading.Thread(target=w.serve_forever, daemon=True).start()
    b = App(env={'DINLIPI_SSH': f, 'DINLIPI_SSHGIT': '/usr/bin/true', 'DINLIPI_SSHWEB': f'http://127.0.0.1:{w.server_port}', 'DINLIPI_SSHCONFIG': 'Host github-home\n  HostName github.com'}); b.update(lambda p: (p['profile'].update(onboarded=True), p['settings']['links'].update(work={'login': 'maya', 'how': 'ssh', 'host': 'github.com'})))
    b.open('settings'); e = b.show('GitHub, for your own projects', 'StaticText'); c = [x for x in b.find('Connect', 'Button') if abs(x['y'] + x['h'] / 2 - e['y'] - e['h'] / 2) < 34][-1]; b('click', x=c['x'] + c['w'] / 2, y=c['y'] + c['h'] / 2); b.wait(1); assert 'maya-home' in b.get('Which account?', 'Button')['value'], 'the one that is not taken'; b.shot('ssh')
    b.click('Connect', 'Button', i=-1); b.until(lambda: b.S['settings']['links'].get('mine'), 'connected'); same(b.S['settings']['links']['mine'], {'login': 'maya-home', 'how': 'ssh', 'host': 'github-home'}); b.closed(); b.get(re.compile('with your SSH key'), None); b.wait(1); b.shot('ssh-on'); b.stop()
bad = steps('bar', ('a meal', meal), ('studying', study), ('undo', undo), ('changing what is there', change), ('several moved at once', many), ('the three dots', dots), ('a question', ask), ('money stays here', money), ('without Claude', plain), ('GitHub over SSH', ssh))
print(a.stop()[-500:]); raise SystemExit(bad)
