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
a set of hard-coded definitions.** The seed module hard-codes `protegido` as a
function; an amendment to art. 168 could not change it. Instead:

- `Constitucion` is a Lean structure holding every formalized rule as a value
  (Congress size range, protected parts under art. 168, majority thresholds,
  deadlines, competence tables).
- `vigente : Constitucion` is the text in force. The literal wording and the
  location of every apartado are generated from `source/BOE-A-1978-31229.xml`
  into `CE78/Texto.lean`; the rules are written by hand against it.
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

All phases are done; the coverage target is met and checked at build time
(`#guard coberturaCompleta (fun _ => true) cobertura` in
`CE78/Constitucion.lean`).

- **F0.** Lean 4.36.0 via Nix and elan, Lake project `CE78`, BOE text
  vendored, Boat CI and remote builds.
- **F1. Data model and skeleton.** `scripts/genera` turns the BOE XML into
  `CE78/Texto.lean` (every apartado with its location). Each module holds its
  `Reglas`, `vigente`, invariants and a `cobertura` list giving every apartado
  a status (`formalizado` or `declarativo`; an apartado with no entry is
  pending and fails the build). `Constitucion` has one field per module.
- **F2. Checker.** `lake exe ce78 comprobar` over the whole text, with the
  reference amendments in `CE78/Enmiendas/`.
- **F3. Procedures.** Legislation, decreto-ley, investiture, censure,
  confidence, dissolution, states of emergency, with termination and
  no-deadlock theorems.
- **F4. Organs.** Títulos II, III cap. 1, IV, VI, IX.
- **F5. Norm status.** Título I via arts. 53, 54, 55 and 81.
- **F6. Territory.** Título VIII, arts. 148-150 as relations.

## Open ends

- `CE78/Hallazgos/` lists 63 defects of the wording. 19 are proved; the other
  44 are readings whose quotations are proved. A jurist should review the
  readings, and the `objecion` field of each is where to start.
- The quotation proofs rest on `CE78/TextoCodigo.lean` being the same text as
  `CE78/Texto.lean`. Both come from the XML through `scripts/genera`, and a
  `#guard` in `CE78/Cita.lean` compares them by evaluation, not by a kernel
  proof: the kernel cannot unfold strings that long.

- Every `INTERPRETACIÓN:` paragraph is a reading choice a jurist should
  review; `grep -rn "INTERPRETACIÓN" CE78/` lists them.
  The ones that change results most, each kept as switchable data in
  `Reglas`: the direction of the flag duty in art. 4.2, the scope of the
  qualifier in art. 135.4, the referendum majority of art. 151.2, ratification
  by simple majority in art. 168.2, and "fuerza de ley" in art. 161.1 a).
- Modelling approximations: months count as 30 days and years as 365 when
  deadlines in different units are compared; proportional representation
  (arts. 68.3, 78.1) is checked with a tolerance of one seat;
  `provinciasNoInsulares := 47` comes from the provincial map, which the text
  does not state.
- Modules define some overlapping local types (reservations of law, pairs of
  chamber votes, conversions between deadline units). Moving them to
  `CE78/Base.lean` is a refactor with no change in meaning.
- Amendments are Lean files; a JSON format for non-Lean users is not built.
