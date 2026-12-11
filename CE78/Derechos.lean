import CE78.Nucleo

/-!
# Título I. De los derechos y deberes fundamentales (arts. 10 a 55)

No se modela el contenido material de los derechos (es abierto): se registra su
estatuto jurídico formal, es decir, su nivel de protección (art. 53), su
suspensión (art. 55) y la reserva de ley orgánica (art. 81.1). Las reglas viven
en `DatosDerechos` para que una enmienda pueda cambiarlas.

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

/-- Datos del Título I que una reforma puede cambiar. -/
structure DatosDerechos where
  /-- Art. 53.2: el art. 14 accede al amparo. -/
  amparoArt14 : Bool
  /-- Art. 53.2: artículos de la Sección 1.ª que acceden al amparo. -/
  amparoSeccion1 : List (Nat × Nat)
  /-- Art. 53.3: principios rectores del Capítulo tercero. -/
  principios : List (Nat × Nat)
  /-- Art. 53.2: la objeción de conciencia del art. 30 accede al amparo. -/
  amparoObjecion : Bool
  /-- Art. 55.1: derechos suspendibles por estado como `(artículo, apartado,
  letra)`. `(n, 0, 0)` abarca el artículo entero; la letra 0 es "sin letra",
  1 es a), 2 es b), etc. -/
  suspendiblesEstado : List (Nat × Nat × Nat)
  /-- Art. 55.1, última frase: el art. 17.3 no se suspende en estado de
  excepción. -/
  excepcion17_3 : Bool
  /-- Art. 55.2: derechos suspendibles individualmente. -/
  suspendiblesIndividual : List (Nat × Nat)
  /-- Art. 81.1: desarrollo de derechos fundamentales reservado a ley
  orgánica. -/
  desarrolloOrganico : List (Nat × Nat)
  deriving Repr

/-- El Título I en vigor. -/
def vigente : DatosDerechos where
  amparoArt14 := true
  amparoSeccion1 := [(15, 29)]
  principios := [(39, 52)]
  amparoObjecion := true
  suspendiblesEstado :=
    [(17, 0, 0), (18, 2, 0), (18, 3, 0), (19, 0, 0), (20, 1, 1), (20, 1, 4),
     (20, 5, 0), (21, 0, 0), (28, 2, 0), (37, 2, 0)]
  excepcion17_3 := true
  suspendiblesIndividual := [(17, 2), (18, 2), (18, 3)]
  desarrolloOrganico := [(14, 38)]

/-- Art. 53: nivel de protección de un derecho del Título I.

INTERPRETACIÓN: el amparo del art. 53.2 alcanza al art. 14 y a la Sección 1.ª
del Capítulo segundo (arts. 15 a 29). La objeción de conciencia del art. 30
también tiene amparo, pero sólo ella: el art. 30 no entra entero en el art.
53.2, por lo que `nivel` es `ordinaria` para el art. 30 y el amparo de la
objeción se registra aparte en `amparoObjecion`. Los principios del Capítulo
tercero (arts. 39 a 52) son `principio`. -/
def nivel (d : DatosDerechos) (n : Nat) : Nivel :=
  if n = 14 then (if d.amparoArt14 then .amparo else .ordinaria)
  else if enRangos d.amparoSeccion1 n then .amparo
  else if enRangos d.principios n then .principio
  else .ordinaria

/-- Art. 55.1: ¿es suspendible por estado de excepción o de sitio? -/
def suspendiblePorEstado (d : DatosDerechos) (art apartado : Nat)
    (letra : Nat := 0) : Bool :=
  pertenece (art, 0, 0) d.suspendiblesEstado ||
  pertenece (art, apartado, letra) d.suspendiblesEstado

/-- Art. 55.1, última frase: el art. 17.3 no puede suspenderse en el estado de
excepción. -/
def suspendibleEnExcepcion (d : DatosDerechos) (art apartado : Nat)
    (letra : Nat := 0) : Bool :=
  !(d.excepcion17_3 && art == 17 && apartado == 3) &&
  suspendiblePorEstado d art apartado letra

/-- Art. 55.2: derechos suspendibles individualmente (17.2, 18.2, 18.3). -/
def suspendibleIndividual (d : DatosDerechos) (art apartado : Nat) : Bool :=
  pertenece (art, apartado) d.suspendiblesIndividual

/-- Art. 81.1: el desarrollo de los derechos fundamentales y libertades
públicas exige ley orgánica.

INTERPRETACIÓN: se toma como "derechos fundamentales y libertades públicas" el
art. 14 y el Capítulo segundo del Título I (arts. 14 a 38). El art. 81.1 no
enumera artículos; es la lectura consolidada de la expresión. -/
def desarrolloExigeOrganica (d : DatosDerechos) (art : Nat) : Bool :=
  enRangos d.desarrolloOrganico art

/-- Si `n ≠ 14` y cae en el rango de amparo, su nivel es `amparo`. -/
theorem nivel_amparo {d : DatosDerechos} {n : Nat} (hne : n ≠ 14)
    (h : enRangos d.amparoSeccion1 n = true) : nivel d n = .amparo := by
  simp [nivel, hne, h]

/-- Si no hay amparo ni principio, el nivel es `ordinaria`. -/
theorem nivel_ordinaria {d : DatosDerechos} {n : Nat} (hne : n ≠ 14)
    (ha : enRangos d.amparoSeccion1 n = false)
    (hp : enRangos d.principios n = false) : nivel d n = .ordinaria := by
  simp [nivel, hne, ha, hp]

/-! ## El texto en vigor -/

