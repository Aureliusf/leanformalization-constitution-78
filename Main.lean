import CE78.Enmiendas

open CE78

private def uso : IO Unit := do
  IO.println "Uso: lake exe ce78 comprobar <enmienda>"
  IO.println "Enmiendas registradas:"
  for e in Enmiendas.registradas do
    IO.println s!"  {e.nombre}"

def main (args : List String) : IO UInt32 := do
  match args with
  | ["comprobar", nombre] =>
      match Enmiendas.buscar nombre with
      | none =>
          IO.eprintln s!"Enmienda desconocida: {nombre}"
          uso
          return 2
      | some enmienda =>
          let informe := comprobarVigente enmienda campos invariantes
          IO.println (repr informe)
          return 0
  | _ =>
      uso
      return 2
