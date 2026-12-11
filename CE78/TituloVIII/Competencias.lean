import CE78.Cobertura

/-!
# Título VIII, Capítulo tercero. De las Comunidades Autónomas: competencias, Estatutos del art. 151, control y financiación (arts. 148 a 158)

Las listas de materias de los arts. 148.1 y 149.1 como datos; a quién
corresponde cada materia según el Estatuto y los años transcurridos
(arts. 148.2 y 149.3); las leyes del art. 150; la vía del art. 151 y la
elaboración de su Estatuto; la organización institucional del art. 152; el
control del art. 153; el Delegado del Gobierno (art. 154); la coerción estatal
del art. 155 y la financiación de los arts. 156 a 158.

Los arts. 143 a 147 del mismo Capítulo están en `CE78.TituloVIII.Organizacion`.
-/

namespace CE78.TituloVIII.Competencias

/-! ## Materias del art. 148.1 -/

/-- Art. 148.1: las veintidós materias en que las Comunidades Autónomas
"podrán asumir competencias", en el orden del texto. -/
inductive Materia148 where
  /-- 1.ª Organización de sus instituciones de autogobierno. -/
  | institucionesAutogobierno
  /-- 2.ª Alteraciones de los términos municipales y funciones sobre las
  Corporaciones locales cuya transferencia autorice la legislación sobre
  Régimen Local. -/
  | terminosMunicipales
  /-- 3.ª Ordenación del territorio, urbanismo y vivienda. -/
  | territorioUrbanismoVivienda
  /-- 4.ª Obras públicas de interés de la Comunidad en su propio territorio. -/
  | obrasPublicasPropias
  /-- 5.ª Ferrocarriles y carreteras cuyo itinerario se desarrolle íntegramente
  en el territorio de la Comunidad, y el transporte por estos medios o por
  cable. -/
  | ferrocarrilesCarreterasPropios
  /-- 6.ª Puertos de refugio, puertos y aeropuertos deportivos y los que no
  desarrollen actividades comerciales. -/
  | puertosAeropuertosNoComerciales
  /-- 7.ª Agricultura y ganadería, de acuerdo con la ordenación general de la
  economía. -/
  | agriculturaGanaderia
  /-- 8.ª Montes y aprovechamientos forestales. -/
  | montes
  /-- 9.ª La gestión en materia de protección del medio ambiente. -/
  | gestionMedioAmbiente
  /-- 10.ª Aprovechamientos hidráulicos, canales y regadíos de interés de la
  Comunidad; aguas minerales y termales. -/
  | aprovechamientosHidraulicosPropios
  /-- 11.ª Pesca en aguas interiores, marisqueo, acuicultura, caza y pesca
  fluvial. -/
  | pescaInteriorCaza
  /-- 12.ª Ferias interiores. -/
  | feriasInteriores
  /-- 13.ª Fomento del desarrollo económico de la Comunidad dentro de los
  objetivos de la política económica nacional. -/
  | fomentoDesarrolloEconomico
  /-- 14.ª La artesanía. -/
  | artesania
  /-- 15.ª Museos, bibliotecas y conservatorios de música de interés para la
  Comunidad. -/
  | museosBibliotecasConservatorios
  /-- 16.ª Patrimonio monumental de interés de la Comunidad. -/
  | patrimonioMonumentalPropio
  /-- 17.ª Fomento de la cultura, de la investigación y, en su caso, de la
  enseñanza de la lengua de la Comunidad. -/
  | fomentoCulturaInvestigacionLengua
  /-- 18.ª Promoción y ordenación del turismo en su ámbito territorial. -/
  | turismo
  /-- 19.ª Promoción del deporte y de la adecuada utilización del ocio. -/
  | deporteOcio
  /-- 20.ª Asistencia social. -/
  | asistenciaSocial
  /-- 21.ª Sanidad e higiene. -/
  | sanidadHigiene
  /-- 22.ª Vigilancia y protección de sus edificios e instalaciones;
  coordinación de las policías locales en los términos de una ley orgánica. -/
  | vigilanciaEdificiosPoliciasLocales
  deriving DecidableEq, Repr

/-- Art. 148.1: las materias en el orden de la lista. -/
def Materia148.todas : List Materia148 :=
  [.institucionesAutogobierno, .terminosMunicipales, .territorioUrbanismoVivienda,
   .obrasPublicasPropias, .ferrocarrilesCarreterasPropios,
   .puertosAeropuertosNoComerciales, .agriculturaGanaderia, .montes,
   .gestionMedioAmbiente, .aprovechamientosHidraulicosPropios, .pescaInteriorCaza,
   .feriasInteriores, .fomentoDesarrolloEconomico, .artesania,
   .museosBibliotecasConservatorios, .patrimonioMonumentalPropio,
   .fomentoCulturaInvestigacionLengua, .turismo, .deporteOcio, .asistenciaSocial,
   .sanidadHigiene, .vigilanciaEdificiosPoliciasLocales]

/-- Art. 148.1: ordinal de la materia en la lista (1.ª a 22.ª). -/
def Materia148.ordinal (m : Materia148) : Nat := Materia148.todas.idxOf m + 1

/-! ## Materias del art. 149.1 -/

/-- Art. 149.1: las treinta y dos materias sobre las que "el Estado tiene
competencia exclusiva", en el orden del texto. -/
inductive Materia149 where
  /-- 1.ª Regulación de las condiciones básicas que garanticen la igualdad de
  todos los españoles en el ejercicio de los derechos y deberes
  constitucionales. -/
  | condicionesBasicasIgualdad
  /-- 2.ª Nacionalidad, inmigración, emigración, extranjería y derecho de
  asilo. -/
  | nacionalidadExtranjeria
  /-- 3.ª Relaciones internacionales. -/
  | relacionesInternacionales
  /-- 4.ª Defensa y Fuerzas Armadas. -/
  | defensa
  /-- 5.ª Administración de Justicia. -/
  | administracionJusticia
  /-- 6.ª Legislación mercantil, penal y penitenciaria; legislación procesal. -/
  | legislacionMercantilPenalProcesal
  /-- 7.ª Legislación laboral. -/
  | legislacionLaboral
  /-- 8.ª Legislación civil. -/
  | legislacionCivil
  /-- 9.ª Legislación sobre propiedad intelectual e industrial. -/
  | propiedadIntelectualIndustrial
  /-- 10.ª Régimen aduanero y arancelario; comercio exterior. -/
  | aduanasComercioExterior
  /-- 11.ª Sistema monetario; bases de la ordenación de crédito, banca y
  seguros. -/
  | sistemaMonetarioCredito
  /-- 12.ª Legislación sobre pesas y medidas, determinación de la hora
  oficial. -/
  | pesasMedidasHora
  /-- 13.ª Bases y coordinación de la planificación general de la actividad
  económica. -/
  | planificacionEconomica
  /-- 14.ª Hacienda general y Deuda del Estado. -/
  | haciendaGeneral
  /-- 15.ª Fomento y coordinación general de la investigación científica y
  técnica. -/
  | investigacionCientifica
  /-- 16.ª Sanidad exterior; bases y coordinación general de la sanidad;
  legislación sobre productos farmacéuticos. -/
  | sanidad
  /-- 17.ª Legislación básica y régimen económico de la Seguridad Social. -/
  | seguridadSocial
  /-- 18.ª Bases del régimen jurídico de las Administraciones públicas,
  procedimiento administrativo común, expropiación forzosa, contratos y
  concesiones, responsabilidad. -/
  | administracionesPublicas
  /-- 19.ª Pesca marítima. -/
  | pescaMaritima
  /-- 20.ª Marina mercante, puertos y aeropuertos de interés general, espacio
  aéreo. -/
  | marinaPuertosAeropuertos
  /-- 21.ª Ferrocarriles y transportes terrestres por más de una Comunidad;
  comunicaciones, tráfico, correos y telecomunicaciones. -/
  | transportesComunicaciones
  /-- 22.ª Legislación, ordenación y concesión de recursos y aprovechamientos
  hidráulicos cuando las aguas discurran por más de una Comunidad;
  autorización de las instalaciones eléctricas que afecten a otra Comunidad. -/
  | aguasEnergiaSupracomunitarias
  /-- 23.ª Legislación básica sobre protección del medio ambiente, montes,
  aprovechamientos forestales y vías pecuarias. -/
  | medioAmbienteMontes
  /-- 24.ª Obras públicas de interés general o que afecten a más de una
  Comunidad. -/
  | obrasPublicasInteresGeneral
  /-- 25.ª Bases de régimen minero y energético. -/
  | regimenMineroEnergetico
  /-- 26.ª Régimen de producción, comercio, tenencia y uso de armas y
  explosivos. -/
  | armasExplosivos
  /-- 27.ª Normas básicas del régimen de prensa, radio y televisión y demás
  medios de comunicación social. -/
  | mediosComunicacion
  /-- 28.ª Defensa del patrimonio cultural contra la exportación y la
  expoliación; museos, bibliotecas y archivos de titularidad estatal. -/
  | patrimonioCultural
  /-- 29.ª Seguridad pública. -/
  | seguridadPublica
  /-- 30.ª Títulos académicos y profesionales y normas básicas para el
  desarrollo del art. 27. -/
  | titulosAcademicosEducacion
  /-- 31.ª Estadística para fines estatales. -/
  | estadisticaEstatal
  /-- 32.ª Autorización para la convocatoria de consultas populares por vía de
  referéndum. -/
  | autorizacionReferendum
  deriving DecidableEq, Repr

/-- Art. 149.1: las materias en el orden de la lista. -/
def Materia149.todas : List Materia149 :=
  [.condicionesBasicasIgualdad, .nacionalidadExtranjeria, .relacionesInternacionales,
   .defensa, .administracionJusticia, .legislacionMercantilPenalProcesal,
   .legislacionLaboral, .legislacionCivil, .propiedadIntelectualIndustrial,
   .aduanasComercioExterior, .sistemaMonetarioCredito, .pesasMedidasHora,
   .planificacionEconomica, .haciendaGeneral, .investigacionCientifica, .sanidad,
   .seguridadSocial, .administracionesPublicas, .pescaMaritima,
   .marinaPuertosAeropuertos, .transportesComunicaciones,
   .aguasEnergiaSupracomunitarias, .medioAmbienteMontes,
   .obrasPublicasInteresGeneral, .regimenMineroEnergetico, .armasExplosivos,
   .mediosComunicacion, .patrimonioCultural, .seguridadPublica,
   .titulosAcademicosEducacion, .estadisticaEstatal, .autorizacionReferendum]

/-- Art. 149.1: ordinal de la materia en la lista (1.ª a 32.ª). -/
def Materia149.ordinal (m : Materia149) : Nat := Materia149.todas.idxOf m + 1

/-- Art. 149.1: marcas con que el propio texto limita lo que reserva al Estado
dentro de una materia.

INTERPRETACIÓN: solo se registran las tres marcas que el texto usa para
delimitar la función reservada. Los calificativos que delimitan la materia
misma ("de interés general", "exterior", "de titularidad estatal", "general")
no son marcas: forman parte del nombre de la materia. Se rechaza añadir marcas
doctrinales (competencias "compartidas", "concurrentes") que el texto no usa. -/
inductive Reserva where
  /-- El texto reserva "bases", "legislación básica", "normas básicas" o
  "condiciones básicas". -/
  | bases
  /-- El texto reserva la "legislación" sin calificarla de básica y no
  reserva junto a ella ninguna función de ejecución sobre lo mismo: la
  ejecución no queda nombrada. -/
  | legislacion
  /-- El texto añade una salvedad "sin perjuicio de" a favor de las
  Comunidades Autónomas. -/
  | sinPerjuicio
  deriving DecidableEq, Repr

/-- Art. 149.1: una materia de la lista con las marcas que su regla contiene.
Sin marcas, la regla reserva la materia entera, sin salvedad. -/
structure Atribucion149 where
  materia : Materia149
  reservas : List Reserva
  deriving DecidableEq, Repr

/-! ## Tipos de los demás artículos -/

/-- Art. 149.3: a quién corresponde una competencia. -/
inductive Titular where
  | estado
  | comunidad
  deriving DecidableEq, Repr

/-- Art. 152.1: las piezas de la organización institucional autonómica. -/
inductive Institucion where
  | asambleaLegislativa
  | consejoDeGobierno
  | presidente
  | tribunalSuperiorDeJusticia
  deriving DecidableEq, Repr

/-- Art. 153: las cuatro clases de actividad de los órganos autonómicos que el
texto somete a control. -/
inductive Actividad where
  /-- a) Constitucionalidad de sus disposiciones normativas con fuerza de ley. -/
  | disposicionesConFuerzaDeLey
  /-- b) Ejercicio de funciones delegadas del art. 150.2. -/
  | funcionesDelegadas
  /-- c) La administración autónoma y sus normas reglamentarias. -/
  | administracionYReglamentos
  /-- d) Lo económico y presupuestario. -/
  | economicaYPresupuestaria
  deriving DecidableEq, Repr

def Actividad.todas : List Actividad :=
  [.disposicionesConFuerzaDeLey, .funcionesDelegadas, .administracionYReglamentos,
   .economicaYPresupuestaria]

/-- Art. 153: quién controla una clase de actividad y con qué dictamen
previo. -/
structure Control where
  actividad : Actividad
  organo : Organo
  dictamenPrevio : Option Organo
  deriving DecidableEq, Repr

/-- Art. 155.1: los dos supuestos de la coerción estatal. -/
inductive Supuesto155 where
  /-- "no cumpliere las obligaciones que la Constitución u otras leyes le
  impongan". -/
  | incumplimientoObligaciones
  /-- "actuare de forma que atente gravemente al interés general de España". -/
  | atentadoGraveInteresGeneral
  deriving DecidableEq, Repr

/-- Art. 156.1: principios a los que se sujeta la autonomía financiera. -/
inductive PrincipioFinanciero where
  | coordinacionConHaciendaEstatal
  | solidaridadEntreEspanoles
  deriving DecidableEq, Repr

/-- Art. 156.2: funciones sobre los recursos tributarios del Estado en las
que las Comunidades pueden actuar como delegados o colaboradores. -/
inductive FuncionTributaria where
  | recaudacion
  | gestion
  | liquidacion
  /-- Fuera de la lista del art. 156.2. -/
  | inspeccion
  deriving DecidableEq, Repr

/-- Art. 157.1: las cinco letras de la lista de recursos. -/
inductive Letra157 where
  | a | b | c | d | e
  deriving DecidableEq, Repr

def Letra157.todas : List Letra157 := [.a, .b, .c, .d, .e]

/-- Art. 157.1: cada clase de recurso que nombran las letras a) a e). -/
inductive Recurso where
  /-- a) Impuestos cedidos total o parcialmente por el Estado. -/
  | impuestosCedidos
  /-- a) Recargos sobre impuestos estatales. -/
  | recargosSobreImpuestosEstatales
  /-- a) Otras participaciones en los ingresos del Estado. -/
  | participacionesEnIngresosDelEstado
  /-- b) Sus propios impuestos. -/
  | impuestosPropios
  /-- b) Tasas. -/
  | tasas
  /-- b) Contribuciones especiales. -/
  | contribucionesEspeciales
  /-- c) Transferencias de un Fondo de Compensación interterritorial. -/
  | transferenciasFondoCompensacion
  /-- c) Otras asignaciones con cargo a los Presupuestos Generales del
  Estado. -/
  | asignacionesPresupuestosGenerales
  /-- d) Rendimientos procedentes de su patrimonio. -/
  | rendimientosPatrimonio
  /-- d) Ingresos de derecho privado. -/
  | ingresosDerechoPrivado
  /-- e) El producto de las operaciones de crédito. -/
  | operacionesDeCredito
  deriving DecidableEq, Repr

