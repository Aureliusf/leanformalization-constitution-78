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

Comparing amendments forces one design choice: **the constitution is data, not
a set of hard-coded definitions.** Every procedure takes its rules from a
`Reglas*` record, so an amendment can change them. Instead:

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

Example amendments are compiled in `CE78/Enmiendas.lean`. New amendments are
written as Lean values and added to that registry. A JSON format for non-Lean
users can come later.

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

- **F0, done.** Lean 4.36.0 via Nix and elan, Lake project `CE78`, BOE text
  vendored, seed module `CE78/Reforma.lean` (arts. 167–168), Boat CI and
  remote builds.
- **F1, done.** Data model and generated BOE skeleton. Every paragraph has its
  text as a docstring, a hand-maintained status and a model module.
- **F2, done.** `lake exe ce78 comprobar` covers Título X and linked fields.
  The examples test art. 14, art. 168, total revision, unreachable thresholds,
  incoherent Chamber compositions and undeclared impacts. A two-step example
  evaluates the "doble reforma" path under successive texts.
- **F3, done.** Executable legislation, investiture, censure, confidence and
  states of emergency. Includes termination, deadline and no-deadlock
  theorems, with composition-validated votes.
- **F4, done.** Organs, mandates, succession, judicial governance and the
  Constitutional Court are data-backed, including all Government institutions.
- **F5, done.** Rights, legal status and person-specific suspension under Title
  I, with linked organic-law and amparo consistency checks.
- **F6, done.** Title VIII, arts. 148-150 as relations, with explicit Statute
  exceptions, valid expansions and composition-validated votes.
- **Coverage target:** every apartado formalized or marked `declarativo`.
