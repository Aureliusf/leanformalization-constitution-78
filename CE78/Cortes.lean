/-!
# Cortes Generales, Gobierno y relaciones entre ambos

Arts. 66 a 116. Cada comprobación local recibe los hechos externos (por ejemplo,
la proporcionalidad del reparto o la existencia de una consulta previa). Las
unidades de los plazos son las del texto. No se convierten meses en días.
-/
namespace CE78.Cortes

/-- Arts. 66.1 y 69.1. Las dos Cámaras. -/
inductive Camara where
  | congreso | senado
  deriving Repr, DecidableEq

/-- Arts. 66.1, 69.1, 71 a 78, 82 a 111 y 114 a 116. Titulares de funciones. -/
inductive Organo where
  | cortes | camara (c : Camara) | presidenteCamara (c : Camara)
  | diputacion (c : Camara) | comision (c : Camara) | tribunales | salaPenalSupremo
  | gobierno | presidenteGobierno | consejoMinistros | consejoEstado | rey
  | constitucional | asamblea | colegiadoSuperior
  deriving Repr, DecidableEq

/-- Arts. 66, 69, 70 a 72, 74, 78, 82, 86, 88 a 92 y 95 a 116.
La Cámara de cada mandato es un argumento de la atribución. -/
inductive Funcion where
  | representarPueblo | legislar | aprobarPresupuestos | controlarGobierno
  | representarTerritorio | revisarCredenciales | juzgarParlamentario
  | fijarAsignacion (c : Camara) | dictarReglamento (c : Camara)
  | aprobarPresupuestoPropio (c : Camara) | elegirMesa (c : Camara)
  | estatutoPersonalConjunto | presidirSesionConjunta | tituloIINoLegislativo
  | administrarSede (c : Camara) | presidirPermanente (c : Camara)
  | dictarDecretoLegislativo | dictarDecretoLey | aprobarProyecto
  | recibirProposicionSenado | remitirProyecto | deliberarProyecto
  | sancionarPromulgarPublicar | proponerConsulta | autorizarConsulta | convocarConsulta
  | declararContradiccionTratado | politicaInteriorExterior | administracionCivilMilitar
  | defensa | ejecutar | potestadReglamentaria | dirigirCoordinarGobierno
  | proponerCandidato | canalizarPropuesta | otorgarConfianza | nombrarPresidente
  | proponerMinistros | nombrarSepararMinistros | juzgarGobierno | dirigirSeguridad
  | fiscalizarAdministracion | consultaSuprema | exigirResponsabilidadSolidaria
  | presentarConfianza | votarCensura | proponerDisolucion | decretarDisolucion
  | refrendarDisolucion99 | declararAlarma | declararExcepcion | proponerSitio | declararSitio
  deriving Repr, DecidableEq

/-- Arts. 66.1–2, 69.1, 70.2, 71.3–4, 72, 74.1, 78.2, 82.1, 85, 86.1,
88, 89.2, 90.1, 91, 92.2, 95.2, 97, 98.2, 99, 100, 102.1, 104.1,
106.1, 107, 108, 112, 113.1, 114, 115.1 y 116.2–4. -/
def titular : Funcion → Organo
  | .representarPueblo | .legislar | .aprobarPresupuestos | .controlarGobierno
  | .estatutoPersonalConjunto | .tituloIINoLegislativo => .cortes
  | .representarTerritorio | .deliberarProyecto => .camara .senado
  | .revisarCredenciales | .fiscalizarAdministracion => .tribunales
  | .juzgarParlamentario | .juzgarGobierno => .salaPenalSupremo
  | .fijarAsignacion c | .dictarReglamento c | .aprobarPresupuestoPropio c
  | .elegirMesa c => .camara c
  | .presidirSesionConjunta | .remitirProyecto | .canalizarPropuesta
  | .refrendarDisolucion99 => .presidenteCamara .congreso
  | .administrarSede c | .presidirPermanente c => .presidenteCamara c
  | .dictarDecretoLegislativo | .dictarDecretoLey | .politicaInteriorExterior
  | .administracionCivilMilitar | .defensa | .ejecutar | .potestadReglamentaria
  | .dirigirSeguridad | .declararAlarma | .declararExcepcion | .proponerSitio => .gobierno
  | .aprobarProyecto => .consejoMinistros
  | .recibirProposicionSenado | .autorizarConsulta | .otorgarConfianza
  | .exigirResponsabilidadSolidaria | .votarCensura | .declararSitio => .camara .congreso
  | .sancionarPromulgarPublicar | .convocarConsulta | .proponerCandidato
  | .nombrarPresidente | .nombrarSepararMinistros | .decretarDisolucion => .rey
  | .proponerConsulta | .dirigirCoordinarGobierno | .proponerMinistros
  | .presentarConfianza | .proponerDisolucion => .presidenteGobierno
  | .declararContradiccionTratado => .constitucional
  | .consultaSuprema => .consejoEstado

/-- Art. 69.3. Circunscripciones insulares enumeradas en el texto en vigor. -/
inductive Isla where
  | granCanaria | mallorca | tenerife | ibiza | formentera | menorca | fuerteventura
  | laGomera | elHierro | lanzarote | laPalma
  deriving Repr, DecidableEq

/-- Art. 70.1. Una persona puede reunir varias causas. -/
inductive Cargo where
  | tribunalConstitucional | altoCargoDeterminado (miembroGobierno : Bool)
  | defensorPueblo | magistradoJuezFiscal (activo : Bool)
  | militarProfesionalOSeguridad (activo : Bool) | juntaElectoral
  deriving Repr, DecidableEq

/-- Art. 70.1.a–f. Mínimo constitucional, sin añadir causas de la ley electoral.

INTERPRETACIÓN: «en activo» califica a ambos grupos de la letra e, en vez de
calificar únicamente a los miembros de seguridad y policía. -/
def incompatible : Cargo → Bool
  | .altoCargoDeterminado gobierno => !gobierno
  | .magistradoJuezFiscal activo | .militarProfesionalOSeguridad activo => activo
  | _ => true

/-- Arts. 67.3 y 79.1–3. Las abstenciones son la diferencia hasta los presentes. -/
structure Votacion where
  miembros : Nat
  presentes : Nat
  favor : Nat
  contra : Nat
  convocatoria : Bool := true
  votosPersonales : Bool := true
  deriving Repr

/-- Arts. 72.1, 79.2 y 90.2. Denominadores distintos para cada tipo de acuerdo.

INTERPRETACIÓN: «mayoría simple» compara votos afirmativos con negativos.
No se equipara al umbral supletorio del art. 79.2, que incluye abstenciones. -/
inductive Mayoria where
  | absoluta | presentes | simple
  deriving Repr, DecidableEq

/-- Arts. 67.3 y 79.1–3. Un recuento imposible nunca otorga quórum. -/
def quorum (v : Votacion) : Bool :=
  v.convocatoria && v.votosPersonales && v.favor + v.contra ≤ v.presentes &&
  v.presentes ≤ v.miembros && 2 * v.presentes > v.miembros

