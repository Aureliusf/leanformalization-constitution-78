/-! # Títulos VI y IX. Poder judicial y Tribunal Constitucional -/
namespace CE78.Justicia

/-- Art. 117.2. Medidas sujetas a reserva legal. -/
inductive Medida where
  | separacion | suspension | traslado | jubilacion
  deriving DecidableEq

/-- Arts. 117.3 a 117.5. La competencia legal se comprueba para cada actuación. -/
inductive Funcion where
  | juzgar | ejecutar | garantiaDeDerechos (atribucionExpresa : Bool) | otra

/-- Arts. 117.3 a 117.6. Circunstancias de un órgano y una actuación. -/
structure Jurisdiccion where
  competenciaLegal : Bool
  procedimientoLegal : Bool
  excepcion : Bool
  militar : Bool
  castrense : Bool
  sitio : Bool
  funcion : Funcion

/-- Art. 117.3 a 117.6.

INTERPRETACIÓN: el ámbito estrictamente castrense y el estado de sitio son dos
supuestos habilitantes distintos. No se exige su concurrencia. -/
def autorizada (j : Jurisdiccion) : Bool :=
  j.competenciaLegal && j.procedimientoLegal && !j.excepcion &&
  (!j.militar || j.castrense || j.sitio) &&
  match j.funcion with
  | .juzgar | .ejecutar => true
  | .garantiaDeDerechos legal => legal
  | .otra => false

/-- Arts. 118 a 121. Hechos aportados por quien consulta. -/
structure Proceso where
  resolucionFirme : Bool := false
  colaboracionRequerida : Bool := false
  gratuidadLegal : Bool := false
  insuficienciaAcreditada : Bool := false
  excepcionPublicidadLegal : Bool := false
  sentencia : Bool := false
  danoPorError : Bool := false
  danoPorFuncionamientoAnormal : Bool := false

/-- Arts. 118 a 121. Obligaciones y garantías exigibles en el proceso. -/
structure Garantias where
  cumplirResolucion : Bool
  colaborar : Bool
  gratuito : Bool
  publicidad : Bool
  motivacion : Bool
  audienciaPublica : Bool
  indemnizacionEstatal : Bool

/-- Arts. 118 a 121. Se distingue la publicidad ordinaria de la audiencia
pública de pronunciamiento de las sentencias (art. 120.3). -/
def garantias (p : Proceso) : Garantias :=
  ⟨p.resolucionFirme, p.colaboracionRequerida, p.gratuidadLegal || p.insuficienciaAcreditada,
   !p.excepcionPublicidadLegal, p.sentencia, p.sentencia,
   p.danoPorError || p.danoPorFuncionamientoAnormal⟩

/-- Arts. 122, 124.3, 125, 127, 162.2, 163 y 165. Materias de reserva normativa. -/
inductive Materia where
  | tribunales | carreraJudicial | personal | consejo | fiscalia | participacion
  | asociaciones | incompatibilidades | legitimacionResidual | cuestion
  | funcionamientoTC | estatutoTC | procedimientoTC | accionesTC

/-- Arts. 122, 124.3, 125, 127, 162.2, 163 y 165. El rango «ley» deja abierta
la posibilidad de otras reservas específicas. -/
inductive Rango where
  | ley | organica
  deriving DecidableEq

/-- Arts. 122, 124.3, 125, 127, 162.2, 163 y 165.

INTERPRETACIÓN: «estatuto orgánico» del Ministerio Fiscal no implica por sí
solo la exigencia de ley orgánica del art. 81.1. -/
def reserva : Materia → Rango
  | .tribunales | .carreraJudicial | .personal | .consejo | .legitimacionResidual
  | .funcionamientoTC | .estatutoTC | .procedimientoTC | .accionesTC => .organica
  | .fiscalia | .participacion | .asociaciones | .incompatibilidades | .cuestion => .ley

/-- Arts. 122.2, 123, 124.4, 126, 159.1 y 160. Órganos que intervienen. -/
inductive Organo where
  | rey | congreso | senado | gobierno | consejo | plenoTC | supremo
  | juez | tribunal | fiscalia
  deriving DecidableEq, Repr

/-- Arts. 123.2, 124.4 y 160. Presidencias y Fiscalía General. -/
inductive Cargo where
  | presidenteTS | fiscalGeneral | presidenteTC

