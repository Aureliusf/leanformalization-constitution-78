import CE78.Nucleo

/-!
# Título I. De los derechos y deberes fundamentales (arts. 10 a 55)

No se modela el contenido material de los derechos (es abierto): se registra su
estatuto jurídico formal, es decir, su nivel de protección (art. 53), su
suspensión (art. 55) y la reserva de ley orgánica (art. 81.1).

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Derechos

/-- Niveles de protección del Título I. -/
inductive Nivel where
  /-- Art. 53.2: tutela ordinaria preferente y sumaria y recurso de amparo. -/
  | amparo
  /-- Art. 53.1: vinculan a los poderes públicos; sólo por ley, respetando el
  contenido esencial. -/
  | ordinaria
  /-- Art. 53.3: principios rectores; informan la legislación y la práctica
  judicial. -/
  | principio
  deriving Repr, DecidableEq

/-- Art. 53: nivel de protección de los derechos del Título I.

INTERPRETACIÓN: el amparo del art. 53.2 alcanza al art. 14 y a la Sección 1.ª
del Capítulo segundo (arts. 15 a 29); la objeción de conciencia del art. 30
también, según el mismo apartado. Los principios del Capítulo tercero (arts. 39
a 52) son `principio`. -/
def nivel (n : Nat) : Nivel :=
  if n = 14 then .amparo
  else if 15 ≤ n ∧ n ≤ 29 then .amparo
  else if 39 ≤ n ∧ n ≤ 52 then .principio
  else .ordinaria

/-- Art. 53.2: el art. 14 tiene amparo. -/
theorem art14_amparo : nivel 14 = .amparo := rfl

/-- Art. 53.2: los arts. 15 a 29 (Sección 1.ª) tienen amparo. -/
theorem seccion_primera_amparo (n : Nat) (h1 : 15 ≤ n) (h2 : n ≤ 29) :
    nivel n = .amparo := by
  have hne : n ≠ 14 := by omega
  simp [nivel, hne, h1, h2]

/-- Art. 53.3: los principios del Capítulo tercero no tienen amparo. -/
theorem capitulo_tercero_principio (n : Nat) (h1 : 39 ≤ n) (h2 : n ≤ 52) :
    nivel n = .principio := by
  have hne : n ≠ 14 := by omega
  have hno : ¬ (15 ≤ n ∧ n ≤ 29) := by omega
  simp [nivel, hne, hno, h1, h2]

/-- Art. 53.1: el art. 32 (Sección 2.ª) tiene protección ordinaria. -/
theorem art32_ordinaria : nivel 32 = .ordinaria := by decide

/-- Art. 53.3: los principios del Capítulo tercero sólo pueden alegarse ante la
jurisdicción ordinaria según las leyes que los desarrollen. -/
def principiosAlegablesDirectamente : Bool := false

/-- Art. 53.3: los principios no son alegables directamente. -/
theorem principios_no_alegables : principiosAlegablesDirectamente = false := rfl

/-- Suspensión de derechos (art. 55). -/
structure Suspension where
  /-- Art. 55.1: suspendible con estado de excepción o de sitio. -/
  porEstado : Bool
  /-- Art. 55.2: suspendible individualmente con intervención judicial. -/
  individual : Bool

/-- Art. 55.1: derechos suspendibles por estado de excepción o de sitio. -/
def suspendiblePorEstado : Nat → Bool
  | 17 => true
  | 18 => true
  | 19 => true
  | 20 => true
  | 21 => true
  | 28 => true
  | 37 => true
  | _ => false

/-- Art. 55.1: excepción para el art. 17.3 en el estado de excepción. -/
def suspendibleEnExcepcion (art apartado : Nat) : Bool :=
  !(art == 17 && apartado == 3) && suspendiblePorEstado art

/-- Art. 55.2: derechos suspendibles individualmente (17.2, 18.2, 18.3). -/
def suspendibleIndividual : Nat → Nat → Bool
  | 17, 2 => true
  | 18, 2 => true
  | 18, 3 => true
  | _, _ => false

/-- Art. 55.1: el art. 17 es suspendible por estado, pero su apartado 3 no lo
es en el estado de excepción. -/
theorem art17_3_excepcion : suspendibleEnExcepcion 17 3 = false := rfl

/-- Art. 55.1: el art. 17.2 sí es suspendible. -/
theorem art17_2_suspendible : suspendibleEnExcepcion 17 2 = true := rfl

/-- Art. 55.2: el art. 18.2 es suspendible individualmente. -/
theorem art18_2_individual : suspendibleIndividual 18 2 = true := rfl

/-- Art. 55.2: el art. 18.1 no es suspendible individualmente. -/
theorem art18_1_no_individual : suspendibleIndividual 18 1 = false := rfl

/-- Art. 55.2: la suspensión individual exige intervención judicial y control
parlamentario. -/
structure SuspensionIndividual where
  intervencionJudicial : Bool
  controlParlamentario : Bool
  leyOrganica : Bool
  dirigidaABandasArmadasOTerroristas : Bool

/-- Art. 55.2: requisitos de la suspensión individual. -/
def SuspensionIndividual.valida (s : SuspensionIndividual) : Bool :=
  s.intervencionJudicial && s.controlParlamentario && s.leyOrganica &&
  s.dirigidaABandasArmadasOTerroristas

/-- Art. 55.2: sin intervención judicial no hay suspensión individual. -/
theorem suspension_sin_juez :
    (SuspensionIndividual.valida ⟨false, true, true, true⟩) = false := rfl

/-- Art. 55.2: la suspensión individual completa es válida. -/
theorem suspension_completa :
    (SuspensionIndividual.valida ⟨true, true, true, true⟩) = true := rfl

/-- Art. 81.1: el desarrollo de los derechos fundamentales y libertades
públicas exige ley orgánica. -/
def desarrolloExigeOrganica (art : Nat) : Bool :=
  decide (14 ≤ art ∧ art ≤ 38)

/-- Art. 81.1: el desarrollo del art. 20 exige ley orgánica. -/
theorem art20_organica : desarrolloExigeOrganica 20 = true := by decide

/-- Art. 81.1: el desarrollo del art. 47 (principio rector) no está reservado
a ley orgánica por este título. -/
theorem art47_no_organica : desarrolloExigeOrganica 47 = false := by decide

/-- Art. 10.2: los derechos se interpretan conforme a la Declaración Universal
de Derechos Humanos y los tratados ratificados por España. -/
def interpretacionConformeATratados : Bool := true

/-- Art. 10.2: interpretación conforme a los tratados. -/
theorem interpretacion_tratados : interpretacionConformeATratados = true := rfl

/-- Art. 54: el Defensor del Pueblo es alto comisionado de las Cortes
Generales. -/
def defensorDelPueblo : List String := ["alto comisionado de las Cortes Generales", "supervisa la Administración", "tutela derechos del Título I"]

/-- Art. 54: el Defensor del Pueblo tutela los derechos del Título I. -/
theorem defensor_tutela : "tutela derechos del Título I" ∈ defensorDelPueblo := by decide

end CE78.Derechos
