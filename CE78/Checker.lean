import CE78.Invariantes
import CE78.Cobertura
import CE78.Reforma

/-!
# El checker

`comprobar e` aplica una `Enmienda` al texto en vigor y produce un informe:
procedimiento exigido, invariantes que rompe o restaura y contradicciones con
el resto del articulado.
-/

namespace CE78.Checker

open CE78 CE78.Reforma

/-- Nombre legible de un procedimiento. -/
def nombreProcedimiento : Procedimiento → String
  | .ordinario => "ordinario (art. 167)"
  | .agravado => "agravado (art. 168)"

/-- Nombres de una lista de invariantes. -/
def nombres (is : List Invariante) : String :=
  if is.isEmpty then "ninguno"
  else String.intercalate ", " (is.map (·.nombre))

/-- Artículos declarados por la enmienda que no existen en el texto. -/
def articulosFueraDeRango (e : Enmienda) : List Nat :=
  e.articulos.filter (fun n => n < 1 || 169 < n)

/-- Derechos que la enmienda deja fuera del Título I. -/
def derechosFueraDeRango (c : Constitucion) : List Nat :=
  (c.derechos.filter (fun d => d.articulo < 14 || 55 < d.articulo)).map (·.articulo)

/-- Contradicciones detectables sin interpretar el contenido de la enmienda. -/
def contradicciones (e : Enmienda) (despues : Constitucion) : List String :=
  let fuera := articulosFueraDeRango e
  let derechos := derechosFueraDeRango despues
  (if fuera.isEmpty then []
   else [s!"artículos inexistentes: {fuera}"]) ++
  (if derechos.isEmpty then []
   else [s!"derechos fuera del Título I: {derechos}"]) ++
  (if e.articulos.isEmpty then ["la enmienda no declara qué artículos toca"] else [])

/-- Avisos: cosas que el checker observa sin calificarlas de contradicción.

El principal es la «doble reforma»: una enmienda que cambia el procedimiento
que ella misma habría necesitado si se aplicara antes de aprobarse. -/
def advertencias (e : Enmienda) (despues : Constitucion) : List String :=
  if procedimiento despues e.alcance ≠ procedimiento vigente e.alcance
  then ["la enmienda cambiaría el procedimiento que ella misma exige (doble reforma)"]
  else []

/-- Informe de una enmienda. -/
structure Informe where
  /-- La enmienda evaluada. -/
  enmienda : Enmienda
  /-- Procedimiento que exige el texto en vigor. -/
  procedimiento : Procedimiento
  /-- El registro resultante de aplicarla. -/
  despues : Constitucion
  /-- Invariantes que se pierden. -/
  rotos : List Invariante
  /-- Invariantes que se ganan. -/
  restaurados : List Invariante
  /-- Contradicciones detectadas. -/
  contradicciones : List String
  /-- Avisos que no impiden aprobar la enmienda. -/
  advertencias : List String

/-- Aplicar la enmienda y comparar invariantes. -/
def comprobar (e : Enmienda) : Informe :=
  let despues := e.aplicar vigente
  { enmienda := e
    procedimiento := e.procedimiento vigente
    despues := despues
    rotos := rotosPor vigente despues
    restaurados := restauradosPor vigente despues
    contradicciones := contradicciones e despues
    advertencias := advertencias e despues }

/-- Veredicto del informe. -/
def Informe.veredicto (i : Informe) : String :=
  if !i.contradicciones.isEmpty then "CONTRADICTORIA"
  else if !i.rotos.isEmpty then "ROMPE INVARIANTES"
  else "COMPATIBLE"

/-- Informe legible. -/
def Informe.render (i : Informe) : String :=
  let e := i.enmienda
  s!"Enmienda: {e.nombre}\n" ++
  s!"  {e.descripcion}\n" ++
  s!"  artículos: {e.articulos}\n" ++
  s!"  procedimiento exigido por el texto vigente: {nombreProcedimiento i.procedimiento}\n" ++
  s!"  invariantes rotos: {nombres i.rotos}\n" ++
  s!"  invariantes restaurados: {nombres i.restaurados}\n" ++
  s!"  contradicciones: {if i.contradicciones.isEmpty then "ninguna" else String.intercalate "; " i.contradicciones}\n" ++
  s!"  avisos: {if i.advertencias.isEmpty then "ninguno" else String.intercalate "; " i.advertencias}\n" ++
  s!"  veredicto: {i.veredicto}"

/-- Comprobar todas las enmiendas de una lista. -/
def comprobarTodas (es : List Enmienda) : List Informe := es.map comprobar

/-- ¿Alguna enmienda rompe invariantes o es contradictoria? -/
def todasCompatibles (es : List Enmienda) : Bool :=
  (comprobarTodas es).all (fun (i : Informe) => i.contradicciones.isEmpty && i.rotos.isEmpty)

end CE78.Checker
