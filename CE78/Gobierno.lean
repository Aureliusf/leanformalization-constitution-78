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

/-- Art. 99.3: cuarenta y ocho horas son dos días. -/
theorem cuarenta_y_ocho_horas : vigenteGobierno.horasEntreVotaciones = 2 * 24 := rfl

/-- Art. 99.5: transcurridos dos meses sin investidura, el Rey disuelve ambas
Cámaras. -/
theorem plazo_disuelta : vigenteGobierno.plazoInvestidura = 2 := rfl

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
suficientes y ha pasado el plazo de espera desde su presentación. -/
def MocionCensura.admisible (m : MocionCensura) : Prop :=
  m.incluyeCandidato = true ∧ m.firmasSuficientes ∧
  m.diasDesdePresentacion ≥ vigenteGobierno.diasEsperaCensura

/-- Art. 113.1: la moción se aprueba por mayoría absoluta del Congreso. -/
def MocionCensura.aprobada (m : MocionCensura) : Prop :=
  2 * m.votosAFavor > m.diputados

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

/-- Art. 116.2–4: duración máxima de cada estado, en días, cuando la
Constitución la fija. El estado de sitio no tiene máximo constitucional: el
Congreso determina su duración. -/
def duracionMaxima : Estado → Option Nat
  | .alarma => some vigenteGobierno.alarmaMaxima
  | .excepcion => some vigenteGobierno.excepcionMaxima
  | .sitio => none

/-- Art. 116.2: el estado de alarma dura como máximo quince días. -/
theorem alarma_quince : duracionMaxima .alarma = some 15 := rfl

/-- Art. 116.3: el estado de excepción dura como máximo treinta días,
prorrogables por otro plazo igual. -/
theorem excepcion_treinta : duracionMaxima .excepcion = some 30 := rfl

/-- Art. 116.4: la duración del estado de sitio la determina el Congreso, no
la Constitución. -/
theorem sitio_sin_maximo : duracionMaxima .sitio = none := rfl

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
del Congreso y aprobación de la mayoría absoluta.

INTERPRETACIÓN: "la cuarta parte" se redondea al alza, para que 88 Diputados
cubran 350/4 = 87,5; redondear a la baja dejaría la iniciativa por debajo de la
cuarta parte exacta. -/
def cuartaParte (diputados : Nat) : Nat := (diputados + 3) / 4

/-- Art. 102.2: con 350 Diputados, la cuarta parte son 88 (redondeo al alza). -/
theorem cuarta_parte_350 : cuartaParte 350 = 88 := rfl


/-! ## Funciones, cese, Administración y control parlamentario (arts. 97, 101, 103 a 111 y 114) -/

/-- Art. 97: el Gobierno dirige la política interior y exterior, la
Administración y la defensa, y ejerce la función ejecutiva y la potestad
reglamentaria. -/
def funcionesGobierno : List String :=
  ["dirigir la política interior y exterior", "dirigir la Administración civil y militar",
   "dirigir la defensa del Estado", "función ejecutiva", "potestad reglamentaria"]

/-- Art. 97: cinco funciones enumeradas. -/
theorem cinco_funciones : funcionesGobierno.length = 5 := rfl

/-- Art. 101.1: causas del cese del Gobierno. -/
inductive CausaCese where
  | eleccionesGenerales
  | perdidaConfianza
  | dimisionPresidente
  | fallecimientoPresidente

/-- Art. 101.1: cualquiera de las cuatro causas hace cesar al Gobierno. -/
def causaCese : CausaCese → Bool
  | _ => true

/-- Art. 101.1: la pérdida de confianza hace cesar al Gobierno. -/
theorem cese_por_confianza : causaCese .perdidaConfianza = true := rfl

/-- Art. 101.2: el Gobierno cesante continúa en funciones hasta la toma de
posesión del nuevo. -/
def gobiernoCesanteEnFunciones : Bool := true

/-- Art. 101.2: el Gobierno cesante sigue en funciones. -/
theorem cesante_en_funciones : gobiernoCesanteEnFunciones = true := rfl

/-- Art. 103.1: principios de actuación de la Administración Pública. -/
def principiosAdministracion : List String :=
  ["eficacia", "jerarquía", "descentralización", "desconcentración", "coordinación",
   "sometimiento pleno a la ley y al Derecho"]

/-- Art. 103.1: la Administración sirve con objetividad los intereses generales. -/
theorem seis_principios : principiosAdministracion.length = 6 := rfl

/-- Art. 104.1: las Fuerzas y Cuerpos de seguridad dependen del Gobierno y
protegen derechos y libertades. -/
def dependenciaSeguridad : List String := ["Gobierno"]

