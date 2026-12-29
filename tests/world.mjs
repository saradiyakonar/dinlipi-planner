// A pretend GitHub, Pulsar, Mac calendar and Claude Code, all with invented people and work. world.py runs it and sends one JSON line per request.
import readline from 'node:readline'
import http from 'node:http'
import fs from 'node:fs'
import path from 'node:path'
import os from 'node:os'
const newDir = () => fs.mkdtempSync(path.join(os.tmpdir(), 'dinlipi-swift-'))
const GH = `#!/usr/bin/env node
const fs = require('fs'), W = JSON.parse(fs.readFileSync(__dirname + '/world.json', 'utf8')).gh, { query: q, variables: v } = JSON.parse(fs.readFileSync(0, 'utf8'))
fs.appendFileSync(__dirname + '/gh.log', q + '\\n')
if (W.down) { process.stderr.write(W.down); process.exit(1) }
const say = data => { process.stdout.write(JSON.stringify({ data })); process.exit(0) }
const cal = d => ({ contributionsCollection: { contributionCalendar: { totalContributions: d.reduce((a, x) => a + x[1], 0), weeks: [{ contributionDays: d.map(([date, contributionCount]) => ({ date, contributionCount })) }] } } })
const repo = r => ({ nameWithOwner: r.repo, name: r.repo.split('/')[1], description: r.about ?? null, url: 'https://github.com/' + r.repo, isPrivate: !!r.private, isFork: !!r.fork, isArchived: !!r.old, pushedAt: r.at ?? '2027-02-08T10:00:00Z', stargazerCount: r.stars ?? 0, primaryLanguage: r.lang ? { name: r.lang, color: '#3178c6' } : null })
const commit = c => ({ oid: c.sha, messageHeadline: c.title, messageBody: c.body ?? '', committedDate: c.at, url: 'https://github.com/x/commit/' + c.sha, parents: { totalCount: 1 }, associatedPullRequests: { nodes: [] } })
if (q.startsWith('{viewer{id')) say({ viewer: { id: 'U1', login: W.login, name: 'Maya' } })
if (q.includes('repository(owner')) { const id = v.o + '/' + v.n, r = W.work[id]; if (!r) { process.stdout.write(JSON.stringify({ data: { repository: null, search: null }, errors: [{ type: 'NOT_FOUND', message: 'Could not resolve to a Repository' }] })); process.exit(1) } const by = {}; for (const c of r.commits ?? []) (by[c.branch ?? 'main'] ??= []).push(commit(c)); say({ repository: { nameWithOwner: id, defaultBranchRef: { name: 'main', target: { history: { nodes: by.main ?? [] } } }, refs: { nodes: Object.entries(by).map(([name, nodes]) => ({ name, target: { history: { nodes } } })) } }, search: { nodes: (r.prs ?? []).map(p => ({ number: p.n, title: p.title, url: 'https://github.com/' + id + '/pull/' + p.n, state: p.merged ? 'MERGED' : 'OPEN', isDraft: false, headRefName: p.branch, body: '', createdAt: p.at, updatedAt: p.at, mergedAt: p.merged ? p.at : null, commits: { totalCount: p.commits ? p.commits.length : 2, nodes: (p.commits ?? []).map(c => ({ commit: commit(c) })) } })) } }) }
if (v && v.l && !q.includes('contributions') && !q.includes('repositories')) { const u = W.people[v.l]; if (!u) { process.stdout.write(JSON.stringify({ data: { user: null }, errors: [{ type: 'NOT_FOUND', message: 'Could not resolve to a User' }] })); process.exit(1) } say({ user: { id: 'U-' + v.l, login: v.l } }) }
const who = v && v.l ? W.people[v.l] : W.me, body = q.includes('contributions') ? cal(who.days) : { repositories: { nodes: who.repos.map(repo) } }
say(v && v.l ? { user: body } : { viewer: body })
`
const CAL = `#!/usr/bin/env node
const fs = require('fs'), F = __dirname + '/world.json', all = JSON.parse(fs.readFileSync(F, 'utf8')), W = all.cal, cmd = process.argv[2], raw = fs.readFileSync(0, 'utf8'), i = raw ? JSON.parse(raw) : {}
const out = v => { process.stdout.write(JSON.stringify(v) + '\\n'); process.exit(0) }, save = () => { fs.writeFileSync(F + '.t', JSON.stringify(all)); fs.renameSync(F + '.t', F) }
if (cmd === 'status') out({ v: W.status }); if (cmd === 'allow') { W.status = W.answer ?? 'yes'; save(); out({ v: W.status }) } if (W.status !== 'yes') out({ error: 'noaccess' })
if (cmd === 'refresh') { W.events.push(...(W.news ?? [])); W.news = []; W.asked = (W.asked ?? 0) + 1; save(); setTimeout(() => out({ v: true }), 400); return }
if (cmd === 'calendars') out({ v: W.cals }); if (cmd === 'events') out({ v: W.events.filter(e => i.cals.includes(e.cal) && e.to >= i.from && e.date <= i.to) })
if (W.refuse) out({ error: 'refused' })
if (cmd === 'add') { W.events.push({ key: 'new' + W.events.length, cal: i.cal, title: i.title, date: i.date, to: i.date, start: i.start, end: i.end, note: i.note, people: 0, repeats: i.repeat !== 'none', canEdit: true }); save(); out({ v: true }) }
const k = W.events.findIndex(e => e.key === i.key && e.date === i.day && (i.at === undefined || e.start === i.at)); if (k < 0) out({ error: 'gone' }); if (W.events[k].people) out({ error: 'invite' })
if (cmd === 'remove') W.events.splice(k, 1); else Object.assign(W.events[k], { title: i.title, date: i.date, to: i.date, start: i.start, end: i.end }, i.note === undefined ? {} : { note: i.note }); save(); out({ v: true })
`
// Claude Code's own command, which keeps its servers in one file.
const CLAUDE = `#!/usr/bin/env node
const fs = require('fs'), F = __dirname + '/claude.json', o = JSON.parse(fs.readFileSync(F, 'utf8')), a = process.argv.slice(2), dash = a.indexOf('--'), head = dash < 0 ? a : a.slice(0, dash), env = {}, rest = []
if (fs.existsSync(__dirname + '/claude.broken')) { process.stderr.write('no'); process.exit(1) }
for (let i = 2; i < head.length; i++) if (head[i] === '--scope') { if (head[++i] !== 'user') process.exit(2) } else if (head[i] === '--env') { const [k, ...v] = head[++i].split('='); env[k] = v.join('=') } else rest.push(head[i])
if (a[0] !== 'mcp' || rest.length !== 1) process.exit(2)
if (a[1] === 'remove') { if (!o.mcpServers[rest[0]]) process.exit(1); delete o.mcpServers[rest[0]] } else if (a[1] === 'add') { if (o.mcpServers[rest[0]]) process.exit(1); o.mcpServers[rest[0]] = { type: 'stdio', command: a[dash + 1], args: a.slice(dash + 2), env } } else process.exit(2)
fs.writeFileSync(F, JSON.stringify(o))
`
const days = (n, seed) => Array.from({ length: n }, (_, i) => [new Date(Date.UTC(2027, 1, 10 - n + 1 + i)).toISOString().slice(0, 10), (i * seed) % 7 > 3 ? (i * seed) % 9 : 0])
const base = () => ({
  gh: { login: 'maya-work', me: { days: days(365, 5), repos: [{ repo: 'acme/lantern-web', about: 'The shop', lang: 'TypeScript' }, { repo: 'acme/harbour-api', lang: 'Python' }, { repo: 'acme/old-thing', at: '2026-02-01T10:00:00Z' }] }, people: { 'maya-home': { days: days(365, 3), repos: [{ repo: 'maya-home/plant-diary', about: 'Which plant needs water today, and which one is only pretending', lang: 'TypeScript', stars: 4 }, { repo: 'maya-home/tiny-zines', lang: 'Astro', at: '2027-01-20T10:00:00Z' }, { repo: 'maya-home/some-fork', fork: true }] } },
    work: { 'acme/lantern-web': { prs: [{ n: 41, title: 'Stop the login loop', branch: 'lan-t1-login', at: '2027-02-09T10:00:00Z' }, { n: 38, title: 'Tidy the footer', branch: 'footer', at: '2027-02-05T10:00:00Z', merged: true }], commits: [{ sha: 'aaa1', title: 'Bump the node version', at: '2027-02-08T10:00:00Z' }] }, 'acme/harbour-api': { commits: [{ sha: 'bbb1', title: 'Start on exports', branch: 'exports-csv', at: '2027-02-09T09:00:00Z' }, { sha: 'bbb2', title: 'More of it', branch: 'exports-csv', at: '2027-02-09T11:00:00Z' }] }, 'maya-home/plant-diary': { commits: [{ sha: 'ccc1', title: 'Remember the fern', at: '2027-02-07T10:00:00Z' }] } } },
  pulsar: { people: [{ id: 'me', name: 'Maya Sen', email: 'maya@acme.test' }, { id: 'dev', name: 'Dev Roy', email: 'dev@acme.test' }], projects: [{ key: 'LAN', name: 'Lantern' }, { key: 'HAR', name: 'Harbour' }],
    tasks: [{ id: '1', ref: 'LAN-T1', title: 'Login keeps looping', status: 'todo', kind: 'bug', project_key: 'LAN', project_name: 'Lantern', assignee: { id: 'me' }, priority: 'high', due_date: '2027-02-12', meeting_id: 'm1' }, { id: '2', ref: 'HAR-T4', title: 'Exports to CSV', status: 'todo', project_key: 'HAR', project_name: 'Harbour', assignee: { id: 'me' } }, { id: '3', ref: 'HAR-T5', title: 'Write the handover', status: 'blocked', blocked_on: 'client', project_key: 'HAR', project_name: 'Harbour', assignee: { id: 'me' } }, { id: '4', ref: 'LAN-T9', title: 'Send the keys', status: 'todo', project_key: 'LAN', project_name: 'Lantern', assignee: { id: 'dev', name: 'Dev Roy' }, meeting_id: 'm1' }],
    meetings: [{ id: 'm1', project_key: 'LAN', project_name: 'Lantern', title: 'Lantern weekly', held_on: '2027-02-08', attendees: [{ name: 'Maya Sen', user_id: 'me' }, { name: 'Dev Roy', user_id: 'dev' }], summary: 'Login first, footer later.', decisions: ['Ship on Friday'], open_questions: ['Who tests it?'], url: 'https://pulsar.test/m1' }, { id: 'm2', project_key: 'HAR', project_name: 'Harbour', title: 'Harbour pricing', held_on: '2027-02-05', attendees: [{ name: 'Dev Roy', user_id: 'dev' }], summary: 'Prices.', decisions: [], open_questions: [] }] },
  cal: { status: 'ask', cals: [{ id: 'w', name: 'maya@acme.test', account: 'Google (work)', canEdit: true, sub: false }, { id: 'h', name: 'maya.sen@gmail.com', account: 'Google', canEdit: true, sub: false }, { id: 'hol', name: 'Holidays', account: 'Google', canEdit: false, sub: true }],
    events: [{ key: 'e1', cal: 'w', title: 'Stand-up', date: '2027-02-10', to: '2027-02-10', start: 660, end: 690, people: 4, repeats: true, canEdit: false, note: 'Say hello.<br>Be quick.', where: 'https://meet.google.com/abc-defg-hij' }, { key: 'e2', cal: 'h', title: 'Pottery class', date: '2027-02-10', to: '2027-02-10', start: 1140, end: 1230, people: 0, canEdit: true, note: '', where: 'Studio 9' }, { key: 'e3', cal: 'h', title: 'Trip to the hills', date: '2027-02-13', to: '2027-02-15', people: 0, canEdit: true }, { key: 'e4', cal: 'hol', title: 'A holiday', date: '2027-02-12', to: '2027-02-12', people: 0, canEdit: false }] },
})
async function pretend() {
  const dir = newDir(), world = base(), file = path.join(dir, 'world.json'), W = { dir, world, save: () => fs.writeFileSync(file, JSON.stringify(world)), read: () => JSON.parse(fs.readFileSync(file, 'utf8')), log: () => fs.readFileSync(path.join(dir, 'gh.log'), 'utf8'), calls: [] }; W.save()
  for (const [n, t] of [['gh', GH], ['cal', CAL], ['claude', CLAUDE]]) fs.writeFileSync(path.join(dir, n), t, { mode: 0o755 })
  const srv = http.createServer((q, r) => { let b = ''; q.on('data', d => b += d); q.on('end', () => { if (world.pulsar.status) { r.statusCode = world.pulsar.status; return r.end() } if (q.headers.authorization !== 'Bearer pretend-key') { r.statusCode = 401; return r.end() } const m = JSON.parse(b); W.calls.push(m.params?.name ?? m.method); if (!m.id) { r.statusCode = 202; return r.end() } const P = world.pulsar, a = m.params?.arguments ?? {}, res = { list_projects: P.projects, list_people: P.people, list_tasks: P.tasks, list_meetings: P.meetings.filter(x => x.project_key === a.project) }[m.params?.name]; r.setHeader('content-type', 'application/json'); r.end(JSON.stringify({ jsonrpc: '2.0', id: m.id, result: m.method === 'initialize' ? { protocolVersion: '2025-06-18' } : { structuredContent: { result: res }, content: [] } })) }) })
  await new Promise(f => srv.listen(0, '127.0.0.1', f)); srv.unref(); const url = `http://127.0.0.1:${srv.address().port}/mcp`
  fs.writeFileSync(path.join(dir, 'claude.json'), JSON.stringify({ mcpServers: { pulsar: { url, headers: { Authorization: 'Bearer pretend-key' } } } }))
  Object.assign(process.env, { DINLIPI_GH: path.join(dir, 'gh'), DINLIPI_CAL: path.join(dir, 'cal'), DINLIPI_PULSAR: url, DINLIPI_CLAUDE: path.join(dir, 'claude.json'), DINLIPI_CLAUDE_BIN: path.join(dir, 'claude') }); return W
}
const W = await pretend(), keep = setInterval(() => {}, 1e6), out = x => console.log(JSON.stringify(x))
out({ dir: W.dir, world: base(), env: Object.fromEntries(Object.entries(process.env).filter(([k]) => k.startsWith('DINLIPI_'))) })
readline.createInterface({ input: process.stdin }).on('line', l => { const m = JSON.parse(l); if (m.world) { for (const k in m.world) W.world[k] = m.world[k]; W.save() } out({ calls: W.calls }) }).on('close', () => { clearInterval(keep); process.exit(0) })
