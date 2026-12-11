import CE78
import Lean

/-!
Auditoría de axiomas: `lake env lean scripts/axiomas.lean`.

Falla si algún teorema de `CE78` depende de un axioma distinto de `propext`,
`Quot.sound` y `Classical.choice` (por ejemplo `sorryAx` o `Lean.ofReduceBool`,
que introduce `native_decide`).
-/

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let permitidos := [``propext, ``Quot.sound, ``Classical.choice]
  let mut total := 0
  let mut malos : Array (Name × List Name) := #[]
  for (n, ci) in env.constants.toList do
    if (`CE78).isPrefixOf n && ci matches .thmInfo _ && !n.isInternal then
      total := total + 1
      let axs ← liftCoreM (collectAxioms n)
      let extra := axs.toList.filter (!permitidos.contains ·)
      if !extra.isEmpty then malos := malos.push (n, extra)
  for (n, extra) in malos do
    logError m!"{n} depende de {extra}"
  if malos.isEmpty then
    logInfo m!"{total} teoremas, solo axiomas estándar"
