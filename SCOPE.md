# Scope

## Goal

Model the Constitución Española de 1978 in Lean 4 so that its institutional
rules can be type-checked and its structural consequences proved. Every Lean
definition points back to an article and apartado in the BOE text, and every
place where the text needs a reading choice is tagged `INTERPRETACIÓN`.

## What can and cannot be formalized

Roughly a third of the text is mechanical: compositions, majorities, deadlines,
procedures and the tables in arts. 148–149. That third is where proofs pay off.
The rest is principles and rights with open texture ("dignidad de la persona",
"contenido esencial"). For those, the project records their legal *status*
(protection level under art. 53, suspendability under art. 55, organic-law
reservation under art. 81) instead of their meaning.

| Layer | Content | Example theorem |
|---|---|---|
| 0. Text | Every precepto and apartado has a Lean name tied to its BOE block id | Coverage: every apartado is formalized, marked declarative, or pending |
| 1. Organs | Composition of Cortes, Gobierno, TC, CGPJ, Corona (succession) | Congress size is in [300, 400] (art. 68.1) |
| 2. Procedures | Reform (167–169), legislation (81–92), investiture (99), censure (113), confidence (112), states of emergency (116) | Investiture ends in a government or a dissolution within two months |
| 3. Norm status | Rights by protection level, reserved matters, hierarchy of sources | Every right with amparo protection sits in arts. 14–30 |
| 4. Territory | Competences in arts. 148–150 as relations between State and CCAA | Which matters are exclusive State competence under 149.1 |

Out of scope: Estatutos de Autonomía, organic laws, parliamentary rules, TC
case law (cited only to justify an `INTERPRETACIÓN`), and the preamble's values.

## Phases

- **F0, done.** Nix shell with elan, Lean 4.36.0, Lake project `CE78`, vendored
  BOE text, seed module `CE78/Reforma.lean` covering arts. 167–168.
- **F1. Text skeleton.** A generator reads `source/BOE-A-1978-31229.xml` and
  emits one Lean module per Título with each apartado as a docstring and a
  status marker. Gives a coverage number from day one and keeps the Lean
  tree aligned with the BOE structure.
- **F2. Procedures.** Títulos III cap. 2, V and X, plus art. 116. These have
  deadlines and vote thresholds, so they produce the first non-trivial
  theorems (termination, no deadlock, which paths need which majorities).
- **F3. Organs.** Títulos II, III cap. 1, IV, VI, IX.
- **F4. Norm status.** Título I via arts. 53, 55 and 81.
- **F5. Territory.** Título VIII.

## Open decisions

1. **Purpose.** Research or teaching artifact (proofs first) versus executable
   checker (`decide`-able definitions first). The seed leans executable.
2. **Identifier language.** Spanish, matching the source (current choice), or
   English for a wider Lean audience.
3. **Mathlib.** Not a dependency. Core `Nat` and `omega` cover thresholds and
   deadlines. Add it when a phase needs finsets or real arithmetic.
4. **Versions over time.** Model only the text in force, or parameterize by
   date so the 1992, 2011, 2024 and 2026 wordings are all checkable.
5. **Reading of ambiguous text.** Literal reading tagged `INTERPRETACIÓN`
   (current choice), or encode established TC doctrine where it exists.