/-- Art. 157.3: lo que la ley orgánica de financiación puede regular. -/
inductive ObjetoLey157 where
  | ejercicioCompetenciasFinancieras
  | resolucionDeConflictos
  | colaboracionFinanciera
  deriving DecidableEq, Repr

/-- Art. 158.1: criterios de la asignación en los Presupuestos Generales. -/
inductive CriterioAsignacion where
  | volumenServiciosEstatalesAsumidos
  | nivelMinimoServiciosFundamentales
  deriving DecidableEq, Repr

/-- Art. 158.2: clases de gasto, para el destino del Fondo. -/
inductive DestinoGasto where
  | inversion
  | corriente
  deriving DecidableEq, Repr

/-- Art. 158.2: quién puede recibir recursos del Fondo. -/
inductive Beneficiario where
  | comunidadAutonoma
  | provincia
  | municipio
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas de los arts. 148 a 158 como datos. Una enmienda las cambia
sustituyendo campos. -/
structure Reglas where
  /-- Art. 148.1: materias que toda Comunidad puede asumir desde el primer
  Estatuto. -/
  asumibles148 : List Materia148
  /-- Art. 148.2: plazo tras el cual pueden ampliarse las competencias. -/
  plazoAmpliacion : Plazo
  /-- Art. 148.2: la ampliación se hace "mediante la reforma de sus
  Estatutos". -/
  ampliacionPorReforma : Bool
  /-- Art. 149.1: materias de competencia exclusiva del Estado, cada una con
  las marcas de su regla. -/
  exclusivas149 : List Atribucion149
  /-- Art. 149.2: el Estado considera el servicio de la cultura "deber y
  atribución esencial", sin perjuicio de las competencias autonómicas. -/
  culturaDeberEstatal : Bool
  /-- Art. 149.2: la comunicación cultural entre Comunidades se facilita "de
  acuerdo con ellas". -/
  comunicacionCulturalDeAcuerdo : Bool
  /-- Art. 149.3, primer inciso: lo no atribuido expresamente al Estado puede
  corresponder a las Comunidades en virtud de sus Estatutos. -/
  residualEstatutaria : Bool
  /-- Art. 149.3, segundo inciso: a quién corresponde lo que los Estatutos no
  han asumido. `none` es un texto sin cláusula residual, en el que lo no
  asumido queda sin titular. -/
  titularResidual : Option Titular
  /-- Art. 149.3: las normas del Estado prevalecen, en caso de conflicto, en
  todo lo que no esté atribuido a la exclusiva competencia autonómica. -/
  prevalenciaEstatal : Bool
  /-- Art. 149.3: el derecho estatal es, "en todo caso", supletorio. -/
  supletoriedadEstatal : Bool
  /-- Art. 150.1: órgano que atribuye la facultad legislativa. -/
  organoLeyMarco : Organo
  /-- Art. 150.1: clases de norma que valen como "ley estatal" marco. -/
  normasLeyMarco : List Norma
  /-- Art. 150.1: cada ley marco establece la modalidad del control de las
  Cortes. -/
  leyMarcoExigeControl : Bool
  /-- Art. 150.2: norma con la que se transfiere o delega. -/
  normaTransferencia : Norma
  /-- Art. 150.2: la ley prevé la transferencia de medios financieros. -/
  transferenciaExigeMedios : Bool
  /-- Art. 150.2: la ley prevé las formas de control que se reserve el
  Estado. -/
  transferenciaExigeControl : Bool
  /-- Art. 150.3: mayoría de cada Cámara para apreciar la necesidad de
  armonizar. -/
  mayoriaArmonizacion : Mayoria
  /-- Art. 150.3: la armonización alcanza "aun" a materias atribuidas a la
  competencia autonómica. -/
  armonizacionAlcanzaAutonomicas : Bool
  /-- Art. 151.1: la vía del art. 151 dispensa del plazo del art. 148.2. -/
  via151SinEspera : Bool
  /-- Art. 151.1: la iniciativa la acuerdan, además, las Diputaciones u
  órganos interinsulares. -/
  iniciativa151ExigeDiputaciones : Bool
  /-- Art. 151.1: fracción (numerador, denominador) de los municipios de cada
  provincia. -/
  fraccionMunicipios151 : Nat × Nat
  /-- Art. 151.1: parte del censo electoral de cada provincia que deben
  representar esos municipios. -/
  mayoriaCenso151 : Mayoria
  /-- Art. 151.1: mayoría de los electores de cada provincia que ratifica la
  iniciativa en referéndum. -/
  mayoriaReferendumIniciativa : Mayoria
  /-- Art. 151.2.1.º: mayoría de los miembros de la Asamblea de Parlamentarios
  que acuerda el proyecto. -/
  mayoriaAsamblea151 : Mayoria
  /-- Art. 151.2.2.º: plazo de la Comisión Constitucional del Congreso. -/
  plazoComision151 : Plazo
  /-- Art. 151.2.4.º y 5.º: mayoría de los votos válidamente emitidos en cada
  provincia. -/
  mayoriaReferendumEstatuto : Mayoria
  /-- Art. 151.2.4.º: mayoría del voto de ratificación de cada Pleno. -/
  mayoriaRatificacion151 : Mayoria
  /-- Art. 151.3: la no aprobación en alguna provincia no impide constituir la
  Comunidad entre las restantes. -/
  constitucionEntreRestantes : Bool
  /-- Art. 152.1: instituciones en que se basa la organización autonómica. -/
  instituciones152 : List Institucion
  /-- Art. 152.1: la Asamblea se elige por sufragio universal. -/
  asambleaSufragioUniversal : Bool
  /-- Art. 152.1: con arreglo a un sistema de representación proporcional. -/
  asambleaProporcional : Bool
  /-- Art. 152.1: que asegure la representación de las diversas zonas del
  territorio. -/
  asambleaRepresentaZonas : Bool
  /-- Art. 152.1: quién elige al Presidente. -/
  presidenteElegidoPor : Organo
  /-- Art. 152.1: el Presidente se elige "de entre sus miembros". -/
  presidenteDeEntreMiembros : Bool
  /-- Art. 152.1: quién nombra al Presidente. -/
  presidenteNombradoPor : Organo
  /-- Art. 152.1: ante quién responden el Presidente y el Consejo de
  Gobierno. -/
  responsablesAnte : Organo
  /-- Art. 152.2: esos Estatutos solo se modifican por los procedimientos que
  ellos establecen. -/
  reformaSoloPorProcedimientoPropio : Bool
  /-- Art. 152.2: y con referéndum entre los electores de los censos
  correspondientes. -/
  reformaConReferendum : Bool
  /-- Art. 152.3: municipios mínimos de una "agrupación de municipios
  limítrofes". -/
  minimoMunicipiosAgrupacion : Nat
  /-- Art. 152.3: las circunscripciones propias gozan de plena personalidad
  jurídica. -/
  circunscripcionesConPersonalidad : Bool
  /-- Art. 153: tabla de controles, letras a) a d). -/
  controles : List Control
  /-- Art. 154: quién nombra al Delegado. -/
  delegadoNombradoPor : Organo
  /-- Art. 154: el Delegado dirige la Administración del Estado en el
  territorio de la Comunidad. -/
  delegadoDirigeAdministracionEstatal : Bool
  /-- Art. 155.1: supuestos que abren la coerción. -/
  supuestos155 : List Supuesto155
  /-- Art. 155.1: quién adopta las medidas. -/
  organo155 : Organo
  /-- Art. 155.1: se exige requerimiento previo al Presidente de la
  Comunidad. -/
  requerimientoPrevio155 : Bool
  /-- Art. 155.1: mayoría del Senado que aprueba las medidas. -/
  mayoria155 : Mayoria
  /-- Art. 155.2: el Gobierno puede dar instrucciones a todas las autoridades
  autonómicas para ejecutar las medidas. -/
  instrucciones155 : Bool
  /-- Art. 156.1: las Comunidades gozan de autonomía financiera. -/
  autonomiaFinanciera : Bool
  /-- Art. 156.1: principios a los que se sujeta. -/
  principiosFinancieros : List PrincipioFinanciero
  /-- Art. 156.2: funciones tributarias estatales en que pueden actuar como
  delegados o colaboradores. -/
  funcionesDelegables156 : List FuncionTributaria
  /-- Art. 157.1: recursos de las Comunidades, cada uno con su letra. -/
  recursos : List (Recurso × Letra157)
  /-- Art. 157.2: prohibidas las medidas tributarias sobre bienes situados
  fuera de su territorio. -/
  vedaBienesFueraDelTerritorio : Bool
  /-- Art. 157.2: prohibidas las que supongan obstáculo para la libre
  circulación de mercancías o servicios. -/
  vedaObstaculoLibreCirculacion : Bool
  /-- Art. 157.3: norma que puede regular las competencias financieras. -/
  normaFinanciacion : Norma
  /-- Art. 157.3: lo que esa norma puede regular. -/
  objetoLey157 : List ObjetoLey157
  /-- Art. 158.1: criterios de la asignación presupuestaria a las
  Comunidades. -/
  criteriosAsignacion : List CriterioAsignacion
  /-- Art. 158.2: "se constituirá" un Fondo de Compensación. -/
  fondoObligatorio : Bool
  /-- Art. 158.2: destino de los recursos del Fondo. -/
  fondoDestino : DestinoGasto
  /-- Art. 158.2: quién distribuye los recursos del Fondo. -/
  fondoDistribuidoPor : Organo
  /-- Art. 158.2: entre quiénes se distribuyen. -/
  fondoBeneficiarios : List Beneficiario
  deriving Repr

/-- Los arts. 148 a 158 en vigor.

INTERPRETACIÓN (art. 149.1): las marcas de cada materia se toman de su
renglón: `bases` si dice "bases" o "básic-"; `legislacion` si dice
"legislación" sin "básica"; `sinPerjuicio` si dice "sin perjuicio". Un
`#guard` las recalcula desde `CE78.Texto`. En la 1.ª, "condiciones básicas"
cuenta como `bases`; se rechaza tratarla como reserva sin límite, que borra
el adjetivo.

INTERPRETACIÓN (art. 149.1.22.ª): el renglón dice "La legislación, ordenación
y concesión de recursos y aprovechamientos hidráulicos [...] y la
autorización de las instalaciones eléctricas". Junto a la legislación reserva
funciones de ejecución sobre lo mismo (ordenar, conceder, autorizar), así que
no queda ejecución sin reservar y la regla es de reserva plena, sin marcas.
Se rechaza marcarla `legislacion` por contener la palabra, que abriría a los
Estatutos la concesión de aguas intercomunitarias. La marca `legislacion`
solo vale cuando el renglón reserva la legislación y ninguna función de
ejecución sobre esa misma materia. En los renglones mixtos (12.ª, 16.ª, 18.ª)
la marca se mantiene: la legislación y lo reservado por entero recaen sobre
materias distintas del mismo renglón (pesas y medidas frente a hora oficial;
productos farmacéuticos frente a sanidad exterior; expropiación forzosa
frente a procedimiento común), y la ejecución de la legislada sigue sin
nombrar.

INTERPRETACIÓN (art. 150.1): "ley estatal" es una ley de las Cortes
Generales, ordinaria u orgánica. Se rechaza admitir el decreto-ley o el
decreto legislativo, porque quien atribuye la facultad son "las Cortes
Generales".

INTERPRETACIÓN (art. 151.1): "al menos, la mayoría del censo electoral" es
más de la mitad del censo de la provincia. Se rechaza que baste la mitad
exacta.

INTERPRETACIÓN (art. 151.2.4.º y 5.º): "la mayoría de los votos válidamente
emitidos" es más de la mitad de los votos válidos, blancos incluidos
(`mayoriaReferendumEstatuto := .absoluta`, medida sobre los votos válidos de
la provincia). El texto fija la base del cómputo, "los votos válidamente
emitidos", y el voto en blanco es un voto válido. Se rechaza la lectura "más
síes que noes", que saca los votos en blanco de esa base y deja aprobar un
Estatuto con menos de la mitad de los votos válidos. La lectura es discutible
y por eso es un dato de `Reglas`: con `mayoriaReferendumEstatuto := .simple`
el comprobador aplica la alternativa, y un ejemplo más abajo fija el caso en
que las dos difieren.

INTERPRETACIÓN (art. 151.2.4.º): el "voto de ratificación" de cada Pleno no
fija mayoría; se aplica la regla general del art. 79.2 (mayoría simple,
`mayoriaRatificacion151 := .simple`). Se rechaza exigir la mayoría absoluta
del Congreso del art. 81.2 por ser el Estatuto una ley orgánica: el art. 81.2
la pide para "la aprobación, modificación o derogación" de las leyes
orgánicas "en una votación final sobre el conjunto del proyecto", y aquí los
Plenos no tramitan un proyecto sino que ratifican un texto ya acordado y
aprobado en referéndum; además el art. 81.2 solo habla del Congreso y el
art. 151.2.4.º trata igual a los dos Plenos. La lectura es discutible y por
eso es un dato de `Reglas`: con `mayoriaRatificacion151 := .absoluta` el
comprobador aplica la alternativa.

INTERPRETACIÓN (art. 152.3): una "agrupación de municipios limítrofes" tiene
al menos dos municipios. Se rechaza la circunscripción de un solo municipio.