/-- Arts. 72.1, 79.2, 90.2, 99.3 y 112. -/
def acuerdo (m : Mayoria) (v : Votacion) : Bool :=
  quorum v && match m with
    | .absoluta => 2 * v.favor > v.miembros
    | .presentes => 2 * v.favor > v.presentes
    | .simple => v.favor > v.contra

/-- Arts. 75.3, 81.1, 82.1, 86.1 y 87.3. Las materias pueden solaparse. -/
inductive Materia where
  | reforma | internacional | bases | presupuestos | tributaria | gracia
  | desarrolloFundamental | estatutoAutonomia | electoralGeneral | otraOrganica
  | institucionesBasicas | tituloI | regimenAutonomico
  deriving Repr, DecidableEq

/-- Arts. 81.1, 86.1 y 87.3. Una iniciativa incluye todas sus materias. -/
def reservaOrganica : List Materia :=
  [.desarrolloFundamental, .estatutoAutonomia, .electoralGeneral, .otraOrganica]

/-- Arts. 74.2, 94.1, 145.2 y 158.2. -/
inductive Decision where
  | tratado | cooperacion | compensacion
  deriving Repr, DecidableEq

/-- Arts. 92.3, 93, 103.2–3, 104.2, 105, 107 y 116.1. -/
inductive Regulacion where
  | referendum | cesionInternacional | organosAdministracion | funcionPublica
  | cuerposSeguridad | audienciaNormas | archivos | procedimientoAdministrativo
  | consejoEstado | estadosExtraordinarios | estatutoGobierno | sancionesComparecencia
  | iniciativaPopular | eleccionSenado
  deriving Repr, DecidableEq

/-- Arts. 69.2, 76.2, 81.1, 87.3, 92.3, 93, 98.4, 103.2–3, 104.2, 105, 107 y 116.1.
El tipo «ley» no excluye reservas adicionales por razón de la materia. -/
inductive Rango where
  | ley | organica
  deriving Repr, DecidableEq

/-- Arts. 94.1.a–e y 96.2. -/
inductive Tratado where
  | politico | militar | integridadTerritorial | derechosDeberesTituloI
  | obligacionesFinancieras | alteraLey | requiereLegislacion
  deriving Repr, DecidableEq

/-- Arts. 78.2, 86.2 y 116.2–5. -/
inductive Estado where
  | alarma | excepcion | sitio
  deriving Repr, DecidableEq

/-- Art. 71.1–2. Límites a la actuación contra parlamentarios. -/
inductive Actuacion where
  | exigirResponsabilidad (opinionFuncional : Bool)
  | detener (flagrante : Bool)
  | inculparOProcesar (autorizacionPreviaCamara : Bool)
  deriving Repr

/-- Art. 87.1–3. La remisión autonómica se dirige a la Mesa del Congreso. -/
inductive Iniciativa where
  | gobierno | congreso | senado | asambleaSolicita | asambleaRemite (delegados : Nat)
  | popular (firmas : Nat)
  deriving Repr, DecidableEq

/-- Art. 98.1–2. Los vicepresidentes son opcionales. -/
inductive Miembro where
  | presidente | vicepresidente | ministro | otro (previstoPorLey : Bool)
  deriving Repr, DecidableEq

/-- Arts. 68.1 y 69.2. Garantías comunes del sufragio. -/
def sufragio (universal libre igual directo secreto : Bool) : Bool :=
  universal && libre && igual && directo && secreto

/-- Art. 68.5. La residencia en el extranjero no elimina el derecho. -/
def elector (espanol plenoUsoDerechos : Bool) : Bool := espanol && plenoUsoDerechos

/-- Art. 69.5. La designación estatutaria ha de asegurar la proporcionalidad. -/
def designacion (hayAsamblea proporcional : Bool) : Option Organo :=
  if !proporcional then none else some (if hayAsamblea then .asamblea else .colegiadoSuperior)

/-- Art. 71.1–2. Solo se comprueba el obstáculo parlamentario.

INTERPRETACIÓN: la inviolabilidad por opiniones funcionales subsiste al
cese, pues el límite temporal se predica de la inmunidad del apartado 2. -/
def permitido71 (enMandato : Bool) : Actuacion → Bool
  | .exigirResponsabilidad funcional => !funcional
  | .detener flagrante => !enMandato || flagrante
  | .inculparOProcesar autorizacion => !enMandato || autorizacion

/-- Art. 76.1–2. Restricciones incluso ante una comisión conjunta. -/
def investigacion (interesPublico vinculaTribunales afectaResoluciones
    requerimiento comparece : Bool) : Bool :=
  interesPublico && !vinculaTribunales && !afectaResoluciones &&
  (!requerimiento || comparece)

/-- Art. 77.1–2. Peticiones individuales y colectivas. -/
def peticion (escrita manifestacionDirecta remitida exigeExplicacion explica : Bool) : Bool :=
  escrita && !manifestacionDirecta && (!(remitida && exigeExplicacion) || explica)

/-- Arts. 78.2–3 y 116.5. Órgano que ejerce las facultades de los arts. 86 y 116. -/
def sustitucion (disueltaOExpirada nuevasCortesConstituidas : Bool) : Organo :=
  if disueltaOExpirada && !nuevasCortesConstituidas then .diputacion .congreso
  else .camara .congreso

/-- Art. 84. Facultad de oposición y posibilidad de proponer la derogación. -/
def oposicionDelegacion (enVigor contraria seOpone : Bool) : Bool × Bool :=
  let cabe := enVigor && contraria
  (cabe, cabe && seOpone)

/-- Arts. 88 y 89. Se conserva la iniciativa aun cuando un proyecto tenga prioridad. -/
def tramite (i : Iniciativa) (consejo motivos antecedentes enviadoAlCongreso
    consideradaSenado impidePorPrioridad : Bool) : Bool :=
  match i with
  | .gobierno => consejo && motivos && antecedentes && enviadoAlCongreso
  | .senado => !impidePorPrioridad && (!consideradaSenado || enviadoAlCongreso)
  | _ => !impidePorPrioridad

/-- Arts. 93 y 95.2. Garantes de cumplimiento y legitimados ante el TC. -/
def intervencionTratado (organo : Organo) (consultaTC : Bool) : Bool :=
  match organo with
  | .gobierno => true
  | .camara _ => consultaTC
  | .cortes => !consultaTC
  | _ => false

/-- Art. 96.1. Incorporación al Derecho interno. -/
def incorporado (celebracionValida publicadoOficialmente : Bool) : Bool :=
  celebracionValida && publicadoOficialmente

/-- Art. 96.1. Derogación, modificación o suspensión. -/
def cambioTratado (previstoEnTratado conformeDerechoInternacional : Bool) : Bool :=
  previstoEnTratado || conformeDerechoInternacional

/-- Art. 98.1.

INTERPRETACIÓN: se exige al menos un ministro por ser una categoría
necesaria, sin imponer una cantidad concreta ni exigir vicepresidencias. -/
def composicionGobierno (miembros : List Miembro) : Bool :=
  miembros.count .presidente == 1 && miembros.contains .ministro &&
  !miembros.contains (.otro false)

