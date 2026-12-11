/-!
# Núcleo: tipos comunes de la formalización

Tipos compartidos por todos los módulos de la Constitución: la referencia a un
precepto, el estado de formalización de cada apartado, las mayorías
parlamentarias y el alcance de una reforma.

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`).
-/

namespace CE78

/-! ## Apartados y su estado -/

/-- Estado de formalización de un apartado.

`formalizado` significa que sus reglas se modelan como datos o predicados con
teoremas; `declarativo` que se transcribe y se clasifica jurídicamente (por
ejemplo, un derecho fundamental con su nivel de protección) sin modelar su
contenido material, que es abierto. -/
inductive Estado where
  | formalizado
  | declarativo
  | pendiente
  deriving Repr, DecidableEq

/-- Referencia a un precepto de la Constitución. -/
inductive Ref where
  | preambulo
  | articulo (n : Nat)
  | adicional (n : Nat)
  | transitoria (n : Nat)
  | derogatoria
  | final
  deriving Repr, DecidableEq

/-- Un apartado concreto de un precepto, con su estado de formalización. -/
structure Apartado where
  /-- Precepto al que pertenece. -/
  ref : Ref
  /-- Etiqueta del apartado (`some "1"`, `some "a"`, `none` si no la lleva). -/
  etiqueta : Option String
  /-- Estado de formalización. -/
  estado : Estado
  deriving Repr

/-! ## Mayorías -/

/-- Mayorías que exige el texto constitucional. -/
inductive Mayoria where
  /-- Mayoría simple: más votos a favor que en contra. -/
  | simple
  /-- Mayoría absoluta: más de la mitad de los miembros de la Cámara. -/
  | absoluta
  /-- Mayoría de tres quintos. -/
  | tresQuintos
  /-- Mayoría de dos tercios. -/
  | dosTercios
  deriving Repr, DecidableEq

/-- Resultado de una votación en una Cámara.

INTERPRETACIÓN: las mayorías cualificadas se cuentan sobre los miembros de
derecho de la Cámara, no sobre los presentes ni los votos emitidos. La mayoría
simple se cuenta sobre los votos emitidos a favor y en contra. -/
structure Votacion where
  miembros : Nat
  aFavor : Nat
  enContra : Nat
  deriving Repr

namespace Votacion

/-- Mayoría simple. -/
abbrev mayoriaSimple (v : Votacion) : Prop := v.aFavor > v.enContra

/-- Mayoría absoluta: más de la mitad de los miembros. -/
abbrev mayoriaAbsoluta (v : Votacion) : Prop := 2 * v.aFavor > v.miembros

/-- Mayoría de tres quintos. -/
abbrev tresQuintos (v : Votacion) : Prop := 5 * v.aFavor ≥ 3 * v.miembros

/-- Mayoría de dos tercios. -/
abbrev dosTercios (v : Votacion) : Prop := 3 * v.aFavor ≥ 2 * v.miembros

/-- Predicado decidible asociado a una mayoría. -/
def cumple (m : Mayoria) (v : Votacion) : Prop :=
  match m with
  | .simple => v.mayoriaSimple
  | .absoluta => v.mayoriaAbsoluta
  | .tresQuintos => v.tresQuintos
  | .dosTercios => v.dosTercios

instance (m : Mayoria) (v : Votacion) : Decidable (v.cumple m) := by
  cases m <;> unfold cumple mayoriaSimple mayoriaAbsoluta tresQuintos dosTercios <;> infer_instance

theorem tresQuintos_of_dosTercios {v : Votacion} (h : v.dosTercios) : v.tresQuintos := by
  omega

theorem mayoriaAbsoluta_of_tresQuintos {v : Votacion} (hm : v.miembros > 0)
    (h : v.tresQuintos) : v.mayoriaAbsoluta := by
  omega

/-- De dos tercios se sigue mayoría absoluta (con Cámara no vacía). -/
theorem mayoriaAbsoluta_of_dosTercios {v : Votacion} (hm : v.miembros > 0)
    (h : v.dosTercios) : v.mayoriaAbsoluta :=
  mayoriaAbsoluta_of_tresQuintos hm (tresQuintos_of_dosTercios h)

end Votacion

/-! ## Alcance y procedimiento de reforma -/

/-- Alcance de una propuesta de reforma. -/
inductive Alcance where
  /-- Revisión total. -/
  | total
  /-- Reforma parcial que afecta a los artículos indicados. -/
  | parcial (articulos : List Nat)
  deriving Repr, DecidableEq

/-- Procedimiento de reforma. -/
inductive Procedimiento where
  /-- Art. 167. -/
  | ordinario
  /-- Art. 168. -/
  | agravado
  deriving Repr, DecidableEq

end CE78
