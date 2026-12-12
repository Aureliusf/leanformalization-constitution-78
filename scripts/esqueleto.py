#!/usr/bin/env python3
"""Emit the coverage skeleton for each rules module.

  scripts/esqueleto.py

Writes `CE78/Reglas/<Nombre>.lean` with a `cubiertos` list that mentions every
apartado of the corresponding Título, marked `pendiente`. Existing files are
left alone: once a module has content, the author owns it.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXTO = ROOT / "CE78" / "Texto"
OUT = ROOT / "CE78" / "Reglas"

# Título module -> rules module
MAP = {
    "Preambulo": "Preambulo",
    "TituloPreliminar": "Preliminar",
    "TituloI": "Derechos",
    "TituloII": "Corona",
    "TituloIII": "Cortes",
    "TituloIV": "Gobierno",
    "TituloV": "Relaciones",
    "TituloVI": "Justicia",
    "TituloVII": "Hacienda",
    "TituloVIII": "Territorio",
    "TituloIX": "TribunalConstitucional",
    "TituloX": "Reforma",
    "Disposiciones": "Disposiciones",
}


def apartados(modulo: str) -> list[str]:
    text = (TEXTO / f"{modulo}.lean").read_text()
    out = []
    for line in text.splitlines():
        if line.startswith("def a") and " : Apartado :=" in line:
            out.append(line.split()[1])
        elif line.startswith("def preambulo") and " : Apartado :=" in line:
            out.append(line.split()[1])
    return out


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    for texto_mod, reglas_mod in MAP.items():
        path = OUT / f"{reglas_mod}.lean"
        if path.exists():
            print(f"skip {path} (exists)")
            continue
        names = apartados(texto_mod)
        body = "\n".join(
            f"  , {texto_mod}.{n}.pendiente" if i else f"  [ {texto_mod}.{n}.pendiente"
            for i, n in enumerate(names))
        content = f"""import CE78.Constitucion
import CE78.Texto

/-!
# Reglas de {texto_mod}

Cobertura y formalización del título. Cada apartado del catálogo aparece una
vez en `cubiertos`: los formalizados apuntan a su definición o teorema y los
declarativos explican por qué no se modelan.
-/

namespace CE78.Reglas.{reglas_mod}

open CE78 CE78.Texto

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
{body} ]

end CE78.Reglas.{reglas_mod}
"""
        path.write_text(content)
        print(f"wrote {path} ({len(names)} apartados)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