/-- Art. 98.3. -/
def actividadCompatible (representacionNoParlamentaria funcionPublicaAjena
    profesional mercantil : Bool) : Bool :=
  !(representacionNoParlamentaria || funcionPublicaAjena || profesional || mercantil)

/-- Art. 99.1–2. Presupuestos para someter a votación al candidato propuesto. -/
def candidatura (renovacionOtroSupuesto consultaGrupos propuestaRey
    viaPresidenteCongreso programaExpuesto solicitaConfianza : Bool) : Bool :=
  renovacionOtroSupuesto && consultaGrupos && propuestaRey && viaPresidenteCongreso &&
  programaExpuesto && solicitaConfianza

/-- Art. 100. Nombramiento o separación de un miembro distinto del Presidente. -/
def cambioMinistro (m : Miembro) (propuestaPresidente actoRey : Bool) : Bool :=
  m != .presidente && m != .otro false && propuestaPresidente && actoRey

/-- Art. 101.1–2. Gobierno cesante en funciones hasta la toma de posesión. -/
def enFunciones (elecciones pierdeConfianza dimision fallecimiento nuevoPosesionado : Bool) : Bool :=
  (elecciones || pierdeConfianza || dimision || fallecimiento) && !nuevoPosesionado

/-- Art. 103.3. La ley debe garantizar el acceso por mérito y capacidad. -/
def accesoFuncionPublica (merito capacidad : Bool) : Bool := merito && capacidad

/-- Art. 105.a y c. Audiencia en la elaboración de disposiciones y en los actos. -/
def audiencia (disposicionQueAfecta directa asociacionReconocida actoQueExigeAudiencia
    oidoInteresado : Bool) : Bool :=
  (!disposicionQueAfecta || directa || asociacionReconocida) &&
  (!actoQueExigeAudiencia || oidoInteresado)

/-- Art. 105.b. Se comprueban las tres excepciones del texto. -/
def accesoArchivos (seguridadDefensa averiguacionDelitos intimidad : Bool) : Bool :=
  !(seguridadDefensa || averiguacionDelitos || intimidad)

/-- Art. 106.2. Presupuestos constitucionales de indemnización. -/
def indemnizacion (lesion consecuenciaServicio fuerzaMayor : Bool) : Bool :=
  lesion && consecuenciaServicio && !fuerzaMayor

/-- Arts. 109 y 110.1. Órganos que pueden recabar información o presencia. -/
def controlParlamentario (organo : Organo) (reclamaPresencia viaPresidente : Bool) : Bool :=
  match organo with
  | .camara _ | .comision _ => reclamaPresencia || viaPresidente
  | _ => false

/-- Art. 110.2. Acceso, audiencia y solicitud de informes de funcionarios propios. -/
def intervencionGobierno (destino : Organo) (solicitaInforme deSuDepartamento : Bool) : Bool :=
  match destino with
  | .camara _ | .comision _ => !solicitaInforme || deSuDepartamento
  | _ => false

/-- Art. 111.1–2. La interpelación habilita una moción, sin exigir que se formule.

INTERPRETACIÓN: el tiempo mínimo semanal debe ser positivo. La Constitución
no establece su cuantía. -/
def debateControl (minimoSemanal : Nat) (interpelacion mocion : Bool) : Bool :=
  minimoSemanal > 0 && (!mocion || interpelacion)

/-- Art. 116.5–6. Convocatoria automática, continuidad de los poderes y
subsistencia de la responsabilidad del Gobierno y sus agentes. -/
def continuidadEstado (enSesiones convocadas interrupcion alteraResponsabilidad : Bool) : Bool :=
  (enSesiones || convocadas) && !interrupcion && !alteraResponsabilidad

/-- Arts. 67 a 116. Requisitos institucionales independientes de las cifras y
mayorías. Se pueden sustituir sin cambiar los algoritmos de votación. -/
structure Garantias where
  /-- Art. 67.3. Las reuniones irregulares no vinculan ni habilitan funciones o privilegios. -/
  reunion : (convocada vincula ejerceFunciones ostentaPrivilegios : Bool) → Bool :=
    fun regular vincula ejerce privilegios => regular || !(vincula || ejerce || privilegios)
  /-- Art. 68.5. Deberes de reconocimiento legal y facilitación del voto exterior. -/
  votoExterior : (reconocimientoLegal facilitacionEstatal : Bool) → Bool := (· && ·)
  /-- Arts. 72.2 y 74.1. Competencias no legislativas expresas del Título II. -/
  sesionConjunta : (tituloIINoLegislativo conjunta : Bool) → Bool :=
    fun tituloII conjunta => !tituloII || conjunta
  /-- Art. 78.2. Custodia de los poderes de la Cámara cuando no está reunida. -/
  custodiaPermanente : (reunida : Bool) → Bool := (!·)
  sufragio : (universal libre igual directo secreto : Bool) → Bool := CE78.Cortes.sufragio
  elector : (espanol plenoUsoDerechos : Bool) → Bool := CE78.Cortes.elector
  designacion : (hayAsamblea proporcional : Bool) → Option Organo := CE78.Cortes.designacion
  permitido71 : (enMandato : Bool) → Actuacion → Bool := CE78.Cortes.permitido71
  investigacion : (interesPublico vinculaTribunales afectaResoluciones requerimiento comparece : Bool) → Bool :=
    CE78.Cortes.investigacion
  peticion : (escrita manifestacionDirecta remitida exigeExplicacion explica : Bool) → Bool :=
    CE78.Cortes.peticion
  sustitucion : (disueltaOExpirada nuevasCortesConstituidas : Bool) → Organo :=
    CE78.Cortes.sustitucion
  oposicionDelegacion : (enVigor contraria seOpone : Bool) → Bool × Bool :=
    CE78.Cortes.oposicionDelegacion
  tramite : (i : Iniciativa) → (consejo motivos antecedentes enviadoAlCongreso consideradaSenado impidePorPrioridad : Bool) → Bool :=
    CE78.Cortes.tramite
  intervencionTratado : (organo : Organo) → (consultaTC : Bool) → Bool :=
    CE78.Cortes.intervencionTratado
  incorporado : (celebracionValida publicadoOficialmente : Bool) → Bool := CE78.Cortes.incorporado
  cambioTratado : (previstoEnTratado conformeDerechoInternacional : Bool) → Bool :=
    CE78.Cortes.cambioTratado
  composicionGobierno : (miembros : List Miembro) → Bool := CE78.Cortes.composicionGobierno
  actividadCompatible : (representacionNoParlamentaria funcionPublicaAjena profesional mercantil : Bool) → Bool :=
    CE78.Cortes.actividadCompatible
  candidatura : (renovacionOtroSupuesto consultaGrupos propuestaRey viaPresidenteCongreso programaExpuesto solicitaConfianza : Bool) → Bool :=
    CE78.Cortes.candidatura
  cambioMinistro : (m : Miembro) → (propuestaPresidente actoRey : Bool) → Bool :=
    CE78.Cortes.cambioMinistro
  enFunciones : (elecciones pierdeConfianza dimision fallecimiento nuevoPosesionado : Bool) → Bool :=
    CE78.Cortes.enFunciones
  accesoFuncionPublica : (merito capacidad : Bool) → Bool := CE78.Cortes.accesoFuncionPublica
  audiencia : (disposicionQueAfecta directa asociacionReconocida actoQueExigeAudiencia oidoInteresado : Bool) → Bool :=
    CE78.Cortes.audiencia
  accesoArchivos : (seguridadDefensa averiguacionDelitos intimidad : Bool) → Bool :=
    CE78.Cortes.accesoArchivos
  indemnizacion : (lesion consecuenciaServicio fuerzaMayor : Bool) → Bool :=
    CE78.Cortes.indemnizacion
  controlParlamentario : (organo : Organo) → (reclamaPresencia viaPresidente : Bool) → Bool :=
    CE78.Cortes.controlParlamentario
  intervencionGobierno : (destino : Organo) → (solicitaInforme deSuDepartamento : Bool) → Bool :=
    CE78.Cortes.intervencionGobierno
  debateControl : (minimoSemanal : Nat) → (interpelacion mocion : Bool) → Bool :=
    CE78.Cortes.debateControl
  continuidadEstado : (enSesiones convocadas interrupcion alteraResponsabilidad : Bool) → Bool :=
    CE78.Cortes.continuidadEstado

