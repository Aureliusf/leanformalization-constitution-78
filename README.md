# The Spanish Constitution in Lean 4

[Español](README.es.md) · [Findings and proofs](RESULTS.md) · [Five implementations](#five-implementations) · [Reproduce the results](#reproduce-the-results)

**What happens when a second vote is due in 48 hours but the deadline is only 47 hours away?**

We formalized rules from Spain’s [1978 Constitution](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229) in Lean, a proof assistant. The aim was to find situations where a deadline, exception or duty in one provision changes what is possible under another. Five implementations started from the same [consolidated BOE text](source/README.md) and [Lean project][base].

## Two questions about the same deadline

<p align="center">
  <a href="assets/results/deadline.png"><img src="assets/results/deadline.png" width="390" alt="A later candidate loses a first vote with 47 hours left. The second vote is due one hour after the deadline."></a>
  <a href="assets/results/dissolution.png"><img src="assets/results/dissolution.png" width="390" alt="If dissolution must happen immediately during a state of alarm, the duties conflict. If it can wait, both can be satisfied."></a>
</p>

**Can the first vote for a new candidate be scheduled that late?** Under [Article 99][art99], the two months run from the first investiture vote. A later candidate’s first unsuccessful vote starts a separate 48-hour wait. With only 47 hours left, [even a unanimous second vote would come too late][late]. The proof establishes the timing consequence. Whether that schedule is admissible is a separate legal question.

**Can dissolution wait?** If no candidate wins the confidence of Congress within two months, Article 99.5 calls for dissolving both chambers. [Article 116.5][art116] bars dissolving Congress during a state of alarm. The [dated example][dated] puts both conditions on the same day. [Requiring action at expiry][now] leaves no compatible choice. [Allowing it to wait][later] until the alarm ends removes this conflict.

Lean checks what follows from the encoded rules and assumptions. Courts decide disputed legal interpretations. A missing exception, a mistaken translation into code or a rule outside the [project’s scope](SCOPE.md) can change a result.

## What else surfaced?

| Provisions | Result and its limits |
|---|---|
| 99.5 | [Without a first vote][clock], the two-month period never starts. This deadline alone sets no upper bound on the wait after an election. |
| 116.5, 168.1, 169 | Article 169 bars starting a reform during an emergency. Suppose a full revision starts earlier and the chambers can still approve it in principle during the emergency. [Immediate dissolution then conflicts with the ban][emergency]. |
| 115.3, 168.1 | [The one-year restriction matters][year] if it applies to constitutional revision. The conflict disappears if the restriction applies only to dissolution proposed by the prime minister. |
| 122.3, 159.1 | A nomination requiring three fifths of 350 members needs 210 votes. If everyone else votes in favour, [141 members can block it, while 140 cannot][threshold]. |
| 168.2 | [Counting two thirds in each chamber or across both][pooled] can yield different results. The proof uses illustrative chamber sizes to distinguish the readings. |

**How this could help a drafter.** Encode a new provision and rerun the checks. Can every required step still happen on time? Can one rule require an action another forbids? A concrete sequence of events gives the reviewer something to investigate, especially when the provisions are many articles apart. This requires translating the provision into Lean and reviewing that translation against the original text.

## Five implementations

All five revisions built with Lean 4.36.0 and [passed the axiom audit](RESULTS.md#verification). Each model name opens the exact code tested. The [results index](RESULTS.md) links to the findings, checks and proofs in Spanish.

| Run | What to inspect | Recorded as formalized | Invariants | Test edits |
|---|---|---:|---:|---:|
| [GPT-6.3-Astra][astra] · [#7][p7] | [15 findings](RESULTS.md#astra), including three conditional conflicts | 526 / 543 | 59 | 8 |
| [Fable 5.2][fable] · [#4][p4] | [63 observations](RESULTS.md#fable), objections and 207 checked quotations | 343 / 426 | 324 | 20 |
| [Kimi K3.1 Pro][kimi] · [#6][p6] | [Calendar calculations and two dissolution cases](RESULTS.md#kimi) | 554 / 568 | 19 | 12 |
| [Savant 1.4][savant] · [#3][p3] | [Alternative readings and arithmetic checks](RESULTS.md#savant) across 13 sections | 356 / 551 | 17 | 9 |
| [DeepSeek V4.1 Flash 1017][deepseek] · [#5][p5] | [22 cross-article checks](RESULTS.md#deepseek), all passing on the encoded text | 414 / 570 | 28 | 7 |

Each project divides the text differently. A “formalized” entry can link to a general rights classification or implement a full procedure. One invariant can bundle several checks. Findings overlap across runs, and proving that a quotation occurs in the text says nothing about its legal effect. The runs also varied in assistance and review rounds, so they cannot isolate the effect of context size.

<details>
<summary>Shared tests of the checkers</summary>

These synthetic inputs test whether the checker notices an invalid range, inconsistent seat counts or a mismatch between a label and the rule that changed. All five detected an impossible range with a minimum of 500 seats and a maximum of 100 in Congress. Changing the Constitutional Court’s size from 12 to 13 without adjusting its allocation exposed different checks.

| Run | Court issues flagged | Wrong source label for Art. 57 | Wrong source label for Art. 17.2 |
|---|---:|---|---|
| GPT-6.3-Astra | 3 | Missed | Flagged the limit, selected the ordinary procedure |
| Fable 5.2 | 3 | Missed | Missed |
| Kimi K3.1 Pro | 1 | Detected and kept the stricter procedure | Missed |
| Savant 1.4 | 1 | [Derives the article from the edit][typed] | No comparable field |
| DeepSeek V4.1 Flash 1017 | 2 | Missed | No comparable field |

The two inputs removed a succession preference (Art. 57) or changed a detention limit from 72 to 96 hours (Art. 17.2). In each pair the edit stayed the same. Where the interface allowed it, only the declared article changed to 69. “Missed” means the checker switched to the ordinary procedure without warning. The court count groups alerts about the same underlying issue. [Inspect the Lean tests and declaration counts](RESULTS.md#verification).

</details>

## Reproduce the results

`main` contains the [starting model for Articles 167 and 168](CE78/Reforma.lean), the source and this comparison. The five projects have separate APIs. In a full clone, use [`nix-shell`](shell.nix) or your own installation of [Lean and Lake](lean-toolchain).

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

The `lake env lean` commands verify the linked files and can succeed silently. For a remote build, run [`scripts/boat`](scripts/boat) from the revision you want to check.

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
