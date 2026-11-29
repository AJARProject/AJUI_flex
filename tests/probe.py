"""Sonde : compare quelques petits cas entre Chrome et FlexEngine (mini4d). Usage : python3 probe.py cas.json"""
import json, subprocess, sys, os, mini4d as m
D = os.path.dirname(os.path.abspath(__file__))
import tempfile; TMP = tempfile.mkdtemp(prefix='ajui_flex_')
cases = json.load(open(sys.argv[1]))
json.dump(cases, open(os.path.join(TMP, 'probe_in.json'), 'w'))
subprocess.run(['node', D + '/tools/chrome_measure.js', os.path.join(TMP, 'probe_in.json'), os.path.join(TMP, 'probe_out.json')], check=True, capture_output=True)
fx = json.load(open(os.path.join(TMP, 'probe_out.json')))
ip = m.Interp(m.Klass(D + '/../Project/Sources/Classes/FlexEngine.4dm')); e = ip.new()
for c in fx['cases']:
    g = ip.call(e, 'flatten', [ip.call(e, 'layout', [m.from_json(c['container']), m.from_json(c['style']), m.from_json(c['items'])])])
    print('==', c['name'])
    for a, b in zip(g, c['expected']):
        flag = '' if all(abs(a[p] - b[p]) < 0.1 for p in ('left', 'top', 'width', 'height')) else '   <-- ÉCART'
        print(f"  {b['id']:8} chrome {b['left']:8.2f} {b['top']:8.2f} {b['width']:8.2f} {b['height']:8.2f} | 4D {a['left']:8.2f} {a['top']:8.2f} {a['width']:8.2f} {a['height']:8.2f}{flag}")