/-- Arts. 66 a 116. Datos modificables por enmienda. Los meses del año se
numeran de enero a diciembre. -/
structure Reglas where
  garantias : Garantias := {}
  atribucion : Funcion → Organo := titular
  incompatibilidad : Cargo → Bool := incompatible
  inviolabilidadCortes : Bool := true
  mandatoImperativo : Bool := false
  minDiputados : Nat := 300
  maxDiputados : Nat := 400
  diputadosPorCiudad : Nat := 1
  mandatoDiputadosAnios : Nat := 4
  minEleccionesDias : Nat := 30
  maxEleccionesDias : Nat := 60
  convocatoriaDias : Nat := 25
  porProvincia : Nat := 4
  porIslaMayor : Nat := 3
  porIslaMenor : Nat := 1
  mayores : List Isla := [.granCanaria, .mallorca, .tenerife]
  menores : List Isla := [.ibiza, .formentera, .menorca, .fuerteventura,
    .laGomera, .elHierro, .lanzarote, .laPalma]
  porCiudad : Nat := 2
  porComunidad : Nat := 1
  habitantesPorSenador : Nat := 1000000
  mandatoSenadoresAnios : Nat := 4
  mesesOrdinarios : List Nat := [9,10,11,12,2,3,4,5,6]
  minPermanente : Nat := 21
  votar : Mayoria → Votacion → Bool := acuerdo
  general : Mayoria := .presentes
  reglamento : Mayoria := .absoluta
  inicio : Decision → Camara := fun | .tratado => .congreso | _ => .senado
  desempate : Mayoria := .absoluta
  excluidasComision : List Materia := [.reforma, .internacional, .bases, .presupuestos]
  organicas : List Materia := reservaOrganica
  leyOrganica : Mayoria := .absoluta
  excluidasDecretoLey : List Materia :=
    [.institucionesBasicas, .tituloI, .regimenAutonomico, .electoralGeneral, .desarrolloFundamental]
  convalidacionDias : Nat := 30
  maxDelegados : Nat := 3
  firmasPopulares : Nat := 500000
  excluidasPopular : List Materia := [.tributaria, .internacional, .gracia]
  plazoSenadoMeses : Nat := 2
  plazoUrgenteDias : Nat := 20
  esperaVetoMeses : Nat := 2
  veto : Mayoria := .absoluta
  ratificacion : Mayoria := .absoluta
  ratificacionTardia : Mayoria := .simple
  sancionDias : Nat := 15
  reserva : Regulacion → Rango := fun
    | .referendum | .cesionInternacional | .cuerposSeguridad | .consejoEstado
    | .estadosExtraordinarios | .iniciativaPopular | .eleccionSenado => .organica
    | _ => .ley
  autorizacionPrevia : List Tratado := [.politico, .militar, .integridadTerritorial,
    .derechosDeberesTituloI, .obligacionesFinancieras, .alteraLey, .requiereLegislacion]
  primera : Mayoria := .absoluta
  segunda : Mayoria := .simple
  segundaHoras : Nat := 48
  plazoInvestiduraMeses : Nat := 2
  divisorAcusacion : Nat := 4
  confianza : Mayoria := .simple
  censura : Mayoria := .absoluta
  divisorCensura : Nat := 10
  esperaCensuraDias : Nat := 5
  alternativasDias : Nat := 2
  intervaloDisolucionAnios : Nat := 1
  plazoAlarmaDias : Nat := 15
  plazoExcepcionDias : Nat := 30
  sitio : Mayoria := .absoluta

/-- Arts. 66 a 116. Texto consolidado. -/
def vigente : Reglas := {}

/-! ## Título III, capítulo primero -/

/-- Arts. 67.1–2 y 70.1. Compatibilidad del mandato y de las actas. -/
def mandatoValido (r : Reglas) (diputado senador asambleista imperativo : Bool)
    (cargos : List Cargo) : Bool :=
  !(diputado && (senador || asambleista)) &&
  (!(diputado || senador) || ((!imperativo || r.mandatoImperativo) &&
    !cargos.any r.incompatibilidad))

/-- Art. 68.1. -/
def congresoValido (r : Reglas) (diputados : Nat) : Bool :=
  r.minDiputados ≤ diputados && diputados ≤ r.maxDiputados

/-- Art. 68.2–3. Una entrada por provincia. La ley concreta los criterios
proporcionales y el número de escaños del mínimo inicial.

INTERPRETACIÓN: representación mínima exige al menos un escaño por provincia.
No se fija la cuantía que debe asignar la ley electoral. -/
def repartoCongreso (r : Reglas) (provincias : List Nat) (ceuta melilla : Nat)
    (restoSegunPoblacion eleccionProporcional : Bool) : Bool :=
  ceuta == r.diputadosPorCiudad && melilla == r.diputadosPorCiudad &&
  provincias.all (· > 0) && congresoValido r (provincias.sum + ceuta + melilla) &&
  restoSegunPoblacion && eleccionProporcional

/-- Arts. 68.4 y 69.6. -/
def mandatoTerminado (r : Reglas) (c : Camara) (anios : Nat) (disuelta : Bool) : Bool :=
  disuelta || anios ≥ (if c == .congreso then r.mandatoDiputadosAnios else r.mandatoSenadoresAnios)

/-- Art. 68.6. Días desde la terminación y desde la elección respectivamente.

INTERPRETACIÓN: se incluyen los dos extremos de la ventana electoral, en vez
de descartar las fechas exactas de treinta y sesenta días. -/
def calendarioCongreso (r : Reglas) (eleccion convocatoria : Nat) : Bool :=
  r.minEleccionesDias ≤ eleccion && eleccion ≤ r.maxEleccionesDias &&
  convocatoria ≤ r.convocatoriaDias

/-- Art. 69.3. Una isla omitida o duplicada entre las dos clases invalida el cálculo. -/
def senadoresIsla (r : Reglas) (i : Isla) : Option Nat :=
  match r.mayores.count i, r.menores.count i with
  | 1, 0 => some r.porIslaMayor
  | 0, 1 => some r.porIslaMenor
  | _, _ => none

