#!/usr/bin/env python3
"""Generate the Lean text catalogue from the vendored BOE XML.

  scripts/generar.py          # writes CE78/Texto/*.lean and CE78/Texto.lean
  scripts/generar.py --check  # fails if the generated files are stale

Every paragraph of constitutional text in force becomes one `Apartado` with a
stable numeric `id`, a human `ref` (``66.1``, ``70.1.a)``, ``148.1.3.ª``) and
the literal wording. BOE editorial notes (`nota_pie`) are not constitutional
text and are skipped. One module per Título; the `id` is global and follows
document order, so it never changes while the source stays the same.
"""
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
XML = ROOT / "source" / "BOE-A-1978-31229.xml"
OUT = ROOT / "CE78" / "Texto"

TITULOS = {
    "tpreliminar": ("TituloPreliminar", "Título preliminar"),
    "ti": ("TituloI", "Título I. De los derechos y deberes fundamentales"),
    "tii": ("TituloII", "Título II. De la Corona"),
    "tiii": ("TituloIII", "Título III. De las Cortes Generales"),
    "tiv": ("TituloIV", "Título IV. Del Gobierno y de la Administración"),
    "tv": ("TituloV", "Título V. De las relaciones entre el Gobierno y las Cortes Generales"),
    "tvi": ("TituloVI", "Título VI. Del Poder Judicial"),
    "tvii": ("TituloVII", "Título VII. Economía y Hacienda"),
    "tviii": ("TituloVIII", "Título VIII. De la Organización Territorial del Estado"),
    "tix": ("TituloIX", "Título IX. Del Tribunal Constitucional"),
    "tx": ("TituloX", "Título X. De la reforma constitucional"),
}
HEADING = {v[0]: v[1] for v in TITULOS.values()}
HEADING["Preambulo"] = "Preámbulo"
HEADING["Disposiciones"] = "Disposiciones adicionales, transitorias, derogatoria y final"

NUMBERED = re.compile(r"^(\d+)\.(?!\s*[ºª])\s+")
ORDINAL = re.compile(r"^(\d+)\.\s*([ºª])\s+")
LETTER = re.compile(r"^([a-z])\)\s+")
ARTICLE = re.compile(r"^Artículo\s+(\d+)$")