/-- Arts. 123.2, 124.4 y 160. Requisitos del nombramiento. -/
structure Nombramiento where
  nombra : Organo
  propone : Organo
  oidoConsejo : Bool := false
  miembroTC : Bool := false
  anos : Nat := 0

/-- Arts. 123.2, 124.4 y 160. La audiencia del Consejo no exige su conformidad. -/
def nombramiento (periodo : Nat) (cargo : Cargo) (n : Nombramiento) : Bool :=
  n.nombra == .rey && match cargo with
  | .presidenteTS => n.propone == .consejo
  | .fiscalGeneral => n.propone == .gobierno && n.oidoConsejo
  | .presidenteTC => n.propone == .plenoTC && n.miembroTC && n.anos == periodo

/-- Art. 125. Modalidades de participación. -/
inductive Participacion where
  | popular | jurado (procesoPenal : Bool) | consuetudinario | tradicional

/-- Arts. 127.1 y 159.4. Se separa la mera afiliación de la dirección y el empleo. -/
inductive Actividad where
  | cargoPublico | afiliacion | mandatoRepresentativo | cargoPoliticoAdministrativo
  | direccionPartidoSindicato | empleoPartidoSindicato | carreraJudicialFiscal
  | profesionalMercantil | asociacionProfesional | otra

/-- Art. 127.1. Incompatibilidades expresas en activo.

INTERPRETACIÓN: el mandato representativo público es un cargo público.
No se presume afiliación por el mero trabajo para un partido. -/
def prohibidaEnActivo : Actividad → Bool
  | .cargoPublico | .mandatoRepresentativo | .cargoPoliticoAdministrativo
  | .afiliacion => true
  | _ => false

/-- Art. 159.4. El parámetro adicional recoge las incompatibilidades que
correspondan por el régimen judicial residual.

INTERPRETACIÓN: la enumeración específica distingue la afiliación de las
funciones directivas. No se extiende automáticamente la prohibición de
afiliación de los jueces en activo a los miembros del Tribunal. -/
def incompatibleTC (actividad : Actividad) (incompatibleResidual : Bool) : Bool :=
  incompatibleResidual || match actividad with
  | .mandatoRepresentativo | .cargoPoliticoAdministrativo | .direccionPartidoSindicato
  | .empleoPartidoSindicato | .carreraJudicialFiscal | .profesionalMercantil => true
  | _ => false

/-- Art. 124.1. Formas de promover la acción de la justicia. -/
inductive Impulso where
  | oficio | peticionInteresado
  deriving DecidableEq

/-- Art. 124.1. Misiones del Ministerio Fiscal, sin excluir la actuación
que otros órganos tengan encomendada. -/
inductive Mision where
  | legalidad | derechosCiudadanos | interesPublico | independenciaTribunales | interesSocial
  deriving DecidableEq

/-- Arts. 117.1 y 159.5. Requisitos de independencia e inamovilidad. -/
structure Estatuto where
  independiente : Bool
  inamovible : Bool
  deriving DecidableEq

/-- Arts. 117 a 127. Organización, actuación y garantías. -/
structure PoderJudicial where
  enNombreDe : Organo := .rey
  estatuto : Estatuto := ⟨true, true⟩
  impulso : List Impulso := [.oficio, .peticionInteresado]
  misiones : List Mision :=
    [.legalidad, .derechosCiudadanos, .interesPublico, .independenciaTribunales, .interesSocial]
  exigeOrganosPropios : Bool := true
  medidas : List Medida := [.separacion, .suspension, .traslado, .jubilacion]
  jurisdiccion : Jurisdiccion → Bool := autorizada
  efectos : Proceso → Garantias := garantias
  gobierno : Organo := .consejo
  cuerpoUnico : Bool := true
  superiorOrdinario : Organo := .supremo
  policiaJudicial : List Organo := [.juez, .tribunal, .fiscalia]
  participante : Participacion → Bool := fun
    | .jurado penal => penal
    | _ => true
  incompatible : Actividad → Bool := prohibidaEnActivo

