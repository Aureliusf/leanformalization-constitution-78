# Scope

## Goal

An executable checker for the Constitución Española de 1978, backed by Lean
proofs. It does three things:

1. **Check** the text in force: compositions, majorities, deadlines and
   procedures are evaluated and their properties proved.
2. **Prove** structural consequences (who can amend what, which procedures
   always terminate, which rights have which protection).
3. **Contrast** a proposed amendment with the established text: which reform
   procedure it needs, which proved properties it keeps, which it breaks, and
   which existing articles it contradicts.

## Decisions

| Topic | Decision |
|---|---|
| Purpose | Executable checker plus proofs, with amendment comparison |
| Identifiers | Spanish, matching the source |
| Text | Only the consolidated text in force (BOE retrieval of 2026-12-10, which includes the 2026 reform of art. 69). Earlier wordings in the XML are ignored |
| Ambiguity | Literal reading. Each reading choice is tagged `INTERPRETACIÓN` in the code |
| Dependencies | Lean core only |
| Compute | Builds, CI and batch checks run on Boat sandboxes |
| Coverage | Every apartado is either `formalizado` (a named definition or theorem) or `declarativo` (a concrete reason). `CE78.Cobertura.coberturaCompleta` proves there is no gap |

## Architecture

Comparing amendments forces one design choice: **the constitution is data, not
a set of hard-coded definitions.**

- `Constitucion` is a Lean structure holding every formalized rule as a value
  (Congress size range, Senate composition, protected parts under art. 168,
  majority thresholds, deadlines, competence fractions, the rights table).
- `vigente : Constitucion` is the text in force.
- An amendment, `Enmienda`, is a named edit `Constitucion → Constitucion` plus
  the list of articles it touches.
- **Invariants** are decidable properties `Constitucion → Bool` with a proof
  that `vigente` satisfies them. `CE78.Consistencia` adds cross-article checks
  (arts. 53/55/81 against the rights table, compositions, majority order). They check internal coherence (compositions
  sum, majority order, valid fractions, no duplicate rights), not the content
  of the rule being amended.
- The checker, `lake exe ce78 comprobar <Enmienda>`, reports:
  - the procedure (art. 167 or 168) computed under the **current** text, which
    also covers amendments to arts. 167 and 168 themselves;
  - every invariant that holds before and fails after, and vice versa;
  - consistency checks against the other articles (article numbers in range,
    rights inside the Título I table), and the "doble reforma" warning when an
    amendment changes the procedure it itself would need.

Amendments are written as Lean files under `CE78/Enmiendas/`. A JSON format
for non-Lean users can come later.

### The text catalogue

`CE78/Texto/` is generated from `source/BOE-A-1978-31229.xml` by
`scripts/generar.py`: one module per Título plus the preamble and the
disposiciones, one `Apartado` per paragraph of text in force. Each has a
stable global numeric `id`, a human `ref` and the literal wording. BOE
editorial notes are not constitutional text and are excluded.

The state of each apartado lives in its `CE78/Reglas/*.lean` module, in the
`cubiertos` list: `formalizado` names the definition or theorem that models it
and `declarativo` gives the reason it is not modelled. `CE78.Cobertura` joins
catalogue and states and proves total coverage.

### What is formalized

- **Título preliminar:** official language, flag, capital, armed forces,
  principles of legality.
- **Título I:** every right's legal status under arts. 53, 55 and 81 (level of
  protection, amparo, organic-law reservation, suspension in each state), not
  its open-textured meaning.
- **Título II:** succession order as a computable comparator, regency,
  tutorship, oaths, royal functions, countersignature.
- **Título III:** chamber composition, parliamentary statute, quorum,
  majorities, organic laws, legislative delegation, Decreto-ley, legislative
  initiative, Senate deadlines, treaties.
- **Título IV:** Government composition, investiture arithmetic, cessation,
  criminal responsibility, Administration principles.
- **Título V:** confidence, constructive censure, dissolution, states of
  alarm/exception/siege.
- **Título VI:** CGPJ and Supreme Court composition, judicial statute.
- **Título VII:** budget deadlines, stability limits, tax power, public domain,
  Court of Accounts.
- **Título VIII:** autonomic initiative thresholds, statute procedure,
  competence lists of arts. 148–150, coercion, financing.
- **Título IX:** Tribunal Constitucional composition, terms, legitimation,
  effects of judgments.
- **Título X:** arts. 166–169 and the amendment engine.
- **Disposiciones:** checkable dates and thresholds; the rest marked
  declarative.

What stays out of the checker: open-textured principles ("dignidad de la
persona", "contenido esencial"). Estatutos de Autonomía, organic laws,
parliamentary rules, TC case law and earlier wordings are out of scope; the
Constitution's references to them are recorded as declarative where no
checkable rule remains.

## Boat

- **CI** runs on `runs-on: boat` (`.github/workflows/lean_action_ci.yml`).
- **Remote builds**: `scripts/boat` pushes the working tree to a sandbox
  started from the `ce78-lean-v4-36-0` snapshot (elan plus the pinned
  toolchain), runs `lake build` or any command given, and deletes the
  sandbox. When `lean-toolchain` changes, the script builds the matching
  snapshot on first use.
- **Batch work** that fans out goes to one sandbox per shard.

## Phases

- **F0, done.** Lean 4.36.0 via Nix and elan, Lake project `CE78`, BOE text
  vendored, Boat CI and remote builds.
- **F1, done.** Generator from the BOE XML, `Constitucion` and `Enmienda`, the
  invariant type, and the seed reform module moved onto them.
- **F2, done.** Checker on Título X with example amendments: add art. 14 to
  the art. 168 list, amend art. 168 itself (doble reforma), total revision.
- **F3, done.** Títulos III, IV and V: legislation, investiture, censure,
  confidence, states of emergency, with deadline and majority theorems.
- **F4, done.** Títulos II, VI, IX: Corona succession, judicial power,
  Tribunal Constitucional.
- **F5, done.** Título I via arts. 53, 55 and 81: the rights table and its
  suspension and amparo theorems.
- **F6, done.** Título VIII: initiative thresholds, statute procedure and
  competence tables.
- **Coverage target, met.** Every apartado is formalized or marked
  declarativo; `CE78.Cobertura.coberturaCompleta` proves it.
