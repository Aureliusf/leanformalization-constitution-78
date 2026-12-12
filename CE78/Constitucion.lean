import CE78.Basico

/-!
# La Constitución como dato

Cada regla institucional que una enmienda podría cambiar vive en una estructura
de este módulo. `vigente` es el texto en vigor (BOE consolidado de 2026-12-10);
`Enmienda` (en `CE78.Reforma`) edita ese valor, y los invariantes de
`CE78.Invariantes` comprueban que la edición sigue siendo constitucionalmente
posible.

Los módulos `CE78.Reglas.*` contienen los algoritmos y teoremas; aquí solo
están los parámetros que el texto fija. Cada campo cita su artículo.
-/

namespace CE78

/-! ## Derechos y su régimen -/

/-- Arts. 53, 55 y 81: el nivel de protección de un derecho. -/
inductive NivelProteccion where
  /-- Art. 14 y Sección 1.ª del Capítulo II: art. 53.2 (tutela preferente y
  sumaria, amparo) y reserva de ley orgánica para su desarrollo (art. 81.1). -/
  | fundamental
  /-- Resto del Capítulo II: art. 53.1 (reserva de ley y contenido esencial). -/
  | ordinario
  /-- Capítulo III: art. 53.3 (informan la legislación, alegables según las
  leyes que los desarrollen). -/
  | principio
  deriving Repr, DecidableEq

/-- Arts. 55 y 116: los estados excepcionales. -/
inductive EstadoExcepcional where
  | alarma
  | excepcion
  | sitio
  deriving Repr, DecidableEq

/-- Un derecho reconocido en el Título I, con el régimen que le asignan los
arts. 53, 55 y 81. No se modela su contenido, solo su estatus. -/
structure Derecho where
  /-- Artículo del Título I. -/
  articulo : Nat
  /-- Apartado o párrafo concreto. -/
  apartado : String
  /-- Nombre con el que se cita. -/
  nombre : String
  /-- Art. 53: nivel de protección. -/
  nivel : NivelProteccion
  /-- Art. 53.2: acceso al recurso de amparo. -/
  amparo : Bool
  /-- Art. 81.1: reserva de ley orgánica para su desarrollo. -/
  reservaLeyOrganica : Bool
  /-- Art. 55.1: estados en que puede suspenderse. -/
  suspension : List EstadoExcepcional
  /-- Art. 55.2: suspensión individual para investigaciones de terrorismo. -/
  suspensionIndividual : Bool
  deriving Repr

namespace Derecho

/-- Art. 53.2: tutela ante los tribunales ordinarios por procedimiento
preferente y sumario. -/
def tutelaPreferente (d : Derecho) : Bool := d.amparo

/-- Art. 55.1: ¿puede suspenderse en este estado excepcional? -/
def suspendible (d : Derecho) (e : EstadoExcepcional) : Bool := d.suspension.contains e

/-- Art. 53.1: solo por ley y respetando el contenido esencial. -/
def reservaLey (d : Derecho) : Bool := d.nivel != .principio

end Derecho

/-! ## Cortes Generales (Títulos III y V) -/