def lean_string(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def ident(ref: str) -> str:
    base = "a" + re.sub(r"[^0-9A-Za-z]+", "_", ref).strip("_")
    return re.sub(r"_+", "_", base)


def paragraphs(version) -> list[str]:
    out = []
    for p in version.iter("p"):
        cls = p.get("class", "")
        if cls == "articulo" or cls.startswith("nota_pie"):
            continue
        text = " ".join("".join(p.itertext()).split())
        if text:
            out.append(text)
    return out


def refs(texts: list[str], art: str | None) -> list[str]:
    result: list[str] = []
    number: str | None = None
    seen_sub = False
    cont = 0
    for t in texts:
        m = NUMBERED.match(t)
        if m:
            number, seen_sub, cont = m.group(1), False, 1
            result.append(f"{art}.{number}")
            continue
        m = ORDINAL.match(t)
        if m:
            seen_sub = True
            result.append(f"{art}.{number}.{m.group(1)}.{m.group(2)}")
            continue
        m = LETTER.match(t)
        if m:
            seen_sub = True
            result.append(f"{art}.{number}.{m.group(1)})" if number
                          else f"{art}.{m.group(1)})")
            continue
        if number is None:
            cont += 1
            result.append(art if cont == 1 else f"{art}.¶{cont}")
        else:
            cont += 1
            result.append(f"{art}.{number}" if cont == 1 and not seen_sub
                          else f"{art}.{number}.¶{cont}")
    return result


def entries(bloques) -> list[tuple[str, str, str]]:
    """(identifier, ref, text) for every apartado of a group."""
    out = []
    for b in bloques:
        version = b.findall("version")[-1]
        title = b.get("titulo") or "Preámbulo"
        m = ARTICLE.match(title)
        art = m.group(1) if m else None
        texts = paragraphs(version)
        if art is None:
            # Disposiciones and preamble: the block id is the article slot.
            disp = b.get("id")
            labels = [disp] if len(texts) == 1 else [f"{disp}.¶{i + 1}"
                                                    for i in range(len(texts))]
        else:
            labels = refs(texts, art)
        for ref, text in zip(labels, texts):
            out.append((ident(ref), ref, text))
    return out


def main() -> int:
    root = ET.parse(XML).getroot()
    groups: dict[str, list] = {}
    order: list[str] = []
    current: str | None = None
    for b in root.iter("bloque"):
        kind, bid = b.get("tipo"), b.get("id")
        if kind == "preambulo":
            current = "Preambulo"
        elif kind == "encabezado":
            if bid in TITULOS:
                current = TITULOS[bid][0]
            continue
        elif kind != "precepto":
            continue
        elif bid is None or not re.fullmatch(r"a\d+", bid):
            current = "Disposiciones"
        if current not in groups:
            groups[current] = []
            order.append(current)
        groups[current].append(b)
    for last in ("Preambulo", "Disposiciones"):
        if last in groups:
            order.remove(last)
            order.append(last)

    files: dict[str, str] = {}
    next_id = 1
    for name in order:
        lines = [
            "import CE78.Texto.Basico", "",
            "/-!", f"# {HEADING.get(name, 'Disposiciones')}", "",
            "Catálogo literal generado por `scripts/generar.py` a partir de",
            "`source/BOE-A-1978-31229.xml`. No editar a mano.", "-/",
            "", f"namespace CE78.Texto.{name}", "",
            "open CE78.Texto", "",
        ]
        names: list[str] = []
        block_lines: list[str] = []
        used: set[str] = set()
        for b in groups[name]:
            title = b.get("titulo") or "Preámbulo"
            block_lines += ["", f"/-! ## {title} -/"]
            for ident_, ref, text in entries([b]):
                cand, n = ident_, 2
                while cand in used:
                    cand, n = f"{ident_}_{n}", n + 1
                used.add(cand)
                ident_ = cand
                names.append(ident_)
                block_lines += ["", f"/-- `{ref}` -/",
                                f"def {ident_} : Apartado :=",
                                f"  {{ id := {next_id}, ref := {lean_string(ref)},",
                                f"    texto := {lean_string(text)} }}"]
                next_id += 1
        lines += block_lines
        lines += ["", "/-- Todos los apartados de este módulo. -/",
                  "def apartados : List Apartado := [",
                  "  " + ", ".join(names), "]", "", f"end CE78.Texto.{name}", ""]
        files[f"{name}.lean"] = "\n".join(lines)

    imports = "\n".join(f"import CE78.Texto.{n}" for n in order)
    parts = " ++ ".join(f"{n}.apartados" for n in order)
    files["../Texto.lean"] = (
        f"{imports}\n\n/-!\n# Catálogo completo del texto constitucional en vigor\n\n"
        "Generado por `scripts/generar.py`. No editar a mano.\n-/"
        "\nnamespace CE78.Texto\n\n"
        f"def todos : List Apartado := {parts}\n\n"
        "def ids : List Nat := todos.map (·.id)\n\n"
        "def refs : List String := todos.map (·.ref)\n\n"
        "end CE78.Texto\n"
    )

    OUT.mkdir(parents=True, exist_ok=True)
    stale = []
    for rel, content in files.items():
        path = (OUT / rel).resolve()
        if not path.exists() or path.read_text() != content:
            stale.append(path)
            if "--check" not in sys.argv:
                path.write_text(content)
    if "--check" in sys.argv and stale:
        print("generated files are stale:", *stale, sep="\n  ", file=sys.stderr)
        return 1
    if "--check" not in sys.argv:
        total = next_id - 1
        print(f"wrote {len(files)} files, {total} apartados")
    return 0


if __name__ == "__main__":
    sys.exit(main())
