/-!
# Título X. De la reforma constitucional (arts. 167 y 168)

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`).

Módulo semilla: modela qué procedimiento de reforma corresponde a una propuesta
y qué mayorías exige cada uno. Las decisiones interpretativas están marcadas con
`INTERPRETACIÓN` para que se puedan revisar una a una.
-/

namespace CE78.Reforma

/-! ## Mayorías -/

/-- Resultado de una votación en una Cámara.

INTERPRETACIÓN: las mayorías cualificadas se cuentan sobre los miembros de
derecho de la Cámara, no sobre los presentes ni los votos emitidos. -/
structure Votacion where
  miembros : Nat
  aFavor : Nat
  deriving Repr

namespace Votacion

/-- Mayoría absoluta: más de la mitad de los miembros. -/
abbrev mayoriaAbsoluta (v : Votacion) : Prop := 2 * v.aFavor > v.miembros

/-- Mayoría de tres quintos (art. 167.1). -/
abbrev tresQuintos (v : Votacion) : Prop := 5 * v.aFavor ≥ 3 * v.miembros

/-- Mayoría de dos tercios (arts. 167.2 y 168). -/
abbrev dosTercios (v : Votacion) : Prop := 3 * v.aFavor ≥ 2 * v.miembros

theorem tresQuintos_of_dosTercios {v : Votacion} (h : v.dosTercios) : v.tresQuintos := by
  omega

theorem mayoriaAbsoluta_of_tresQuintos {v : Votacion} (hm : v.miembros > 0)
    (h : v.tresQuintos) : v.mayoriaAbsoluta := by
  omega

end Votacion

/-! ## Qué partes protege el art. 168 -/

/-- Art. 168.1: Título preliminar (arts. 1–9), Título I, Capítulo segundo,
Sección 1.ª (arts. 15–29) y Título II (arts. 56–65).

INTERPRETACIÓN: lectura literal. El art. 14 está en el Capítulo segundo pero
antes de la Sección 1.ª, así que queda fuera. -/
def protegido (art : Nat) : Bool :=
  (1 ≤ art && art ≤ 9) || (15 ≤ art && art ≤ 29) || (56 ≤ art && art ≤ 65)

/-- Alcance de una propuesta de reforma. -/
inductive Alcance where
  /-- Revisión total. -/
  | total
  /-- Reforma parcial que afecta a los artículos indicados. -/
  | parcial (articulos : List Nat)
  deriving Repr

inductive Procedimiento where
  /-- Art. 167. -/
  | ordinario
  /-- Art. 168. -/
  | agravado
  deriving Repr, DecidableEq

/-- Art. 168.1: el procedimiento agravado se aplica a la revisión total o a una
parcial que afecte a alguna parte protegida; si no, el art. 167. -/
def procedimiento : Alcance → Procedimiento
  | .total => .agravado
  | .parcial arts => if arts.any protegido then .agravado else .ordinario

/-! ## Aprobación por las Cortes Generales -/

/-- Art. 167.1–2.

INTERPRETACIÓN: se simplifica la secuencia (Comisión paritaria, votación del
texto, intento fallido) a la condición de votos que la cierra. -/
def aprobada167 (congreso senado : Votacion) : Prop :=
  (congreso.tresQuintos ∧ senado.tresQuintos) ∨
  (senado.mayoriaAbsoluta ∧ congreso.dosTercios)

instance (c s : Votacion) : Decidable (aprobada167 c s) := by
  unfold aprobada167; infer_instance

/-- Art. 168.1–2: aprobación del principio por dos tercios de cada Cámara,
disolución, y aprobación del nuevo texto por dos tercios de las Cámaras
elegidas. -/
def aprobada168 (principioC principioS textoC textoS : Votacion) : Prop :=
  principioC.dosTercios ∧ principioS.dosTercios ∧
  textoC.dosTercios ∧ textoS.dosTercios

instance (pc ps tc ts : Votacion) : Decidable (aprobada168 pc ps tc ts) := by
  unfold aprobada168; infer_instance

/-- Art. 167.3: el referéndum es obligatorio si lo pide una décima parte de los
miembros de cualquiera de las Cámaras. Art. 168.3: siempre. -/
def hayReferendum : Procedimiento → (pideReferendum : Bool) → Bool
  | .agravado, _ => true
  | .ordinario, pide => pide

/-! ## Consecuencias -/

/-- Toda reforma del Título preliminar va por el art. 168. -/
theorem art1_agravado : procedimiento (.parcial [1]) = .agravado := by decide

/-- Lectura literal: reformar solo el art. 14 va por el art. 167. -/
theorem art14_ordinario : procedimiento (.parcial [14]) = .ordinario := by decide

/-- El art. 168 no se protege a sí mismo: reformarlo va por el art. 167.
Es la base formal del debate sobre la "doble reforma". -/
theorem art168_ordinario : procedimiento (.parcial [168]) = .ordinario := by decide

/-- Añadir artículos a una reforma agravada la mantiene agravada. -/
theorem agravado_mono (a b : List Nat)
    (h : procedimiento (.parcial a) = .agravado) :
    procedimiento (.parcial (a ++ b)) = .agravado := by
  simp only [procedimiento, List.any_append] at *
  split at h <;> simp_all

/-- Por el art. 167.2, el Congreso puede sacar una reforma adelante con el
Senado por debajo de tres quintos. -/
example : aprobada167 ⟨350, 234⟩ ⟨260, 140⟩ ∧ ¬ (Votacion.tresQuintos ⟨260, 140⟩) := by
  decide

/-- Cuando el Senado alcanza tres quintos y el Congreso dos tercios, la vía del
art. 167.1 basta. -/
theorem aprobada167_of_dosTercios {c s : Votacion}
    (hc : c.dosTercios) (hs : s.tresQuintos) : aprobada167 c s :=
  .inl ⟨Votacion.tresQuintos_of_dosTercios hc, hs⟩

end CE78.Reforma
