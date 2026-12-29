# Commits straight from git on this Mac, before GitHub has seen them.
import re, subprocess
from datetime import datetime, timedelta, timezone
from app import *
from world import World
W = World(); W.world['gh']['work']['acme/lantern-web'] = {'prs': [], 'commits': []}; W.save(); home, spare = new_dir(), new_dir(); R = re.compile; n = [0]
def repo(dir, remote=None):
    os.makedirs(dir)
    def git(*x): n[0] += 1; at = (datetime(2027, 2, 9, 9, tzinfo=timezone.utc) + timedelta(minutes=n[0])).strftime('%Y-%m-%dT%H:%M:%SZ'); return subprocess.run(['git', '-C', dir, '-c', 'commit.gpgsign=false', *x], capture_output=True, text=True, check=True, env={**os.environ, 'GIT_AUTHOR_DATE': at, 'GIT_COMMITTER_DATE': at}).stdout.strip()
    git('init', '-b', 'main'); git('config', 'user.name', 'Maya'); git('config', 'user.email', 'maya@acme.test')
    if remote: git('remote', 'add', 'origin', remote)
    def commit(m): n[0] += 1; open(f'{dir}/f{n[0]}', 'w').write(m); git('add', '.'); git('commit', '-m', m); return git('rev-parse', 'HEAD')
    first = commit('First')
    if remote: git('update-ref', 'refs/remotes/origin/main', first)
    return git, commit
git, commit = repo(home + '/code/lantern-web', 'git@github.com:Acme/Lantern-Web.git'); repo(home + '/code/zine'); repo(spare + '/secret-garden')
git('switch', '-c', 'spike'); commit('Try the new footer'); commit('Tidy the new footer'); git('-c', 'user.email=dev@acme.test', 'commit', '--allow-empty', '-m', 'Something Dev did'); git('switch', 'main')
E = {**W.env, 'DINLIPI_HOME': home, 'DINLIPI_PICK': spare}; a = App(env=E); a.settle(); LOOSE, TASK = 'Not under a task yet', 'Edit task'
def seed(d):
    d['settings']['links']['work'] = {'login': 'maya-work', 'how': 'gh'}; d['projects'].append({'id': 'lan', 'name': 'Lantern', 'hue': 30, 'repos': ['acme/lantern-web']}); d['tasks'] += [{'id': i, 'title': t, 'priority': 2, 'done': False, 'note': '', 'createdAt': '2027-02-08', 'order': k, 'projectId': 'lan'} for k, (i, t) in enumerate((('aaaa1-0', 'Login keeps looping'), ('bbbb2-0', 'Cart shows the wrong total')))]
a.update(seed); me = lambda: one(a.S['tasks'], id='aaaa1-0'); code = lambda: me().get('code') or [{}]; log = lambda: [[l['title'], bool(l.get('url'))] for c in me().get('code') or [] for l in c.get('log') or []]
def task(): a.click('Login keeps looping', 'Button')
def shut(): a.click('Cancel', 'Button', TASK); a.closed()
def sync(): a.open('work', 'code'); a.click('Sync', 'Button'); a.show(R('^Task for spike'), 'Button', LOOSE, wait=8); a.get('lantern-web, 2 commits, not on GitHub yet, yesterday'); assert not a.has('spike', 'Button'); a.shot('local-code')
def turns_up(): git('switch', '-c', 'dl-aaaa1-login'); commit('Stop the login loop\n\nSafari dropped the cookie.'); a.until(lambda: len(code()[0].get('log') or []) == 1 and me()['status'] == 'doing', 'there without pressing anything', 9); a.said('1 thing from this Mac filed under your tasks'); commit('wip'); a.until(lambda: len(code()[0].get('log') or []) == 2, 'and the next', 9)
def says(): a.tab('Board'); a.get(R('2 commits for this task')); task(); a.show('Code, 2 commits', None, TASK); a.show(R('Safari dropped the cookie'), None, TASK); same(len(a.find(R('^not pushed'), None, a.group(TASK))), 2); a.shot('local-task'); shut()
def amend(): git('commit', '--amend', '-m', 'Test the login on Safari'); a.until(lambda: log() and log()[0][0] == 'Test the login on Safari', 'renamed', 9); same(log(), [['Test the login on Safari', False], ['Stop the login loop', False]])
def pushed(): git('update-ref', '--create-reflog', '-m', 'update by push', 'refs/remotes/origin/dl-aaaa1-login', 'HEAD'); a.until(lambda: all(x[1] for x in log()) and code()[0]['url'].endswith('/tree/dl-aaaa1-login'), 'linked', 9); task(); a.show('Stop the login loop', 'Button', TASK); assert not a.has(R('^not pushed'), None, TASK); shut()
def pull():
    l = [dict(zip(('sha', 'title'), x.split('|')), at='2027-02-09T10:00:00Z') for x in git('log', '--format=%H|%s', 'main..HEAD').split('\n')]; W.world['gh']['work']['acme/lantern-web']['prs'] = [{'n': 60, 'title': 'Login fixes', 'branch': 'dl-aaaa1-login', 'at': '2027-02-10T09:00:00Z', 'commits': l}]; W.save(); commit('Answer the review'); a.click('Sync', 'Button'); a.until(lambda: len(code()) == 1 and code()[0].get('n') == 60 and len(code()[0]['log']) == 3, 'three on it', 9); same(sorted(x[1] for x in log()), [False, True, True]); task(); a.show(R('1 not pushed yet'), None, TASK); a.shot('local-pr'); shut()
def settings(): a.open('settings'); a.show(R('Your commits in 1 repo, pushed or not')); a.shot('local-settings'); a.click('Add a folder'); a.said('Found 1 more repo there'); same(len(a.S['settings']['links']['folders']), 1)
def zine(): a.open('work', 'code'); a.click('Match repos'); a.pick('Add a repo to Lantern', 'zine'); a.click('Save', 'Button', 'Which repos go with which project'); a.closed(); a.show(R('^Task for First'), 'Button', LOOSE, wait=8); a.get(R('^zine, not on GitHub yet')); assert not a.has(R('Couldn’t read')); a.click(R('^Task for First'), 'Button', LOOSE); a.get('Make a new task', 'Button'); a.key('Escape')
def after():
    global a
    was = log(); a.wait(.6); d = a.dir; a.stop(); commit('Made while it was closed'); a = App(d, env=E); a.until(lambda: len(log()) == 4, 'caught up', 9); same([x for x in log() if x[0] != 'Made while it was closed'], was)
bad = steps('local', ('Sync brings in commits that were never pushed, and only hers', sync), ('a commit made while Dinlipi is open turns up by itself, under its task', turns_up), ('the task says how many, what they say, and that they aren’t pushed', says), ('amending changes the message instead of adding another', amend), ('once pushed, they link to GitHub', pushed), ('a pull request keeps newer commits that only this Mac has', pull), ('Settings says what it reads, and can look in more places', settings), ('a repo that isn’t on GitHub at all can be matched too', zine), ('it’s all there after closing', after)); a.stop(); W.stop(); raise SystemExit(bad)
