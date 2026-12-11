<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo-light.svg" width="360" alt="CE78: la Constitución, comprobada en Lean">
  </picture>
</p>

<p align="center">
  <b>English</b> · <a href="README.es.md">Español</a>
</p>

<p align="center">
  The Constitución Española de 1978, as in force in 2026, written as a <a href="https://lean-lang.org">Lean 4</a> program.<br>
  Every apartado is rules with proofs or marked declarative with a reason. Propose an amendment and it tells you what breaks.
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/tiles-dark.svg">
  <img src="assets/tiles-light.svg" width="100%" alt="426 of 426 apartados covered; 3,337 theorems checked by Lean's kernel; 324 invariants holding on the text in force; 20 amendments run through the checker">
</picture>

## What it found

### It holds together

324 invariants compare rules that live in different articles: a majority in one Título against the seat counts of another, a cross-reference against what the cited article says, two lists that must agree. All 324 hold on the text in force. The checker found no place where two rules with numbers in them cannot both be followed.

That is a statement about what the model evaluates. Open-textured clashes, such as the male preference of art. 57.1 against the equality of art. 14, are recorded as data and compared by nothing.

### Its rules have gaps

All four are proved in Lean.

- **The lock does not lock itself.** Art. 168 protects the Título preliminar, arts. 15 to 29 and the Crown with two thirds, dissolution and a referendum. It does not protect art. 168. Emptying its list is an ordinary art. 167 reform, and after it the Título preliminar is reformable by three fifths. [`art168_ordinario`](CE78/TituloX.lean), [`dobleReforma_abre_la_via`](CE78/Enmiendas.lean)
- **Equality is protected in court and not against reform.** Art. 14 gets amparo under art. 53.2. Art. 168.1 covers Sección 1.ª, which starts at art. 15, so reforming art. 14 is ordinary. [`art14_amparo_sin_agravado`](CE78/Invariantes.lean)
- **Leaving a treaty is easier than joining it.** A treaty that hands over constitutional powers needs an organic law (art. 93). Art. 96.2 sends its denunciation to "el artículo 94" alone, where telling the Chambers afterwards is enough. [`denuncia_asimetrica`](CE78/TituloIII/Tratados.lean)
- **The reform majority can lower itself.** Cutting the three fifths of art. 167.1 to an absolute majority is itself an ordinary reform and breaks none of the 324 invariants. [`reforma167Absoluta`](CE78/Enmiendas/Reforma.lean)

### What an amendment breaks

20 amendments are registered. The procedure is always decided by the text before the amendment, so an amendment cannot lower its own bar.

| Amendment | Needs | Breaks |
| - | - | - |
| Republic instead of Monarchy in art. 1.3 | Art. 168, referendum | Art. 56.1 still makes the King head of State |
| Remove the male preference of art. 57.1 | Art. 168, referendum | Nothing |
| Total revision | Art. 168, referendum | Nothing |
| Congress of 40 to 60 Diputados | Art. 167 | The 50 Diputados of art. 162.1 stop being a minority |
| One Senator per province | Art. 167 | The 50 Senators of art. 162.1 stop being a minority |
| Censure without a candidate | Art. 167 | Art. 114.2 still invests the candidate |
| Censure by three fifths | Art. 167 | It no longer matches the investiture of art. 99.3 |
| Tribunal Constitucional of 13, same quotas | Art. 167 | The quotas of art. 159.1 add up to 12; art. 159.3 renews by thirds |
| Tribunal Constitucional of 15 (5, 5, 3, 2) | Art. 167 | The D.T. 9.ª draws lots among "los dos" of the Government and "los dos" of the Consejo |
| Reform allowed during alarm (art. 169) | Art. 167 | Art. 116.5 still bars dissolution in that state |
| Popular initiative for reform | Art. 167 | Art. 166 cites arts. 87.1 and 87.2 and leaves out 87.3 |
| Art. 167 by three quarters | Art. 167 | The ordinary procedure would ask more than the two thirds of art. 168 |
| Add art. 14 to art. 168.1 | Art. 167 | Only the invariants that record the second gap above |
| Add Título X to art. 168.1 | Art. 167 | Only the invariant that records the first gap above |

```
$ lake exe ce78 comprobar congreso-40
Enmienda: congreso-40
Procedimiento: ordinario (art. 167)
Referéndum: solo si lo pide 1/10 de los miembros de una Cámara (art. 167.3)
Invariantes que rompe:
  - recurso_de_minoria: Los Diputados y Senadores que pueden recurrir ante el Tribunal Constitucional son una minoría alcanzable de su Cámara. [Art. 162.1, Art. 68.1, Art. 69.2]
Apartados que contradice: Art. 162.1, Art. 68.1, Art. 69.2
```

## What is covered

