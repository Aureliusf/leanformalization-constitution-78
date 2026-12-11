import CE78.Constitucion

/-!
# Enmiendas constitucionales

Una `Enmienda` es una lista de `Cambio`s. Cada `Cambio` declara qué campo edita
y a qué artículo pertenece, de modo que el alcance de la reforma se deduce de
los cambios y no se declara por separado: no puede haber un cambio del Senado
declarado como art. 14.
-/

namespace CE78

/-- Nombre legible de un procedimiento. -/
def Procedimiento.descripcion : Procedimiento → String
  | .ordinario => "ordinario (art. 167)"
  | .agravado => "agravado (art. 168)"

/-- Edición elemental de la Constitución. Cada constructor corresponde a un dato
formalizado y lleva asociado su artículo. -/
inductive Cambio where
  /-- Revisión total: no edita nada, cambia el alcance. -/
  | revisionTotal
  | protegidos (rangos : List (Nat × Nat))
  | anadirProtegido (art : Nat)
  | mayoria167 (m : Mayoria)
  | mayoria168Principio (m : Mayoria)
  | mayoria168Texto (m : Mayoria)
  | congresoMinimo (n : Nat)
  | congresoMaximo (n : Nat)
  | senadoPorProvincia (n : Nat)
  | diputacionPermanenteMinima (n : Nat)
  | amparoArt14 (b : Bool)
  | amparoSeccion1 (rangos : List (Nat × Nat))
  | suspendiblesEstado (lista : List (Nat × Nat × Nat))
  | plazoDecretoLey (n : Nat)
  | alarmaMaxima (n : Nat)
  | capital (s : String)
  | tribunalConstitucionalTotal (n : Nat)
  | varonPreferido (b : Bool)

/-- Concatenación estructural, para que las listas concretas reduzcan. -/
def unir : List Nat → List Nat → List Nat
  | [], b => b
  | a :: as, b => a :: unir as b

namespace Cambio

/-- ¿Algún cambio toca el Título X? -/
def tocaTituloX : Cambio → Bool
  | .revisionTotal => true
  | .protegidos _ => true
  | .anadirProtegido _ => true
  | .mayoria167 _ => true
  | .mayoria168Principio _ => true
  | .mayoria168Texto _ => true
  | _ => false

/-- Artículos que toca un cambio.

INTERPRETACIÓN: un cambio de la lista de partes protegidas del art. 168 se
imputa al art. 168, que es la norma editada, no al artículo protegido. El efecto
sobre una futura reforma de ese artículo se consulta con `efectoSobre`. -/
def articulos : Cambio → List Nat
  | .revisionTotal => []
  | .protegidos _ => [168]
  | .anadirProtegido _ => [168]
  | .mayoria167 _ => [167]
  | .mayoria168Principio _ => [168]
  | .mayoria168Texto _ => [168]
  | .congresoMinimo _ => [68]
  | .congresoMaximo _ => [68]
  | .senadoPorProvincia _ => [69]
  | .diputacionPermanenteMinima _ => [78]
  | .amparoArt14 _ => [14, 53]
  | .amparoSeccion1 _ => [53]
  | .suspendiblesEstado _ => [55]
  | .plazoDecretoLey _ => [86]
  | .alarmaMaxima _ => [116]
  | .capital _ => [5]
  | .tribunalConstitucionalTotal _ => [159]
  | .varonPreferido _ => [57]

