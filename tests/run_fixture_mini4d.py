"""Exécute FlexEngine.4dm (via mini4d) sur la fixture mesurée dans Chrome et compare."""
import json, sys, os
import mini4d as m
ROOT = os.path.dirname(os.path.abspath(__file__)) + "/.."
TOL = float(os.environ.get("TOL", "0.1"))
fx = json.load(open(ROOT + "/Resources/fixtures/flex-fixture.json"))
k = m.Klass(ROOT + "/Project/Sources/Classes/FlexEngine.4dm")
ip = m.Interp(k); eng = ip.new()
fails = 0; worst = 0; errs = 0
for c in fx["cases"]:
    try:
        got = ip.call(eng, "flatten", [ip.call(eng, "layout", [m.from_json(c["container"]), m.from_json(c["style"]), m.from_json(c["items"])])])
        if len(got) != len(c["expected"]): raise m.FourDError(f"{len(got)} rects pour {len(c['expected'])} attendus")
    except m.FourDError as e:
        errs += 1; print("ERREUR", c["name"], e); continue
    bad = []
    for g, x in zip(got, c["expected"]):
        for p in ("left", "top", "width", "height"):
            d = abs(g[p] - x[p]); worst = max(worst, d)
            if d > TOL: bad.append(f"{x['id']}.{p}: 4D={g[p]:.3f} chrome={x[p]:.3f}")
    if bad:
        fails += 1
        if fails <= int(os.environ.get("SHOW", "15")): print("ÉCHEC", c["name"], json.dumps(c["style"]), "\n   ", "\n    ".join(bad[:6]))
n = len(fx["cases"])
print(f"\n{n - fails - errs}/{n} cas OK (tolérance {TOL}px), {fails} écarts, {errs} erreurs d'exécution, écart max {worst:.4f}px — référence {fx['engine']}")
sys.exit(1 if fails or errs else 0)