/-- Art. 117.1. Se verifica la atribución de la administración de justicia
sin decidir si la independencia es efectiva en un caso concreto. -/
def administraJusticia (r : PoderJudicial) (nombre : Organo)
    (juezOMagistrado integranteDelPoderJudicial : Bool) : Bool :=
  nombre == r.enNombreDe && juezOMagistrado && integranteDelPoderJudicial

/-- Art. 124.1 y 124.2. Se distinguen los fines y el cauce institucional
de los principios abiertos de legalidad e imparcialidad. -/
def actuacionFiscal (r : PoderJudicial) (via : Impulso) (fin : Mision)
    (organoPropio : Bool) : Bool :=
  r.impulso.contains via && r.misiones.contains fin &&
  (!r.exigeOrganosPropios || organoPropio)

/-- Art. 117.2. Condiciones necesarias de la medida sobre un juez o magistrado. -/
def medidaPermitida (r : PoderJudicial) (m : Medida) (causa garantiasLegales : Bool) : Bool :=
  !r.medidas.contains m || (causa && garantiasLegales)

/-- Art. 123.1. La reserva sobre garantías constitucionales impide inferir de
este artículo la superioridad del Supremo en esa materia. -/
def superior (r : PoderJudicial) (garantiasConstitucionales : Bool) : Option Organo :=
  if garantiasConstitucionales then none else some r.superiorOrdinario

/-- Art. 125. La determinación legal del proceso se aporta como dato externo. -/
def participa (r : PoderJudicial) (via : Participacion) (ciudadano formaLegal : Bool) : Bool :=
  ciudadano && formaLegal && r.participante via

/-- Art. 127.1 y 127.2. La ley puede añadir incompatibilidades. -/
def incompatible (r : PoderJudicial) (a : Actividad) (activo porLey : Bool) : Bool :=
  porLey || (activo && r.incompatible a)

/-- Arts. 122.3 y 159.1 a 159.3. Plazas por procedencia y requisitos comunes.
La presidencia del Supremo queda fuera del número de vocales del Consejo. -/
structure Composicion where
  total : Nat
  judiciales : Nat
  congreso : Nat
  senado : Nat
  gobierno : Nat
  consejo : Nat
  mandato : Nat
  numerador : Nat := 3
  denominador : Nat := 5
  experienciaSuperiorA : Nat := 15
  nombra : Organo := .rey
  deriving Repr

/-- Arts. 122.3 y 159.1. Las plazas deben cubrir el total sin doble cómputo. -/
def completa (c : Composicion) : Bool :=
  c.judiciales + c.congreso + c.senado + c.gobierno + c.consejo == c.total

/-- Arts. 122.3 y 159.1. Votación de cada propuesta parlamentaria.

INTERPRETACIÓN: el denominador se refiere a los miembros de la Cámara,
no a los presentes. -/
def propuesta (c : Composicion) (miembros favor : Nat) : Bool :=
  0 < miembros && favor ≤ miembros && 0 < c.denominador &&
  c.numerador * miembros ≤ c.denominador * favor

/-- Arts. 122.3 y 159.2. Perfiles profesionales relevantes. -/
inductive Profesion where
  | juez | magistrado | fiscal | profesorUniversidad | funcionario | abogado | otroJurista
  deriving DecidableEq

/-- Arts. 122.3 y 159.2. Se presupone la condición de jurista. -/
structure Jurista where
  profesion : Profesion
  reconocidaCompetencia : Bool
  ejercicio : Nat

/-- Arts. 122.3 y 159.2. El requisito de experiencia es estricto. -/
def experto (c : Composicion) (j : Jurista) : Bool :=
  j.reconocidaCompetencia && c.experienciaSuperiorA < j.ejercicio

/-- Art. 122.3. Los requisitos de los juristas propuestos por las Cámaras
no se imponen al turno de procedencia judicial. -/
def vocalElegible (c : Composicion) (turnoJudicial : Bool) (j : Jurista) : Bool :=
  if turnoJudicial then j.profesion == .juez || j.profesion == .magistrado
  else experto c j

/-- Art. 161.1. Objetos de conocimiento del Tribunal Constitucional. -/
inductive Asunto where
  | inconstitucionalidad (fuerzaDeLey : Bool)
  | amparo (derechoDel53_2 formaLegal : Bool)
  | conflicto (estadoComunidad entreComunidades : Bool)
  | otro (atribuidoPorConstitucion porLeyOrganica : Bool)

