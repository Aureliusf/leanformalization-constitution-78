import CE78.Comprobador

open CE78

/-- `ce78 comprobar` comprueba todas las enmiendas de prueba;
`ce78 comprobar <nombre>` comprueba una. -/
def main (args : List String) : IO UInt32 := do
  match args with
  | ["comprobar"] =>
      for e in enmiendas do
        IO.println (e.informe ++ "\n")
      return 0
  | ["comprobar", nombre] =>
      match buscarEnmienda nombre with
      | some e => IO.println e.informe; return 0
      | none =>
          IO.eprintln s!"no hay enmienda {nombre}.\nEnmiendas disponibles:"
          for e in enmiendas do
            IO.eprintln s!"  - {e.nombre}"
          return 1
  | _ =>
      IO.eprintln "uso: ce78 comprobar [nombre]"
      return 1
