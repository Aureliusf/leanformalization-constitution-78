import CE78.Cobertura

/-!
# Título III, Capítulo primero. De las Cámaras (arts. 66–80)

Composición del Congreso y del Senado, mandato y calendario electoral,
estatuto de Diputados y Senadores, períodos de sesiones, sesión conjunta,
Pleno y Comisiones, Diputación Permanente, quórum, mayorías y publicidad.

Sigue la forma de `CE78/TituloX.lean`: `Reglas`, `vigente`, funciones sobre
`Reglas`, teoremas, `invariantes` y `cobertura`.
-/

namespace CE78.TituloIII.Camaras

/-! ## Tipos -/

/-- Art. 66.1: las dos Cámaras de las Cortes Generales. -/
inductive Camara where
  | congreso
  | senado
  deriving DecidableEq, Repr

/-- El órgano de `Base` que corresponde a cada Cámara. -/
def Camara.organo : Camara → Organo
  | .congreso => .congreso
  | .senado => .senado

/-- Art. 66.2: funciones de las Cortes Generales. -/
inductive FuncionCortes where
  | potestadLegislativa
  | aprobarPresupuestos
  | controlGobierno
  /-- "Las demás competencias que les atribuya la Constitución". -/
  | demasCompetenciasConstitucionales
  deriving DecidableEq, Repr

/-- Art. 67.1: actas representativas cuya acumulación regula el texto. -/
inductive Acta where
  | diputado
  | senador
  | asambleaAutonomica
  deriving DecidableEq, Repr

/-- Arts. 68.1 y 69.2: caracteres del sufragio. -/
inductive CaracterSufragio where
  | universal | libre | igual | directo | secreto
  deriving DecidableEq, Repr

/-- Arts. 68.2 y 69.4: las poblaciones que el texto nombra con representación
propia. -/
inductive Poblacion where
  | ceuta
  | melilla
  deriving DecidableEq, Repr

/-- Art. 68.2: unidad que sirve de circunscripción electoral. -/
inductive UnidadElectoral where
  | provincia
  | comunidadAutonoma
  | nacional
  deriving DecidableEq, Repr

/-- Art. 68.3: criterio de asignación de escaños dentro de la circunscripción. -/
inductive CriterioElectoral where
  | proporcional
  | mayoritario
  deriving DecidableEq, Repr

/-- Art. 68.5: requisitos para ser elector y elegible. -/
inductive RequisitoSufragio where
  | espanol
  | plenoUsoDerechosPoliticos
  deriving DecidableEq, Repr

/-- Art. 69.3: islas con Cabildo o Consejo Insular que el texto nombra. -/
inductive Isla where
  | granCanaria | mallorca | tenerife
  | ibiza | formentera | menorca | fuerteventura | laGomera | elHierro
  | lanzarote | laPalma
  deriving DecidableEq, Repr

/-- Art. 69.5: quién designa a los Senadores autonómicos. -/
inductive Designante where
  | asambleaLegislativa
  | organoColegiadoSuperior
  deriving DecidableEq, Repr

/-- Art. 70.1: cargos y condiciones que el texto considera al fijar las
causas de inelegibilidad e incompatibilidad. -/
inductive Cargo where
  /-- Art. 70.1.a. -/
  | componenteTribunalConstitucional
  /-- Art. 70.1.b: alto cargo de la Administración del Estado que determine la
  ley. -/
  | altoCargoAdministracionEstado
  /-- Art. 70.1.b: la excepción. -/
  | miembroGobierno
  /-- Art. 70.1.c. -/
  | defensorDelPueblo
  /-- Art. 70.1.d. -/
  | magistradoJuezFiscalEnActivo
  /-- Art. 70.1.e. -/
  | militarOPoliciaEnActivo
  /-- Art. 70.1.f. -/
  | miembroJuntaElectoral
  deriving DecidableEq, Repr

/-- Art. 71.3: Sala de un Tribunal. El texto solo nombra la de lo Penal. -/
inductive Sala where
  | penal
  /-- Cualquier otra Sala o formación del Tribunal, que el texto no nombra. -/
  | otra
  deriving DecidableEq, Repr

/-- Clase de norma a la que el texto remite el desarrollo de un apartado. -/
inductive Remision where
  /-- "La ley", sin más precisión. -/
  | ley
  | leyOrganica
  | leyElectoral
  | estatutosAutonomia
  | reglamentoCamara
  deriving DecidableEq, Repr

/-- Art. 72.3: poderes de los Presidentes en el interior de las sedes. -/
inductive PoderInterno where
  | administrativos
  | policia
  deriving DecidableEq, Repr

/-- Art. 72.1: ámbitos de autonomía de las Cámaras. -/
inductive AutonomiaCamara where
  | reglamentoPropio
  | presupuestoPropio
  /-- "De común acuerdo": exige a las dos Cámaras. -/
  | estatutoPersonalCortes
  deriving DecidableEq, Repr

/-- Art. 73.1: un período ordinario de sesiones, del mes `inicio` al mes
`fin`, ambos incluidos (1 es enero). -/
structure Periodo where
  inicio : Nat
  fin : Nat
  deriving DecidableEq, Repr

/-- Art. 75.1: formas de funcionamiento de las Cámaras. -/
inductive FormaFuncionamiento where
  | pleno
  | comisiones
  deriving DecidableEq, Repr

/-- Art. 75.3: materias de un proyecto o proposición de ley a efectos de la
delegación en Comisión. -/
inductive Materia where
  | reformaConstitucional
  | cuestionesInternacionales
  | leyOrganica
  | leyDeBases
  | presupuestosGenerales
  /-- Cualquier otra materia. -/
  | ordinaria
  deriving DecidableEq, Repr

/-- Arts. 74.2, 75.2 y 76.1: clases de Comisión que el texto nombra. -/
inductive ClaseComision where
  /-- Art. 75.2: "Comisiones Legislativas Permanentes". -/
  | legislativaPermanente
  /-- Art. 76.1. -/
  | investigacion
  /-- Art. 74.2. -/
  | mixta
  /-- Cualquier otra Comisión que cree el Reglamento. -/
  | otra
  deriving DecidableEq, Repr

/-- Art. 76.1: quién puede nombrar una Comisión de investigación. -/
inductive TitularInvestigacion where
  | congreso
  | senado
  | ambasConjuntamente
  deriving DecidableEq, Repr

/-- Art. 78.2: funciones de la Diputación Permanente. -/
inductive FuncionDiputacion where
  /-- "La prevista en el artículo 73": pedir sesión extraordinaria. -/
  | pedirSesionExtraordinaria
  /-- Facultades de las Cámaras del art. 86 (decretos-leyes). -/
  | facultadesArt86
  /-- Facultades de las Cámaras del art. 116 (estados excepcionales). -/
  | facultadesArt116
  /-- Velar por los poderes de las Cámaras. -/
  | velarPoderes
  deriving DecidableEq, Repr

/-- Art. 78.2 y 78.3: situación de una Cámara. -/
inductive SituacionCamara where
  | reunida
  | noReunida
  | disuelta
  | mandatoExpirado
  deriving DecidableEq, Repr

/-- Art. 80: base en que se apoya el acuerdo en contrario de la publicidad. -/
inductive BaseAcuerdoEnContrario where
  /-- "Adoptado por mayoría absoluta". -/
  | mayoriaPropia
  /-- "Con arreglo al Reglamento". -/
  | reglamento
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Capítulo primero del Título III como datos. Una enmienda
las cambia sustituyendo campos. -/
structure Reglas where
  /-- Art. 66.1: Cámaras que forman las Cortes Generales. -/
  camaras : List Camara
  /-- Art. 66.2: funciones de las Cortes Generales. -/
  funcionesCortes : List FuncionCortes
  /-- Art. 66.3: las Cortes Generales son inviolables. -/
  cortesInviolables : Bool
  /-- Art. 67.1: pares de actas que nadie puede acumular. -/
  actasIncompatibles : List (Acta × Acta)
  /-- Art. 67.2: los miembros de las Cortes no están ligados por mandato
  imperativo. -/
  mandatoImperativoProhibido : Bool
  /-- Art. 67.3: sin convocatoria reglamentaria la reunión no vincula a las
  Cámaras ni ejerce sus funciones ni ostenta sus privilegios. -/
  exigeConvocatoriaReglamentaria : Bool
  /-- Art. 68.1: mínimo de Diputados. -/
  minDiputados : Nat
  /-- Art. 68.1: máximo de Diputados. -/
  maxDiputados : Nat
  /-- Art. 68.1: caracteres del sufragio al Congreso. -/
  sufragioCongreso : List CaracterSufragio
  /-- Art. 68.2: la circunscripción electoral del Congreso. -/
  circunscripcionCongreso : UnidadElectoral
  /-- Art. 68.2: poblaciones con representación propia en el Congreso. -/
  poblacionesCongreso : List Poblacion
  /-- Art. 68.2: Diputados de cada una de esas poblaciones. -/
  diputadosPorPoblacion : Nat
  /-- Art. 68.2: la ley asigna una representación mínima inicial a cada
  circunscripción. -/
  exigeMinimoInicial : Bool
  /-- Art. 68.2: los demás Diputados se distribuyen en proporción a la
  población. -/
  restoProporcionalPoblacion : Bool
  /-- Arts. 68.2, 69.5 y 78.1: desviación máxima, en puestos, entre lo que
  recibe cada parte y su cuota exacta, para que un reparto cuente como hecho
  "en proporción". -/
  toleranciaProporcion : Nat
  /-- Art. 68.3: criterio de la elección en cada circunscripción. -/
  criterioCongreso : CriterioElectoral
  /-- Art. 68.4: duración del mandato del Congreso. -/
  mandatoCongreso : Plazo
  /-- Art. 68.4: la disolución de la Cámara termina el mandato. -/
  disolucionTerminaMandatoCongreso : Bool
  /-- Art. 68.5: requisitos para ser elector y elegible. -/
  requisitosSufragio : List RequisitoSufragio
  /-- Art. 68.5: la ley reconoce y el Estado facilita el sufragio de los
  españoles que se encuentren fuera de España. -/
  sufragioExterior : Bool
  /-- Art. 68.6: las elecciones no pueden ser antes de este plazo desde la
  terminación del mandato. -/
  eleccionesDesde : Plazo
  /-- Art. 68.6: ni después de este. -/
  eleccionesHasta : Plazo
  /-- Art. 68.6: plazo para convocar el Congreso electo desde las elecciones. -/
  convocatoriaCongresoElecto : Plazo
  /-- Art. 69.1: el Senado es la Cámara de representación territorial. -/
  senadoTerritorial : Bool
  /-- Art. 69.2: Senadores que elige cada provincia. -/
  senadoresPorProvincia : Nat
  /-- Art. 69.2: caracteres del sufragio al Senado. -/
  sufragioSenado : List CaracterSufragio
  /-- Art. 69.3: islas mayores. -/
  islasMayores : List Isla
  /-- Art. 69.3: Senadores de cada isla mayor. -/
  senadoresIslaMayor : Nat
  /-- Art. 69.3: las demás islas que son circunscripción. -/
  islasMenores : List Isla
  /-- Art. 69.3: Senadores de cada una de las demás islas. -/
  senadoresIslaMenor : Nat
  /-- Art. 69.4: poblaciones que eligen Senadores propios. -/
  poblacionesSenado : List Poblacion
  /-- Art. 69.4: Senadores de cada una de esas poblaciones. -/
  senadoresPorPoblacion : Nat
  /-- Art. 69.5: Senadores que toda Comunidad Autónoma designa. -/
  senadoresFijosCA : Nat
  /-- Art. 69.5: habitantes que dan a la Comunidad otro Senador más. -/
  habitantesPorSenadorAdicional : Nat
  /-- Art. 69.5: orden de los órganos que designan: el primero, y los
  siguientes "en su defecto". -/
  designantes : List Designante
  /-- Art. 69.5: los Estatutos aseguran la adecuada representación
  proporcional en la designación. -/
  designacionProporcional : Bool
  /-- Art. 69.6: duración del mandato del Senado. -/
  mandatoSenado : Plazo
  /-- Art. 69.6: la disolución de la Cámara termina el mandato. -/
  disolucionTerminaMandatoSenado : Bool
  /-- Art. 70.1: causas de inelegibilidad e incompatibilidad que la ley
  electoral comprende "en todo caso". -/
  inelegibles : List Cargo
  /-- Art. 70.1.b: pares (causa, cargo que la exceptúa). -/
  excepcionesInelegibilidad : List (Cargo × Cargo)
  /-- Art. 70.2: quién controla la validez de actas y credenciales. -/
  controlActas : Organo
  /-- Art. 71.1: inviolabilidad por las opiniones manifestadas en el ejercicio
  de sus funciones. -/
  inviolabilidad : Bool
  /-- Art. 71.2: durante el mandato solo cabe detención en flagrante delito. -/
  detencionSoloFlagrante : Bool
  /-- Art. 71.2: inculpar o procesar exige la previa autorización de la Cámara
  respectiva. -/
  exigeSuplicatorio : Bool
  /-- Art. 71.3: Tribunal competente en las causas contra Diputados y
  Senadores. -/
  fuero : Organo
  /-- Art. 71.3: Sala de ese Tribunal a la que el texto atribuye la
  competencia; `none` si la atribuye al Tribunal sin precisar Sala. -/
  salaFuero : Option Sala
  /-- Art. 71.4: la asignación la fija la Cámara respectiva. -/
  asignacionFijadaPorCamara : Bool
  /-- Art. 72.1: ámbitos de autonomía de las Cámaras. -/
  autonomias : List AutonomiaCamara
  /-- Art. 72.1: ámbitos que las Cámaras regulan de común acuerdo. -/
  deComunAcuerdo : List AutonomiaCamara
  /-- Art. 72.1: mayoría de la votación final sobre la totalidad de los
  Reglamentos y de su reforma. -/
  mayoriaReglamento : Mayoria
  /-- Art. 72.2: cada Cámara elige a su Presidente y a su Mesa. -/
  camaraEligePresidenteYMesa : Bool
  /-- Art. 72.2: Cámara cuyo Presidente preside las sesiones conjuntas. -/
  presideSesionConjunta : Camara
  /-- Art. 72.2: mayoría de cada Cámara para el Reglamento de las Cortes
  Generales. -/
  mayoriaReglamentoCortes : Mayoria
  /-- Art. 72.3: poderes que los Presidentes ejercen en nombre de las Cámaras
  en el interior de sus sedes. -/
  poderesPresidentes : List PoderInterno
  /-- Art. 73.1: períodos ordinarios de sesiones. -/
  periodos : List Periodo
  /-- Art. 73.2: órganos que pueden pedir una sesión extraordinaria. -/
  peticionariosExtraordinaria : List Organo
  /-- Art. 73.2: mayoría de los miembros de cualquiera de las Cámaras que
  puede pedirla. -/
  mayoriaPeticionExtraordinaria : Mayoria
  /-- Art. 73.2: la sesión extraordinaria se convoca sobre un orden del día
  determinado y se clausura al agotarlo. -/
  extraordinariaConOrdenDelDia : Bool
  /-- Art. 74.1: Título cuyas competencias no legislativas atribuidas
  expresamente a las Cortes se ejercen en sesión conjunta. -/
  tituloSesionConjunta : Nat
  /-- Art. 74.2: decisiones de las Cortes sujetas a su procedimiento, con la
  Cámara que lo inicia. -/
  decisiones74 : List (Ref × Camara)
  /-- Art. 74.2: mayoría de cada una de las Cámaras. -/
  mayoriaDecision74 : Mayoria
  /-- Art. 74.2: la Comisión Mixta tiene igual número de Diputados y
  Senadores. -/
  comisionMixtaParitaria : Bool
  /-- Art. 74.2: mayoría con la que decide el Congreso si el texto de la
  Comisión no se aprueba. -/
  mayoriaCongresoFinal74 : Mayoria
  /-- Art. 75.1: formas de funcionamiento. -/
  formasFuncionamiento : List FormaFuncionamiento
  /-- Art. 75.2: cabe delegar en las Comisiones Legislativas Permanentes la
  aprobación de proyectos o proposiciones de ley. -/
  delegacionEnComision : Bool
  /-- Art. 75.2: clases de Comisión en las que cabe delegar. -/
  comisionesDelegables : List ClaseComision
  /-- Art. 75.2: el Pleno puede recabar en cualquier momento el debate y la
  votación. -/
  plenoPuedeAvocar : Bool
  /-- Art. 75.3: materias exceptuadas de la delegación. -/
  indelegables : List Materia
  /-- Art. 76.1: quién puede nombrar Comisiones de investigación. -/
  titularesInvestigacion : List TitularInvestigacion
  /-- Art. 76.1: las conclusiones vinculan a los Tribunales. -/
  conclusionesVinculanTribunales : Bool
  /-- Art. 76.1: las conclusiones afectan a las resoluciones judiciales. -/
  conclusionesAfectanResolucionesJudiciales : Bool
  /-- Art. 76.1: órgano al que puede comunicarse el resultado. -/
  destinatarioInvestigacion : Organo
  /-- Art. 76.2: es obligatorio comparecer a requerimiento de las Cámaras. -/
  comparecenciaObligatoria : Bool
  /-- Art. 77.1: las peticiones se presentan siempre por escrito. -/
  peticionesPorEscrito : Bool
  /-- Art. 77.1: se prohíbe la presentación directa por manifestaciones
  ciudadanas. -/
  prohibidaPresentacionPorManifestacion : Bool
  /-- Art. 77.2: órgano al que las Cámaras pueden remitir las peticiones y que
  debe explicarse si lo exigen. -/
  destinatarioPeticiones : Organo
  /-- Art. 78.1: mínimo de miembros de la Diputación Permanente. -/
  minDiputacionPermanente : Nat
  /-- Art. 78.1: sus miembros representan a los grupos en proporción a su
  importancia numérica. -/
  diputacionProporcional : Bool
  /-- Art. 78.2: la preside el Presidente de la Cámara respectiva. -/
  diputacionPresididaPorPresidenteCamara : Bool
  /-- Art. 78.2: funciones de la Diputación Permanente y situaciones de la
  Cámara en que las ejerce. -/
  funcionesDiputacion : List (FuncionDiputacion × List SituacionCamara)
  /-- Art. 78.3: situaciones en que la Diputación sigue en funciones hasta la
  constitución de las nuevas Cortes. -/
  prorrogaDiputacion : List SituacionCamara
  /-- Art. 78.4: reunida la Cámara, la Diputación da cuenta. -/
  diputacionDaCuenta : Bool
  /-- Art. 79.1: los acuerdos exigen reunión reglamentaria. -/
  exigeReunionReglamentaria : Bool
  /-- Art. 79.1: quórum. Deben asistir más de `num/den` de los miembros. -/
  quorum : Nat × Nat
  /-- Art. 79.2: mayoría general para aprobar acuerdos. -/
  mayoriaGeneral : Mayoria
  /-- Art. 79.2: normas que pueden establecer mayorías especiales. -/
  fuentesMayoriaEspecial : List Norma
  /-- Art. 79.2: normas que solo pueden hacerlo para la elección de personas. -/
  fuentesSoloEleccionPersonas : List Norma
  /-- Art. 79.3: el voto es personal e indelegable. -/
  votoPersonalIndelegable : Bool
  /-- Art. 80: las sesiones plenarias son públicas. -/
  plenosPublicos : Bool
  /-- Art. 80: mayoría del acuerdo en contrario de cada Cámara. -/
  mayoriaSesionSecreta : Mayoria
  /-- Art. 80: el Reglamento también puede disponer la sesión no pública. -/
  secretaPorReglamento : Bool
  /-- Remisiones a otras normas que hacen los apartados del Capítulo. -/
  remisiones : List (Ref × Remision)
  deriving Repr

