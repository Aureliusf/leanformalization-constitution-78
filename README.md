<img src="assets/icon.svg" width="64" alt="">

# LeanFormalization-Constitution-78

An executable checker for the **Constitución Española de 1978**, written in
Lean 4, with the text in force ported paragraph by paragraph and proofs behind
the institutional rules. See [SCOPE.md](SCOPE.md) for the architecture and
[source/](source/) for the official text it is checked against.

## What it does

- **Text coverage.** The 169 articles, the preamble and the 15 disposiciones
  (184 precepto blocks) are in the catalogue: 570 apartados, each one either
  modelled by a Lean definition or theorem, or explicitly marked as declarative
  with a reason. `lake exe ce78 cobertura` proves that nothing is missing and
  `lake exe ce78 consistencia` runs 22 cross-article checks.
- **Constitution as data.** Compositions, majorities, deadlines, protected
  parts and the rights table live in `CE78.Constitucion.vigente`, so an
  amendment is a value edit rather than a code change.
- **Amendment checker.** `lake exe ce78 comprobar` applies an `Enmienda`,
  reports the procedure it needs under the current text (art. 167 or 168),
  which invariants it breaks or restores, and which articles it contradicts.
- **Proofs only.** Every theorem rests on `propext`, `Quot.sound` and
  `Classical.choice`; no `sorry`, no `native_decide`, no extra axioms.

## Build and run

The Nix shell provides `elan`, which installs the Lean version pinned in
`lean-toolchain`.

```sh
nix-shell --run 'lake build'                    # local
scripts/boat                                    # on a Boat sandbox

lake exe ce78 cobertura                         # coverage report
lake exe ce78 enmiendas                         # list amendments
lake exe ce78 comprobar                         # check every amendment
lake exe ce78 comprobar art14-protegido         # check one
```

CI runs on Boat (`runs-on: boat`).

## Layout

| Path | Content |
|---|---|
| `CE78/Basico.lean` | Votes, majorities, chambers, deadlines |
| `CE78/Constitucion.lean` | The constitution as a value: `vigente` |
| `CE78/Texto/` | Literal catalogue, generated from the BOE XML |
| `CE78/Reglas/` | One module per Título: rules, theorems, coverage |
| `CE78/Reforma.lean` | Amendment type and arts. 167–168 procedures |
| `CE78/Invariantes.lean` | Decidable invariants and their proof for `vigente` |
| `CE78/Consistencia.lean` | Cross-article checks, proved for `vigente` |
| `CE78/Checker.lean` | Amendment report |
| `CE78/Enmiendas/` | Example amendments |
| `source/BOE-A-1978-31229.xml` | Consolidated text from the BOE open data API |
| `scripts/texto` | Prints the text in force of any precepto |
| `scripts/generar.py` | Regenerates `CE78/Texto/` from the XML |
| `scripts/esqueleto.py` | Emits the coverage skeleton for a new Título |
| `scripts/boat` | Remote builds on Boat sandboxes |
| `AGENTS.md` | Conventions and tools for coding agents |
| `SCOPE.md` | Goal, architecture, phases |

## The text

`source/BOE-A-1978-31229.xml` is the only source of constitutional text: the
BOE consolidated text retrieved 2026-12-10, including the 2024 reform of
art. 49 and the 2026 reform of art. 69. Earlier wordings are ignored. Each
`<bloque>` becomes one or more `Apartado`s with a stable global `id`, a human
`ref` (`66.1`, `70.1.a)`, `148.1.3.ª`) and the literal wording; BOE editorial
notes are excluded.

The generated modules are checked in and never edited by hand:

```sh
scripts/generar.py          # regenerate
scripts/generar.py --check  # fail if stale
```