/-- Parámetros de las Cortes Generales. -/
structure ReglasCortes where
  /-- Art. 68.1: mínimo de Diputados. -/
  diputadosMin : Nat
  /-- Art. 68.1: máximo de Diputados. -/
  diputadosMax : Nat
  /-- Art. 68.2: Diputado por Ceuta y otro por Melilla. -/
  diputadosCeutaMelilla : Nat
  /-- Art. 69.2: Senadores por provincia. -/
  senadoresPorProvincia : Nat
  /-- Art. 69.3: Senadores de Gran Canaria, Mallorca y Tenerife. -/
  senadoresIslaMayor : Nat
  /-- Art. 69.3: Senador de cada isla menor. -/
  senadoresIslaMenor : Nat
  /-- Art. 69.4: Senadores por Ceuta y por Melilla. -/
  senadoresCeutaMelilla : Nat
  /-- Art. 69.5: Senador adicional por cada millón de habitantes. -/
  senadoresPorMillon : Nat
  /-- Art. 78.1: mínimo de miembros de cada Diputación Permanente. -/
  diputacionPermanenteMin : Nat
  /-- Art. 68.4 y 69.6: duración del mandato, en años. -/
  mandatoAnios : Nat
  /-- Art. 68.6: mínimo de días entre fin del mandato y elecciones. -/
  eleccionesMinDias : Nat
  /-- Art. 68.6: máximo de días entre fin del mandato y elecciones. -/
  eleccionesMaxDias : Nat
  /-- Art. 68.6: días para convocar el Congreso electo. -/
  convocatoriaDias : Nat
  /-- Art. 90.2: plazo del Senado para vetar o enmendar. -/
  senadoPlazoDias : Nat
  /-- Art. 90.3: plazo reducido para proyectos urgentes. -/
  senadoPlazoUrgenteDias : Nat
  /-- Art. 91: plazo del Rey para sancionar. -/
  sancionReyDias : Nat
  /-- Art. 86.2: plazo del Congreso para convalidar Decretos-leyes. -/
  decretoLeyCongresoDias : Nat
  /-- Art. 87.2: máximo de miembros de la Asamblea que delega una Comunidad
  Autónoma. -/
  delegacionCCSAMiembros : Nat
  /-- Art. 87.3: firmas acreditadas para la iniciativa popular. -/
  firmasIniciativaPopular : Nat
  /-- Art. 12 y 68.5: edad para votar y ser elegido. -/
  edadVoto : Nat
  /-- Art. 72.1: mayoría para los Reglamentos de las Cámaras. -/
  mayoriaReglamentos : Mayoria
  /-- Art. 72.2: mayoría para el Reglamento de sesiones conjuntas. -/
  mayoriaSesionConjunta : Mayoria
  /-- Art. 80: mayoría para acordar que una sesión plenaria no sea pública. -/
  mayoriaSesionPublica : Mayoria
  /-- Art. 79.2 y 81.2: mayoría de la ley orgánica. -/
  mayoriaLeyOrganica : Mayoria
  /-- Art. 90.2: mayoría del veto del Senado. -/
  mayoriaVetoSenado : Mayoria
  /-- Art. 90.2: mayoría del Congreso para ratificar el texto vetado. -/
  mayoriaRatificacionVeto : Mayoria
  /-- Art. 112: mayoría de la cuestión de confianza. -/
  mayoriaConfianza : Mayoria
  /-- Art. 113.1: mayoría de la moción de censura. -/
  mayoriaCensura : Mayoria
  /-- Art. 116.4: mayoría para el estado de sitio. -/
  mayoriaEstadoSitio : Mayoria
  /-- Art. 150.3: mayoría para leyes de armonización. -/
  mayoriaArmonizacion : Mayoria
  /-- Art. 155.1: mayoría del Senado para las medidas de coerción. -/
  mayoriaCoercion : Mayoria
  deriving Repr

/-! ## Corona (Título II) -/

/-- Parámetros de la Corona. -/
structure ReglasCorona where
  /-- Art. 57.1 y 59.4: mayoría de edad. -/
  mayoriaEdad : Nat
  /-- Art. 57.1: en el mismo grado y sexo, el varón precede a la mujer. -/
  preferenciaVaron : Bool
  /-- Art. 59.3: la Regencia se compone de una, tres o cinco personas. -/
  tamanosRegencia : List Nat
  /-- Art. 56.3 y 64: los actos del Rey requieren refrendo. -/
  refrendoObligatorio : Bool
  /-- Art. 60.2: la tutela es incompatible con todo cargo político. -/
  tutelaIncompatibleCargo : Bool
  deriving Repr

/-! ## Gobierno y relaciones con las Cortes (Títulos IV y V) -/