/-- Art. 69.5. Un cociente por Comunidad.

INTERPRETACIÓN: se cuentan millones completos, sin redondear fracciones ni
agregar restos de territorios distintos. -/
def senadoresAutonomicos (r : Reglas) (habitantes : Nat) : Nat :=
  r.porComunidad + habitantes / r.habitantesPorSenador

/-- Art. 69.2–5. Se aportan las poblaciones autonómicas y el número de
provincias no insulares. Se suman Ceuta y Melilla.

INTERPRETACIÓN: las islas sustituyen a la provincia insular a efectos del
reparto, sin añadir una segunda representación provincial. -/
def senado (r : Reglas) (provinciasNoInsulares : Nat) (poblaciones : List Nat) : Nat :=
  provinciasNoInsulares * r.porProvincia + r.mayores.length * r.porIslaMayor +
  r.menores.length * r.porIslaMenor + 2 * r.porCiudad +
  (poblaciones.map (senadoresAutonomicos r)).sum

/-- Arts. 72.1 y 81.2. Votación final sobre la totalidad, en la Cámara
respectiva para el Reglamento y en el Congreso para la ley orgánica. -/
def votacionFinal (r : Reglas) (organica : Bool) (c : Camara)
    (totalidad : Bool) (v : Votacion) : Bool :=
  totalidad && (!organica || c == .congreso) &&
  r.votar (if organica then r.leyOrganica else r.reglamento) v

/-- Art. 72.2. Reglamento para las sesiones conjuntas. -/
def reglamentoConjunto (r : Reglas) (congreso senado : Votacion) : Bool :=
  r.votar r.reglamento congreso && r.votar r.reglamento senado

/-- Art. 73.1–2. Una sesión extraordinaria solo puede continuar mientras
queden asuntos del orden del día determinado. -/
def sesionPermitida (r : Reglas) (mes : Nat) (extraordinaria gobierno permanente : Bool)
    (peticiones : List Votacion) (ordenDeterminado agotado : Bool) : Bool :=
  if extraordinaria then
    (gobierno || permanente || peticiones.any (r.votar .absoluta)) &&
    ordenDeterminado && !agotado
  else r.mesesOrdinarios.contains mes

/-- Art. 74.2. Texto de la comisión mixta y posible votación decisiva. -/
structure Conciliacion where
  diputados : Nat
  senadores : Nat
  congreso : Votacion
  senado : Votacion
  desempate : Option Votacion
  deriving Repr

/-- Arts. 74.2 y 79.2. Se sigue la vía de conciliación solo ante desacuerdo.
Las primeras votaciones versan sobre el mismo texto.

INTERPRETACIÓN: «mayoría» sin calificación se refiere al art. 79.2, en lugar
de exigir mayoría absoluta antes de la última votación. -/
def decisionAprobada (r : Reglas) (d : Decision) (inicio : Camara)
    (c s : Votacion) (mixta : Option Conciliacion) : Bool :=
  let aprueba := r.votar r.general
  r.inicio d == inicio && quorum c && quorum s &&
    if aprueba c == aprueba s then aprueba c
    else match mixta with
      | none => false
      | some m =>
        m.diputados > 0 && m.diputados == m.senadores &&
        quorum m.congreso && quorum m.senado &&
        ((aprueba m.congreso && aprueba m.senado) || m.desempate.any (r.votar r.desempate))

/-- Arts. 75.1–3 y 81.1. La avocación devuelve al Pleno un asunto delegado. -/
def enComisionPermanente (r : Reglas) (materias : List Materia)
    (delegado recabadoPorPleno : Bool) : Bool :=
  delegado && !recabadoPorPleno &&
  !materias.any (fun m => r.organicas.contains m || r.excluidasComision.contains m)

/-- Art. 78.1–4. Constitución y rendición de cuentas al reunirse la Cámara. -/
def permanenteValida (r : Reglas) (miembros : Nat) (proporcional reunida daCuenta : Bool) : Bool :=
  r.minPermanente ≤ miembros && proporcional && (!reunida || daCuenta)

/-- Art. 80. En defecto de acuerdo válido, la sesión plenaria es pública. -/
def plenoPublico (r : Reglas) (cierreReglamentario : Bool) (cierre : Option Votacion) : Bool :=
  !(cierreReglamentario || cierre.any (r.votar .absoluta))

/-! ## Legislación y tratados -/

/-- Arts. 82.2, 82.4–5 y 83. Límites de cada modalidad de delegación. -/
inductive Delegacion where
  | articular (leyBases objetoAlcance principiosCriterios autoModificacion retroactividad : Bool)
  | refundir (leyOrdinaria ambitoDefinido : Bool) (autorizaArmonizar : Option Bool)
  deriving Repr

/-- Arts. 82.1–6, 83 y 85. La publicación agota la habilitación. El control
adicional es facultativo y no puede excluir a los tribunales. -/
def puedeDictarDecretoLegislativo (r : Reglas) (materias : List Materia)
    (expresa concreta subdelegada publicada controlJudicial : Bool)
    (plazo : Option Nat) (tiempo : Nat) (d : Delegacion) : Bool :=
  !materias.any r.organicas.contains && expresa && concreta && !subdelegada &&
  !publicada && controlJudicial && plazo.any (fun limite => 0 < limite && tiempo ≤ limite) &&
  match d with
  | .articular bases objeto principios modifica retro =>
    bases && objeto && principios && !modifica && !retro
  | .refundir ordinaria ambito armoniza => ordinaria && ambito && armoniza.isSome

/-- Art. 86.1. -/
def cabeDecretoLey (r : Reglas) (materias : List Materia) (extraordinaria urgente : Bool) : Bool :=
  extraordinaria && urgente && !materias.any r.excluidasDecretoLey.contains

/-- Art. 86.2–3. La tramitación urgente puede coexistir con el pronunciamiento
expreso. La ausencia de pronunciamiento no equivale a derogación expresa. -/
inductive Pronunciamiento where
  | convalidar | derogar
  deriving Repr, DecidableEq

/-- Art. 86.2. Debate y votación de totalidad, previa convocatoria si procede. -/
def controlDecretoLey (r : Reglas) (dias : Nat)
    (sometidoInmediatamente reunidoOConvocado debateTotalidad : Bool)
    (resultado : Option Pronunciamiento) : Bool :=
  sometidoInmediatamente && reunidoOConvocado && debateTotalidad &&
  dias ≤ r.convalidacionDias && resultado.isSome

/-- Art. 86.3. -/
def proyectoUrgente (r : Reglas) (dias : Nat) : Bool := dias ≤ r.convalidacionDias

/-- Arts. 87.1–2 y 166. Quedan fuera las firmas del apartado 3.

INTERPRETACIÓN: se comprueba el máximo expreso de delegados sin inventar
un mínimo numérico adicional. -/
def iniciativaInstitucional (r : Reglas) : Iniciativa → Bool
  | .popular _ => false
  | .asambleaRemite n => n ≤ r.maxDelegados
  | _ => true

