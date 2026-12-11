import CE78.Constitucion

/-!
# Comprobador de enmiendas

Para cada `Enmienda` informa del procedimiento de reforma (bajo el texto
vigente), de los invariantes que rompe o gana y de los artículos que toca.
-/

namespace CE78

/-- Nombre legible de un procedimiento. -/
def Procedimiento.descripcion : Procedimiento → String
  | .ordinario => "ordinario (art. 167)"
  | .agravado => "agravado (art. 168)"

/-- Procedimiento de una enmienda bajo el texto en vigor. -/
def Enmienda.procedimientoActual (e : Enmienda) : Procedimiento :=
  vigente.procedimiento e.alcance

/-- Procedimiento de una enmienda una vez aplicada. -/
def Enmienda.procedimientoTras (e : Enmienda) : Procedimiento :=
  (e.aplicar vigente).procedimiento e.alcance

/-- Invariantes que la enmienda rompe: valían antes y no después. -/
def Enmienda.invariantesRotos (e : Enmienda) : List String :=
  (invariantes.filter fun i =>
    i.propiedad vigente && !i.propiedad (e.aplicar vigente)).map (·.nombre)

/-- Invariantes que la enmienda gana: no valían antes y sí después. -/
def Enmienda.invariantesGanados (e : Enmienda) : List String :=
  (invariantes.filter fun i =>
    !i.propiedad vigente && i.propiedad (e.aplicar vigente)).map (·.nombre)

/-- Artículos que toca una enmienda parcial. -/
def Enmienda.articulos (e : Enmienda) : List Nat :=
  match e.alcance with
  | .parcial arts => arts
  | .total => []

/-- Informe de una enmienda en texto plano. -/
def Enmienda.informe (e : Enmienda) : String :=
  let procedimiento :=
    if e.procedimientoActual == e.procedimientoTras then
      s!"procedimiento: {e.procedimientoActual.descripcion}"
    else
      s!"procedimiento: {e.procedimientoActual.descripcion} → {e.procedimientoTras.descripcion} tras la reforma"
  let articulos :=
    match e.alcance with
    | .total => "alcance: revisión total"
    | .parcial arts => s!"artículos: {arts}"
  let rotos := e.invariantesRotos
  let ganados := e.invariantesGanados
  let rotosTxt := if rotos.isEmpty then "ninguno" else String.intercalate "; " rotos
  let ganadosTxt := if ganados.isEmpty then "ninguno" else String.intercalate "; " ganados
  s!"{e.nombre}\n  {procedimiento}\n  {articulos}\n  invariantes rotos: {rotosTxt}\n  invariantes ganados: {ganadosTxt}"

/-- Busca una enmienda por nombre. -/
def buscarEnmienda (nombre : String) : Option Enmienda :=
  enmiendas.find? fun e => e.nombre == nombre

end CE78
