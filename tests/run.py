"""Runs each set of checks in its own app, a few at a time: python3 mac/tests/run.py [names]"""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
here = os.path.dirname(os.path.abspath(__file__)); only = sys.argv[1:]; specs = sorted(f for f in os.listdir(here) if f.startswith('test_') and (not only or any(o in f for o in only)))
LONG = {'test_buttons.py', 'test_look.py'}  # these go through every page many times, in several apps at once
def run(f):
    try: r = subprocess.run([sys.executable, os.path.join(here, f)], capture_output=True, text=True, timeout=900 if f in LONG else 170); out, code = r.stdout + r.stderr, r.returncode
    except subprocess.TimeoutExpired as e: out, code = (e.stdout or b'').decode() + f'\nFAIL {f}: took too long', 1
    print(out.strip() + '\n', flush=True); return code or 'FAIL ' in out or not re.search(r'^ok ', out, re.M)
with ThreadPoolExecutor(3) as x: bad = sum(map(bool, x.map(run, specs)))
print(f'{bad} of {len(specs)} failed' if bad else f'All {len(specs)} passed'); sys.exit(bool(bad))
