import CE78.Modelo

/-!
# Comprobación de enmiendas

El procedimiento se calcula siempre sobre la Constitución anterior. Así, una
reforma de los arts. 167-168 no elige retroactivamente su propio procedimiento.
-/

namespace CE78

/-- Cambio observable de un invariante, conservando ambos valores. -/
structure CambioInvariante where
  nombre : String
  antes : Bool
  despues : Bool
  deriving Repr, DecidableEq

/-- Campo modificado cuyas fuentes no aparecen todas en el alcance declarado. -/
structure Contradiccion where
  campo : String
  fuentesNoDeclaradas : List String
  deriving Repr, DecidableEq

/-- Resultado completo de contrastar una enmienda con el texto anterior. -/
structure Informe where
  enmienda : String
  procedimiento : Reforma.Procedimiento
  cambiosInvariantes : List CambioInvariante
  contradicciones : List Contradiccion
  deriving Repr

/-- Identificadores BOE de los artículos de una reforma parcial. -/
def articulosDeclarados : Reforma.Alcance → List String
  | .total => []
  | .parcial articulos disposiciones =>
      articulos.map (fun n => "a" ++ toString n) ++ disposiciones

/-- El procedimiento se decide bajo el texto vigente antes de aplicar la
edición, conforme a los arts. 167-169. -/
def procedimientoPara (c : Constitucion) (e : Enmienda) : Reforma.Procedimiento :=
  Reforma.procedimiento c.reforma e.alcance

/-- Artículo codificado por el identificador BOE `aN`. -/
def articuloDeFuente (f : String) : Option Nat :=
  -- Búsqueda estructural, sin `String.drop`/`toNat?`, que bloquean `decide`.
  (List.range' 1 169).find? (fun n => f == "a" ++ toString n)

/-- Alcance material: los preceptos declarados más las fuentes de todos los
campos realmente modificados. Impide rebajar el procedimiento declarando un
cambio y editando otro registro protegido. -/
def alcanceMaterial (c : Constitucion) (e : Enmienda) (campos : List Campo) :
    Reforma.Alcance :=
  match e.alcance with
  | .total => .total
  | .parcial articulos disposiciones =>
    let despues := e.aplicar c
    let cambiadas := (campos.filter (fun campo => !campo.igual c despues)).flatMap (·.fuentes)
    let declaradas := articulos.map (fun n => "a" ++ toString n) ++ disposiciones
    -- Las duplicadas no cambian `List.any`; evitar `eraseDups`, cuya
    -- recursión bien fundada no es reducible por `decide`.
    let fuentes := declaradas ++ cambiadas
    .parcial (fuentes.filterMap articuloDeFuente)
      (fuentes.filter (fun f => (articuloDeFuente f).isNone))

/-- Procedimiento calculado con el alcance material detectado por los campos. -/
def procedimientoMaterial (c : Constitucion) (e : Enmienda) (campos : List Campo) :
    Reforma.Procedimiento :=
  Reforma.procedimiento c.reforma (alcanceMaterial c e campos)

/-- Compara un campo y devuelve las fuentes modificadas no declaradas. Una
revisión total declara implícitamente todos los preceptos. -/
def contradiccionCampo (declaradas : List String) (total : Bool)
    (antes despues : Constitucion) (campo : Campo) : Option Contradiccion :=
  if campo.igual antes despues then none
  else
    let faltantes := if total then [] else campo.fuentes.filter (fun f => !declaradas.contains f)
    if faltantes.isEmpty then none else some ⟨campo.nombre, faltantes⟩

/-- Ejecuta la enmienda y compara invariants y campos registrados. Los
invariantes se evalúan en ambos textos; no se presupone que el original cumpla
ninguno. -/
def comprobar (c : Constitucion) (e : Enmienda)
    (campos : List Campo) (invariantes : List Invariante) : Informe :=
  let despues := e.aplicar c
  let declaradas := articulosDeclarados e.alcance
  let total := match e.alcance with | .total => true | .parcial _ _ => false
  let cambios := invariantes.filterMap fun inv =>
    let antes := inv.evaluar c
    let nueva := inv.evaluar despues
    if antes == nueva then none else some ⟨inv.nombre, antes, nueva⟩
  let contradicciones := campos.filterMap (contradiccionCampo declaradas total c despues)
  ⟨e.nombre, procedimientoMaterial c e campos, cambios, contradicciones⟩

/-- Comprobación contra el texto consolidado en vigor. -/
def comprobarVigente := comprobar vigente

/-- Una enmienda identidad no altera ningún invariante. -/
theorem identidad_sin_cambios (c : Constitucion) (campos : List Campo)
    (invariantes : List Invariante) (nombre : String) (alcance : Reforma.Alcance) :
    (comprobar c ⟨nombre, alcance, id⟩ campos invariantes).cambiosInvariantes = [] := by
  simp [comprobar]

/-- Una enmienda identidad no declara contradicciones con otros preceptos. -/
theorem identidad_sin_contradicciones (c : Constitucion) (campos : List Campo)
    (invariantes : List Invariante) (nombre : String) (alcance : Reforma.Alcance) :
    (comprobar c ⟨nombre, alcance, id⟩ campos invariantes).contradicciones = [] := by
  simp [comprobar, contradiccionCampo, Campo.reflexiva]

end CE78