/-- Art. 161.1. El ámbito de amparo se obtiene del régimen del art. 53.2. -/
def competencia : Asunto → Bool
  | .inconstitucionalidad fuerza => fuerza
  | .amparo protegido forma => protegido && forma
  | .conflicto ec cc => ec || cc
  | .otro ce lo => ce || lo

/-- Art. 162.1. Solicitantes y circunstancias relevantes. -/
inductive Solicitante where
  | presidenteGobierno | defensor | diputados (numero : Nat) | senadores (numero : Nat)
  | ejecutivoAutonomico | asamblea (procede : Bool) | personaNatural (interesLegitimo : Bool)
  | personaJuridica (interesLegitimo : Bool) | fiscalia | otro

/-- Art. 162.1 y 162.2.

INTERPRETACIÓN: el número de parlamentarios es un mínimo por Cámara,
sin sumar diputados y senadores ni excluir adhesiones adicionales. -/
def legitimado (minDiputados minSenadores : Nat) (asunto : Asunto)
    (s : Solicitante) (porLeyOrganica : Bool) : Bool :=
  match asunto with
  | .inconstitucionalidad _ => match s with
    | .presidenteGobierno | .defensor | .ejecutivoAutonomico => true
    | .diputados n => minDiputados ≤ n
    | .senadores n => minSenadores ≤ n
    | .asamblea procede => procede
    | _ => false
  | .amparo .. => match s with
    | .personaNatural interes | .personaJuridica interes => interes
    | .defensor | .fiscalia => true
    | _ => false
  | _ => porLeyOrganica

/-- Arts. 161.2 y 163. La cuestión judicial no comparte el efecto
suspensivo de la impugnación gubernamental. -/
inductive Incidente where
  | impugnacion (delGobierno actoAutonomico : Bool)
  | cuestion (organoJudicial rangoLey aplicable decisiva duda supuestosLegales : Bool)

/-- Arts. 161.2 y 163. Efecto del incidente y plazo máximo de revisión en meses. -/
inductive Efecto where
  | noProcede | plantearSinSuspension | suspender (plazo : Nat)
  deriving DecidableEq

/-- Arts. 161.2 y 163. Plazo para ratificar o levantar la suspensión.
No se presume qué decisión se toma al vencer el plazo. -/
def efecto (meses : Nat) : Incidente → Efecto
  | .impugnacion g a => if g && a then .suspender meses else .noProcede
  | .cuestion j l a d c s =>
    if j && l && a && d && c && s then .plantearSinSuspension else .noProcede

/-- Arts. 161.1.a y 164.1 a 164.2. Datos del fallo y su publicación. -/
structure Sentencia where
  publicadaBOE : Bool
  votosParticulares : Bool
  votosPublicados : Bool
  diasDesdePublicacion : Nat
  declaraInconstitucionalidad : Bool
  soloEstimacionSubjetiva : Bool
  falloExcluyeResto : Bool

/-- Arts. 161.1.a y 164.1 a 164.2. La firmeza de los fallos anteriores
se distingue del efecto sobre la jurisprudencia. -/
structure Resultado where
  publicacionCorrecta : Bool
  cosaJuzgada : Bool
  recurrible : Bool
  frenteATodos : Bool
  subsisteResto : Bool
  afectaJurisprudencia : Bool
  conservaCosaJuzgadaAnterior : Bool

/-- Arts. 161.1.a y 164.1 a 164.2. El día de publicación tiene índice cero. -/
def efectosSentencia (dias : Nat) (s : Sentencia) : Resultado :=
  ⟨s.publicadaBOE && (!s.votosParticulares || s.votosPublicados),
   s.publicadaBOE && dias ≤ s.diasDesdePublicacion, false,
   s.declaraInconstitucionalidad || !s.soloEstimacionSubjetiva,
   !s.falloExcluyeResto, s.declaraInconstitucionalidad, true⟩

