# Auto-tests de l'interpréteur mini4d : il doit reproduire les pièges connus de 4D.
import mini4d as m, tempfile, os
def run(body, fn="f"):
    src = "Class constructor()\nFunction f() : Variant\n" + body + "\n"
    p = tempfile.mktemp(suffix=".4dm"); open(p, "w").write(src)
    ip = m.Interp(m.Klass(p)); return ip.call(ip.new(), fn, [])
assert run("return 3+4*5") == 35            # précédence stricte gauche→droite
assert run("return 3+(4*5)") == 23
try: run("var $i : Integer:=1\nvar $n : Integer:=5\nreturn $n>1+$i"); raise SystemExit("aurait dû échouer")
except m.FourDError: pass                   # ($n>1)+$i : Booléen + Nombre -> erreur
assert run("var $o : Object:={}\nreturn $o.missing=Null") is True
assert run("var $c : Collection:=[1; 2]\nreturn $c[0]") == 1
assert run("var $o : Object:={Name: 1; name: 2}\nreturn $o.Name") == 1   # propriétés sensibles à la casse
print("mini4d : auto-tests OK")
