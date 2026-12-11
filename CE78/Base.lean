/-!
# Base común

Tipos que comparten todos los módulos: referencias al texto (`Precepto`,
`Ref`, `Apartado`), partes de la Constitución (`Parte`), votaciones y mayorías
(`Votacion`, `Mayoria`), plazos, órganos, clases de norma, cobertura
(`Estado`, `Cobertura`) e invariantes (`Invariante`).

Aquí no hay reglas constitucionales: cada regla vive como dato en las `Reglas`
de su Título y se cita allí.
-/

namespace CE78

/-! ## Referencias al texto -/

/-- Un precepto del texto consolidado. Las disposiciones se numeran por su
ordinal (`adicional 1` es la Disposición adicional primera). -/
inductive Precepto where
  | preambulo
  | art (n : Nat)
  | adicional (n : Nat)
  | transitoria (n : Nat)
  | derogatoria
  | final
  deriving DecidableEq, Repr, BEq, Hashable

/-- Un apartado de un precepto. `apartado = 0` cuando el precepto no numera
sus apartados. -/
structure Ref where
  precepto : Precepto
  apartado : Nat
  deriving DecidableEq, Repr, BEq, Hashable

/-- `art 68 1` es el art. 68.1; `art 14 0` es el art. 14, sin apartados. -/
abbrev art (n : Nat) (apartado : Nat := 0) : Ref := ⟨.art n, apartado⟩
abbrev adicional (n : Nat) (apartado : Nat := 0) : Ref := ⟨.adicional n, apartado⟩
abbrev transitoria (n : Nat) (apartado : Nat := 0) : Ref := ⟨.transitoria n, apartado⟩

def Precepto.toString : Precepto → String
  | .preambulo => "Preámbulo"
  | .art n => s!"Art. {n}"
  | .adicional n => s!"D.A. {n}.ª"
  | .transitoria n => s!"D.T. {n}.ª"
  | .derogatoria => "D.D."
  | .final => "D.F."

instance : ToString Precepto := ⟨Precepto.toString⟩

instance : ToString Ref where
  toString r := if r.apartado = 0 then toString r.precepto
    else s!"{r.precepto}.{r.apartado}"

/-- Dónde está un artículo: Título (0 es el Título preliminar), Capítulo y
Sección (0 cuando el Título o el Capítulo no se dividen). -/
structure Ubicacion where
  titulo : Nat
  capitulo : Nat
  seccion : Nat
  deriving DecidableEq, Repr

/-- Un apartado del texto vigente, tal como lo genera `scripts/genera`. -/
structure Apartado where
  ref : Ref
  /-- `none` para el preámbulo y las disposiciones. -/
  ubicacion : Option Ubicacion
  texto : String
  deriving Repr

/-- El texto de un apartado como número: sus caracteres (puntos de código
Unicode) como cifras en base 1114112, el primero el más significativo. El
núcleo de Lean no despliega un `String` largo y sí hace aritmética con un
`Nat` largo, así que las citas se demuestran sobre este número. -/
structure Codigo where
  ref : Ref
  /-- Longitud en caracteres. -/
  largo : Nat
  /-- Longitud en palabras (tramos separados por espacios o saltos de línea). -/
  palabras : Nat
  codigo : Nat

/-- Una parte de la Constitución, para las reglas que se refieren a Títulos,
Capítulos o Secciones enteras (arts. 53, 86.1, 168.1). -/
inductive Parte where
  | titulo (t : Nat)
  | capitulo (t c : Nat)
  | seccion (t c s : Nat)
  | articulo (n : Nat)
  deriving DecidableEq, Repr

/-- ¿Está el artículo `n`, situado en `u`, dentro de la parte? -/
def Parte.contiene : Parte → (n : Nat) → Ubicacion → Bool
  | .titulo t, _, u => u.titulo == t
  | .capitulo t c, _, u => u.titulo == t && u.capitulo == c
  | .seccion t c s, _, u => u.titulo == t && u.capitulo == c && u.seccion == s
  | .articulo m, n, _ => m == n