/-- Parámetros del Gobierno y de los estados excepcionales. -/
structure ReglasGobierno where
  /-- Art. 99.3: espera entre las dos votaciones de investidura, en horas. -/
  investiduraEsperaHoras : Horas
  /-- Art. 99.5: plazo máximo desde la primera votación, en meses. -/
  investiduraPlazoMeses : Nat
  /-- Art. 113.3: espera mínima para votar la moción de censura, en días. -/
  censuraEsperaDias : Plazo
  /-- Art. 113.3: días para presentar mociones alternativas. -/
  censuraAlternativasDias : Plazo
  /-- Art. 113.2: fracción de Diputados que puede proponerla (una décima). -/
  censuraFraccion : Nat
  /-- Art. 115.3: espera entre disoluciones, en años. -/
  disolucionEsperaAnios : Nat
  /-- Art. 116.2: duración máxima del estado de alarma, en días. -/
  alarmaDias : Plazo
  /-- Art. 116.3: duración máxima del estado de excepción, en días. -/
  excepcionDias : Plazo
  /-- Art. 116.3: prórroga del estado de excepción, en días. -/
  excepcionProrrogaDias : Plazo
  /-- Art. 99.3: mayoría de la primera votación de investidura. -/
  mayoriaInvestidura : Mayoria
  /-- Art. 99.3: mayoría de la segunda votación. -/
  mayoriaInvestiduraSegunda : Mayoria
  deriving Repr

/-! ## Poder Judicial (Título VI) -/

/-- Parámetros del Consejo General del Poder Judicial (art. 122.3). -/
structure ReglasJusticia where
  /-- Total de vocales. -/
  cgpjVocales : Nat
  /-- Vocales entre Jueces y Magistrados. -/
  cgpjJudiciales : Nat
  /-- Vocales a propuesta del Congreso. -/
  cgpjCongreso : Nat
  /-- Vocales a propuesta del Senado. -/
  cgpjSenado : Nat
  /-- Duración del mandato, en años. -/
  cgpjAnios : Nat
  /-- Mayoría de Congreso y Senado para elegir vocales. -/
  cgpjMayoria : Mayoria
  /-- Años de ejercicio profesional exigidos. -/
  antiguedadMinima : Nat
  deriving Repr

/-! ## Tribunal Constitucional (Título IX) -/

/-- Parámetros del Tribunal Constitucional. -/
structure ReglasTribunalConstitucional where
  /-- Art. 159.1: número de miembros. -/
  miembros : Nat
  /-- Art. 159.1: a propuesta del Congreso. -/
  porCongreso : Nat
  /-- Art. 159.1: a propuesta del Senado. -/
  porSenado : Nat
  /-- Art. 159.1: a propuesta del Gobierno. -/
  porGobierno : Nat
  /-- Art. 159.1: a propuesta del CGPJ. -/
  porCGPJ : Nat
  /-- Art. 159.1: mayoría exigida en Congreso y Senado. -/
  mayoriaPropuesta : Mayoria
  /-- Art. 159.3: duración del mandato, en años. -/
  anios : Nat
  /-- Art. 159.3: renovación por terceras partes cada tres años. -/
  renovacionAnios : Nat
  /-- Art. 159.3: número de tercios. -/
  tercios : Nat
  /-- Art. 159.2: años de ejercicio profesional exigidos. -/
  antiguedadMinima : Nat
  /-- Art. 160: mandato del Presidente, en años. -/
  presidenteAnios : Nat
  /-- Art. 161.2: plazo máximo para ratificar o levantar la suspensión. -/
  suspensionMeses : Nat
  /-- Art. 162.1.a: Diputados legitimados para el recurso. -/
  diputadosLegitimados : Nat
  /-- Art. 162.1.a: Senadores legitimados para el recurso. -/
  senadoresLegitimados : Nat
  deriving Repr

/-! ## Economía y Hacienda (Título VII) -/

/-- Parámetros presupuestarios. -/
structure ReglasHacienda where
  /-- Art. 134.3: antelación con que el Gobierno presenta los Presupuestos. -/
  presupuestosAntelacionMeses : Nat
  /-- Art. 135.4: mayoría del Congreso para superar los límites de déficit. -/
  mayoriaExcepcionDeficit : Mayoria
  deriving Repr

/-! ## Organización territorial (Título VIII) -/

