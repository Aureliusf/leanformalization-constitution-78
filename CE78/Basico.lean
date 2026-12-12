/-!
# Piezas comunes: votaciones, mayorías, cámaras y plazos

Vocabulario compartido por los módulos de reglas. Todo lo que aquí se define
es un helper: las citas constitucionales viven en `CE78.Constitucion` y en
`CE78.Reglas.*`.
-/

namespace CE78

/-! ## Votaciones -/

/-- Resultado de una votación en una Cámara.

`miembros` son los miembros de derecho, `presentes` los que asisten a la
votación y `aFavor` los votos afirmativos emitidos. -/
structure Votacion where
  miembros : Nat
  presentes : Nat
  aFavor : Nat
  deriving Repr

namespace Votacion

/-- Una votación es consistente si no vota más gente de la que asiste ni hay
más votos a favor que votantes. -/
abbrev Consistente (v : Votacion) : Prop :=
  v.aFavor ≤ v.presentes ∧ v.presentes ≤ v.miembros

/-- Art. 79.2: mayoría de los miembros presentes. -/
abbrev mayoriaSimple (v : Votacion) : Prop := 2 * v.aFavor > v.presentes

/-- Art. 79.2 (mayorías especiales), arts. 72, 80, 81.2, 90.2, 99.3, 113.1,
116.4, 155.1, 167.2 y 168: más de la mitad de los miembros de derecho. -/
abbrev mayoriaAbsoluta (v : Votacion) : Prop := 2 * v.aFavor > v.miembros

/-- Art. 167.1: tres quintos de los miembros de cada Cámara. -/
abbrev tresQuintos (v : Votacion) : Prop := 5 * v.aFavor ≥ 3 * v.miembros

/-- Arts. 167.2 y 168: dos tercios de los miembros de cada Cámara. -/
abbrev dosTercios (v : Votacion) : Prop := 3 * v.aFavor ≥ 2 * v.miembros

/-- Art. 151.1: tres cuartas partes de los municipios. Se usa también para
cualquier mayoría de tres cuartos. -/
abbrev tresCuartos (v : Votacion) : Prop := 4 * v.aFavor ≥ 3 * v.miembros

theorem dosTercios_de_tresCuartos {v : Votacion} (h : v.tresCuartos) : v.dosTercios := by
  unfold tresCuartos dosTercios at *
  omega

theorem tresQuintos_de_dosTercios {v : Votacion} (h : v.dosTercios) : v.tresQuintos := by
  unfold dosTercios tresQuintos at *
  omega

theorem mayoriaAbsoluta_de_tresQuintos {v : Votacion} (hm : 0 < v.miembros)
    (h : v.tresQuintos) : v.mayoriaAbsoluta := by
  unfold tresQuintos mayoriaAbsoluta at *
  omega

theorem mayoriaSimple_de_absoluta {v : Votacion} (h : v.mayoriaAbsoluta)
    (hp : v.presentes ≤ v.miembros) : v.mayoriaSimple := by
  unfold mayoriaAbsoluta mayoriaSimple at *
  omega

theorem mayoriaSimple_de_miembros {v : Votacion} (h : v.mayoriaAbsoluta)
    (hcons : v.Consistente) : v.mayoriaSimple :=
  mayoriaSimple_de_absoluta h hcons.2

/-- Unanimidad: todos los miembros a favor. -/
abbrev unanimidad (v : Votacion) : Prop := v.aFavor = v.miembros

theorem mayoriaAbsoluta_de_unanimidad {v : Votacion} (hm : 0 < v.miembros)
    (h : v.unanimidad) : v.mayoriaAbsoluta := by
  unfold unanimidad mayoriaAbsoluta at *
  omega

end Votacion

/-! ## Mayorías como dato -/

/-- Una mayoría exigida por la Constitución. Es un valor, no una fórmula
codificada: una `Enmienda` puede sustituirlo (por ejemplo, art. 167.1). -/
inductive Mayoria where
  /-- Mayoría de los presentes (art. 79.2). -/
  | simple
  /-- Mayoría absoluta de los miembros (art. 79.2 y especiales). -/
  | absoluta
  /-- Dos tercios de los miembros (arts. 167.2, 168). -/
  | dosTercios
  /-- Tres quintos de los miembros (art. 167.1). -/
  | tresQuintos
  /-- Tres cuartos de los miembros (art. 151.1 para municipios). -/
  | tresCuartos
  deriving Repr, DecidableEq

/-- Qué significa cada mayoría sobre una votación concreta. -/
def Mayoria.cumple : Mayoria → Votacion → Prop
  | .simple, v => v.mayoriaSimple
  | .absoluta, v => v.mayoriaAbsoluta
  | .dosTercios, v => v.dosTercios
  | .tresQuintos, v => v.tresQuintos
  | .tresCuartos, v => v.tresCuartos

instance (m : Mayoria) (v : Votacion) : Decidable (m.cumple v) := by
  cases m <;> unfold Mayoria.cumple <;> infer_instance

/-- Fuerza numérica de las mayorías contadas sobre los miembros. `simple` no
entra en la escala: se cuenta sobre los presentes y no implica ni está
implicada por `absoluta` salvo que asistan todos. -/
def Mayoria.fuerza : Mayoria → Nat
  | .simple => 0
  | .absoluta => 1
  | .tresQuintos => 2
  | .dosTercios => 3
  | .tresCuartos => 4

/-- `n` implica `m`: toda votación que alcanza `n` alcanza `m`. -/
abbrev Mayoria.Implica (n m : Mayoria) : Prop := m.fuerza ≤ n.fuerza

/-- Cualquier mayoría no simple implica las mayorías de fuerza menor (y
`simple`, porque los presentes nunca superan a los miembros). -/
theorem Mayoria.cumple_of_implica {n m : Mayoria} {v : Votacion}
    (hm : 0 < v.miembros) (hcons : v.Consistente) (hn : n.cumple v)
    (hns : n ≠ .simple) (h : n.Implica m) : m.cumple v := by
  cases m <;> cases n <;>
    simp_all [Mayoria.cumple, Mayoria.Implica, Mayoria.fuerza, Votacion.Consistente] <;>
    omega

/-! ## Cámaras -/

/-- Las dos Cámaras de las Cortes Generales (art. 66.1). -/
inductive Camara where
  | congreso
  | senado
  deriving Repr, DecidableEq

/-! ## Plazos -/

/-- Un plazo en días naturales. Las semanas y meses se cuentan como múltiplos
de días: es una lectura operativa, no una regla de cómputo civil.

INTERPRETACIÓN: `mes = 30 días` y `año = 365 días`. La Constitución no fija
el cómputo; el checker solo compara plazos entre sí, así que la elección no
cambia ningún veredicto. -/
abbrev Plazo := Nat

/-- Días de un mes operativo. -/
def mes : Plazo := 30

/-- Días de un año operativo. -/
def anio : Plazo := 365

/-- Horas de espera (art. 99.3), en horas, no en días. -/
abbrev Horas := Nat

end CE78
