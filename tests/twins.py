"""Swift 6.4 has a fault: when one line declares two values (let a = …, b = …) outside a function and both hold a closure, even a hidden one from ||, && or ??, the second gets the first one's.
This finds every such line, so they can be written as two: python3 mac/tests/twins.py"""
import glob, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); HOLDS = re.compile(r'[(=](closure_expr|abstract_closure|tap_expr)|name="(\|\||&&|\?\?|assert|precondition)"'); TYPES = {'struct_decl', 'enum_decl', 'class_decl', 'extension_decl', 'actor_decl', 'protocol_decl'}
def look(f):
    d = subprocess.run(['xcrun', 'swiftc', '-frontend', '-dump-parse', f], capture_output=True, text=True); lines = (d.stdout + d.stderr).split('\n'); out, up = [], []
    for i, l in enumerate(lines):
        m = re.match(r'( *)\((\w+)', l)
        if not m: continue
        n, kind = len(m[1]), m[2]
        while up and up[-1][0] >= n: up.pop()
        near = next((k for _, k in reversed(up) if k in TYPES or k in ('brace_stmt', 'source_file')), 'source_file'); top = len(up) >= 2 and up[-1][1] == 'brace_stmt' and up[-2][1] == 'top_level_code_decl'
        if kind == 'pattern_binding_decl' and (near != 'brace_stmt' or top):
            entries = []
            for x in lines[i + 1:]:
                k = len(x) - len(x.lstrip())
                if x.strip() and k <= n: break
                if re.match(r' *\(pattern_entry', x) and k == n + 2: entries.append(['?', False])
                elif entries:
                    if entries[-1][0] == '?' and (p := re.search(r'\(pattern_named .*?"(\w+)"', x)): entries[-1][0] = p[1]
                    if HOLDS.search(x): entries[-1][1] = True
            if sum(e[1] for e in entries) > 1: out.append((os.path.relpath(f, ROOT), int(re.search(r':(\d+):\d+ - ', l)[1]), re.search(r':(\d+:\d+) - line:(\d+:\d+)', l).groups(), [e[0] for e in entries if e[1]]))
        up.append((n, kind))
    return out
if __name__ == '__main__':
    files = sys.argv[1:] or sorted(glob.glob(ROOT + '/Sources/**/*.swift', recursive=True))
    with ThreadPoolExecutor(6) as x: found = [t for l in x.map(look, files) for t in l]
    for f, n, at, names in found: print(f'{f}:{at[0]}-{at[1]}: {", ".join(names)}')
    print(f'{len(found)} to split' if found else 'None'); sys.exit(bool(found))