/-- Parámetros del proceso autonómico. -/
structure ReglasTerritorio where
  /-- Art. 143.2: numerador de la fracción de municipios (dos tercios). -/
  iniciativaMunicipiosNum : Nat
  /-- Art. 143.2: denominador de la fracción de municipios. -/
  iniciativaMunicipiosDen : Nat
  /-- Art. 143.2: la iniciativa exige mayoría del censo de cada provincia. -/
  iniciativaCensoMayoria : Bool
  /-- Art. 143.2: plazo para cumplir los requisitos, en meses. -/
  iniciativaPlazoMeses : Nat
  /-- Art. 143.3: espera para reiterar la iniciativa, en años. -/
  reiteracionAnios : Nat
  /-- Art. 148.2: espera para ampliar competencias, en años. -/
  ampliacionAnios : Nat
  /-- Art. 151.1: numerador de la fracción de municipios (tres cuartos). -/
  iniciativa151MunicipiosNum : Nat
  /-- Art. 151.1: denominador de la fracción de municipios. -/
  iniciativa151MunicipiosDen : Nat
  /-- Art. 151.2.2.º: plazo de la Comisión Constitucional, en meses. -/
  comisionConstitucionalMeses : Nat
  /-- Art. 152.2: la reforma de los Estatutos exige referéndum. -/
  reformaEstatutosReferendum : Bool
  /-- Art. 151.2.1.º: mayoría de la Asamblea de Parlamentarios. -/
  mayoriaAsamblea151 : Mayoria
  deriving Repr

/-! ## Reforma constitucional (Título X) -/

/-- Parámetros de la reforma. -/
structure ReglasReforma where
  /-- Art. 168.1: partes protegidas, como rangos de artículos inclusive. -/
  rangosProtegidos : List (Nat × Nat)
  /-- Art. 167.1: mayoría de cada Cámara. -/
  mayoriaOrdinaria : Mayoria
  /-- Art. 167.2: mayoría del Congreso tras el veto del Senado. -/
  mayoriaOrdinariaCongreso : Mayoria
  /-- Art. 168: mayoría de cada Cámara en el procedimiento agravado. -/
  mayoriaAgravada : Mayoria
  /-- Art. 167.3: fracción de miembros que puede pedir referéndum. -/
  referendumFraccion : Nat
  /-- Art. 167.3: días para solicitar el referéndum. -/
  referendumDias : Plazo
  deriving Repr

/-! ## La Constitución -/

/-- El texto en vigor como valor. Cada `Enmienda` es una edición de este
registro. -/
structure Constitucion where
  /-- Títulos III y V. -/
  cortes : ReglasCortes
  /-- Título II. -/
  corona : ReglasCorona
  /-- Títulos IV y V, arts. 116 y 169. -/
  gobierno : ReglasGobierno
  /-- Título VI. -/
  justicia : ReglasJusticia
  /-- Título VII. -/
  hacienda : ReglasHacienda
  /-- Título VIII. -/
  territorio : ReglasTerritorio
  /-- Título IX. -/
  constitucional : ReglasTribunalConstitucional
  /-- Título X. -/
  reforma : ReglasReforma
  /-- Título I: derechos y su régimen. -/
  derechos : List Derecho
  deriving Repr

/-- Art. 168.1: ¿está el artículo en una parte protegida? -/
def Constitucion.protegido (c : Constitucion) (art : Nat) : Bool :=
  c.reforma.rangosProtegidos.any (fun (a, b) => a ≤ art && art ≤ b)

/-! ## Vigente -/

/-- El texto en vigor. Los derechos del Título I se registran uno a uno con el
régimen de los arts. 53, 55 y 81.