/-- Descripción legible de un cambio. -/
def descripcion : Cambio → String
  | .revisionTotal => "revisión total"
  | .protegidos _ => "art. 168: rangos protegidos"
  | .anadirProtegido _ => "art. 168: nuevo rango protegido"
  | .mayoria167 _ => "art. 167: mayoría"
  | .mayoria168Principio _ => "art. 168.1: mayoría del principio"
  | .mayoria168Texto _ => "art. 168.2: mayoría del texto"
  | .congresoMinimo _ => "art. 68: mínimo de Diputados"
  | .congresoMaximo _ => "art. 68: máximo de Diputados"
  | .senadoPorProvincia _ => "art. 69: Senadores por provincia"
  | .diputacionPermanenteMinima _ => "art. 78: mínimo de la Diputación Permanente"
  | .amparoArt14 _ => "arts. 14 y 53: amparo del art. 14"
  | .amparoSeccion1 _ => "art. 53: amparo de la Sección 1.ª"
  | .suspendiblesEstado _ => "art. 55: derechos suspendibles por estado"
  | .plazoDecretoLey _ => "art. 86: plazo del decreto-ley"
  | .alarmaMaxima _ => "art. 116: duración máxima del estado de alarma"
  | .capital _ => "art. 5: capital del Estado"
  | .tribunalConstitucionalTotal _ => "art. 159: miembros del Tribunal Constitucional"
  | .varonPreferido _ => "art. 57: preferencia del varón en la sucesión"

/-- Aplica un cambio a la Constitución. -/
def aplicar : Cambio → Constitucion → Constitucion
  | .revisionTotal, c => c
  | .protegidos rs, c => { c with reforma := { c.reforma with protegidos := rs } }
  | .anadirProtegido art, c => { c with reforma := { c.reforma with
      protegidos := (art, art) :: c.reforma.protegidos } }
  | .mayoria167 m, c => { c with reforma := { c.reforma with mayoria167 := m } }
  | .mayoria168Principio m, c => { c with reforma := { c.reforma with mayoria168Principio := m } }
  | .mayoria168Texto m, c => { c with reforma := { c.reforma with mayoria168Texto := m } }
  | .congresoMinimo n, c => { c with cortes :=
      { c.cortes with congreso := { c.cortes.congreso with minimo := n } } }
  | .congresoMaximo n, c => { c with cortes :=
      { c.cortes with congreso := { c.cortes.congreso with maximo := n } } }
  | .senadoPorProvincia n, c => { c with cortes :=
      { c.cortes with senado := { c.cortes.senado with porProvincia := n } } }
  | .diputacionPermanenteMinima n, c => { c with cortes :=
      { c.cortes with diputacionPermanenteMin := n } }
  | .amparoArt14 b, c => { c with derechos := { c.derechos with amparoArt14 := b } }
  | .amparoSeccion1 rs, c => { c with derechos := { c.derechos with amparoSeccion1 := rs } }
  | .suspendiblesEstado l, c => { c with derechos := { c.derechos with suspendiblesEstado := l } }
  | .plazoDecretoLey n, c => { c with legislativo := { c.legislativo with plazoDecretoLey := n } }
  | .alarmaMaxima n, c => { c with gobierno := { c.gobierno with alarmaMaxima := n } }
  | .capital s, c => { c with preliminar := { c.preliminar with capital := s } }
  | .tribunalConstitucionalTotal n, c => { c with tribunalConstitucional :=
      { c.tribunalConstitucional with total := n } }
  | .varonPreferido b, c => { c with corona := { c.corona with varonPreferido := b } }

/-- Todo cambio que no sea la revisión total declara al menos un artículo. -/
theorem articulos_no_vacio (k : Cambio) (h : k ≠ .revisionTotal) : k.articulos ≠ [] := by
  cases k <;> simp_all [articulos]

end Cambio

/-- Una enmienda es una lista de cambios con un nombre. -/
structure Enmienda where
  nombre : String
  cambios : List Cambio

namespace Enmienda

/-- ¿La enmienda declara una revisión total? -/
def tieneRevisionTotal : List Cambio → Bool
  | [] => false
  | .revisionTotal :: _ => true
  | _ :: resto => tieneRevisionTotal resto

/-- ¿Está `n` en la lista? -/
def contiene (n : Nat) : List Nat → Bool
  | [] => false
  | x :: xs => (n == x) || contiene n xs

/-- Elimina repetidos conservando el orden. -/
def sinRepetidos : List Nat → List Nat
  | [] => []
  | x :: xs => match contiene x xs with
    | true => sinRepetidos xs
    | false => x :: sinRepetidos xs

/-- Artículos de una lista de cambios. -/
def articulosDe : List Cambio → List Nat
  | [] => []
  | k :: ks => unir k.articulos (articulosDe ks)

