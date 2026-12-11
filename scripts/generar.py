#!/usr/bin/env python3
"""Generate CE78/Texto/*.lean from the vendored BOE XML.

One Lean module per Título (plus preamble and disposiciones). Every apartado of
the text in force becomes a `def` whose docstring is the literal text and whose
value records its `Ref` and its `Estado` of formalization.

Statuses come from `scripts/estados.json`:

  {
    "por_defecto": "declarativo",
    "formalizados": [1, 8, 66, 68, ...],
    "declarativos": [10, 14, ...],
    "por_apartado": {"a20": {"1a": "declarativo"}}
  }

A block listed in `formalizados` gets `formalizado` for all its apartados
unless overridden. Everything else gets `por_defecto`.

Usage: scripts/generar.py [--check]
"""
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
XML = RAIZ / "source" / "BOE-A-1978-31229.xml"
DESTINO = RAIZ / "CE78" / "Texto"
ESTADOS = Path(__file__).resolve().parent / "estados.json"

# id de encabezado -> (nombre del módulo, comentario)
TITULOS = {
    "tpreliminar": ("Preliminar", "Título preliminar"),
    "ti": ("TituloI", "Título I. De los derechos y deberes fundamentales"),
    "tii": ("TituloII", "Título II. De la Corona"),
    "tiii": ("TituloIII", "Título III. De las Cortes Generales"),
    "tiv": ("TituloIV", "Título IV. Del Gobierno y de la Administración"),
    "tv": ("TituloV", "Título V. De las relaciones entre el Gobierno y las Cortes Generales"),
    "tvi": ("TituloVI", "Título VI. Del Poder Judicial"),
    "tvii": ("TituloVII", "Título VII. Economía y Hacienda"),
    "tviii": ("TituloVIII", "Título VIII. De la organización territorial del Estado"),
    "tix": ("TituloIX", "Título IX. Del Tribunal Constitucional"),
    "tx": ("TituloX", "Título X. De la reforma constitucional"),
}

ETIQUETA_RE = [
    (re.compile(r"^(\d+)\.ª\s"), lambda m: f"{m.group(1)}a"),
    (re.compile(r"^(\d+)\.\s"), lambda m: m.group(1)),
    (re.compile(r"^([a-z])\)\s"), lambda m: m.group(1)),
    (re.compile(r"^([a-z])\.\s"), lambda m: m.group(1)),
]


def cargar_estados():
    if ESTADOS.exists():
        return json.loads(ESTADOS.read_text())
    return {"por_defecto": "declarativo", "formalizados": [], "por_apartado": {}}


def estado_de(cfg, block_id, etiqueta):
    clave = etiqueta or "unico"
    por_apartado = cfg.get("por_apartado", {}).get(block_id, {})
    # Artículos formalizados sólo en parte: lo no enumerado queda declarativo.
    if block_id in set(cfg.get("parciales", [])):
        return por_apartado.get(clave, "declarativo")
    if clave in por_apartado:
        return por_apartado[clave]
    if block_id in set(cfg.get("formalizados", [])):
        return "formalizado"
    if block_id in set(cfg.get("declarativos", [])):
        return "declarativo"
    return cfg.get("por_defecto", "declarativo")


def escapar(texto):
    """Sanitize text so it can live inside a Lean docstring."""
    return texto.replace("-/", "- /").replace("\n", " ").strip()


def partir_apartados(parrafos):
    """Split the <p> elements of one version into (etiqueta, texto) apartados."""
    res = []
    for texto in parrafos:
        etiqueta = None
        resto = texto
        for patron, f in ETIQUETA_RE:
            m = patron.match(texto)
            if m:
                etiqueta = f(m)
                resto = texto[m.end():]
                break
        if etiqueta is None and res and res[-1][0] is not None:
            # Continuation of the previous numbered apartado.
            etiqueta, anterior = res[-1]
            res[-1] = (etiqueta, anterior + " " + texto)
        else:
            res.append((etiqueta, resto))
    return res


def identificador(block_id, etiqueta, usados):
    base = re.sub(r"[^A-Za-z0-9_]", "_", block_id)
    if etiqueta is not None:
        base += "_" + re.sub(r"[^A-Za-z0-9_]", "_", etiqueta)
    nombre = base
    n = 2
    while nombre in usados:
        nombre = f"{base}_{n}"
        n += 1
    usados.add(nombre)
    return nombre


