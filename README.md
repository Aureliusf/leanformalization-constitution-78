<img src="assets/icon.svg" width="64" height="64" alt="">

# LeanFormalization-Constitution-78

An executable checker for the Constitución Española de 1978, written in Lean 4
with proofs behind it. Every apartado of the text in force (169 articles, the
preamble and the 15 disposiciones: 426 apartados) is either formalized as
rules with theorems or marked declarative with a reason. See
[SCOPE.md](SCOPE.md) for the architecture and [source/](source/) for the
official text it is checked against.

## Use

```sh
nix-shell                              # elan, lake, python3
lake build                             # check every proof
lake exe ce78 cobertura                # apartados formalized, declarative, pending
lake exe ce78 invariantes              # evaluate every invariant on the text in force
lake exe ce78 enmiendas                # list the registered amendments
lake exe ce78 comprobar art14-protegido
lake exe ce78 comprobar --todas
scripts/comprueba                      # everything CI runs
scripts/boat scripts/comprueba         # the same on a Boat sandbox
```

`ce78 comprobar` reports, for an amendment: the reform procedure it needs
under the current text (art. 167 or 168), whether the referendum is
mandatory, the invariants it breaks or gains, and the apartados it
contradicts:

```
Enmienda: congreso-40
Procedimiento: ordinario (art. 167)
Referéndum: solo si lo pide 1/10 de los miembros de una Cámara (art. 167.3)
Invariantes que rompe:
  - recurso_de_minoria: Los Diputados y Senadores que pueden recurrir ante el Tribunal Constitucional son una minoría alcanzable de su Cámara. [Art. 162.1, Art. 68.1, Art. 69.2]
Apartados que contradice: Art. 162.1, Art. 68.1, Art. 69.2
```

To check a new amendment, define an `Enmienda` in a module under
`CE78/Enmiendas/` and add it to `todas` in `CE78/Enmiendas.lean`.

CI runs on Boat (`runs-on: boat`).

## Layout

| Path | Content |
|---|---|
| `CE78/Base.lean` | Shared types: references, votes and majorities, deadlines, organs, coverage, invariants |
| `CE78/Texto.lean` | Generated: the wording in force of every apartado, as Lean data |
| `CE78/Preliminar.lean` | Título preliminar (arts. 1-9) |
| `CE78/TituloI.lean` | Rights and duties (arts. 10-55): legal status under arts. 53, 54 and 55 |
| `CE78/TituloII.lean` | The Crown (arts. 56-65): succession order, regency, countersignature |
| `CE78/TituloIII/` | Cortes Generales: `Camaras` (66-80), `Leyes` (81-92), `Tratados` (93-96) |
| `CE78/TituloIV.lean` | Government (arts. 97-107): investiture as a state machine |
| `CE78/TituloV.lean` | Government and Cortes (arts. 108-116): confidence, censure, dissolution, states of emergency |
| `CE78/TituloVI.lean` | Judiciary (arts. 117-127) |
| `CE78/TituloVII.lean` | Economy and budget (arts. 128-136) |
| `CE78/TituloVIII/` | Territory: `Organizacion` (137-147), `Competencias` (148-158) |
| `CE78/TituloIX.lean` | Tribunal Constitucional (arts. 159-165) |
| `CE78/TituloX.lean` | Constitutional reform (arts. 166-169); the reference module |
| `CE78/Disposiciones.lean` | Preamble and the additional, transitional, derogating and final provisions |
| `CE78/Constitucion.lean` | `Constitucion`, `vigente`, total coverage check |
| `CE78/Invariantes.lean` | Invariants that span several Títulos |
| `CE78/Enmienda.lean`, `CE78/Comprobador.lean` | Amendments and the checker |
| `CE78/Enmiendas/` | Registered amendments |
| `Main.lean` | The `ce78` executable |
| `source/BOE-A-1978-31229.xml` | Consolidated text from the BOE open data API |
| `scripts/texto` | Prints the text in force of any precepto |
| `scripts/genera` | Regenerates `CE78/Texto.lean` from the XML |
| `scripts/axiomas.lean` | Audits the axioms behind every theorem |
| `scripts/comprueba` | Runs every check CI runs |
| `scripts/boat` | Remote builds on Boat sandboxes |
| `AGENTS.md` | Conventions and tools for coding agents |
| `SCOPE.md` | Goal, architecture, phases |
