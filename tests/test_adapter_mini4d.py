"""Test de l'adaptateur FlexLayout.4dm dans mini4d, avec un faux formulaire (commandes OBJECT simulées).
Vérifie le câblage (préfixes, arbre déclaratif, groupes sans objet, objets invisibles, item() récursif,
compatibilité v1) — pas le rendu 4D réel."""
import os, mini4d as m
SRC = os.path.dirname(os.path.abspath(__file__)) + "/../Project/Sources/Classes/"
eng = m.Interp(m.Klass(SRC + "FlexEngine.4dm")); m.CS["FlexEngine"] = m.ClassRef(eng)
lay = m.Interp(m.Klass(SRC + "FlexLayout.4dm")); m.CS["FlexLayout"] = m.ClassRef(lay)

form = {}; visible = {}; setc = {}
def add(name, w, h, vis=True): form[name] = [10, 10, 10 + w, 10 + h]; visible[name] = vis
def coords(star, n, *a):
    if n not in form: raise m.FourDError("objet inconnu " + n)
    return form[n]
def best(star, n, *a):
    l, t, r, b = form[n]; return [r - l, b - t] if not n.startswith("rect") else [0, 0]
def setco(star, n, l, t, r, b): form[n] = [l, t, r, b]; setc[n] = (l, t, r, b)
m.OUTCMDS["object get coordinates"] = lambda *a: coords(*a[:2])
m.OUTCMDS["object get best size"] = lambda *a: best(*a[:2])
m.OUTCMDS["object get subform container size"] = lambda *a: [800, 600]
m.EXTFN["object get visible"] = lambda star, n: visible[n]
m.EXTFN["object set coordinates"] = lambda *a: setco(*a)
m.EXTFN["flexlayout_formobjects"] = lambda p, ex: sorted(n for n in form if n.startswith(p) and n != ex)
def obj(d): return m.from_json(d)

# --- v1 : préfixe à plat
add("box", 400, 200); form["box"] = [0, 0, 400, 200]
for i in range(1, 5): add(f"it_{i}", 50 + i * 10, 30)
f = lay.new("box", "it_", obj({"gap": 10.0, "padding": 5.0}))
lay.call(f, "item", ["it_3"])["grow"] = 1.0
r = lay.call(f, "apply", [])
assert [x["id"] for x in r] == ["it_1", "it_2", "it_3", "it_4"], r
assert setc["it_1"] == (5, 5, 65, 195) and setc["it_3"][2] - setc["it_3"][0] > 80, setc
print("v1 préfixe à plat : OK", setc["it_3"])

# --- v2 : arbre déclaratif dans toute la fenêtre
setc.clear()
for n in ["tb_a", "tb_b", "tb_c"]: add(n, 60, 24)
add("tb_help", 40, 24)
for n in ["side_1", "side_2"]: add(n, 100, 30)
for i in range(1, 7): add(f"card_{i}", 150, 80)
add("card_6", 150, 80, vis=False)
add("rectMain", 10, 10)
tree = obj([
  {"name": "", "style": {"gap": 4.0, "alignItems": "center"}, "children": [
      {"name": "tb_a"}, "tb_b", "tb_c", {"name": "tb_help", "margin": {"left": "auto"}}]},
  {"name": "", "grow": 1.0, "style": {"gap": 8.0}, "children": [
      {"name": "", "style": {"direction": "column", "gap": 4.0}, "children": "side_"},
      {"name": "rectMain", "grow": 1.0, "basis": 0.0, "style": {"wrap": "wrap", "gap": 8.0, "padding": 8.0, "alignContent": "flex-start"}, "children": "card_"}]}])
f = lay.new("", tree, obj({"direction": "column", "padding": 8.0, "gap": 8.0}))
r = lay.call(f, "apply", [])
ids = [x["id"] for x in r]
assert "card_6" not in ids and "rectMain" in ids, ids
assert setc["tb_help"][2] == 792, setc["tb_help"]                       # marge auto : poussé à droite
assert setc["rectMain"] == (8 + 100 + 8, 8 + 24 + 8, 792, 592), setc["rectMain"]   # remplit le reste
assert setc["card_1"][:2] == (116 + 8, 40 + 8), setc["card_1"]
assert setc["side_2"][1] == 40 + 30 + 4, setc["side_2"]
lay.call(f, "item", ["card_2"])["grow"] = 1.0                            # item() récursif
assert lay.call(f, "item", ["card_2"]) is not None
print("v2 arbre déclaratif : OK —", len(ids), "rects ;", {k: setc[k] for k in ["tb_help", "rectMain", "card_1", "card_5"]})
print("adaptateur (mini4d) : OK")