/-- Art. 87.1–3. Se cuentan únicamente las firmas acreditadas. -/
def iniciativaLegislativa (r : Reglas) (materias : List Materia) : Iniciativa → Bool
  | .popular firmas => firmas ≥ r.firmasPopulares &&
      !materias.any (fun m => r.organicas.contains m || r.excluidasPopular.contains m)
  | otra => iniciativaInstitucional r otra

/-- Art. 90.2–3. Se aportan días naturales y meses de calendario cumplidos.
Se distingue el vencimiento exacto de un plazo en meses. -/
structure TiempoSenado where
  diasNaturales : Nat
  mesesCompletos : Nat
  enAniversarioMensual : Bool
  deriving Repr

/-- Art. 90.2–3. Urgencia declarada por el Gobierno o por el Congreso.

INTERPRETACIÓN: se incluye el último día del plazo y se excluye el siguiente.
El plazo urgente solo acorta la intervención del Senado, no la espera tras el veto. -/
def enPlazoSenado (r : Reglas) (urgenciaGobierno urgenciaCongreso : Bool)
    (t : TiempoSenado) : Bool :=
  if urgenciaGobierno || urgenciaCongreso then t.diasNaturales ≤ r.plazoUrgenteDias
  else t.mesesCompletos < r.plazoSenadoMeses ||
    (t.mesesCompletos == r.plazoSenadoMeses && t.enAniversarioMensual)

/-- Art. 90.2. Dos vías para levantar el veto. -/
def levantaVeto (r : Reglas) (mesesDesdeVeto : Nat) (v : Votacion) : Bool :=
  r.votar r.ratificacion v ||
  (mesesDesdeVeto ≥ r.esperaVetoMeses && r.votar r.ratificacionTardia v)

/-- Art. 90.2. Cada enmienda con voto afirmativo simple se incorpora. -/
inductive RespuestaSenado where
  | conforme | sinRespuesta
  | veto (motivado : Bool) (votacion : Votacion) (mesesDesdeVeto : Nat) (ratifica : Votacion)
  | enmiendas (motivado : Bool) (votacionesCongreso : List Votacion)
  deriving Repr

/-- Art. 90.1–3. Si la tramitación es válida se devuelve la lista de
aceptaciones y rechazos para la sanción, vacía si no hubo enmiendas.

INTERPRETACIÓN: agotado el plazo sin respuesta queda expedita la sanción,
en vez de atribuir al silencio efecto de veto indefinido. -/
def paraSancion (r : Reglas) (aprobadoCongreso remisionInmediata enPlazo : Bool)
    (respuesta : RespuestaSenado) : Option (List Bool) := do
  guard (aprobadoCongreso && remisionInmediata)
  match respuesta with
  | .conforme => return []
  | .sinRespuesta => guard (!enPlazo); return []
  | .veto motivado v meses ratifica =>
    guard (enPlazo && motivado && r.votar r.veto v && levantaVeto r meses ratifica)
    return []
  | .enmiendas motivado votos =>
    guard (enPlazo && motivado && !votos.isEmpty && votos.all quorum)
    return votos.map (r.votar .simple)

/-- Art. 91. -/
def sancion (r : Reglas) (dias : Nat) (promulgada ordenPublicacionInmediata : Bool) : Bool :=
  dias ≤ r.sancionDias && promulgada && ordenPublicacionInmediata

/-- Art. 92.1–2. Referéndum consultivo de todos los ciudadanos. -/
def consulta (r : Reglas) (especialTrascendencia propuestaPresidente convocatoriaRey
    todosCiudadanos : Bool) (autorizacionPrevia : Votacion) : Bool :=
  especialTrascendencia && propuestaPresidente && convocatoriaRey && todosCiudadanos &&
  r.votar r.general autorizacionPrevia

/-- Arts. 94.1–2 y 96.2. La misma clasificación vale para la denuncia. -/
inductive ViaTratado where
  | autorizacionCortes | informacionInmediataAmbas
  deriving Repr, DecidableEq

/-- Arts. 94 y 96.2. -/
def viaTratado (r : Reglas) (materias : List Tratado) : ViaTratado :=
  if materias.any r.autorizacionPrevia.contains then .autorizacionCortes
  else .informacionInmediataAmbas

/-- Arts. 93, 94 y 95.1. La cesión y la contradicción añaden exigencias
independientes antes del consentimiento.

INTERPRETACIÓN: se verifican acumulativamente los requisitos aplicables,
sin presumir que la cesión dispense de la autorización del art. 94.1. -/
def celebrarTratado (r : Reglas) (materias : List Tratado)
    (cesion leyOrganica contradiccion revisionPrevia autorizacion : Bool) : Bool :=
  (!cesion || leyOrganica) && (!contradiccion || revisionPrevia) &&
  (viaTratado r materias != .autorizacionCortes || autorizacion)

/-! ## Gobierno y Administración -/

/-- Art. 99.3–5. Una propuesta, con posible segunda votación del mismo candidato. -/
structure Propuesta where
  primera : Votacion
  segunda : Option (Nat × Votacion)
  deriving Repr

/-- Art. 99.3–5. La disolución implica elecciones y refrendo del Presidente
del Congreso. La invalidez de un acto se distingue del rechazo de una propuesta. -/
inductive Investidura where
  | invalida | nombramientoReal | repetirVotacion | nuevaPropuesta | disolucionYElecciones
  deriving Repr, DecidableEq

/-- Art. 99.3–5. El reloj común arranca con la primera votación de investidura,
sin reiniciarse al cambiar de candidato. El indicador de confianza resume
las votaciones ya celebradas al vencimiento. -/
def resolverInvestidura (r : Reglas) (meses : Nat) (confianzaObtenida : Bool) : Investidura :=
  if confianzaObtenida then .nombramientoReal
  else if meses ≥ r.plazoInvestiduraMeses then .disolucionYElecciones
  else .nuevaPropuesta

/-- Art. 99.3–5. Evalúa una propuesta antes de la expiración del plazo común.

INTERPRETACIÓN: las cuarenta y ocho horas son una separación exacta, en lugar
de un mínimo que permita aplazar indefinidamente la segunda votación. -/
def investidura (r : Reglas) (mesesDesdePrimera : Nat) (p : Propuesta) : Investidura :=
  if mesesDesdePrimera ≥ r.plazoInvestiduraMeses then .disolucionYElecciones
  else if !quorum p.primera then .invalida
  else if r.votar r.primera p.primera then .nombramientoReal
  else match p.segunda with
    | none => .repetirVotacion
    | some (horas, v) =>
      if horas != r.segundaHoras || !quorum v then .invalida
      else resolverInvestidura r mesesDesdePrimera (r.votar r.segunda v)

/-- Arts. 99.5, 115.3 y 116.5. Al vencer el plazo no se requiere otra propuesta.
La posibilidad de ejecutar la disolución se comprueba por separado. -/
theorem finInvestidura (r : Reglas) (meses : Nat) (vencido : meses ≥ r.plazoInvestiduraMeses)
    (confianzaObtenida : Bool) :
    resolverInvestidura r meses confianzaObtenida =
      if confianzaObtenida then .nombramientoReal else .disolucionYElecciones := by
  simp [resolverInvestidura, vencido]