INTERPRETACIÓN (art. 153 c): "la jurisdicción contencioso-administrativa" se
registra como `Organo.juecesYTribunales`; `Base` no distingue órdenes
jurisdiccionales. -/
def vigente : Reglas where
  asumibles148 := Materia148.todas
  plazoAmpliacion := anios 5
  ampliacionPorReforma := true
  exclusivas149 := [
    ⟨.condicionesBasicasIgualdad, [.bases]⟩,
    ⟨.nacionalidadExtranjeria, []⟩,
    ⟨.relacionesInternacionales, []⟩,
    ⟨.defensa, []⟩,
    ⟨.administracionJusticia, []⟩,
    ⟨.legislacionMercantilPenalProcesal, [.legislacion, .sinPerjuicio]⟩,
    ⟨.legislacionLaboral, [.legislacion, .sinPerjuicio]⟩,
    ⟨.legislacionCivil, [.bases, .legislacion, .sinPerjuicio]⟩,
    ⟨.propiedadIntelectualIndustrial, [.legislacion]⟩,
    ⟨.aduanasComercioExterior, []⟩,
    ⟨.sistemaMonetarioCredito, [.bases]⟩,
    ⟨.pesasMedidasHora, [.legislacion]⟩,
    ⟨.planificacionEconomica, [.bases]⟩,
    ⟨.haciendaGeneral, []⟩,
    ⟨.investigacionCientifica, []⟩,
    ⟨.sanidad, [.bases, .legislacion]⟩,
    ⟨.seguridadSocial, [.bases, .sinPerjuicio]⟩,
    ⟨.administracionesPublicas, [.bases, .legislacion, .sinPerjuicio]⟩,
    ⟨.pescaMaritima, [.sinPerjuicio]⟩,
    ⟨.marinaPuertosAeropuertos, []⟩,
    ⟨.transportesComunicaciones, []⟩,
    ⟨.aguasEnergiaSupracomunitarias, []⟩,
    ⟨.medioAmbienteMontes, [.bases, .sinPerjuicio]⟩,
    ⟨.obrasPublicasInteresGeneral, []⟩,
    ⟨.regimenMineroEnergetico, [.bases]⟩,
    ⟨.armasExplosivos, []⟩,
    ⟨.mediosComunicacion, [.bases, .sinPerjuicio]⟩,
    ⟨.patrimonioCultural, [.sinPerjuicio]⟩,
    ⟨.seguridadPublica, [.sinPerjuicio]⟩,
    ⟨.titulosAcademicosEducacion, [.bases]⟩,
    ⟨.estadisticaEstatal, []⟩,
    ⟨.autorizacionReferendum, []⟩]
  culturaDeberEstatal := true
  comunicacionCulturalDeAcuerdo := true
  residualEstatutaria := true
  titularResidual := some .estado
  prevalenciaEstatal := true
  supletoriedadEstatal := true
  organoLeyMarco := .cortesGenerales
  normasLeyMarco := [.leyOrdinaria, .leyOrganica]
  leyMarcoExigeControl := true
  normaTransferencia := .leyOrganica
  transferenciaExigeMedios := true
  transferenciaExigeControl := true
  mayoriaArmonizacion := .absoluta
  armonizacionAlcanzaAutonomicas := true
  via151SinEspera := true
  iniciativa151ExigeDiputaciones := true
  fraccionMunicipios151 := (3, 4)
  mayoriaCenso151 := .absoluta
  mayoriaReferendumIniciativa := .absoluta
  mayoriaAsamblea151 := .absoluta
  plazoComision151 := meses 2
  mayoriaReferendumEstatuto := .absoluta
  mayoriaRatificacion151 := .simple
  constitucionEntreRestantes := true
  instituciones152 := [.asambleaLegislativa, .consejoDeGobierno, .presidente,
    .tribunalSuperiorDeJusticia]
  asambleaSufragioUniversal := true
  asambleaProporcional := true
  asambleaRepresentaZonas := true
  presidenteElegidoPor := .asambleaAutonomica
  presidenteDeEntreMiembros := true
  presidenteNombradoPor := .rey
  responsablesAnte := .asambleaAutonomica
  reformaSoloPorProcedimientoPropio := true
  reformaConReferendum := true
  minimoMunicipiosAgrupacion := 2
  circunscripcionesConPersonalidad := true
  controles := [
    ⟨.disposicionesConFuerzaDeLey, .tribunalConstitucional, none⟩,
    ⟨.funcionesDelegadas, .gobierno, some .consejoDeEstado⟩,
    ⟨.administracionYReglamentos, .juecesYTribunales, none⟩,
    ⟨.economicaYPresupuestaria, .tribunalDeCuentas, none⟩]
  delegadoNombradoPor := .gobierno
  delegadoDirigeAdministracionEstatal := true
  supuestos155 := [.incumplimientoObligaciones, .atentadoGraveInteresGeneral]
  organo155 := .gobierno
  requerimientoPrevio155 := true
  mayoria155 := .absoluta
  instrucciones155 := true
  autonomiaFinanciera := true
  principiosFinancieros := [.coordinacionConHaciendaEstatal, .solidaridadEntreEspanoles]
  funcionesDelegables156 := [.recaudacion, .gestion, .liquidacion]
  recursos := [
    (.impuestosCedidos, .a), (.recargosSobreImpuestosEstatales, .a),
    (.participacionesEnIngresosDelEstado, .a),
    (.impuestosPropios, .b), (.tasas, .b), (.contribucionesEspeciales, .b),
    (.transferenciasFondoCompensacion, .c), (.asignacionesPresupuestosGenerales, .c),
    (.rendimientosPatrimonio, .d), (.ingresosDerechoPrivado, .d),
    (.operacionesDeCredito, .e)]
  vedaBienesFueraDelTerritorio := true
  vedaObstaculoLibreCirculacion := true
  normaFinanciacion := .leyOrganica
  objetoLey157 := [.ejercicioCompetenciasFinancieras, .resolucionDeConflictos,
    .colaboracionFinanciera]
  criteriosAsignacion := [.volumenServiciosEstatalesAsumidos,
    .nivelMinimoServiciosFundamentales]
  fondoObligatorio := true
  fondoDestino := .inversion
  fondoDistribuidoPor := .cortesGenerales
  fondoBeneficiarios := [.comunidadAutonoma, .provincia]

/-! ## Las listas frente al texto generado -/

/-- Renglones numerados de un apartado de `CE78.Texto`, sin el encabezado. -/
def renglones (ref : Ref) : List String :=
  match texto.find? (·.ref == ref) with
  | some a => (a.texto.splitOn "\n").drop 1
  | none => []

/-- Veces que `sub` aparece en `s`. -/
def veces (s sub : String) : Nat := (s.splitOn sub).length - 1

