"""Pretend photo collections and a pretend book catalogue on this Mac, so the tests never touch the internet."""
import json, re, struct, threading, zlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse
def png(w, h, seed=1, flat=False):
    """Shades from left to right and top to bottom, so moving one shows."""
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w): raw += bytes((int(90 + 160 * x / w), int(60 + 150 * y / h), seed * 47 % 200)) if not flat else bytes((seed * 53 % 200 + (x * 7 + y * 3) % 40, seed * 91 % 200 + (y >> 3) % 40, seed * 29 % 200 + (x * y) % 30))
    chunk = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(bytes(raw))) + chunk(b'IEND', b'')
class Shop:
    """`answer(path, query, at)` gives back (kind, body), or None for not found. Turn `up` off and it stops answering at all."""
    def __init__(s, answer):
        s.up, s.asked, me, made = True, [], s, {}
        class H(BaseHTTPRequestHandler):
            def log_message(q, *a): pass
            def do_GET(q):
                u = urlparse(q.path); me.asked.append(q.path)
                if not me.up: q.connection.close(); return
                r = made.get(q.path) or answer(u.path, {k: v[0] for k, v in parse_qs(u.query).items()}, me.at)
                if not r: q.send_response(404); q.end_headers(); return
                if r[0].startswith('image'): made[q.path] = r
                b = r[1] if isinstance(r[1], bytes) else json.dumps(r[1]).encode() if not isinstance(r[1], str) else r[1].encode()
                q.send_response(200); q.send_header('content-type', r[0]); q.send_header('content-length', str(len(b))); q.end_headers()
                try: q.wfile.write(b)
                except OSError: pass
        s.srv = ThreadingHTTPServer(('127.0.0.1', 0), H); s.srv.daemon_threads = True; s.srv.handle_error = lambda *a: None; s.at = f'http://127.0.0.1:{s.srv.server_port}'; threading.Thread(target=s.srv.serve_forever, daemon=True).start()
def photos(path, q, at):
    text, j = json.dumps(q), 'application/json'
    if path == '/meals': return j, {'meals': [{'idMeal': '7', 'strMeal': 'Banana Bread', 'strMealThumb': at + '/pic/1'}] if 'banana' in text else None}
    if path == '/open': return j, {'results': [{'title': f'banana bread {n}', 'url': f'{at}/pic/{n}', 'thumbnail': f'{at}/pic/{404 if n == 4 else n}', 'creator': 'Ria', 'license': 'by', 'width': 700 if n == 3 else 1200, 'height': 800, 'source': 'flickr', 'foreign_landing_url': f'https://photos.example/{n}'} for n in (2, 3, 4)] if 'banana' in text else []}
    if path == '/commons': return j, {}
    if path == '/blog': return 'text/html', f'<meta property="og:image" content="{at}/pic/9">'
    if path == '/plain': return 'text/html', '<p>hello</p>'
    m = re.search(r'pic/(\d+)', path); n = int(m[1]) if m else 404
    return None if n == 404 else ('image/png', png(700 if n == 3 else 1200, 800, n))
def work(n, title, author, cover, pages, alt=None): return {'key': f'/works/OL{n}W', 'title': title, 'author_name': [author], 'cover_i': alt or cover, 'number_of_pages_median': pages, 'editions': {'docs': [{'title': title, 'cover_i': cover, 'language': ['eng']}]}}
WORKS = [work(1, 'Normal People', 'Sally Rooney', 101, 304), work(2, 'Yellowface', 'R. F. Kuang', 202, 352, 201), work(3, 'Yellowface', 'Krystyn R. Moon', 301, 222), work(4, 'Fourth Wing', 'Rebecca Yarros', 401, 522)]
def catalogue(path, q, at):
    j = 'application/json'
    if path == '/search.json':
        t = re.sub(r'title:|author:|[()]', '', q['q'].lower()).split(); fits = lambda w: all(any(k.startswith(x[:-1]) if x.endswith('*') else k == x for k in f'{w["title"]} {w["author_name"][0]}'.lower().replace('.', '').split()) for x in t); return j, {'docs': [w for w in WORKS if fits(w)]}
    if path.endswith('editions.json'): return j, {'entries': [{'covers': [c], 'languages': [{'key': '/languages/eng'}]} for c in (101, 102, 103, 999)]}
    m = re.search(r'id/(\d+)', path); n = int(m[1]) if m else 999
    return None if n == 999 else ('image/jpeg', png(300 if n == 201 else 200, 300, n, flat=True))
