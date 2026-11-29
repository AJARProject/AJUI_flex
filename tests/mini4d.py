"""mini4d — interpréteur minimal d'un sous-ensemble du langage 4D v21 (classes),
écrit pour exécuter FlexEngine.4dm hors de 4D. Il applique les règles 4D qui
piègent le plus souvent : précédence stricte gauche→droite des opérateurs binaires,
:= pour l'affectation, = pour la comparaison, collections indexées à 0,
Undefined/Null, types stricts (pas de Booléen + Nombre, & sur Booléens seulement).
Ce n'est PAS 4D : c'est un garde-fou, pas une preuve."""
import re, json, sys

class Undef:
    def __repr__(self): return "undefined"
UNDEF = Undef()
class FourDError(Exception): pass
class Return(Exception):
    def __init__(self, v): self.v = v
class Break(Exception): pass

TYPES = {"real": 0.0, "integer": 0.0, "boolean": False, "text": "", "object": None,
         "collection": None, "variant": UNDEF}
CONSTS = {"is real": 1.0, "is text": 2.0, "is object": 38.0, "is collection": 42.0,
          "is undefined": 5.0, "is null": 255.0, "is boolean": 6.0}
MULTIWORD = ["object get coordinates", "object get best size", "object get visible", "object set coordinates", "object get subform container size", "ob copy", "value type", "is real", "is text", "is object", "is collection", "is undefined", "is null", "is boolean"]

TOK = re.compile(r'\s*(?:(\d+\.\d+|\d+)|("(?:[^"\\]|\\.)*")|(\$[A-Za-z_][A-Za-z0-9_]*)|(:=|<=|>=|&&|\|\||[-+*/=#<>&|()\[\]{}.;:?,])|([A-Za-z_][A-Za-z0-9_]*))')

def tokenize(s):
    out = []; i = 0; low = s.lower()
    while i < len(s):
        if s[i].isspace(): i += 1; continue
        mw = next((m for m in MULTIWORD if low.startswith(m, i) and (i+len(m) == len(s) or not s[i+len(m)].isalnum())), None)
        if mw: out.append(("name", mw)); i += len(mw); continue
        m = TOK.match(s, i)
        if not m or m.end() == i: raise FourDError(f"token? {s[i:]!r}")
        num, st, var, op, name = m.groups()
        if num: out.append(("num", float(num)))
        elif st: out.append(("str", json.loads(st)))
        elif var: out.append(("var", var.lower()))
        elif op: out.append(("op", op))
        else: out.append(("name", name))
        i = m.end()
    return out

class P:
    def __init__(self, toks): self.t = toks; self.i = 0
    def peek(self, k=0): return self.t[self.i+k] if self.i+k < len(self.t) else (None, None)
    def nxt(self): t = self.peek(); self.i += 1; return t
    def accept(self, op):
        if self.peek() == ("op", op): self.i += 1; return True
        return False
    def expect(self, op):
        if not self.accept(op): raise FourDError(f"attendu {op!r}, trouvé {self.peek()} dans {self.t}")
    def done(self): return self.i >= len(self.t)
    BIN = {"+", "-", "*", "/", "=", "#", "<", ">", "<=", ">=", "&", "|", "&&", "||"}
    def expr(self):
        e = self.binary()
        if self.accept("?"):
            a = self.expr(); self.expect(":"); b = self.expr()
            return ("tern", e, a, b)
        return e
    def binary(self):  # 4D : précédence strictement gauche → droite
        left = self.unary()
        while self.peek()[0] == "op" and self.peek()[1] in self.BIN:
            op = self.nxt()[1]; right = self.unary(); left = ("bin", op, left, right)
        return left
    def unary(self):
        if self.accept("-"): return ("neg", self.unary())
        return self.postfix()
    def postfix(self):
        e = self.primary()
        while True:
            if self.accept("."):
                k, name = self.nxt()
                if self.accept("("): e = ("call", e, name, self.args())
                else: e = ("prop", e, name)
            elif self.accept("["):
                idx = self.expr(); self.expect("]"); e = ("idx", e, idx)
            else: return e
    def args(self):
        a = []
        if self.accept(")"): return a
        while True:
            a.append(self.expr())
            if self.accept(")"): return a
            self.expect(";")
    def primary(self):
        k, v = self.nxt()
        if k == "num": return ("lit", v)
        if k == "str": return ("lit", v)
        if k == "var": return ("var", v)
        if k == "op" and v == "*": return ("lit", "*")
        if k == "op" and v == "(":
            e = self.expr(); self.expect(")"); return e
        if k == "op" and v == "{":
            items = []
            if self.accept("}"): return ("obj", items)
            while True:
                kk, key = self.nxt(); self.expect(":"); items.append((key, self.expr()))
                if self.accept("}"): return ("obj", items)
                self.expect(";")
        if k == "op" and v == "[":
            items = []
            if self.accept("]"): return ("col", items)
            while True:
                items.append(self.expr())
                if self.accept("]"): return ("col", items)
                self.expect(";")
        if k == "name":
            v = v.lower()
            if v == "true": return ("lit", True)
            if v == "false": return ("lit", False)
            if v == "null": return ("lit", None)
            if v == "this": return ("this",)
            if v == "cs": return ("cs",)
            if v in CONSTS: return ("lit", CONSTS[v])
            if self.accept("("): return ("fn", v, self.args())
        raise FourDError(f"primaire inattendu {k} {v}")

