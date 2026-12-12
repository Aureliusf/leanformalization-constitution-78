# Testing five Lean 4 checkers for the Spanish Constitution

[Español](README.es.md) · [Run the test](#reproduce-the-results) · [Five implementations](#five-implementations) · [Code and proofs](RESULTS.md#verification)

**Four checkers let us label the same edit with a different article number. Three silently switched procedures.**

We asked five AI models to build amendment checkers for the [Spanish Constitution](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229). They started with the same [BOE source file](source/README.md) and [Lean 4 project][base]. Each checker takes an edit, selects a procedure and reports which properties the edit breaks.

## What if the caller supplies the wrong article?

Our test switched off the preference for male heirs in Article 57. Four APIs let us supply the article number separately. We ran those four twice with the same edit, first labelled 57 and then 69. We expected the checker to flag the mismatch or keep the stricter procedure required for Article 57. Savant derives the number from the edit, so its API gave us no way to supply the wrong one.

| Checker | Correct label (57) | Wrong label (69) |
|---|---|---|
| GPT-6.3-Astra | Stricter (168) | Ordinary (167), no warning |
| Fable 5.2 | Stricter (168) | Ordinary (167), no warning |
| DeepSeek V4.1 Flash 1017 | Stricter (168) | Ordinary (167), no warning |
| Kimi K3.1 Pro | Stricter (168) | Stricter (168), flagged missing 57 |
| Savant 1.4 | Inferred 57, chose 168 | No label field |

**Why did the proofs pass?** Fable reported all 324 invariants intact in both runs. [Its theorem proves][proof] that its procedure matches the declared scope. [Astra also uses that input][scope]. The missing check is whether the declaration matches the edit. Both versions of our input satisfy Fable's theorem.

**What would we reuse?** [Savant maps each kind of edit to its source articles][typed]. For a fixed set of edits, that removes a second input that could disagree with the first. [Kimi compares the before and after values][diff] of [registered fields][registry]. That design accepts arbitrary edit functions. Its coverage depends on which fields the checker tracks.

## What the other tests caught

We raised the detention limit in Article 17.2 from 72 to 96 hours. We labelled the same edit first as 17 and then as 69. Astra, Fable and Kimi all switched to the ordinary procedure. Only Astra flagged the new limit. We found no equivalent editable field in the other two APIs.

All five caught an impossible range of 500 seats minimum and 100 maximum for Congress. When we changed the Constitutional Court's size from 12 to 13 without updating the seat allocation, Astra and Fable each flagged three distinct problems, DeepSeek two, and Kimi and Savant one each. We grouped duplicate alerts about the same problem. [Run all five sets of tests](RESULTS.md#verification).

These fictional edits test the software. A reviewer could encode a draft, check the translation against the text and rerun the same tests to catch interactions between distant clauses. Lean verifies the properties someone wrote down. A reviewer still has to ask which cases the [model](SCOPE.md) leaves out. Courts resolve disputes over interpretation.

## Five implementations

All five revisions built with Lean 4.36.0 and [passed the axiom audit](RESULTS.md#verification). Each model name opens the exact revision tested. The [results index](RESULTS.md) collects the findings, checks and proofs in Spanish.

| Run | What to inspect | Recorded as formalized | Invariants | Test edits |
|---|---|---:|---:|---:|
| [GPT-6.3-Astra][astra] · [#7][p7] | [15 cases with machine-checked proofs](RESULTS.md#astra) | 526 / 543 | 59 | 8 |
| [Fable 5.2][fable] · [#4][p4] | [63 observations](RESULTS.md#fable), objections and 207 checked quotations | 343 / 426 | 324 | 20 |
| [Kimi K3.1 Pro][kimi] · [#6][p6] | [Calendar calculations and field comparisons](RESULTS.md#kimi) | 554 / 568 | 19 | 12 |
| [Savant 1.4][savant] · [#3][p3] | [Alternative readings and arithmetic checks](RESULTS.md#savant) across 13 sections | 356 / 551 | 17 | 9 |
| [DeepSeek V4.1 Flash 1017][deepseek] · [#5][p5] | [22 cross-article checks](RESULTS.md#deepseek), all passing on the encoded text | 414 / 570 | 28 | 7 |

Each run divided the text differently, so the counts can't rank the models. A "formalized" entry might classify a right or implement an entire procedure. One invariant can bundle several checks. Findings overlap, and verifying a quotation tells us nothing about its legal effect. The runs also varied in assistance and review rounds, so we can't tell whether a larger context window helped.

## Reproduce the results

`main` holds the [starter model for Articles 167 and 168](CE78/Reforma.lean), the BOE source text and this comparison. Each of the five runs defines its own Lean API. From a full clone, enter [`nix-shell`](shell.nix) or use your own [Lean and Lake](lean-toolchain) installation.

This builds the two modules needed for the test and their dependencies from the Fable revision in a temporary directory without switching branches. Each output tuple gives the declared article, the procedure and the number of invariants preserved.

```sh
(
  set -e
  run=$(mktemp -d)
  git archive f3abe61 | tar -x -C "$run"
  cd "$run"
  lake build CE78.Comprobador CE78.Enmiendas.Instituciones
  lake env lean --stdin <<'LEAN'
import CE78.Comprobador
import CE78.Enmiendas.Instituciones
open CE78

def sucesion (n : Nat) : Enmienda :=
  { Enmiendas.sucesionSinPreferencia with alcance := .parcial [.art n] }

#eval [57, 69].map fun n =>
  let r := comprobar vigente (sucesion n)
  (n, r.procedimiento, r.conservados)
LEAN
)
```

```text
[(57, CE78.TituloX.Procedimiento.agravado, 324), (69, CE78.TituloX.Procedimiento.ordinario, 324)]
```

Run `lake build` on `main` to check the starter model. Use `scripts/texto 57 69 167 168` to read the source. For the full reports, build each revision separately.

| Revision | Command after building that revision |
|---|---|
| `a269dfd` · Astra | `lake exe ce78 tensiones` |
| `f3abe61` · Fable | `lake exe ce78 hallazgos` |
| `d3a1fec` · Kimi | `lake env lean CE78/Conflictos.lean` and `lake env lean CE78/Gobierno.lean` |
| `6c9b16d` · Savant | `lake env lean CE78/Coherencia.lean` |
| `00eedc4` · DeepSeek | `lake exe ce78 consistencia` |

The `lake env lean` commands check the linked files and may finish without printing anything. For a remote build, run [`scripts/boat`](scripts/boat) from the revision you want to check.

[base]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/fb1cffba6ff56b86224af5a21fdf80690e09a45b
[typed]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Enmiendas/Base.lean#L82
[savant]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/6c9b16d5ca4126f95e20ea67158cae5c5a54958d
[p3]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/3
[fable]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/f3abe61de3ea25caed2a169400e94a37cb18a17c
[p4]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/4
[deepseek]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa
[p5]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/5
[kimi]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7
[p6]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/6
[astra]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/a269dfdacb91331ebb07dfaab5dfbdfd81f83705
[p7]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/7

[scope]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Comprobador.lean#L169
[proof]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Comprobador.lean#L58
[diff]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Enmienda.lean#L57
[registry]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Invariantes.lean#L237
