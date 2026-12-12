# Scope

## Goal

This document describes the original plan for a Lean 4 checker for the Constitución Española de 1978. The [five implementations](README.md#five-implementations) differ in scope and in how they represent amendments. The plan had three goals.

1. **Check the text in force.** Evaluate compositions, majorities, deadlines and procedures, and prove their properties.
2. **Prove structural consequences.** Establish who can amend what, which procedures terminate and which rights carry which protection.
3. **Compare proposed amendments.** Given an edit to the text, report which reform procedure it needs, which proved properties it keeps or breaks and which existing articles it contradicts.

Lean evaluates only what follows from the encoded rules. Courts settle disputed legal interpretations. This project makes no legal findings and proposes no constitutional reforms.

## Decisions

| Topic | Decision |
|---|---|
| Purpose | Executable checker with proofs and amendment comparison |
| Identifiers | Spanish, matching the source text |
| Text | Only the consolidated text in force from the 2026-12-10 BOE retrieval, including the 2026 reform of art. 69. Earlier wordings in the XML stay out of the model |
| Ambiguity | Literal reading. Code docstrings mark every reading choice with `INTERPRETACIÓN` |
| Dependencies | Lean core only. Add Mathlib only when a phase requires it |
| Compute | Builds, CI and batch checks run on Boat sandboxes |

## Architecture

Comparing amendments requires storing the constitution as data. The seed module hard-codes `protegido` as a function, so an amendment to art. 168 cannot change it. Five pieces make up the data model.

- `Constitucion` is a Lean structure holding every formalized rule as a value, including the Congress size range, protected parts under art. 168, majority thresholds, deadlines and competence tables.
- `vigente : Constitucion` holds the text in force, partly generated from `source/BOE-A-1978-31229.xml` and completed by hand.
- `Enmienda` represents a proposed edit as a named function `Constitucion → Constitucion` paired with the list of articles it touches.
- **Invariants** are decidable properties `Constitucion → Bool` paired with a proof that `vigente` satisfies them. General theorems target every `Constitucion` meeting stated hypotheses, so they continue to hold after any amendment that preserves those hypotheses.
- `lake exe ce78 comprobar <Enmienda>` computes the required procedure under art. 167 or 168 using the **current** text, including for edits to arts. 167 and 168 themselves. It also lists every invariant gained or lost and runs cross-article consistency checks, such as verifying that a new Senate composition fits art. 69 and that a new majority stays reachable.

Amendments live as Lean files under `CE78/Enmiendas/`. A JSON input format for non-Lean users can follow later.

Open-textured principles such as "dignidad de la persona" and "contenido esencial" stay outside the checker. For rights, the model records their protection level under art. 53, suspension rules under art. 55 and organic-law reservation under art. 81. Their substantive meaning stays outside the formal model.

Estatutos de Autonomía, organic laws, parliamentary standing orders, Constitutional Court case law, earlier wordings and the values in the preamble also remain out of scope.

## Boat

- **CI.** GitHub Actions runs on `runs-on: boat` via `.github/workflows/lean_action_ci.yml`.
- **Remote builds.** `scripts/boat` pushes the working tree to a sandbox started from the `ce78-lean-v4-36-0` snapshot with elan and the pinned toolchain, runs `lake build` or any requested command, and deletes the sandbox. Runs currently take about 20 s and cost $0.0002. Whenever `lean-toolchain` changes, the script builds a matching snapshot on first use.
- **Batch work.** Fan-out jobs launch one sandbox per shard to check every amendment in `CE78/Enmiendas/` against the invariant suite, regenerate the skeleton and handle builds once Mathlib enters the snapshot cache.

## Phases

- **F0, done.** Lean 4.36.0 via Nix and elan, Lake project `CE78`, vendored BOE text, seed module `CE78/Reforma.lean` for arts. 167 and 168, Boat CI and remote builds.
- **F1. Data model and skeleton.** Generate one Lean module per Título from the BOE XML. Each apartado gets its literal text as a docstring and a status of `formalizado`, `declarativo` or `pendiente`. Define `Constitucion`, `Enmienda` and the invariant type, and move the seed module onto them.
- **F2. Checker MVP.** Run `lake exe ce78 comprobar` on Título X with three test amendments. Add art. 14 to the art. 168 list under the ordinary procedure, which flips `art14_ordinario`. Amend art. 168 itself under the ordinary procedure, which flags the "doble reforma" path. Test a total revision under the aggravated procedure.
- **F3. Procedures.** Model Títulos III cap. 2, V and art. 116 covering legislation, investiture, censure, confidence and states of emergency, with the first termination and no-deadlock theorems.
- **F4. Organs.** Model Títulos II, III cap. 1, IV, VI and IX.
- **F5. Norm status.** Model Título I through arts. 53, 55 and 81.
- **F6. Territory.** Model Título VIII and arts. 148 to 150 as relations.
- **Coverage target.** Mark every apartado as either `formalizado` or `declarativo`.