def parse_expr(s):
    p = P(tokenize(s)); e = p.expr()
    if not p.done(): raise FourDError(f"reste non analysé: {p.t[p.i:]} dans {s!r}")
    return e

def strip_comment(line):
    out = []; ins = False; i = 0
    while i < len(line):
        c = line[i]
        if c == '"': ins = not ins
        if not ins and line.startswith("//", i): break
        out.append(c); i += 1
    return "".join(out).strip()

def parse_params(sig):
    """'($a : Real; $b; $c : Object) : Type' -> [(name,type)], rettype"""
    m = re.match(r'\((.*)\)\s*(?::\s*(\S+))?\s*$', sig.strip())
    if not m: raise FourDError("signature " + sig)
    params = []; pending = []
    for part in [x.strip() for x in m.group(1).split(";") if x.strip()]:
        if ":" in part:
            n, t = [x.strip() for x in part.split(":")]
            pending.append(n.lower())
            for q in pending: params.append((q, t.lower()))
            pending = []
        else: pending.append(part.lower())
    for q in pending: params.append((q, "variant"))
    return params, (m.group(2) or "").lower()

class Klass:
    def __init__(self, path):
        self.funcs = {}
        lines = [strip_comment(l) for l in open(path, encoding="utf-8").read().splitlines()]
        cur = None
        for l in lines:
            if not l: continue
            low = l.lower()
            if low.startswith("class constructor"):
                cur = "__ctor__"; self.funcs[cur] = [parse_params(l[len("class constructor"):] or "()"), []]
            elif low.startswith("function "):
                m = re.match(r'function\s+([A-Za-z_][A-Za-z0-9_]*)\s*(\(.*)$', l, re.I)
                cur = m.group(1).lower(); self.funcs[cur] = [parse_params(m.group(2)), []]
            elif low.startswith("property "):
                continue
            else:
                if cur is None: raise FourDError("code hors fonction: " + l)
                self.funcs[cur][1].append(l)
        self.bodies = {k: self.block(v[1], 0, set())[0] for k, v in self.funcs.items()}

    def block(self, lines, i, enders):
        stmts = []
        while i < len(lines):
            l = lines[i]; low = l.lower().rstrip()
            if any(low == e or low.startswith(e) for e in enders): return stmts, i
            if low.startswith("if ") or low.startswith("if("):
                cond = parse_expr(l[2:]); body, i = self.block(lines, i+1, {"else", "end if"})
                els = []
                if lines[i].lower().strip() == "else": els, i = self.block(lines, i+1, {"end if"})
                stmts.append(("if", cond, body, els)); i += 1; continue
            if low == "case of":
                branches = []; els = []; i += 1
                while True:
                    l2 = lines[i].lower().strip()
                    if l2 == "end case": break
                    if l2 == "else": els, i = self.block(lines, i+1, {"end case"}); continue
                    if not lines[i].startswith(":"): raise FourDError("Case of: " + lines[i])
                    cond = parse_expr(lines[i][1:]); body, i = self.block(lines, i+1, {":", "else", "end case"})
                    branches.append((cond, body))
                stmts.append(("case", branches, els)); i += 1; continue
            if low.startswith("for each"):
                inner = l[len("for each"):].strip(); assert inner[0] == "(" and inner[-1] == ")"
                v, c = [x.strip() for x in inner[1:-1].split(";", 1)]
                body, i = self.block(lines, i+1, {"end for each"})
                stmts.append(("foreach", v.lower(), parse_expr(c), body)); i += 1; continue
            if low.startswith("for ") or low.startswith("for("):
                p = P(tokenize(l[3:])); p.expect("("); k, v = p.nxt(); p.expect(";")
                a = p.expr(); p.expect(";"); b = p.expr(); p.expect(")")
                body, i = self.block(lines, i+1, {"end for"})
                if lines[i].lower().strip() != "end for": raise FourDError("End for: " + lines[i])
                stmts.append(("for", v, a, b, body)); i += 1; continue
            if low.startswith("while"):
                cond = parse_expr(l[5:]); body, i = self.block(lines, i+1, {"end while"})
                stmts.append(("while", cond, body)); i += 1; continue
            if low.startswith("return"):
                rest = l[6:].strip(); stmts.append(("return", parse_expr(rest) if rest else None)); i += 1; continue
            if low == "break": stmts.append(("break",)); i += 1; continue
            if low.startswith("var "):
                stmts.append(self.var_decl(l[4:])); i += 1; continue
            if ":=" in l:
                p = P(tokenize(l)); lhs = p.postfix(); p.expect(":="); rhs = p.expr()
                if not p.done(): raise FourDError("reste: " + l)
                stmts.append(("assign", lhs, rhs)); i += 1; continue
            stmts.append(("expr", parse_expr(l))); i += 1
        return stmts, i

    def var_decl(self, s):
        init = None
        if ":=" in s: s, init = s.split(":=", 1); init = parse_expr(init)
        typ = "variant"
        if ":" in s: s, typ = s.split(":", 1); typ = typ.strip().lower()
        names = [n.strip().lower() for n in s.split(";")]
        return ("var", names, typ, init)

