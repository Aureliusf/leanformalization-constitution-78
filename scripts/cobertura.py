#!/usr/bin/env python3
"""Check that every article marked `formalizado` is mentioned by a hand-written module.

Reads `scripts/estados.json` and the Lean files under `CE78/` except the generated
`CE78/Texto/`. Mentions are counted from docstrings and comments such as
`Art. 168.1`, `arts. 117 a 127`, `artículos 39 a 52`.

Exit code 1 if some formalized article is never mentioned.
"""
import json
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
ESTADOS = Path(__file__).resolve().parent / "estados.json"

PATRON = re.compile(r"art[íi]culos?|arts?\.", re.IGNORECASE)
NUMERO = re.compile(r"(\d+)(?:\s*(?:a|y|,|–|-|al)\s*(\d+))?")


def mencionados(texto):
    encontrados = set()
    for m in PATRON.finditer(texto):
        resto = texto[m.end():m.end() + 120]
        # Corta en el final de la frase para no arrastrar números ajenos.
        resto = re.split(r"[.;:()]\s", resto)[0]
        for n in NUMERO.finditer(resto):
            # Un rango ("arts. 117 a 127") no acredita cada artículo por
            # separado: sólo cuenta la mención individual.
            if n.group(2):
                continue
            lo = int(n.group(1))
            if 1 <= lo <= 169:
                encontrados.add(lo)
    return encontrados


def main():
    cfg = json.loads(ESTADOS.read_text())
    formalizados = {b for b in cfg.get("formalizados", []) if b.startswith("a") and b[1:].isdigit()}
    menciona = set()
    for f in sorted((RAIZ / "CE78").rglob("*.lean")):
        if "Texto" in f.parts:
            continue
        menciona |= mencionados(f.read_text())

    faltan = sorted((int(b[1:]) for b in formalizados if int(b[1:]) not in menciona))
    total = len(formalizados)
    print(f"{total - len(faltan)}/{total} artículos formalizados aparecen en un módulo escrito a mano")
    if faltan:
        print("sin mención:", ", ".join(str(n) for n in faltan))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