/-- Arts. 117 a 127 y 159 a 165. Datos modificables de ambos títulos. -/
structure Reglas where
  poder : PoderJudicial := {}
  rango : Materia → Rango := reserva
  nombrar : Nat → Cargo → Nombramiento → Bool := nombramiento
  presidenteConsejoEsPresidenteTS : Bool := true
  consejo : Composicion
  tribunal : Composicion
  profesionesTC : List Profesion
  estatutoTC : Estatuto := ⟨true, true⟩
  prohibicionTC : Actividad → Bool → Bool := incompatibleTC
  fracciones : Nat
  intervalo : Nat
  presidenciaTC : Nat
  competente : Asunto → Bool := competencia
  diputados : Nat
  senadores : Nat
  legitimacion : Nat → Nat → Asunto → Solicitante → Bool → Bool := legitimado
  plazoSuspension : Nat
  incidente : Nat → Incidente → Efecto := efecto
  diasCosaJuzgada : Nat
  fallo : Nat → Sentencia → Resultado := efectosSentencia

/-- Arts. 122.3, 159.1 a 159.3, 160, 161.2, 162.1 y 164.1. -/
def vigente : Reglas where
  consejo := { total := 20, judiciales := 12, congreso := 4, senado := 4,
               gobierno := 0, consejo := 0, mandato := 5 }
  tribunal := { total := 12, judiciales := 0, congreso := 4, senado := 4,
                gobierno := 2, consejo := 2, mandato := 9 }
  profesionesTC := [.magistrado, .fiscal, .profesorUniversidad, .funcionario, .abogado]
  fracciones := 3
  intervalo := 3
  presidenciaTC := 3
  diputados := 50
  senadores := 50
  plazoSuspension := 5
  diasCosaJuzgada := 1

/-- Art. 159.2. Elegibilidad profesional previa a las incompatibilidades. -/
def elegibleTC (r : Reglas) (j : Jurista) : Bool :=
  r.profesionesTC.contains j.profesion && experto r.tribunal j

/-- Arts. 122.3 y 159.1. El turno judicial del Consejo no prejuzga el
procedimiento de selección que el art. 122.3 remite a la ley orgánica. -/
inductive Turno where
  | judicial | congreso | senado | gobierno | consejo
  deriving DecidableEq

/-- Arts. 122.3 y 159.1. Para los turnos parlamentarios se aporta el recuento
de la Cámara proponente, en los demás se da por acreditada la propuesta. -/
structure Plaza where
  persona : Nat
  jurista : Jurista
  turno : Turno
  nombradoPor : Organo
  anos : Nat
  miembros : Nat := 0
  favor : Nat := 0

/-- Arts. 122.3 y 159.1 a 159.4. Composición y elegibilidad en la designación.
Las incompatibilidades en el ejercicio se examinan con `incompatibleTC`. -/
def composicionValida (r : Reglas) (esTC : Bool) (plazas : List Plaza) : Bool :=
  let c := if esTC then r.tribunal else r.consejo
  let turnos := plazas.map Plaza.turno
  (plazas.map Plaza.persona).eraseDups.length == c.total && plazas.length == c.total &&
  turnos.count .judicial == c.judiciales && turnos.count .congreso == c.congreso &&
  turnos.count .senado == c.senado && turnos.count .gobierno == c.gobierno &&
  turnos.count .consejo == c.consejo && plazas.all fun p =>
    p.nombradoPor == c.nombra && p.anos == c.mandato &&
    (if esTC then elegibleTC r p.jurista else vocalElegible c (p.turno == .judicial) p.jurista) &&
    match p.turno with
    | .congreso | .senado => propuesta c p.miembros p.favor
    | _ => true

