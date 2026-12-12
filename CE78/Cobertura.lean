import CE78.Reglas.Preambulo
import CE78.Reglas.Preliminar
import CE78.Reglas.Derechos
import CE78.Reglas.Corona
import CE78.Reglas.Cortes
import CE78.Reglas.Gobierno
import CE78.Reglas.Relaciones
import CE78.Reglas.Justicia
import CE78.Reglas.Hacienda
import CE78.Reglas.Territorio
import CE78.Reglas.TribunalConstitucional
import CE78.Reglas.Reforma
import CE78.Reglas.Disposiciones

/-!
# Cobertura del texto

Une el catálogo literal (`CE78.Texto`) con el estado que cada módulo de reglas
declara en `cubiertos`. `coberturaCompleta` exige dos cosas: que no sobre ni
falte ningún apartado y que ninguno siga marcado `pendiente`.
-/

namespace CE78.Cobertura

open CE78.Texto

/-- Estados de todos los apartados, en el orden de los módulos. -/
def cubiertos : List (Nat × Estado) :=
  Reglas.Preambulo.cubiertos ++
  Reglas.Preliminar.cubiertos ++
  Reglas.Derechos.cubiertos ++
  Reglas.Corona.cubiertos ++
  Reglas.Cortes.cubiertos ++
  Reglas.Gobierno.cubiertos ++
  Reglas.Relaciones.cubiertos ++
  Reglas.Justicia.cubiertos ++
  Reglas.Hacienda.cubiertos ++
  Reglas.Territorio.cubiertos ++
  Reglas.TribunalConstitucional.cubiertos ++
  Reglas.Reforma.cubiertos ++
  Reglas.Disposiciones.cubiertos

/-- ¿Tiene estado declarado este apartado? -/
def cubierto (i : Nat) : Bool := cubiertos.any (fun p => p.1 == i)

/-- Estado de un apartado, si lo tiene. -/
def estado (i : Nat) : Option Estado :=
  (cubiertos.find? (fun p => p.1 == i)).map (·.2)

/-- Apartados del catálogo sin estado declarado. -/
def sinCubrir : List Nat := ids.filter (fun i => !cubierto i)

/-- Apartados que siguen marcados `pendiente`. -/
def pendientes : List Nat :=
  cubiertos.filterMap (fun p => match p.2 with
    | .pendiente => some p.1
    | _ => none)

/-- Apartados con más de un estado declarado. -/
def duplicados : List Nat :=
  (cubiertos.map (·.1)).filter (fun i => 1 < (cubiertos.filter (·.1 == i)).length)

/-- La cobertura es completa si no falta, no sobra y no queda nada pendiente. -/
def coberturaCompleta : Bool :=
  sinCubrir.isEmpty && pendientes.isEmpty && duplicados.isEmpty

/-- Número de apartados del catálogo. -/
def total : Nat := ids.length

/-- Número de apartados con modelo propio. -/
def formalizados : Nat :=
  (cubiertos.filter (fun p => match p.2 with
    | .formalizado _ => true
    | _ => false)).length

/-- Número de apartados declarativos. -/
def declarativos : Nat :=
  (cubiertos.filter (fun p => match p.2 with
    | .declarativo _ => true
    | _ => false)).length

/-- Resumen legible para el checker. -/
def resumen : String :=
  s!"{total} apartados: {formalizados} formalizados, \
     {declarativos} declarativos, {pendientes.length} pendientes, \
     {sinCubrir.length} sin cubrir"

/-! ## La cobertura, probada -/

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 20000000 in
/-- No falta ningún apartado, no hay duplicados y ninguno queda pendiente. -/
theorem coberturaCompleta_probada : coberturaCompleta = true := by
  decide

end CE78.Cobertura
