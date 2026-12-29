import re
from app import *
a = App(sample=True); R = re.compile
def meals():
    a.open('meals'); a.click('Clear'); a.until(lambda: not a.S['meals'].get('2027-02-12'), 'cleared'); a.click(R('^Fill')); a.until(lambda: all(len(a.S['meals'].get(d, {})) == 4 for d in (D, '2027-02-11', '2027-02-14')), 'week filled')
    m = a.S['meals']['2027-02-12']['lunch']['name']; a.click(m + ', eaten', 'CheckBox'); assert a.S['meals']['2027-02-12']['lunch']['eaten']; a.click(m, 'Button'); had = len(a.find(R('^Take off (?!lunch)'), 'Button')); assert had > 0, 'the plate opens with what was on it'
    a.fill('Search food', 'luchi', enter=True); a.wait(.3); same(len(a.find(R('^Take off (?!lunch)'), 'Button')), had + 1); a.click('Save lunch'); a.until(lambda: re.search('luchi', a.S['meals']['2027-02-12']['lunch']['name'], re.I) and a.S['meals']['2027-02-12']['lunch']['eaten'], 'dish changed'); a.closed()
def bazaar(): a.fill('Add something to buy', 'Scented candle', enter=True); a.click(R('Scented candle'), 'CheckBox'); b = a.S['bazaar']['2027-02-08']; assert one(b['extra'], name='Scented candle'); assert b['done']
def work():
    a.open('work'); a.click('Project', 'Button'); a.fill('Name', 'Zine fair'); a.click('Add project'); a.until(lambda: one(a.S['projects'], name='Zine fair'), 'project'); a.closed(); a.click('Everything'); a.fill('Add to To do', 'Book the stall', enter=True); c = a.show(R('^Book the stall'), 'Button'); t = a.get('Add to In review', 'Text'); a.drag(a.at(c, .6), (t['x'] + t['w'] / 2, c['y'])); a.until(lambda: one(a.S['tasks'], title='Book the stall').get('status') == 'review', 'dropped in In review')
def focus():
    a('wheel', dy=9000); a.click('Begin', within='Focus'); a.wait(.5); assert a('timer')['running']; a('timer', back=9999); a.until(lambda: any(x['date'] == D and x['minutes'] == 25 for x in a.S['sessions']), 'session kept when it ends')
def study():
    a.open('study'); due = lambda: len([t for t in a.S['topics'] if t.get('next') and t['next'] <= D]); n = due(); assert n; a.click(R('^Remembered')); a.until(lambda: due() == n - 1, 'one fewer to revise'); a.click('Subject', 'Button'); a.fill('Name', 'Sanskrit'); a.click('Add subject'); a.closed(); a.click(R('^Sanskrit'), 'Button'); a.fill('Add a topic to Sanskrit', 'Sandhi', enter=True); a.click('Studied it'); a.until(lambda: one(a.S['topics'], name='Sandhi')['stage'] == 1, 'first study')
def day(label, to):
    """Types a date into a day box, the way its little calendar allows."""
    a.click(label, 'Button', i=-1); a.fill(R('^(Type a day|Or type it|Date|Day)', re.I), to, i=-1, enter=True)
def exam(): a.click('Add an exam'); a.fill(R('What|Name'), 'UGC NET'); a.click('Add date'); a.until(lambda: one(a.S['exams'], name='UGC NET'), 'exam'); a.closed()
def spend():
    a.open('money'); n = len(a.S['txns']); a.fill('Add a spend', 'hilsa 1450 upi', enter=True); a.until(lambda: len(a.S['txns']) == n + 1, 'spend added'); a.click(R('hilsa', re.I), 'Button'); a.click('Delete'); a.until(lambda: len(a.S['txns']) == n, 'deleted'); a.closed(); a.click('Undo', i=-1); a.until(lambda: len(a.S['txns']) == n + 1, 'undone')
def bill(): n = len(a.S['txns']); a.click('Broadband paid', 'CheckBox'); a.until(lambda: len(a.S['txns']) == n + 1, 'expense written'); a.click('Broadband paid', 'CheckBox'); a.until(lambda: len(a.S['txns']) == n, 'expense removed')
def regular():
    for k, nm in (('SIP', 'Nifty fund'), ('EMI', 'Scooter')):
        a.click('Add', 'Button', 'Bills, SIPs and EMIs'); a.click(k, 'Button', i=-1); a.fill('Name', nm); a.fill(R('How much|Amount'), '2500')
        if a.has('How many months', 'Text'): a.fill('How many months', '12')
        a.click('Add', 'Button', i=-1); a.closed()
    s = a.S; assert one(s['sips'], name='Nifty fund'); same(one(s['emis'], name='Scooter')['months'], 12); p = s['pots'][0]; a.fill(f'Amount for {p["name"]}', '500', enter=True); a.until(lambda: a.S['pots'][0]['saved'] == p['saved'] + 500, 'gullak fed')
def months(): a.click('Previous month'); a.get('January 2027', 'Heading'); a.click('This month'); a.click('Edit budget'); a.fill(R('whole month'), '50000'); a.click('Save'); a.until(lambda: a.S['profile']['budget'] == 50000, 'budget'); a.closed()
bad = steps('sections', ('meals: clear, fill the week, eat, add one more thing', meals), ('bazaar: tick, add', bazaar), ('work: project, task, drag between columns', work), ('work: focus timer with a candle', focus), ('study: subject, topic, first study, revise', study), ('study: exam added', exam), ('money: spend, edit, delete, undo', spend), ('money: bill paid and unpaid', bill), ('money: add a SIP, an EMI, a gullak; put money in', regular), ('money: earlier months and budget', months))
raise SystemExit(bad)
