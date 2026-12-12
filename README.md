<img src="assets/icon.svg" width="64" height="64" alt="">

# LeanFormalization-Constitution-78

An executable Lean 4 model of the consolidated Constitución Española de 1978.
It covers articles 1 through 169 and all 15 closing provisions. The [scope](SCOPE.md)
limits the rights model to legal status and safeguards. External facts such
as electoral proportionality, the classification of a disputed competence,
or the existence of a court order are inputs.

## Run

Enter `nix-shell` for the pinned Lean toolchain, Lake and Python. From the
repository root, run any of the following.

```sh
lake build
lake exe ce78 comprobar
lake exe ce78 cobertura 69.3
lake exe ce78 cobertura 149.1.32
lake exe ce78 procedimiento 14 15
lake exe ce78 lista
lake exe ce78 comprobar proteger14
lake exe ce78 comprobar dobleReforma
lake exe ce78 comprobar congresoReducido
scripts/verificar
```

`comprobar` checks the current constitution against 59 invariants and 15
consistency checks. With a proposal it prints the procedure under the
preceding text, the outcome for each invariant, and any conflicts detected by
the registered checks. Several names simulate successive edits in order.
For instance, `comprobar proteger14 total` shows a loss and recovery of
`art14_ordinario`. The `total` example uses the consolidated text as the
replacement to isolate the effect of the declared scope.

An amendment is a Lean value specifying the articles affected and an edit to
the rules. Add a definition to [the examples](CE78/Enmiendas/Ejemplos.lean)
and register it in `catalogo` to make it available from the command line.
The author supplies the scope. The checker does not infer indirect effects
from natural language. A changed invariant may be intentional. Only the
separate consistency checks produce conflict reports.

## Coverage and proofs

The [official source](source/README.md) is read through `scripts/texto`.
`scripts/generar` writes one module per title, the preamble and the closing
provisions. It retains the current wording as docstrings and omits BOE notes.
Each numbered apartado, letter or ordinal has its own key. Unnumbered
continuations stay with their paragraph. The 543 entries include the preamble.
526 link to typed declarations, and 17 give reasons for declarative status.
For a provision containing both a concrete rule and an open principle, the
link identifies the part modeled. No judgment on the open principle follows.

Edit the `scripts/cobertura-*.tsv` maps and run `scripts/generar` to update
the index. Rows contain a reference, F and a list of declaration names, or
D and a reason. A more specific key overrides its parent. The generator
rejects missing, duplicate and unused mappings. Lean resolves the names and
proves `CE78.cobertura_completa` for the generated index.

`scripts/verificar` checks source synchronization, builds the project, runs
`#print axioms` and checks for unapproved axioms, then exercises the executable.
The proof of `CE78.invariantes_vigentes` composes the proofs for each subject.
`CE78.coherencia_vigente` checks their interactions. These results are about
the encoded rules. They do not establish that a legal interpretation is unique
or that all possible contradictions have been enumerated.

| Module | Subject |
|---|---|
| [Modelo](CE78/Modelo.lean) | Constitution, amendments, cross-title procedures |
| [Derechos](CE78/Derechos.lean) | Preliminary title, rights and Crown |
| [Cortes](CE78/Cortes.lean) | Legislature, treaties, government and parliamentary control |
| [Justicia](CE78/Justicia.lean) | Judiciary and Constitutional Court |
| [Territorio](CE78/Territorio.lean) | Economy, territory, competences and closing provisions |
| [Reforma](CE78/Reforma.lean) | Ordinary and aggravated reform procedures |
| [Comprobador](CE78/Comprobador.lean) | Current text, invariants and comparison |
| [Texto](CE78/Texto.lean) | Generated coverage index |

CI runs on Boat. `scripts/boat` builds in a sandbox with the pinned toolchain.

## Finding tensions in the current text

Run `lake exe ce78 tensiones` for the findings, assumptions and Lean theorem
names. `scripts/verificar` checks that each reported theorem appears in the
axiom audit. To inspect a particular result, run the following from the shell.

```sh
lake env lean --stdin <<'EOF_LEAN'
import CE78
#print CE78.Tensiones.conflicto168
#print axioms CE78.Tensiones.conflicto168
EOF_LEAN
```

[Disolucion](CE78/Disolucion.lean) asks whether either acting now or refraining
satisfies two independent constraints. A conflict requires a specific trigger
and a simultaneous prohibition. Article 99.5 is sensitive to whether execution
can be deferred. Article 168.1 expressly requires immediacy after approval of
the principle. Its emergency scenario assumes the emergency begins after the
initiative and that voting can continue. Article 115.3 is tested both as a
general restriction and as one limited to a presidential proposal.

[Tensiones](CE78/Tensiones.lean) checks all combinations of four emergency
statuses, three intervals since the last dissolution (none, less than a year,
at least a year) and those two readings. Lean proves that every nonnegative
elapsed year count has a representative. For the approved article 168 example
there are 18 blocked combinations with an active emergency and one additional
case under the general reading of article 115.3. These are model cases, with
no probability or prediction attached.

[Contrastes](CE78/Contrastes.lean) tests stronger claims about time limits,
appointment thresholds, voting, succession, the Senate and reform protection.
For example, the two-stage reform assumes direct effects only, approval by
three fifths in each chamber and no qualifying referendum request. Including
the indirectly affected protected article in the first step changes the
procedure. A counterexample to a stronger guarantee need not imply a
contradiction in the Constitution.

The integrated `tramitar` function checks Congress size in each legislature
and necessary lower bounds for the Senate. The exact Senate total needs
province and population inputs. The compact vote records in `Reforma`
assume valid sessions. Their local threshold functions alone do not verify
chamber composition.
