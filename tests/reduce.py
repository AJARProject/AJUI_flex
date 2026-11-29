"""Réduit automatiquement un cas en échec (Chrome vs FlexEngine/mini4d) à un cas minimal."""
import json, subprocess, sys, os, copy, mini4d as m
D = os.path.dirname(os.path.abspath(__file__))
import tempfile; TMP = tempfile.mkdtemp(prefix='ajui_flex_')
ip = m.Interp(m.Klass(D + '/../Project/Sources/Classes/FlexEngine.4dm')); E = ip.new()
def chrome(cases):
    json.dump(cases, open(os.path.join(TMP, 'red_in.json'), 'w'))
    subprocess.run(['node', D + '/tools/chrome_measure.js', os.path.join(TMP, 'red_in.json'), os.path.join(TMP, 'red_out.json')], check=True, capture_output=True)
    return json.load(open(os.path.join(TMP, 'red_out.json')))['cases']
def fails(c):
    try:
        g = ip.call(E, 'flatten', [ip.call(E, 'layout', [m.from_json(c['container']), m.from_json(c['style']), m.from_json(c['items'])])])
    except m.FourDError: return True
    return any(abs(a[p] - b[p]) > 0.1 for a, b in zip(g, c['expected']) for p in ('left', 'top', 'width', 'height'))
def variants(c):
    out = []
    def walk(items, path):
        for i, it in enumerate(items):
            # retirer l'item
            v = copy.deepcopy(c); lst = v['items']
            for p in path: lst = lst[p]['children']
            del lst[i]; out.append(v)
            # retirer une propriété
            for k in list(it.keys()):
                if k in ('id', 'children', 'width', 'height'): continue
                v = copy.deepcopy(c); lst = v['items']
                for p in path: lst = lst[p]['children']
                del lst[i][k]; out.append(v)
            if 'style' in it:
                for k in list(it['style'].keys()):
                    v = copy.deepcopy(c); lst = v['items']
                    for p in path: lst = lst[p]['children']
                    del lst[i]['style'][k]; out.append(v)
            if 'children' in it: walk(it['children'], path + [i])
    walk(c['items'], [])
    for k in list(c['style'].keys()):
        v = copy.deepcopy(c); del v['style'][k]; out.append(v)
    return [x for x in out if x['items']]
fx = json.load(open(D + '/../Resources/fixtures/flex-fixture.json'))
for name in sys.argv[1:]:
    c = next(x for x in fx['cases'] if x['name'] == name)
    c = {k: c[k] for k in ('name', 'container', 'style', 'items', 'expected')}
    while True:
        vs = chrome([{k: v[k] for k in ('name', 'container', 'style', 'items')} for v in variants(c)])
        nxt = next((v for v in vs if fails(v)), None)
        if not nxt: break
        c = nxt
    print(json.dumps({k: c[k] for k in ('name', 'container', 'style', 'items')}))
