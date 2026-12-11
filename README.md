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
  Every apartado is rules with proofs, every quotation is a theorem, and a proposed amendment is told what it breaks. This is what it found.
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/tiles-dark.svg">
  <img src="assets/tiles-light.svg" width="100%" alt="63 defects found in the wording, 19 proved in Lean; 426 of 426 apartados covered; 3,400 theorems checked by Lean's kernel; 324 invariants holding on the text in force">
</picture>

## What is wrong with it

63 defects in the wording, found by reading the whole text seven times with different questions and then checking every claim in Lean. All 207 quotations behind them are theorems: Lean's kernel looks for each phrase in the apartado it is attributed to. **Lean** means the defect itself is also proved, on the text or on the formalized rules. **Read** means the quotations are proved and the defect is a reading of them.

`lake exe ce78 hallazgos` lists all 63, and `lake exe ce78 hallazgos <name>` prints one with its quotations, the best argument against it, and its theorems.

### It contradicts itself

| # | Where | What clashes | |
| - | - | - | - |
| 1 | Art. 116.5 vs arts. 99.5 and 168.1 | No dissolution of the Congress while a state of alarm, excepción or sitio is declared. If the two months of a failed investiture run out during one, the King "disolverá ambas Cámaras". A revision approved during one demands "disolución inmediata". No conduct satisfies both. | Lean |
| 2 | Art. 115.3 vs art. 168.1 | No new dissolution within a year, "salvo lo dispuesto en el artículo 99, apartado 5". The immediate dissolution of art. 168.1 is not excepted. | Lean, if "nueva disolución" means any dissolution |
| 3 | Art. 81.2 vs art. 90.2 | Changing an organic law takes an absolute majority of the Congress. Accepting Senate amendments to one takes a simple majority: 160 against 140 is enough in a Congress of 350. | Lean |
| 4 | Art. 53.2 vs art. 162.1 b) | Amparo belongs to "Cualquier ciudadano" in one and to "toda persona natural o jurídica" in the other. | Read |
| 5 | Art. 153 c) vs art. 161.2 | A regional regulation is controlled by the administrative courts in one and challenged before the Tribunal Constitucional in the other. | Read |
| 6 | Art. 94.1 e) vs art. 81.2 | A treaty authorized by simple majority can modify an organic law. | Read |
| 7 | Art. 19 vs art. 139.2 | Free movement can be suspended under art. 55.1. Art. 139.2 forbids any measure that hinders it and cannot be suspended. | Read |

Practice settles most of these by letting one rule win. The text still says both. For row 1 the formalization itself had to pick a winner, in an `INTERPRETACIÓN` paragraph, which is why no invariant caught it.

### Its procedures can get stuck

| Where | What is missing | |
| - | - | - |
| Art. 99.5 | The two months count "a partir de la primera votación de investidura". With no first vote the clock never starts and the acting Government stays. | Lean |
| Art. 59.1 | "el padre o la madre del Rey" are called to a one-person Regency, with no order between them. | Lean |
| Arts. 78.2 and 155.1 | The Diputación Permanente gets the powers of arts. 86 and 116. With the Senate dissolved, nobody can approve the measures of art. 155. | Lean |
| Arts. 68.6 and 69 | The Congress has a window for its election and a deadline to be convened. The Senate, which can be dissolved alone, has neither. | Lean |
| Arts. 69.2 and 69.3 | "En cada provincia se elegirán cuatro Senadores", with no exception. The islands elect 17, which is not four per province for any number of provinces. | Lean |
| Art. 161.2 | The Tribunal must confirm or lift the suspension within five months. Nothing says what happens if it does neither. | Read |
| Arts. 148.2 and D.T. 7.ª c) | Five years and three years, counted from nothing. | Read |
| Art. 159 | Twelve members, an even number. The words "empate" and "voto de calidad" appear nowhere in the Constitution. | Lean for the facts, Read for the gap |
| Arts. 122.3 and 159.3 | Neither the Consejo General del Poder Judicial nor the Tribunal keeps sitting "en funciones" if its renewal fails. The phrase exists only for the Government. | Read |
| Art. 60.1 | The parent is tutor "mientras permanezcan viudos". After an abdication no parent is widowed, so none is tutor. | Read |

<details>
<summary><b>7 references that do not find what they cite</b></summary>

Every numeric reference resolves: a scripted pass over the 99 internal citations found no article, apartado or letter missing (checked by script, not in Lean). These seven point at something that exists and does not contain what the sentence needs.

| Where | What is off | |
| - | - | - |
| Art. 45.3 | Sanctions "quienes violen lo dispuesto en el apartado anterior". That apartado binds only the public powers; everyone's duty is in 45.1. | Read |
| D.T. 3.ª | Speaks of the initiative "de las Corporaciones locales o de sus miembros, prevista en el apartado 2 del artículo 143". Art. 143.2 gives nothing to members. | Read |
| D.T. 2.ª | Sends territories with no Statute to "la forma que se prevé en el apartado 2 del artículo 148", which is reforming their Statute. | Read |
| D.T. 8.ª.3 | Applies "lo dispuesto en la misma respecto a la edad para el voto". No other apartado mentions a voting age. | Read |
| Art. 157.3 | Cites "las competencias financieras enumeradas en el precedente apartado 1", which enumerates resources. | Read |
| Art. 59.2 | Borrows art. 59.1 for an incapacitated King, so "el padre o la madre del Rey" are the adult King's parents and not the heir's. | Read |
| Art. 153 b) | Controls "funciones delegadas". Art. 150.2 says "transferir o delegar". | Read |

</details>

<details>
<summary><b>18 slips in the official text</b></summary>

