import Lean
import CE78
open Lean Elab Command
run_cmd do
  let mut n : Nat := 0
  for (nombre, info) in (← getEnv).constants do
    if (`CE78).isPrefixOf nombre && info.isTheorem && !nombre.isInternal then
      let axiomas ← Lean.collectAxioms nombre
      for ax in axiomas do
        unless [`propext, `Quot.sound, `Classical.choice].contains ax do
          throwError "Axioma inesperado {ax} en {nombre}"
      elabCommand (← `(#print axioms $(mkIdent nombre)))
      n := n + 1
  logInfo m!"{n} teoremas"