/-! ## Votaciones y mayorías -/

/-- Resultado de una votación en una Cámara u otro órgano colegiado.
`miembros` son los miembros de derecho; las abstenciones son
`presentes - aFavor - enContra`. -/
structure Votacion where
  miembros : Nat
  presentes : Nat
  aFavor : Nat
  enContra : Nat := presentes - aFavor
  deriving Repr, DecidableEq

/-- La votación es coherente: nadie vota dos veces ni vota sin estar. -/
abbrev Votacion.coherente (v : Votacion) : Prop :=
  v.aFavor + v.enContra ≤ v.presentes ∧ v.presentes ≤ v.miembros

/-- Art. 79.1: hay quórum si asisten más de `q.1/q.2` de los miembros. La
fracción la fija el Título III (`Camaras.Reglas.quorum`); los demás módulos
la reciben como parámetro. -/
def Votacion.hayQuorum (v : Votacion) (q : Nat × Nat) : Bool :=
  decide (q.2 * v.presentes > q.1 * v.miembros)

/-- Una votación que puede producir un acuerdo de la Cámara: coherente y con
quórum. -/
def Votacion.valida (v : Votacion) (q : Nat × Nat) : Bool :=
  decide v.coherente && v.hayQuorum q

/-- Una mayoría exigida por el texto, como dato que una enmienda puede cambiar.

INTERPRETACIÓN: `absoluta` y `fraccion` se cuentan sobre los miembros de
derecho del órgano, no sobre los presentes ni los votos emitidos; se rechaza
contarlas sobre los presentes. `simple` es más votos a favor que en contra
entre los presentes (art. 79.2: "mayoría de los miembros presentes"); se
rechaza exigir más de la mitad de los presentes, que haría de la abstención
un voto en contra. -/
inductive Mayoria where
  /-- Más votos a favor que en contra. -/
  | simple
  /-- Más de la mitad de los miembros. -/
  | absoluta
  /-- Al menos `num/den` de los miembros (tres quintos, dos tercios). -/
  | fraccion (num den : Nat)
  deriving DecidableEq, Repr

namespace Mayoria

abbrev tresQuintos : Mayoria := .fraccion 3 5
abbrev dosTercios : Mayoria := .fraccion 2 3

/-- ¿Alcanza la votación esta mayoría? -/
def alcanzada : Mayoria → Votacion → Bool
  | .simple, v => decide (v.aFavor > v.enContra)
  | .absoluta, v => decide (2 * v.aFavor > v.miembros)
  | .fraccion num den, v => decide (den * v.aFavor ≥ num * v.miembros)

/-- Votos a favor mínimos para alcanzar la mayoría en un órgano de `n`
miembros (`simple` no depende de `n`: basta un voto sin oposición). -/
def minimo : Mayoria → (n : Nat) → Nat
  | .simple, _ => 1
  | .absoluta, n => n / 2 + 1
  | .fraccion num den, n => (num * n + den - 1) / den

/-- La mayoría es alcanzable: no pide más votos que miembros hay. -/
def alcanzable (m : Mayoria) (n : Nat) : Bool := m.minimo n ≤ n

@[simp] theorem alcanzada_simple (v : Votacion) :
    simple.alcanzada v = true ↔ v.aFavor > v.enContra := by simp [alcanzada]

@[simp] theorem alcanzada_absoluta (v : Votacion) :
    absoluta.alcanzada v = true ↔ 2 * v.aFavor > v.miembros := by simp [alcanzada]

@[simp] theorem alcanzada_fraccion (num den : Nat) (v : Votacion) :
    (fraccion num den).alcanzada v = true ↔ den * v.aFavor ≥ num * v.miembros := by
  simp [alcanzada]

/-- Dos tercios implican tres quintos. -/
theorem tresQuintos_of_dosTercios {v : Votacion} (h : dosTercios.alcanzada v) :
    tresQuintos.alcanzada v := by
  simp at *; omega