ORDINALES = {"primera": 1, "segunda": 2, "tercera": 3, "cuarta": 4, "quinta": 5,
             "sexta": 6, "septima": 7, "séptima": 7, "octava": 8, "novena": 9}


def ref_de(block_id, titulo):
    if block_id == "preambulo":
        return ".preambulo"
    if re.fullmatch(r"a\d+", block_id):
        return f".articulo {block_id[1:]}"
    if block_id == "dd":
        return ".derogatoria"
    if block_id == "df":
        return ".final"
    t = (titulo or "").lower()
    n = next((v for k, v in ORDINALES.items() if k in t), 1)
    if "adicional" in t:
        return f".adicional {n}"
    if "transitoria" in t:
        return f".transitoria {n}"
    return ".preambulo"


def main():
    comprobar = "--check" in sys.argv
    cfg = cargar_estados()
    root = ET.parse(XML).getroot()

    # Group blocks in document order under the current Título.
    grupos = {"preambulo": [], "disposiciones": []}
    orden = ["preambulo"]
    actual = None
    vistos = set()
    for b in root.iter("bloque"):
        tipo = b.get("tipo")
        bid = b.get("id")
        if tipo == "encabezado":
            if bid in TITULOS:
                actual = TITULOS[bid][0]
                orden.append(actual)
                grupos[actual] = []
            continue
        if tipo not in ("precepto", "preambulo"):
            continue
        if bid == "preambulo":
            grupos["preambulo"].append(b)
            continue
        if actual is None:
            continue
        # After Título X, non-article preceptos are disposiciones.
        if actual == "TituloX" and not re.fullmatch(r"a\d+", bid):
            grupos["disposiciones"].append(b)
        else:
            grupos[actual].append(b)

    DESTINO.mkdir(parents=True, exist_ok=True)
    pendientes = []
    for nombre in orden + ["disposiciones"]:
        bloques = grupos.get(nombre, [])
        if not bloques:
            continue
        lineas = []
        comentario = "Disposiciones adicionales, transitorias, derogatoria y final" \
            if nombre == "disposiciones" else (
                "Preámbulo" if nombre == "preambulo" else
                next((v[1] for v in TITULOS.values() if v[0] == nombre), nombre))
        lineas.append("import CE78.Nucleo")
        lineas.append("")
        lineas.append("/-!")
        lineas.append(f"# {comentario}")
        lineas.append("")
        lineas.append("Texto en vigor transcrito de `source/BOE-A-1978-31229.xml`.")
        lineas.append("Cada apartado declara su estado de formalización en `Nucleo`.")
        lineas.append("Generado por `scripts/generar.py`; no editar a mano.")
        lineas.append("-/")
        lineas.append("")
        lineas.append(f"namespace CE78.Texto.{nombre}")
        usados = set()
        for b in bloques:
            bid = b.get("id")
            titulo = b.get("titulo")
            v = b.findall("version")[-1]
            parrafos = []
            for p in v.iter("p"):
                cls = p.get("class", "")
                if cls == "articulo" or cls.startswith("nota_pie"):
                    continue
                texto = "".join(p.itertext()).strip()
                if texto:
                    parrafos.append(texto)
            if not parrafos:
                continue
            for etiqueta, texto in partir_apartados(parrafos):
                estado = estado_de(cfg, bid, etiqueta)
                if estado == "pendiente":
                    pendientes.append((bid, etiqueta))
                ident = identificador(bid, etiqueta, usados)
                ref = ref_de(bid, titulo)
                etq = f'some "{etiqueta}"' if etiqueta is not None else "none"
                cabecera = titulo or "Preámbulo"
                if etiqueta is not None:
                    cabecera += f".{etiqueta}"
                lineas.append(f"/-- {cabecera}")
                lineas.append("")
                lineas.append(escapar(texto))
                lineas.append("")
                lineas.append(f"Estado: {estado}. -/")
                lineas.append(f"def {ident} : Apartado := ⟨{ref}, {etq}, .{estado}⟩")
                lineas.append("")
        lineas.append(f"end CE78.Texto.{nombre}")
        lineas.append("")
        contenido = "\n".join(lineas)
        destino = DESTINO / f"{nombre}.lean"
        if comprobar:
            if not destino.exists() or destino.read_text() != contenido:
                print(f"desactualizado: {destino}")
                return 1
        else:
            destino.write_text(contenido)
            print(f"escrito {destino.relative_to(RAIZ)} ({len(bloques)} preceptos)")

    if pendientes:
        print(f"{len(pendientes)} apartados pendientes", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
