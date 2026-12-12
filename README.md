<img src="assets/icon.svg" width="64" height="64" alt="">

# LeanFormalization-Constitution-78

A Lean 4 formalization of the Constitución Española de 1978. The BOE text in
force is both an executable rule set and a proof target. See
[SCOPE.md](SCOPE.md) for the model boundaries and interpretation policy, and
[source/](source/) for the official text.

## Build and check

The Nix shell provides `elan`; `elan` installs the Lean version pinned in
`lean-toolchain`.

```sh
nix-shell --run 'lake build'   # local build
scripts/boat                     # remote build on Boat
scripts/boat lake env lean X.lean  # any command, remotely
scripts/generar --check          # generated text is current
lake env lean scripts/axiomas.lean  # audit axioms of changed theorems
```

Run the amendment checker against the compiled examples:

```sh
nix-shell --run 'lake exe ce78 comprobar art14-protegido'
nix-shell --run 'lake exe ce78 comprobar art168-protegido'
nix-shell --run 'lake exe ce78 comprobar revision-total'
nix-shell --run 'lake exe ce78 comprobar mayoria-imposible'
```

The report selects the procedure under the text before the amendment, lists
invariant values that changed, and identifies modified fields whose source
articles the amendment did not declare.

## Literal conflicts kept visible

`CE78/Conflictos.lean` proves a conditional conflict between Articles 168.1 and
116.5: an emergency beginning after an aggravated reform has started leaves the
former requiring immediate dissolution and the latter prohibiting dissolution
of Congress. Article 169 blocks starting the reform during an emergency, but it
does not address an emergency that begins afterward. The model does not invent
an exception or a hierarchy to hide that result. `CE78/Gobierno.lean` separately
examines the related tension between Articles 99.5 and 116.5.

## Layout

| Path | Content |
|---|---|
| `CE78/Modelo.lean` | `Constitucion`, `Enmienda`, invariants and observable fields |
| `CE78/Instituciones.lean` | Titles Preliminar, II and VI |
| `CE78/Derechos.lean` | Title I and the legal status of rights |
| `CE78/Cortes.lean` | Title III, legislation and treaties |
| `CE78/Gobierno.lean` | Titles IV and V, confidence, censure and art. 116 |
| `CE78/Control.lean` | Titles VII and IX |
| `CE78/Territorio.lean` | Title VIII and competence relations |
| `CE78/Reforma.lean` | Title X, reform procedures |
| `CE78/Disposiciones.lean` | Additional, transitional, repealing and final provisions |
| `CE78/Texto/` | Generated docstrings and coverage for every BOE paragraph |
| `scripts/generar` | Regenerates the BOE inventory from the vendored XML |
| `scripts/texto` | Prints the text in force of any precepto |
| `scripts/boat` | Runs builds on Boat sandboxes |
| `Main.lean` | `ce78` command-line checker |
| `SCOPE.md` | Goal, architecture and interpretation boundaries |

The generated inventory covers 568 normative paragraphs in 185 preceptos,
including the preamble. The preamble and four specifically listed open-textured
apartados are declarative under `SCOPE.md`. All remaining paragraphs name a
hand-written model module and no paragraph remains pending.

CI runs on Boat (`runs-on: boat`) and checks the build, generated BOE inventory
and theorem axioms.