/-- Art. 53.2: el art. 14 tiene amparo. -/
theorem art14_amparo : nivel vigente 14 = .amparo := by decide

/-- Art. 53.2: los arts. 15 a 29 (Sección 1.ª) tienen amparo. -/
theorem seccion_primera_amparo (n : Nat) (h1 : 15 ≤ n) (h2 : n ≤ 29) :
    nivel vigente n = .amparo := by
  have hne : n ≠ 14 := by omega
  have ha : enRangos vigente.amparoSeccion1 n = true := by
    simp [vigente, enRangos, h1, h2]
  simp [nivel, hne, ha]

/-- Art. 53.3: los principios del Capítulo tercero no tienen amparo. -/
theorem capitulo_tercero_principio (n : Nat) (h1 : 39 ≤ n) (h2 : n ≤ 52) :
    nivel vigente n = .principio := by
  have hne : n ≠ 14 := by omega
  have ha : enRangos vigente.amparoSeccion1 n = false := by
    cases h : enRangos vigente.amparoSeccion1 n with
    | false => rfl
    | true =>
        have hb := enRangos_sound h
        simp [vigente] at hb
        omega
  have hp : enRangos vigente.principios n = true := by
    simp [vigente, enRangos, h1, h2]
  simp [nivel, hne, ha, hp]

/-- Art. 53.1: el art. 32 (Sección 2.ª) tiene protección ordinaria. -/
theorem art32_ordinaria : nivel vigente 32 = .ordinaria := by decide

/-- Art. 53.2: el art. 30 tiene protección ordinaria en general. -/
theorem art30_ordinaria : nivel vigente 30 = .ordinaria := by decide

/-- Art. 53.2: el amparo de la objeción de conciencia está reconocido. -/
theorem amparo_objecion : vigente.amparoObjecion = true := rfl

/-- Art. 53.3: los principios no son alegables directamente. -/
def principiosAlegablesDirectamente : Bool := false

/-- Art. 53.3: los principios no son alegables directamente. -/
theorem principios_no_alegables : principiosAlegablesDirectamente = false := rfl

/-! ## Suspensión (art. 55) -/

/-- Art. 55.1: el art. 17 es suspendible por estado, pero su apartado 3 no lo
es en el estado de excepción. -/
theorem art17_3_excepcion : suspendibleEnExcepcion vigente 17 3 = false := by decide

/-- Art. 55.1: el art. 17.2 sí es suspendible en el estado de excepción. -/
theorem art17_2_excepcion : suspendibleEnExcepcion vigente 17 2 = true := by decide

/-- Art. 55.1: el art. 18.1 no es suspendible por estado. -/
theorem art18_1_no_suspendible : suspendiblePorEstado vigente 18 1 = false := by decide

/-- Art. 55.1: el art. 18.2 sí es suspendible por estado. -/
theorem art18_2_suspendible : suspendiblePorEstado vigente 18 2 = true := by decide

/-- Art. 55.1: el art. 20.1 a) es suspendible. -/
theorem art20_1a_suspendible : suspendiblePorEstado vigente 20 1 1 = true := by decide

/-- Art. 55.1: el art. 20.1 b) no es suspendible. -/
theorem art20_1b_no_suspendible : suspendiblePorEstado vigente 20 1 2 = false := by decide

/-- Art. 55.1: el art. 20.5 es suspendible. -/
theorem art20_5_suspendible : suspendiblePorEstado vigente 20 5 = true := by decide

/-- Art. 55.1: el art. 28.1 no es suspendible. -/
theorem art28_1_no_suspendible : suspendiblePorEstado vigente 28 1 = false := by decide

/-- Art. 55.1: el art. 28.2 sí es suspendible. -/
theorem art28_2_suspendible : suspendiblePorEstado vigente 28 2 = true := by decide

/-- Art. 55.1: el art. 37.2 es suspendible y el 37.1 no. -/
theorem art37_solo_2 : suspendiblePorEstado vigente 37 1 = false ∧
    suspendiblePorEstado vigente 37 2 = true := by decide

/-- Art. 55.2: el art. 18.2 es suspendible individualmente. -/
theorem art18_2_individual : suspendibleIndividual vigente 18 2 = true := by decide

/-- Art. 55.2: el art. 18.1 no es suspendible individualmente. -/
theorem art18_1_no_individual : suspendibleIndividual vigente 18 1 = false := by decide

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

/-! ## Reserva de ley orgánica (art. 81.1) -/

/-- Art. 81.1: el desarrollo del art. 20 exige ley orgánica. -/
theorem art20_organica : desarrolloExigeOrganica vigente 20 = true := by decide

/-- Art. 81.1: el desarrollo del art. 47 (principio rector) no está reservado
a ley orgánica por este título. -/
theorem art47_no_organica : desarrolloExigeOrganica vigente 47 = false := by decide

/-! ## Interpretación y Defensor del Pueblo -/

/-- Art. 10.2: los derechos se interpretan conforme a la Declaración Universal
de Derechos Humanos y los tratados ratificados por España. -/
def interpretacionConformeATratados : Bool := true

/-- Art. 10.2: interpretación conforme a los tratados. -/
theorem interpretacion_tratados : interpretacionConformeATratados = true := rfl

/-- Art. 54: el Defensor del Pueblo es alto comisionado de las Cortes
Generales. -/
def defensorDelPueblo : List String :=
  ["alto comisionado de las Cortes Generales", "supervisa la Administración",
   "tutela derechos del Título I"]

/-- Art. 54: el Defensor del Pueblo tutela los derechos del Título I. -/
theorem defensor_tutela : "tutela derechos del Título I" ∈ defensorDelPueblo := by decide

end CE78.Derechos