def truthy_bool(v, ctx):
    if not isinstance(v, bool): raise FourDError(f"Booléen attendu ({ctx}), reçu {v!r}")
    return v

def isnum(v): return isinstance(v, float) and not isinstance(v, bool)

CS = {}          # cs.<Classe> -> ClassRef
INSTANCES = {}   # id(objet) -> Interp de sa classe
OUTCMDS = {}     # commandes à paramètres de sortie (hooks de test) : nom -> fn(*args) -> valeurs de sortie
EXTFN = {}       # fonctions / méthodes projet simulées (hooks de test)
class ClassRef:
    def __init__(self, interp): self.interp = interp
import copy
EXTFN["ob copy"] = lambda o: copy.deepcopy(o)

class Interp:
    def __init__(self, klass): self.k = klass
    def new(self, *args):
        this = {}; INSTANCES[id(this)] = self
        if "__ctor__" in self.k.funcs: self.call(this, "__ctor__", list(args))
        return this
    def call(self, this, name, args):
        (params, rtype), _ = self.k.funcs[name]
        env = {"__types__": {}}
        for idx, (pn, pt) in enumerate(params):
            v = args[idx] if idx < len(args) else UNDEF
            if v is UNDEF and pt != "variant": v = TYPES.get(pt, None)
            env[pn] = v; env["__types__"][pn] = pt
        try: self.run(self.k.bodies[name], env, this)
        except Return as r: return r.v
        return UNDEF
    def run(self, stmts, env, this):
        for s in stmts: self.stmt(s, env, this)
    def setvar(self, env, n, v):
        t = env["__types__"].get(n)
        if t is None: raise FourDError(f"variable non déclarée {n}")
        if v is UNDEF: v = TYPES.get(t, None)
        if t in ("real", "integer") and not isnum(v): raise FourDError(f"{n}: nombre attendu, reçu {v!r}")
        if t == "integer": v = float(int(v))
        if t == "boolean" and not isinstance(v, bool): raise FourDError(f"{n}: booléen attendu, reçu {v!r}")
        if t == "text" and not isinstance(v, str): raise FourDError(f"{n}: texte attendu")
        if t == "object" and not (v is None or isinstance(v, dict)): raise FourDError(f"{n}: objet attendu, reçu {v!r}")
        if t == "collection" and not (v is None or isinstance(v, list)): raise FourDError(f"{n}: collection attendue")
        env[n] = v
    def stmt(self, s, env, this):
        k = s[0]
        if k == "var":
            _, names, typ, init = s
            for n in names:
                env["__types__"][n] = typ; env[n] = TYPES.get(typ, None)
            if init is not None: self.setvar(env, names[-1], self.ev(init, env, this))
        elif k == "assign":
            _, lhs, rhs = s; v = self.ev(rhs, env, this)
            if lhs[0] == "var": self.setvar(env, lhs[1], v)
            elif lhs[0] == "prop":
                o = self.ev(lhs[1], env, this)
                if not isinstance(o, dict): raise FourDError(f"affectation de propriété sur non-objet {lhs}")
                if v is UNDEF:
                    o.pop(lhs[2], None)
                else: o[lhs[2]] = v
            elif lhs[0] == "idx":
                c = self.ev(lhs[1], env, this); i = self.ev(lhs[2], env, this)
                if isinstance(c, dict) and isinstance(i, str):
                    if v is UNDEF: c.pop(i, None)
                    else: c[i] = v
                    return
                if not isinstance(c, list): raise FourDError("index sur non-collection")
                i = int(i)
                while len(c) <= i: c.append(None)
                c[i] = v
            else: raise FourDError(f"lhs {lhs}")
        elif k == "expr": self.ev(s[1], env, this)
        elif k == "if":
            _, c, a, b = s
            cv = self.ev(c, env, this)
            self.run(a if (False if cv is UNDEF else truthy_bool(cv, "If")) else b, env, this)
        elif k == "case":
            _, branches, els = s
            for c, body in branches:
                cv = self.ev(c, env, this)
                if cv is not UNDEF and truthy_bool(cv, "Case"):
                    self.run(body, env, this); return
            self.run(els, env, this)
        elif k == "for":
            _, v, a, b, body = s
            start = self.ev(a, env, this); end = self.ev(b, env, this)
            self.setvar(env, v, start); i = start
            try:
                while i <= end:
                    self.setvar(env, v, i); self.run(body, env, this); i = env[v] + 1
            except Break: pass
        elif k == "foreach":
            _, v, c, body = s
            col = self.ev(c, env, this)
            if not isinstance(col, list): raise FourDError("For each sur non-collection")
            try:
                for el in list(col): self.setvar(env, v, el); self.run(body, env, this)
            except Break: pass
        elif k == "while":
            _, c, body = s
            n = 0
            try:
                while truthy_bool(self.ev(c, env, this), "While"):
                    n += 1
                    if n > 100000: raise FourDError("boucle infinie")
                    self.run(body, env, this)
            except Break: pass
        elif k == "return": raise Return(self.ev(s[1], env, this) if s[1] else UNDEF)
        elif k == "break": raise Break()
        else: raise FourDError(k)
    def ev(self, e, env, this):
        k = e[0]
        if k == "lit": return e[1]
        if k == "var":
            if e[1] not in env["__types__"]: raise FourDError(f"variable non déclarée {e[1]}")
            return env[e[1]]
        if k == "this": return this
        if k == "cs": return CS
        if k == "obj": return {key: self.ev(v, env, this) for key, v in e[1] if self.ev(v, env, this) is not UNDEF}
        if k == "col": return [self.ev(v, env, this) for v in e[1]]
        if k == "prop":
            o = self.ev(e[1], env, this)
            if isinstance(o, list) and e[2] == "length": return float(len(o))
            if isinstance(o, dict): return o.get(e[2], UNDEF)
            if o is UNDEF or o is None: return UNDEF
            raise FourDError(f"propriété {e[2]} sur {o!r}")
        if k == "idx":
            c = self.ev(e[1], env, this); i = self.ev(e[2], env, this)
            if isinstance(c, dict) and isinstance(i, str): return c.get(i, UNDEF)
            if not isinstance(c, list): raise FourDError("index sur non-collection")
            if not isnum(i) or i < 0 or int(i) >= len(c): raise FourDError(f"index hors limites {i} / {len(c)}")
            return c[int(i)]
        if k == "call":
            o = self.ev(e[1], env, this); args = [self.ev(a, env, this) for a in e[3]]; m = e[2]
            if o is this and m.lower() in self.k.funcs: return self.call(this, m.lower(), args)
            if isinstance(o, ClassRef) and m == "new": return o.interp.new(*args)
            if isinstance(o, dict) and id(o) in INSTANCES: return INSTANCES[id(o)].call(o, m.lower(), args)
            if isinstance(o, list):
                if m == "push": o.extend(args); return o
                if m == "insert": o.insert(int(args[0]), args[1]); return o
                if m == "sort": o.sort(); return o
                if m == "copy": return copy.deepcopy(o)
                if m == "concat":
                    out = list(o)
                    for x in args: out.extend(x) if isinstance(x, list) else out.append(x)
                    return out
            raise FourDError(f"méthode inconnue {m}")
        if k == "fn" and e[1] in OUTCMDS:
            vals = [self.ev(a, env, this) for a in e[2]]
            outs = OUTCMDS[e[1]](*vals)
            for a, v in zip(e[2][len(e[2]) - len(outs):], outs): self.setvar(env, a[1], float(v))
            return UNDEF
        if k == "fn" and e[1] in EXTFN: return EXTFN[e[1]](*[self.ev(a, env, this) for a in e[2]])
        if k == "fn":
            n = e[1]; args = [self.ev(a, env, this) for a in e[2]]
            if n == "num":
                v = args[0]
                if v is UNDEF or v is None: return 0.0
                if isinstance(v, bool): return 1.0 if v else 0.0
                if isnum(v): return v
                if isinstance(v, str):
                    if len(args) > 1 and args[1] != ".": raise FourDError("Num: séparateur non géré")
                    if not re.fullmatch(r"-?\d+(\.\d+)?", v.strip()):
                        raise FourDError(f"Num({v!r}) : texte non numérique, résultat 4D incertain")
                    return float(v)
                raise FourDError("Num")
            if n == "length": return float(len(args[0]))
            if n == "string" and len(args) == 1:   # clé de mémo uniquement : format exact sans importance
                v = args[0]
                if isinstance(v, bool): return "True" if v else "False"
                if isnum(v): return f"{v:.15g}"
                if isinstance(v, str): return v
                raise FourDError("String")
            if n == "substring":
                st = int(args[1]) - 1; ln = int(args[2]) if len(args) > 2 else len(args[0])
                return args[0][max(st, 0):max(st, 0) + ln]
            if n == "abs": return abs(self.num(args[0]))
            if n == "not": return not truthy_bool(args[0], "Not")
            if n == "round": return float(round(self.num(args[0]), int(args[1])))
            if n == "value type":
                v = args[0]
                if v is UNDEF: return 5.0
                if v is None: return 255.0
                if isinstance(v, bool): return 6.0
                if isnum(v): return 1.0
                if isinstance(v, str): return 2.0
                if isinstance(v, dict): return 38.0
                if isinstance(v, list): return 42.0
            raise FourDError(f"fonction inconnue {n}")
        if k == "neg": return -self.num(self.ev(e[1], env, this))
        if k == "tern":
            c = self.ev(e[1], env, this)
            return self.ev(e[2] if (c is not UNDEF and truthy_bool(c, "?:")) else e[3], env, this)
        if k == "bin":
            op = e[1]; a = self.ev(e[2], env, this)
            if op == "&&":
                return a if not self.truthy(a) else self.ev(e[3], env, this)
            if op == "||":
                return a if self.truthy(a) else self.ev(e[3], env, this)
            b = self.ev(e[3], env, this)
            if op in ("=", "#"):
                nulls = (UNDEF, None)
                an = any(a is x for x in nulls); bn = any(b is x for x in nulls)
                if an or bn: r = an and bn
                elif isinstance(a, (dict, list)) or isinstance(b, (dict, list)): r = a is b
                else:
                    if type(a) != type(b): raise FourDError(f"comparaison de types différents {a!r} {op} {b!r}")
                    r = (a.lower() == b.lower()) if isinstance(a, str) else (a == b)
                return r if op == "=" else not r
            if op in ("&", "|"):
                truthy_bool(a, op); truthy_bool(b, op)
                return (a and b) if op == "&" else (a or b)
            if op in ("<", ">", "<=", ">="):
                a = self.num(a); b = self.num(b)
                return {"<": a < b, ">": a > b, "<=": a <= b, ">=": a >= b}[op]
            if op == "+" and isinstance(a, str) and isinstance(b, str): return a + b
            a = self.num(a); b = self.num(b)
            if op == "+": return a + b
            if op == "-": return a - b
            if op == "*": return a * b
            if op == "/":
                if b == 0: raise FourDError("division par zéro")
                return a / b
        raise FourDError(f"expr {e}")
    def num(self, v):
        if not isnum(v): raise FourDError(f"nombre attendu, reçu {v!r}")
        return v
    def truthy(self, v):
        return not (v is UNDEF or v is None or v is False or v == 0.0 or v == "")

def from_json(v):
    if isinstance(v, bool) or v is None or isinstance(v, str): return v
    if isinstance(v, (int, float)): return float(v)
    if isinstance(v, list): return [from_json(x) for x in v]
    return {k: from_json(x) for k, x in v.items()}