/-- Art. 99.3–5. Historial de propuestas ya votadas, con la fecha de la
última votación de cada una medida desde la primera del proceso. Las
propuestas posteriores al instante de consulta no influyen en el resultado.
Un acto inválido o una propuesta incompleta no acreditan la confianza.

INTERPRETACIÓN: al cumplirse el plazo se computan las votaciones
anteriores, sin admitir una propuesta nueva en ese instante. -/
def procesoInvestidura (r : Reglas) (meses : Nat) (historial : List (Nat × Propuesta)) :
    Investidura :=
  resolverInvestidura r meses (historial.any fun (fecha, p) =>
    fecha ≤ meses && investidura r fecha p == .nombramientoReal)

/-- Art. 99.5. No queda una candidatura pendiente al agotarse el plazo,
sea cual sea el número de votaciones anteriores. -/
theorem sinBloqueo (r : Reglas) (meses : Nat) (historial : List (Nat × Propuesta))
    (vencido : meses ≥ r.plazoInvestiduraMeses) :
    procesoInvestidura r meses historial = .nombramientoReal ∨
    procesoInvestidura r meses historial = .disolucionYElecciones := by
  unfold procesoInvestidura
  rw [finInvestidura r meses vencido]
  split <;> simp

/-- Arts. 102.2 y 113.2. Fracciones de una Cámara, incluida la igualdad. -/
def iniciativaSuficiente (divisor miembros firmantes : Nat) : Bool :=
  miembros > 0 && firmantes ≤ miembros && divisor * firmantes ≥ miembros

/-- Art. 102.1–3. La gracia queda excluida para todos los supuestos del artículo. -/
def causaGobierno (r : Reglas) (tribunal : Organo)
    (traicionOSeguridadEnFunciones gracia : Bool) (firmantes : Nat) (c : Votacion) : Bool :=
  tribunal == r.atribucion .juzgarGobierno && !gracia &&
  (!traicionOSeguridadEnFunciones ||
    (iniciativaSuficiente r.divisorAcusacion c.miembros firmantes && r.votar .absoluta c))

/-! ## Relaciones entre el Gobierno y las Cortes Generales -/

/-- Arts. 112 a 114. Efectos de una votación y de los actos inválidos. -/
inductive ResultadoControl where
  | invalido | continuidad | dimisionEInvestidura99 | dimisionYNombramiento (candidato : Nat)
  deriving Repr, DecidableEq

/-- Arts. 112 y 114.1. Cuestión planteada por el Presidente ante el Congreso. -/
def cuestionConfianza (r : Reglas) (deliberacion programaOPoliticaGeneral : Bool)
    (c : Votacion) : ResultadoControl :=
  if !(deliberacion && programaOPoliticaGeneral && quorum c) then .invalido
  else if r.votar r.confianza c then .continuidad else .dimisionEInvestidura99

/-- Art. 113.2–4. Los identificadores distinguen firmantes y candidatos.
Los vetados provienen de mociones rechazadas en el mismo período. -/
structure Mocion where
  firmantes : List Nat
  candidato : Option Nat
  diasDesdePresentacion : Nat
  deriving Repr

/-- Art. 113.3. -/
def cabeAlternativa (r : Reglas) (dias : Nat) : Bool := dias ≤ r.alternativasDias

/-- Arts. 113.1–4 y 114.2. La candidatura investida es la de la moción aprobada.
Se devuelven también las exclusiones para la siguiente iniciativa. -/
def censura (r : Reglas) (vetados : List Nat) (m : Mocion) (c : Votacion) :
    ResultadoControl × List Nat :=
  let firmas := m.firmantes.eraseDups
  let valida := iniciativaSuficiente r.divisorCensura c.miembros firmas.length &&
    !firmas.any vetados.contains && m.diasDesdePresentacion ≥ r.esperaCensuraDias && quorum c
  match m.candidato with
  | none => (.invalido, vetados)
  | some id =>
    if !valida then (.invalido, vetados)
    else if r.votar r.censura c then (.dimisionYNombramiento id, vetados)
    else (.continuidad, firmas ++ vetados)

/-- Arts. 99.5 y 115.1–3. Se distingue la disolución automática de ambas
Cámaras al vencer el plazo y la propuesta política del Presidente. -/
inductive Disolucion where
  | investiduraFallida
  | propuesta (incluyeCongreso deliberacionConsejo censuraEnTramite : Bool)
  deriving Repr

/-- Arts. 99.5, 115 y 116.5.

INTERPRETACIÓN: la excepción del art. 115.3 dispensa del intervalo anual,
pero el art. 116.5 no exceptúa la disolución del Congreso por investidura
fallida. La prohibición no se extiende a disolver solo el Senado. -/
def puedeDisolver (r : Reglas) (estado : Option Estado) (aniosDesdeAnterior : Option Nat)
    (decretoRey conFechaElectoral : Bool) (d : Disolucion) : Bool :=
  decretoRey && conFechaElectoral &&
  match d with
  | .investiduraFallida => estado.isNone
  | .propuesta incluye deliberacion tramite =>
    deliberacion && !tramite && (!incluye || estado.isNone) &&
    !(aniosDesdeAnterior.any (· < r.intervaloDisolucionAnios))

/-- Art. 116.2–4. Se comprueban por separado la declaración y, donde la
Constitución la prevé, la prórroga. -/
structure Declaracion where
  estado : Estado
  dias : Nat
  ambito : Bool
  decretoConsejo : Bool := false
  cuentaInmediataCongreso : Bool := false
  autorizacionCongreso : Bool := false
  efectosYDuracionExpresos : Bool := false
  propuestaGobierno : Bool := false
  condicionesCongreso : Bool := false
  votacionCongreso : Option Votacion := none
  deriving Repr

/-- Art. 116.2–4. No se atribuye al sitio un plazo máximo tomado de otro estado.

INTERPRETACIÓN: la duración en días es positiva para una declaración efectiva.
No se acepta una declaración de duración nula. -/
def declaracionValida (r : Reglas) (d : Declaracion) : Bool :=
  d.dias > 0 && d.ambito &&
  match d.estado with
  | .alarma => d.decretoConsejo && d.dias ≤ r.plazoAlarmaDias && d.cuentaInmediataCongreso
  | .excepcion => d.decretoConsejo && d.autorizacionCongreso &&
    d.efectosYDuracionExpresos && d.dias ≤ r.plazoExcepcionDias
  | .sitio => d.propuestaGobierno && d.condicionesCongreso &&
    d.votacionCongreso.any (r.votar r.sitio)

/-- Art. 116.2–3. Se comprueba la prórroga de una declaración inicial válida.

INTERPRETACIÓN: «otro plazo igual» autoriza una sola prórroga de excepción
de la duración inicial, en vez de permitir ampliaciones sucesivas.

INTERPRETACIÓN: para la alarma se exige autorización del Congreso sin trasladar
a la prórroga el máximo fijado para la declaración inicial. -/
def prorroga (r : Reglas) (inicial nueva : Declaracion) (anteriores : Nat) : Bool :=
  declaracionValida r inicial && inicial.estado == nueva.estado &&
  match inicial.estado with
  | .alarma => nueva.dias > 0 && nueva.autorizacionCongreso
  | .excepcion => anteriores == 0 && nueva.dias == inicial.dias && declaracionValida r nueva
  | .sitio => false

