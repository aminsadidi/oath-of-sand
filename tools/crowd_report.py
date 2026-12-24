"""Reads what tools/crowd_sim.gd printed and sums it up. python3 tools/crowd_report.py <folder>"""
import collections, glob, json, re, sys
rows, bad, err, done = [], collections.Counter(), collections.Counter(), 0
where = {}
for f in glob.glob(sys.argv[1] + '/*.txt'):
    lines = open(f, errors='replace').read().split('\n')
    for i, l in enumerate(lines):
        if l.startswith('S {'):
            try: rows.append(json.loads(l[2:]))
            except ValueError: err['cut line'] += 1
        elif l.startswith('BAD '):
            k = l[4:].split(' | ')[0]; bad[k] += 1; where.setdefault(k, l)
        elif 'SCRIPT ERROR' in l or l.startswith('ERROR'):
            k = l.strip() + ' @ ' + (lines[i + 1].strip() if i + 1 < len(lines) else ''); err[k] += 1
        elif l.startswith('DONE'): done += 1
long = [r for r in rows if r['seed'] >= 900000]
main = [r for r in rows if r['seed'] < 900000]
mean = lambda l: sum(l) / len(l) if l else 0
print(f'{len({r["seed"] for r in rows})} schools, {len(rows)} seasons, {len(rows) * 13} days; processes finished {done}')
print('\nBROKEN RULES'); [print(f'  {n:6} {k}   {where[k]}') for k, n in bad.most_common()] or print('  none')
print('SCRIPT ERRORS'); [print(f'  {n:6} {k[:230]}') for k, n in err.most_common(25)] or print('  none')
kinds = ['clever', 'routine', 'lazy', 'reckless', 'payer', 'chaos']
def table(name, f, seasons=(1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20), fmt='%7.1f'):
    print(f'\n{name}\n' + ' ' * 10 + ''.join('%7s' % ('s%d' % s) for s in seasons))
    for k in kinds:
        print('%-10s' % k + ''.join(fmt % f([r for r in main if r['kind'] == k and r['season'] == s]) for s in seasons))
table('LEAGUE at the end (10 = lowest)', lambda l: mean([r['new'] for r in l]))
table('RANK', lambda l: mean([r['rank'] for r in l]))
table('WINS %', lambda l: 100 * sum(r['wins'] for r in l) / max(1, sum(r['fights'] for r in l)))
table('COINS (in money of the lowest league)', lambda l: mean([r['coins'] * 100 / [800, 650, 525, 420, 338, 270, 216, 170, 132, 100][int(r['new']) - 1] for r in l]), fmt='%7.0f')
table('GEMS', lambda l: mean([r['gems'] for r in l]), fmt='%7.0f')
table('STRENGTH against the rival', lambda l: mean([r['gap'] / max(1, r['fights']) for r in l]), fmt='%7.2f')
table('DEATHS a season', lambda l: mean([r['dead'] for r in l]), fmt='%7.2f')
table('DAYS WITHOUT A COIN', lambda l: mean([r['broke'] for r in l]), fmt='%7.2f')
table('MISSIONS a season', lambda l: mean([r['missions'] for r in l]))
table('THE CITY IS HAPPY %', lambda l: 100 * mean([bool(r['aim']) for r in l]), fmt='%7.0f')
table('SCROLLS in the bag', lambda l: mean([r['scroll'] for r in l]))
print('\nBY LEAGUE       seasons  rank  up%  down%  wins%  strength  deaths  days/season')
for lg in range(10, 0, -1):
    l = [r for r in main if r['lg'] == lg and r['kind'] not in ('chaos', 'lazy')]
    if l: print('  %2d %17d %5.1f %4.0f %6.0f %6.0f %9.2f %7.2f' % (lg, len(l), mean([r['rank'] for r in l]), 100 * mean([r['new'] < r['lg'] for r in l]), 100 * mean([r['new'] > r['lg'] for r in l]), 100 * sum(r['wins'] for r in l) / max(1, sum(r['fights'] for r in l)), mean([r['gap'] / max(1, r['fights']) for r in l]), mean([r['dead'] for r in l])))
print('\nTACTIC of the player against the rival, wins %')
for k in kinds:
    v = [[sum(r['vs'][i][j] for r in main if r['kind'] == k) for j in (0, 1)] for i in range(3)]
    print('%-10s worse %3.0f (%d)   even %3.0f (%d)   better %3.0f (%d)' % ((k,) + sum(((100 * a / max(1, b), b) for a, b in v), ())))
print('\nRULES OF A SEASON')
for e in sorted({r['edict'] for r in main}):
    l = [r for r in main if r['edict'] == e and r['season'] > 2]
    if l: print('  %-8s %5d seasons, deaths %.2f, rank %.1f, fights pay %d' % (e or 'none', len(l), mean([r['dead'] for r in l]), mean([r['rank'] for r in l]), mean([r['books'].get('fight', 0) for r in l])))
print('\nMONEY of a season by league (clever, routine, payer)')
ks = ['fight', 'mission', 'gift', 'sale', 'food', 'train', 'buy', 'build', 'staff', 'other']
print('   ' + ''.join('%8s' % k for k in ks))
for lg in range(10, 0, -1):
    l = [r for r in main if r['lg'] == lg and r['kind'] in ('clever', 'routine', 'payer')]
    if l: print('%2d ' % lg + ''.join('%8.0f' % mean([r['books'].get(k, 0) for r in l]) for k in ks))
print('\nTHE LONG ONES     season: save KB, ms a day, memory MB, league, coins, gems, team')
for s in sorted({r['seed'] for r in long}):
    l = sorted((r for r in long if r['seed'] == s), key=lambda r: r['season'])
    print(l[0]['kind'], '; '.join('%d: %d %d %d L%d %d %d %d' % (r['season'], r['kb'], r['ms'], r['mem'], r['new'], r['coins'], r['gems'], r['team']) for r in l if r['season'] in (1, 10, 25, 50, 100, 150, 200, 250, 300, 350) or r is l[-1]))
