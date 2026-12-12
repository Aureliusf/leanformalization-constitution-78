import CE78
import CE78.Checker
import CE78.Consistencia
import CE78.Enmiendas

/-!
# `ce78`: el checker de la Constitución

  lake exe ce78 cobertura
  lake exe ce78 consistencia
  lake exe ce78 comprobar
  lake exe ce78 comprobar art14-protegido
-/

open CE78

def uso : String :=
  "uso:\n" ++
  "  lake exe ce78 cobertura              cobertura del texto\n" ++
  "  lake exe ce78 consistencia           chequeos cruzados entre artículos\n" ++
  "  lake exe ce78 comprobar              todas las enmiendas\n" ++
  "  lake exe ce78 comprobar <nombre>     una enmienda\n" ++
  "  lake exe ce78 enmiendas              lista las enmiendas"

def main (args : List String) : IO UInt32 := do
  match args with
  | ["cobertura"] =>
      IO.println Cobertura.resumen
      if Cobertura.coberturaCompleta then
        IO.println "cobertura completa"
      else
        IO.println s!"faltan por cubrir: {Cobertura.sinCubrir}"
        IO.println s!"pendientes: {Cobertura.pendientes}"
        IO.println s!"duplicados: {Cobertura.duplicados}"
      return 0
  | ["consistencia"] =>
      for ch in Consistencia.chequeos do
        IO.println s!"{if ch.pasa then "OK   " else "FALLA"} {ch.nombre}: {ch.descripcion}"
      IO.println Consistencia.resumen
      return 0
  | ["enmiendas"] =>
      for e in enmiendas do
        IO.println s!"{e.nombre}\t{e.descripcion}"
      return 0
  | ["comprobar"] =>
      for e in enmiendas do
        IO.println (Checker.comprobar e).render
        IO.println ""
      return 0
  | ["comprobar", nombre] =>
      match buscarEnmienda nombre with
      | some e =>
          IO.println (Checker.comprobar e).render
          return 0
      | none =>
          IO.eprintln s!"no hay enmienda {nombre}"
          return 1
  | _ =>
      IO.println uso
      return 1