The text has 169 articles, a preamble and 15 disposiciones: 426 apartados. None is pending.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/cobertura-dark.svg">
  <img src="assets/cobertura-light.svg" width="100%" alt="343 apartados formalized (80.5%), 83 declarative (19.5%)">
</picture>

An apartado is declarative when the checker has nothing to evaluate in it ("la dignidad de la persona", "los poderes públicos promoverán"). What the Constitution does fix about it, such as its protection level, its reservation of law or its holder, is still recorded as data.

## How it works

1. `source/BOE-A-1978-31229.xml` is the consolidated text from the [BOE open data API](https://www.boe.es/datosabiertos/), with its SHA-256 in [source/README.md](source/README.md). It includes the 2024 reform of art. 49 and the 2026 reform of art. 69.
2. `scripts/genera` writes the wording in force of every apartado into `CE78/Texto.lean`. CI fails if the two drift apart.
3. Each Título is a module with a `Reglas` structure: every number, majority, deadline, list and table the text fixes is a field, cited to its apartado. `vigente` is the text in force.
4. Functions evaluate the rules and read every parameter from `Reglas`, never from a literal. So they still mean something after an amendment.
5. A coverage table per module names the declarations behind each apartado. `#guard coberturaCompleta` fails the build if one is missing.
6. An `Enmienda` is a function from `Constitucion` to `Constitucion`. `comprobar` runs it and compares every invariant before and after.

No Mathlib, no `sorry`, no `native_decide`, no custom axioms.

The rules are ordinary Lean. This picks between arts. 167 and 168, followed by a fact the kernel checks about it:

```lean
def Reglas.procedimiento (r : Reglas) : Alcance → Procedimiento
  | .total => if r.revisionTotalAgravada then .agravado else .ordinario
  | .parcial ps => if ps.any r.protege then .agravado else .ordinario

theorem art168_ordinario :
    vigente.procedimiento (.parcial [.art 168]) = .ordinario := by decide
```

And this is a whole amendment:

```lean
def dobleReforma : Enmienda where
  nombre := "doble-reforma"
  descripcion := "Vacía la lista de partes protegidas del art. 168.1 (doble reforma)."
  alcance := .parcial [.art 168]
  aplica c := { c with tituloX.protegidas := [] }
```

## Run it

Needs [Nix](https://nixos.org/download), or [elan](https://github.com/leanprover/elan) and Python 3 on their own.

```sh
nix-shell                              # elan, lake, python3
lake build                             # check every proof
lake exe ce78 comprobar --todas        # every registered amendment
lake exe ce78 comprobar republica      # one of them
lake exe ce78 cobertura                # apartados formalized, declarative, pending
lake exe ce78 invariantes              # every invariant on the text in force
scripts/texto 168                      # the wording in force of any precepto
scripts/comprueba                      # everything CI runs
```

To check your own amendment, define an `Enmienda` under `CE78/Enmiendas/` and add it to `todas` in `CE78/Enmiendas.lean`.

The Lean package is named `CE78`. Architecture and phases are in [SCOPE.md](SCOPE.md), conventions in [AGENTS.md](AGENTS.md).

| Path | Content |
|---|---|
| `CE78/Base.lean` | Shared types: references, votes and majorities, deadlines, organs, coverage, invariants |
| `CE78/Texto.lean` | Generated: the wording in force of every apartado |
| `CE78/Preliminar.lean` | Título preliminar (arts. 1-9) |
| `CE78/TituloI.lean` | Rights and duties (arts. 10-55): their status under arts. 53, 54 and 55 |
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
| `CE78/Constitucion.lean`, `CE78/Invariantes.lean` | The whole text as one value; invariants across Títulos |
| `CE78/Enmienda.lean`, `CE78/Comprobador.lean`, `CE78/Enmiendas/` | Amendments and the checker |

## How it was made

- The text is the official one, read only through `scripts/texto`. No quotation or number comes from memory.
- The reading is literal. Each of the 348 places where the wording allows two readings has an `INTERPRETACIÓN:` paragraph that names the reading it rejects. `grep -rn "INTERPRETACIÓN" CE78/` lists them.
- It was written by AI coding agents, one per Título, and reviewed by three models from different providers against the BOE text. They raised about 80 findings; two remain open as documented reading choices. No jurist has reviewed the readings.
- The images above are generated from the checker's output by `scripts/readme-assets`.
- CI runs `scripts/comprueba` on [Boat](https://boat.dev).

## Limits

This is a model of the wording. It knows nothing about the case law of the Tribunal Constitucional, organic laws, Statutes of Autonomy or how practice settles a doubt. The readings most likely to change a result are listed in [SCOPE.md](SCOPE.md) under Open ends. Months count as 30 days and years as 365 when deadlines in different units are compared. It is not an official edition and not legal advice.

## Sources

Constitutional text: Agencia Estatal Boletín Oficial del Estado, [BOE-A-1978-31229](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229), consolidated text.
