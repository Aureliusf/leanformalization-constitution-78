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
  /-- Art. 71.3: órgano competente en las causas contra Diputados y Senadores
  (su Sala de lo Penal). -/
  fuero : Organo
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
  /-- Art. 75.2: el Pleno puede recabar en cualquier momento el debate y la
  votación. -/
  plenoPuedeAvocar : Bool
  /-- Art. 75.3: materias exceptuadas de la delegación. -/
  indelegables : List Materia
  /-- Art. 76.1: quién puede nombrar Comisiones de investigación. -/
  titularesInvestigacion : List TitularInvestigacion
  /-- Art. 76.1: las conclusiones vinculan a los Tribunales. -/
  conclusionesVinculanTribunales : Bool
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

INTERPRETACIÓN (art. 71.3): "la Sala de lo Penal del Tribunal Supremo" se
registra como el órgano `tribunalSupremo`; `Base` no distingue Salas.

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
  plenoPuedeAvocar := true
  indelegables := [.reformaConstitucional, .cuestionesInternacionales, .leyOrganica,
    .leyDeBases, .presupuestosGenerales]
  titularesInvestigacion := [.congreso, .senado, .ambasConjuntamente]
  conclusionesVinculanTribunales := false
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

INTERPRETACIÓN: el texto no fija la fórmula de proporción. Se comprueba la
condición necesaria que cumple toda fórmula proporcional sobre un mínimo
igual para todas: una provincia con más habitantes no recibe menos escaños
que otra con menos. Se rechaza exigir una fórmula concreta (restos mayores,
D'Hondt), que es decisión del legislador. -/
def Reglas.repartoMonotono (r : Reglas) (p : Reparto) : Bool :=
  !r.restoProporcionalPoblacion ||
  p.provincias.all fun a => p.provincias.all fun b =>
    !(a.habitantes > b.habitantes) || a.escanos ≥ b.escanos

/-- Arts. 68.1 y 68.2: el reparto es válido si el total está en rango, cada
provincia tiene el mínimo inicial, los demás escaños siguen a la población y
cada población nombrada tiene exactamente los Diputados que le da el texto. -/
def Reglas.repartoValido (r : Reglas) (p : Reparto) : Bool :=
  r.tamanoCongresoValido p.total && r.minimoInicialRespetado p &&
  r.repartoMonotono p && r.poblacionesRepartoValidas p

/-- Arts. 68.4 y 69.6: el mandato termina a los años fijados desde la elección
o el día de la disolución. -/
def mandatoTerminado (duracion : Plazo) (disolucionTermina : Bool)
    (aniosDesdeEleccion : Nat) (disuelta : Bool) : Bool :=
  aniosDesdeEleccion ≥ duracion.cantidad || (disolucionTermina && disuelta)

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
  r.eleccionesDesde.cantidad ≤ c.diaElecciones &&
  c.diaElecciones ≤ r.eleccionesHasta.cantidad

/-- Art. 68.6: el Congreso electo se reúne dentro del plazo desde las
elecciones.

INTERPRETACIÓN: "deberá ser convocado dentro de los veinticinco días
siguientes" se refiere al día para el que se le convoca, no al día en que se
firma la convocatoria. Se rechaza la lectura que se conforma con dictar en
plazo una convocatoria para fecha posterior, que dejaría el plazo sin
efecto. -/
def Reglas.congresoElectoEnPlazo (r : Reglas) (c : Calendario) : Bool :=
  c.diaElecciones ≤ c.diaCongresoElecto &&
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

/-- Art. 70.1: la ley electoral respeta el contenido mínimo ("en todo caso")
si sus causas comprenden todas las del texto. Puede añadir otras. -/
def Reglas.leyElectoralConforme (r : Reglas) (causasLey : List Cargo) : Bool :=
  r.inelegibles.all causasLey.contains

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
Senadores. -/
def Reglas.comisionValida (r : Reglas) (c : ComisionMixta) : Bool :=
  !r.comisionMixtaParitaria || c.diputados == c.senadores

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

/-- Arts. 75.2 y 75.3: ¿puede la Comisión aprobar el texto con competencia
legislativa plena? Hace falta delegación válida y que el Pleno no haya
recabado el debate y la votación. -/
def Reglas.apruebaComision (r : Reglas) (materias : List Materia)
    (delegado plenoRecaba : Bool) : Bool :=
  delegado && r.delegable materias && !(r.plenoPuedeAvocar && plenoRecaba)

/-! ## Investigación y peticiones (arts. 76 y 77) -/

/-- Art. 76.1: ¿puede nombrar una Comisión de investigación? -/
def Reglas.puedeInvestigar (r : Reglas) (t : TitularInvestigacion) : Bool :=
  r.titularesInvestigacion.contains t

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
respeta la proporción.

INTERPRETACIÓN: "en proporción a su importancia numérica" no fija fórmula.
Se comprueba la condición necesaria: un grupo con más miembros no tiene
menos puestos que otro con menos. Se rechaza exigir una fórmula concreta de
reparto. -/
def Reglas.diputacionValida (r : Reglas) (grupos : List GrupoEnDiputacion) : Bool :=
  (grupos.map (·.puestos)).sum ≥ r.minDiputacionPermanente &&
  (!r.diputacionProporcional ||
    grupos.all fun a => grupos.all fun b => !(a.miembros > b.miembros) || a.puestos ≥ b.puestos)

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
miembros. -/
def Reglas.hayQuorum (r : Reglas) (v : Votacion) : Bool :=
  r.quorum.2 * v.presentes > r.quorum.1 * v.miembros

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

/-- Arts. 79.1 y 79.2: el acuerdo es válido si la Cámara está reunida
reglamentariamente, hay quórum y la votación alcanza la mayoría que rige. -/
def Reglas.acuerdoValido (r : Reglas) (reunidaReglamentariamente : Bool) (v : Votacion)
    (especial : Option MayoriaEspecial := none) : Bool :=
  (!r.exigeReunionReglamentaria || reunidaReglamentariamente) && r.hayQuorum v &&
  (r.mayoriaAplicable especial).alcanzada v

/-- Art. 79.3: ¿cuenta el voto? Solo el emitido por el propio Diputado o
Senador. -/
def Reglas.votoValido (r : Reglas) (emitidoPorElTitular : Bool) : Bool :=
  !r.votoPersonalIndelegable || emitidoPorElTitular

/-- Art. 80: ¿es pública la sesión plenaria? Lo es salvo acuerdo en contrario
de la Cámara por la mayoría exigida, o disposición del Reglamento.

INTERPRETACIÓN: "adoptado por mayoría absoluta o con arreglo al Reglamento"
ofrece dos vías alternativas. Se rechaza leerlas como requisitos
acumulativos. -/
def Reglas.sesionPublica (r : Reglas) (acuerdoEnContrario : Option Votacion)
    (reglamentoLaHaceSecreta : Bool) : Bool :=
  r.plenosPublicos &&
  !(match acuerdoEnContrario with
    | some v => r.mayoriaSesionSecreta.alcanzada v
    | none => false) &&
  !(r.secretaPorReglamento && reglamentoLaHaceSecreta)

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
  exact h.1.1.1

/-- El mínimo inicial acota el número de provincias: en un reparto válido,
mínimo por provincias no supera el máximo de Diputados. Con el máximo vigente
de 400, un mínimo de 2 no admite más de 200 provincias. -/
theorem repartoValido_cota_provincias (r : Reglas) (p : Reparto)
    (hm : r.exigeMinimoInicial = true) (h : r.repartoValido p) :
    p.minimoInicial * p.provincias.length ≤ r.maxDiputados := by
  have hr := (repartoValido_rango r p h).2
  simp only [Reglas.repartoValido, Reglas.minimoInicialRespetado, hm, Bool.and_eq_true,
    Bool.not_true, Bool.false_or, decide_eq_true_eq, List.all_eq_true] at h
  have hs := sum_ge_of_all_ge (·.escanos) p.minimoInicial p.provincias h.1.1.2.2
  simp only [Reparto.total, Reparto.escanosProvincias] at hr
  omega

/-- En un reparto válido toda provincia tiene al menos un Diputado. -/
theorem repartoValido_provincia_representada (r : Reglas) (p : Reparto)
    (hm : r.exigeMinimoInicial = true) (h : r.repartoValido p) :
    ∀ c ∈ p.provincias, c.escanos ≥ 1 := by
  simp only [Reglas.repartoValido, Reglas.minimoInicialRespetado, hm, Bool.and_eq_true,
    Bool.not_true, Bool.false_or, decide_eq_true_eq, List.all_eq_true] at h
  intro c hc
  have := h.1.1.2.2 c hc
  omega

/-- Un reparto de 348 Diputados en tres provincias más Ceuta y Melilla es
válido; deja de serlo si Ceuta recibe dos Diputados, si falta Melilla, o si
la provincia más poblada recibe menos que otra. -/
example :
    vigente.repartoValido ⟨2, [⟨6000000, 200⟩, ⟨3000000, 100⟩, ⟨90000, 48⟩],
      [(.ceuta, 1), (.melilla, 1)]⟩ = true ∧
    vigente.repartoValido ⟨2, [⟨6000000, 200⟩, ⟨3000000, 100⟩, ⟨90000, 48⟩],
      [(.ceuta, 2), (.melilla, 1)]⟩ = false ∧
    vigente.repartoValido ⟨2, [⟨6000000, 200⟩, ⟨3000000, 100⟩, ⟨90000, 48⟩],
      [(.ceuta, 1)]⟩ = false ∧
    vigente.repartoValido ⟨2, [⟨6000000, 100⟩, ⟨3000000, 200⟩, ⟨90000, 48⟩],
      [(.ceuta, 1), (.melilla, 1)]⟩ = false := by decide

/-- Un Congreso de 350 Diputados está en rango; uno de 299 o de 401, no. -/
example : vigente.tamanoCongresoValido 350 = true ∧
    vigente.tamanoCongresoValido 299 = false ∧
    vigente.tamanoCongresoValido 401 = false := by decide

/-- La disolución termina el mandato del Congreso en cualquier momento, y sin
ella termina al cumplirse los cuatro años y no antes. -/
theorem mandato_congreso_vigente (a : Nat) :
    vigente.mandatoCongresoTerminado a true = true ∧
    (vigente.mandatoCongresoTerminado a false = true ↔ a ≥ 4) := by
  simp [Reglas.mandatoCongresoTerminado, mandatoTerminado, vigente]

/-- El español en pleno uso de sus derechos políticos es elector y elegible
aunque se encuentre fuera de España. -/
theorem elector_fuera_de_espana :
    vigente.electorYElegible ⟨true, true, true⟩ = true ∧
    vigente.electorYElegible ⟨true, false, false⟩ = false ∧
    vigente.electorYElegible ⟨false, true, false⟩ = false := by decide

/-- Con cualesquiera reglas, un calendario válido reúne al Congreso electo, a
más tardar, al sumar el plazo máximo de elecciones y el de convocatoria. -/
theorem calendarioValido_cota (r : Reglas) (c : Calendario) (h : r.calendarioValido c) :
    r.eleccionesDesde.cantidad ≤ c.diaCongresoElecto ∧
    c.diaCongresoElecto ≤
      r.eleccionesHasta.cantidad + r.convocatoriaCongresoElecto.cantidad := by
  simp only [Reglas.calendarioValido, Reglas.eleccionesEnPlazo,
    Reglas.congresoElectoEnPlazo, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Con el texto vigente, entre la terminación del mandato y la reunión del
Congreso electo pasan como mínimo 30 días y como máximo 85. -/
theorem calendario_vigente (c : Calendario) (h : vigente.calendarioValido c) :
    30 ≤ c.diaCongresoElecto ∧ c.diaCongresoElecto ≤ 85 :=
  calendarioValido_cota vigente c h

/-- La cota de 85 días se alcanza: elecciones el día 60 y Congreso el 85. -/
example : vigente.calendarioValido ⟨60, 85⟩ = true ∧
    vigente.calendarioValido ⟨60, 86⟩ = false ∧
    vigente.calendarioValido ⟨29, 40⟩ = false := by decide

/-- Siempre existe un calendario válido si la ventana de elecciones no está
vacía. -/
theorem calendario_posible (r : Reglas)
    (h : r.eleccionesDesde.cantidad ≤ r.eleccionesHasta.cantidad) :
    r.calendarioValido ⟨r.eleccionesDesde.cantidad, r.eleccionesDesde.cantidad⟩ = true := by
  simp [Reglas.calendarioValido, Reglas.eleccionesEnPlazo, Reglas.congresoElectoEnPlazo, h]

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
conforme; una que añade otras, sí. -/
example :
    vigente.leyElectoralConforme [.componenteTribunalConstitucional,
      .altoCargoAdministracionEstado, .defensorDelPueblo, .magistradoJuezFiscalEnActivo,
      .militarOPoliciaEnActivo] = false ∧
    vigente.leyElectoralConforme [.componenteTribunalConstitucional,
      .altoCargoAdministracionEstado, .defensorDelPueblo, .magistradoJuezFiscalEnActivo,
      .militarOPoliciaEnActivo, .miembroJuntaElectoral, .miembroGobierno] = true := by decide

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
Comisión, o con una Comisión no paritaria, la misma votación no basta. -/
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
        congresoFinal := some ⟨350, 350, 176, 174⟩ } = false := by decide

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
theorem avocacion_vigente (ms : List Materia) (delegado : Bool) :
    vigente.apruebaComision ms delegado true = false := by
  simp [Reglas.apruebaComision, vigente]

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
puestos no, ni dar más puestos al grupo menor. -/
example :
    vigente.diputacionValida [⟨170, 10⟩, ⟨140, 8⟩, ⟨40, 3⟩] = true ∧
    vigente.diputacionValida [⟨170, 10⟩, ⟨140, 8⟩, ⟨40, 2⟩] = false ∧
    vigente.diputacionValida [⟨170, 8⟩, ⟨140, 10⟩, ⟨40, 3⟩] = false := by decide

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
  simp [Reglas.hayQuorum, vigente]

/-- Todo acuerdo válido, cualquiera que sea la mayoría que lo rija, se adoptó
en reunión reglamentaria y con más de la mitad de los miembros presentes. -/
theorem acuerdoValido_quorum (b : Bool) (v : Votacion) (e : Option MayoriaEspecial)
    (h : vigente.acuerdoValido b v e) : b = true ∧ 2 * v.presentes > v.miembros := by
  simp only [Reglas.acuerdoValido, Bool.and_eq_true, hayQuorum_vigente] at h
  refine ⟨?_, h.1.2⟩
  simpa [vigente] using h.1.1

/-- Regla general vigente: reunión reglamentaria, más de la mitad de los
miembros presentes y más votos a favor que en contra. -/
theorem acuerdoValido_general (v : Votacion) :
    vigente.acuerdoValido true v = true ↔
      2 * v.presentes > v.miembros ∧ v.aFavor > v.enContra := by
  simp [Reglas.acuerdoValido, Reglas.mayoriaAplicable, Reglas.hayQuorum, vigente]

/-- Si nadie se abstiene, un acuerdo válido por la regla general reúne más de
la cuarta parte de los miembros de la Cámara. -/
theorem acuerdoValido_sin_abstenciones (v : Votacion)
    (hs : v.aFavor + v.enContra = v.presentes) (h : vigente.acuerdoValido true v) :
    4 * v.aFavor > v.miembros := by
  have := (acuerdoValido_general v).1 h
  omega

/-- Con el quórum mínimo y sin votos en contra, un solo voto a favor basta,
cualquiera que sea el tamaño de la Cámara: la abstención no cuenta como voto
en contra. -/
theorem acuerdoValido_quorum_minimo (n : Nat) :
    vigente.acuerdoValido true ⟨n, n / 2 + 1, 1, 0⟩ = true := by
  rw [acuerdoValido_general]
  simp only []
  omega

/-- Con una mayoría absoluta impuesta por la Constitución o por ley orgánica,
el acuerdo de una votación coherente vale exactamente cuando los votos a
favor superan la mitad de los miembros: el quórum queda implicado. -/
theorem acuerdoValido_absoluta (v : Votacion) (hc : v.coherente) (f : Norma)
    (hf : f = .constitucion ∨ f = .leyOrganica) :
    vigente.acuerdoValido true v (some ⟨f, .absoluta, false⟩) = true ↔
      2 * v.aFavor > v.miembros := by
  have hadm : vigente.especialAdmitida ⟨f, .absoluta, false⟩ = true := by
    rcases hf with rfl | rfl <;> decide
  simp only [Reglas.acuerdoValido, Reglas.mayoriaAplicable, hadm, ite_true, Bool.and_eq_true,
    hayQuorum_vigente, Mayoria.alcanzada_absoluta]
  have : (!vigente.exigeReunionReglamentaria || true) = true := by decide
  simp only [this, true_and]
  obtain ⟨h1, h2⟩ := hc
  constructor
  · exact fun h => h.2
  · intro h; exact ⟨by omega, h⟩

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

/-- La sesión plenaria es pública salvo acuerdo por mayoría absoluta o
disposición del Reglamento. -/
theorem publicidad_vigente :
    vigente.sesionPublica none false = true ∧
    vigente.sesionPublica (some ⟨350, 350, 176, 174⟩) false = false ∧
    vigente.sesionPublica (some ⟨350, 300, 175, 125⟩) false = true ∧
    vigente.sesionPublica none true = false := by decide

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
    vale := fun r => !r.delegable [.reformaConstitucional] && r.delegable [.ordinaria] }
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
    ``Reglas.designante, ``Reglas.designacionProporcional]⟩,
  ⟨art 69 6, .formalizado [``Reglas.mandatoSenadoTerminado]⟩,
  ⟨art 70 1, .formalizado [``Reglas.incursoEnCausa, ``Reglas.leyElectoralConforme]⟩,
  ⟨art 70 2, .formalizado [``Reglas.controlActas, ``Reglas.remision]⟩,
  ⟨art 71 1, .formalizado [``Reglas.respondePorOpinion]⟩,
  ⟨art 71 2, .formalizado [``Reglas.puedeSerDetenido, ``Reglas.puedeSerProcesado]⟩,
  ⟨art 71 3, .formalizado [``Reglas.fuero]⟩,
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
  ⟨art 75 2, .formalizado [``Reglas.delegable, ``Reglas.apruebaComision]⟩,
  ⟨art 75 3, .formalizado [``Reglas.indelegables, ``Reglas.delegable]⟩,
  ⟨art 76 1, .formalizado [``Reglas.puedeInvestigar, ``Reglas.conclusionesVinculanTribunales,
    ``Reglas.comunicableA]⟩,
  ⟨art 76 2, .formalizado [``Reglas.debeComparecer, ``Reglas.remision]⟩,
  ⟨art 77 1, .formalizado [``Reglas.peticionAdmisible]⟩,
  ⟨art 77 2, .formalizado [``Reglas.debeExplicarse]⟩,
  ⟨art 78 1, .formalizado [``Reglas.diputacionValida]⟩,
  ⟨art 78 2, .formalizado [``Reglas.diputacionPresididaPorPresidenteCamara,
    ``Reglas.diputacionPuede]⟩,
  ⟨art 78 3, .formalizado [``Reglas.diputacionEnFunciones]⟩,
  ⟨art 78 4, .formalizado [``Reglas.debeDarCuenta]⟩,
  ⟨art 79 1, .formalizado [``Reglas.hayQuorum, ``Reglas.acuerdoValido]⟩,
  ⟨art 79 2, .formalizado [``Reglas.mayoriaAplicable, ``Reglas.especialAdmitida,
    ``Reglas.acuerdoValido]⟩,
  ⟨art 79 3, .formalizado [``Reglas.votoValido]⟩,
  ⟨art 80, .formalizado [``Reglas.sesionPublica]⟩
]

#guard coberturaCompleta (articulos 66 80) cobertura

end CE78.TituloIII.Camaras