| Where | Text | |
| - | - | - |
| Art. 136.1 | "gestión económica de Estado" | Lean |
| Art. 116.6 | "La declaración [...] no modificarán" | Lean |
| Art. 37.2 | "La ley que regule [...] las limitaciones que puedan establecer" | Lean |
| Art. 111.1 | "están sometidos [...] que se le formulen" | Lean |
| Art. 151 | Calls its own subdivisions "apartado", "número" and "párrafo", with the labels crossed: "el apartado 2 de este número" | Lean |
| Art. 168.2 | "dos tercios de ambas Cámaras" where arts. 167.1 and 168.1 say "de cada" | Lean |
| Art. 116.5 vs art. 169 | "algunos de los estados" against "alguno de los estados" | Lean |
| Art. 144 a) | The only lowercase "comunidad autónoma" in the text | Lean |
| Arts. 81.1 and 86.1 | "régimen electoral general" and "Derecho electoral general" | Lean |
| Art. 74.2 | Lists three cases and goes on "En ambos casos" | Read |

The other eight are in `ce78 hallazgos`.

</details>

### Almost none of it is dead

Unlike its Chilean counterpart, the text carries little spent law. Four apartados are exhausted on their own wording (D.T. 3.ª, 8.ª.1, 8.ª.2 and 9.ª): 321 of 16,889 words, under 2%, both figures proved in Lean. D.T. 8.ª.1 still gives the constituent Chambers a mandate "sin que en ningún caso [...] se extienda más allá del 15 de junio de 1981".

### Its reform rules have gaps

All four are proved in Lean.

- **The lock does not lock itself.** Art. 168 protects the Título preliminar, arts. 15 to 29 and the Crown with two thirds, dissolution and a referendum. It does not protect art. 168. Emptying its list is an ordinary art. 167 reform, and after it the Título preliminar is reformable by three fifths. [`art168_ordinario`](CE78/TituloX.lean), [`dobleReforma_abre_la_via`](CE78/Enmiendas.lean)
- **Equality is protected in court and not against reform.** Art. 14 gets amparo under art. 53.2. Art. 168.1 covers Sección 1.ª, which starts at art. 15, so reforming art. 14 is ordinary. [`art14_amparo_sin_agravado`](CE78/Invariantes.lean)
- **Leaving a treaty is easier than joining it.** A treaty that hands over constitutional powers needs an organic law (art. 93). Art. 96.2 sends its denunciation to "el artículo 94" alone, where telling the Chambers afterwards is enough. [`denuncia_asimetrica`](CE78/TituloIII/Tratados.lean)
- **The reform majority can lower itself.** Cutting the three fifths of art. 167.1 to an absolute majority is itself an ordinary reform and breaks none of the 324 invariants. [`reforma167Absoluta`](CE78/Enmiendas/Reforma.lean)

### What an amendment breaks

324 invariants compare rules that live in different articles: a majority in one Título against the seat counts of another, a cross-reference against what the cited article says. All hold on the text in force, and 20 registered amendments are run against them. The procedure is always decided by the text before the amendment, so an amendment cannot lower its own bar.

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
7. `scripts/genera` also writes each apartado as one big number (its characters in base 1,114,112) into `CE78/TextoCodigo.lean`. Lean's kernel cannot unfold a long string, and it can do arithmetic on a long number, so finding a quotation in an apartado is a division and a remainder it can check.

No Mathlib, no `sorry`, no `native_decide`, no custom axioms.

The rules are ordinary Lean. This picks between arts. 167 and 168, followed by a fact the kernel checks about it:

```lean
def Reglas.procedimiento (r : Reglas) : Alcance → Procedimiento
  | .total => if r.revisionTotalAgravada then .agravado else .ordinario
  | .parcial ps => if ps.any r.protege then .agravado else .ordinario

theorem art168_ordinario :
    vigente.procedimiento (.parcial [.art 168]) = .ordinario := by decide
```

This fails to compile if the phrase is not in art. 136.1, or if "empate" appears anywhere in the Constitution:

```lean
theorem t : dice (art 136 1) "gestión económica de Estado" = true := by decide +kernel
theorem nadieDice_empate : nadieDice "empate" = true := by decide +kernel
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
lake exe ce78 hallazgos                # the 63 defects, with class and proof
lake exe ce78 hallazgos senado-sin-plazos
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
| `CE78/Texto.lean`, `CE78/TextoCodigo.lean` | Generated: the wording in force of every apartado, as strings and as numbers |
| `CE78/Cita.lean` | Quotations the kernel can prove: `dice`, `nadieDice`, `quienesDicen` |
| `CE78/Hallazgo.lean`, `CE78/Hallazgos/` | The defects, by class, and the theorems behind them |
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
- The defects were found by seven independent readers (five with a narrow question each, two from other providers on the whole text), about 150 raw candidates. A consolidation pass kept 63 and dropped 47 as style, as depending on outside facts, or because the innocent reading was the natural one. Each kept finding records the best argument against it.
- Findings marked **Lean** are theorems. Findings marked **Read** have their quotations proved and nothing more: delete the phrase from the text and the build fails, but the legal reading is an AI's.
- The images above are generated from the checker's output by `scripts/readme-assets`.
- CI runs `scripts/comprueba` on [Boat](https://boat.dev).

## Limits

This is a model of the wording. It knows nothing about the case law of the Tribunal Constitucional, organic laws, Statutes of Autonomy or how practice settles a doubt. The readings most likely to change a result are listed in [SCOPE.md](SCOPE.md) under Open ends. Months count as 30 days and years as 365 when deadlines in different units are compared. It is not an official edition and not legal advice.

## Sources

Constitutional text: Agencia Estatal Boletín Oficial del Estado, [BOE-A-1978-31229](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229), consolidated text.
