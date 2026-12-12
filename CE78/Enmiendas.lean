import CE78.Enmiendas.Art14Protegido
import CE78.Enmiendas.Art168Protegido
import CE78.Enmiendas.TCDescuadrado
import CE78.Enmiendas.AmparoRetirado
import CE78.Enmiendas.MayoriaAgravadaDebil
import CE78.Enmiendas.FraccionTerritorial
import CE78.Enmiendas.CongresoAmpliado

/-!
# Registro de enmiendas

Las enmiendas que el checker conoce por nombre. Añadir una es importarla aquí
y sumarla a `enmiendas`.
-/

namespace CE78

open CE78.Reforma

/-- Todas las enmiendas de ejemplo. -/
def enmiendas : List Enmienda :=
  [ Enmiendas.Art14Protegido.enmienda
  , Enmiendas.Art168Protegido.enmienda
  , Enmiendas.TCDescuadrado.enmienda
  , Enmiendas.AmparoRetirado.enmienda
  , Enmiendas.MayoriaAgravadaDebil.enmienda
  , Enmiendas.FraccionTerritorial.enmienda
  , Enmiendas.CongresoAmpliado.enmienda ]

/-- Buscar una enmienda por nombre. -/
def buscarEnmienda (nombre : String) : Option Enmienda :=
  enmiendas.find? (fun e => e.nombre == nombre)

end CE78
