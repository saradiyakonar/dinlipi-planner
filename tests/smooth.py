"""How smooth it is: scrolls every page and hops between them, timing each frame. Not a pass or fail test. `python3 tests/smooth.py [pages…]`"""
import sys
from app import *
a = App(sample=True, env={'DINLIPI_SMOOTH': '1'}); P = sys.argv[1:] or ['today', 'calendar', 'meals', 'home', 'work', 'study', 'money', 'library', 'wellbeing', 'goals', 'journal', 'notes', 'settings']; W = [tuple(map(int, x.split('x'))) for x in [os.environ.get('SIZE', '1440x900')]][0]; a('size', w=W[0], h=W[1])
def line(n, r): print(f"{n:<16} mid {r['mid']:5.1f}  p95 {r['p95']:5.1f}  worst {r['worst']:6.1f} ms  over 16ms {r['over16']:3}  dropped {r['dropped']:3}/{r['frames']:<4} main {r['main']:3.0f}%  cpu {r['cpu']:3.0f}%" + (f"  tall {r['tall']:.0f}" if 'tall' in r else ''), flush=True)
a.wait(1); print(a('front') if os.environ.get('FRONT') else 'behind other windows'); a.wait(.5); print(a('front') if os.environ.get('FRONT') else ''); print('one frame:', a('hop', page='today')['frame'], 'ms'); [a('hop', page=p) for p in P]
for p in P:
    r = []
    for _ in range(int(os.environ.get('ROUNDS', 4))): a('hop', page='notes' if p != 'notes' else 'journal'); r.append(a('hop', page=p))
    b = sorted(x['worst'] for x in r); print(f"open {p:<11} longest freeze: " + ' '.join(f'{x:4.0f}' for x in b) + f" ms   missed frames {sum(x['dropped'] for x in r) / len(r):.0f}   main {sum(x['main'] for x in r) / len(r) * 7:.0f} ms", flush=True)
if os.environ.get('OPEN'): a.stop(); raise SystemExit
for p in P: a('hop', page=p); a.wait(.3); line('scroll ' + p, a('glide', by=24, secs=2.5))
a.stop()
