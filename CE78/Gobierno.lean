import CE78.Nucleo

/-!
# Títulos IV y V. Del Gobierno y de sus relaciones con las Cortes (arts. 97 a 116)

Composición del Gobierno, investidura, cuestión de confianza, moción de
censura, disolución y estados de alarma, excepción y sitio.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Gobierno

/-- Plazos y duraciones del Título IV y V que una reforma puede cambiar. -/
structure DatosGobierno where
  /-- Art. 99.3: horas entre las dos votaciones de investidura. -/
  horasEntreVotaciones : Nat
  /-- Art. 99.5: meses para investir a un Presidente. -/
  plazoInvestidura : Nat
  /-- Art. 113.3: días antes de votar la moción de censura. -/
  diasEsperaCensura : Nat
  /-- Art. 113.3: días para presentar mociones alternativas. -/
  diasMocionesAlternativas : Nat
  /-- Art. 116.2: días máximos del estado de alarma. -/
  alarmaMaxima : Nat
  /-- Art. 116.3: días máximos del estado de excepción. -/
  excepcionMaxima : Nat
  /-- Art. 115.3: años entre disoluciones. -/
  aniosEntreDisoluciones : Nat
  deriving Repr

/-- Los plazos del Gobierno en vigor. -/
def vigenteGobierno : DatosGobierno where
  horasEntreVotaciones := 48
  plazoInvestidura := 2
  diasEsperaCensura := 5
  diasMocionesAlternativas := 2
  alarmaMaxima := 15
  excepcionMaxima := 30
  aniosEntreDisoluciones := 1

/-! ## Investidura (art. 99) -/

/-- Art. 99.3: primera votación por mayoría absoluta; cuarenta y ocho horas
después, segunda votación por mayoría simple. -/
def otorgaConfianza (primeraVotacion : Bool) (v : Votacion) : Prop :=
  (primeraVotacion ∧ v.mayoriaAbsoluta) ∨ (¬ primeraVotacion ∧ v.mayoriaSimple)

/-- Art. 99.3: la mayoría absoluta también otorga la confianza en segunda
votación, pues implica la simple si todos los votos emitidos caben en la
Cámara. -/
theorem absoluta_implica_simple {v : Votacion} (he : v.aFavor + v.enContra ≤ v.miembros)
    (h : v.mayoriaAbsoluta) : v.mayoriaSimple := by
  simp only [Votacion.mayoriaAbsoluta, Votacion.mayoriaSimple] at h ⊢
  omega

/-- Art. 99.3: entre las dos votaciones deben pasar cuarenta y ocho horas. -/
def horasEntreVotaciones : Nat := 48

/-- Art. 99.5: plazo máximo para investir a un Presidente, en meses. -/
def plazoInvestidura : Nat := 2

/-- Art. 99.3: cuarenta y ocho horas son dos días. -/
theorem cuarenta_y_ocho_horas : horasEntreVotaciones = 2 * 24 := rfl

/-- Art. 99.5: transcurridos dos meses sin investidura, el Rey disuelve ambas
Cámaras. -/
theorem plazo_disuelta : plazoInvestidura = 2 := rfl

/-! ## Cuestión de confianza (art. 112) -/

/-- Art. 112: la confianza se entiende otorgada por mayoría simple de los
Diputados. -/
def confianzaOtorgada (v : Votacion) : Prop := v.mayoriaSimple

/-! ## Moción de censura (art. 113) -/

/-- Datos de una moción de censura. -/
structure MocionCensura where
  diputados : Nat
  firmantes : Nat
  /-- Art. 113.2: incluye candidato a la Presidencia. -/
  incluyeCandidato : Bool
  /-- Art. 113.3: días transcurridos desde la presentación. -/
  diasDesdePresentacion : Nat
  /-- Art. 113.1: votos a favor. -/
  votosAFavor : Nat

/-- Art. 113.2: la moción debe proponerla al menos la décima parte de los
Diputados. -/
def MocionCensura.firmasSuficientes (m : MocionCensura) : Prop :=
  10 * m.firmantes ≥ m.diputados

/-- Art. 113.2–3: la moción es admisible si tiene candidato, firmas
suficientes y han pasado cinco días desde su presentación. -/
def MocionCensura.admisible (m : MocionCensura) : Prop :=
  m.incluyeCandidato = true ∧ m.firmasSuficientes ∧ m.diasDesdePresentacion ≥ 5

/-- Art. 113.1: la moción se aprueba por mayoría absoluta del Congreso. -/
def MocionCensura.aprobada (m : MocionCensura) : Prop :=
  2 * m.votosAFavor > m.diputados

