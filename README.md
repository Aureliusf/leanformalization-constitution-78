# Testing five Lean 4 checkers for the Spanish Constitution

[Español](README.es.md) · [Invariants and contradictions](#invariants-and-contradictions) · [Run the test](#reproduce-the-results) · [Five implementations](#five-implementations) · [Code and proofs](RESULTS.md#verification)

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

**Did Kimi catch every mismatch?** We raised the detention limit in Article 17.2 from 72 to 96 hours and changed the label from 17 to 69. Astra, Fable and Kimi all switched to the ordinary procedure. Only Astra flagged the new limit. We found no equivalent editable field in the other two APIs.

## Invariants and contradictions

**Every invariant in each checker's main list held before we made any edits. Four models also showed a scenario where two duties conflict.** None established that the Constitution is inconsistent under every interpretation.

An **invariant** is a property we expect an edit to preserve. For example, the seats allocated to the appointing bodies should add up to the size of the Constitutional Court. We changed only the total, from 12 to 13.

| Checker | Passed before edit | Broken invariants | What the checker flagged |
|---|---:|---:|---|
| GPT-6.3-Astra | 59 / 59 | 2 | Seat allocation and renewal by thirds. A separate check flagged a mismatch with the initial draw. |
| Fable 5.2 | 324 / 324 | 3 | Seat allocation, renewal by thirds and the initial draw. |
| Kimi K3.1 Pro | 19 / 19 | 1 | The court no longer had exactly 12 members. |
| Savant 1.4 | 17 / 17 | 1 | The allocated seats still added up to 12. |
| DeepSeek V4.1 Flash 1017 | 28 / 28 | 2 | Seat allocation and renewal by thirds. |

The extra seat had no appointing body. With 13 seats, the court could no longer renew one third at a time or match the initial draw to equal groups. Astra and Fable caught all three effects. In a separate test, all five caught a minimum of 500 seats and a maximum of 100 for Congress. [Run the five tests](RESULTS.md#verification).

**How can all checks pass and two duties still conflict?** The invariants test properties of the text. A separate test asks whether any action satisfies two rules at once.

Suppose a constitutional revision starts before an emergency and the chambers approve the principle of revision while the emergency is in force. Astra, Fable, Kimi and Savant all model the same conflict. Article 168.1 requires immediate dissolution of both chambers while Article 116.5 bars dissolving Congress. If approval must wait, the conflict disappears. Whether the vote can legally take place then remains open.

## Five implementations

All five revisions built with Lean 4.36.0 and [passed the axiom audit](RESULTS.md#verification). The model names link to the tested revisions. The [results index](RESULTS.md) gives the full evidence and objections.

| Run | How it handled conflicts | Recorded as formalized | Test edits |
|---|---|---:|---:|
| [GPT-6.3-Astra][astra] · [#7][p7] | [3 conditional conflicts in 15 results](RESULTS.md#astra). It [ruled out both dissolving and waiting][astra-conflict] in this scenario and tested two readings of the one-year limit. | 526 / 543 | 8 |
| [Fable 5.2][fable] · [#4][p4] | [7 of 63 observations](RESULTS.md#fable) are labelled "contradiction". Three cite Lean theorems, including [this case][fable-conflict]. Four are interpretive. It also verified 207 quotations. | 343 / 426 | 20 |
| [Kimi K3.1 Pro][kimi] · [#6][p6] | [2 dissolution cases](RESULTS.md#kimi). It used a concrete date for failed investiture and [assumed the emergency began after the revision started][kimi-conflict]. | 554 / 568 | 12 |
| [Savant 1.4][savant] · [#3][p3] | [13 sections](RESULTS.md#savant) compare incompatible duties and apparent conflicts that exceptions resolve. It [takes approval and the emergency as inputs][savant-conflict]. | 356 / 551 | 9 |
| [DeepSeek V4.1 Flash 1017][deepseek] · [#5][p5] | [All 22 cross-article checks passed](RESULTS.md#deepseek). It [tested whether a revision can start][deepseek-checks] during an emergency. The suite omits emergencies that start later. | 414 / 570 | 7 |

The findings overlap across models. Each split the text differently, and one invariant can bundle several checks. A "formalized" entry might classify a right or implement an entire procedure. Assistance and review rounds varied, so we can't isolate the effect of context size.

These edits are test inputs. A reviewer could encode a draft, rerun the tests and check which cases the [model](SCOPE.md) leaves out. Courts resolve disputes over interpretation.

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

[astra-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L116
[fable-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Pruebas.lean#L73
[kimi-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Conflictos.lean#L40
[savant-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L188
[deepseek-checks]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L130
