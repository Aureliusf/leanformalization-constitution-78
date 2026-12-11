<img src="assets/icon.svg" width="64" height="64" alt="">

# LeanFormalization-Constitution-78

A Lean 4 formalization of the Constitución Española de 1978. See
[SCOPE.md](SCOPE.md) for what is modelled and the roadmap, and
[source/](source/) for the official text it is checked against.

## Build

The Nix shell provides `elan`; `elan` installs the Lean version pinned in
`lean-toolchain`.

```sh
nix-shell --run 'lake build'   # local
scripts/boat                     # on a Boat sandbox
scripts/boat lake env lean X.lean  # any command, remotely
```

CI runs on Boat (`runs-on: boat`).

## Checker

`lake exe ce78 comprobar` reports, for every test amendment, the reform
procedure it needs under the current text, the invariants it breaks or gains,
and the articles it touches. `lake exe ce78 comprobar <nombre>` checks one.

## Layout

| Path | Content |
|---|---|
| `CE78/Nucleo.lean` | Shared types: apartados, mayorías, votaciones, alcance |
| `CE78/Texto/*.lean` | Every apartado of the text in force, with its status (generated) |
| `CE78/Preliminar.lean` | Título preliminar (arts. 1–9) |
| `CE78/Corona.lean` | Título II: sucesión, Regencia, funciones del Rey |
| `CE78/Cortes.lean` | Título III, cap. 1: Congreso, Senado, funcionamiento |
| `CE78/Legislativo.lean` | Título III, cap. 2: ley orgánica, delegación, decreto-ley |
| `CE78/Gobierno.lean` | Títulos IV y V: investidura, censura, estados |
| `CE78/Justicia.lean` | Título VI: poder judicial, CGPJ, Fiscal, Jurado |
| `CE78/Economia.lean` | Título VII: tributos, Presupuestos, estabilidad |
| `CE78/Territorio.lean` | Título VIII: municipios, CCAA, competencias |
| `CE78/TribunalConstitucional.lean` | Título IX: composición y competencias |
| `CE78/Derechos.lean` | Título I: niveles de protección (arts. 53, 55, 81) |
| `CE78/Reforma.lean` | Título X: procedimientos de reforma |
| `CE78/Constitucion.lean` | The constitution as data and its structural invariants |
| `CE78/Coherencia.lean` | Kernel-checked catalogue of conflicts, ambiguities and arithmetic cross-checks |
| `CE78/Enmiendas/Base.lean` | Amendments as typed `Cambio`s, scope derived from them |
| `CE78/Enmiendas/Prueba.lean` | Test amendments |
| `CE78/Comprobador.lean`, `Main.lean` | The `ce78` checker |
| `source/BOE-A-1978-31229.xml` | Consolidated text from the BOE open data API |
| `scripts/texto` | Prints the text in force of any precepto |
| `scripts/generar.py` | Regenerates `CE78/Texto/` from the XML and `scripts/estados.json` |
| `scripts/estados.json` | Per-apartado formalization status |
| `scripts/cobertura.py` | Checks every `formalizado` article is cited by a hand-written module |
| `scripts/boat` | Remote builds on Boat sandboxes |
| `AGENTS.md` | Conventions and tools for coding agents |
| `SCOPE.md` | Goal, architecture, phases |
