# AGENTS.md

## Goal

An executable checker for the Constitución Española de 1978, written in Lean 4
with proofs behind it. Given the text in force it evaluates and proves the
institutional rules; given a proposed amendment it reports the reform
procedure it needs, which proved properties it keeps or breaks, and which
articles it contradicts.

[SCOPE.md](SCOPE.md) holds the architecture (`Constitucion`, `vigente`,
`Enmienda`, invariants), the phases and what is out of scope. Read it before
starting a phase or adding a module.

## The literal text

`source/BOE-A-1978-31229.xml` is the only source of constitutional text: the
BOE consolidated text, provenance in [source/README.md](source/README.md).
Read it through `scripts/texto`:

```sh
scripts/texto 168          # one article
scripts/texto 66-69        # a range
scripts/texto da1 dt9 dd df preambulo
scripts/texto --lista      # every precepto and its BOE block id
```

It prints only the wording in force. Take every quotation and every number
(seat counts, majorities, deadlines) from its output; recalled text predates
the 2024 reform of art. 49 and the 2026 reform of art. 69. Lines marked
`[nota BOE]` are editorial notes, never constitutional text.

## Approach

- **Text in force only.** Earlier wordings stay out of the model.
- **Literal reading.** Every reading choice gets an `INTERPRETACIÓN:` paragraph
  in the docstring, stating the alternative reading it rejects. One choice,
  one paragraph, so each can be reviewed on its own.
- **Citations.** Every definition's docstring cites article and apartado
  (`Art. 168.1`). A definition with no citation is out of scope or a helper.
- **Constitution as data.** Rules live as values inside `Constitucion`, so an
  `Enmienda` can change them. `CE78/Reforma.lean` predates this and hard-codes
  `protegido`; F1 moves it.
- **Spanish identifiers**, without diacritics: `UpperCamelCase` types
  (`Votacion`), `lowerCamelCase` terms (`mayoriaAbsoluta`). Diacritics belong
  in docstrings and comments.

## Lean

Lean 4.36.0 core, no Mathlib, pinned in `lean-toolchain`. Locally, enter
`nix-shell` for `elan`, `lake` and `python3`.

- `lake build` checks everything; `lake env lean CE78/X.lean` checks one file.
- Tactics: `decide` for concrete facts about a `Constitucion` value, `omega`
  for linear arithmetic on `Nat` (majorities, deadlines), `simp` and `split`
  for case analysis.
- A `Prop` defined with `def` hides its decidability from `decide`. Use
  `abbrev`, or add `instance : Decidable (p x) := by unfold p; infer_instance`.
- Theorems rest on `propext`, `Quot.sound` and `Classical.choice` only.
  `native_decide` adds `Lean.ofReduceBool`, so it stays in the checker's
  evaluation code and out of theorems. Confirm with `#print axioms`.
- References: [Lean reference](https://lean-lang.org/doc/reference/latest/),
  [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/),
  [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/).

## Boat

Builds, CI and batch work run on [Boat](https://boat.dev) sandboxes. The
`boat` CLI is signed in; `boat <command> --help` documents every command.

- **Remote build:** `scripts/boat` pushes the working tree to a sandbox
  started from the toolchain snapshot (`ce78-lean-v4-36-0`), runs
  `lake build`, and deletes the sandbox. `scripts/boat <cmd>` runs any command
  from the repo root. `BOAT_TYPE=large` gives 8 vCPU and 16 GB.
- **Toolchain bump:** after changing `lean-toolchain`, `scripts/boat snapshot`
  builds the matching snapshot (the script also does it on first use).
- **Fan-out:** for batch work (every amendment against the invariant suite,
  shards of a long build), start one `scripts/boat <cmd>` per shard as
  parallel background jobs.
- **Interactive box:** `boat new --from ce78-lean-v4-36-0`, then `boat push`,
  `boat exec`, `boat ssh`. Finish with `boat delete <id> --yes`; a stopped box
  keeps billing for its snapshot.
- **CI:** `.github/workflows/lean_action_ci.yml` runs on `runs-on: boat`.
  `boat ci` lists jobs, `boat ci logs <job>` prints one job's log.
- **Cost:** about $0.036 per VM hour on the default size, paid from the Boat
  wallet. `boat limits` shows what is left.

## Workflow

1. Branch from `main`.
2. Before calling a change done: `scripts/boat` (or `lake build`) is green
   with no `sorry` warnings, and `#print axioms` on each new theorem lists
   only the three standard axioms.
3. Open a PR to `main`; CI on Boat is green before merge.