/-- Art. 149.1: giros con que un renglón reserva al Estado, junto a la
legislación, funciones de ejecución sobre la misma materia. Solo los usa la
regla 22.ª ("legislación, ordenación y concesión de recursos", "autorización
de las instalaciones"). -/
def girosDeEjecucion : List String := ["ordenación y concesión", "autorización de"]

/-- Art. 149.1: el renglón reserva funciones de ejecución junto a la
legislación. -/
def reservaEjecucion (l : String) : Bool := girosDeEjecucion.any (veces l · > 0)

/-- Art. 149.1: marcas que contiene un renglón de la lista, leídas del
texto. La marca `legislacion` exige que el renglón nombre la legislación sin
"básica" y que no reserve además funciones de ejecución. -/
def reservasDelRenglon (l : String) : List Reserva :=
  (if veces l "Bases" + veces l "bases" + veces l "básic" > 0 then [.bases] else []) ++
  (if veces l "egislación" > veces l "egislación básica" && !reservaEjecucion l
    then [.legislacion] else []) ++
  (if veces l "sin perjuicio" > 0 then [.sinPerjuicio] else [])

/-- Cada renglón empieza por su ordinal ("1.ª", "2.ª", ...). -/
def renglonesOrdenados (ls : List String) : Bool :=
  (List.range ls.length).all fun i => (ls.getD i "").startsWith s!"{i + 1}.ª "

#guard (renglones (art 148 1)).length == vigente.asumibles148.length
#guard renglonesOrdenados (renglones (art 148 1))
#guard (renglones (art 149 1)).length == vigente.exclusivas149.length
#guard renglonesOrdenados (renglones (art 149 1))
#guard (renglones (art 149 1)).map reservasDelRenglon == vigente.exclusivas149.map (·.reservas)
#guard vigente.exclusivas149.map (·.materia) == Materia149.todas
-- La regla 22.ª es la única que reserva ejecución junto a la legislación.
#guard (renglones (art 149 1)).map reservaEjecucion ==
  (List.range 32).map (· == 21)
#guard reservasDelRenglon ((renglones (art 149 1)).getD 21 "") == []

/-! ## Reparto de competencias (arts. 148 y 149) -/

/-- Aquello sobre lo que se tiene competencia.

INTERPRETACIÓN (art. 149.1): cada regla de la lista se parte en lo que su
texto reserva al Estado (`reservado`) y lo que deja sin reservar
(`noReservado`: la ejecución cuando solo reserva "legislación", el desarrollo
cuando solo reserva "bases", lo salvado por un "sin perjuicio"). Se rechaza
tratar las treinta y dos materias como bloques indivisibles del Estado, que
deja sin objeto las salvedades del propio art. 149.1. -/
inductive Objeto where
  /-- Una materia de la lista del art. 148.1. -/
  | lista148 (m : Materia148)
  /-- Lo que la regla `m` del art. 149.1 reserva al Estado. -/
  | reservado (m : Materia149)
  /-- Lo que la regla `m` del art. 149.1 no reserva al Estado. -/
  | noReservado (m : Materia149)
  /-- Una materia que no nombran ni el art. 148.1 ni el art. 149.1. -/
  | innominada (id : Nat)
  deriving DecidableEq, Repr

/-- Un Estatuto de Autonomía, en lo que importa al reparto de competencias. -/
structure Estatuto where
  /-- Aprobado por el procedimiento del art. 151. -/
  via151 : Bool
  /-- Competencias que el Estatuto asume. -/
  asumidas : List Objeto
  /-- De ellas, las que asume como exclusivas (art. 149.3). -/
  exclusivas : List Objeto := []
  deriving Repr

/-- Art. 149.1: marcas de la regla de `m`, o `none` si la materia no está
atribuida al Estado. -/
def Reglas.reservas (r : Reglas) (m : Materia149) : Option (List Reserva) :=
  (r.exclusivas149.find? (·.materia == m)).map (·.reservas)

/-- Art. 149.1: la materia está reservada al Estado entera, sin marca
alguna. -/
def Reglas.plena (r : Reglas) (m : Materia149) : Bool := r.reservas m == some []

/-- Art. 149.3: el objeto está atribuido expresamente al Estado. De una
materia de reserva plena lo está también la parte `noReservado`, que es
vacía. -/
def Reglas.atribuidoAlEstado (r : Reglas) : Objeto → Bool
  | .reservado m => (r.reservas m).isSome
  | .noReservado m => r.plena m
  | .lista148 _ => false
  | .innominada _ => false

/-- Art. 148.1: el objeto está en la lista que toda Comunidad puede asumir. -/
def Reglas.enLista148 (r : Reglas) : Objeto → Bool
  | .lista148 m => r.asumibles148.contains m
  | _ => false

/-- Arts. 148.2 y 151.1: la Comunidad puede moverse ya en todo el marco del
art. 149, por haber transcurrido el plazo o por haber seguido la vía del
art. 151.

INTERPRETACIÓN (art. 148.2): los cinco años se cuentan desde la aprobación
del Estatuto, y `anios` son años completos transcurridos. El texto no fija el
día inicial; se rechaza contarlos desde la entrada en vigor de la
Constitución, que haría el plazo igual para todas las Comunidades con
independencia de cuándo se constituyan.

INTERPRETACIÓN (art. 148.2): el plazo se mide en años, la unidad del texto.
Un plazo enmendado a otra unidad no se convierte y no se tiene por
transcurrido; se rechaza comparar la cantidad sin su unidad. -/
def Reglas.marcoCompleto (r : Reglas) (via151 : Bool) (anios : Nat) : Bool :=
  (via151 && r.via151SinEspera) ||
  (r.plazoAmpliacion.unidad == .anios && decide (r.plazoAmpliacion.cantidad ≤ anios))

/-- Arts. 148.1, 148.2 y 149.3: un Estatuto puede asumir el objeto.

INTERPRETACIÓN (arts. 148.1 y 148.2): antes de alcanzar el marco completo,
la lista del art. 148.1 es el techo de lo asumible. Se rechaza leer el
art. 148.1 como lista de ejemplos que no limita, porque dejaría sin efecto el
plazo del art. 148.2 y la dispensa del art. 151.1.

INTERPRETACIÓN (art. 149.3): "no atribuidas expresamente al Estado por esta
Constitución" se mide aquí contra el art. 149.1; las atribuciones que hacen
otros Títulos entran al integrar. -/
def Reglas.asumible (r : Reglas) (via151 : Bool) (anios : Nat) (o : Objeto) : Bool :=
  r.enLista148 o ||
  (!r.atribuidoAlEstado o && r.residualEstatutaria && r.marcoCompleto via151 anios)

/-- Art. 149.3: a quién corresponde el objeto. A la Comunidad si su Estatuto
lo asume y puede asumirlo; en otro caso, al titular residual. Sin cláusula
residual (`titularResidual = none`) lo no asumido no tiene titular. -/
def Reglas.titular (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto) :
    Option Titular :=
  if e.asumidas.contains o && r.asumible e.via151 anios o then some .comunidad
  else r.titularResidual

/-- Art. 149.3: qué norma prevalece en caso de conflicto sobre el objeto. La
autonómica solo si la Comunidad es titular y lo tiene atribuido como
competencia exclusiva.

INTERPRETACIÓN: "atribuido a la exclusiva competencia de éstas" exige que el
Estatuto califique la competencia de exclusiva y que además pueda asumirla.
Se rechaza que baste la calificación del Estatuto sobre un objeto que no
puede asumir. -/
def Reglas.prevalece (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto) :
    Option Titular :=
  if r.prevalenciaEstatal &&
      !(r.titular e anios o == some .comunidad && e.exclusivas.contains o) then some .estado
  else r.titular e anios o

/-- Art. 149.3: derecho aplicable a un objeto según haya norma autonómica y
norma estatal. Con las dos, la que prevalece; solo con la estatal, esta rige
como propia o como supletoria; solo con la autonómica, esta rige si la
Comunidad es titular. `none` es una laguna.

INTERPRETACIÓN: la norma autonómica dictada sobre un objeto del que la
Comunidad no es titular no es derecho aplicable, haya o no norma estatal. Se
rechaza tenerla por aplicable por el solo hecho de existir, que dejaría a una
Comunidad regir la defensa con tal de que el Estado no hubiera legislado. -/
def Reglas.aplicable (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto)
    (hayAutonomica hayEstatal : Bool) : Option Titular :=
  match hayAutonomica, hayEstatal with
  | true, true =>
    match r.prevalece e anios o with
    | some t => some t
    | none => if r.supletoriedadEstatal then some .estado else none
  | true, false => if r.titular e anios o == some .comunidad then some .comunidad else none
  | false, true =>
    if r.titular e anios o == some .estado || r.supletoriedadEstatal then some .estado else none
  | false, false => none

/-- Art. 148.2: una ampliación de competencias es válida si se hace por la
vía exigida, "mediante la reforma de sus Estatutos" (`porReforma` dice si el
caso lo es), y todo lo que añade es asumible en ese momento.

INTERPRETACIÓN: si la ampliación se ha hecho por reforma del Estatuto es un
hecho del caso; el procedimiento de esa reforma lo rigen los arts. 147.3 y
152.2. Se rechaza dar por reformado el Estatuto por el solo hecho de comparar
dos textos. -/
def Reglas.ampliacionValida (r : Reglas) (antes despues : Estatuto) (anios : Nat)
    (porReforma : Bool) : Bool :=
  (!r.ampliacionPorReforma || porReforma) &&
  despues.asumidas.all fun o => antes.asumidas.contains o || r.asumible despues.via151 anios o

/-! ## Leyes del art. 150 -/

/-- Una ley marco del art. 150.1. -/
structure LeyMarco where
  aprobadaPor : Organo
  norma : Norma
  /-- Fija principios, bases y directrices. -/
  fijaPrincipios : Bool
  /-- Establece la modalidad del control de las Cortes. -/
  modalidadControl : Bool
  deriving Repr

/-- Art. 150.1: la ley marco es válida sobre el objeto: materia de competencia
estatal, ley de las Cortes con principios y con modalidad de control. -/
def Reglas.leyMarcoValida (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto)
    (l : LeyMarco) : Bool :=
  r.titular e anios o == some .estado && l.aprobadaPor == r.organoLeyMarco &&
  r.normasLeyMarco.contains l.norma && l.fijaPrincipios &&
  (!r.leyMarcoExigeControl || l.modalidadControl)

/-- Una ley de transferencia o delegación del art. 150.2. -/
structure Transferencia where
  norma : Norma
  /-- La facultad es, por su naturaleza, susceptible de transferencia o
  delegación. -/
  susceptible : Bool
  /-- Prevé la transferencia de medios financieros. -/
  mediosFinancieros : Bool
  /-- Prevé las formas de control que se reserva el Estado. -/
  formasDeControl : Bool
  deriving Repr

/-- Art. 150.2: la transferencia o delegación es válida sobre el objeto:
materia de titularidad estatal, ley orgánica, facultad susceptible, medios
financieros y formas de control. -/
def Reglas.transferenciaValida (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto)
    (t : Transferencia) : Bool :=
  r.titular e anios o == some .estado && t.norma == r.normaTransferencia && t.susceptible &&
  (!r.transferenciaExigeMedios || t.mediosFinancieros) &&
  (!r.transferenciaExigeControl || t.formasDeControl)

/-- Arts. 149.3 y 150.2: quién ejerce las facultades sobre el objeto, dadas
las que el Estado ha transferido o delegado válidamente. La titularidad no
cambia: la da `Reglas.titular`. -/
def Reglas.ejerce (r : Reglas) (e : Estatuto) (anios : Nat)
    (delegadas : List (Objeto × Transferencia)) (o : Objeto) : Option Titular :=
  if delegadas.any (fun d => d.1 == o && r.transferenciaValida e anios o d.2) then some .comunidad
  else r.titular e anios o

/-- Votaciones de las dos Cámaras sobre un mismo asunto. -/
structure DosCamaras where
  congreso : Votacion
  senado : Votacion
  deriving Repr

/-- Una ley de armonización del art. 150.3. -/
structure Armonizacion where
  /-- Lo exige el interés general. -/
  interesGeneral : Bool
  /-- Apreciación de la necesidad por cada Cámara. -/
  apreciacion : DosCamaras
  deriving Repr

/-- Art. 150.3: la ley de armonización puede dictarse sobre el objeto: cada
Cámara aprecia la necesidad por la mayoría exigida, y la materia es estatal o
la armonización alcanza a las autonómicas. -/
def Reglas.armonizacionValida (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto)
    (a : Armonizacion) : Bool :=
  a.interesGeneral &&
  r.mayoriaArmonizacion.alcanzada a.apreciacion.congreso &&
  r.mayoriaArmonizacion.alcanzada a.apreciacion.senado &&
  (r.armonizacionAlcanzaAutonomicas || r.titular e anios o == some .estado)

/-! ## Iniciativa del art. 151.1 -/

/-- Datos de una provincia en la iniciativa del art. 151.1. -/
structure ProvinciaIniciativa where
  /-- La Diputación u órgano interinsular acuerda la iniciativa. -/
  diputacion : Bool
  municipios : Nat
  municipiosAFavor : Nat
  /-- Censo electoral de la provincia. -/
  censo : Nat
  /-- Censo de los municipios que acuerdan la iniciativa. -/
  censoAFavor : Nat
  /-- Votos afirmativos en el referéndum de ratificación de la iniciativa. -/
  afirmativos : Nat
  deriving Repr

/-- La iniciativa del art. 151.1. -/
structure Iniciativa151 where
  /-- Meses completos transcurridos desde el primer acuerdo de una
  Corporación local (art. 143.2) hasta reunir los acuerdos. -/
  meses : Nat
  provincias : List ProvinciaIniciativa
  deriving Repr

/-- Art. 151.1: la provincia reúne Diputación, fracción de municipios y censo
que representan. -/
def Reglas.provinciaAcuerda (r : Reglas) (p : ProvinciaIniciativa) : Bool :=
  (!r.iniciativa151ExigeDiputaciones || p.diputacion) &&
  decide (r.fraccionMunicipios151.2 * p.municipiosAFavor ≥
    r.fraccionMunicipios151.1 * p.municipios) &&
  r.mayoriaCenso151.alcanzada
    { miembros := p.censo, presentes := p.censo, aFavor := p.censoAFavor }

/-- Art. 151.1: la provincia ratifica la iniciativa en referéndum. La mayoría
se cuenta sobre los electores, no sobre los votantes. -/
def Reglas.provinciaRatifica (r : Reglas) (p : ProvinciaIniciativa) : Bool :=
  r.mayoriaReferendumIniciativa.alcanzada
    { miembros := p.censo, presentes := p.censo, aFavor := p.afirmativos }

/-- Art. 151.1: la iniciativa abre la vía del art. 151: acordada dentro del
plazo del art. 143.2 (que se recibe como parámetro, por ser de otro módulo) y
ratificada en cada una de las provincias afectadas.

INTERPRETACIÓN: "dentro del plazo del artículo 143.2" alcanza a los acuerdos
de Diputaciones y municipios, no al referéndum, que es posterior a la
iniciativa que ratifica. Se rechaza exigir el referéndum dentro de los seis
meses.

INTERPRETACIÓN: el art. 151.1 remite al plazo del art. 143.2 y se cuenta
igual que allí (`Organizacion.Reglas.iniciativaValida`): en meses completos
transcurridos desde el primer acuerdo, y se está en plazo mientras no se
hayan completado los del plazo. Se rechaza admitir `meses = 6`, que daría por
buenos acuerdos tardíos, y se rechaza comparar la cantidad de un plazo que no
esté expresado en meses. -/
def Reglas.iniciativa151 (r : Reglas) (plazo143 : Plazo) (i : Iniciativa151) : Bool :=
  plazo143.unidad == .meses && decide (i.meses < plazo143.cantidad) &&
  !i.provincias.isEmpty &&
  i.provincias.all fun p => r.provinciaAcuerda p && r.provinciaRatifica p

/-! ## Elaboración del Estatuto (art. 151.2 y 151.3) -/

/-- Resultado del referéndum del Estatuto en una provincia. -/
structure ReferendumProvincia where
  /-- Identificador de la provincia. -/
  provincia : Nat
  /-- Votos válidamente emitidos. -/
  validos : Nat
  afirmativos : Nat
  negativos : Nat
  deriving Repr

/-- La tramitación del art. 151.2. -/
structure Tramite151 where
  /-- 1.º Votación del proyecto en la Asamblea de Parlamentarios. -/
  asamblea : Votacion
  /-- 2.º Meses que la Comisión Constitucional tarda en examinarlo. -/
  mesesComision : Nat
  /-- 2.º Hay común acuerdo con la delegación de la Asamblea proponente. -/
  acuerdoComision : Bool
  /-- 5.º A falta de acuerdo, las Cortes aprueban el texto tramitado como
  proyecto de ley. -/
  aprobadoPorCortes : Bool := false
  /-- 3.º y 5.º Referéndum en las provincias del ámbito territorial. -/
  referendum : List ReferendumProvincia
  /-- 4.º Voto de ratificación de los Plenos. -/
  ratificacion : Option DosCamaras := none
  deriving Repr

/-- En qué acaba la tramitación del art. 151.2. -/
inductive Resultado151 where
  /-- 1.º La Asamblea de Parlamentarios no acuerda el proyecto. -/
  | sinProyecto
  /-- 5.º Las Cortes no aprueban el texto. -/
  | rechazadoPorCortes
  /-- 4.º y 5.º Ninguna provincia lo aprueba. -/
  | rechazadoEnReferendum
  /-- 4.º Aprobado en referéndum, a falta del voto de los Plenos. -/
  | pendienteDeRatificacion
  /-- 4.º Algún Pleno no lo ratifica. -/
  | noRatificado
  /-- Sancionado y promulgado como ley; la Comunidad se constituye entre las
  provincias indicadas (art. 151.3). -/
  | promulgado (provincias : List Nat)
  deriving DecidableEq, Repr

/-- Art. 151.2.4.º y 5.º: la provincia aprueba el proyecto por la mayoría de
los votos válidamente emitidos. -/
def Reglas.provinciaAprueba (r : Reglas) (p : ReferendumProvincia) : Bool :=
  r.mayoriaReferendumEstatuto.alcanzada
    { miembros := p.validos, presentes := p.validos, aFavor := p.afirmativos,
      enContra := p.negativos }

/-- Art. 151.3: provincias entre las que puede constituirse la Comunidad. Si
la regla del art. 151.3 no rige, solo valen todas o ninguna.

INTERPRETACIÓN (art. 151.3): "entre las restantes" son las provincias que sí
aprobaron, y basta que quede una. Se rechaza exigir que queden al menos dos,
que el texto no dice; la forma la remite a la ley orgánica. -/
def Reglas.aprobantes (r : Reglas) (ps : List ReferendumProvincia) : List Nat :=
  if r.constitucionEntreRestantes || ps.all r.provinciaAprueba then
    (ps.filter r.provinciaAprueba).map (·.provincia)
  else []

/-- Art. 151.2.2.º y 3.º: hay acuerdo en la Comisión Constitucional dentro del
plazo, y el texto va a referéndum por la vía del párrafo 4.º.

INTERPRETACIÓN: el plazo de dos meses es preclusivo: el acuerdo alcanzado
fuera de plazo no cuenta y abre el párrafo 5.º. Se rechaza tratar el plazo
como indicativo.

INTERPRETACIÓN: `mesesComision` se compara con un plazo expresado en meses;
con el plazo en otra unidad no hay acuerdo en plazo. Se rechaza comparar la
cantidad sin su unidad. -/
def Reglas.viaAcuerdo (r : Reglas) (t : Tramite151) : Bool :=
  t.acuerdoComision && r.plazoComision151.unidad == .meses &&
  decide (t.mesesComision ≤ r.plazoComision151.cantidad)

/-- Art. 151.2.4.º: los Plenos de ambas Cámaras ratifican el texto. -/
def Reglas.ratifican (r : Reglas) (c : DosCamaras) : Bool :=
  r.mayoriaRatificacion151.alcanzada c.congreso &&
  r.mayoriaRatificacion151.alcanzada c.senado

/-- Art. 151.2 y 151.3: resultado de la tramitación.

INTERPRETACIÓN (art. 151.2.5.º): la tramitación "como proyecto de ley ante
las Cortes Generales" se recibe como dato (`aprobadoPorCortes`); sus mayorías
son las del procedimiento legislativo, que regula otro Título. -/
def Reglas.resultado151 (r : Reglas) (t : Tramite151) : Resultado151 :=
  if !r.mayoriaAsamblea151.alcanzada t.asamblea then .sinProyecto
  else if r.viaAcuerdo t then
    if (r.aprobantes t.referendum).isEmpty then .rechazadoEnReferendum
    else match t.ratificacion with
      | none => .pendienteDeRatificacion
      | some c => if r.ratifican c then .promulgado (r.aprobantes t.referendum)
          else .noRatificado
  else if !t.aprobadoPorCortes then .rechazadoPorCortes
  else if (r.aprobantes t.referendum).isEmpty then .rechazadoEnReferendum
  else .promulgado (r.aprobantes t.referendum)

/-! ## Organización institucional (art. 152) -/

/-- El diseño institucional que establece un Estatuto. -/
structure Organizacion where
  instituciones : List Institucion
  sufragioUniversal : Bool
  representacionProporcional : Bool
  representaZonas : Bool
  presidenteElegidoPor : Organo
  presidenteDeEntreMiembros : Bool
  presidenteNombradoPor : Organo
  responsablesAnte : Organo
  deriving Repr

/-- Art. 152.1: el diseño tiene las instituciones y los rasgos exigidos. -/
def Reglas.organizacionConforme (r : Reglas) (o : Organizacion) : Bool :=
  r.instituciones152.all o.instituciones.contains &&
  (!r.asambleaSufragioUniversal || o.sufragioUniversal) &&
  (!r.asambleaProporcional || o.representacionProporcional) &&
  (!r.asambleaRepresentaZonas || o.representaZonas) &&
  o.presidenteElegidoPor == r.presidenteElegidoPor &&
  (!r.presidenteDeEntreMiembros || o.presidenteDeEntreMiembros) &&
  o.presidenteNombradoPor == r.presidenteNombradoPor &&
  o.responsablesAnte == r.responsablesAnte

/-- Art. 152.1: la organización de un Estatuto es admisible.

INTERPRETACIÓN: el art. 152.1 obliga a "los Estatutos aprobados por el
procedimiento a que se refiere el artículo anterior". Se rechaza extenderlo a
los demás Estatutos, cuya organización se rige por el art. 147.2 c). -/
def Reglas.organizacionAdmisible (r : Reglas) (e : Estatuto) (o : Organizacion) : Bool :=
  !e.via151 || r.organizacionConforme o

/-- Una reforma de Estatuto. -/
structure ReformaEstatuto where
  /-- Sigue el procedimiento que el propio Estatuto establece. -/
  procedimientoPropio : Bool
  /-- Aprobada en referéndum entre los electores de los censos
  correspondientes. -/
  referendum : Bool
  deriving Repr

/-- Art. 152.2: la reforma de un Estatuto del art. 151 es válida. A los demás
Estatutos este apartado no les impone nada (los rige el art. 147.3). -/
def Reglas.reformaValida152 (r : Reglas) (e : Estatuto) (x : ReformaEstatuto) : Bool :=
  !e.via151 ||
  ((!r.reformaSoloPorProcedimientoPropio || x.procedimientoPropio) &&
   (!r.reformaConReferendum || x.referendum))

/-- Art. 152.3: una circunscripción territorial propia puede establecerse por
agrupación de `municipios` municipios, limítrofes o no. -/
def Reglas.circunscripcionValida (r : Reglas) (municipios : Nat) (limitrofes : Bool) : Bool :=
  limitrofes && decide (r.minimoMunicipiosAgrupacion ≤ municipios)

/-! ## Control (art. 153) y Delegado del Gobierno (art. 154) -/

/-- Art. 153: órgano que controla una clase de actividad. -/
def Reglas.controlador (r : Reglas) (a : Actividad) : Option Organo :=
  (r.controles.find? (·.actividad == a)).map (·.organo)

/-- Art. 153: dictamen previo que exige el control de esa actividad. -/
def Reglas.dictamenPrevio (r : Reglas) (a : Actividad) : Option Organo :=
  (r.controles.find? (·.actividad == a)).bind (·.dictamenPrevio)

/-- Art. 153: el órgano `o` puede ejercer el control de la actividad `a`,
habiendo recabado los dictámenes de `dictamenes`. -/
def Reglas.controlValido (r : Reglas) (a : Actividad) (o : Organo)
    (dictamenes : List Organo) : Bool :=
  r.controlador a == some o &&
  match r.dictamenPrevio a with
  | some d => dictamenes.contains d
  | none => true