/-- El Capítulo primero del Título III en vigor.

INTERPRETACIÓN (art. 67.1): el texto prohíbe acumular las actas de Diputado y
Senador, y la de una Asamblea autonómica con la de Diputado. No prohíbe
acumular la de una Asamblea autonómica con la de Senador, y no se añade. Se
rechaza extender la prohibición por analogía.

INTERPRETACIÓN (arts. 69.2 y 69.3): los cuatro Senadores "en cada provincia"
no se suman a los de las islas: en las provincias insulares la circunscripción
es la isla y el apartado 3 desplaza al 2. Se rechaza la lectura que da además
cuatro Senadores a cada provincia insular.

INTERPRETACIÓN (art. 69.3): la lista de islas es la del texto reformado en
2026, con Ibiza y Formentera como circunscripciones separadas. La nota
editorial del BOE sobre la eficacia diferida de esas dos circunscripciones no
es texto constitucional y no se modela.

INTERPRETACIÓN (arts. 68.2, 69.5 y 78.1): el texto pide repartos "en
proporción" sin fijar fórmula ni margen. Como ningún reparto de puestos
enteros es exactamente proporcional, se admite el que deja a cada parte a no
más de `toleranciaProporcion` puestos de su cuota exacta, y se fija en uno:
el entero inmediatamente inferior o superior a la cuota. Se rechaza
conformarse con que quien pesa más no reciba menos, que admite 297 escaños
frente a 1 entre dos provincias casi iguales; y se rechaza exigir una fórmula
concreta (restos mayores, D'Hondt), que es decisión del legislador.

INTERPRETACIÓN (art. 71.3): "la Sala de lo Penal del Tribunal Supremo" se
registra con el órgano `tribunalSupremo` de `Base` en `fuero` y la Sala en
`salaFuero`. Se rechaza tener por competente a cualquier Sala o al Pleno del
Tribunal.

INTERPRETACIÓN (art. 73.1): "de septiembre a diciembre" y "de febrero a
junio" incluyen los dos meses extremos enteros. Se rechaza excluir el mes
final.

INTERPRETACIÓN (art. 74.2): "mayoría de cada una de las Cámaras", sin
calificar, es la regla general del art. 79.2 (mayoría simple). Se rechaza
leerla como mayoría absoluta, que el mismo apartado nombra expresamente
cuando la quiere para la decisión final del Congreso.

INTERPRETACIÓN (art. 78.2): "la prevista en el artículo 73" (pedir sesión
extraordinaria) no lleva condición en el texto y se reconoce en toda
situación de la Cámara; "asumir las facultades" de los arts. 86 y 116 solo
con la Cámara disuelta o con el mandato expirado; "velar por los poderes"
cuando la Cámara no está reunida, lo que comprende también la disolución y la
expiración del mandato. Se rechaza limitar la vela al intervalo entre
períodos de sesiones.

INTERPRETACIÓN (art. 79.1): "la mayoría de sus miembros" es más de la mitad
de los miembros de derecho. Se rechaza contar sobre los escaños cubiertos.

INTERPRETACIÓN (art. 79.2): las mayorías especiales pueden venir de la
Constitución, de las leyes orgánicas y, solo para la elección de personas, de
los Reglamentos de las Cámaras. Se rechaza admitir mayorías especiales de
Reglamento para otros acuerdos. -/
def vigente : Reglas where
  camaras := [.congreso, .senado]
  funcionesCortes := [.potestadLegislativa, .aprobarPresupuestos, .controlGobierno,
    .demasCompetenciasConstitucionales]
  cortesInviolables := true
  actasIncompatibles := [(.diputado, .senador), (.asambleaAutonomica, .diputado)]
  mandatoImperativoProhibido := true
  exigeConvocatoriaReglamentaria := true
  minDiputados := 300
  maxDiputados := 400
  sufragioCongreso := [.universal, .libre, .igual, .directo, .secreto]
  circunscripcionCongreso := .provincia
  poblacionesCongreso := [.ceuta, .melilla]
  diputadosPorPoblacion := 1
  exigeMinimoInicial := true
  restoProporcionalPoblacion := true
  toleranciaProporcion := 1
  criterioCongreso := .proporcional
  mandatoCongreso := anios 4
  disolucionTerminaMandatoCongreso := true
  requisitosSufragio := [.espanol, .plenoUsoDerechosPoliticos]
  sufragioExterior := true
  eleccionesDesde := dias 30
  eleccionesHasta := dias 60
  convocatoriaCongresoElecto := dias 25
  senadoTerritorial := true
  senadoresPorProvincia := 4
  sufragioSenado := [.universal, .libre, .igual, .directo, .secreto]
  islasMayores := [.granCanaria, .mallorca, .tenerife]
  senadoresIslaMayor := 3
  islasMenores := [.ibiza, .formentera, .menorca, .fuerteventura, .laGomera, .elHierro,
    .lanzarote, .laPalma]
  senadoresIslaMenor := 1
  poblacionesSenado := [.ceuta, .melilla]
  senadoresPorPoblacion := 2
  senadoresFijosCA := 1
  habitantesPorSenadorAdicional := 1000000
  designantes := [.asambleaLegislativa, .organoColegiadoSuperior]
  designacionProporcional := true
  mandatoSenado := anios 4
  disolucionTerminaMandatoSenado := true
  inelegibles := [.componenteTribunalConstitucional, .altoCargoAdministracionEstado,
    .defensorDelPueblo, .magistradoJuezFiscalEnActivo, .militarOPoliciaEnActivo,
    .miembroJuntaElectoral]
  excepcionesInelegibilidad := [(.altoCargoAdministracionEstado, .miembroGobierno)]
  controlActas := .juecesYTribunales
  inviolabilidad := true
  detencionSoloFlagrante := true
  exigeSuplicatorio := true
  fuero := .tribunalSupremo
  salaFuero := some .penal
  asignacionFijadaPorCamara := true
  autonomias := [.reglamentoPropio, .presupuestoPropio, .estatutoPersonalCortes]
  deComunAcuerdo := [.estatutoPersonalCortes]
  mayoriaReglamento := .absoluta
  camaraEligePresidenteYMesa := true
  presideSesionConjunta := .congreso
  mayoriaReglamentoCortes := .absoluta
  poderesPresidentes := [.administrativos, .policia]
  periodos := [⟨9, 12⟩, ⟨2, 6⟩]
  peticionariosExtraordinaria := [.gobierno, .diputacionPermanente]
  mayoriaPeticionExtraordinaria := .absoluta
  extraordinariaConOrdenDelDia := true
  tituloSesionConjunta := 2
  decisiones74 := [(art 94 1, .congreso), (art 145 2, .senado), (art 158 2, .senado)]
  mayoriaDecision74 := .simple
  comisionMixtaParitaria := true
  mayoriaCongresoFinal74 := .absoluta
  formasFuncionamiento := [.pleno, .comisiones]
  delegacionEnComision := true
  comisionesDelegables := [.legislativaPermanente]
  plenoPuedeAvocar := true
  indelegables := [.reformaConstitucional, .cuestionesInternacionales, .leyOrganica,
    .leyDeBases, .presupuestosGenerales]
  titularesInvestigacion := [.congreso, .senado, .ambasConjuntamente]
  conclusionesVinculanTribunales := false
  conclusionesAfectanResolucionesJudiciales := false
  destinatarioInvestigacion := .ministerioFiscal
  comparecenciaObligatoria := true
  peticionesPorEscrito := true
  prohibidaPresentacionPorManifestacion := true
  destinatarioPeticiones := .gobierno
  minDiputacionPermanente := 21
  diputacionProporcional := true
  diputacionPresididaPorPresidenteCamara := true
  funcionesDiputacion := [
    (.pedirSesionExtraordinaria, [.reunida, .noReunida, .disuelta, .mandatoExpirado]),
    (.facultadesArt86, [.disuelta, .mandatoExpirado]),
    (.facultadesArt116, [.disuelta, .mandatoExpirado]),
    (.velarPoderes, [.noReunida, .disuelta, .mandatoExpirado])]
  prorrogaDiputacion := [.disuelta, .mandatoExpirado]
  diputacionDaCuenta := true
  exigeReunionReglamentaria := true
  quorum := (1, 2)
  mayoriaGeneral := .simple
  fuentesMayoriaEspecial := [.constitucion, .leyOrganica, .reglamentoParlamentario]
  fuentesSoloEleccionPersonas := [.reglamentoParlamentario]
  votoPersonalIndelegable := true
  plenosPublicos := true
  mayoriaSesionSecreta := .absoluta
  secretaPorReglamento := true
  remisiones := [(art 68 1, .ley), (art 68 2, .ley), (art 68 5, .ley),
    (art 69 2, .leyOrganica), (art 69 5, .estatutosAutonomia),
    (art 70 1, .leyElectoral), (art 70 2, .leyElectoral), (art 76 2, .ley),
    (art 80, .reglamentoCamara)]

/-- Norma a la que remite un apartado del Capítulo, si remite a alguna. -/
def Reglas.remision (r : Reglas) (ref : Ref) : Option Remision :=
  (r.remisiones.find? (·.1 == ref)).map (·.2)

/-! ## Proporción (arts. 68.2, 69.5 y 78.1) -/

/-- Suma de los pesos de las partes de un reparto. -/
def pesoTotal (partes : List (Nat × Nat)) : Nat := (partes.map (·.1)).sum

/-- Suma de los puestos asignados a las partes de un reparto. -/
def asignadoTotal (partes : List (Nat × Nat)) : Nat := (partes.map (·.2)).sum

/-- Un reparto de puestos entre partes `(peso, asignado)` está en proporción a
los pesos, con la tolerancia dada, si lo asignado a cada parte no se aparta
más de `tolerancia` puestos de su cuota exacta
`asignadoTotal * peso / pesoTotal`. La comparación se hace multiplicando por
`pesoTotal`, sin dividir. Helper de los arts. 68.2, 69.5 y 78.1. -/
def enProporcion (tolerancia : Nat) (partes : List (Nat × Nat)) : Bool :=
  partes.all fun x =>
    x.2 * pesoTotal partes ≤ asignadoTotal partes * x.1 + tolerancia * pesoTotal partes &&
    asignadoTotal partes * x.1 ≤ x.2 * pesoTotal partes + tolerancia * pesoTotal partes

/-! ## Las Cortes Generales (art. 66) -/

/-- Art. 66.1: ¿forma parte la Cámara de las Cortes Generales? -/
def Reglas.esCamara (r : Reglas) (c : Camara) : Bool := r.camaras.contains c

/-- Art. 66.2: ¿ejercen las Cortes Generales la función? -/
def Reglas.ejercenCortes (r : Reglas) (f : FuncionCortes) : Bool :=
  r.funcionesCortes.contains f

/-! ## Estatuto del mandato (art. 67) -/

/-- Art. 67.1: ¿son incompatibles las dos actas? La prohibición no depende del
orden en que el texto las nombra. -/
def Reglas.incompatibles (r : Reglas) (a b : Acta) : Bool :=
  r.actasIncompatibles.contains (a, b) || r.actasIncompatibles.contains (b, a)

/-- Art. 67.1: ¿puede una persona reunir estas actas a la vez? Ningún par de
actas distintas de la lista es incompatible. -/
def Reglas.acumulacionValida (r : Reglas) (actas : List Acta) : Bool :=
  actas.all fun a => actas.all fun b => a == b || !r.incompatibles a b

/-- Art. 67.2: ¿vincula a un miembro de las Cortes la instrucción de voto que
recibe de electores o de partido? -/
def Reglas.instruccionVincula (r : Reglas) : Bool := !r.mandatoImperativoProhibido

/-- Art. 67.3: ¿vincula a las Cámaras, y puede ejercer sus funciones y
ostentar sus privilegios, una reunión de Parlamentarios? -/
def Reglas.reunionEficaz (r : Reglas) (convocadaReglamentariamente : Bool) : Bool :=
  !r.exigeConvocatoriaReglamentaria || convocadaReglamentariamente

/-! ## El Congreso (art. 68) -/

/-- Art. 68.1: ¿está el número de Diputados dentro del rango? -/
def Reglas.tamanoCongresoValido (r : Reglas) (n : Nat) : Bool :=
  r.minDiputados ≤ n && n ≤ r.maxDiputados

/-- Una provincia en un reparto de escaños del Congreso (art. 68.2). -/
structure ProvinciaReparto where
  habitantes : Nat
  escanos : Nat
  deriving DecidableEq, Repr

/-- Un reparto de los Diputados entre circunscripciones (art. 68.2), tal como
lo haría la ley: el mínimo inicial que asigna, los escaños de cada provincia y
los de cada población con representación propia. -/
structure Reparto where
  minimoInicial : Nat
  provincias : List ProvinciaReparto
  poblaciones : List (Poblacion × Nat)
  deriving Repr

/-- Escaños de las provincias. -/
def Reparto.escanosProvincias (p : Reparto) : Nat := (p.provincias.map (·.escanos)).sum

/-- Total de Diputados del reparto. -/
def Reparto.total (p : Reparto) : Nat :=
  p.escanosProvincias + (p.poblaciones.map (·.2)).sum

/-- Art. 68.2: cada población nombrada por el texto aparece una sola vez, con
el número de Diputados que le da, y no hay otras. -/
def Reglas.poblacionesRepartoValidas (r : Reglas) (p : Reparto) : Bool :=
  p.poblaciones.length == r.poblacionesCongreso.length &&
  r.poblacionesCongreso.all fun c => p.poblaciones.count (c, r.diputadosPorPoblacion) == 1

/-- Art. 68.2: la ley asigna a cada provincia la representación mínima
inicial.

INTERPRETACIÓN: el texto no fija la cuantía del mínimo inicial, que es dato
del reparto, pero una "representación mínima" de cero no es representación:
se exige al menos un escaño. Se rechaza admitir un mínimo de cero. -/
def Reglas.minimoInicialRespetado (r : Reglas) (p : Reparto) : Bool :=
  !r.exigeMinimoInicial ||
  (p.minimoInicial ≥ 1 && p.provincias.all fun c => c.escanos ≥ p.minimoInicial)

/-- Art. 68.2: "distribuyendo los demás en proporción a la población".
Condición necesaria de toda fórmula proporcional sobre un mínimo igual para
todas: una provincia con más habitantes no recibe menos escaños que otra con
menos. No basta por sí sola; la proporción la exige
`Reglas.repartoProporcional`. -/
def Reglas.repartoMonotono (r : Reglas) (p : Reparto) : Bool :=
  !r.restoProporcionalPoblacion ||
  p.provincias.all fun a => p.provincias.all fun b =>
    !(a.habitantes > b.habitantes) || a.escanos ≥ b.escanos

/-- Art. 68.2: escaños que cada provincia recibe antes de repartir "los
demás": el mínimo inicial, si las reglas lo exigen. -/
def Reglas.baseReparto (r : Reglas) (p : Reparto) : Nat :=
  if r.exigeMinimoInicial then p.minimoInicial else 0

/-- Art. 68.2: "los demás" Diputados de cada provincia, con su población. -/
def Reglas.demasEscanos (r : Reglas) (p : Reparto) : List (Nat × Nat) :=
  p.provincias.map fun c => (c.habitantes, c.escanos - r.baseReparto p)

/-- Art. 68.2: "distribuyendo los demás en proporción a la población": los
escaños que cada provincia recibe por encima del mínimo inicial no se apartan
de su cuota exacta de población más de la tolerancia de las reglas.

INTERPRETACIÓN: la proporción se mide sobre "los demás", es decir, sobre los
escaños que quedan tras descontar el mínimo inicial de cada provincia, y
entre las provincias. Los Diputados de Ceuta y Melilla los fija el texto y
quedan fuera de la cuenta. Se rechaza medirla sobre el total de escaños de
cada provincia, que haría desproporcionado todo reparto con mínimo inicial. -/
def Reglas.repartoProporcional (r : Reglas) (p : Reparto) : Bool :=
  !r.restoProporcionalPoblacion || enProporcion r.toleranciaProporcion (r.demasEscanos p)

/-- Arts. 68.1 y 68.2: el reparto es válido si el total está en rango, cada
provincia tiene el mínimo inicial, los demás escaños se distribuyen en
proporción a la población y cada población nombrada tiene exactamente los
Diputados que le da el texto. -/
def Reglas.repartoValido (r : Reglas) (p : Reparto) : Bool :=
  r.tamanoCongresoValido p.total && r.minimoInicialRespetado p &&
  r.repartoMonotono p && r.repartoProporcional p && r.poblacionesRepartoValidas p

/-- Arts. 68.4 y 69.6: el mandato termina a los años fijados desde la elección
o el día de la disolución. El tiempo transcurrido se recibe en años, así que
la duración solo se compara si las reglas la expresan en años. -/
def mandatoTerminado (duracion : Plazo) (disolucionTermina : Bool)
    (aniosDesdeEleccion : Nat) (disuelta : Bool) : Bool :=
  (duracion.unidad == .anios && aniosDesdeEleccion ≥ duracion.cantidad) ||
  (disolucionTermina && disuelta)

/-- Art. 68.4: ¿ha terminado el mandato de los Diputados? -/
def Reglas.mandatoCongresoTerminado (r : Reglas) (aniosDesdeEleccion : Nat)
    (disuelta : Bool) : Bool :=
  mandatoTerminado r.mandatoCongreso r.disolucionTerminaMandatoCongreso
    aniosDesdeEleccion disuelta

/-- Datos de una persona a efectos del art. 68.5. -/
structure Ciudadano where
  espanol : Bool
  plenoUsoDerechosPoliticos : Bool
  /-- Se encuentra fuera del territorio de España. -/
  fueraDeEspana : Bool := false
  deriving DecidableEq, Repr

/-- ¿Cumple la persona el requisito? -/
def Ciudadano.cumple (c : Ciudadano) : RequisitoSufragio → Bool
  | .espanol => c.espanol
  | .plenoUsoDerechosPoliticos => c.plenoUsoDerechosPoliticos

/-- Art. 68.5: es elector y elegible quien cumple todos los requisitos. La
residencia no es uno de ellos. -/
def Reglas.electorYElegible (r : Reglas) (c : Ciudadano) : Bool :=
  r.requisitosSufragio.all c.cumple

/-- Calendario tras la terminación del mandato (art. 68.6), en días contados
desde ella. -/
structure Calendario where
  /-- Día de las elecciones. -/
  diaElecciones : Nat
  /-- Día para el que se convoca al Congreso electo. -/
  diaCongresoElecto : Nat
  deriving DecidableEq, Repr

/-- Art. 68.6: las elecciones caen dentro de la ventana.

INTERPRETACIÓN: "entre los treinta días y sesenta días" incluye los dos
extremos, y los plazos se cuentan en días naturales. Se rechaza excluir el
día trigésimo o el sexagésimo. -/
def Reglas.eleccionesEnPlazo (r : Reglas) (c : Calendario) : Bool :=
  r.eleccionesDesde.unidad == .dias && r.eleccionesHasta.unidad == .dias &&
  r.eleccionesDesde.cantidad ≤ c.diaElecciones &&
  c.diaElecciones ≤ r.eleccionesHasta.cantidad

/-- Art. 68.6: el Congreso electo se reúne dentro del plazo desde las
elecciones.

INTERPRETACIÓN: "deberá ser convocado dentro de los veinticinco días
siguientes" se refiere al día para el que se le convoca, no al día en que se
firma la convocatoria. Se rechaza la lectura que se conforma con dictar en
plazo una convocatoria para fecha posterior, que dejaría el plazo sin
efecto.

INTERPRETACIÓN: "los veinticinco días siguientes a la celebración de las
elecciones" empiezan el día posterior al de las elecciones: el primero de
ellos es el día siguiente y el último el vigésimo quinto. Se rechaza contar
el propio día de las elecciones como uno de los "siguientes".

El calendario se cuenta en días, así que los plazos solo se comparan si las
reglas los expresan en días. -/
def Reglas.congresoElectoEnPlazo (r : Reglas) (c : Calendario) : Bool :=
  r.convocatoriaCongresoElecto.unidad == .dias &&
  c.diaElecciones < c.diaCongresoElecto &&
  c.diaCongresoElecto ≤ c.diaElecciones + r.convocatoriaCongresoElecto.cantidad

/-- Art. 68.6: el calendario cumple los dos plazos. -/
def Reglas.calendarioValido (r : Reglas) (c : Calendario) : Bool :=
  r.eleccionesEnPlazo c && r.congresoElectoEnPlazo c

/-! ## El Senado (art. 69) -/

/-- Una circunscripción de elección de Senadores (arts. 69.2 a 69.4). -/
inductive CircunscripcionSenado where
  /-- Provincia no insular. -/
  | provincia
  | isla (i : Isla)
  | poblacion (p : Poblacion)
  deriving DecidableEq, Repr

/-- Arts. 69.2 a 69.4: Senadores que elige la circunscripción; `none` si el
texto no la reconoce como tal. -/
def Reglas.senadoresDe (r : Reglas) : CircunscripcionSenado → Option Nat
  | .provincia => some r.senadoresPorProvincia
  | .isla i =>
    if r.islasMayores.contains i then some r.senadoresIslaMayor
    else if r.islasMenores.contains i then some r.senadoresIslaMenor
    else none
  | .poblacion p => if r.poblacionesSenado.contains p then some r.senadoresPorPoblacion else none

/-- Art. 69.3: Senadores que eligen las islas. -/
def Reglas.senadoresInsulares (r : Reglas) : Nat :=
  r.islasMayores.length * r.senadoresIslaMayor + r.islasMenores.length * r.senadoresIslaMenor

/-- Arts. 69.2 a 69.4: Senadores de elección directa, dado el número de
provincias no insulares, que la Constitución no fija. -/
def Reglas.senadoresElectos (r : Reglas) (provinciasNoInsulares : Nat) : Nat :=
  provinciasNoInsulares * r.senadoresPorProvincia + r.senadoresInsulares +
  r.poblacionesSenado.length * r.senadoresPorPoblacion

/-- Art. 69.5: Senadores que designa una Comunidad Autónoma con esa
población.

INTERPRETACIÓN: "otro más por cada millón de habitantes" cuenta millones
completos: la fracción de millón no da Senador. Se rechaza el redondeo al
alza o al millón más próximo. -/
def Reglas.senadoresDesignados (r : Reglas) (habitantes : Nat) : Nat :=
  r.senadoresFijosCA + habitantes / r.habitantesPorSenadorAdicional

/-- Art. 69: composición total del Senado, dadas las provincias no insulares
y la población de cada Comunidad Autónoma. -/
def Reglas.senadoresTotales (r : Reglas) (provinciasNoInsulares : Nat)
    (poblacionesCA : List Nat) : Nat :=
  r.senadoresElectos provinciasNoInsulares + (poblacionesCA.map r.senadoresDesignados).sum

/-- Art. 69.5: órgano que designa en una Comunidad: el primero de la lista que
exista en ella. -/
def Reglas.designante (r : Reglas) (existe : Designante → Bool) : Option Designante :=
  r.designantes.find? existe

/-- Un grupo de la Asamblea legislativa de una Comunidad Autónoma y los
Senadores designados a propuesta suya (art. 69.5). -/
structure GrupoDesignacion where
  miembros : Nat
  senadores : Nat
  deriving DecidableEq, Repr

/-- La designación de Senadores por una Comunidad Autónoma (art. 69.5). -/
structure Designacion where
  /-- Habitantes del territorio de la Comunidad. -/
  habitantes : Nat
  /-- Órgano que designa. -/
  organo : Designante
  grupos : List GrupoDesignacion
  deriving Repr

/-- Art. 69.5: la designación es válida si la hace el órgano que corresponde
en esa Comunidad, designa exactamente los Senadores que da su población y
asegura la representación proporcional.

INTERPRETACIÓN: la "adecuada representación proporcional" se refiere a los
grupos de la Asamblea legislativa: los Senadores designados se reparten entre
ellos en proporción a sus miembros, dentro de la tolerancia de las reglas. Se
rechaza leerla como proporción territorial o de población, que el propio
apartado ya fija con el Senador por millón de habitantes. -/
def Reglas.designacionValida (r : Reglas) (existe : Designante → Bool) (d : Designacion) :
    Bool :=
  r.designante existe == some d.organo &&
  (d.grupos.map (·.senadores)).sum == r.senadoresDesignados d.habitantes &&
  (!r.designacionProporcional ||
    enProporcion r.toleranciaProporcion (d.grupos.map fun g => (g.miembros, g.senadores)))

/-- Art. 69.6: ¿ha terminado el mandato de los Senadores? -/
def Reglas.mandatoSenadoTerminado (r : Reglas) (aniosDesdeEleccion : Nat)
    (disuelta : Bool) : Bool :=
  mandatoTerminado r.mandatoSenado r.disolucionTerminaMandatoSenado
    aniosDesdeEleccion disuelta

/-! ## Inelegibilidad, incompatibilidad y prerrogativas (arts. 70 y 71) -/

/-- Art. 70.1: ¿incurre en una de las causas mínimas quien reúne estos cargos?
Una causa no opera si la persona tiene además un cargo que la exceptúa
(letra b: los miembros del Gobierno). -/
def Reglas.incursoEnCausa (r : Reglas) (cargos : List Cargo) : Bool :=
  cargos.any fun c => r.inelegibles.contains c &&
    !cargos.any fun e => r.excepcionesInelegibilidad.contains (c, e)

/-- Art. 70.1.b: cargos que el texto exceptúa de alguna causa. -/
def Reglas.exceptuados (r : Reglas) : List Cargo := r.excepcionesInelegibilidad.map (·.2)

/-- Art. 70.1: la ley electoral es conforme si sus causas comprenden todas
las del texto ("en todo caso") y no alcanzan a los cargos que el texto
exceptúa.

INTERPRETACIÓN: "con la excepción de los miembros del Gobierno" limita a la
ley electoral, además de recortar el mínimo: una ley que hace causa de
inelegibilidad o incompatibilidad la condición de miembro del Gobierno no
respeta la excepción. Se rechaza leerla como simple exclusión del mínimo que
la ley podría volver a incluir a su arbitrio. -/
def Reglas.leyElectoralConforme (r : Reglas) (causasLey : List Cargo) : Bool :=
  r.inelegibles.all causasLey.contains && !r.exceptuados.any causasLey.contains

/-- Art. 71.1: ¿responde un Diputado o Senador por una opinión? -/
def Reglas.respondePorOpinion (r : Reglas) (enEjercicioDeFunciones : Bool) : Bool :=
  !(r.inviolabilidad && enEjercicioDeFunciones)

/-- Art. 71.2: ¿puede ser detenido? Durante el mandato, solo en flagrante
delito. -/
def Reglas.puedeSerDetenido (r : Reglas) (duranteMandato flagrante : Bool) : Bool :=
  !(r.detencionSoloFlagrante && duranteMandato) || flagrante

/-- Art. 71.2: ¿puede ser inculpado o procesado?

INTERPRETACIÓN: la exigencia de autorización comparte con la primera frase
del apartado el marco "durante el período de su mandato". Se rechaza
extenderla a quien ya no es Diputado ni Senador. -/
def Reglas.puedeSerProcesado (r : Reglas) (duranteMandato autorizadoPorCamara : Bool) :
    Bool :=
  !(r.exigeSuplicatorio && duranteMandato) || autorizadoPorCamara

/-- Art. 71.3: ¿es competente esa Sala de ese órgano en las causas contra
Diputados y Senadores? -/
def Reglas.competenteEnCausa (r : Reglas) (o : Organo) (s : Sala) : Bool :=
  r.fuero == o && r.salaFuero.all (· == s)

/-- Art. 71.4: órgano que fija la asignación de los miembros de una Cámara. -/
def Reglas.fijaAsignacion (r : Reglas) (c : Camara) : Option Organo :=
  if r.asignacionFijadaPorCamara then some c.organo else none

/-! ## Organización de las Cámaras (art. 72) -/

/-- Las votaciones de las dos Cámaras sobre un mismo asunto. -/
structure DosCamaras where
  congreso : Votacion
  senado : Votacion
  deriving Repr

/-- Art. 72.1: ¿exige el ámbito el acuerdo de las dos Cámaras? -/
def Reglas.exigeComunAcuerdo (r : Reglas) (a : AutonomiaCamara) : Bool :=
  r.deComunAcuerdo.contains a

/-- Art. 72.1: ¿queda adoptada la decisión en ese ámbito, según la apruebe
cada Cámara? Lo que es propio de una Cámara le basta a ella. -/
def Reglas.decisionAutonoma (r : Reglas) (a : AutonomiaCamara) (c : Camara)
    (apruebaCongreso apruebaSenado : Bool) : Bool :=
  r.autonomias.contains a &&
  if r.exigeComunAcuerdo a then apruebaCongreso && apruebaSenado
  else match c with
    | .congreso => apruebaCongreso
    | .senado => apruebaSenado

/-- Art. 72.1: la votación final sobre la totalidad del Reglamento o de su
reforma alcanza la mayoría exigida. -/
def Reglas.reglamentoAprobado (r : Reglas) (v : Votacion) : Bool :=
  r.mayoriaReglamento.alcanzada v

/-- Art. 72.2: el Reglamento de las Cortes Generales reúne la mayoría exigida
en cada Cámara. -/
def Reglas.reglamentoCortesAprobado (r : Reglas) (d : DosCamaras) : Bool :=
  r.mayoriaReglamentoCortes.alcanzada d.congreso &&
  r.mayoriaReglamentoCortes.alcanzada d.senado

/-- Art. 72.2: órgano que elige al Presidente y a la Mesa de una Cámara. -/
def Reglas.eligePresidente (r : Reglas) (c : Camara) : Option Organo :=
  if r.camaraEligePresidenteYMesa then some c.organo else none

/-- Art. 72.3: ¿ejerce el Presidente ese poder en la sede de su Cámara? -/
def Reglas.presidenteEjerce (r : Reglas) (p : PoderInterno) : Bool :=
  r.poderesPresidentes.contains p

/-! ## Períodos de sesiones (art. 73) -/

/-- ¿Cae el mes en el período? -/
def Periodo.contiene (p : Periodo) (mes : Nat) : Bool := p.inicio ≤ mes && mes ≤ p.fin

/-- Art. 73.1: ¿es el mes (1 a 12) de período ordinario? -/
def Reglas.enPeriodoOrdinario (r : Reglas) (mes : Nat) : Bool :=
  r.periodos.any (·.contiene mes)

/-- Art. 73.1: meses del año en período ordinario. -/
def Reglas.mesesOrdinarios (r : Reglas) : List Nat :=
  ((List.range 12).map (· + 1)).filter r.enPeriodoOrdinario

/-- Quién pide una sesión extraordinaria (art. 73.2). -/
inductive Peticionario where
  | organo (o : Organo)
  /-- `firmantes` miembros de una Cámara de `miembros`. -/
  | miembros (firmantes miembros : Nat)
  deriving DecidableEq, Repr

/-- Art. 73.2: ¿puede este peticionario pedir la sesión extraordinaria? -/
def Reglas.puedePedirExtraordinaria (r : Reglas) : Peticionario → Bool
  | .organo o => r.peticionariosExtraordinaria.contains o
  | .miembros f m => r.mayoriaPeticionExtraordinaria.alcanzada ⟨m, m, f, 0⟩

/-- Art. 73.2: la convocatoria extraordinaria es válida si la pide quien
puede y lleva un orden del día determinado. -/
def Reglas.extraordinariaValida (r : Reglas) (p : Peticionario)
    (ordenDelDiaDeterminado : Bool) : Bool :=
  r.puedePedirExtraordinaria p && (!r.extraordinariaConOrdenDelDia || ordenDelDiaDeterminado)

/-- Art. 73.2: la sesión extraordinaria debe clausurarse cuando se agota el
orden del día. -/
def Reglas.debeClausurarse (r : Reglas) (ordenDelDiaAgotado : Bool) : Bool :=
  r.extraordinariaConOrdenDelDia && ordenDelDiaAgotado

/-! ## Sesión conjunta y decisiones de las Cortes (art. 74) -/

/-- Una competencia atribuida por la Constitución, a efectos del art. 74.1. -/
structure Competencia where
  /-- Título que la atribuye. -/
  titulo : Nat
  legislativa : Bool
  /-- Atribuida expresamente a las Cortes Generales. -/
  expresaACortes : Bool
  deriving DecidableEq, Repr

/-- Art. 74.1: ¿se ejerce la competencia en sesión conjunta? -/
def Reglas.enSesionConjunta (r : Reglas) (c : Competencia) : Bool :=
  c.titulo == r.tituloSesionConjunta && !c.legislativa && c.expresaACortes

/-- Art. 74.2: Cámara que inicia el procedimiento de la decisión; `none` si
la decisión no está sujeta al art. 74.2. -/
def Reglas.inicia74 (r : Reglas) (decision : Ref) : Option Camara :=
  (r.decisiones74.find? (·.1 == decision)).map (·.2)

/-- Art. 74.2: las dos Cámaras alcanzan la mayoría exigida. -/
def Reglas.acuerdo74 (r : Reglas) (d : DosCamaras) : Bool :=
  r.mayoriaDecision74.alcanzada d.congreso && r.mayoriaDecision74.alcanzada d.senado

/-- La Comisión Mixta del art. 74.2 y la votación de su texto en ambas
Cámaras. -/
structure ComisionMixta where
  diputados : Nat
  senadores : Nat
  texto : DosCamaras
  deriving Repr

/-- Art. 74.2: la Comisión se compone de igual número de Diputados y
Senadores.

INTERPRETACIÓN: una Comisión "compuesta de ... Diputados y Senadores" tiene al
menos uno de cada clase. Se rechaza tener por paritaria a la Comisión vacía,
que abriría la decisión final del Congreso sin intento real de acuerdo. -/
def Reglas.comisionValida (r : Reglas) (c : ComisionMixta) : Bool :=
  c.diputados ≥ 1 && c.senadores ≥ 1 &&
  (!r.comisionMixtaParitaria || c.diputados == c.senadores)

/-- La tramitación de una decisión del art. 74.2: Cámara que la inició,
votación inicial, Comisión Mixta si no hubo acuerdo y decisión final del
Congreso. -/
structure Tramite74 where
  decision : Ref
  iniciadaPor : Camara
  inicial : DosCamaras
  comision : Option ComisionMixta := none
  congresoFinal : Option Votacion := none
  deriving Repr

/-- Art. 74.2: la decisión queda adoptada si la inició la Cámara debida y hay
acuerdo de ambas, o lo hay sobre el texto de la Comisión Mixta, o, fracasado
este, decide el Congreso por la mayoría final.

INTERPRETACIÓN: el Congreso solo decide tras haberse votado el texto de una
Comisión Mixta paritaria ("si no se aprueba en la forma establecida"). Se
rechaza que el Congreso pueda decidir por mayoría absoluta sin pasar por la
Comisión. -/
def Reglas.aprobada74 (r : Reglas) (t : Tramite74) : Bool :=
  r.inicia74 t.decision == some t.iniciadaPor &&
  (r.acuerdo74 t.inicial ||
    match t.comision with
    | none => false
    | some c => r.comisionValida c &&
      (r.acuerdo74 c.texto ||
        match t.congresoFinal with
        | some v => r.mayoriaCongresoFinal74.alcanzada v
        | none => false))

/-! ## Pleno y Comisiones (art. 75) -/

/-- Art. 75.1: ¿funcionan las Cámaras de esa forma? -/
def Reglas.funcionaEn (r : Reglas) (f : FormaFuncionamiento) : Bool :=
  r.formasFuncionamiento.contains f

/-- Arts. 75.2 y 75.3: ¿puede delegarse en Comisión la aprobación de un texto
que toca estas materias? -/
def Reglas.delegable (r : Reglas) (materias : List Materia) : Bool :=
  r.delegacionEnComision && !materias.any r.indelegables.contains

/-- Art. 75.2: ¿cabe delegar la aprobación de leyes en esa clase de
Comisión? -/
def Reglas.comisionDelegable (r : Reglas) (clase : ClaseComision) : Bool :=
  r.comisionesDelegables.contains clase

/-- Arts. 75.2 y 75.3: ¿puede la Comisión aprobar el texto con competencia
legislativa plena? Hace falta que sea de la clase en la que cabe delegar,
delegación válida y que el Pleno no haya recabado el debate y la votación. -/
def Reglas.apruebaComision (r : Reglas) (clase : ClaseComision) (materias : List Materia)
    (delegado plenoRecaba : Bool) : Bool :=
  r.comisionDelegable clase && delegado && r.delegable materias &&
  !(r.plenoPuedeAvocar && plenoRecaba)

/-! ## Investigación y peticiones (arts. 76 y 77) -/

/-- Art. 76.1: ¿puede nombrar una Comisión de investigación? -/
def Reglas.puedeInvestigar (r : Reglas) (t : TitularInvestigacion) : Bool :=
  r.titularesInvestigacion.contains t

/-- Art. 76.1: ¿está un Tribunal vinculado por las conclusiones de una
Comisión de investigación? -/
def Reglas.tribunalVinculado (r : Reglas) : Bool := r.conclusionesVinculanTribunales

/-- Art. 76.1: ¿conserva su contenido una resolución judicial, según la
contradigan o no las conclusiones de una Comisión de investigación? -/
def Reglas.resolucionJudicialSubsiste (r : Reglas) (contradichaPorConclusiones : Bool) :
    Bool :=
  !(r.conclusionesAfectanResolucionesJudiciales && contradichaPorConclusiones)

/-- Art. 76.1: ¿puede comunicarse el resultado de la investigación a este
órgano para el ejercicio de las acciones oportunas? -/
def Reglas.comunicableA (r : Reglas) (o : Organo) : Bool := r.destinatarioInvestigacion == o

/-- Art. 76.2: ¿debe comparecer quien ha sido requerido por las Cámaras? -/
def Reglas.debeComparecer (r : Reglas) (requerido : Bool) : Bool :=
  r.comparecenciaObligatoria && requerido

/-- Una petición dirigida a las Cámaras (art. 77.1). -/
structure Peticion where
  colectiva : Bool
  porEscrito : Bool
  /-- Presentada directamente por una manifestación ciudadana. -/
  porManifestacion : Bool
  deriving DecidableEq, Repr

/-- Art. 77.1: la petición es admisible, sea individual o colectiva, si va
por escrito y no la presenta directamente una manifestación. -/
def Reglas.peticionAdmisible (r : Reglas) (p : Peticion) : Bool :=
  (!r.peticionesPorEscrito || p.porEscrito) &&
  !(r.prohibidaPresentacionPorManifestacion && p.porManifestacion)

/-- Art. 77.2: ¿está el órgano obligado a explicarse sobre la petición? Solo
el destinatario de la remisión, y solo si las Cámaras lo exigen. -/
def Reglas.debeExplicarse (r : Reglas) (o : Organo) (remitida exigida : Bool) : Bool :=
  r.destinatarioPeticiones == o && remitida && exigida

/-! ## Diputación Permanente (art. 78) -/

/-- Un grupo parlamentario y sus puestos en la Diputación Permanente. -/
structure GrupoEnDiputacion where
  miembros : Nat
  puestos : Nat
  deriving DecidableEq, Repr

/-- Art. 78.1: la composición es válida si alcanza el mínimo de miembros y
respeta la proporción: un grupo con más miembros no tiene menos puestos que
otro con menos, y los puestos de cada grupo no se apartan de su cuota exacta
más de la tolerancia de las reglas. -/
def Reglas.diputacionValida (r : Reglas) (grupos : List GrupoEnDiputacion) : Bool :=
  (grupos.map (·.puestos)).sum ≥ r.minDiputacionPermanente &&
  (!r.diputacionProporcional ||
    ((grupos.all fun a => grupos.all fun b =>
        !(a.miembros > b.miembros) || a.puestos ≥ b.puestos) &&
      enProporcion r.toleranciaProporcion (grupos.map fun g => (g.miembros, g.puestos))))

/-- Art. 78.2: ¿puede la Diputación Permanente ejercer la función en esa
situación de la Cámara? -/
def Reglas.diputacionPuede (r : Reglas) (f : FuncionDiputacion) (s : SituacionCamara) :
    Bool :=
  r.funcionesDiputacion.any fun (g, ss) => g == f && ss.contains s

/-- Art. 78.3: ¿sigue en funciones la Diputación Permanente de una Cámara en
esa situación? Expirado el mandato o disuelta la Cámara, hasta que se
constituyen las nuevas Cortes Generales. -/
def Reglas.diputacionEnFunciones (r : Reglas) (s : SituacionCamara)
    (nuevasCortesConstituidas : Bool) : Bool :=
  !r.prorrogaDiputacion.contains s || !nuevasCortesConstituidas

/-- Art. 78.4: ¿debe la Diputación Permanente dar cuenta de los asuntos
tratados y de sus decisiones? -/
def Reglas.debeDarCuenta (r : Reglas) (camaraReunida : Bool) : Bool :=
  r.diputacionDaCuenta && camaraReunida

/-! ## Acuerdos, voto y publicidad (arts. 79 y 80) -/

/-- Art. 79.1: hay quórum si asiste más de la fracción exigida de los
miembros. Es `Votacion.hayQuorum` de `Base` con la fracción de las reglas. -/
def Reglas.hayQuorum (r : Reglas) (v : Votacion) : Bool := v.hayQuorum r.quorum

/-- Una mayoría especial que se invoca para un acuerdo (art. 79.2). -/
structure MayoriaEspecial where
  /-- Norma que la establece. -/
  fuente : Norma
  mayoria : Mayoria
  /-- El acuerdo es una elección de personas. -/
  eleccionDePersonas : Bool := false
  deriving DecidableEq, Repr

/-- Art. 79.2: ¿puede esa norma imponer la mayoría especial a ese acuerdo? -/
def Reglas.especialAdmitida (r : Reglas) (e : MayoriaEspecial) : Bool :=
  r.fuentesMayoriaEspecial.contains e.fuente &&
  (!r.fuentesSoloEleccionPersonas.contains e.fuente || e.eleccionDePersonas)

/-- Art. 79.2: mayoría que rige el acuerdo: la especial si la establece una
norma que puede hacerlo, y si no la general. -/
def Reglas.mayoriaAplicable (r : Reglas) : Option MayoriaEspecial → Mayoria
  | some e => if r.especialAdmitida e then e.mayoria else r.mayoriaGeneral
  | none => r.mayoriaGeneral

/-- Art. 79.1: la Cámara adopta un acuerdo por la mayoría `m` si está reunida
reglamentariamente, la votación es coherente y con quórum (`Votacion.valida`
de `Base`, con la fracción de las reglas) y alcanza esa mayoría. -/
def Reglas.acuerdoCon (r : Reglas) (m : Mayoria) (reunidaReglamentariamente : Bool)
    (v : Votacion) : Bool :=
  (!r.exigeReunionReglamentaria || reunidaReglamentariamente) && v.valida r.quorum &&
  m.alcanzada v

/-- Arts. 79.1 y 79.2: el acuerdo es válido si la Cámara está reunida
reglamentariamente, hay quórum y la votación alcanza la mayoría que rige.

La mayoría general es la `Mayoria.simple` de `Base`: más votos a favor que en
contra entre los presentes. Con esa lectura la abstención no cuenta en
contra, y un solo voto a favor aprueba el acuerdo si el resto del quórum se
abstiene (`acuerdoValido_abstencion_del_quorum`). La lectura alternativa de
"mayoría de los miembros presentes", más de la mitad de los presentes, lo
impediría; `Base` la rechaza y aquí se deja constancia de la consecuencia. -/
def Reglas.acuerdoValido (r : Reglas) (reunidaReglamentariamente : Bool) (v : Votacion)
    (especial : Option MayoriaEspecial := none) : Bool :=
  r.acuerdoCon (r.mayoriaAplicable especial) reunidaReglamentariamente v

/-- Art. 79.3: ¿cuenta el voto? Solo el emitido por el propio Diputado o
Senador. -/
def Reglas.votoValido (r : Reglas) (emitidoPorElTitular : Bool) : Bool :=
  !r.votoPersonalIndelegable || emitidoPorElTitular

/-- El acuerdo de una Cámara contrario a la publicidad de una sesión plenaria
(art. 80). -/
structure AcuerdoEnContrario where
  /-- Vía por la que se adopta. -/
  base : BaseAcuerdoEnContrario
  reunidaReglamentariamente : Bool
  votacion : Votacion
  /-- Hecho del caso: el Reglamento de la Cámara prevé el acuerdo y este se
  adopta conforme a él. Solo cuenta en la vía del Reglamento. -/
  conformeAlReglamento : Bool := false
  deriving Repr

/-- Art. 80: ¿vale el acuerdo en contrario? Por la vía propia, es un acuerdo
de la Cámara con la mayoría que fija el artículo. Por la vía del Reglamento,
es un acuerdo de la Cámara por la regla general del art. 79, previsto en el
Reglamento y adoptado conforme a él.

INTERPRETACIÓN: "adoptado por mayoría absoluta o con arreglo al Reglamento"
califica de dos maneras alternativas cómo se adopta el "acuerdo en contrario
de cada Cámara": en las dos hay acuerdo. Se rechaza leerlas como requisitos
acumulativos, y se rechaza que el Reglamento cierre por sí solo la sesión sin
acuerdo alguno de la Cámara.

INTERPRETACIÓN: el acuerdo adoptado "con arreglo al Reglamento" sigue siendo
un acuerdo de la Cámara y se somete al art. 79: reunión reglamentaria, quórum
y mayoría general. Se rechaza que el Reglamento pueda rebajar esas
condiciones o fijarle otra mayoría, que el art. 79.2 solo le permite para la
elección de personas. -/
def Reglas.acuerdoEnContrarioValido (r : Reglas) (a : AcuerdoEnContrario) : Bool :=
  match a.base with
  | .mayoriaPropia => r.acuerdoCon r.mayoriaSesionSecreta a.reunidaReglamentariamente a.votacion
  | .reglamento => r.secretaPorReglamento && a.conformeAlReglamento &&
      r.acuerdoValido a.reunidaReglamentariamente a.votacion

/-- Art. 80: ¿es pública la sesión plenaria? Lo es salvo acuerdo en contrario
de la Cámara, válido por una de las dos vías. -/
def Reglas.sesionPublica (r : Reglas) (acuerdo : Option AcuerdoEnContrario) : Bool :=
  r.plenosPublicos && !acuerdo.any r.acuerdoEnContrarioValido

/-! ## Consecuencias -/

/-! ### Art. 67 -/

/-- La incompatibilidad no depende del orden de las actas. -/
theorem incompatibles_simetrica (r : Reglas) (a b : Acta) :
    r.incompatibles a b = r.incompatibles b a := by
  simp [Reglas.incompatibles, Bool.or_comm]

/-- Nadie puede ser Diputado y Senador, ni Diputado y miembro de una Asamblea
autonómica; sí Senador y miembro de una Asamblea autonómica, que el texto no
prohíbe. -/
theorem acumulaciones_vigentes :
    vigente.acumulacionValida [.diputado, .senador] = false ∧
    vigente.acumulacionValida [.diputado, .asambleaAutonomica] = false ∧
    vigente.acumulacionValida [.senador, .asambleaAutonomica] = true := by decide

/-- Quitar actas de una acumulación válida la deja válida. -/
theorem acumulacionValida_cons (r : Reglas) (a : Acta) (actas : List Acta)
    (h : r.acumulacionValida (a :: actas)) : r.acumulacionValida actas := by
  simp only [Reglas.acumulacionValida, List.all_eq_true] at *
  intro x hx y hy
  exact h x (List.mem_cons_of_mem _ hx) y (List.mem_cons_of_mem _ hy)

/-- Con el texto vigente ninguna instrucción de voto vincula. -/
theorem sin_mandato_imperativo : vigente.instruccionVincula = false := by decide

/-! ### Art. 68 -/

/-- Si todos los elementos valen al menos `m`, la suma vale al menos `m` por
el número de elementos. -/
theorem sum_ge_of_all_ge {α : Type} (f : α → Nat) (m : Nat) (l : List α)
    (h : ∀ x ∈ l, m ≤ f x) : m * l.length ≤ (l.map f).sum := by
  induction l with
  | nil => simp
  | cons a t ih =>
    have ha := h a (List.mem_cons_self ..)
    have ht := ih fun x hx => h x (List.mem_cons_of_mem _ hx)
    simp only [List.length_cons, List.map_cons, List.sum_cons, Nat.mul_succ]
    omega

/-- Un reparto válido tiene entre el mínimo y el máximo de Diputados, con
cualesquiera reglas. -/
theorem repartoValido_rango (r : Reglas) (p : Reparto) (h : r.repartoValido p) :
    r.minDiputados ≤ p.total ∧ p.total ≤ r.maxDiputados := by
  simp only [Reglas.repartoValido, Reglas.tamanoCongresoValido, Bool.and_eq_true,
    decide_eq_true_eq] at h
  exact h.1.1.1.1

/-- El mínimo inicial acota el número de provincias: en un reparto válido,
mínimo por provincias no supera el máximo de Diputados. Con el máximo vigente
de 400, un mínimo de 2 no admite más de 200 provincias. -/
theorem repartoValido_cota_provincias (r : Reglas) (p : Reparto)
    (hm : r.exigeMinimoInicial = true) (h : r.repartoValido p) :
    p.minimoInicial * p.provincias.length ≤ r.maxDiputados := by
  have hr := (repartoValido_rango r p h).2
  simp only [Reglas.repartoValido, Reglas.minimoInicialRespetado, hm, Bool.and_eq_true,
    Bool.not_true, Bool.false_or, decide_eq_true_eq, List.all_eq_true] at h
  have hs := sum_ge_of_all_ge (·.escanos) p.minimoInicial p.provincias h.1.1.1.2.2
  simp only [Reparto.total, Reparto.escanosProvincias] at hr
  omega

/-- En un reparto válido toda provincia tiene al menos el mínimo inicial. -/
theorem repartoValido_provincia_minimo (r : Reglas) (p : Reparto)
    (hm : r.exigeMinimoInicial = true) (h : r.repartoValido p) :
    ∀ c ∈ p.provincias, c.escanos ≥ p.minimoInicial := by
  simp only [Reglas.repartoValido, Reglas.minimoInicialRespetado, hm, Bool.and_eq_true,
    Bool.not_true, Bool.false_or, decide_eq_true_eq, List.all_eq_true] at h
  exact h.1.1.1.2.2

/-- En un reparto válido toda provincia tiene al menos un Diputado. -/
theorem repartoValido_provincia_representada (r : Reglas) (p : Reparto)
    (hm : r.exigeMinimoInicial = true) (h : r.repartoValido p) :
    ∀ c ∈ p.provincias, c.escanos ≥ 1 := by
  have hmin := repartoValido_provincia_minimo r p hm h
  simp only [Reglas.repartoValido, Reglas.minimoInicialRespetado, hm, Bool.and_eq_true,
    Bool.not_true, Bool.false_or, decide_eq_true_eq, List.all_eq_true] at h
  intro c hc
  have := hmin c hc
  have := h.1.1.1.2.1
  omega

/-- En un reparto en proporción, lo asignado a cada parte queda a no más de
la tolerancia de su cuota exacta, comparadas sin dividir. -/
theorem enProporcion_cota (tol : Nat) (partes : List (Nat × Nat))
    (h : enProporcion tol partes) (x : Nat × Nat) (hx : x ∈ partes) :
    x.2 * pesoTotal partes ≤ asignadoTotal partes * x.1 + tol * pesoTotal partes ∧
    asignadoTotal partes * x.1 ≤ x.2 * pesoTotal partes + tol * pesoTotal partes := by
  simp only [enProporcion, List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h x hx

/-- En un reparto en proporción, dos partes de igual peso no difieren en más
del doble de la tolerancia. -/
theorem enProporcion_pesos_iguales (tol : Nat) (partes : List (Nat × Nat))
    (h : enProporcion tol partes) (a b : Nat × Nat) (ha : a ∈ partes) (hb : b ∈ partes)
    (hw : a.1 = b.1) (hp : 0 < pesoTotal partes) : a.2 ≤ b.2 + 2 * tol := by
  have h1 := (enProporcion_cota tol partes h a ha).1
  have h2 := (enProporcion_cota tol partes h b hb).2
  rw [hw] at h1
  apply Nat.le_of_mul_le_mul_right _ hp
  rw [Nat.add_mul, Nat.mul_assoc]
  omega

/-- Con cualesquiera reglas que exijan la proporción, en un reparto válido
dos provincias de igual población no difieren en más del doble de la
tolerancia. -/
theorem repartoValido_provincias_iguales (r : Reglas) (p : Reparto)
    (hm : r.exigeMinimoInicial = true) (hprop : r.restoProporcionalPoblacion = true)
    (h : r.repartoValido p) (a b : ProvinciaReparto) (ha : a ∈ p.provincias)
    (hb : b ∈ p.provincias) (hw : a.habitantes = b.habitantes)
    (hp : 0 < (p.provincias.map (·.habitantes)).sum) :
    a.escanos ≤ b.escanos + 2 * r.toleranciaProporcion := by
  have hmin := repartoValido_provincia_minimo r p hm h
  simp only [Reglas.repartoValido, Reglas.repartoProporcional, hprop, Bool.and_eq_true,
    Bool.not_true, Bool.false_or] at h
  have hpeso : pesoTotal (r.demasEscanos p) = (p.provincias.map (·.habitantes)).sum := by
    simp [pesoTotal, Reglas.demasEscanos, List.map_map, Function.comp_def]
  have := enProporcion_pesos_iguales r.toleranciaProporcion (r.demasEscanos p) h.1.2
    (a.habitantes, a.escanos - r.baseReparto p) (b.habitantes, b.escanos - r.baseReparto p)
    (List.mem_map.2 ⟨a, ha, rfl⟩) (List.mem_map.2 ⟨b, hb, rfl⟩) hw (hpeso ▸ hp)
  have hbase : r.baseReparto p = p.minimoInicial := by simp [Reglas.baseReparto, hm]
  have := hmin a ha
  have := hmin b hb
  simp only [hbase] at *
  omega

/-- Un reparto de 348 Diputados en tres provincias más Ceuta y Melilla es
válido; deja de serlo si Ceuta recibe dos Diputados, si falta Melilla, o si
la provincia más poblada recibe menos que otra. -/
example :
    vigente.repartoValido ⟨2, [⟨6000000, 206⟩, ⟨3000000, 104⟩, ⟨1000000, 36⟩],
      [(.ceuta, 1), (.melilla, 1)]⟩ = true ∧
    vigente.repartoValido ⟨2, [⟨6000000, 206⟩, ⟨3000000, 104⟩, ⟨1000000, 36⟩],
      [(.ceuta, 2), (.melilla, 1)]⟩ = false ∧
    vigente.repartoValido ⟨2, [⟨6000000, 206⟩, ⟨3000000, 104⟩, ⟨1000000, 36⟩],
      [(.ceuta, 1)]⟩ = false ∧
    vigente.repartoValido ⟨2, [⟨6000000, 104⟩, ⟨3000000, 206⟩, ⟨1000000, 36⟩],
      [(.ceuta, 1), (.melilla, 1)]⟩ = false := by decide

/-- La monotonía no basta: 297 escaños frente a 1 entre dos provincias casi
iguales respetan el rango, el mínimo y el orden de poblaciones, pero no la
proporción, y el reparto no es válido. Repartidos 149 y 149, sí. -/
example :
    vigente.repartoMonotono ⟨1, [⟨1000001, 297⟩, ⟨1000000, 1⟩],
      [(.ceuta, 1), (.melilla, 1)]⟩ = true ∧
    vigente.repartoValido ⟨1, [⟨1000001, 297⟩, ⟨1000000, 1⟩],
      [(.ceuta, 1), (.melilla, 1)]⟩ = false ∧
    vigente.repartoValido ⟨1, [⟨1000001, 149⟩, ⟨1000000, 149⟩],
      [(.ceuta, 1), (.melilla, 1)]⟩ = true := by decide

/-- Las unidades de los plazos cuentan: con la ventana electoral expresada en
meses, ningún calendario contado en días la cumple. -/
example (c : Calendario) :
    ({ vigente with eleccionesDesde := meses 30 } : Reglas).calendarioValido c = false := by
  simp [Reglas.calendarioValido, Reglas.eleccionesEnPlazo]

/-- Un Congreso de 350 Diputados está en rango; uno de 299 o de 401, no. -/
example : vigente.tamanoCongresoValido 350 = true ∧
    vigente.tamanoCongresoValido 299 = false ∧
    vigente.tamanoCongresoValido 401 = false := by decide

/-- La disolución termina el mandato del Congreso en cualquier momento, y sin
ella termina al cumplirse los cuatro años y no antes. -/
theorem mandato_congreso_vigente (a : Nat) :
    vigente.mandatoCongresoTerminado a true = true ∧
    (vigente.mandatoCongresoTerminado a false = true ↔ a ≥ 4) := by
  simp [Reglas.mandatoCongresoTerminado, mandatoTerminado, vigente, anios]

/-- El español en pleno uso de sus derechos políticos es elector y elegible
aunque se encuentre fuera de España. -/
theorem elector_fuera_de_espana :
    vigente.electorYElegible ⟨true, true, true⟩ = true ∧
    vigente.electorYElegible ⟨true, false, false⟩ = false ∧
    vigente.electorYElegible ⟨false, true, false⟩ = false := by decide

/-- Con cualesquiera reglas, un calendario válido reúne al Congreso electo
después del primer día posible de elecciones y, a más tardar, al sumar el
plazo máximo de elecciones y el de convocatoria. -/
theorem calendarioValido_cota (r : Reglas) (c : Calendario) (h : r.calendarioValido c) :
    r.eleccionesDesde.cantidad < c.diaCongresoElecto ∧
    c.diaCongresoElecto ≤
      r.eleccionesHasta.cantidad + r.convocatoriaCongresoElecto.cantidad := by
  simp only [Reglas.calendarioValido, Reglas.eleccionesEnPlazo,
    Reglas.congresoElectoEnPlazo, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Con cualesquiera reglas, en un calendario válido el Congreso electo se
reúne después del día de las elecciones, nunca ese mismo día. -/
theorem calendarioValido_dia_siguiente (r : Reglas) (c : Calendario)
    (h : r.calendarioValido c) : c.diaElecciones < c.diaCongresoElecto := by
  simp only [Reglas.calendarioValido, Reglas.congresoElectoEnPlazo, Bool.and_eq_true,
    decide_eq_true_eq] at h
  exact h.2.1.2

/-- Con el texto vigente, entre la terminación del mandato y la reunión del
Congreso electo pasan como mínimo 31 días y como máximo 85. -/
theorem calendario_vigente (c : Calendario) (h : vigente.calendarioValido c) :
    31 ≤ c.diaCongresoElecto ∧ c.diaCongresoElecto ≤ 85 :=
  calendarioValido_cota vigente c h

/-- La cota de 85 días se alcanza: elecciones el día 60 y Congreso el 85. El
Congreso electo no puede reunirse el mismo día de las elecciones, y sí el
siguiente. -/
example : vigente.calendarioValido ⟨60, 85⟩ = true ∧
    vigente.calendarioValido ⟨60, 86⟩ = false ∧
    vigente.calendarioValido ⟨29, 40⟩ = false ∧
    vigente.calendarioValido ⟨30, 30⟩ = false ∧
    vigente.calendarioValido ⟨30, 31⟩ = true := by decide

/-- Siempre existe un calendario válido si los plazos están en días, la
ventana de elecciones no está vacía y el plazo de convocatoria es de al menos
un día: elecciones el primer día posible y Congreso al día siguiente. -/
theorem calendario_posible (r : Reglas)
    (hd : r.eleccionesDesde.unidad = .dias) (hh : r.eleccionesHasta.unidad = .dias)
    (hc : r.convocatoriaCongresoElecto.unidad = .dias)
    (h : r.eleccionesDesde.cantidad ≤ r.eleccionesHasta.cantidad)
    (h1 : 0 < r.convocatoriaCongresoElecto.cantidad) :
    r.calendarioValido ⟨r.eleccionesDesde.cantidad, r.eleccionesDesde.cantidad + 1⟩ = true := by
  simp only [Reglas.calendarioValido, Reglas.eleccionesEnPlazo, Reglas.congresoElectoEnPlazo,
    hd, hh, hc, Bool.and_eq_true, decide_eq_true_eq, beq_self_eq_true, true_and]
  omega

/-! ### Art. 69 -/

/-- Senadores por circunscripción en el texto vigente. Ibiza y Formentera
eligen un Senador cada una, como circunscripciones separadas. -/
theorem senadores_por_circunscripcion :
    vigente.senadoresDe .provincia = some 4 ∧
    vigente.senadoresDe (.isla .mallorca) = some 3 ∧
    vigente.senadoresDe (.isla .ibiza) = some 1 ∧
    vigente.senadoresDe (.isla .formentera) = some 1 ∧
    vigente.senadoresDe (.poblacion .ceuta) = some 2 ∧
    vigente.senadoresDe (.poblacion .melilla) = some 2 := by decide

/-- Toda isla que nombra el tipo `Isla` es circunscripción en el texto
vigente. -/
theorem toda_isla_es_circunscripcion (i : Isla) :
    (vigente.senadoresDe (.isla i)).isSome = true := by cases i <;> decide

/-- Las islas eligen 17 Senadores: 9 las tres mayores y 8 las otras ocho. -/
theorem senadores_insulares_vigente : vigente.senadoresInsulares = 17 := by decide

/-- Los Senadores de elección directa son cuatro por provincia no insular más
21 (17 de las islas y 4 de Ceuta y Melilla). -/
theorem senadoresElectos_vigente (n : Nat) : vigente.senadoresElectos n = n * 4 + 21 := by
  simp [Reglas.senadoresElectos, Reglas.senadoresInsulares, vigente]

/-- Con 47 provincias no insulares, 209 Senadores de elección directa. -/
theorem senadores_electos_47 : vigente.senadoresElectos 47 = 209 := by decide

/-- Más provincias nunca dan menos Senadores electos. -/
theorem senadoresElectos_mono (r : Reglas) {a b : Nat} (h : a ≤ b) :
    r.senadoresElectos a ≤ r.senadoresElectos b := by
  have := Nat.mul_le_mul_right r.senadoresPorProvincia h
  simp only [Reglas.senadoresElectos]
  omega

/-- Toda Comunidad Autónoma designa al menos los Senadores fijos. -/
theorem senadoresDesignados_ge_fijos (r : Reglas) (h : Nat) :
    r.senadoresFijosCA ≤ r.senadoresDesignados h := by
  simp [Reglas.senadoresDesignados]

/-- Más habitantes nunca dan menos Senadores designados. -/
theorem senadoresDesignados_mono (r : Reglas) {a b : Nat} (h : a ≤ b) :
    r.senadoresDesignados a ≤ r.senadoresDesignados b := by
  have := Nat.div_le_div_right (c := r.habitantesPorSenadorAdicional) h
  simp only [Reglas.senadoresDesignados]
  omega

/-- Con el texto vigente, una Comunidad designa `1 + k` Senadores exactamente
cuando tiene entre `k` millones y `k + 1` millones de habitantes, sin llegar a
estos. -/
theorem senadoresDesignados_vigente (h k : Nat) :
    vigente.senadoresDesignados h = 1 + k ↔
      k * 1000000 ≤ h ∧ h < (k + 1) * 1000000 := by
  simp only [Reglas.senadoresDesignados, vigente]
  omega

/-- Millón completo: 999 999 habitantes dan un Senador, un millón da dos y
ocho millones y medio dan nueve. -/
example : vigente.senadoresDesignados 999999 = 1 ∧
    vigente.senadoresDesignados 1000000 = 2 ∧
    vigente.senadoresDesignados 8500000 = 9 := by decide

/-- Composición total con 47 provincias no insulares y tres Comunidades de
medio millón, dos millones y siete millones y medio de habitantes:
209 + 1 + 3 + 8. -/
example : vigente.senadoresTotales 47 [500000, 2000000, 7500000] = 221 := by decide

/-- Designa la Asamblea legislativa si existe y, en su defecto, el órgano
colegiado superior. -/
theorem designante_vigente :
    vigente.designante (fun _ => true) = some .asambleaLegislativa ∧
    vigente.designante (· == .organoColegiadoSuperior) = some .organoColegiadoSuperior := by
  decide

/-- Una Comunidad de 3,2 millones de habitantes designa cuatro Senadores. Con
grupos de 60, 40 y 10 miembros, repartirlos 2, 2 y 0 asegura la representación
proporcional; dárselos todos al grupo mayor, no. Tampoco vale designar tres,
ni que designe el órgano colegiado superior si existe Asamblea. -/
example :
    vigente.designacionValida (fun _ => true)
      ⟨3200000, .asambleaLegislativa, [⟨60, 2⟩, ⟨40, 2⟩, ⟨10, 0⟩]⟩ = true ∧
    vigente.designacionValida (fun _ => true)
      ⟨3200000, .asambleaLegislativa, [⟨60, 4⟩, ⟨40, 0⟩, ⟨10, 0⟩]⟩ = false ∧
    vigente.designacionValida (fun _ => true)
      ⟨3200000, .asambleaLegislativa, [⟨60, 2⟩, ⟨40, 1⟩, ⟨10, 0⟩]⟩ = false ∧
    vigente.designacionValida (fun _ => true)
      ⟨3200000, .organoColegiadoSuperior, [⟨60, 2⟩, ⟨40, 2⟩, ⟨10, 0⟩]⟩ = false := by decide

/-- Con cualesquiera reglas, una designación válida designa exactamente los
Senadores que corresponden a la población de la Comunidad. -/
theorem designacionValida_numero (r : Reglas) (existe : Designante → Bool) (d : Designacion)
    (h : r.designacionValida existe d) :
    (d.grupos.map (·.senadores)).sum = r.senadoresDesignados d.habitantes := by
  simp only [Reglas.designacionValida, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.2

/-! ### Arts. 70 y 71 -/

/-- Un Magistrado en activo incurre en causa; un Ministro no, aunque sea alto
cargo de la Administración del Estado; un alto cargo que no es miembro del
Gobierno, sí. -/
theorem causas_vigentes :
    vigente.incursoEnCausa [.magistradoJuezFiscalEnActivo] = true ∧
    vigente.incursoEnCausa [.altoCargoAdministracionEstado, .miembroGobierno] = false ∧
    vigente.incursoEnCausa [.miembroGobierno] = false ∧
    vigente.incursoEnCausa [.altoCargoAdministracionEstado] = true := by decide

/-- La excepción de los miembros del Gobierno solo alcanza a la letra b: un
Ministro que además fuera militar en activo incurre en causa. -/
example : vigente.incursoEnCausa [.miembroGobierno, .militarOPoliciaEnActivo] = true := by
  decide

/-- Una ley electoral que omite una de las causas del art. 70.1 no es
conforme; la que las comprende todas, sí; y la que además alcanza a los
miembros del Gobierno no respeta la excepción de la letra b. -/
example :
    vigente.leyElectoralConforme [.componenteTribunalConstitucional,
      .altoCargoAdministracionEstado, .defensorDelPueblo, .magistradoJuezFiscalEnActivo,
      .militarOPoliciaEnActivo] = false ∧
    vigente.leyElectoralConforme [.componenteTribunalConstitucional,
      .altoCargoAdministracionEstado, .defensorDelPueblo, .magistradoJuezFiscalEnActivo,
      .militarOPoliciaEnActivo, .miembroJuntaElectoral] = true ∧
    vigente.leyElectoralConforme [.componenteTribunalConstitucional,
      .altoCargoAdministracionEstado, .defensorDelPueblo, .magistradoJuezFiscalEnActivo,
      .militarOPoliciaEnActivo, .miembroJuntaElectoral, .miembroGobierno] = false := by decide

/-- Con el texto vigente, ninguna ley electoral conforme hace causa de la
condición de miembro del Gobierno. -/
theorem leyElectoralConforme_excepcion (causas : List Cargo)
    (h : vigente.leyElectoralConforme causas) : causas.contains .miembroGobierno = false := by
  simp only [Reglas.leyElectoralConforme, Bool.and_eq_true] at h
  simpa [Reglas.exceptuados, vigente] using h.2

/-- En las causas contra Diputados y Senadores es competente la Sala de lo
Penal del Tribunal Supremo: no otra Sala del mismo Tribunal ni otro órgano. -/
theorem fuero_vigente :
    vigente.competenteEnCausa .tribunalSupremo .penal = true ∧
    vigente.competenteEnCausa .tribunalSupremo .otra = false ∧
    vigente.competenteEnCausa .juecesYTribunales .penal = false ∧
    vigente.competenteEnCausa .tribunalConstitucional .penal = false := by decide

/-- Durante el mandato, la detención exige flagrante delito y el
procesamiento exige autorización de la Cámara. Fuera del mandato no rigen. -/
theorem inmunidad_vigente (flagrante autorizado : Bool) :
    vigente.puedeSerDetenido true flagrante = flagrante ∧
    vigente.puedeSerProcesado true autorizado = autorizado ∧
    vigente.puedeSerDetenido false flagrante = true ∧
    vigente.puedeSerProcesado false autorizado = true := by
  cases flagrante <;> cases autorizado <;> decide

/-- La inviolabilidad cubre solo las opiniones manifestadas en el ejercicio
de las funciones. -/
theorem inviolabilidad_vigente :
    vigente.respondePorOpinion true = false ∧ vigente.respondePorOpinion false = true := by
  decide

/-! ### Arts. 72 y 73 -/

/-- El Estatuto del Personal exige a las dos Cámaras; el Reglamento de una
Cámara solo a ella. -/
theorem autonomia_vigente :
    vigente.decisionAutonoma .estatutoPersonalCortes .congreso true false = false ∧
    vigente.decisionAutonoma .estatutoPersonalCortes .congreso true true = true ∧
    vigente.decisionAutonoma .reglamentoPropio .senado false true = true := by decide

/-- El Reglamento de una Cámara de 350 miembros se aprueba con 176 votos y no
con 175, aunque sean más que los votos en contra. -/
example : vigente.reglamentoAprobado ⟨350, 350, 176, 174⟩ = true ∧
    vigente.reglamentoAprobado ⟨350, 300, 175, 125⟩ = false := by decide

/-- Meses de período ordinario en el texto vigente: nueve. Enero, julio y
agosto quedan fuera. -/
theorem meses_ordinarios_vigente :
    vigente.mesesOrdinarios = [2, 3, 4, 5, 6, 9, 10, 11, 12] := by decide

/-- Los períodos vigentes no se solapan: ningún mes cae en dos. -/
theorem periodos_disjuntos (mes : Nat) :
    ¬ ((⟨9, 12⟩ : Periodo).contiene mes = true ∧ (⟨2, 6⟩ : Periodo).contiene mes = true) := by
  simp [Periodo.contiene]
  omega

/-- Pueden pedir sesión extraordinaria el Gobierno y la Diputación
Permanente; no el Rey. En un Congreso de 350 la piden 176 Diputados y no
175. -/
theorem peticion_extraordinaria_vigente :
    vigente.puedePedirExtraordinaria (.organo .gobierno) = true ∧
    vigente.puedePedirExtraordinaria (.organo .diputacionPermanente) = true ∧
    vigente.puedePedirExtraordinaria (.organo .rey) = false ∧
    vigente.puedePedirExtraordinaria (.miembros 176 350) = true ∧
    vigente.puedePedirExtraordinaria (.miembros 175 350) = false := by decide

/-- Con el texto vigente, la petición de miembros de una Cámara vale
exactamente cuando la firman más de la mitad. -/
theorem peticion_miembros_vigente (f m : Nat) :
    vigente.puedePedirExtraordinaria (.miembros f m) = true ↔ 2 * f > m := by
  simp [Reglas.puedePedirExtraordinaria, vigente]

/-- Sin orden del día determinado no hay sesión extraordinaria válida, la
pida quien la pida. -/
theorem extraordinaria_sin_orden_del_dia (p : Peticionario) :
    vigente.extraordinariaValida p false = false := by
  simp [Reglas.extraordinariaValida, vigente]

/-! ### Art. 74 -/

/-- La autorización de tratados (art. 94.1) se inicia en el Congreso; los
acuerdos de cooperación (art. 145.2) y el Fondo de Compensación (art. 158.2),
en el Senado. Otras decisiones no siguen el art. 74.2. -/
theorem inicia74_vigente :
    vigente.inicia74 (art 94 1) = some .congreso ∧
    vigente.inicia74 (art 145 2) = some .senado ∧
    vigente.inicia74 (art 158 2) = some .senado ∧
    vigente.inicia74 (art 94 2) = none := by decide

/-- Con el texto vigente, ninguna decisión del art. 74.2 se adopta sin una
votación favorable del Congreso: la inicial, la del texto de la Comisión
Mixta o la final por mayoría absoluta. -/
theorem aprobada74_congreso (t : Tramite74) (h : vigente.aprobada74 t) :
    Mayoria.simple.alcanzada t.inicial.congreso ∨
    (∃ c, t.comision = some c ∧ Mayoria.simple.alcanzada c.texto.congreso) ∨
    (∃ v, t.congresoFinal = some v ∧ Mayoria.absoluta.alcanzada v) := by
  simp only [Reglas.aprobada74, Reglas.acuerdo74, vigente, Bool.and_eq_true,
    Bool.or_eq_true] at h
  rcases h.2 with h | h
  · exact .inl h.1
  · cases hc : t.comision with
    | none => simp [hc] at h
    | some c =>
      simp only [hc, Bool.and_eq_true, Bool.or_eq_true] at h
      rcases h.2 with h | h
      · exact .inr (.inl ⟨c, rfl, h.1⟩)
      · cases hv : t.congresoFinal with
        | none => simp [hv] at h
        | some v => simp only [hv] at h; exact .inr (.inr ⟨v, rfl, h⟩)

/-- Sin Comisión Mixta, con cualesquiera reglas, la decisión solo se adopta
por acuerdo de las dos Cámaras en la votación inicial. -/
theorem aprobada74_sin_comision (r : Reglas) (t : Tramite74) (hc : t.comision = none)
    (h : r.aprobada74 t) : r.acuerdo74 t.inicial = true := by
  simp only [Reglas.aprobada74, hc, Bool.and_eq_true, Bool.or_eq_true] at h
  rcases h.2 with h | h
  · exact h
  · cases h

/-- Una decisión iniciada por la Cámara que no corresponde no se adopta. -/
theorem aprobada74_iniciativa (r : Reglas) (t : Tramite74) (h : r.aprobada74 t) :
    r.inicia74 t.decision = some t.iniciadaPor := by
  simp only [Reglas.aprobada74, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1

/-- El Senado no puede bloquear: rechazados el texto inicial y el de la
Comisión Mixta en el Senado, el Congreso decide por mayoría absoluta. Sin la
Comisión, con una Comisión no paritaria o con una Comisión vacía, la misma
votación no basta. -/
example :
    vigente.aprobada74
      { decision := art 94 1, iniciadaPor := .congreso
        inicial := ⟨⟨350, 350, 180, 170⟩, ⟨266, 266, 120, 146⟩⟩
        comision := some ⟨7, 7, ⟨⟨350, 350, 180, 170⟩, ⟨266, 266, 120, 146⟩⟩⟩
        congresoFinal := some ⟨350, 350, 176, 174⟩ } = true ∧
    vigente.aprobada74
      { decision := art 94 1, iniciadaPor := .congreso
        inicial := ⟨⟨350, 350, 180, 170⟩, ⟨266, 266, 120, 146⟩⟩
        congresoFinal := some ⟨350, 350, 176, 174⟩ } = false ∧
    vigente.aprobada74
      { decision := art 94 1, iniciadaPor := .congreso
        inicial := ⟨⟨350, 350, 180, 170⟩, ⟨266, 266, 120, 146⟩⟩
        comision := some ⟨8, 6, ⟨⟨350, 350, 180, 170⟩, ⟨266, 266, 120, 146⟩⟩⟩
        congresoFinal := some ⟨350, 350, 176, 174⟩ } = false ∧
    vigente.aprobada74
      { decision := art 94 1, iniciadaPor := .congreso
        inicial := ⟨⟨350, 350, 180, 170⟩, ⟨266, 266, 120, 146⟩⟩
        comision := some ⟨0, 0, ⟨⟨350, 350, 180, 170⟩, ⟨266, 266, 120, 146⟩⟩⟩
        congresoFinal := some ⟨350, 350, 176, 174⟩ } = false := by decide

/-- Con cualesquiera reglas, una Comisión Mixta válida tiene al menos un
Diputado y un Senador. -/
theorem comisionValida_no_vacia (r : Reglas) (c : ComisionMixta) (h : r.comisionValida c) :
    1 ≤ c.diputados ∧ 1 ≤ c.senadores := by
  simp only [Reglas.comisionValida, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-! ### Arts. 75 a 78 -/

/-- Las cinco materias del art. 75.3 no son delegables; una ley ordinaria,
sí. -/
theorem delegacion_vigente :
    vigente.delegable [.ordinaria] = true ∧
    vigente.delegable [.reformaConstitucional] = false ∧
    vigente.delegable [.cuestionesInternacionales] = false ∧
    vigente.delegable [.leyOrganica] = false ∧
    vigente.delegable [.leyDeBases] = false ∧
    vigente.delegable [.presupuestosGenerales] = false := by decide

/-- Añadir materias a un texto nunca lo vuelve delegable, con cualesquiera
reglas. -/
theorem delegable_append (r : Reglas) (a b : List Materia) (h : r.delegable (a ++ b)) :
    r.delegable a = true := by
  simp only [Reglas.delegable, List.any_append, Bool.and_eq_true, Bool.not_eq_true',
    Bool.or_eq_false_iff] at *
  exact ⟨h.1, h.2.1⟩

/-- Si el Pleno recaba el texto, la Comisión no lo aprueba, sea cual sea la
materia. -/
theorem avocacion_vigente (k : ClaseComision) (ms : List Materia) (delegado : Bool) :
    vigente.apruebaComision k ms delegado true = false := by
  simp [Reglas.apruebaComision, vigente]

/-- Solo una Comisión Legislativa Permanente aprueba leyes por delegación:
con la misma delegación sobre una ley ordinaria, una Comisión de
investigación, una Comisión Mixta u otra Comisión no la aprueban. -/
theorem delegacion_solo_legislativa_permanente (k : ClaseComision) :
    vigente.apruebaComision k [.ordinaria] true false = true ↔ k = .legislativaPermanente := by
  cases k <;> decide

/-- Las conclusiones de una Comisión de investigación no vinculan a los
Tribunales ni afectan a las resoluciones judiciales, las contradigan o no. -/
theorem investigacion_y_jurisdiccion (contradicha : Bool) :
    vigente.tribunalVinculado = false ∧
    vigente.resolucionJudicialSubsiste contradicha = true := by
  cases contradicha <;> decide

/-- Una petición colectiva por escrito es admisible; la que presenta
directamente una manifestación no lo es aunque vaya por escrito. -/
theorem peticiones_vigente :
    vigente.peticionAdmisible ⟨true, true, false⟩ = true ∧
    vigente.peticionAdmisible ⟨false, true, false⟩ = true ∧
    vigente.peticionAdmisible ⟨true, true, true⟩ = false ∧
    vigente.peticionAdmisible ⟨false, false, false⟩ = false := by decide

/-- Una Diputación Permanente válida tiene al menos el mínimo de miembros,
con cualesquiera reglas. -/
theorem diputacionValida_minimo (r : Reglas) (gs : List GrupoEnDiputacion)
    (h : r.diputacionValida gs) :
    r.minDiputacionPermanente ≤ (gs.map (·.puestos)).sum := by
  simp only [Reglas.diputacionValida, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-- 21 puestos repartidos 10, 8 y 3 entre grupos de 170, 140 y 40 valen; 20
puestos no, ni dar más puestos al grupo menor. Entre dos grupos iguales, 21 y
0 no es proporción; 11 y 10, sí. -/
example :
    vigente.diputacionValida [⟨170, 10⟩, ⟨140, 8⟩, ⟨40, 3⟩] = true ∧
    vigente.diputacionValida [⟨170, 10⟩, ⟨140, 8⟩, ⟨40, 2⟩] = false ∧
    vigente.diputacionValida [⟨170, 8⟩, ⟨140, 10⟩, ⟨40, 3⟩] = false ∧
    vigente.diputacionValida [⟨175, 21⟩, ⟨175, 0⟩] = false ∧
    vigente.diputacionValida [⟨175, 11⟩, ⟨175, 10⟩] = true := by decide

/-- Con cualesquiera reglas que exijan la proporción, en una Diputación
Permanente válida dos grupos de igual tamaño no difieren en más del doble de
la tolerancia. -/
theorem diputacionValida_grupos_iguales (r : Reglas) (gs : List GrupoEnDiputacion)
    (hprop : r.diputacionProporcional = true) (h : r.diputacionValida gs)
    (a b : GrupoEnDiputacion) (ha : a ∈ gs) (hb : b ∈ gs) (hw : a.miembros = b.miembros)
    (hp : 0 < (gs.map (·.miembros)).sum) :
    a.puestos ≤ b.puestos + 2 * r.toleranciaProporcion := by
  simp only [Reglas.diputacionValida, hprop, Bool.and_eq_true, Bool.not_true,
    Bool.false_or] at h
  have hpeso : pesoTotal (gs.map fun g => (g.miembros, g.puestos)) =
      (gs.map (·.miembros)).sum := by
    simp [pesoTotal, List.map_map, Function.comp_def]
  exact enProporcion_pesos_iguales r.toleranciaProporcion _ h.2.2
    (a.miembros, a.puestos) (b.miembros, b.puestos)
    (List.mem_map.2 ⟨a, ha, rfl⟩) (List.mem_map.2 ⟨b, hb, rfl⟩) hw (hpeso ▸ hp)

/-- La Diputación Permanente asume las facultades de los arts. 86 y 116 solo
con la Cámara disuelta o con el mandato expirado. -/
theorem facultades_86_116 (s : SituacionCamara) :
    (vigente.diputacionPuede .facultadesArt86 s = true ↔
      s = .disuelta ∨ s = .mandatoExpirado) ∧
    (vigente.diputacionPuede .facultadesArt116 s = true ↔
      s = .disuelta ∨ s = .mandatoExpirado) := by
  cases s <;> decide

/-- Con la Cámara reunida, la Diputación Permanente no vela por sus poderes
ni asume sus facultades: solo conserva la petición del art. 73. -/
theorem diputacion_camara_reunida (f : FuncionDiputacion) :
    vigente.diputacionPuede f .reunida = true ↔ f = .pedirSesionExtraordinaria := by
  cases f <;> decide

/-- Nunca hay vacío: disuelta la Cámara o expirado el mandato, la Diputación
sigue en funciones mientras no se constituyan las nuevas Cortes, y cesa
entonces. -/
theorem diputacion_continuidad :
    vigente.diputacionEnFunciones .disuelta false = true ∧
    vigente.diputacionEnFunciones .mandatoExpirado false = true ∧
    vigente.diputacionEnFunciones .disuelta true = false ∧
    vigente.diputacionEnFunciones .mandatoExpirado true = false := by decide

/-! ### Arts. 79 y 80 -/

/-- Con el texto vigente hay quórum exactamente cuando asiste más de la mitad
de los miembros. -/
theorem hayQuorum_vigente (v : Votacion) :
    vigente.hayQuorum v = true ↔ 2 * v.presentes > v.miembros := by
  simp [Reglas.hayQuorum, Votacion.hayQuorum, vigente]

/-- Con el texto vigente, una votación puede producir acuerdo exactamente
cuando es coherente y asiste más de la mitad de los miembros. -/
theorem valida_vigente (v : Votacion) :
    v.valida vigente.quorum = true ↔ v.coherente ∧ 2 * v.presentes > v.miembros := by
  simp [Votacion.valida, Votacion.hayQuorum, vigente]

/-- El quórum de las reglas es el de `Base`: con cualesquiera reglas, todo
acuerdo válido se adoptó sobre una votación `Votacion.valida` para la
fracción `quorum`. -/
theorem acuerdoValido_valida (r : Reglas) (b : Bool) (v : Votacion)
    (e : Option MayoriaEspecial) (h : r.acuerdoValido b v e) : v.valida r.quorum = true := by
  simp only [Reglas.acuerdoValido, Reglas.acuerdoCon, Bool.and_eq_true] at h
  exact h.1.2

/-- Todo acuerdo válido, cualquiera que sea la mayoría que lo rija, se adoptó
en reunión reglamentaria y con más de la mitad de los miembros presentes. -/
theorem acuerdoValido_quorum (b : Bool) (v : Votacion) (e : Option MayoriaEspecial)
    (h : vigente.acuerdoValido b v e) : b = true ∧ 2 * v.presentes > v.miembros := by
  have hv := (valida_vigente v).1 (acuerdoValido_valida vigente b v e h)
  simp only [Reglas.acuerdoValido, Reglas.acuerdoCon, Bool.and_eq_true] at h
  refine ⟨?_, hv.2⟩
  simpa [vigente] using h.1.1

/-- Regla general vigente: reunión reglamentaria, votación coherente, más de
la mitad de los miembros presentes y más votos a favor que en contra. -/
theorem acuerdoValido_general (v : Votacion) :
    vigente.acuerdoValido true v = true ↔
      v.coherente ∧ 2 * v.presentes > v.miembros ∧ v.aFavor > v.enContra := by
  have hr : (!vigente.exigeReunionReglamentaria || true) = true := by decide
  have hm : vigente.mayoriaAplicable none = .simple := by decide
  simp only [Reglas.acuerdoValido, Reglas.acuerdoCon, hr, hm, Bool.and_eq_true, true_and,
    valida_vigente, Mayoria.alcanzada_simple, and_assoc]

/-- Si nadie se abstiene, un acuerdo válido por la regla general reúne más de
la cuarta parte de los miembros de la Cámara. -/
theorem acuerdoValido_sin_abstenciones (v : Votacion)
    (hs : v.aFavor + v.enContra = v.presentes) (h : vigente.acuerdoValido true v) :
    4 * v.aFavor > v.miembros := by
  obtain ⟨_, h1, h2⟩ := (acuerdoValido_general v).1 h
  omega

/-- Con el quórum mínimo y sin votos en contra, un solo voto a favor basta,
cualquiera que sea el tamaño de la Cámara: la abstención no cuenta como voto
en contra. -/
theorem acuerdoValido_quorum_minimo (n : Nat) (hn : 0 < n) :
    vigente.acuerdoValido true ⟨n, n / 2 + 1, 1, 0⟩ = true := by
  rw [acuerdoValido_general]
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩ <;> simp only [] <;> omega

/-- Constancia de la lectura del art. 79.2 que hace `Base`: en un Congreso de
350, con el quórum justo de 176 presentes, un voto a favor, ninguno en contra
y 175 abstenciones, el acuerdo es válido, aunque el voto a favor no llega a
la mitad de los presentes. Con un voto en contra más, no lo es. -/
theorem acuerdoValido_abstencion_del_quorum :
    vigente.acuerdoValido true ⟨350, 176, 1, 0⟩ = true ∧
    ¬ (2 * 1 > 176) ∧
    vigente.acuerdoValido true ⟨350, 176, 1, 1⟩ = false := by decide

/-- Una votación incoherente no produce acuerdo: más votos que presentes, o
más presentes que miembros. -/
example :
    vigente.acuerdoValido true ⟨350, 176, 200, 0⟩ = false ∧
    vigente.acuerdoValido true ⟨350, 400, 300, 0⟩ = false := by decide

/-- Con una mayoría absoluta impuesta por la Constitución o por ley orgánica,
el acuerdo de una votación coherente vale exactamente cuando los votos a
favor superan la mitad de los miembros: el quórum queda implicado. -/
theorem acuerdoValido_absoluta (v : Votacion) (hc : v.coherente) (f : Norma)
    (hf : f = .constitucion ∨ f = .leyOrganica) :
    vigente.acuerdoValido true v (some ⟨f, .absoluta, false⟩) = true ↔
      2 * v.aFavor > v.miembros := by
  have hadm : vigente.especialAdmitida ⟨f, .absoluta, false⟩ = true := by
    rcases hf with rfl | rfl <;> decide
  have hr : (!vigente.exigeReunionReglamentaria || true) = true := by decide
  simp only [Reglas.acuerdoValido, Reglas.acuerdoCon, Reglas.mayoriaAplicable, hadm, ite_true,
    hr, Bool.and_eq_true, true_and, valida_vigente, Mayoria.alcanzada_absoluta]
  obtain ⟨h1, h2⟩ := hc
  constructor
  · exact fun h => h.2
  · intro h; exact ⟨⟨⟨h1, h2⟩, by omega⟩, h⟩

/-- Un Reglamento no puede imponer mayoría especial a un acuerdo que no sea
elección de personas: rige la general. Para elegir personas, sí. -/
theorem especial_de_reglamento :
    vigente.mayoriaAplicable (some ⟨.reglamentoParlamentario, .absoluta, false⟩) = .simple ∧
    vigente.mayoriaAplicable (some ⟨.reglamentoParlamentario, .absoluta, true⟩) = .absoluta ∧
    vigente.mayoriaAplicable (some ⟨.leyOrdinaria, .absoluta, false⟩) = .simple ∧
    vigente.mayoriaAplicable (some ⟨.leyOrganica, .tresQuintos, false⟩) = .tresQuintos := by
  decide

/-- En un Congreso de 350: con 176 presentes, 89 votos contra 87 valen; con
175 presentes no hay quórum; y con 176 presentes y 174 abstenciones valen 2
votos contra ninguno. -/
example :
    vigente.acuerdoValido true ⟨350, 176, 89, 87⟩ = true ∧
    vigente.acuerdoValido true ⟨350, 175, 175, 0⟩ = false ∧
    vigente.acuerdoValido true ⟨350, 176, 2, 0⟩ = true ∧
    vigente.acuerdoValido false ⟨350, 350, 350, 0⟩ = false := by decide

/-- El voto delegado no cuenta. -/
theorem voto_delegado : vigente.votoValido false = false := by decide

/-- La sesión plenaria es pública salvo acuerdo de la Cámara por mayoría
absoluta o con arreglo al Reglamento. Sin acuerdo es pública. Por la vía
propia cierran 176 votos de 350 y no 175. Por la vía del Reglamento hace
falta que el acuerdo sea conforme a él y que la Cámara lo adopte: no basta
la previsión reglamentaria con una votación perdida, ni una votación ganada
sin previsión reglamentaria. -/
theorem publicidad_vigente :
    vigente.sesionPublica none = true ∧
    vigente.sesionPublica (some ⟨.mayoriaPropia, true, ⟨350, 350, 176, 174⟩, false⟩) = false ∧
    vigente.sesionPublica (some ⟨.mayoriaPropia, true, ⟨350, 300, 175, 125⟩, false⟩) = true ∧
    vigente.sesionPublica (some ⟨.reglamento, true, ⟨350, 300, 175, 125⟩, true⟩) = false ∧
    vigente.sesionPublica (some ⟨.reglamento, true, ⟨350, 300, 125, 175⟩, true⟩) = true ∧
    vigente.sesionPublica (some ⟨.reglamento, true, ⟨350, 300, 175, 125⟩, false⟩) = true ∧
    vigente.sesionPublica (some ⟨.reglamento, false, ⟨350, 300, 175, 125⟩, true⟩) = true := by
  decide

/-- Con cualesquiera reglas que declaren públicos los Plenos, sin acuerdo en
contrario la sesión es pública: el Reglamento no la cierra por sí solo. -/
theorem sesionPublica_sin_acuerdo (r : Reglas) (h : r.plenosPublicos = true) :
    r.sesionPublica none = true := by
  simp [Reglas.sesionPublica, h]

/-- Con cualesquiera reglas que declaren públicos los Plenos, una sesión no
pública tiene detrás un acuerdo en contrario válido, y por tanto una votación
con quórum de la Cámara, sea cual sea su base. -/
theorem sesion_no_publica_exige_acuerdo (r : Reglas) (h : r.plenosPublicos = true)
    (a : Option AcuerdoEnContrario) (hs : r.sesionPublica a = false) :
    ∃ x, a = some x ∧ r.acuerdoEnContrarioValido x = true ∧
      x.votacion.valida r.quorum = true := by
  cases a with
  | none => simp [Reglas.sesionPublica, h] at hs
  | some x =>
    have hx : r.acuerdoEnContrarioValido x = true := by
      simpa [Reglas.sesionPublica, h] using hs
    refine ⟨x, rfl, hx, ?_⟩
    unfold Reglas.acuerdoEnContrarioValido at hx
    split at hx
    · simp only [Reglas.acuerdoCon, Bool.and_eq_true] at hx
      exact hx.1.2
    · simp only [Bool.and_eq_true] at hx
      exact acuerdoValido_valida r _ _ _ hx.2

/-! ## Invariantes -/

/-- ¿No tiene la lista elementos repetidos? -/
def sinRepetidos {α : Type} [BEq α] (l : List α) : Bool := l.all fun x => l.count x == 1

/-- Propiedades del Capítulo que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "bicameralidad"
    descripcion := "Las Cortes Generales las forman el Congreso y el Senado, sin repetir."
    articulos := [art 66 1]
    vale := fun r => r.esCamara .congreso && r.esCamara .senado && sinRepetidos r.camaras },
  { nombre := "nadie_en_las_dos_camaras"
    descripcion := "Nadie puede ser a la vez Diputado y Senador."
    articulos := [art 67 1]
    vale := fun r => r.incompatibles .diputado .senador },
  { nombre := "congreso_rango_coherente"
    descripcion := "El mínimo de Diputados es positivo y no supera el máximo."
    articulos := [art 68 1]
    vale := fun r => 0 < r.minDiputados && r.minDiputados ≤ r.maxDiputados },
  { nombre := "poblaciones_caben_en_el_congreso"
    descripcion := "Los Diputados de Ceuta y Melilla caben en el máximo del Congreso."
    articulos := [art 68 1, art 68 2]
    vale := fun r =>
      r.poblacionesCongreso.length * r.diputadosPorPoblacion ≤ r.maxDiputados &&
      sinRepetidos r.poblacionesCongreso },
  { nombre := "ventana_electoral_no_vacia"
    descripcion := "El plazo mínimo para las elecciones no supera el máximo."
    articulos := [art 68 6]
    vale := fun r => r.eleccionesDesde.cantidad ≤ r.eleccionesHasta.cantidad },
  { nombre := "convocatoria_congreso_posible"
    descripcion := "El plazo para reunir al Congreso electo es de al menos un día."
    articulos := [art 68 6]
    vale := fun r => 0 < r.convocatoriaCongresoElecto.cantidad },
  { nombre := "proporcion_alcanzable"
    descripcion := "La tolerancia de los repartos en proporción es de al menos un puesto."
    articulos := [art 68 2, art 69 5, art 78 1]
    vale := fun r => 0 < r.toleranciaProporcion },
  { nombre := "plazos_electorales_en_dias"
    descripcion := "Los tres plazos del art. 68.6 se expresan en días."
    articulos := [art 68 6]
    vale := fun r => r.eleccionesDesde.unidad == .dias && r.eleccionesHasta.unidad == .dias &&
      r.convocatoriaCongresoElecto.unidad == .dias },
  { nombre := "mandatos_en_anios"
    descripcion := "Los mandatos de Congreso y Senado son positivos y se expresan en años."
    articulos := [art 68 4, art 69 6]
    vale := fun r => r.mandatoCongreso.unidad == .anios && 0 < r.mandatoCongreso.cantidad &&
      r.mandatoSenado.unidad == .anios && 0 < r.mandatoSenado.cantidad },
  { nombre := "islas_sin_solape"
    descripcion := "Ninguna isla es a la vez mayor y menor ni aparece dos veces."
    articulos := [art 69 3]
    vale := fun r => sinRepetidos (r.islasMayores ++ r.islasMenores) },
  { nombre := "isla_mayor_no_menos_que_menor"
    descripcion := "Una isla mayor no elige menos Senadores que una menor."
    articulos := [art 69 3]
    vale := fun r => r.senadoresIslaMenor ≤ r.senadoresIslaMayor },
  { nombre := "poblaciones_en_ambas_camaras"
    descripcion := "Las poblaciones con Diputado propio son las que eligen Senadores."
    articulos := [art 68 2, art 69 4]
    vale := fun r => r.poblacionesCongreso.all r.poblacionesSenado.contains &&
      r.poblacionesSenado.all r.poblacionesCongreso.contains &&
      sinRepetidos r.poblacionesSenado },
  { nombre := "tramo_de_habitantes_positivo"
    descripcion := "El tramo de habitantes que da un Senador adicional es positivo."
    articulos := [art 69 5]
    vale := fun r => 0 < r.habitantesPorSenadorAdicional },
  { nombre := "designacion_con_organo"
    descripcion := "Algún órgano designa a los Senadores autonómicos."
    articulos := [art 69 5]
    vale := fun r => !r.designantes.isEmpty },
  { nombre := "excepciones_sobre_causas"
    descripcion := "Toda excepción de inelegibilidad se refiere a una causa de la lista."
    articulos := [art 70 1]
    vale := fun r => r.excepcionesInelegibilidad.all fun (c, e) =>
      r.inelegibles.contains c && !r.inelegibles.contains e },
  { nombre := "investigacion_respeta_jurisdiccion"
    descripcion := "Las conclusiones de una Comisión de investigación no vinculan a los Tribunales ni afectan a las resoluciones judiciales."
    articulos := [art 76 1]
    vale := fun r => !r.tribunalVinculado && r.resolucionJudicialSubsiste true },
  { nombre := "comun_acuerdo_dentro_de_la_autonomia"
    descripcion := "Lo que se regula de común acuerdo es un ámbito de autonomía."
    articulos := [art 72 1]
    vale := fun r => r.deComunAcuerdo.all r.autonomias.contains },
  { nombre := "mayorias_alcanzables"
    descripcion := "Las mayorías del Capítulo son alcanzables en un Congreso mínimo."
    articulos := [art 68 1, art 72 1, art 72 2, art 73 2, art 74 2, art 79 2, art 80]
    vale := fun r => [r.mayoriaReglamento, r.mayoriaReglamentoCortes,
      r.mayoriaPeticionExtraordinaria, r.mayoriaDecision74, r.mayoriaCongresoFinal74,
      r.mayoriaGeneral, r.mayoriaSesionSecreta].all (·.alcanzable r.minDiputados) },
  { nombre := "periodos_validos_y_disjuntos"
    descripcion := "Los períodos ordinarios son meses del año, no se solapan y dejan meses fuera."
    articulos := [art 73 1]
    vale := fun r =>
      r.periodos.all (fun p => 1 ≤ p.inicio && p.inicio ≤ p.fin && p.fin ≤ 12) &&
      ((List.range 12).map (· + 1)).all (fun m => r.periodos.countP (·.contiene m) ≤ 1) &&
      r.mesesOrdinarios.length < 12 },
  { nombre := "diputacion_pide_extraordinaria"
    descripcion := "La Diputación Permanente pide sesión extraordinaria según los arts. 73.2 y 78.2 a la vez."
    articulos := [art 73 2, art 78 2]
    vale := fun r => r.peticionariosExtraordinaria.contains .diputacionPermanente ==
      r.diputacionPuede .pedirSesionExtraordinaria .noReunida },
  { nombre := "decisiones74_una_camara"
    descripcion := "Cada decisión del art. 74.2 la inicia una sola Cámara, que existe."
    articulos := [art 74 2, art 66 1]
    vale := fun r => sinRepetidos (r.decisiones74.map (·.1)) &&
      r.decisiones74.all (r.esCamara ·.2) },
  { nombre := "congreso_desbloquea_74"
    descripcion := "La decisión final del Congreso pide al menos mayoría absoluta."
    articulos := [art 74 2]
    vale := fun r => r.mayoriaCongresoFinal74.exigeAlMenos .absoluta },
  { nombre := "preside_una_camara_existente"
    descripcion := "Preside las sesiones conjuntas el Presidente de una Cámara de las Cortes."
    articulos := [art 72 2, art 66 1]
    vale := fun r => r.esCamara r.presideSesionConjunta },
  { nombre := "diputacion_cabe_en_la_camara"
    descripcion := "El mínimo de la Diputación Permanente cabe en un Congreso mínimo."
    articulos := [art 78 1, art 68 1]
    vale := fun r => 0 < r.minDiputacionPermanente &&
      r.minDiputacionPermanente ≤ r.minDiputados },
  { nombre := "diputacion_sin_vacio"
    descripcion := "Disuelta la Cámara o expirado el mandato, la Diputación sigue y asume los arts. 86 y 116."
    articulos := [art 78 2, art 78 3]
    vale := fun r => [SituacionCamara.disuelta, .mandatoExpirado].all fun s =>
      r.diputacionEnFunciones s false && r.diputacionPuede .facultadesArt86 s &&
      r.diputacionPuede .facultadesArt116 s },
  { nombre := "quorum_alcanzable"
    descripcion := "El quórum es una fracción propia: con todos presentes lo hay."
    articulos := [art 79 1]
    vale := fun r => 0 < r.quorum.2 && r.quorum.1 < r.quorum.2 },
  { nombre := "fuentes_restringidas_son_fuentes"
    descripcion := "Las normas limitadas a la elección de personas están entre las que fijan mayorías especiales."
    articulos := [art 79 2]
    vale := fun r => r.fuentesSoloEleccionPersonas.all r.fuentesMayoriaEspecial.contains &&
      r.fuentesMayoriaEspecial.contains .constitucion },
  { nombre := "indelegables_no_vacian_la_delegacion"
    descripcion := "La reforma constitucional es indelegable y la ley ordinaria, delegable."
    articulos := [art 75 2, art 75 3]
    vale := fun r => !r.delegable [.reformaConstitucional] && r.delegable [.ordinaria] },
  { nombre := "publicidad_solo_cede_ante_acuerdo"
    descripcion := "Los Plenos son públicos mientras la Cámara no adopte un acuerdo en contrario."
    articulos := [art 80]
    vale := fun r => r.sesionPublica none }
]

/-- El texto vigente cumple todos los invariantes del Capítulo. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 66 1, .formalizado [``Reglas.camaras, ``Reglas.esCamara]⟩,
  ⟨art 66 2, .formalizado [``Reglas.funcionesCortes, ``Reglas.ejercenCortes]⟩,
  ⟨art 66 3, .declarativo "Garantía institucional sin supuesto evaluable; se registra como dato."
    [``Reglas.cortesInviolables]⟩,
  ⟨art 67 1, .formalizado [``Reglas.incompatibles, ``Reglas.acumulacionValida]⟩,
  ⟨art 67 2, .formalizado [``Reglas.instruccionVincula]⟩,
  ⟨art 67 3, .formalizado [``Reglas.reunionEficaz]⟩,
  ⟨art 68 1, .formalizado [``Reglas.tamanoCongresoValido, ``Reglas.sufragioCongreso,
    ``Reglas.remision]⟩,
  ⟨art 68 2, .formalizado [``Reglas.circunscripcionCongreso, ``Reglas.repartoValido,
    ``Reglas.minimoInicialRespetado, ``Reglas.repartoMonotono,
    ``Reglas.repartoProporcional, ``Reglas.toleranciaProporcion,
    ``Reglas.poblacionesRepartoValidas]⟩,
  ⟨art 68 3, .declarativo
    "Criterio de representación proporcional sin fórmula fijada; se registra el criterio."
    [``Reglas.criterioCongreso]⟩,
  ⟨art 68 4, .formalizado [``Reglas.mandatoCongresoTerminado]⟩,
  ⟨art 68 5, .formalizado [``Reglas.electorYElegible, ``Reglas.sufragioExterior]⟩,
  ⟨art 68 6, .formalizado [``Reglas.eleccionesEnPlazo, ``Reglas.congresoElectoEnPlazo,
    ``Reglas.calendarioValido]⟩,
  ⟨art 69 1, .declarativo "Definición del Senado sin regla evaluable; se registra como dato."
    [``Reglas.senadoTerritorial]⟩,
  ⟨art 69 2, .formalizado [``Reglas.senadoresDe, ``Reglas.senadoresElectos,
    ``Reglas.sufragioSenado, ``Reglas.remision]⟩,
  ⟨art 69 3, .formalizado [``Reglas.senadoresDe, ``Reglas.senadoresInsulares]⟩,
  ⟨art 69 4, .formalizado [``Reglas.senadoresDe, ``Reglas.senadoresElectos]⟩,
  ⟨art 69 5, .formalizado [``Reglas.senadoresDesignados, ``Reglas.senadoresTotales,
    ``Reglas.designante, ``Reglas.designacionProporcional, ``Reglas.designacionValida,
    ``Reglas.toleranciaProporcion]⟩,
  ⟨art 69 6, .formalizado [``Reglas.mandatoSenadoTerminado]⟩,
  ⟨art 70 1, .formalizado [``Reglas.incursoEnCausa, ``Reglas.leyElectoralConforme]⟩,
  ⟨art 70 2, .formalizado [``Reglas.controlActas, ``Reglas.remision]⟩,
  ⟨art 71 1, .formalizado [``Reglas.respondePorOpinion]⟩,
  ⟨art 71 2, .formalizado [``Reglas.puedeSerDetenido, ``Reglas.puedeSerProcesado]⟩,
  ⟨art 71 3, .formalizado [``Reglas.fuero, ``Reglas.salaFuero, ``Reglas.competenteEnCausa]⟩,
  ⟨art 71 4, .formalizado [``Reglas.fijaAsignacion]⟩,
  ⟨art 72 1, .formalizado [``Reglas.decisionAutonoma, ``Reglas.reglamentoAprobado]⟩,
  ⟨art 72 2, .formalizado [``Reglas.eligePresidente, ``Reglas.presideSesionConjunta,
    ``Reglas.reglamentoCortesAprobado]⟩,
  ⟨art 72 3, .formalizado [``Reglas.presidenteEjerce]⟩,
  ⟨art 73 1, .formalizado [``Reglas.enPeriodoOrdinario, ``Reglas.mesesOrdinarios]⟩,
  ⟨art 73 2, .formalizado [``Reglas.puedePedirExtraordinaria, ``Reglas.extraordinariaValida,
    ``Reglas.debeClausurarse]⟩,
  ⟨art 74 1, .formalizado [``Reglas.enSesionConjunta]⟩,
  ⟨art 74 2, .formalizado [``Reglas.inicia74, ``Reglas.acuerdo74, ``Reglas.comisionValida,
    ``Reglas.aprobada74]⟩,
  ⟨art 75 1, .formalizado [``Reglas.funcionaEn]⟩,
  ⟨art 75 2, .formalizado [``Reglas.delegable, ``Reglas.comisionDelegable,
    ``Reglas.apruebaComision]⟩,
  ⟨art 75 3, .formalizado [``Reglas.indelegables, ``Reglas.delegable]⟩,
  ⟨art 76 1, .formalizado [``Reglas.puedeInvestigar, ``Reglas.tribunalVinculado,
    ``Reglas.resolucionJudicialSubsiste, ``Reglas.comunicableA]⟩,
  ⟨art 76 2, .formalizado [``Reglas.debeComparecer, ``Reglas.remision]⟩,
  ⟨art 77 1, .formalizado [``Reglas.peticionAdmisible]⟩,
  ⟨art 77 2, .formalizado [``Reglas.debeExplicarse]⟩,
  ⟨art 78 1, .formalizado [``Reglas.diputacionValida, ``Reglas.toleranciaProporcion]⟩,
  ⟨art 78 2, .formalizado [``Reglas.diputacionPresididaPorPresidenteCamara,
    ``Reglas.diputacionPuede]⟩,
  ⟨art 78 3, .formalizado [``Reglas.diputacionEnFunciones]⟩,
  ⟨art 78 4, .formalizado [``Reglas.debeDarCuenta]⟩,
  ⟨art 79 1, .formalizado [``Reglas.hayQuorum, ``Reglas.acuerdoCon, ``Reglas.acuerdoValido]⟩,
  ⟨art 79 2, .formalizado [``Reglas.mayoriaAplicable, ``Reglas.especialAdmitida,
    ``Reglas.acuerdoValido]⟩,
  ⟨art 79 3, .formalizado [``Reglas.votoValido]⟩,
  ⟨art 80, .formalizado [``Reglas.acuerdoEnContrarioValido, ``Reglas.sesionPublica]⟩
]

#guard coberturaCompleta (articulos 66 80) cobertura

end CE78.TituloIII.Camaras