theorem plazas_sin_duplicados (r : Reglas) (tc : Bool) (plazas : List Plaza)
    (h : composicionValida r tc plazas = true) :
    (plazas.map Plaza.persona).eraseDups.length = plazas.length := by
  simp only [composicionValida, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.1.1.1.1.1.1.trans h.1.1.1.1.1.1.2.symm

/-- Art. 159.3. Tamaño de cada turno de renovación si el reparto es exacto
y el calendario cubre un mandato completo. -/
def renovacion (r : Reglas) : Option Nat :=
  if r.fracciones > 0 && r.intervalo > 0 && r.fracciones * r.intervalo == r.tribunal.mandato &&
      r.tribunal.total > 0 && r.tribunal.total % r.fracciones == 0 then
    some (r.tribunal.total / r.fracciones)
  else none

/-- Arts. 161 y 162. Se comprueban separadamente competencia y legitimación. -/
def admite (r : Reglas) (a : Asunto) (s : Solicitante) (porLeyOrganica := false) : Bool :=
  r.competente a && r.legitimacion r.diputados r.senadores a s porLeyOrganica

/-- Arts. 122.3 y 159.1. La unanimidad debe poder alcanzar la mayoría exigida. -/
def alcanzable (c : Composicion) : Bool :=
  0 < c.numerador && c.numerador ≤ c.denominador

/-- Arts. 117.6, 119, 122.3 y 159 a 164. Propiedades comprobables tras una reforma. -/
def controles : List (String × String × (Reglas → Bool)) :=
  [("justicia_sin_excepcion", "117.6", fun r =>
      !r.poder.jurisdiccion ⟨true, true, true, false, false, false, .juzgar⟩),
   ("justicia_gratuita", "119", fun r => (r.poder.efectos { insuficienciaAcreditada := true }).gratuito),
   ("independencia_judicial", "117.1, 159.5", fun r =>
      r.poder.estatuto.independiente && r.poder.estatuto.inamovible &&
      r.estatutoTC.independiente && r.estatutoTC.inamovible),
   ("fiscalia_por_peticion", "124.1, 124.2", fun r =>
      actuacionFiscal r.poder .peticionInteresado .derechosCiudadanos true &&
      !actuacionFiscal r.poder .oficio .derechosCiudadanos false),
   ("consejo_completo", "122.3", fun r => completa r.consejo && r.presidenteConsejoEsPresidenteTS),
   ("tc_completo", "159.1", fun r => completa r.tribunal),
   ("mayorias_judiciales", "122.3, 159.1", fun r => alcanzable r.consejo && alcanzable r.tribunal),
   ("tc_renovable", "159.3", fun r => (renovacion r).isSome),
   ("tc_presidencia", "159.3, 160", fun r => 0 < r.presidenciaTC && r.presidenciaTC ≤ r.tribunal.mandato),
   ("tc_defensor", "162.1", fun r => admite r (.amparo true true) .defensor &&
     admite r (.inconstitucionalidad true) .defensor),
   ("tc_suspension", "161.2, 163", fun r =>
     r.incidente r.plazoSuspension (.impugnacion true true) == .suspender r.plazoSuspension &&
     r.incidente r.plazoSuspension (.cuestion true true true true true true) == .plantearSinSuspension),
   ("tc_cosa_juzgada", "164.1", fun r => r.diasCosaJuzgada == 1)]

theorem controles_vigentes : controles.all (fun t => t.2.2 vigente) = true := by decide

theorem gratuito_por_insuficiencia (p : Proceso) (h : p.insuficienciaAcreditada = true) :
    (vigente.poder.efectos p).gratuito = true := by
  change (p.gratuidadLegal || p.insuficienciaAcreditada) = true
  simp [h]

theorem sin_tribunales_excepcion (j : Jurisdiccion) (h : j.excepcion = true) :
    vigente.poder.jurisdiccion j = false := by
  change autorizada j = false
  simp [autorizada, h]

theorem renovacion_exacta {r : Reglas} {n : Nat} (h : renovacion r = some n) :
    r.fracciones * n = r.tribunal.total := by
  unfold renovacion at h
  split at h
  · rename_i condiciones
    simp only [Bool.and_eq_true, beq_iff_eq] at condiciones
    have hmod := condiciones.2
    injection h with heq
    rw [← heq, Nat.mul_div_cancel' (Nat.dvd_of_mod_eq_zero hmod)]
  · contradiction

theorem umbral_diputados (n : Nat) :
    admite vigente (.inconstitucionalidad true) (.diputados n) = true ↔ 50 ≤ n := by
  change decide (50 ≤ n) = true ↔ _
  simp

example : renovacion vigente = some 4 := by decide
example : elegibleTC vigente ⟨.abogado, true, 15⟩ = false := by decide
example : elegibleTC vigente ⟨.abogado, true, 16⟩ = true := by decide
example : admite vigente (.amparo true true) (.personaJuridica false) = false := by decide
example : propuesta vigente.consejo 300 179 = false ∧ propuesta vigente.consejo 300 180 = true := by decide

end CE78.Justicia