INTERPRETACIÓN: la reserva de ley orgánica del art. 81.1 se predica de todos
los derechos fundamentales (art. 14 y Sección 1.ª) y solo de ellos; los
derechos del art. 30 en adelante son de ley ordinaria. -/
def vigente : Constitucion where
  cortes :=
    { diputadosMin := 300
      diputadosMax := 400
      diputadosCeutaMelilla := 1
      senadoresPorProvincia := 4
      senadoresIslaMayor := 3
      senadoresIslaMenor := 1
      senadoresCeutaMelilla := 2
      senadoresPorMillon := 1
      diputacionPermanenteMin := 21
      mandatoAnios := 4
      eleccionesMinDias := 30
      eleccionesMaxDias := 60
      convocatoriaDias := 25
      senadoPlazoDias := 60
      senadoPlazoUrgenteDias := 20
      sancionReyDias := 15
      decretoLeyCongresoDias := 30
      delegacionCCSAMiembros := 3
      firmasIniciativaPopular := 500000
      edadVoto := 18
      mayoriaReglamentos := .absoluta
      mayoriaSesionConjunta := .absoluta
      mayoriaSesionPublica := .absoluta
      mayoriaLeyOrganica := .absoluta
      mayoriaVetoSenado := .absoluta
      mayoriaRatificacionVeto := .absoluta
      mayoriaConfianza := .simple
      mayoriaCensura := .absoluta
      mayoriaEstadoSitio := .absoluta
      mayoriaArmonizacion := .absoluta
      mayoriaCoercion := .absoluta }
  corona :=
    { mayoriaEdad := 18
      preferenciaVaron := true
      tamanosRegencia := [1, 3, 5]
      refrendoObligatorio := true
      tutelaIncompatibleCargo := true }
  gobierno :=
    { investiduraEsperaHoras := 48
      investiduraPlazoMeses := 2
      censuraEsperaDias := 5
      censuraAlternativasDias := 2
      censuraFraccion := 10
      disolucionEsperaAnios := 1
      alarmaDias := 15
      excepcionDias := 30
      excepcionProrrogaDias := 30
      mayoriaInvestidura := .absoluta
      mayoriaInvestiduraSegunda := .simple }
  justicia :=
    { cgpjVocales := 20
      cgpjJudiciales := 12
      cgpjCongreso := 4
      cgpjSenado := 4
      cgpjAnios := 5
      cgpjMayoria := .tresQuintos
      antiguedadMinima := 15 }
  hacienda :=
    { presupuestosAntelacionMeses := 3
      mayoriaExcepcionDeficit := .absoluta }
  territorio :=
    { iniciativaMunicipiosNum := 2
      iniciativaMunicipiosDen := 3
      iniciativaCensoMayoria := true
      iniciativaPlazoMeses := 6
      reiteracionAnios := 5
      ampliacionAnios := 5
      iniciativa151MunicipiosNum := 3
      iniciativa151MunicipiosDen := 4
      comisionConstitucionalMeses := 2
      reformaEstatutosReferendum := true
      mayoriaAsamblea151 := .absoluta }
  constitucional :=
    { miembros := 12
      porCongreso := 4
      porSenado := 4
      porGobierno := 2
      porCGPJ := 2
      mayoriaPropuesta := .tresQuintos
      anios := 9
      renovacionAnios := 3
      tercios := 3
      antiguedadMinima := 15
      presidenteAnios := 3
      suspensionMeses := 5
      diputadosLegitimados := 50
      senadoresLegitimados := 50 }
  reforma :=
    { rangosProtegidos := [(1, 9), (15, 29), (56, 65)]
      mayoriaOrdinaria := .tresQuintos
      mayoriaOrdinariaCongreso := .dosTercios
      mayoriaAgravada := .dosTercios
      referendumFraccion := 10
      referendumDias := 15 }
  derechos :=
    [ -- Art. 14: igualdad ante la ley (art. 53.2, amparo).
    { articulo := 14, apartado := "", nombre := "igualdad ante la ley"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 15: vida e integridad física y moral.
    { articulo := 15, apartado := "", nombre := "vida e integridad"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 16: libertad ideológica, religiosa y de culto.
    { articulo := 16, apartado := "", nombre := "libertad ideológica y religiosa"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 17: libertad y seguridad; art. 55.1 suspende el artículo entero,
    -- salvo el 17.3 respecto del estado de excepción.
    { articulo := 17, apartado := "", nombre := "libertad y seguridad"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := true },
    { articulo := 17, apartado := "3", nombre := "información al detenido"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.sitio], suspensionIndividual := false },
    -- Art. 18: honor, intimidad, domicilio y comunicaciones. El art. 55.1
    -- suspende los apartados 2 y 3.
    { articulo := 18, apartado := "1", nombre := "honor e intimidad"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    { articulo := 18, apartado := "2-3", nombre := "domicilio y comunicaciones"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := true },
    -- Art. 19: residencia y circulación.
    { articulo := 19, apartado := "", nombre := "residencia y circulación"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := false },
    -- Art. 20: libertades de expresión e información. El art. 55.1 suspende
    -- los apartados 1.a), 1.d) y 5, no la creación artística ni la cátedra.
    { articulo := 20, apartado := "1.a", nombre := "libertad de expresión"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := false },
    { articulo := 20, apartado := "1.b", nombre := "creación literaria y artística"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    { articulo := 20, apartado := "1.c", nombre := "libertad de cátedra"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    { articulo := 20, apartado := "1.d", nombre := "libertad de información"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := false },
    { articulo := 20, apartado := "5", nombre := "secuestro judicial de publicaciones"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := false },
    -- Art. 21: reunión y manifestación.
    { articulo := 21, apartado := "", nombre := "reunión y manifestación"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := false },
    -- Art. 22: asociación.
    { articulo := 22, apartado := "", nombre := "asociación"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 23: participación política.
    { articulo := 23, apartado := "", nombre := "participación política"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 24: tutela judicial efectiva.
    { articulo := 24, apartado := "", nombre := "tutela judicial efectiva"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 25: legalidad penal.
    { articulo := 25, apartado := "", nombre := "legalidad penal"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 26: prohibición de Tribunales de Honor.
    { articulo := 26, apartado := "", nombre := "prohibición de Tribunales de Honor"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 27: educación y libertad de enseñanza.
    { articulo := 27, apartado := "", nombre := "educación"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 28: sindicación y huelga; el art. 55.1 suspende el 28.2.
    { articulo := 28, apartado := "1", nombre := "libertad sindical"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    { articulo := 28, apartado := "2", nombre := "huelga"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [.excepcion, .sitio], suspensionIndividual := false },
    -- Art. 29: petición.
    { articulo := 29, apartado := "", nombre := "petición"
      nivel := .fundamental, amparo := true, reservaLeyOrganica := true
      suspension := [], suspensionIndividual := false },
    -- Art. 30: deber de defender España y objeción de conciencia. El art.
    -- 53.2 extiende el amparo a la objeción de conciencia.
    { articulo := 30, apartado := "", nombre := "defensa y objeción de conciencia"
      nivel := .ordinario, amparo := true, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    -- Arts. 31-38: derechos y deberes de los ciudadanos (art. 53.1).
    { articulo := 31, apartado := "", nombre := "tributación"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 32, apartado := "", nombre := "matrimonio"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 33, apartado := "", nombre := "propiedad y herencia"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 34, apartado := "", nombre := "fundación"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 35, apartado := "", nombre := "trabajo"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 36, apartado := "", nombre := "colegios profesionales"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 37, apartado := "1", nombre := "negociación colectiva"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 37, apartado := "2", nombre := "conflicto colectivo"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [.excepcion, .sitio], suspensionIndividual := false },
    { articulo := 38, apartado := "", nombre := "libertad de empresa"
      nivel := .ordinario, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    -- Arts. 39-52: principios rectores (art. 53.3).
    { articulo := 39, apartado := "", nombre := "protección de la familia"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 40, apartado := "", nombre := "progreso social y económico"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 41, apartado := "", nombre := "Seguridad Social"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 42, apartado := "", nombre := "trabajadores en el extranjero"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 43, apartado := "", nombre := "protección de la salud"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 44, apartado := "", nombre := "acceso a la cultura"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 45, apartado := "", nombre := "medio ambiente"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 46, apartado := "", nombre := "patrimonio histórico"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 47, apartado := "", nombre := "vivienda"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 48, apartado := "", nombre := "juventud"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 49, apartado := "", nombre := "personas con discapacidad"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 50, apartado := "", nombre := "tercera edad"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 51, apartado := "", nombre := "consumidores y usuarios"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false },
    { articulo := 52, apartado := "", nombre := "organizaciones profesionales"
      nivel := .principio, amparo := false, reservaLeyOrganica := false
      suspension := [], suspensionIndividual := false } ]

end CE78