/-! ## Invariantes y consecuencias -/

/-- Art. 69.3. La clasificación cubre exactamente las once circunscripciones
insulares de la enumeración, con escaños positivos en cada una. -/
def islasRepresentadas (r : Reglas) : Bool :=
  let islas : List Isla := [.granCanaria, .mallorca, .tenerife, .ibiza,
    .formentera, .menorca, .fuerteventura, .laGomera, .elHierro, .lanzarote, .laPalma]
  islas.all fun i => (senadoresIsla r i).any (· > 0)

/-- Arts. 66 a 116. Condiciones estructurales comprobables sobre una enmienda. -/
def controles : List (String × String × (Reglas → Bool)) := [
  ("cortes_bicamerales", "Arts. 66.1, 69.1", fun r =>
    r.atribucion .representarPueblo == .cortes &&
    r.atribucion .representarTerritorio == .camara .senado),
  ("cortes_sustitucion", "Arts. 78.2–3, 86.2, 116.5", fun r =>
    r.garantias.sustitucion true false == .diputacion .congreso &&
    r.garantias.sustitucion true true == .camara .congreso),
  ("cortes_congreso_posible", "Arts. 68.1, 68.2, 78.1", fun r =>
    0 < r.diputadosPorCiudad && 2 * r.diputadosPorCiudad < r.minDiputados &&
    r.minPermanente > 0 && r.minPermanente ≤ r.minDiputados && r.minDiputados ≤ r.maxDiputados),
  ("cortes_elecciones_posibles", "Art. 68.6", fun r =>
    r.minEleccionesDias ≤ r.maxEleccionesDias && r.convocatoriaDias > 0),
  ("cortes_senado_territorial", "Art. 69.2–5", fun r =>
    r.porProvincia > 0 && r.porCiudad > 0 && r.porComunidad > 0 &&
    r.habitantesPorSenador > 0 && islasRepresentadas r),
  ("cortes_organica_absoluta", "Arts. 75.3, 81.1–2, 82.1, 87.3", fun r =>
    r.leyOrganica == .absoluta && reservaOrganica.all r.organicas.contains),
  ("cortes_iniciativa_popular", "Art. 87.3", fun r =>
    r.firmasPopulares > 0 &&
    [Materia.tributaria, .internacional, .gracia].all r.excluidasPopular.contains),
  ("cortes_fin_veto", "Art. 90.2–3", fun r =>
    r.plazoSenadoMeses > 0 && r.plazoUrgenteDias > 0 &&
    r.ratificacionTardia == .simple && r.esperaVetoMeses > 0),
  ("cortes_investidura", "Art. 99.3–5", fun r =>
    r.primera == .absoluta && r.segunda == .simple && r.segundaHoras > 0 &&
    r.plazoInvestiduraMeses > 0),
  ("cortes_censura_constructiva", "Arts. 113.1–3, 114.2", fun r =>
    r.divisorCensura > 0 && r.censura == .absoluta &&
    0 < r.alternativasDias && r.alternativasDias < r.esperaCensuraDias),
  ("cortes_estados_limitados", "Art. 116.2–4", fun r =>
    r.plazoAlarmaDias > 0 && r.plazoExcepcionDias > 0 && r.sitio == .absoluta)
]

set_option maxRecDepth 4096 in
theorem controles_vigentes : controles.all (fun t => t.2.2 vigente) = true := by decide

/-- Art. 79.1–2. Una mayoría absoluta válida también es mayoría de presentes. -/
theorem absolutaImplicaPresentes (v : Votacion) (h : acuerdo .absoluta v = true) :
    acuerdo .presentes v = true := by
  simp [acuerdo, quorum] at *
  grind

/-- Art. 90.2. El Senado no puede mantener el veto vencida la espera si el
Congreso reitera el texto por la mayoría exigida para la vía tardía. -/
theorem vetoSuperado (r : Reglas) (meses : Nat) (v : Votacion)
    (plazo : meses ≥ r.esperaVetoMeses) (apoyo : r.votar r.ratificacionTardia v = true) :
    levantaVeto r meses v = true := by
  simp [levantaVeto, plazo, apoyo]

/-- Art. 90.2. El silencio no produce bloqueo una vez agotado el plazo. -/
theorem finSilencio (r : Reglas) :
    paraSancion r true true false .sinRespuesta = some [] := by rfl

/-- Arts. 113.2 y 114.2. Ninguna moción sin candidato causa dimisión. -/
theorem sinCandidato (r : Reglas) (vetados firmas : List Nat) (dias : Nat) (v : Votacion) :
    censura r vetados ⟨firmas, none, dias⟩ v = (.invalido, vetados) := by rfl

/-- Arts. 115.2 y 116.5. La moción en trámite impide la propuesta aun
cuando se haya agotado el intervalo entre disoluciones. -/
theorem censuraBloquea (r : Reglas) (estado : Option Estado) (anios : Option Nat)
    (decreto fecha incluye deliberacion : Bool) :
    puedeDisolver r estado anios decreto fecha (.propuesta incluye deliberacion true) = false := by
  simp [puedeDisolver]

/-- Art. 116.2. El plazo inicial de alarma no puede exceder el máximo. -/
theorem alarmaLimitada (r : Reglas) (d : Declaracion) (h : d.estado = .alarma)
    (valida : declaracionValida r d = true) : d.dias ≤ r.plazoAlarmaDias := by
  simp [declaracionValida, h] at valida
  exact valida.2.1.2

example : senadoresIsla vigente .ibiza = some 1 ∧
    senadoresIsla vigente .formentera = some 1 := by decide
example : senadoresAutonomicos vigente 999999 = 1 ∧
    senadoresAutonomicos vigente 1000000 = 2 := by decide
example : iniciativaLegislativa vigente [] (.popular 500000) = true ∧
    iniciativaLegislativa vigente [] (.popular 499999) = false ∧
    iniciativaLegislativa vigente [.tributaria] (.popular 500000) = false := by decide
example : investidura vigente 0 ⟨⟨350, 350, 175, 160, true, true⟩, some (48, ⟨350, 350, 175, 160, true, true⟩)⟩ =
    .nombramientoReal := by decide
example : levantaVeto vigente 1 ⟨350, 350, 175, 160, true, true⟩ = false ∧
    levantaVeto vigente 2 ⟨350, 350, 175, 160, true, true⟩ = true := by decide
example : procesoInvestidura vigente 2
    [(0, ⟨⟨350, 350, 175, 175, true, true⟩, some (48, ⟨350, 350, 175, 175, true, true⟩)⟩)] =
    .disolucionYElecciones := by decide
example : censura vigente [] ⟨List.range 35, some 7, 5⟩ ⟨350, 350, 176, 174, true, true⟩ =
    (.dimisionYNombramiento 7, []) := by decide
example : declaracionValida vigente
    { estado := .alarma, dias := 16, ambito := true, decretoConsejo := true,
      cuentaInmediataCongreso := true } = false := by decide

end CE78.Cortes
