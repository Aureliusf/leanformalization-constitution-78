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
| Dependencies | Lean core only. Mathlib gets added when a phase needs it |
| Compute | Builds, CI and batch checks run on Boat sandboxes |

## Architecture

The checker represents **the constitution as data**. The reform procedure
reads the protection list from the constitution being evaluated.

- `Constitucion` is a Lean structure holding every formalized rule as a value
  (Congress size range, protected parts under art. 168, majority thresholds,
  deadlines, competence tables).
- `vigente : Constitucion` is the text in force, generated in part from
  `source/BOE-A-1978-31229.xml` and filled in by hand.
- An amendment, `Enmienda`, is a named edit `Constitucion → Constitucion` plus
  the list of articles it touches.
- **Invariants** are decidable properties `Constitucion → Bool` with a proof
  that `vigente` satisfies them. General theorems are stated for every
  `Constitucion` that meets some hypotheses, so they keep holding after any
  amendment that preserves those hypotheses.
- The checker, `lake exe ce78 comprobar <Enmienda>`, reports:
  - the procedure (art. 167 or 168) computed under the **current** text, which
    also covers amendments to arts. 167 and 168 themselves;
  - every invariant that holds before and fails after, and vice versa;
  - consistency checks against the other articles (a new Senate composition
    has to fit art. 69, a new majority has to stay reachable).

Amendments are written as Lean files under `CE78/Enmiendas/`. A JSON format
for non-Lean users can come later.

What stays out of the checker: open-textured principles ("dignidad de la
persona", "contenido esencial"). For rights, the project records their legal
status (protection level under art. 53, suspension under art. 55, organic-law
reservation under art. 81), not their meaning.

Also out of scope: Estatutos de Autonomía, organic laws, parliamentary rules,
TC case law, earlier wordings, the preamble's values.

## Boat

- **CI** runs on `runs-on: boat` (`.github/workflows/lean_action_ci.yml`).
- **Remote builds**: `scripts/boat` pushes the working tree to a sandbox
  started from the `ce78-lean-v4-36-0` snapshot (elan plus the pinned
  toolchain), runs `lake build` or any command given, and deletes the
  sandbox. About 20 s and $0.0002 per run today. When `lean-toolchain`
  changes, the script builds the matching snapshot on first use.
- **Batch work** that fans out goes to one sandbox per shard: checking every
  amendment in `CE78/Enmiendas/` against the invariant suite, regenerating the
  skeleton, and builds once Mathlib is in (its cache lives in the snapshot).

## Phases

The implementation covers F0 through F6. See [README.md](README.md) for
commands, coverage units and interpretation boundaries. The checked index
also includes the preliminary title, Title VII and all closing provisions.

- **F0, done.** Lean 4.36.0 via Nix and elan, Lake project `CE78`, BOE text
  vendored, seed module `CE78/Reforma.lean` (arts. 167–168), Boat CI and
  remote builds.
- **F1. Data model and skeleton.** Generator from the BOE XML to one Lean
  module per Título, each apartado with its text as a docstring and a status
  (`formalizado`, `declarativo`, `pendiente`). Define `Constitucion`,
  `Enmienda` and the invariant type. The seed queries now use the amendable rules.
- **F2. Checker MVP.** `lake exe ce78 comprobar` on Título X. Test amendments:
  add art. 14 to the art. 168 list (ordinary procedure, flips
  `art14_ordinario`); amend art. 168 itself (ordinary procedure, flags the
  "doble reforma" path); a total revision (aggravated).
- **F3. Procedures.** Títulos III cap. 2, V and art. 116: legislation,
  investiture, censure, confidence, states of emergency. First termination
  and no-deadlock theorems.
- **F4. Organs.** Títulos II, III cap. 1, IV, VI, IX.
- **F5. Norm status.** Título I via arts. 53, 55 and 81.
- **F6. Territory.** Título VIII, arts. 148–150 as relations.
- **Coverage target:** every apartado formalized or marked `declarativo`.
