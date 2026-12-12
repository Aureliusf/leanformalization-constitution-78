import CE78.Constitucion

/-!
# Reforma constitucional (Título X)

El procedimiento se calcula sobre el `Constitucion` **vigente**, de modo que
también cubre una enmienda de los propios arts. 167 y 168: si se protege el
art. 168, reformarlo pasa a exigir el procedimiento agravado.

Una `Enmienda` es un nombre, los artículos que toca y una edición del registro
`Constitucion`. `CE78.Checker` la aplica y compara invariantes.
-/

namespace CE78.Reforma

open CE78

/-- Alcance de una propuesta de reforma (art. 168.1). -/
inductive Alcance where
  /-- Revisión total. -/
  | total
  /-- Reforma parcial que afecta a los artículos indicados. -/
  | parcial (articulos : List Nat)
  deriving Repr, DecidableEq

/-- Los dos procedimientos del Título X. -/
inductive Procedimiento where
  /-- Art. 167. -/
  | ordinario
  /-- Art. 168. -/
  | agravado
  deriving Repr, DecidableEq

/-- Art. 168.1: el procedimiento agravado se aplica a la revisión total o a
una parcial que afecte a alguna parte protegida; si no, el art. 167.

INTERPRETACIÓN: se lee «afecte» como afectar al menos a un artículo de las
partes protegidas; una reforma que derogue una parte protegida sin citar sus
artículos queda fuera del cálculo y el checker la marca como inconsistente. -/
def procedimiento (c : Constitucion) : Alcance → Procedimiento
  | .total => .agravado
  | .parcial arts => if arts.any c.protegido then .agravado else .ordinario

/-- Una propuesta de enmienda. -/
structure Enmienda where
  /-- Nombre corto, para el informe. -/
  nombre : String
  /-- Qué cambia, en una línea. -/
  descripcion : String
  /-- Artículos que toca. -/
  articulos : List Nat
  /-- La edición del registro constitucional. -/
  edita : Constitucion → Constitucion

namespace Enmienda

/-- Alcance derivado de los artículos tocados. -/
def alcance (e : Enmienda) : Alcance := .parcial e.articulos

/-- Procedimiento que exige la enmienda bajo el texto `c`. -/
def procedimiento (e : Enmienda) (c : Constitucion) : Procedimiento :=
  Reforma.procedimiento c e.alcance

/-- Aplicar la enmienda. -/
def aplicar (e : Enmienda) (c : Constitucion) : Constitucion := e.edita c

end Enmienda

/-! ## Aprobación -/

/-- Art. 167.1–2.

INTERPRETACIÓN: se simplifica la secuencia (Comisión paritaria, votación del
texto, intento fallido) a la condición de votos que la cierra. -/
def aprobada167 (c : Constitucion) (congreso senado : Votacion) : Prop :=
  (c.reforma.mayoriaOrdinaria.cumple congreso ∧
    c.reforma.mayoriaOrdinaria.cumple senado) ∨
  (senado.mayoriaAbsoluta ∧ c.reforma.mayoriaOrdinariaCongreso.cumple congreso)

instance (c : Constitucion) (congreso senado : Votacion) :
    Decidable (aprobada167 c congreso senado) := by
  unfold aprobada167; infer_instance

/-- Art. 168.1–2: aprobación del principio por dos tercios de cada Cámara,
disolución, y aprobación del nuevo texto por dos tercios de las Cámaras
elegidas. -/
def aprobada168 (c : Constitucion) (principioC principioS textoC textoS : Votacion) : Prop :=
  c.reforma.mayoriaAgravada.cumple principioC ∧
  c.reforma.mayoriaAgravada.cumple principioS ∧
  c.reforma.mayoriaAgravada.cumple textoC ∧
  c.reforma.mayoriaAgravada.cumple textoS

instance (c : Constitucion) (pc ps tc ts : Votacion) :
    Decidable (aprobada168 c pc ps tc ts) := by
  unfold aprobada168; infer_instance

/-- Art. 167.3: una décima parte de los miembros de cualquiera de las Cámaras
puede pedir el referéndum. El `aFavor` de estas votaciones cuenta firmantes. -/
def solicitanReferendum (c : Constitucion) (congreso senado : Votacion) : Bool :=
  decide (c.reforma.referendumFraccion * congreso.aFavor ≥ congreso.miembros) ||
  decide (c.reforma.referendumFraccion * senado.aFavor ≥ senado.miembros)

/-- Art. 167.3 y 168.3: cuándo hay referéndum. -/
def hayReferendum (p : Procedimiento) (pide : Bool) : Bool :=
  p == .agravado || pide

/-- Art. 169: no puede iniciarse la reforma en tiempo de guerra ni con un
estado excepcional vigente. -/
def puedeIniciarse (guerra : Bool) (estado : Option EstadoExcepcional) : Bool :=
  !guerra && estado.isNone

/-! ## Consecuencias -/

/-- Toda reforma del Título preliminar va por el art. 168. -/
theorem art1_agravado : procedimiento vigente (.parcial [1]) = .agravado := by decide

/-- Lectura literal: reformar solo el art. 14 va por el art. 167. -/
theorem art14_ordinario : procedimiento vigente (.parcial [14]) = .ordinario := by decide

/-- El art. 168 no se protege a sí mismo: reformarlo va por el art. 167.
Es la base formal del debate sobre la «doble reforma». -/
theorem art168_ordinario : procedimiento vigente (.parcial [168]) = .ordinario := by decide

/-- La revisión total siempre es agravada (art. 168.1). -/
theorem total_agravado : procedimiento vigente .total = .agravado := by decide

/-- Añadir artículos a una reforma agravada la mantiene agravada. -/
theorem agravado_mono (c : Constitucion) (a b : List Nat)
    (h : procedimiento c (.parcial a) = .agravado) :
    procedimiento c (.parcial (a ++ b)) = .agravado := by
  simp only [procedimiento, List.any_append] at *
  split at h <;> simp_all

/-- Art. 169: en guerra no puede iniciarse una reforma. -/
theorem art169_guerra : puedeIniciarse true none = false := by decide

/-- Art. 169: con el estado de excepción vigente tampoco. -/
theorem art169_estado : puedeIniciarse false (some .excepcion) = false := by decide

/-- Art. 169: en paz y sin estados, sí. -/
theorem art169_paz : puedeIniciarse false none = true := by decide

/-- Por el art. 167.2, el Congreso puede sacar una reforma adelante con el
Senado por debajo de tres quintos. -/
theorem congreso_impone_167 :
    aprobada167 vigente ⟨350, 350, 234⟩ ⟨260, 260, 140⟩ ∧
      ¬ (Votacion.tresQuintos ⟨260, 260, 140⟩) := by
  decide

/-- Cuando el Senado alcanza tres quintos y el Congreso dos tercios, la vía del
art. 167.1 basta. -/
theorem aprobada167_of_tresQuintos {congreso senado : Votacion}
    (hc : congreso.tresQuintos) (hs : senado.tresQuintos) :
    aprobada167 vigente congreso senado :=
  .inl ⟨hc, hs⟩

end CE78.Reforma