/-- Art. 154: el órgano `o` nombra al Delegado que dirige la Administración
del Estado en el territorio de la Comunidad. -/
def Reglas.nombraDelegado (r : Reglas) (o : Organo) : Bool :=
  r.delegadoDirigeAdministracionEstatal && o == r.delegadoNombradoPor

/-! ## Coerción estatal (art. 155) -/

/-- La tramitación del art. 155.1. -/
structure Tramite155 where
  /-- Supuesto que se imputa a la Comunidad, si lo hay. -/
  supuesto : Option Supuesto155
  /-- El Gobierno ha requerido al Presidente de la Comunidad. -/
  requerimiento : Bool
  /-- El requerimiento ha sido atendido. -/
  atendido : Bool
  /-- Votación del Senado sobre las medidas, si se ha celebrado. -/
  senado : Option Votacion := none
  deriving Repr

/-- Estado de la tramitación del art. 155.1. -/
inductive Fase155 where
  /-- No concurre ninguno de los supuestos. -/
  | sinSupuesto
  /-- Falta el requerimiento previo al Presidente de la Comunidad. -/
  | faltaRequerimiento
  /-- El requerimiento fue atendido: no proceden medidas. -/
  | atendido
  /-- Desatendido el requerimiento, falta la votación del Senado. -/
  | pendienteDelSenado
  /-- El Senado no alcanza la mayoría. -/
  | rechazadoPorElSenado
  /-- El Gobierno puede adoptar las medidas necesarias. -/
  | autorizado
  deriving DecidableEq, Repr

/-- Art. 155.1: fase en que está la tramitación.

INTERPRETACIÓN: atendido el requerimiento, el procedimiento termina aunque el
Senado haya votado. Se rechaza que la aprobación del Senado valga con el
requerimiento atendido, porque el texto la prevé "en el caso de no ser
atendido". -/
def Reglas.fase155 (r : Reglas) (t : Tramite155) : Fase155 :=
  match t.supuesto with
  | none => .sinSupuesto
  | some s =>
    if !r.supuestos155.contains s then .sinSupuesto
    else if r.requerimientoPrevio155 && !t.requerimiento then .faltaRequerimiento
    else if t.requerimiento && t.atendido then .atendido
    else match t.senado with
      | none => .pendienteDelSenado
      | some v => if r.mayoria155.alcanzada v then .autorizado else .rechazadoPorElSenado

/-- Art. 155.1: el órgano `o` puede adoptar las medidas necesarias. -/
def Reglas.medidas155 (r : Reglas) (o : Organo) (t : Tramite155) : Bool :=
  o == r.organo155 && r.fase155 t == .autorizado

/-- Art. 155.2: el órgano `o` puede dar instrucciones a todas las autoridades
de las Comunidades Autónomas para ejecutar las medidas. -/
def Reglas.instruye155 (r : Reglas) (o : Organo) (t : Tramite155) : Bool :=
  r.instrucciones155 && r.medidas155 o t

/-! ## Financiación (arts. 156 a 158) -/

/-- Art. 156.2: las Comunidades pueden actuar como delegados o colaboradores
del Estado en esa función tributaria. -/
def Reglas.delegable156 (r : Reglas) (f : FuncionTributaria) : Bool :=
  r.funcionesDelegables156.contains f

/-- Art. 157.1: letra en la que figura un recurso, si figura. -/
def Reglas.letra (r : Reglas) (x : Recurso) : Option Letra157 :=
  (r.recursos.find? (·.1 == x)).map (·.2)

/-- Art. 157.1: el recurso es uno de los de las Comunidades. -/
def Reglas.esRecurso (r : Reglas) (x : Recurso) : Bool := (r.letra x).isSome

/-- Una medida tributaria de una Comunidad Autónoma. -/
structure MedidaTributaria where
  /-- Recae sobre bienes situados fuera de su territorio. -/
  bienesFueraDelTerritorio : Bool
  /-- Supone obstáculo para la libre circulación de mercancías o servicios. -/
  obstaculoLibreCirculacion : Bool
  deriving Repr

/-- Art. 157.2: la medida tributaria no incurre en ninguna de las dos
prohibiciones. -/
def Reglas.medidaPermitida (r : Reglas) (m : MedidaTributaria) : Bool :=
  !(r.vedaBienesFueraDelTerritorio && m.bienesFueraDelTerritorio) &&
  !(r.vedaObstaculoLibreCirculacion && m.obstaculoLibreCirculacion)

/-- Art. 157.3: la norma `n` puede regular el objeto `x` de la financiación
autonómica. -/
def Reglas.regulaFinanciacion (r : Reglas) (n : Norma) (x : ObjetoLey157) : Bool :=
  n == r.normaFinanciacion && r.objetoLey157.contains x

/-- Una distribución de los recursos del Fondo de Compensación. -/
structure Distribucion where
  /-- Quién la acuerda. -/
  organo : Organo
  destino : DestinoGasto
  /-- Recursos del Fondo. -/
  recursos : Nat
  /-- Lo asignado a cada beneficiario. -/
  partidas : List (Beneficiario × Nat)
  deriving Repr

/-- Total repartido por una distribución. -/
def Distribucion.repartido (d : Distribucion) : Nat := (d.partidas.map (·.2)).sum

/-- Art. 158.2: la distribución del Fondo es válida: la acuerda el órgano
competente, con el destino fijado, entre beneficiarios admitidos y sin
repartir más de lo que hay. -/
def Reglas.distribucionValida (r : Reglas) (d : Distribucion) : Bool :=
  d.organo == r.fondoDistribuidoPor && d.destino == r.fondoDestino &&
  d.partidas.all (fun p => r.fondoBeneficiarios.contains p.1) &&
  decide (d.repartido ≤ d.recursos)

/-! ## Teoremas: las listas -/

/-- Art. 148.1: la lista tiene veintidós materias. -/
theorem materias148_son_22 : vigente.asumibles148.length = 22 := by decide

/-- Art. 149.1: la lista tiene treinta y dos materias. -/
theorem materias149_son_32 : vigente.exclusivas149.length = 32 := by decide

/-- `Materia148.todas` no omite ninguna materia. -/
theorem Materia148.en_todas (m : Materia148) : m ∈ Materia148.todas := by
  cases m <;> decide

/-- `Materia149.todas` no omite ninguna materia. -/
theorem Materia149.en_todas (m : Materia149) : m ∈ Materia149.todas := by
  cases m <;> decide

/-- Art. 148.1: los ordinales van de 1 a 22 en el orden de la lista. -/
theorem ordinales148 : Materia148.todas.map Materia148.ordinal = List.range' 1 22 := by
  decide

/-- Art. 149.1: los ordinales van de 1 a 32 en el orden de la lista. -/
theorem ordinales149 : Materia149.todas.map Materia149.ordinal = List.range' 1 32 := by
  decide

/-- Art. 149.1: toda materia de la lista está atribuida al Estado en el texto
vigente. -/
theorem reservas_vigente_isSome (m : Materia149) : (vigente.reservas m).isSome = true := by
  cases m <;> decide

/-- Art. 149.1: catorce de las treinta y dos reglas reservan la materia
entera, sin ninguna marca. -/
theorem plenas_son_14 : (Materia149.todas.filter vigente.plena).length = 14 := by decide

/-- Art. 149.1.22.ª: la regla reserva legislación, ordenación y concesión de
las aguas intercomunitarias y la autorización de las instalaciones
eléctricas: es de reserva plena y ningún Estatuto puede asumir nada de ella,
ni por la vía del art. 151. -/
example :
    vigente.plena .aguasEnergiaSupracomunitarias = true ∧
    vigente.asumible true 5 (.noReservado .aguasEnergiaSupracomunitarias) = false ∧
    vigente.titular ⟨true, [.noReservado .aguasEnergiaSupracomunitarias], []⟩ 5
      (.noReservado .aguasEnergiaSupracomunitarias) = some .estado := by decide

/-- Art. 149.1: diez reglas llevan una salvedad "sin perjuicio". -/
theorem sinPerjuicio_son_10 :
    (vigente.exclusivas149.filter (·.reservas.contains .sinPerjuicio)).length = 10 := by
  decide

/-! ## Teoremas: reparto de competencias -/

/-- Art. 149.3: ningún vacío competencial. Mientras el texto tenga cláusula
residual, todo objeto tiene titular. -/
theorem titular_total (r : Reglas) (hr : r.titularResidual.isSome = true) (e : Estatuto)
    (anios : Nat) (o : Objeto) : (r.titular e anios o).isSome = true := by
  unfold Reglas.titular
  split
  · rfl
  · exact hr

/-- Art. 149.3: el texto vigente no deja ningún objeto sin titular. -/
theorem titular_total_vigente (e : Estatuto) (anios : Nat) (o : Objeto) :
    (vigente.titular e anios o).isSome = true := titular_total vigente rfl e anios o

/-- Art. 149.3: lo que el Estatuto no asume corresponde al titular
residual. -/
theorem titular_no_asumido (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto)
    (h : e.asumidas.contains o = false) : r.titular e anios o = r.titularResidual := by
  unfold Reglas.titular
  rw [h]
  simp

/-- Art. 149.3: la cláusula residual es la que cierra el sistema. Sin ella,
lo que el Estatuto no asume queda sin titular. -/
theorem vacio_sin_residual (r : Reglas) (hr : r.titularResidual = none) (e : Estatuto)
    (anios : Nat) (o : Objeto) (h : e.asumidas.contains o = false) :
    r.titular e anios o = none := by
  rw [titular_no_asumido r e anios o h, hr]

/-- Art. 149.3: mientras el titular residual sea el Estado, la Comunidad es
titular exactamente de lo que su Estatuto asume pudiendo asumirlo. -/
theorem titular_comunidad_iff (r : Reglas) (hr : r.titularResidual = some .estado)
    (e : Estatuto) (anios : Nat) (o : Objeto) :
    r.titular e anios o = some .comunidad ↔
      e.asumidas.contains o = true ∧ r.asumible e.via151 anios o = true := by
  unfold Reglas.titular
  split <;> simp_all

/-- Un objeto atribuido al Estado no está en la lista del art. 148.1. -/
theorem enLista148_of_atribuido (r : Reglas) (o : Objeto)
    (h : r.atribuidoAlEstado o = true) : r.enLista148 o = false := by
  cases o <;> simp_all [Reglas.atribuidoAlEstado, Reglas.enLista148]

/-- Art. 149.3: lo atribuido expresamente al Estado no es asumible por ningún
Estatuto, por ninguna vía y pase el tiempo que pase. -/
theorem no_asumible_of_atribuido (r : Reglas) (via151 : Bool) (anios : Nat) (o : Objeto)
    (h : r.atribuidoAlEstado o = true) : r.asumible via151 anios o = false := by
  simp [Reglas.asumible, enLista148_of_atribuido r o h, h]

/-- Art. 149.3: lo atribuido expresamente al Estado corresponde al titular
residual, diga lo que diga el Estatuto. -/
theorem titular_atribuido (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto)
    (h : r.atribuidoAlEstado o = true) : r.titular e anios o = r.titularResidual := by
  simp [Reglas.titular, no_asumible_of_atribuido r e.via151 anios o h]

/-- Art. 149.1: en el texto vigente, lo que una regla de la lista reserva al
Estado nunca es autonómico por Estatuto. -/
theorem reservado_estatal (m : Materia149) (e : Estatuto) (anios : Nat) :
    vigente.titular e anios (.reservado m) = some .estado :=
  titular_atribuido vigente e anios _ (reservas_vigente_isSome m)

/-- Art. 149.1: una materia de reserva plena es estatal entera: tampoco su
parte no reservada, que es vacía, puede asumirse. -/
theorem plena_estatal (m : Materia149) (h : vigente.plena m = true) (e : Estatuto)
    (anios : Nat) :
    vigente.titular e anios (.reservado m) = some .estado ∧
    vigente.titular e anios (.noReservado m) = some .estado :=
  ⟨reservado_estatal m e anios, titular_atribuido vigente e anios _ h⟩

/-- Art. 149.1: la defensa, las relaciones internacionales y la
Administración de Justicia son de reserva plena. -/
example : vigente.plena .defensa = true ∧ vigente.plena .relacionesInternacionales = true ∧
    vigente.plena .administracionJusticia = true := by decide

/-- Art. 149.1.7.ª: la legislación laboral es estatal; su ejecución puede
asumirla un Estatuto con el marco completo. -/
example :
    vigente.titular ⟨true, [.reservado .legislacionLaboral, .noReservado .legislacionLaboral], []⟩
      0 (.reservado .legislacionLaboral) = some .estado ∧
    vigente.titular ⟨true, [.reservado .legislacionLaboral, .noReservado .legislacionLaboral], []⟩
      0 (.noReservado .legislacionLaboral) = some .comunidad := by decide

/-- Art. 148.2: el marco completo no se pierde con el paso del tiempo. -/
theorem marcoCompleto_mono (r : Reglas) (via151 : Bool) {a a' : Nat} (h : a ≤ a')
    (hm : r.marcoCompleto via151 a = true) : r.marcoCompleto via151 a' = true := by
  simp only [Reglas.marcoCompleto, Bool.or_eq_true, Bool.and_eq_true,
    decide_eq_true_eq] at hm ⊢
  rcases hm with hm | hm
  · exact .inl hm
  · exact .inr ⟨hm.1, by omega⟩

