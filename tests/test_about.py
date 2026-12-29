"""Telling Dinlipi about yourself: at sign-up, on Today and in Settings, and what it does to the day."""
import json, os, re
from app import *
CLAUDE = ROOT + '/tests/claude_pretend.py'; LIFE = 'I work from an office and swim on Sundays'; R = re.compile
def asked(b): f = b.dir.rstrip('/') + '-asked.jsonl'; return [json.loads(l) for l in open(f)] if os.path.exists(f) else []
def ways(b): return (b.S['profile'].get('me') or {}).get('ways') or {}
def sign_up():
    b = App(now='2027-02-10T08:40:00', env={'DINLIPI_ASK': CLAUDE}); b.fill('What should I call you?', 'Maya'); b.click('Next'); b.get('Tell me about yourself', 'Heading'); b.shot('about-welcome'); b.click('Home', 'Button'); assert b.value('About you').startswith('I live'); b.fill('About you', LIFE); b.click('Next')
    b.until(lambda: ways(b).get('wake') == 510, 'their times'); b.wait(.4); b.shot('about-habits'); b.click('Start my planner'); b.get('Good morning, Maya', 'Heading'); same([h['name'] for h in b.S['habits']], ['Vitamins']); same(b.S['profile']['me']['text'], LIFE); same(ways(b)['skip'], ['breakfast'])
    b.get('To start you off', None); b.shot('about-start'); b.click('Keep Learn to swim', 'CheckBox'); b.click('Add 1'); b.until(lambda: [c['name'] for c in b.S['cares']] == ['Money plant'], 'the plant'); same(b.S['goals'], []); b.gone('To start you off', None)
    b.until(lambda: b.S['plans'].get(D, {}).get('claude'), 'the first plan', 12); q = [x for x in asked(b) if 'wake' not in x['q'] and 'day' in x['q'] and 'meals' in x['q']][0]; same(q['q']['about_them'], LIFE); same(q['q']['their_usual_times']['work_from'], '11:00'); assert 'about_them' in q['args'][q['args'].index('--system-prompt') + 1]; b.stop()
def today():
    b = App(sample=True, env={'DINLIPI_ASK': CLAUDE}); assert not b.has('Tell Dinlipi about yourself', None); b.update(lambda p: (p['profile'].update(sample=False), p['settings'].update(helper={'wait': True}))); b.get('Tell Dinlipi about yourself', None); b.wait(.3); b.shot('about-ask'); b.click('Tell it'); b.fill('About you', LIFE); b.shot('about-sheet'); b.click('Save'); b.closed(); b.until(lambda: ways(b).get('from') == 660, 'read'); b.gone('Tell Dinlipi about yourself', None); b.click('Not now'); b.gone('To start you off', None); b.stop()
def settings():
    b = App(sample=True, env={'DINLIPI_ASK': CLAUDE}); b.open('settings'); b.click('About you', 'Heading'); b.fill('About you', LIFE); b.click('Save', 'Button'); b.until(lambda: ways(b).get('wake') == 510, 'read'); b.get('Hard work goes in the evening, after your calls.', None); b.wait(.5); b.shot('about-settings'); same(b.value('Up at'), '8:30 am'); same(b.value('Asleep by'), '1 am')
    b.fill('Up at', '7:15 am', enter=True); b.until(lambda: ways(b)['wake'] == 435, 'changed by hand'); b.click('I have breakfast', 'CheckBox'); b.until(lambda: not ways(b).get('skip'), 'breakfast is back'); b.fill('Lunch', '', enter=True); b.until(lambda: not (ways(b).get('meals') or {}).get('lunch'), 'lunch cleared')
    b.fill('About you', LIFE + '. More.'); b.open('today'); b.until(lambda: b.S['profile']['me']['text'].endswith('More.'), 'kept without saving'); b.open('settings'); b.wait(.5); b.update(lambda p: p['settings'].update(appearance='dark')); b.wait(.5); b.shot('about-dark'); b.stop()
    b = App(sample=True, size=(1080, 700), env={'DINLIPI_ASK': '/nowhere'}); b.open('settings'); b.click('About you', 'Heading'); b.fill('About you', 'I wake up at 9 and work from 10 am to 6 pm'); b.click('Save', 'Button'); b.until(lambda: ways(b).get('wake') == 540 and ways(b).get('to') == 1080, 'plain times without Claude'); b.wait(.5); b.shot('about-small'); b.stop()
bad = steps('about', ('at sign-up', sign_up), ('asked on Today', today), ('in Settings', settings))
raise SystemExit(bad)