/-- Tres quintos implican mayoría absoluta en un órgano no vacío. -/
theorem absoluta_of_tresQuintos {v : Votacion} (hm : v.miembros > 0)
    (h : tresQuintos.alcanzada v) : absoluta.alcanzada v := by
  simp at *; omega

/-- En una votación coherente, la mayoría absoluta implica la simple. -/
theorem simple_of_absoluta {v : Votacion} (hc : v.coherente)
    (h : absoluta.alcanzada v) : simple.alcanzada v := by
  simp at *; omega

/-- La mayoría absoluta se alcanza exactamente con `minimo` votos. -/
theorem absoluta_iff_minimo (v : Votacion) :
    absoluta.alcanzada v ↔ v.aFavor ≥ absoluta.minimo v.miembros := by
  simp [minimo]; omega

/-- Dos propuestas incompatibles no pueden reunir ambas la mayoría absoluta
con votos distintos de los mismos miembros. -/
theorem absoluta_excluyente (n a b : Nat) (h : a + b ≤ n)
    (ha : absoluta.alcanzada ⟨n, n, a, 0⟩) : ¬ absoluta.alcanzada ⟨n, n, b, 0⟩ := by
  simp at *; omega

/-- `m.exigeAlMenos m'`: toda votación de un órgano no vacío que alcanza `m`
alcanza `m'`.
Es una comparación sintáctica y suficiente, no necesaria. -/
def exigeAlMenos : Mayoria → Mayoria → Bool
  | _, .simple => false
  | .simple, _ => false
  | .absoluta, .absoluta => true
  | .absoluta, .fraccion num den => decide (2 * num ≤ den)
  | .fraccion num den, .absoluta => decide (den > 0 ∧ 2 * num > den)
  | .fraccion n d, .fraccion n' d' => decide (d > 0 ∧ n' * d ≤ n * d')