/-- Art. 148.2: lo que es asumible lo sigue siendo después ("ampliar
sucesivamente"). -/
theorem asumible_mono_anios (r : Reglas) (via151 : Bool) {a a' : Nat} (h : a ≤ a')
    (o : Objeto) (ha : r.asumible via151 a o = true) : r.asumible via151 a' o = true := by
  simp only [Reglas.asumible, Bool.or_eq_true, Bool.and_eq_true] at ha ⊢
  rcases ha with ha | ⟨ha, hm⟩
  · exact .inl ha
  · exact .inr ⟨ha, marcoCompleto_mono r via151 h hm⟩

/-- Art. 149.3: monotonía respecto del Estatuto. Si un Estatuto asume todo lo
que asumía otro por la misma vía, la Comunidad conserva todo aquello de lo que
era titular. -/
theorem titular_mono_estatuto (r : Reglas) (e e' : Estatuto) (anios : Nat) (o : Objeto)
    (hvia : e'.via151 = e.via151)
    (hsub : ∀ x, e.asumidas.contains x = true → e'.asumidas.contains x = true)
    (h : r.titular e anios o = some .comunidad) : r.titular e' anios o = some .comunidad := by
  unfold Reglas.titular at h ⊢
  by_cases hc : (e.asumidas.contains o && r.asumible e.via151 anios o) = true
  · have hc' : (e'.asumidas.contains o && r.asumible e'.via151 anios o) = true := by
      simp only [Bool.and_eq_true] at hc ⊢
      exact ⟨hsub o hc.1, hvia ▸ hc.2⟩
    simp only [hc', ↓reduceIte]
  · simp only [hc] at h
    simp at h
    rw [h]
    split <;> rfl

/-- Art. 149.3: monotonía respecto del tiempo. La Comunidad no pierde
titularidades por el transcurso de los años. -/
theorem titular_mono_anios (r : Reglas) (e : Estatuto) {a a' : Nat} (h : a ≤ a')
    (o : Objeto) (ht : r.titular e a o = some .comunidad) : r.titular e a' o = some .comunidad := by
  unfold Reglas.titular at ht ⊢
  by_cases hc : (e.asumidas.contains o && r.asumible e.via151 a o) = true
  · have hc' : (e.asumidas.contains o && r.asumible e.via151 a' o) = true := by
      simp only [Bool.and_eq_true] at hc ⊢
      exact ⟨hc.1, asumible_mono_anios r e.via151 h o hc.2⟩
    simp only [hc', ↓reduceIte]
  · simp only [hc] at ht
    simp at ht
    rw [ht]
    split <;> rfl

/-- Arts. 148.1 y 148.2: antes de los cinco años, una Comunidad que no siguió
la vía del art. 151 solo es titular de materias de la lista del art. 148.1. -/
theorem techo_148 (e : Estatuto) (anios : Nat) (o : Objeto) (hvia : e.via151 = false)
    (ha : anios < 5) (h : vigente.titular e anios o = some .comunidad) :
    ∃ m, o = .lista148 m := by
  have h2 := ((titular_comunidad_iff vigente rfl e anios o).mp h).2
  have hm : vigente.marcoCompleto false anios = false := by
    simp only [Reglas.marcoCompleto, vigente, CE78.anios, Bool.false_and, Bool.false_or,
      Bool.and_eq_false_iff]
    exact .inr (decide_eq_false (by omega))
  rw [hvia] at h2
  simp only [Reglas.asumible, hm, Bool.and_false, Bool.or_false] at h2
  cases o with
  | lista148 m => exact ⟨m, rfl⟩
  | _ => simp [Reglas.enLista148] at h2

/-- Art. 148.1: toda materia de la lista es asumible desde el primer día por
cualquier vía. -/
theorem lista148_asumible (m : Materia148) (via151 : Bool) (anios : Nat) :
    vigente.asumible via151 anios (.lista148 m) = true := by
  have : vigente.enLista148 (.lista148 m) = true := by cases m <;> decide
  simp [Reglas.asumible, this]

/-- Art. 151.1: la vía del art. 151 da el marco completo sin esperar. -/
theorem via151_marco_completo (anios : Nat) : vigente.marcoCompleto true anios = true := by
  simp [Reglas.marcoCompleto, vigente]

/-- Arts. 148.2 y 151.1: lo que una Comunidad del art. 151 puede asumir el
primer día es lo mismo que cualquier otra puede asumir a los cinco años. -/
theorem via151_igual_a_cinco_anios (o : Objeto) :
    vigente.asumible true 0 o = vigente.asumible false 5 o := by
  simp [Reglas.asumible, Reglas.marcoCompleto, vigente, anios]

/-- Art. 148.2: lo que una ampliación válida añade al Estatuto pasa a ser de
la Comunidad. -/
theorem ampliacion_titular (r : Reglas) (antes despues : Estatuto) (anios : Nat) (o : Objeto)
    (porReforma : Bool) (h : r.ampliacionValida antes despues anios porReforma = true)
    (ho : despues.asumidas.contains o = true) (hn : antes.asumidas.contains o = false) :
    r.titular despues anios o = some .comunidad := by
  simp only [Reglas.ampliacionValida, Bool.and_eq_true, List.all_eq_true] at h
  have ha := h.2 o (by simpa using ho)
  rw [hn, Bool.false_or] at ha
  unfold Reglas.titular
  rw [ho, ha]
  simp

/-- Art. 148.2: ninguna ampliación, válida o no, saca nada del marco del
art. 149: lo atribuido al Estado sigue en el titular residual. -/
theorem ampliacion_en_el_marco (r : Reglas) (despues : Estatuto) (anios : Nat)
    (o : Objeto) (h : r.atribuidoAlEstado o = true) :
    r.titular despues anios o = r.titularResidual :=
  titular_atribuido r despues anios o h

/-- Art. 148.2: antes de los cinco años, una reforma de un Estatuto de vía
lenta solo puede añadir materias de la lista del art. 148.1. -/
example :
    vigente.ampliacionValida ⟨false, [], []⟩ ⟨false, [.lista148 .turismo], []⟩ 0 true = true ∧
    vigente.ampliacionValida ⟨false, [], []⟩ ⟨false, [.innominada 0], []⟩ 4 true = false ∧
    vigente.ampliacionValida ⟨false, [], []⟩ ⟨false, [.innominada 0], []⟩ 5 true = true ∧
    vigente.ampliacionValida ⟨false, [], []⟩ ⟨false, [.reservado .defensa], []⟩ 50 true
      = false := by
  decide

/-- Art. 148.2: mientras el texto exija la reforma del Estatuto, ninguna
ampliación vale por otra vía, añada lo que añada. -/
theorem ampliacion_exige_reforma (r : Reglas) (hr : r.ampliacionPorReforma = true)
    (antes despues : Estatuto) (anios : Nat) :
    r.ampliacionValida antes despues anios false = false := by
  simp [Reglas.ampliacionValida, hr]

/-- Art. 148.2: pasados los cinco años, la misma ampliación vale por reforma
del Estatuto y no vale sin ella. -/
example :
    vigente.ampliacionValida ⟨false, [], []⟩ ⟨false, [.innominada 0], []⟩ 5 true = true ∧
    vigente.ampliacionValida ⟨false, [], []⟩ ⟨false, [.innominada 0], []⟩ 5 false = false := by
  decide

/-- Art. 148.2: el plazo se compara con su unidad. Con el plazo enmendado a
cinco meses, cinco años completos no lo dan por transcurrido. -/
example :
    vigente.marcoCompleto false 5 = true ∧
    { vigente with plazoAmpliacion := meses 5 }.marcoCompleto false 5 = false := by decide

/-- Art. 149.3: la norma autonómica solo prevalece si la Comunidad es titular
y el objeto es de su exclusiva competencia. -/
theorem prevalece_comunidad (r : Reglas) (hp : r.prevalenciaEstatal = true) (e : Estatuto)
    (anios : Nat) (o : Objeto) (h : r.prevalece e anios o = some .comunidad) :
    r.titular e anios o = some .comunidad ∧ e.exclusivas.contains o = true := by
  unfold Reglas.prevalece at h
  split at h
  · cases h
  · simp_all

/-- Art. 149.3: sobre lo que el art. 149.1 reserva al Estado prevalece siempre
la norma estatal, aunque el Estatuto lo declare exclusivo. -/
theorem prevalece_reservado (m : Materia149) (e : Estatuto) (anios : Nat) :
    vigente.prevalece e anios (.reservado m) = some .estado := by
  simp [Reglas.prevalece, reservado_estatal m e anios]

/-- Art. 149.3: en competencias asumidas sin exclusividad prevalece la norma
estatal; en las exclusivas, la autonómica. -/
example :
    vigente.prevalece ⟨false, [.lista148 .turismo], []⟩ 0 (.lista148 .turismo) = some .estado ∧
    vigente.prevalece ⟨false, [.lista148 .turismo], [.lista148 .turismo]⟩ 0
      (.lista148 .turismo) = some .comunidad := by decide

/-- Art. 149.3: con el derecho estatal supletorio no hay laguna donde exista
norma estatal, sea quien sea el titular. -/
theorem sin_laguna (r : Reglas) (hs : r.supletoriedadEstatal = true) (e : Estatuto)
    (anios : Nat) (o : Objeto) (hayAutonomica : Bool) :
    (r.aplicable e anios o hayAutonomica true).isSome = true := by
  cases hayAutonomica
  · simp [Reglas.aplicable, hs]
  · simp only [Reglas.aplicable]
    split <;> simp [hs]

/-- Art. 149.3: la norma autonómica sin norma estatal solo es derecho
aplicable si la Comunidad es titular del objeto. -/
theorem autonomica_sola_exige_competencia (r : Reglas) (e : Estatuto) (anios : Nat)
    (o : Objeto) (t : Titular) (h : r.aplicable e anios o true false = some t) :
    t = .comunidad ∧ r.titular e anios o = some .comunidad := by
  simp only [Reglas.aplicable] at h
  split at h
  · rename_i hc
    exact ⟨(Option.some.inj h).symm, by simpa using hc⟩
  · cases h

/-- Art. 149.3: una norma autonómica sobre la defensa no rige aunque el
Estado no haya legislado; sobre una materia asumida, sí. -/
example :
    vigente.aplicable ⟨false, [], []⟩ 0 (.reservado .defensa) true false = none ∧
    vigente.aplicable ⟨false, [.reservado .defensa], [.reservado .defensa]⟩ 0
      (.reservado .defensa) true false = none ∧
    vigente.aplicable ⟨false, [.lista148 .turismo], []⟩ 0 (.lista148 .turismo) true false
      = some .comunidad := by decide

/-- Art. 149.3: a falta de norma autonómica rige la estatal, también en
materia de la Comunidad. -/
example :
    vigente.aplicable ⟨false, [.lista148 .turismo], [.lista148 .turismo]⟩ 0
      (.lista148 .turismo) false true = some .estado := by decide

/-! ## Teoremas: art. 150 -/

/-- Art. 150.1 y 150.2: ni la ley marco ni la transferencia caben sobre una
competencia que ya es de la Comunidad. -/
theorem art150_solo_materia_estatal (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto)
    (h : r.titular e anios o = some .comunidad) (l : LeyMarco) (t : Transferencia) :
    r.leyMarcoValida e anios o l = false ∧ r.transferenciaValida e anios o t = false := by
  simp [Reglas.leyMarcoValida, Reglas.transferenciaValida, h]

/-- Art. 150.2: en el texto vigente la transferencia exige ley orgánica,
medios financieros y formas de control. -/
theorem transferencia_requisitos (e : Estatuto) (anios : Nat) (o : Objeto) (t : Transferencia)
    (h : vigente.transferenciaValida e anios o t = true) :
    t.norma = .leyOrganica ∧ t.susceptible = true ∧ t.mediosFinancieros = true ∧
      t.formasDeControl = true := by
  simp [Reglas.transferenciaValida, vigente] at h
  exact ⟨h.1.1.1.2, h.1.1.2, h.1.2, h.2⟩

/-- Art. 150.2: la transferencia cambia quién ejerce, no quién es titular.
Sin transferencias válidas, ejerce el titular. -/
theorem ejerce_sin_delegacion (r : Reglas) (e : Estatuto) (anios : Nat) (o : Objeto) :
    r.ejerce e anios [] o = r.titular e anios o := by
  simp [Reglas.ejerce]

/-- Art. 150.2: lo que ejerce el Estado es de su titularidad: la Comunidad
nunca pierde ejercicio por una transferencia. -/
theorem ejerce_estado (r : Reglas) (e : Estatuto) (anios : Nat)
    (ds : List (Objeto × Transferencia)) (o : Objeto)
    (h : r.ejerce e anios ds o = some .estado) : r.titular e anios o = some .estado := by
  unfold Reglas.ejerce at h
  split at h
  · cases h
  · exact h

/-- Art. 150.2: una facultad de la regla 21.ª del art. 149.1, reservada entera
al Estado, puede ejercerla una Comunidad por ley orgánica de transferencia si
es susceptible de ello; la titularidad sigue siendo estatal. Con ley ordinaria
no hay transferencia. -/
example :
    vigente.ejerce ⟨false, [], []⟩ 0
      [(.reservado .transportesComunicaciones, ⟨.leyOrganica, true, true, true⟩)]
      (.reservado .transportesComunicaciones) = some .comunidad ∧
    vigente.titular ⟨false, [], []⟩ 0 (.reservado .transportesComunicaciones) = some .estado ∧
    vigente.ejerce ⟨false, [], []⟩ 0
      [(.reservado .transportesComunicaciones, ⟨.leyOrdinaria, true, true, true⟩)]
      (.reservado .transportesComunicaciones) = some .estado := by decide

/-- Art. 150.3: la armonización exige la mayoría absoluta de cada Cámara. -/
theorem armonizacion_absoluta (e : Estatuto) (anios : Nat) (o : Objeto) (a : Armonizacion)
    (h : vigente.armonizacionValida e anios o a = true) :
    2 * a.apreciacion.congreso.aFavor > a.apreciacion.congreso.miembros ∧
    2 * a.apreciacion.senado.aFavor > a.apreciacion.senado.miembros := by
  simp [Reglas.armonizacionValida, vigente] at h
  exact ⟨h.1.2, h.2⟩

/-- Art. 150.3: la armonización alcanza a materias de competencia autonómica,
incluso exclusiva. -/
example :
    vigente.armonizacionValida ⟨false, [.lista148 .turismo], [.lista148 .turismo]⟩ 0
      (.lista148 .turismo)
      ⟨true, ⟨⟨350, 350, 176, 174⟩, ⟨266, 266, 134, 132⟩⟩⟩ = true ∧
    vigente.armonizacionValida ⟨false, [.lista148 .turismo], [.lista148 .turismo]⟩ 0
      (.lista148 .turismo)
      ⟨true, ⟨⟨350, 350, 176, 174⟩, ⟨266, 266, 133, 100⟩⟩⟩ = false := by decide

/-! ## Teoremas: art. 151 -/

/-- Art. 151.1: en una iniciativa válida, cada provincia reúne Diputación,
tres cuartos de los municipios, más de la mitad del censo y el voto afirmativo
de más de la mitad de los electores. -/
theorem iniciativa151_requisitos (plazo143 : Plazo) (i : Iniciativa151)
    (h : vigente.iniciativa151 plazo143 i = true) (p : ProvinciaIniciativa)
    (hp : p ∈ i.provincias) :
    p.diputacion = true ∧ 4 * p.municipiosAFavor ≥ 3 * p.municipios ∧
    2 * p.censoAFavor > p.censo ∧ 2 * p.afirmativos > p.censo := by
  simp only [Reglas.iniciativa151, Bool.and_eq_true, List.all_eq_true] at h
  have hp' := h.2 p hp
  simp [Reglas.provinciaAcuerda, Reglas.provinciaRatifica, vigente] at hp'
  exact ⟨hp'.1.1.1, hp'.1.1.2, hp'.1.2, hp'.2⟩

/-- Arts. 143.2 y 151.1: los tres cuartos de los municipios del art. 151.1
cumplen de sobra los dos tercios del art. 143.2. -/
theorem iniciativa151_implica_dos_tercios (plazo143 : Plazo) (i : Iniciativa151)
    (h : vigente.iniciativa151 plazo143 i = true) (p : ProvinciaIniciativa)
    (hp : p ∈ i.provincias) : 3 * p.municipiosAFavor ≥ 2 * p.municipios := by
  have := (iniciativa151_requisitos plazo143 i h p hp).2.1
  omega

/-- Art. 151.1: la mayoría se cuenta sobre los electores, así que la
abstención cuenta en contra: con el 60 % de participación y el 80 % de síes
no se alcanza. -/
example :
    vigente.provinciaRatifica ⟨true, 100, 80, 1000, 700, 480⟩ = false ∧
    vigente.provinciaRatifica ⟨true, 100, 80, 1000, 700, 501⟩ = true := by decide

/-- Art. 151.1: una iniciativa válida se acordó antes de completarse el plazo
del art. 143.2, expresado en meses. -/
theorem iniciativa151_en_plazo (r : Reglas) (plazo143 : Plazo) (i : Iniciativa151)
    (h : r.iniciativa151 plazo143 i = true) :
    plazo143.unidad = .meses ∧ i.meses < plazo143.cantidad := by
  simp only [Reglas.iniciativa151, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  exact ⟨h.1.1.1, h.1.1.2⟩

/-- Art. 151.1: fuera del plazo del art. 143.2 (seis meses) no hay vía del
art. 151. Completado el sexto mes la iniciativa llega tarde, igual que en el
art. 143.2; y un plazo que no esté en meses no se compara. -/
example :
    vigente.iniciativa151 (meses 6) ⟨5, [⟨true, 100, 75, 1000, 501, 501⟩]⟩ = true ∧
    vigente.iniciativa151 (meses 6) ⟨6, [⟨true, 100, 75, 1000, 501, 501⟩]⟩ = false ∧
    vigente.iniciativa151 (meses 6) ⟨5, [⟨true, 100, 74, 1000, 501, 501⟩]⟩ = false ∧
    vigente.iniciativa151 (anios 6) ⟨5, [⟨true, 100, 75, 1000, 501, 501⟩]⟩ = false := by
  decide

/-- Art. 151.2.1.º: sin el acuerdo de la Asamblea de Parlamentarios no hay
Estatuto. -/
theorem promulgado_asamblea (r : Reglas) (t : Tramite151) (ps : List Nat)
    (h : r.resultado151 t = .promulgado ps) :
    r.mayoriaAsamblea151.alcanzada t.asamblea = true := by
  unfold Reglas.resultado151 at h
  split at h
  · cases h
  · simp_all

/-- Art. 151.2 y 151.3: un Estatuto promulgado lo es para las provincias que
lo aprobaron en referéndum, y al menos para una. -/
theorem promulgado_aprobantes (r : Reglas) (t : Tramite151) (ps : List Nat)
    (h : r.resultado151 t = .promulgado ps) :
    ps = r.aprobantes t.referendum ∧ ps ≠ [] := by
  unfold Reglas.resultado151 at h
  repeat' split at h
  all_goals first
    | (cases h; done)
    | (cases h; refine ⟨rfl, ?_⟩; intro hn; simp_all)

/-- Art. 151.2.4.º y 5.º: toda provincia de la Comunidad constituida aprobó el
proyecto en referéndum. -/
theorem aprobantes_aprueban (r : Reglas) (rs : List ReferendumProvincia) (p : Nat)
    (h : p ∈ r.aprobantes rs) : ∃ x ∈ rs, x.provincia = p ∧ r.provinciaAprueba x = true := by
  unfold Reglas.aprobantes at h
  split at h
  · simp only [List.mem_map, List.mem_filter] at h
    obtain ⟨x, ⟨hx, ha⟩, hp⟩ := h
    exact ⟨x, hx, hp, ha⟩
  · simp at h

/-- Art. 151.3: la no aprobación en una provincia no altera la constitución
de la Comunidad entre las restantes. -/
theorem aprobantes_sin_la_que_rechaza (r : Reglas) (hr : r.constitucionEntreRestantes = true)
    (x : ReferendumProvincia) (rs : List ReferendumProvincia)
    (h : r.provinciaAprueba x = false) : r.aprobantes (x :: rs) = r.aprobantes rs := by
  simp [Reglas.aprobantes, hr, h]

/-- Art. 151.2.4.º: por la vía del acuerdo no hay Estatuto sin el voto de
ratificación de los Plenos de ambas Cámaras. -/
theorem promulgado_via_acuerdo (r : Reglas) (t : Tramite151) (ps : List Nat)
    (h : r.resultado151 t = .promulgado ps) (hv : r.viaAcuerdo t = true) :
    ∃ c, t.ratificacion = some c ∧ r.ratifican c = true := by
  unfold Reglas.resultado151 at h
  simp only [hv] at h
  repeat' split at h
  all_goals first
    | (cases h; done)
    | (cases h; exact ⟨_, by assumption, by assumption⟩)
    | (cases h; simp_all)

/-- Art. 151.2.5.º: sin acuerdo en la Comisión no hay Estatuto sin la
aprobación de las Cortes. -/
theorem promulgado_sin_acuerdo (r : Reglas) (t : Tramite151) (ps : List Nat)
    (h : r.resultado151 t = .promulgado ps) (hv : r.viaAcuerdo t = false) :
    t.aprobadoPorCortes = true := by
  unfold Reglas.resultado151 at h
  simp only [hv] at h
  repeat' split at h
  all_goals first
    | (cases h; done)
    | (cases h; simp_all)

/-- Art. 151.2.2.º: el acuerdo alcanzado al tercer mes no vale; el proyecto
sigue la vía del párrafo 5.º. -/
example : vigente.viaAcuerdo
      { asamblea := ⟨40, 40, 21, 19⟩, mesesComision := 2, acuerdoComision := true,
        referendum := [] } = true ∧
    vigente.viaAcuerdo
      { asamblea := ⟨40, 40, 21, 19⟩, mesesComision := 3, acuerdoComision := true,
        referendum := [] } = false := by decide

/-- Art. 151.2.2.º: el plazo de la Comisión se compara con su unidad. Con el
plazo enmendado a dos días, un acuerdo al segundo mes no está en plazo. -/
example : { vigente with plazoComision151 := dias 2 }.viaAcuerdo
      { asamblea := ⟨40, 40, 21, 19⟩, mesesComision := 2, acuerdoComision := true,
        referendum := [] } = false := by decide

/-- Art. 151.2.2.º: un acuerdo en plazo se alcanzó dentro de un plazo en
meses. -/
theorem viaAcuerdo_en_plazo (r : Reglas) (t : Tramite151) (h : r.viaAcuerdo t = true) :
    t.acuerdoComision = true ∧ r.plazoComision151.unidad = .meses ∧
    t.mesesComision ≤ r.plazoComision151.cantidad := by
  simpa [Reglas.viaAcuerdo, and_assoc] using h

/-- Art. 151.2.4.º y 5.º: donde las dos lecturas de "la mayoría de los votos
válidamente emitidos" difieren. Con 1000 votos válidos, 480 síes, 450 noes y
70 en blanco, la provincia no aprueba con la lectura vigente (más de la mitad
de los válidos) y aprobaría con la alternativa (más síes que noes). -/
example :
    vigente.provinciaAprueba ⟨1, 1000, 480, 450⟩ = false ∧
    { vigente with mayoriaReferendumEstatuto := .simple }.provinciaAprueba
      ⟨1, 1000, 480, 450⟩ = true := by decide

/-- Art. 151.2.4.º: donde las dos lecturas del "voto de ratificación"
difieren. Un Congreso que ratifica por 160 a 120 basta con la lectura vigente
(mayoría simple) y no bastaría con la alternativa (mayoría absoluta). -/
example :
    vigente.ratifican ⟨⟨350, 300, 160, 120⟩, ⟨266, 200, 110, 80⟩⟩ = true ∧
    { vigente with mayoriaRatificacion151 := .absoluta }.ratifican
      ⟨⟨350, 300, 160, 120⟩, ⟨266, 200, 110, 80⟩⟩ = false := by decide

/-- Art. 151.2.4.º y 151.3: tres provincias, una no alcanza la mayoría de los
votos válidos; ratificado por los Plenos, el Estatuto se promulga para las
otras dos. Sin la ratificación queda pendiente. -/
example :
    vigente.resultado151
      { asamblea := ⟨40, 40, 21, 19⟩, mesesComision := 2, acuerdoComision := true
        referendum := [⟨1, 1000, 600, 350⟩, ⟨2, 1000, 500, 450⟩, ⟨3, 1000, 501, 400⟩]
        ratificacion := some ⟨⟨350, 300, 160, 120⟩, ⟨266, 200, 110, 80⟩⟩ }
      = .promulgado [1, 3] ∧
    vigente.resultado151
      { asamblea := ⟨40, 40, 21, 19⟩, mesesComision := 2, acuerdoComision := true
        referendum := [⟨1, 1000, 600, 350⟩, ⟨2, 1000, 500, 450⟩, ⟨3, 1000, 501, 400⟩] }
      = .pendienteDeRatificacion := by decide

/-- Art. 151.2.5.º: sin acuerdo en la Comisión, el texto que las Cortes
aprueban y el referéndum respalda se promulga sin voto de ratificación. -/
example :
    vigente.resultado151
      { asamblea := ⟨40, 40, 21, 19⟩, mesesComision := 2, acuerdoComision := false
        aprobadoPorCortes := true
        referendum := [⟨1, 1000, 600, 350⟩] } = .promulgado [1] ∧
    vigente.resultado151
      { asamblea := ⟨40, 40, 21, 19⟩, mesesComision := 2, acuerdoComision := false
        referendum := [⟨1, 1000, 600, 350⟩] } = .rechazadoPorCortes := by decide

/-! ## Teoremas: arts. 152 a 155 -/

/-- Art. 152.1: una organización conforme tiene las cuatro instituciones, un
Presidente elegido por la Asamblea de entre sus miembros y nombrado por el
Rey. -/
theorem organizacion_conforme (o : Organizacion) (h : vigente.organizacionConforme o = true) :
    o.instituciones.contains .asambleaLegislativa = true ∧
    o.instituciones.contains .consejoDeGobierno = true ∧
    o.instituciones.contains .presidente = true ∧
    o.instituciones.contains .tribunalSuperiorDeJusticia = true ∧
    o.sufragioUniversal = true ∧ o.representacionProporcional = true ∧
    o.presidenteElegidoPor = .asambleaAutonomica ∧ o.presidenteDeEntreMiembros = true ∧
    o.presidenteNombradoPor = .rey := by
  simp [Reglas.organizacionConforme, vigente] at h
  simp [h]

/-- Art. 152.2: la reforma de un Estatuto del art. 151 sin referéndum, o
fuera de su propio procedimiento, no es válida. -/
theorem reforma152_requisitos (e : Estatuto) (he : e.via151 = true) (x : ReformaEstatuto)
    (h : vigente.reformaValida152 e x = true) :
    x.procedimientoPropio = true ∧ x.referendum = true := by
  simp [Reglas.reformaValida152, vigente, he] at h
  exact h

/-- Art. 152.3: dos municipios limítrofes pueden formar una circunscripción
propia; uno solo, o dos no limítrofes, no. -/
example : vigente.circunscripcionValida 2 true = true ∧
    vigente.circunscripcionValida 1 true = false ∧
    vigente.circunscripcionValida 5 false = false := by decide

/-- Art. 153: toda clase de actividad tiene controlador en el texto
vigente. -/
theorem control_total (a : Actividad) : (vigente.controlador a).isSome = true := by
  cases a <;> decide

/-- Art. 153: quién controla qué. -/
example :
    vigente.controlador .disposicionesConFuerzaDeLey = some .tribunalConstitucional ∧
    vigente.controlador .funcionesDelegadas = some .gobierno ∧
    vigente.dictamenPrevio .funcionesDelegadas = some .consejoDeEstado ∧
    vigente.controlador .administracionYReglamentos = some .juecesYTribunales ∧
    vigente.controlador .economicaYPresupuestaria = some .tribunalDeCuentas := by decide

/-- Art. 153 b): el Gobierno no controla las funciones delegadas sin el
dictamen previo del Consejo de Estado. -/
theorem control_delegadas_dictamen (o : Organo) (ds : List Organo)
    (h : vigente.controlValido .funcionesDelegadas o ds = true) :
    o = .gobierno ∧ ds.contains .consejoDeEstado = true := by
  have hc : vigente.controlador .funcionesDelegadas = some .gobierno := by decide
  have hd : vigente.dictamenPrevio .funcionesDelegadas = some .consejoDeEstado := by decide
  simp only [Reglas.controlValido, hc, hd, Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨(Option.some.inj h.1).symm, h.2⟩

/-- Art. 153 a): el Gobierno no controla la constitucionalidad de las leyes
autonómicas. -/
example : vigente.controlValido .disposicionesConFuerzaDeLey .gobierno [.consejoDeEstado]
    = false := by decide

/-- Art. 154: al Delegado lo nombra el Gobierno, no la Comunidad. -/
example : vigente.nombraDelegado .gobierno = true ∧
    vigente.nombraDelegado .gobiernoAutonomico = false := by decide

/-- Art. 155.1: las medidas exigen un supuesto, que no falte el requerimiento
exigido y la mayoría del Senado. -/
theorem medidas155_requisitos (r : Reglas) (o : Organo) (t : Tramite155)
    (h : r.medidas155 o t = true) :
    o = r.organo155 ∧
    (∃ s, t.supuesto = some s ∧ r.supuestos155.contains s = true) ∧
    (r.requerimientoPrevio155 = true → t.requerimiento = true) ∧
    (t.requerimiento = true → t.atendido = false) ∧
    (∃ v, t.senado = some v ∧ r.mayoria155.alcanzada v = true) := by
  simp only [Reglas.medidas155, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨ho, hf⟩ := h
  refine ⟨ho, ?_⟩
  unfold Reglas.fase155 at hf
  repeat' split at hf
  all_goals first
    | (cases hf; done)
    | (rename_i s hs h1 h2 h3 _ v hv hm
       refine ⟨⟨s, hs, by simpa using h1⟩, ?_, ?_, ⟨v, hv, hm⟩⟩
       · intro hr; simpa [hr] using h2
       · intro hq; simpa [hq] using h3)

/-- Art. 155.1: sin requerimiento previo al Presidente de la Comunidad no hay
medidas. -/
theorem sin_requerimiento_no_hay_medidas (o : Organo) (t : Tramite155)
    (h : t.requerimiento = false) : vigente.medidas155 o t = false := by
  cases hm : vigente.medidas155 o t with
  | false => rfl
  | true =>
    have := (medidas155_requisitos vigente o t hm).2.2.1 rfl
    simp [h] at this

/-- Art. 155.1: atendido el requerimiento no hay medidas. -/
theorem atendido_no_hay_medidas (r : Reglas) (o : Organo) (t : Tramite155)
    (hq : t.requerimiento = true) (ha : t.atendido = true) : r.medidas155 o t = false := by
  cases hm : r.medidas155 o t with
  | false => rfl
  | true =>
    have := (medidas155_requisitos r o t hm).2.2.2.1 hq
    simp [ha] at this

/-- Art. 155.1: las medidas exigen la mayoría absoluta del Senado. -/
theorem medidas155_mayoria_absoluta (o : Organo) (t : Tramite155)
    (h : vigente.medidas155 o t = true) :
    ∃ v, t.senado = some v ∧ 2 * v.aFavor > v.miembros := by
  obtain ⟨v, hv, ha⟩ := (medidas155_requisitos vigente o t h).2.2.2.2
  exact ⟨v, hv, by simpa [vigente] using ha⟩

/-- Art. 155.1: solo el Gobierno adopta las medidas. -/
theorem medidas155_gobierno (o : Organo) (t : Tramite155)
    (h : vigente.medidas155 o t = true) : o = .gobierno :=
  (medidas155_requisitos vigente o t h).1

/-- Art. 155.2: no hay instrucciones a las autoridades autonómicas sin
medidas autorizadas. -/
theorem instruye155_medidas (r : Reglas) (o : Organo) (t : Tramite155)
    (h : r.instruye155 o t = true) : r.medidas155 o t = true := by
  simp only [Reglas.instruye155, Bool.and_eq_true] at h
  exact h.2

/-- Art. 155.1: en un Senado de 266, 134 votos autorizan y 133 no, aunque sean
más que los votos en contra. -/
example :
    vigente.fase155 ⟨some .incumplimientoObligaciones, true, false, some ⟨266, 266, 134, 132⟩⟩
      = .autorizado ∧
    vigente.fase155 ⟨some .incumplimientoObligaciones, true, false, some ⟨266, 200, 133, 67⟩⟩
      = .rechazadoPorElSenado ∧
    vigente.fase155 ⟨some .atentadoGraveInteresGeneral, false, false, some ⟨266, 266, 266, 0⟩⟩
      = .faltaRequerimiento ∧
    vigente.fase155 ⟨some .atentadoGraveInteresGeneral, true, true, some ⟨266, 266, 266, 0⟩⟩
      = .atendido ∧
    vigente.fase155 ⟨none, true, false, some ⟨266, 266, 266, 0⟩⟩ = .sinSupuesto := by decide

/-! ## Teoremas: arts. 156 a 158 -/

/-- Art. 156.2: recaudación, gestión y liquidación son delegables; la
inspección no figura en la lista. -/
example : vigente.delegable156 .recaudacion = true ∧ vigente.delegable156 .gestion = true ∧
    vigente.delegable156 .liquidacion = true ∧ vigente.delegable156 .inspeccion = false := by
  decide

/-- Art. 157.1: todo recurso nombrado en las letras a) a e) es recurso de las
Comunidades. -/
theorem recurso_vigente (x : Recurso) : vigente.esRecurso x = true := by
  cases x <;> decide

/-- Art. 157.1: las cinco letras nombran once clases de recurso. -/
theorem recursos_son_11 : vigente.recursos.length = 11 := by decide

/-- Art. 157.2: una medida tributaria sobre bienes situados fuera del
territorio, o que obstaculice la libre circulación, nunca está permitida. -/
theorem medida_vedada (m : MedidaTributaria)
    (h : m.bienesFueraDelTerritorio = true ∨ m.obstaculoLibreCirculacion = true) :
    vigente.medidaPermitida m = false := by
  rcases h with h | h <;> simp [Reglas.medidaPermitida, vigente, h]

/-- Art. 157.2: la medida que no incurre en ninguna de las dos prohibiciones
está permitida, sea cual sea el texto. -/
theorem medida_inocua (r : Reglas) : r.medidaPermitida ⟨false, false⟩ = true := by
  simp [Reglas.medidaPermitida]

/-- Art. 157.3: las competencias financieras se regulan por ley orgánica, no
por ley ordinaria. -/
example : vigente.regulaFinanciacion .leyOrganica .resolucionDeConflictos = true ∧
    vigente.regulaFinanciacion .leyOrdinaria .resolucionDeConflictos = false := by decide

/-- Art. 158.2: una distribución válida la acuerdan las Cortes Generales, va
a gastos de inversión y no reparte más de lo que el Fondo tiene. -/
theorem distribucion_requisitos (d : Distribucion) (h : vigente.distribucionValida d = true) :
    d.organo = .cortesGenerales ∧ d.destino = .inversion ∧ d.repartido ≤ d.recursos := by
  simp [Reglas.distribucionValida, vigente] at h
  exact ⟨h.1.1.1, h.1.1.2, h.2⟩

/-- Art. 158.2: el Fondo se reparte entre Comunidades y provincias; no lo
distribuye el Gobierno ni llega a los municipios. -/
example :
    vigente.distribucionValida
      ⟨.cortesGenerales, .inversion, 100, [(.comunidadAutonoma, 60), (.provincia, 40)]⟩ = true ∧
    vigente.distribucionValida
      ⟨.gobierno, .inversion, 100, [(.comunidadAutonoma, 60)]⟩ = false ∧
    vigente.distribucionValida
      ⟨.cortesGenerales, .inversion, 100, [(.municipio, 10)]⟩ = false ∧
    vigente.distribucionValida
      ⟨.cortesGenerales, .corriente, 100, [(.provincia, 10)]⟩ = false ∧
    vigente.distribucionValida
      ⟨.cortesGenerales, .inversion, 100, [(.comunidadAutonoma, 60), (.provincia, 41)]⟩
      = false := by decide

/-! ## Invariantes -/

/-- Propiedades de los arts. 148 a 158 que el comprobador vigila ante una
enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "listas_sin_repetidos"
    descripcion := "Ninguna materia figura dos veces en la lista del art. 148.1 ni en la del 149.1."
    articulos := [art 148 1, art 149 1]
    vale := fun r => r.asumibles148.all (r.asumibles148.count · == 1) &&
      r.exclusivas149.all fun a => (r.exclusivas149.map (·.materia)).count a.materia == 1 },
  { nombre := "lista_148_asumible_desde_el_inicio"
    descripcion := "Toda materia del art. 148.1 es asumible desde el primer Estatuto."
    articulos := [art 148 1]
    vale := fun r => Materia148.todas.all fun m => r.asumible false 0 (.lista148 m) },
  { nombre := "reserva_149_no_asumible"
    descripcion := "Lo que las 32 reglas del art. 149.1 reservan al Estado no es asumible por Estatuto."
    articulos := [art 149 1, art 149 3]
    vale := fun r => Materia149.todas.all fun m =>
      !r.asumible true r.plazoAmpliacion.cantidad (.reservado m) },
  { nombre := "nucleo_estatal_pleno"
    descripcion := "Relaciones internacionales, defensa, Justicia y Hacienda general se reservan enteras."
    articulos := [art 149 1]
    vale := fun r => [Materia149.relacionesInternacionales, .defensa, .administracionJusticia,
      .haciendaGeneral].all r.plena },
  { nombre := "ampliacion_tras_el_plazo"
    descripcion := "Lo no listado solo es asumible por la vía común cumplido el plazo del art. 148.2."
    articulos := [art 148 2, art 149 3]
    vale := fun r => r.plazoAmpliacion.unidad == .anios && r.plazoAmpliacion.cantidad > 0 &&
      r.asumible false r.plazoAmpliacion.cantidad (.innominada 0) &&
      !r.asumible false (r.plazoAmpliacion.cantidad - 1) (.innominada 0) },
  { nombre := "via_151_sin_espera"
    descripcion := "La vía del art. 151 da el marco del art. 149 sin esperar el plazo del 148.2."
    articulos := [art 148 2, art 151 1]
    vale := fun r => r.asumible true 0 (.innominada 0) },
  { nombre := "sin_vacio_competencial"
    descripcion := "Lo no asumido es estatal, las normas estatales prevalecen y suplen, y una norma autonómica sin competencia no rige."
    articulos := [art 149 3]
    vale := fun r => r.titularResidual == some .estado && r.prevalenciaEstatal &&
      r.supletoriedadEstatal &&
      r.aplicable ⟨false, [], []⟩ 0 (.innominada 0) true false == none },
  { nombre := "ampliacion_por_reforma"
    descripcion := "Las competencias solo se amplían mediante la reforma del Estatuto."
    articulos := [art 148 2]
    vale := fun r => r.ampliacionPorReforma &&
      !r.ampliacionValida ⟨false, [], []⟩ ⟨false, [.lista148 .turismo], []⟩ 0 false },
  { nombre := "armonizacion_mayoria_absoluta"
    descripcion := "Apreciar la necesidad de armonizar exige al menos mayoría absoluta de cada Cámara."
    articulos := [art 150 3]
    vale := fun r => r.mayoriaArmonizacion.exigeAlMenos .absoluta },
  { nombre := "delegacion_controlada"
    descripcion := "Las funciones delegadas por el art. 150.2 tienen controlador en el art. 153."
    articulos := [art 150 2, art 153]
    vale := fun r => (r.controlador .funcionesDelegadas).isSome },
  { nombre := "iniciativa_151_alcanzable"
    descripcion := "La fracción de municipios del art. 151.1 es una fracción propia y no nula."
    articulos := [art 151 1]
    vale := fun r => r.fraccionMunicipios151.1 > 0 &&
      r.fraccionMunicipios151.1 ≤ r.fraccionMunicipios151.2 },
  { nombre := "asamblea_151_mayoria_absoluta"
    descripcion := "El proyecto de Estatuto exige al menos mayoría absoluta de la Asamblea de Parlamentarios, y el plazo de la Comisión es positivo y en meses."
    articulos := [art 151 2]
    vale := fun r => r.mayoriaAsamblea151.exigeAlMenos .absoluta &&
      r.plazoComision151.unidad == .meses && r.plazoComision151.cantidad > 0 },
  { nombre := "organizacion_152_completa"
    descripcion := "La organización del art. 152.1 incluye Asamblea, Consejo de Gobierno, Presidente y Tribunal Superior."
    articulos := [art 152 1]
    vale := fun r => [Institucion.asambleaLegislativa, .consejoDeGobierno, .presidente,
      .tribunalSuperiorDeJusticia].all r.instituciones152.contains &&
      r.presidenteElegidoPor == r.responsablesAnte },
  { nombre := "reforma_152_con_referendum"
    descripcion := "Los Estatutos del art. 151 solo se reforman por su procedimiento y con referéndum."
    articulos := [art 152 2]
    vale := fun r => r.reformaSoloPorProcedimientoPropio && r.reformaConReferendum },
  { nombre := "control_153_completo"
    descripcion := "Cada clase de actividad autonómica tiene exactamente un controlador."
    articulos := [art 153]
    vale := fun r => Actividad.todas.all fun a =>
      (r.controles.filter (·.actividad == a)).length == 1 },
  { nombre := "coercion_155_con_garantias"
    descripcion := "La coerción exige requerimiento previo y al menos mayoría absoluta del Senado."
    articulos := [art 155 1]
    vale := fun r => r.requerimientoPrevio155 && r.mayoria155.exigeAlMenos .absoluta },
  { nombre := "recursos_157_completos"
    descripcion := "Cada letra del art. 157.1 nombra algún recurso y ninguno figura dos veces."
    articulos := [art 157 1]
    vale := fun r => Letra157.todas.all (fun l => r.recursos.any (·.2 == l)) &&
      r.recursos.all fun x => (r.recursos.map (·.1)).count x.1 == 1 },
  { nombre := "fondo_de_compensacion_coherente"
    descripcion := "Si las transferencias del Fondo son recurso (157.1 c), el Fondo existe y lo distribuyen las Cortes."
    articulos := [art 157 1, art 158 2]
    vale := fun r => !r.esRecurso .transferenciasFondoCompensacion ||
      (r.fondoObligatorio && r.fondoDistribuidoPor == .cortesGenerales &&
        r.fondoBeneficiarios.contains .comunidadAutonoma) },
  { nombre := "limites_tributarios"
    descripcion := "Siguen vedadas las medidas tributarias extraterritoriales y las que obstaculizan la libre circulación."
    articulos := [art 157 2]
    vale := fun r => !r.medidaPermitida ⟨true, false⟩ && !r.medidaPermitida ⟨false, true⟩ }
]

/-- El texto vigente cumple todos los invariantes de los arts. 148 a 158. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 148 1, .formalizado [``Materia148, ``Reglas.asumibles148, ``Reglas.enLista148,
    ``materias148_son_22]⟩,
  ⟨art 148 2, .formalizado [``Reglas.plazoAmpliacion, ``Reglas.ampliacionPorReforma,
    ``Reglas.marcoCompleto, ``Reglas.asumible, ``Reglas.ampliacionValida]⟩,
  ⟨art 149 1, .formalizado [``Materia149, ``Reserva, ``Reglas.exclusivas149,
    ``Reglas.reservas, ``Reglas.plena, ``Reglas.atribuidoAlEstado, ``materias149_son_32]⟩,
  ⟨art 149 2, .declarativo
    "Deber estatal de servicio a la cultura y de facilitar la comunicación cultural: mandato de textura abierta. Se registra que no desplaza las competencias autonómicas y que se ejerce de acuerdo con las Comunidades."
    [``Reglas.culturaDeberEstatal, ``Reglas.comunicacionCulturalDeAcuerdo]⟩,
  ⟨art 149 3, .formalizado [``Reglas.titularResidual, ``Reglas.asumible, ``Reglas.titular,
    ``Reglas.prevalece, ``Reglas.aplicable]⟩,
  ⟨art 150 1, .formalizado [``Reglas.leyMarcoValida]⟩,
  ⟨art 150 2, .formalizado [``Reglas.transferenciaValida, ``Reglas.ejerce]⟩,
  ⟨art 150 3, .formalizado [``Reglas.armonizacionValida]⟩,
  ⟨art 151 1, .formalizado [``Reglas.provinciaAcuerda, ``Reglas.provinciaRatifica,
    ``Reglas.iniciativa151, ``Reglas.marcoCompleto]⟩,
  ⟨art 151 2, .formalizado [``Reglas.viaAcuerdo, ``Reglas.provinciaAprueba,
    ``Reglas.ratifican, ``Reglas.resultado151]⟩,
  ⟨art 151 3, .formalizado [``Reglas.aprobantes, ``Reglas.resultado151]⟩,
  ⟨art 152 1, .formalizado [``Reglas.organizacionConforme, ``Reglas.organizacionAdmisible]⟩,
  ⟨art 152 2, .formalizado [``Reglas.reformaValida152]⟩,
  ⟨art 152 3, .formalizado [``Reglas.circunscripcionValida]⟩,
  ⟨art 153, .formalizado [``Reglas.controles, ``Reglas.controlador, ``Reglas.dictamenPrevio,
    ``Reglas.controlValido]⟩,
  ⟨art 154, .formalizado [``Reglas.nombraDelegado]⟩,
  ⟨art 155 1, .formalizado [``Reglas.fase155, ``Reglas.medidas155]⟩,
  ⟨art 155 2, .formalizado [``Reglas.instruye155]⟩,
  ⟨art 156 1, .declarativo
    "Autonomía financiera con arreglo a los principios de coordinación y solidaridad: principio de textura abierta. Se registran el reconocimiento y los dos principios."
    [``Reglas.autonomiaFinanciera, ``Reglas.principiosFinancieros]⟩,
  ⟨art 156 2, .formalizado [``Reglas.delegable156]⟩,
  ⟨art 157 1, .formalizado [``Recurso, ``Reglas.recursos, ``Reglas.letra,
    ``Reglas.esRecurso]⟩,
  ⟨art 157 2, .formalizado [``Reglas.medidaPermitida]⟩,
  ⟨art 157 3, .formalizado [``Reglas.regulaFinanciacion]⟩,
  ⟨art 158 1, .declarativo
    "Asignación facultativa en los Presupuestos Generales del Estado: su cuantía queda a la ley de presupuestos. Se registran los dos criterios que el texto fija."
    [``Reglas.criteriosAsignacion]⟩,
  ⟨art 158 2, .formalizado [``Reglas.fondoObligatorio, ``Reglas.distribucionValida]⟩
]

#guard coberturaCompleta (articulos 148 158) cobertura

end CE78.TituloVIII.Competencias