/-- Art. 104.1: dependen del Gobierno. -/
theorem seguridad_gobierno : "Gobierno" ∈ dependenciaSeguridad := by decide

/-- Art. 104.2: una ley orgánica determina sus funciones y estatutos. -/
def seguridadLeyOrganica : Bool := true

/-- Art. 104.2: ley orgánica. -/
theorem seguridad_organica : seguridadLeyOrganica = true := rfl

/-- Art. 105: la ley regula la audiencia del interesado, el acceso a archivos y
el procedimiento administrativo. -/
def materiasAdministrativas : List String :=
  ["audiencia de los ciudadanos", "acceso a archivos y registros",
   "procedimiento de los actos administrativos"]

/-- Art. 105: tres materias. -/
theorem tres_materias : materiasAdministrativas.length = 3 := rfl

/-- Art. 106.1: los Tribunales controlan la potestad reglamentaria y la
legalidad administrativa. -/
def tribunalesControlanAdministracion : Bool := true

/-- Art. 106.1: sí la controlan. -/
theorem control_administracion : tribunalesControlanAdministracion = true := rfl

/-- Art. 106.2: derecho a indemnización por lesión en bienes o derechos,
salvo fuerza mayor. -/
def indemnizacion (fuerzaMayor : Bool) : Bool := !fuerzaMayor

/-- Art. 106.2: con fuerza mayor no hay indemnización. -/
theorem sin_indemnizacion_fuerza_mayor : indemnizacion true = false := rfl

/-- Art. 107: el Consejo de Estado es el supremo órgano consultivo del
Gobierno; una ley orgánica regula su composición y competencia. -/
def consejoDeEstado : List String := ["supremo órgano consultivo del Gobierno", "ley orgánica"]

/-- Art. 107: se regula por ley orgánica. -/
theorem consejo_estado : "ley orgánica" ∈ consejoDeEstado := by decide

/-- Art. 108: el Gobierno responde solidariamente ante el Congreso de los
Diputados. -/
def camaraDeResponsabilidad : String := "Congreso de los Diputados"

/-- Art. 108: la responsabilidad política es ante el Congreso. -/
theorem responsabilidad_congreso : camaraDeResponsabilidad = "Congreso de los Diputados" := rfl

/-- Art. 109: las Cámaras y sus Comisiones pueden recabar información del
Gobierno y de las autoridades del Estado y de las Comunidades Autónomas. -/
def puedenRecabarInfo : List String := ["Gobierno", "autoridades del Estado", "Comunidades Autónomas"]

/-- Art. 109: tres destinatarios. -/
theorem tres_destinatarios : puedenRecabarInfo.length = 3 := rfl

/-- Art. 110.1: las Cámaras y Comisiones pueden reclamar la presencia de los
miembros del Gobierno. -/
def puedenReclamarGobierno : Bool := true

/-- Art. 110.1: sí pueden. -/
theorem reclamar_gobierno : puedenReclamarGobierno = true := rfl

/-- Art. 111.1: los Reglamentos fijan un tiempo mínimo semanal para interpelaciones
y preguntas. -/
def tiempoMinimoSemanal : Bool := true

/-- Art. 111.1: hay tiempo mínimo semanal. -/
theorem tiempo_semanal : tiempoMinimoSemanal = true := rfl

/-- Art. 111.2: toda interpelación puede dar lugar a una moción. -/
def interpelacionAdmiteMocion : Bool := true

/-- Art. 111.2: sí admite moción. -/
theorem interpelacion_mocion : interpelacionAdmiteMocion = true := rfl

/-- Art. 114.1: si el Congreso niega la confianza, el Gobierno dimite y se
designa Presidente según el art. 99. -/
def trasNegarConfianza : List String := ["dimisión del Gobierno", "designación según art. 99"]

/-- Art. 114.1: el Gobierno dimite. -/
theorem dimision_tras_confianza : "dimisión del Gobierno" ∈ trasNegarConfianza := by decide

/-- Art. 114.2: si el Congreso adopta una moción de censura, el candidato se
entiende investido y el Rey lo nombra Presidente. -/
def trasMocionAprobada : List String := ["dimisión del Gobierno", "candidato investido", "nombramiento por el Rey"]

/-- Art. 114.2: el candidato queda investido. -/
theorem candidato_investido : "candidato investido" ∈ trasMocionAprobada := by decide


/-- Art. 100: los demás miembros del Gobierno son nombrados y separados por el
Rey, a propuesta de su Presidente. -/
def nombramientoMinistros : List String := ["Rey nombra y separa", "a propuesta del Presidente"]

/-- Art. 100: dos pasos. -/
theorem nombramiento_dos_pasos : nombramientoMinistros.length = 2 := rfl
end CE78.Gobierno
