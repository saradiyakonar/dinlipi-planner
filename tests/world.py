"""A pretend GitHub, Pulsar, Mac calendar and Claude Code, all with invented people and work."""
import json, os, subprocess
class World:
    def __init__(s):
        s.p = subprocess.Popen(['node', os.path.dirname(os.path.abspath(__file__)) + '/world.mjs'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True); a = json.loads(s.p.stdout.readline()); s.dir, s.world, s.env = a['dir'], a['world'], a['env']
    def ask(s, **k): s.p.stdin.write(json.dumps(k) + '\n'); s.p.stdin.flush(); return json.loads(s.p.stdout.readline())
    def save(s): s.ask(world=s.world)
    def read(s): return json.load(open(s.dir + '/world.json'))
    def cal(s, f):
        """Changes the calendar as it is now, keeping what the app did to it."""
        s.world['cal'] = s.read()['cal']; f(s.world['cal']); s.save()
    def log(s): return open(s.dir + '/gh.log').read()
    @property
    def calls(s): return s.ask()['calls']
    def conf(s): return json.load(open(s.dir + '/claude.json'))
    def stop(s): s.p.stdin.close(); s.p.wait(5)