/-- Artículos que toca la enmienda, deducidos de sus cambios. -/
def articulos (e : Enmienda) : List Nat :=
  sinRepetidos (articulosDe e.cambios)

/-- Alcance de la reforma, deducido de sus cambios. -/
def alcance (e : Enmienda) : Alcance :=
  match tieneRevisionTotal e.cambios with
  | true => .total
  | false => .parcial e.articulos

/-- Aplica una lista de cambios. -/
def aplicarCambios : List Cambio → Constitucion → Constitucion
  | [], c => c
  | k :: ks, c => aplicarCambios ks (k.aplicar c)

/-- Aplica la enmienda. -/
def aplicar (e : Enmienda) (c : Constitucion) : Constitucion :=
  aplicarCambios e.cambios c

/-- Procedimiento de la reforma bajo el texto en vigor. -/
def procedimientoActual (e : Enmienda) : Procedimiento :=
  vigente.procedimiento e.alcance

/-- Procedimiento de la reforma una vez aplicada. -/
def procedimientoTras (e : Enmienda) : Procedimiento :=
  (e.aplicar vigente).procedimiento e.alcance

/-- Procedimiento que tendría una futura reforma de `arts` tras aplicar la
enmienda. -/
def efectoSobre (e : Enmienda) (arts : List Nat) : Procedimiento :=
  (e.aplicar vigente).procedimiento (.parcial arts)

/-- ¿Se reforma el Título X por la vía ordinaria? Es la "doble reforma": el
art. 167 permite reformar los arts. 167 y 168 sin acudir al 168. -/
def algunTocaTituloX : List Cambio → Bool
  | [] => false
  | k :: ks => k.tocaTituloX || algunTocaTituloX ks

def dobleReforma (e : Enmienda) : Bool :=
  algunTocaTituloX e.cambios && e.procedimientoActual == .ordinario

/-- Invariantes que la enmienda rompe: valían antes y no después. -/
def invariantesRotos (e : Enmienda) : List String :=
  (invariantes.filter fun i =>
    i.propiedad vigente && !i.propiedad (e.aplicar vigente)).map (·.nombre)

/-- Invariantes que la enmienda gana: no valían antes y sí después. -/
def invariantesGanados (e : Enmienda) : List String :=
  (invariantes.filter fun i =>
    !i.propiedad vigente && i.propiedad (e.aplicar vigente)).map (·.nombre)

/-- Informe de la enmienda en texto plano. -/
def informe (e : Enmienda) : String :=
  let procedimiento :=
    if e.procedimientoActual == e.procedimientoTras then
      s!"procedimiento: {e.procedimientoActual.descripcion}"
    else
      s!"procedimiento: {e.procedimientoActual.descripcion} → {e.procedimientoTras.descripcion} tras la reforma"
  let alcanceTxt :=
    match e.alcance with
    | .total => "alcance: revisión total"
    | .parcial arts => s!"artículos: {arts}"
  let doble := if e.dobleReforma then
      "\n  aviso: doble reforma (se reforma el Título X por el art. 167)"
    else ""
  let rotos := e.invariantesRotos
  let ganados := e.invariantesGanados
  let rotosTxt := if rotos.isEmpty then "ninguno" else String.intercalate "; " rotos
  let ganadosTxt := if ganados.isEmpty then "ninguno" else String.intercalate "; " ganados
  s!"{e.nombre}\n  {procedimiento}\n  {alcanceTxt}{doble}\n  invariantes rotos: {rotosTxt}\n  invariantes ganados: {ganadosTxt}"

/-- El alcance es total exactamente si hay una revisión total entre los
cambios. -/
theorem alcance_total_iff (e : Enmienda) :
    e.alcance = .total ↔ tieneRevisionTotal e.cambios = true := by
  unfold alcance
  cases tieneRevisionTotal e.cambios <;> simp

/-- Si la enmienda es parcial, su alcance es la lista de artículos deducida de
los cambios. -/
theorem alcance_parcial (e : Enmienda) (h : tieneRevisionTotal e.cambios = false) :
    e.alcance = .parcial e.articulos := by
  unfold alcance
  rw [h]

end Enmienda

end CE78