theorem alcanzada_of_exigeAlMenos {m m' : Mayoria} {v : Votacion}
    (hm : v.miembros > 0) (h : m.exigeAlMenos m') (hv : m.alcanzada v) :
    m'.alcanzada v := by
  cases m <;> cases m' <;> simp [exigeAlMenos] at h <;> simp at hv ⊢
  case absoluta.absoluta => exact hv
  case absoluta.fraccion num den =>
    -- 2 a > m y 2 num ≤ den  ⟹  den a ≥ num m
    have h1 : num * v.miembros ≤ num * (2 * v.aFavor) :=
      Nat.mul_le_mul_left _ (Nat.le_of_lt hv)
    have h2 : num * (2 * v.aFavor) ≤ den * v.aFavor := by
      rw [← Nat.mul_assoc, Nat.mul_comm num 2]; exact Nat.mul_le_mul_right _ h
    exact Nat.le_trans h1 h2
  case fraccion.absoluta num den =>
    -- den a ≥ num m y 2 num > den  ⟹  2 a > m
    obtain ⟨_, hn⟩ := h
    apply Nat.lt_of_not_le; intro hle
    have h1 : 2 * num * v.miembros ≤ den * v.miembros :=
      calc 2 * num * v.miembros = 2 * (num * v.miembros) := Nat.mul_assoc ..
        _ ≤ 2 * (den * v.aFavor) := Nat.mul_le_mul_left _ hv
        _ = den * (2 * v.aFavor) := Nat.mul_left_comm ..
        _ ≤ den * v.miembros := Nat.mul_le_mul_left _ hle
    have : 2 * num ≤ den := Nat.le_of_mul_le_mul_right h1 hm
    omega
  case fraccion.fraccion n d n' d' =>
    -- d a ≥ n m y n' d ≤ n d'  ⟹  d' a ≥ n' m
    obtain ⟨hd, hn⟩ := h
    have h1 : n' * v.miembros * d ≤ d' * v.aFavor * d :=
      calc n' * v.miembros * d = n' * d * v.miembros := Nat.mul_right_comm ..
        _ ≤ n * d' * v.miembros := Nat.mul_le_mul_right _ hn
        _ = d' * (n * v.miembros) := by rw [Nat.mul_comm n d', Nat.mul_assoc]
        _ ≤ d' * (d * v.aFavor) := Nat.mul_le_mul_left _ hv
        _ = d' * v.aFavor * d := by rw [Nat.mul_left_comm, Nat.mul_comm d]
    exact Nat.le_of_mul_le_mul_right h1 hd

end Mayoria

/-! ## Plazos -/

inductive Unidad where
  | horas | dias | meses | anios
  deriving DecidableEq, Repr

/-- Un plazo del texto, en la unidad en que el texto lo expresa. -/
structure Plazo where
  cantidad : Nat
  unidad : Unidad
  deriving DecidableEq, Repr

abbrev horas (n : Nat) : Plazo := ⟨n, .horas⟩
abbrev dias (n : Nat) : Plazo := ⟨n, .dias⟩
abbrev meses (n : Nat) : Plazo := ⟨n, .meses⟩
abbrev anios (n : Nat) : Plazo := ⟨n, .anios⟩

/-! ## Estados del art. 116 -/

/-- Los tres estados del art. 116, que citan también los arts. 55 y 169. -/
inductive EstadoExcepcional where
  | alarma | excepcion | sitio
  deriving DecidableEq, Repr

/-! ## Órganos y normas -/

/-- Órganos y sujetos que la Constitución nombra como titulares de funciones. -/
inductive Organo where
  | rey
  | cortesGenerales
  | congreso
  | senado
  | diputacionPermanente
  | gobierno
  | presidenteGobierno
  | consejoMinistros
  | tribunalConstitucional
  | consejoGeneralPoderJudicial
  | tribunalSupremo
  | juecesYTribunales
  | ministerioFiscal
  | fiscalGeneral
  | defensorDelPueblo
  | tribunalDeCuentas
  | consejoDeEstado
  | asambleaAutonomica
  | gobiernoAutonomico
  | comunidadAutonoma
  | cuerpoElectoral
  deriving DecidableEq, Repr

/-- Clases de norma que distingue la Constitución. -/
inductive Norma where
  | constitucion
  | leyOrganica
  | leyOrdinaria
  | decretoLey
  | decretoLegislativo
  | tratado
  | estatutoAutonomia
  | reglamentoParlamentario
  | reglamento
  | leyAutonomica
  deriving DecidableEq, Repr

/-! ## Cobertura -/

/-- Estado de un apartado en la formalización. Un apartado sin entrada está
pendiente. -/
inductive Estado where
  /-- Modelado por las declaraciones citadas. -/
  | formalizado (decls : List Lean.Name)
  /-- Sin contenido que el comprobador pueda evaluar (principios de textura
  abierta, mandatos al legislador). `motivo` lo justifica; `decls` cita lo que
  sí se registra de él, como su nivel de protección. -/
  | declarativo (motivo : String) (decls : List Lean.Name := [])
  deriving Repr

structure Cobertura where
  ref : Ref
  estado : Estado
  deriving Repr

def Estado.esFormalizado : Estado → Bool
  | .formalizado _ => true
  | .declarativo .. => false

/-! ## Invariantes -/

/-- Una propiedad decidible de unas reglas (`α` es `Constitucion` o las
`Reglas` de un Título). El comprobador la evalúa antes y después de una
enmienda. -/
structure Invariante (α : Type) where
  nombre : String
  /-- Qué afirma, en una frase. -/
  descripcion : String
  /-- Apartados cuyas reglas compara: si deja de valer, son los que la
  enmienda contradice. -/
  articulos : List Ref
  vale : α → Bool

/-- Lleva un invariante de un Título a la Constitución entera. -/
def Invariante.levanta {α β : Type} (f : β → α) (i : Invariante α) : Invariante β :=
  { i with vale := fun c => i.vale (f c) }

end CE78