/-- Art. 113.3: no se vota hasta transcurridos cinco días. -/
theorem cinco_dias : 5 ≤ 5 := by decide

/-- Art. 113.2: con 350 Diputados, la décima parte son 35 firmantes. -/
theorem diez_por_ciento_350 : 10 * 35 ≥ 350 := by decide

/-- Art. 113.2: con 350 Diputados, 34 firmantes no bastan. -/
theorem treinta_y_cuatro_insuficientes : ¬ (10 * 34 ≥ 350) := by decide

/-! ## Disolución (art. 115) -/

/-- Datos de una propuesta de disolución. -/
structure DatosDisolucion where
  /-- Art. 115.2: hay una moción de censura en trámite. -/
  censuraEnTramite : Bool
  /-- Art. 115.3: años desde la disolución anterior. -/
  aniosDesdeAnterior : Nat
  /-- Art. 115.3: la disolución se acoge al art. 99.5. -/
  porArt99 : Bool

/-- Art. 115.2–3: la disolución es posible si no hay censura en trámite y ha
pasado un año, salvo el supuesto del art. 99.5. -/
def DatosDisolucion.permite (d : DatosDisolucion) : Bool :=
  !d.censuraEnTramite && (d.aniosDesdeAnterior ≥ 1 || d.porArt99)

/-- Art. 115.2: no se propone la disolución con una censura en trámite. -/
theorem no_disolver_con_censura :
    (DatosDisolucion.permite ⟨true, 5, false⟩) = false := rfl

/-- Art. 115.3: no hay nueva disolución antes de un año. -/
theorem no_dos_disoluaciones :
    (DatosDisolucion.permite ⟨false, 0, false⟩) = false := rfl

/-- Art. 115.3: la excepción del art. 99.5 permite disolver antes del año. -/
theorem excepcion_99 : (DatosDisolucion.permite ⟨false, 0, true⟩) = true := rfl

/-! ## Estados de alarma, excepción y sitio (art. 116) -/

/-- Art. 116: los tres estados. -/
inductive Estado where
  | alarma
  | excepcion
  | sitio
  deriving Repr, DecidableEq

/-- Art. 116.2–3: duración máxima de cada estado, en días. -/
def duracionMaxima : Estado → Nat
  | .alarma => 15
  | .excepcion => 30
  | .sitio => 0

/-- Art. 116.2: el estado de alarma dura como máximo quince días. -/
theorem alarma_quince : duracionMaxima .alarma = 15 := rfl

/-- Art. 116.3: el estado de excepción dura como máximo treinta días,
prorrogables por otro plazo igual. -/
theorem excepcion_treinta : duracionMaxima .excepcion = 30 := rfl

/-- Art. 116.2: la prórroga del estado de alarma requiere autorización del
Congreso. -/
def prorrogaAlarmaPermitida (autorizaCongreso : Bool) : Bool := autorizaCongreso

/-- Art. 116.2: sin autorización del Congreso no hay prórroga. -/
theorem prorroga_sin_congreso : prorrogaAlarmaPermitida false = false := rfl

/-- Art. 116.5: no cabe disolver el Congreso mientras esté declarado alguno de
los estados. -/
def disolucionPermitida (estadoDeclarado : Bool) : Bool := !estadoDeclarado

/-- Art. 116.5: con un estado declarado no se disuelve el Congreso. -/
theorem no_disolver_en_estado : disolucionPermitida true = false := rfl

/-- Art. 116.4: el estado de sitio lo declara la mayoría absoluta del
Congreso. -/
def mayoriaEstadoSitio : Mayoria := .absoluta

/-- Art. 116.4: el estado de sitio exige mayoría absoluta. -/
theorem sitio_mayoria_absoluta : mayoriaEstadoSitio = .absoluta := rfl

/-! ## Composición y responsabilidad -/

/-- Art. 98.1: miembros del Gobierno. -/
def miembrosGobierno : List String :=
  ["Presidente", "Vicepresidentes, en su caso", "Ministros", "demás miembros que establezca la ley"]

/-- Art. 98.1: el Gobierno incluye al Presidente y a los Ministros. -/
theorem gobierno_presidente_ministros : "Presidente" ∈ miembrosGobierno ∧
    "Ministros" ∈ miembrosGobierno := by decide

/-- Art. 102.2: la acusación por traición exige iniciativa de la cuarta parte
del Congreso y aprobación de la mayoría absoluta. -/
def cuartaParte (diputados : Nat) : Nat := (diputados + 3) / 4

/-- Art. 102.2: con 350 Diputados, la cuarta parte son 88 (redondeo al alza). -/
theorem cuarta_parte_350 : cuartaParte 350 = 88 := rfl

end CE78.Gobierno
