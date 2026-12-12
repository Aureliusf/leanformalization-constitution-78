# The Spanish Constitution in Lean 4

[Español](README.es.md) · [Findings and proofs](RESULTS.md) · [Five implementations](#five-implementations) · [Reproduce the results](#reproduce-the-results)

**What if Congress has to wait 48 hours for a second vote, but only 47 hours remain?**

We encoded rules from Spain's [1978 Constitution](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229) in Lean 4, a proof assistant. We wanted to see when obeying one article could make it impossible to follow another. Five AI models started from the same [consolidated BOE text](source/README.md) and [starter Lean project][base].

## Two questions about the same deadline

<p align="center">
  <a href="assets/results/deadline.png"><img src="assets/results/deadline.png" width="390" alt="A new candidate falls short of an absolute majority with 47 hours left in the two-month period. The second vote is due 48 hours later, one hour after the deadline."></a>
  <a href="assets/results/dissolution.png"><img src="assets/results/dissolution.png" width="390" alt="When the two-month investiture deadline expires during a state of alarm, requiring immediate dissolution clashes with Article 116.5. Letting dissolution wait until the alarm ends satisfies both articles."></a>
</p>

**Can Congress schedule the vote that late?** Under [Article 99][art99], the first vote on a candidate for prime minister starts a two-month period. Changing candidates doesn't restart it. Suppose the next candidate falls short of an absolute majority with 47 hours left. Article 99.3 requires another vote 48 hours later. [Even a unanimous vote would come an hour too late][late]. Whether Congress can schedule the first vote on that candidate so close to the deadline is a separate legal question.

**Can dissolution wait?** If no candidate wins the confidence of Congress in two months, Article 99.5 instructs the King to dissolve both chambers and call elections. [Article 116.5][art116] forbids dissolving Congress during a state of alarm. In [one example][dated], the deadline falls during an alarm. If the King [must act immediately][now], he cannot follow both rules. If he [can wait until the alarm ends][later], the conflict disappears.

Lean checks what follows from the rules and assumptions in the model. A missing exception, a coding error or a rule outside the [project's scope](SCOPE.md) can change the result. Courts settle disputes over how to interpret the Constitution.

## Other findings

| Provisions | Result and its limits |
|---|---|
| 99.5 | [Without a first vote][clock], the two-month clock never starts, so this deadline sets no time limit on waiting after an election. |
| 116.5, 168.1, 169 | Article 169 bars starting a reform during a state of alarm, exception or siege. Suppose a total revision starts beforehand and the chambers can still approve it in principle during the emergency. Requiring [immediate dissolution under Article 168.1][emergency] then clashes with the ban in Article 116.5. |
| 115.3, 168.1 | [Article 115.3](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229#a115) requires a year between dissolutions, with an exception for Article 99.5. If the waiting period also covers constitutional revision, [it can clash with Article 168.1][year]. If it covers only dissolution proposed by the prime minister, this conflict disappears. |
| 122.3, 159.1 | A judicial nomination needing three fifths of 350 deputies requires 210 votes. Even if everyone else votes yes, [141 deputies can block it and 140 cannot][threshold]. |
| 168.2 | [Counting two thirds in each chamber separately or across both chambers together][pooled] can change the outcome. The proof uses hypothetical chamber sizes to illustrate the difference. |

**How could this help someone drafting a rule?** Add the draft to the model, check the translation against the text and rerun the tests. Can Congress still meet every deadline? Does another article forbid a step the new rule requires? A timeline like the one above can reveal a conflict that's easy to miss when reviewing one clause at a time.

## Five implementations

All five revisions built with Lean 4.36.0 and [passed the axiom audit](RESULTS.md#verification). Each model name opens the exact revision tested. The [results index](RESULTS.md) collects the findings, checks and proofs in Spanish.

| Run | What to inspect | Recorded as formalized | Invariants | Test edits |
|---|---|---:|---:|---:|
| [GPT-6.3-Astra][astra] · [#7][p7] | [15 findings](RESULTS.md#astra), including three conditional conflicts | 526 / 543 | 59 | 8 |
| [Fable 5.2][fable] · [#4][p4] | [63 observations](RESULTS.md#fable), objections and 207 checked quotations | 343 / 426 | 324 | 20 |
| [Kimi K3.1 Pro][kimi] · [#6][p6] | [Calendar calculations and two dissolution cases](RESULTS.md#kimi) | 554 / 568 | 19 | 12 |
| [Savant 1.4][savant] · [#3][p3] | [Alternative readings and arithmetic checks](RESULTS.md#savant) across 13 sections | 356 / 551 | 17 | 9 |
| [DeepSeek V4.1 Flash 1017][deepseek] · [#5][p5] | [22 cross-article checks](RESULTS.md#deepseek), all passing on the encoded text | 414 / 570 | 28 | 7 |

Each run divided the text differently, so the counts can't rank the models. A "formalized" entry might classify a right or implement an entire procedure. One invariant can bundle several checks. Findings overlap, and verifying a quotation tells us nothing about its legal effect. The runs also varied in assistance and review rounds, so we can't tell whether a larger context window helped.

<details>
<summary>Shared tests of the checkers</summary>

We used fictional edits to test the software. All five checkers caught a minimum of 500 seats and a maximum of 100 for Congress. When we raised the number of Constitutional Court judges from 12 to 13 without changing the allocation of seats, the checkers flagged between one and three distinct problems.

| Run | Court issues flagged | Wrong source label for Art. 57 | Wrong source label for Art. 17.2 |
|---|---:|---|---|
| GPT-6.3-Astra | 3 | Missed | Flagged the limit, selected the ordinary procedure |
| Fable 5.2 | 3 | Missed | Missed |
| Kimi K3.1 Pro | 1 | Detected and kept the stricter procedure | Missed |
| Savant 1.4 | 1 | [Derives the article from the edit][typed] | No comparable field |
| DeepSeek V4.1 Flash 1017 | 2 | Missed | No comparable field |

The two label tests removed the succession preference in Article 57 or raised the detention limit in Article 17.2 from 72 to 96 hours. The underlying edit stayed the same across each pair. Where the checker interface allowed it, only the declared article label changed to 69. "Missed" means the checker fell back to the ordinary procedure without warning. The court count groups alerts about the same underlying issue. [Inspect the Lean tests and declaration counts](RESULTS.md#verification).

</details>

## Reproduce the results

`main` holds the [starter model for Articles 167 and 168](CE78/Reforma.lean), the BOE source text and this comparison. Each of the five runs defines its own Lean API. From a full clone, enter [`nix-shell`](shell.nix) or use your own [Lean and Lake](lean-toolchain) installation.

```sh
lake build
scripts/texto 99 116 168 169

# Extract the tested Astra revision without changing branches.
run=$(mktemp -d)
git archive a269dfd | tar -x -C "$run"
(cd "$run" && lake build && lake exe ce78 tensiones)
```

| Revision | Command after building that revision |
|---|---|
| `a269dfd` · Astra | `lake exe ce78 tensiones` |
| `f3abe61` · Fable | `lake exe ce78 hallazgos` |
| `d3a1fec` · Kimi | `lake env lean CE78/Conflictos.lean` and `lake env lean CE78/Gobierno.lean` |
| `6c9b16d` · Savant | `lake env lean CE78/Coherencia.lean` |
| `00eedc4` · DeepSeek | `lake exe ce78 consistencia` |

The `lake env lean` commands check the linked files and may finish without printing anything. For a remote build, run [`scripts/boat`](scripts/boat) from the revision you want to check.

[base]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/fb1cffba6ff56b86224af5a21fdf80690e09a45b
[art99]: https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229#a99
[art116]: https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229#a116
[late]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L201
[dated]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L2795
[now]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L65
[later]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L76
[clock]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Pruebas.lean#L139
[emergency]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L116
[year]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L130
[threshold]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Tensiones.lean#L50
[pooled]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L587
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
