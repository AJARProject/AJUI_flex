"""Mesure INDICATIVE dans mini4d (interpréteur Python) — CE N'EST PAS UN TEMPS 4D.
Même jeu de données que la méthode 4D FlexEngine_bench ; sert à voir comment le coût évolue avec N et la profondeur."""
import time, json, os, mini4d as m
D = os.path.dirname(os.path.abspath(__file__))
ip = m.Interp(m.Klass(D + "/../Project/Sources/Classes/FlexEngine.4dm")); e = ip.new()
F = float
def tree(depth, branch, level):
    out = []
    for i in range(1, branch + 1):
        if depth <= 1:
            out.append({"id": f"l{level}_{i}", "width": F(20 + ((i*7) % 5)*10), "height": F(14 + ((i*3) % 4)*6), "grow": F(1 if i % 3 == 0 else 0)})
        else:
            out.append({"id": f"n{level}_{i}", "grow": 1.0, "style": {"direction": "column" if level % 2 == 0 else "row", "wrap": "wrap", "gap": 4.0, "padding": 2.0, "alignItems": "center"},
                        "children": tree(depth - 1, branch, level + 1)})
    return out
def timeit(fn, budget=2.0):
    n = 0; t0 = time.perf_counter()
    while True:
        fn(); n += 1
        if time.perf_counter() - t0 > budget or n >= 20: break
    return (time.perf_counter() - t0) / n * 1000, n
rep = {"AVERTISSEMENT": "mini4d (Python) — indicatif, PAS un temps 4D", "flat": [], "nested": []}
for n in [10, 100, 500, 1000]:
    items = [{"id": f"i{i}", "width": F(20 + ((i*7) % 9)*10), "height": F(14 + ((i*3) % 5)*6), "grow": F(1 if i % 3 == 0 else 0),
              "margin": {"left": "auto"} if i % 10 == 0 else 0.0} for i in range(1, n + 1)]
    style = {"direction": "row", "wrap": "wrap", "gap": 4.0, "padding": 8.0, "justifyContent": "space-between", "alignItems": "center"}
    ms, it = timeit(lambda: ip.call(e, "layout", [{"left": 0.0, "top": 0.0, "width": 800.0, "height": 600.0}, style, items]))
    rep["flat"].append({"items": n, "iterations": it, "ms": round(ms, 1), "msPerItem": round(ms / n, 3)})
for d in range(1, 6):
    items = tree(d, 4, 0); out = []
    ms, it = timeit(lambda: out.append(ip.call(e, "flatten", [ip.call(e, "layout", [{"left": 0.0, "top": 0.0, "width": 1000.0, "height": 800.0}, {"direction": "column", "gap": 4.0, "padding": 4.0}, items])])))
    rep["nested"].append({"depth": d, "leaves": 4 ** d, "rects": len(out[-1]), "iterations": it, "ms": round(ms, 1), "msPerRect": round(ms / len(out[-1]), 3)})
print(json.dumps(rep, indent=1, ensure_ascii=False))
