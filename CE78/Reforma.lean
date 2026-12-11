import CE78.Nucleo

/-!
# Título X. De la reforma constitucional (arts. 166 a 169)

Modela qué procedimiento de reforma corresponde a una propuesta y qué mayorías
exige cada uno. Los datos del Título X viven en `MarcoReforma`, de modo que una
`Enmienda` pueda cambiarlos.

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`).
-/

namespace CE78.Reforma

/-- Datos del Título X que una reforma puede cambiar. -/
structure MarcoReforma where
  /-- Art. 168.1: partes protegidas por el procedimiento agravado, como rangos
  de artículos inclusive. -/
  protegidos : List (Nat × Nat)
  /-- Art. 167.1: mayoría de cada Cámara. -/
  mayoria167 : Mayoria
  /-- Art. 167.2: mayoría del Congreso si no hay acuerdo. -/
  mayoria167Congreso : Mayoria
  /-- Art. 167.2: mayoría exigida al Senado en ese caso. -/
  mayoria167Senado : Mayoria
  /-- Art. 168.1: mayoría del principio de reforma. -/
  mayoria168Principio : Mayoria
  /-- Art. 168.2: mayoría del nuevo texto. -/
  mayoria168Texto : Mayoria
  /-- Art. 167.3: plazo, en días, para pedir el referéndum. -/
  plazoPeticionReferendum : Nat
  deriving Repr

/-- El Título X tal como está en vigor.

INTERPRETACIÓN: las mayorías cualificadas se cuentan sobre los miembros de
derecho de cada Cámara (véase `Votacion`). -/
def vigente : MarcoReforma where
  protegidos := [(1, 9), (15, 29), (56, 65)]
  mayoria167 := .tresQuintos
  mayoria167Congreso := .dosTercios
  mayoria167Senado := .absoluta
  mayoria168Principio := .dosTercios
  mayoria168Texto := .dosTercios
  plazoPeticionReferendum := 15

/-- Art. 168.1: ¿cae el artículo en una parte protegida?

INTERPRETACIÓN: se leen literalmente los rangos del art. 168.1. La Sección 1.ª
del Capítulo segundo del Título I son los arts. 15 a 29, de modo que el art. 14
queda fuera y el art. 49 (reformado en 2024) dentro. -/
def protegido (m : MarcoReforma) (art : Nat) : Bool :=
  enRangos m.protegidos art

/-- Auxiliar: ¿algún artículo de la lista está protegido? -/
def algunProtegido (m : MarcoReforma) : List Nat → Bool
  | [] => false
  | a :: resto => protegido m a || algunProtegido m resto

/-- Art. 168.1: el procedimiento agravado se aplica a la revisión total o a una
parcial que afecte a alguna parte protegida; si no, el art. 167. -/
def procedimiento (m : MarcoReforma) : Alcance → Procedimiento
  | .total => .agravado
  | .parcial arts =>
      match algunProtegido m arts with
      | true => .agravado
      | false => .ordinario

/-- Art. 167.1–2.

INTERPRETACIÓN: se simplifica la secuencia (Comisión paritaria, votación del
texto, intento fallido) a la condición de votos que la cierra. -/
def aprobada167 (m : MarcoReforma) (congreso senado : Votacion) : Prop :=
  (congreso.cumple m.mayoria167 ∧ senado.cumple m.mayoria167) ∨
  (senado.cumple m.mayoria167Senado ∧ congreso.cumple m.mayoria167Congreso)

instance (m : MarcoReforma) (c s : Votacion) : Decidable (aprobada167 m c s) := by
  unfold aprobada167; infer_instance

/-- Art. 168.1–2: aprobación del principio por la mayoría exigida en cada
Cámara, disolución, y aprobación del nuevo texto por las Cámaras elegidas. -/
def aprobada168 (m : MarcoReforma) (principioC principioS textoC textoS : Votacion) : Prop :=
  principioC.cumple m.mayoria168Principio ∧ principioS.cumple m.mayoria168Principio ∧
  textoC.cumple m.mayoria168Texto ∧ textoS.cumple m.mayoria168Texto

instance (m : MarcoReforma) (pc ps tc ts : Votacion) : Decidable (aprobada168 m pc ps tc ts) := by
  unfold aprobada168; infer_instance

/-- Art. 167.3: el referéndum es obligatorio si lo pide una décima parte de los
miembros de cualquiera de las Cámaras. Art. 168.3: siempre. -/
def hayReferendum : Procedimiento → (pideReferendum : Bool) → Bool
  | .agravado, _ => true
  | .ordinario, pide => pide

/-! ## Iniciativa y límites temporales (arts. 166 y 169) -/

/-- Art. 166: la iniciativa de reforma se ejerce por los cauces del art. 87.1
y 2 (Gobierno, Congreso, Senado y Asambleas de las Comunidades Autónomas). -/
structure IniciativaReforma where
  gobierno : Bool
  congreso : Bool
  senado : Bool
  asambleasCCAA : Bool
  /-- Art. 87.3: iniciativa popular. El art. 166 no la recoge. -/
  iniciativaPopular : Bool

/-- Art. 166: la iniciativa es válida por alguno de los cauces del art. 87.1
y 2, sin la iniciativa popular del art. 87.3. -/
def IniciativaReforma.valida (i : IniciativaReforma) : Bool :=
  !i.iniciativaPopular &&
  (i.gobierno || i.congreso || i.senado || i.asambleasCCAA)

/-- Art. 166: la iniciativa del Gobierno es válida. -/
theorem iniciativa_gobierno : (IniciativaReforma.valida ⟨true, false, false, false, false⟩) = true := rfl

/-- Art. 166: la iniciativa popular no vale para reformar la Constitución. -/
theorem iniciativa_popular_invalida :
    (IniciativaReforma.valida ⟨false, false, false, false, true⟩) = false := rfl

/-- Art. 169: no puede iniciarse la reforma en tiempo de guerra ni mientras
esté vigente un estado del art. 116. -/
def reformaPermitida (guerra estado116 : Bool) : Bool :=
  !(guerra || estado116)

/-- Art. 169: en tiempo de guerra no puede iniciarse la reforma. -/
theorem no_reforma_en_guerra : reformaPermitida true false = false := rfl

/-- Art. 169: con el estado de alarma declarado no puede iniciarse la
reforma. -/
theorem no_reforma_en_estado : reformaPermitida false true = false := rfl

/-- Art. 169: en situación normal la reforma puede iniciarse. -/
theorem reforma_en_normalidad : reformaPermitida false false = true := rfl

/-! ## Consecuencias sobre el texto en vigor -/

/-- Toda reforma del Título preliminar va por el art. 168. -/
theorem art1_agravado : procedimiento vigente (.parcial [1]) = .agravado := by
  simp [procedimiento, algunProtegido, protegido, enRangos, vigente]

/-- Lectura literal: reformar solo el art. 14 va por el art. 167. -/
theorem art14_ordinario : procedimiento vigente (.parcial [14]) = .ordinario := by
  simp [procedimiento, algunProtegido, protegido, enRangos, vigente]

/-- El art. 168 no se protege a sí mismo: reformarlo va por el art. 167.
Es la base formal del debate sobre la "doble reforma". -/
theorem art168_ordinario : procedimiento vigente (.parcial [168]) = .ordinario := by
  simp [procedimiento, algunProtegido, protegido, enRangos, vigente]

/-- Caso general del `match` que define el procedimiento. -/
theorem match_agravado (b : Bool) :
    (match b with
     | true => Procedimiento.agravado
     | false => Procedimiento.ordinario) = .agravado ↔ b = true := by
  cases b <;> simp

/-- Caracterización del procedimiento agravado para una reforma parcial. -/
theorem agravado_iff (m : MarcoReforma) (a : List Nat) :
    procedimiento m (.parcial a) = .agravado ↔
      algunProtegido m a = true := by
  unfold procedimiento
  exact match_agravado _

/-- Auxiliar: `algunProtegido` sobre una lista concatenada. -/
theorem algunProtegido_append (m : MarcoReforma) (a b : List Nat) :
    algunProtegido m (a ++ b) = (algunProtegido m a || algunProtegido m b) := by
  induction a with
  | nil => simp [algunProtegido]
  | cons x xs ih => simp [algunProtegido, ih, Bool.or_assoc]

/-- Los arts. 15 a 29 (Sección 1.ª del Capítulo segundo) están protegidos. -/
theorem quinceVeintinueve_protegidos (art : Nat) (h1 : 15 ≤ art) (h2 : art ≤ 29) :
    protegido vigente art = true := by
  simp [protegido, vigente, enRangos, h1, h2]

/-- Añadir artículos a una reforma agravada la mantiene agravada, para
cualquier marco de reforma. -/
theorem agravado_mono (m : MarcoReforma) (a b : List Nat)
    (h : procedimiento m (.parcial a) = .agravado) :
    procedimiento m (.parcial (a ++ b)) = .agravado := by
  rw [agravado_iff] at h ⊢
  rw [algunProtegido_append, h]
  rfl

/-- Por el art. 167.2, el Congreso puede sacar una reforma adelante con el
Senado por debajo de tres quintos si alcanza dos tercios y el Senado la mayoría
absoluta. -/
example : aprobada167 vigente ⟨350, 234, 100⟩ ⟨260, 140, 110⟩ ∧
    ¬ (Votacion.tresQuintos ⟨260, 140, 110⟩) := by
  unfold aprobada167 Votacion.cumple Votacion.mayoriaAbsoluta Votacion.tresQuintos
    Votacion.dosTercios vigente
  decide

/-- Cuando el Senado alcanza tres quintos y el Congreso dos tercios, la vía del
art. 167.1 basta. -/
theorem aprobada167_of_dosTercios {c s : Votacion}
    (hc : c.dosTercios) (hs : s.tresQuintos) : aprobada167 vigente c s :=
  .inl ⟨Votacion.tresQuintos_of_dosTercios hc, hs⟩

/-- El art. 168 exige dos tercios, que implican tres quintos: el procedimiento
agravado cumple el umbral del ordinario. -/
theorem dosTercios_implica_tresQuintos {v : Votacion} (h : v.dosTercios) :
    v.tresQuintos := Votacion.tresQuintos_of_dosTercios h

/-- Art. 168.3: por el procedimiento agravado el referéndum es siempre
obligatorio. -/
theorem referendum_168 : hayReferendum .agravado false = true := rfl

/-- Art. 167.3: por el ordinario sólo si lo pide una décima parte. -/
theorem referendum_167 : hayReferendum .ordinario true = true := rfl

end CE78.Reforma
