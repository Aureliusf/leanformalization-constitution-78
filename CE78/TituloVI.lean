import CE78.Cobertura

/-!
# Título VI. Del Poder Judicial (arts. 117–127)

Estatuto de Jueces y Magistrados (inamovilidad, exclusividad, unidad
jurisdiccional), garantías del proceso (publicidad, motivación, gratuidad,
indemnización), composición y nombramiento del Consejo General del Poder
Judicial, nombramientos del Presidente del Tribunal Supremo y del Fiscal
General del Estado, e incompatibilidades de Jueces, Magistrados y Fiscales.

Sigue la forma de `CE78.TituloX`: `Reglas`, `vigente`, funciones sobre
`Reglas`, teoremas, `invariantes` y `cobertura`.
-/

namespace CE78.TituloVI

/-! ## Tipos -/

/-- Art. 117.1: notas que el texto predica de Jueces y Magistrados. -/
inductive NotaJudicial where
  | independiente | inamovible | responsable | sometidoSoloALey
  deriving DecidableEq, Repr

/-- Art. 117.2: medidas sobre un Juez o Magistrado. `otra` es cualquier medida
que el art. 117.2 no nombra. -/
inductive Medida where
  | separacion | suspension | traslado | jubilacion | otra
  deriving DecidableEq, Repr

/-- Arts. 117.3 y 117.4: funciones que puede pretender ejercer un Juzgado o
Tribunal. -/
inductive Funcion where
  /-- Juzgar y hacer ejecutar lo juzgado (art. 117.3). -/
  | jurisdiccional
  /-- Función atribuida por una ley (art. 117.4): si la atribución es expresa
  y si lo es en garantía de algún derecho. -/
  | atribuidaPorLey (expresa enGarantiaDeDerecho : Bool)
  /-- Cualquier otra función, sin atribución legal. -/
  | otra
  deriving DecidableEq, Repr

/-- Órdenes jurisdiccionales, para las reglas que distinguen la materia
criminal (arts. 120.2 y 125). -/
inductive Orden where
  | civil | penal | contenciosoAdministrativo | social | militar
  deriving DecidableEq, Repr

/-- Art. 121: origen de un daño imputable a la Administración de Justicia. -/
inductive CausaDano where
  | errorJudicial | funcionamientoAnormal | otra
  deriving DecidableEq, Repr

/-- Art. 122.2: funciones del Consejo que la ley orgánica debe regular "en
particular". -/
inductive FuncionConsejo where
  | nombramientos | ascensos | inspeccion | regimenDisciplinario
  deriving DecidableEq, Repr

/-- Art. 122.3: procedencia de un vocal del Consejo General del Poder
Judicial. -/
inductive Origen where
  /-- Uno de los doce "entre Jueces y Magistrados de todas las categorías
  judiciales". -/
  | judicial
  /-- Uno de los cuatro a propuesta del Congreso. -/
  | congreso
  /-- Uno de los cuatro a propuesta del Senado. -/
  | senado
  deriving DecidableEq, Repr

/-- Cargos cuyo nombramiento regula el Título VI (arts. 122.3, 123.2 y
124.4). -/
inductive Cargo where
  | vocal (o : Origen)
  | presidenteTribunalSupremo
  | fiscalGeneral
  deriving DecidableEq, Repr

/-- Cómo se nombra un cargo: quién nombra, quién propone (`none` cuando la
Constitución no lo fija) y a quién hay que oír. -/
structure ReglaNombramiento where
  nombra : Organo
  propone : Option Organo
  oidos : List Organo
  deriving DecidableEq, Repr

/-- Art. 124.2: principios de actuación del Ministerio Fiscal. -/
inductive PrincipioFiscal where
  | unidadDeActuacion | dependenciaJerarquica | legalidad | imparcialidad
  deriving DecidableEq, Repr

/-- Art. 125: formas de participación de los ciudadanos en la Administración
de Justicia. -/
inductive Participacion where
  | accionPopular | jurado | tribunalesConsuetudinarios
  deriving DecidableEq, Repr

/-- Art. 126: funciones en las que la policía judicial depende de Jueces,
Tribunales y Ministerio Fiscal. -/
inductive FuncionPolicial where
  | averiguacionDelDelito | descubrimientoDelDelincuente
  | aseguramientoDelDelincuente | otra
  deriving DecidableEq, Repr

/-- Art. 127.1: carreras sujetas a las prohibiciones. -/
inductive Carrera where
  /-- Jueces y Magistrados. -/
  | judicial
  /-- Fiscales. -/
  | fiscal
  deriving DecidableEq, Repr

/-- Art. 127.1: actividades cuya compatibilidad se pregunta. -/
inductive Actividad where
  | otroCargoPublico | partidoPolitico | sindicato | asociacionProfesional
  deriving DecidableEq, Repr

/-- Materias que el Título VI remite a la ley. -/
inductive Materia where
  /-- Art. 117.2: causas y garantías de separación, suspensión, traslado y
  jubilación. -/
  | causasDeRemocion
  /-- Art. 117.3: Juzgados y Tribunales, competencia y procedimiento. -/
  | competenciaYProcedimiento
  /-- Art. 117.5: ejercicio de la jurisdicción militar. -/
  | jurisdiccionMilitar
  /-- Art. 119: supuestos de justicia gratuita. -/
  | gratuidad
  /-- Art. 120.1: excepciones a la publicidad. -/
  | excepcionesPublicidad
  /-- Art. 121: indemnización por error judicial y funcionamiento anormal. -/
  | indemnizacion
  /-- Art. 122.1: constitución, funcionamiento y gobierno de Juzgados y
  Tribunales. -/
  | organizacionJudicial
  /-- Art. 122.1: estatuto de Jueces y Magistrados de carrera y del personal
  al servicio de la Administración de Justicia. -/
  | estatutoJudicial
  /-- Art. 122.2: estatuto, incompatibilidades y funciones del Consejo. -/
  | estatutoConsejo
  /-- Art. 122.3: términos de la designación de los doce vocales judiciales. -/
  | vocalesJudiciales
  /-- Art. 123.2: forma del nombramiento del Presidente del Tribunal
  Supremo. -/
  | nombramientoPresidenteSupremo
  /-- Art. 124.3: estatuto orgánico del Ministerio Fiscal. -/
  | estatutoFiscal
  /-- Art. 125: acción popular y Jurado. -/
  | jurado
  /-- Art. 126: policía judicial. -/
  | policiaJudicial
  /-- Art. 127.1: asociación profesional de Jueces, Magistrados y Fiscales. -/
  | asociacionProfesional
  /-- Art. 127.2: incompatibilidades de los miembros del poder judicial. -/
  | incompatibilidades
  deriving DecidableEq, Repr

/-- Todas las materias reservadas del Título VI. -/
def Materia.todas : List Materia :=
  [.causasDeRemocion, .competenciaYProcedimiento, .jurisdiccionMilitar, .gratuidad,
   .excepcionesPublicidad, .indemnizacion, .organizacionJudicial, .estatutoJudicial,
   .estatutoConsejo, .vocalesJudiciales, .nombramientoPresidenteSupremo, .estatutoFiscal,
   .jurado, .policiaJudicial, .asociacionProfesional, .incompatibilidades]

/-! ## Reglas -/

/-- Las reglas del Título VI como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Art. 117.1: en nombre de quién se administra la justicia. -/
  enNombreDe : Organo
  /-- Art. 117.1: notas de Jueces y Magistrados. -/
  notasJudiciales : List NotaJudicial
  /-- Art. 117.2: medidas que solo caben por causa y con garantías legales. -/
  medidasTasadas : List Medida
  /-- Art. 117.3: la potestad jurisdiccional corresponde exclusivamente a
  Juzgados y Tribunales determinados por las leyes. -/
  exclusividad : Bool
  /-- Art. 117.4: una ley puede atribuirles otras funciones, expresamente y
  en garantía de un derecho. -/
  funcionesPorLey : Bool
  /-- Art. 117.5: unidad jurisdiccional como base de la organización. -/
  unidadJurisdiccional : Bool
  /-- Art. 117.5: cabe jurisdicción militar en el ámbito estrictamente
  castrense. -/
  militarEnAmbitoCastrense : Bool
  /-- Art. 117.5: estados del art. 116 en los que cabe jurisdicción militar. -/
  militarEnEstados : List EstadoExcepcional
  /-- Art. 117.6: se prohíben los Tribunales de excepción. -/
  prohibeTribunalesDeExcepcion : Bool
  /-- Art. 118: es obligado cumplir las resoluciones firmes. -/
  cumplimientoObligado : Bool
  /-- Art. 118: es obligado prestar la colaboración requerida. -/
  colaboracionObligada : Bool
  /-- Art. 119: la justicia es gratuita en todo caso para quien acredite
  insuficiencia de recursos. -/
  gratuitaPorInsuficiencia : Bool
  /-- Art. 120.1: las actuaciones judiciales son públicas. -/
  actuacionesPublicas : Bool
  /-- Art. 120.2: el procedimiento es predominantemente oral. -/
  oralidadPredominante : Bool
  /-- Art. 120.2: órdenes en los que la oralidad rige "sobre todo". -/
  oralidadReforzada : List Orden
  /-- Art. 120.3: las sentencias son siempre motivadas. -/
  sentenciasMotivadas : Bool
  /-- Art. 120.3: las sentencias se pronuncian en audiencia pública. -/
  sentenciasEnAudienciaPublica : Bool
  /-- Art. 121: causas de daño que dan derecho a indemnización a cargo del
  Estado. -/
  causasIndemnizables : List CausaDano
  /-- Art. 122.1: Jueces y Magistrados de carrera forman un Cuerpo único. -/
  cuerpoUnico : Bool
  /-- Art. 122.2: órgano de gobierno del poder judicial. -/
  organoDeGobierno : Organo
  /-- Art. 122.2: funciones del Consejo que la ley orgánica regula en
  particular. -/
  funcionesConsejo : List FuncionConsejo
  /-- Art. 122.3: el Presidente del Tribunal Supremo integra y preside el
  Consejo. -/
  presidePresidenteSupremo : Bool
  /-- Art. 122.3: vocales nombrados por el Rey. -/
  vocales : Nat
  /-- Art. 122.3: duración del mandato de los vocales. -/
  mandatoVocales : Plazo
  /-- Art. 122.3: vocales entre Jueces y Magistrados. -/
  cuotaJudicial : Nat
  /-- Art. 122.3: vocales a propuesta del Congreso. -/
  cuotaCongreso : Nat
  /-- Art. 122.3: vocales a propuesta del Senado. -/
  cuotaSenado : Nat
  /-- Art. 122.3: mayoría de cada Cámara para elegir a sus vocales. -/
  mayoriaVocales : Mayoria
  /-- Art. 122.3: años de ejercicio que los vocales juristas deben superar
  ("más de quince"). -/
  aniosEjercicioVocal : Nat
  /-- Art. 123.1: órgano jurisdiccional superior en todos los órdenes. -/
  organoSuperior : Organo
  /-- Art. 123.1: la superioridad cede en materia de garantías
  constitucionales. -/
  salvoGarantiasConstitucionales : Bool
  /-- Arts. 122.3, 123.2 y 124.4: cómo se nombra cada cargo. -/
  nombramientos : List (Cargo × ReglaNombramiento)
  /-- Art. 124.2: principios de actuación del Ministerio Fiscal. -/
  principiosFiscal : List PrincipioFiscal
  /-- Art. 124.2: principios a los que se sujeta "en todo caso". -/
  principiosFiscalEnTodoCaso : List PrincipioFiscal
  /-- Art. 125: formas de participación ciudadana. -/
  participacion : List Participacion
  /-- Art. 125: órdenes en los que cabe el Jurado. -/
  ordenesJurado : List Orden
  /-- Art. 126: de quién depende la policía judicial. -/
  policiaDependeDe : List Organo
  /-- Art. 126: funciones en las que depende de ellos. -/
  funcionesPoliciaJudicial : List FuncionPolicial
  /-- Art. 127.1: carreras sujetas a las prohibiciones. -/
  carrerasSujetas : List Carrera
  /-- Art. 127.1: actividades prohibidas mientras se hallen en activo. -/
  prohibidasEnActivo : List Actividad
  /-- Clase de norma a la que se reserva cada materia. -/
  reservas : List (Materia × Norma)
  deriving Repr

/-- El Título VI en vigor.

INTERPRETACIÓN (art. 122.3, total): el Presidente del Tribunal Supremo se
suma a los veinte vocales ("integrado por el Presidente [...] y por veinte
miembros"), de modo que el Consejo tiene veintiún miembros. Se rechaza
contarlo entre los veinte.

INTERPRETACIÓN (art. 122.3, vocales judiciales): el texto no dice quién
propone a los doce vocales judiciales; lo deja a "los términos que establezca
la ley orgánica". Por eso su regla de nombramiento no fija proponente ni
exige votación. Se rechaza tanto la lectura que impone su elección por los
propios Jueces como la que extiende a los doce la propuesta de las Cámaras:
el texto no dice ninguna de las dos cosas.

INTERPRETACIÓN (art. 122.3, requisitos): "todos ellos de reconocida
competencia y con más de quince años de ejercicio" se refiere a los "abogados
y otros juristas", es decir, a los ocho vocales de las Cámaras. Se rechaza
extender el requisito a los doce vocales judiciales, de los que el texto solo
pide ser Jueces o Magistrados "de todas las categorías".

INTERPRETACIÓN (reservas): "la ley" sin adjetivo se registra como ley
ordinaria, y "ley orgánica" solo donde el texto lo dice (art. 122). Se
rechaza elevar a orgánica, por conexión con el art. 122.1, las materias que
el texto remite a "la ley" (arts. 117.2, 123.2, 127.2), aunque el legislador
las haya regulado en la misma ley orgánica.

INTERPRETACIÓN (art. 127.1): "Jueces y Magistrados" es una sola carrera, la
judicial; la distinción es de categoría y el texto les da el mismo régimen. -/
def vigente : Reglas where
  enNombreDe := .rey
  notasJudiciales := [.independiente, .inamovible, .responsable, .sometidoSoloALey]
  medidasTasadas := [.separacion, .suspension, .traslado, .jubilacion]
  exclusividad := true
  funcionesPorLey := true
  unidadJurisdiccional := true
  militarEnAmbitoCastrense := true
  militarEnEstados := [.sitio]
  prohibeTribunalesDeExcepcion := true
  cumplimientoObligado := true
  colaboracionObligada := true
  gratuitaPorInsuficiencia := true
  actuacionesPublicas := true
  oralidadPredominante := true
  oralidadReforzada := [.penal]
  sentenciasMotivadas := true
  sentenciasEnAudienciaPublica := true
  causasIndemnizables := [.errorJudicial, .funcionamientoAnormal]
  cuerpoUnico := true
  organoDeGobierno := .consejoGeneralPoderJudicial
  funcionesConsejo := [.nombramientos, .ascensos, .inspeccion, .regimenDisciplinario]
  presidePresidenteSupremo := true
  vocales := 20
  mandatoVocales := anios 5
  cuotaJudicial := 12
  cuotaCongreso := 4
  cuotaSenado := 4
  mayoriaVocales := .tresQuintos
  aniosEjercicioVocal := 15
  organoSuperior := .tribunalSupremo
  salvoGarantiasConstitucionales := true
  nombramientos := [
    (.vocal .judicial, ⟨.rey, none, []⟩),
    (.vocal .congreso, ⟨.rey, some .congreso, []⟩),
    (.vocal .senado, ⟨.rey, some .senado, []⟩),
    (.presidenteTribunalSupremo, ⟨.rey, some .consejoGeneralPoderJudicial, []⟩),
    (.fiscalGeneral, ⟨.rey, some .gobierno, [.consejoGeneralPoderJudicial]⟩)]
  principiosFiscal := [.unidadDeActuacion, .dependenciaJerarquica, .legalidad, .imparcialidad]
  principiosFiscalEnTodoCaso := [.legalidad, .imparcialidad]
  participacion := [.accionPopular, .jurado, .tribunalesConsuetudinarios]
  ordenesJurado := [.penal]
  policiaDependeDe := [.juecesYTribunales, .ministerioFiscal]
  funcionesPoliciaJudicial :=
    [.averiguacionDelDelito, .descubrimientoDelDelincuente, .aseguramientoDelDelincuente]
  carrerasSujetas := [.judicial, .fiscal]
  prohibidasEnActivo := [.otroCargoPublico, .partidoPolitico, .sindicato]
  reservas := [
    (.causasDeRemocion, .leyOrdinaria),
    (.competenciaYProcedimiento, .leyOrdinaria),
    (.jurisdiccionMilitar, .leyOrdinaria),
    (.gratuidad, .leyOrdinaria),
    (.excepcionesPublicidad, .leyOrdinaria),
    (.indemnizacion, .leyOrdinaria),
    (.organizacionJudicial, .leyOrganica),
    (.estatutoJudicial, .leyOrganica),
    (.estatutoConsejo, .leyOrganica),
    (.vocalesJudiciales, .leyOrganica),
    (.nombramientoPresidenteSupremo, .leyOrdinaria),
    (.estatutoFiscal, .leyOrdinaria),
    (.jurado, .leyOrdinaria),
    (.policiaJudicial, .leyOrdinaria),
    (.asociacionProfesional, .leyOrdinaria),
    (.incompatibilidades, .leyOrdinaria)]

/-! ## Estatuto de Jueces y Magistrados (art. 117) -/

/-- Art. 117.1: ¿predica el texto esta nota de Jueces y Magistrados? -/
def Reglas.tieneNota (r : Reglas) (n : NotaJudicial) : Bool := r.notasJudiciales.contains n

/-- Una medida adoptada sobre un Juez o Magistrado. -/
structure MedidaAdoptada where
  medida : Medida
  /-- Se funda en una causa prevista en la ley. -/
  causaLegal : Bool
  /-- Se adoptó con las garantías previstas en la ley. -/
  garantiasLegales : Bool
  deriving DecidableEq, Repr

/-- Art. 117.2: una medida tasada solo es válida por causa legal y con las
garantías legales.

INTERPRETACIÓN: "por alguna de las causas y con las garantías" exige las dos
cosas a la vez. Se rechaza que baste la causa legal sin las garantías. -/
def Reglas.medidaValida (r : Reglas) (m : MedidaAdoptada) : Bool :=
  !r.medidasTasadas.contains m.medida || (m.causaLegal && m.garantiasLegales)

/-- Un órgano que pretende juzgar. -/
structure Juzgador where
  /-- Es un Juzgado o Tribunal. -/
  juzgadoOTribunal : Bool
  /-- Lo determina una ley, con sus normas de competencia y procedimiento. -/
  determinadoPorLey : Bool
  /-- Es un Tribunal de excepción. -/
  deExcepcion : Bool
  deriving DecidableEq, Repr

/-- Art. 117.6: el órgano no es un Tribunal de excepción prohibido. -/
def Reglas.tribunalAdmisible (r : Reglas) (j : Juzgador) : Bool :=
  !(r.prohibeTribunalesDeExcepcion && j.deExcepcion)

/-- Arts. 117.3 y 117.6: ¿puede este órgano ejercer la potestad
jurisdiccional? Solo un Juzgado o Tribunal determinado por las leyes que no
sea de excepción. -/
def Reglas.puedeJuzgar (r : Reglas) (j : Juzgador) : Bool :=
  (!r.exclusividad || (j.juzgadoOTribunal && j.determinadoPorLey)) && r.tribunalAdmisible j

/-- Art. 117.4: ¿puede un Juzgado o Tribunal ejercer esta función? La
jurisdiccional siempre; otra, solo si una ley la atribuye expresamente y en
garantía de un derecho. -/
def Reglas.funcionPermitida (r : Reglas) : Funcion → Bool
  | .jurisdiccional => true
  | .atribuidaPorLey expresa garantia => r.funcionesPorLey && expresa && garantia
  | .otra => false

/-- Un asunto del que pretende conocer la jurisdicción militar. -/
structure AsuntoMilitar where
  /-- Pertenece al ámbito estrictamente castrense. -/
  estrictamenteCastrense : Bool
  /-- Estado del art. 116 declarado, si lo hay. -/
  estado : Option EstadoExcepcional
  deriving DecidableEq, Repr

/-- Art. 117.5: ¿cabe la jurisdicción militar sobre el asunto?

INTERPRETACIÓN: "en el ámbito estrictamente castrense y en los supuestos de
estado de sitio" enumera dos supuestos alternativos. Se rechaza la lectura
acumulativa, que solo admitiría la jurisdicción militar sobre asuntos
castrenses durante el estado de sitio. -/
def Reglas.jurisdiccionMilitar (r : Reglas) (a : AsuntoMilitar) : Bool :=
  (r.militarEnAmbitoCastrense && a.estrictamenteCastrense) ||
  (match a.estado with
    | some e => r.militarEnEstados.contains e
    | none => false)

/-! ## Garantías del proceso (arts. 118–121) -/

/-- Art. 118: ¿es obligado cumplir la resolución? Solo las firmes.

INTERPRETACIÓN: el adjetivo "firmes" alcanza a "las sentencias y demás
resoluciones". Se rechaza que el art. 118 imponga por sí mismo cumplir las
no firmes; su ejecución provisional queda a la ley. -/
def Reglas.obligadoCumplir (r : Reglas) (firme : Bool) : Bool :=
  r.cumplimientoObligado && firme

/-- Art. 118: ¿es obligado colaborar? Cuando Jueces y Tribunales lo
requieren. -/
def Reglas.obligadoColaborar (r : Reglas) (requerida : Bool) : Bool :=
  r.colaboracionObligada && requerida

/-- Art. 119: la justicia es gratuita si lo dispone la ley o si el litigante
acredita insuficiencia de recursos. -/
def Reglas.gratuita (r : Reglas) (loDisponeLaLey insuficienciaAcreditada : Bool) : Bool :=
  loDisponeLaLey || (r.gratuitaPorInsuficiencia && insuficienciaAcreditada)

/-- Art. 120.1: una actuación judicial es válida si es pública o si una ley
de procedimiento prevé la excepción. -/
def Reglas.actuacionValida (r : Reglas) (publica excepcionLegal : Bool) : Bool :=
  !r.actuacionesPublicas || publica || excepcionLegal

/-- Art. 120.2: ¿rige la oralidad de forma reforzada en este orden? -/
def Reglas.oralidadReforzadaEn (r : Reglas) (o : Orden) : Bool :=
  r.oralidadPredominante && r.oralidadReforzada.contains o

/-- Una sentencia, a efectos del art. 120.3. -/
structure Sentencia where
  motivada : Bool
  pronunciadaEnAudienciaPublica : Bool
  deriving DecidableEq, Repr

/-- Art. 120.3: la sentencia está motivada y se pronunció en audiencia
pública.

INTERPRETACIÓN: "siempre" excluye excepciones legales, a diferencia del
art. 120.1, que sí las admite para la publicidad de las actuaciones. Se
rechaza trasladar al pronunciamiento de la sentencia las excepciones del
apartado 1. -/
def Reglas.sentenciaValida (r : Reglas) (s : Sentencia) : Bool :=
  (!r.sentenciasMotivadas || s.motivada) &&
  (!r.sentenciasEnAudienciaPublica || s.pronunciadaEnAudienciaPublica)

/-- Art. 121: ¿da el daño derecho a indemnización a cargo del Estado? -/
def Reglas.indemnizable (r : Reglas) (c : CausaDano) : Bool := r.causasIndemnizables.contains c

/-! ## Reservas de ley -/

/-- Clase de norma a la que el Título VI reserva la materia (arts. 117.2,
117.3, 117.5, 119, 120.1, 121, 122, 123.2, 124.3, 125, 126 y 127). -/
def Reglas.reserva (r : Reglas) (m : Materia) : Option Norma := r.reservas.lookup m

/-- ¿Puede una norma de esta clase regular la materia (arts. 117.2, 117.3,
117.5, 119, 120.1, 121, 122, 123.2, 124.3, 125, 126 y 127)? La reserva de ley
orgánica solo la cubre la ley orgánica; la reserva de "la ley" la cubren la
ley ordinaria y la orgánica; una materia sin reserva admite cualquier norma.

INTERPRETACIÓN: la reserva a "la ley" fija un rango mínimo y no excluye a la
ley orgánica: el art. 122.1 lleva a la ley orgánica del poder judicial el
"estatuto jurídico de los Jueces y Magistrados", del que forman parte las
causas de remoción que el art. 117.2 remite a "la ley". Se rechaza la lectura
de igualdad estricta, que vedaría a la ley orgánica toda materia de ley
ordinaria.

INTERPRETACIÓN: "la ley" a secas es aquí la ley de las Cortes, ordinaria u
orgánica. Se rechaza decidir en este Título si un decreto-ley o un decreto
legislativo cubren la reserva: depende de los arts. 82 y 86, que pertenecen a
otro Título, y la función los rechaza. -/
def Reglas.puedeRegular (r : Reglas) (n : Norma) (m : Materia) : Bool :=
  match r.reserva m with
  | none => true
  | some .leyOrdinaria => n == .leyOrdinaria || n == .leyOrganica
  | some reservada => n == reservada

/-! ## Consejo General del Poder Judicial (art. 122) -/

/-- Art. 122.2: ¿es este el órgano de gobierno del poder judicial? -/
def Reglas.gobierna (r : Reglas) (o : Organo) : Bool := o == r.organoDeGobierno

/-- Art. 122.3: vocales que corresponden a cada procedencia. -/
def Reglas.cuota (r : Reglas) : Origen → Nat
  | .judicial => r.cuotaJudicial
  | .congreso => r.cuotaCongreso
  | .senado => r.cuotaSenado

/-- Art. 122.3: miembros del Consejo, contando al Presidente del Tribunal
Supremo si lo integra. -/
def Reglas.miembrosConsejo (r : Reglas) : Nat :=
  r.vocales + (if r.presidePresidenteSupremo then 1 else 0)

/-- Art. 122.3: las cuotas suman el número de vocales. -/
def Reglas.cuotasCuadran (r : Reglas) : Bool :=
  r.cuotaJudicial + r.cuotaCongreso + r.cuotaSenado == r.vocales

/-- Un candidato a vocal del Consejo. -/
structure Vocal where
  origen : Origen
  /-- Es Juez o Magistrado, de cualquier categoría. -/
  juezOMagistrado : Bool
  /-- Es abogado u otro jurista. -/
  jurista : Bool
  reconocidaCompetencia : Bool
  /-- Años de ejercicio en su profesión. -/
  aniosEjercicio : Nat
  /-- Votación de la Cámara que lo propone, si la hubo. -/
  votacion : Option Votacion := none
  deriving DecidableEq, Repr

/-- Art. 122.3: el candidato es abogado u otro jurista de reconocida
competencia con más años de ejercicio que los exigidos.

INTERPRETACIÓN: "más de quince años" es estrictamente más; quince años
exactos no bastan. Se rechaza leerlo como "al menos quince". -/
def Reglas.juristaIdoneo (r : Reglas) (v : Vocal) : Bool :=
  v.jurista && v.reconocidaCompetencia && decide (v.aniosEjercicio > r.aniosEjercicioVocal)

/-- Art. 122.3: la Cámara lo eligió con la mayoría exigida. -/
def Reglas.elegidoPorCamara (r : Reglas) (v : Vocal) : Bool :=
  match v.votacion with
  | some vt => r.mayoriaVocales.alcanzada vt
  | none => false

/-- Art. 122.3: el candidato reúne lo que el texto pide a los de su
procedencia. -/
def Reglas.vocalValido (r : Reglas) (v : Vocal) : Bool :=
  match v.origen with
  | .judicial => v.juezOMagistrado
  | _ => r.juristaIdoneo v && r.elegidoPorCamara v

/-- Una composición propuesta del Consejo. -/
structure Composicion where
  /-- Lo integra y preside el Presidente del Tribunal Supremo. -/
  presidePresidenteSupremo : Bool
  vocales : List Vocal
  deriving Repr

/-- Vocales de una procedencia en una lista. -/
def numero (o : Origen) (l : List Vocal) : Nat := l.countP (·.origen == o)

/-- Miembros de una composición, con su Presidente. -/
def Composicion.miembros (c : Composicion) : Nat :=
  c.vocales.length + (if c.presidePresidenteSupremo then 1 else 0)

/-- Art. 122.3: la composición tiene la presidencia, el número de vocales y
las cuotas del texto, y todos sus vocales son válidos. -/
def Reglas.composicionValida (r : Reglas) (c : Composicion) : Bool :=
  c.presidePresidenteSupremo == r.presidePresidenteSupremo &&
  c.vocales.length == r.vocales &&
  numero .judicial c.vocales == r.cuotaJudicial &&
  numero .congreso c.vocales == r.cuotaCongreso &&
  numero .senado c.vocales == r.cuotaSenado &&
  c.vocales.all r.vocalValido

/-- Art. 122.3: ¿ha terminado el mandato de un vocal nombrado hace `n`
años? -/
def Reglas.mandatoCumplido (r : Reglas) (n : Nat) : Bool := n ≥ r.mandatoVocales.cantidad

/-! ## Tribunal Supremo y nombramientos (arts. 122.3, 123 y 124.4) -/

/-- Art. 123.1: ¿es el órgano el superior en el asunto? El Tribunal Supremo
en todos los órdenes, salvo en materia de garantías constitucionales.

INTERPRETACIÓN: en materia de garantías constitucionales el art. 123.1 solo
excluye la superioridad del Tribunal Supremo; no dice aquí quién la tiene
(lo hace el Título IX). Se rechaza que este apartado atribuya por sí mismo
esa posición a otro órgano. -/
def Reglas.esSuperior (r : Reglas) (o : Organo) (garantiasConstitucionales : Bool) : Bool :=
  o == r.organoSuperior && !(r.salvoGarantiasConstitucionales && garantiasConstitucionales)

/-- Un nombramiento concreto. -/
structure Nombramiento where
  cargo : Cargo
  nombra : Organo
  propone : Option Organo
  /-- Órganos oídos antes de nombrar. -/
  oidos : List Organo
  deriving DecidableEq, Repr

/-- Arts. 122.3, 123.2 y 124.4: el nombramiento lo hace quien debe, a
propuesta de quien debe (cuando la Constitución lo fija) y oídos los órganos
exigidos.

INTERPRETACIÓN (art. 124.4): "oído el Consejo General del Poder Judicial"
exige la audiencia, no su conformidad; el modelo comprueba que se le oyó y
no el sentido de su parecer. Se rechaza leerlo como informe vinculante. -/
def Reglas.nombramientoValido (r : Reglas) (n : Nombramiento) : Bool :=
  match r.nombramientos.lookup n.cargo with
  | some g =>
    n.nombra == g.nombra &&
    (match g.propone with
      | some o => n.propone == some o
      | none => true) &&
    g.oidos.all n.oidos.contains
  | none => false

/-! ## Ministerio Fiscal, participación y policía judicial (arts. 124–126) -/

/-- Art. 124.2: ¿se sujeta el Ministerio Fiscal a este principio "en todo
caso"? -/
def Reglas.principioEnTodoCaso (r : Reglas) (p : PrincipioFiscal) : Bool :=
  r.principiosFiscalEnTodoCaso.contains p

/-- Art. 125: ¿cabe el Jurado en el proceso? Solo en los órdenes admitidos y
en los procesos que la ley determine. -/
def Reglas.juradoAdmisible (r : Reglas) (o : Orden) (determinadoPorLey : Bool) : Bool :=
  r.participacion.contains .jurado && r.ordenesJurado.contains o && determinadoPorLey

/-- Art. 126: órganos de los que depende la policía judicial en la función
indicada. -/
def Reglas.dependenciaPolicial (r : Reglas) (f : FuncionPolicial) : List Organo :=
  if r.funcionesPoliciaJudicial.contains f then r.policiaDependeDe else []

/-! ## Incompatibilidades (art. 127) -/

/-- Art. 127.1: ¿puede un Juez, Magistrado o Fiscal desempeñar la actividad?
Las prohibidas lo están solo mientras se halle en activo.

INTERPRETACIÓN: "mientras se hallen en activo" limita las tres prohibiciones,
incluida la de pertenecer a partidos o sindicatos. Se rechaza extenderlas a
quien está en excedencia u otra situación distinta del servicio activo. -/
def Reglas.compatible (r : Reglas) (c : Carrera) (enActivo : Bool) (a : Actividad) : Bool :=
  !(r.carrerasSujetas.contains c && enActivo && r.prohibidasEnActivo.contains a)

/-! ## Consecuencias -/

/-- Art. 122.3: doce, cuatro y cuatro suman los veinte vocales. -/
theorem cuotas_vigente :
    vigente.cuota .judicial + vigente.cuota .congreso + vigente.cuota .senado
      = vigente.vocales := by decide

/-- Art. 122.3: con el Presidente del Tribunal Supremo, el Consejo tiene
veintiún miembros. -/
theorem miembrosConsejo_vigente : vigente.miembrosConsejo = 21 := by decide

/-- Los doce vocales judiciales son más de la mitad del Consejo, también
contando al Presidente. -/
theorem mayoria_judicial : 2 * vigente.cuota .judicial > vigente.miembrosConsejo := by decide

/-- Toda lista de vocales se reparte entre las tres procedencias. -/
theorem numero_suma (l : List Vocal) :
    numero .judicial l + numero .congreso l + numero .senado l = l.length := by
  induction l with
  | nil => rfl
  | cons v t ih =>
    simp only [numero, List.countP_cons, List.length_cons] at *
    cases v.origen <;> simp <;> omega

/-- Si existe una composición válida, las cuotas suman el número de vocales:
con cualesquiera reglas, una enmienda que descuadre las cuotas deja al
Consejo sin composición posible. -/
theorem cuotasCuadran_of_composicionValida (r : Reglas) (c : Composicion)
    (h : r.composicionValida c) : r.cuotasCuadran := by
  have hs := numero_suma c.vocales
  simp only [Reglas.composicionValida, Bool.and_eq_true, beq_iff_eq] at h
  simp only [Reglas.cuotasCuadran, beq_iff_eq]
  omega

/-- Forma contrapuesta: sin cuotas que cuadren no hay composición válida. -/
theorem sin_composicion (r : Reglas) (h : r.cuotasCuadran = false) (c : Composicion) :
    r.composicionValida c = false := by
  cases hc : r.composicionValida c
  · rfl
  · have := cuotasCuadran_of_composicionValida r c hc
    simp [h] at this

/-- Toda composición válida tiene exactamente los miembros que fija el
texto. -/
theorem miembros_of_composicionValida (r : Reglas) (c : Composicion)
    (h : r.composicionValida c) : c.miembros = r.miembrosConsejo := by
  simp only [Reglas.composicionValida, Bool.and_eq_true, beq_iff_eq] at h
  simp only [Composicion.miembros, Reglas.miembrosConsejo]
  obtain ⟨⟨⟨⟨⟨hp, hl⟩, _⟩, _⟩, _⟩, _⟩ := h
  rw [hp, hl]

/-- Un vocal válido propuesto por una Cámara fue votado, y si la mayoría
exigida es al menos la absoluta, la reunió en una Cámara no vacía. -/
theorem vocal_parlamentario_absoluta (r : Reglas) (v : Vocal)
    (ho : v.origen ≠ .judicial) (hm : r.mayoriaVocales.exigeAlMenos .absoluta)
    (h : r.vocalValido v) :
    ∃ vt, v.votacion = some vt ∧ (vt.miembros > 0 → Mayoria.absoluta.alcanzada vt) := by
  have he : r.elegidoPorCamara v = true := by
    unfold Reglas.vocalValido at h
    split at h
    · rename_i hj; exact absurd hj ho
    · simp only [Bool.and_eq_true] at h; exact h.2
  unfold Reglas.elegidoPorCamara at he
  split at he
  · rename_i vt hv
    exact ⟨vt, hv, fun hp => Mayoria.alcanzada_of_exigeAlMenos hp hm he⟩
  · cases he

/-- Un vocal válido propuesto por una Cámara supera los años de ejercicio
exigidos, con cualesquiera reglas. -/
theorem vocal_parlamentario_ejercicio (r : Reglas) (v : Vocal)
    (ho : v.origen ≠ .judicial) (h : r.vocalValido v) :
    v.aniosEjercicio > r.aniosEjercicioVocal := by
  unfold Reglas.vocalValido at h
  split at h
  · rename_i hj; exact absurd hj ho
  · simp only [Reglas.juristaIdoneo, Bool.and_eq_true, decide_eq_true_eq] at h
    exact h.1.2

/-- Quince años exactos de ejercicio no bastan; dieciséis sí. Y 210 de 350
Diputados alcanzan los tres quintos, 209 no. -/
example :
    vigente.vocalValido ⟨.congreso, false, true, true, 15, some ⟨350, 350, 210, 140⟩⟩ = false ∧
    vigente.vocalValido ⟨.congreso, false, true, true, 16, some ⟨350, 350, 210, 140⟩⟩ = true ∧
    vigente.vocalValido ⟨.congreso, false, true, true, 16, some ⟨350, 350, 209, 141⟩⟩ = false := by
  decide

/-- Una composición con doce Jueces, cuatro juristas del Congreso y cuatro
del Senado es válida; con trece Jueces y tres del Senado no lo es. -/
example :
    let j : Vocal := ⟨.judicial, true, false, false, 0, none⟩
    let c : Vocal := ⟨.congreso, false, true, true, 20, some ⟨350, 350, 210, 140⟩⟩
    let s : Vocal := ⟨.senado, false, true, true, 20, some ⟨266, 266, 160, 106⟩⟩
    vigente.composicionValida
      ⟨true, List.replicate 12 j ++ List.replicate 4 c ++ List.replicate 4 s⟩ = true ∧
    vigente.composicionValida
      ⟨true, List.replicate 13 j ++ List.replicate 4 c ++ List.replicate 3 s⟩ = false := by
  decide

/-- Todos los cargos del Título VI los nombra el Rey. -/
theorem nombra_el_rey : vigente.nombramientos.all (·.2.nombra == .rey) = true := by decide

/-- Art. 124.4: el Fiscal General no puede nombrarse sin oír al Consejo, ni a
propuesta de órgano distinto del Gobierno. -/
example :
    vigente.nombramientoValido
      ⟨.fiscalGeneral, .rey, some .gobierno, [.consejoGeneralPoderJudicial]⟩ = true ∧
    vigente.nombramientoValido ⟨.fiscalGeneral, .rey, some .gobierno, []⟩ = false ∧
    vigente.nombramientoValido
      ⟨.fiscalGeneral, .rey, some .congreso, [.consejoGeneralPoderJudicial]⟩ = false := by
  decide

/-- Art. 123.2: el Presidente del Tribunal Supremo se nombra a propuesta del
Consejo que él mismo preside. -/
theorem presidente_supremo_a_propuesta_del_consejo :
    vigente.nombramientoValido
      ⟨.presidenteTribunalSupremo, .rey, some vigente.organoDeGobierno, []⟩ = true ∧
    vigente.presidePresidenteSupremo = true := by decide

/-- Art. 117.2: con causa y garantías legales toda medida es válida, con
cualesquiera reglas. -/
theorem medidaValida_con_causa (r : Reglas) (m : Medida) :
    r.medidaValida ⟨m, true, true⟩ = true := by
  simp [Reglas.medidaValida]

/-- Art. 117.2: ninguna medida tasada es válida sin causa legal o sin
garantías legales. -/
theorem inamovilidad (m : MedidaAdoptada) (hm : m.medida ≠ .otra)
    (h : vigente.medidaValida m) : m.causaLegal = true ∧ m.garantiasLegales = true := by
  obtain ⟨med, c, g⟩ := m
  cases med <;> cases c <;> cases g <;> first
    | exact absurd rfl hm
    | exact ⟨rfl, rfl⟩
    | exact absurd h (by decide)

/-- Arts. 117.3 y 117.6: en el texto vigente solo juzga un Juzgado o Tribunal
determinado por la ley que no sea de excepción. -/
theorem puedeJuzgar_vigente (j : Juzgador) :
    vigente.puedeJuzgar j = (j.juzgadoOTribunal && j.determinadoPorLey && !j.deExcepcion) := by
  obtain ⟨a, b, c⟩ := j
  cases a <;> cases b <;> cases c <;> rfl

/-- Art. 117.6: un Tribunal de excepción no puede juzgar aunque lo cree una
ley. -/
theorem sin_tribunales_de_excepcion (a b : Bool) :
    vigente.puedeJuzgar ⟨a, b, true⟩ = false := by
  cases a <;> cases b <;> rfl

/-- Art. 117.5: fuera del ámbito castrense, la jurisdicción militar solo cabe
en estado de sitio; no en normalidad, alarma ni excepción. -/
theorem jurisdiccionMilitar_vigente (e : Option EstadoExcepcional) :
    vigente.jurisdiccionMilitar ⟨false, e⟩ = (e == some .sitio) := by
  cases e with
  | none => rfl
  | some e => cases e <;> rfl

/-- Art. 117.4: una función sin atribución legal expresa y en garantía de un
derecho no está permitida, con cualesquiera reglas. -/
theorem funcionPermitida_exige_garantia (r : Reglas) (e g : Bool)
    (h : r.funcionPermitida (.atribuidaPorLey e g)) : e = true ∧ g = true := by
  simp only [Reglas.funcionPermitida, Bool.and_eq_true] at h
  exact ⟨h.1.2, h.2⟩

/-- Art. 119: quien acredita insuficiencia de recursos litiga gratis aunque
la ley no lo disponga. -/
theorem gratuita_por_insuficiencia (ley : Bool) : vigente.gratuita ley true = true := by
  cases ley <;> rfl

/-- Art. 120.3: una sentencia sin motivar nunca es válida, se pronuncie como
se pronuncie. -/
theorem sentencia_sin_motivar (p : Bool) : vigente.sentenciaValida ⟨false, p⟩ = false := by
  cases p <;> rfl

/-- Art. 127.1: fuera del servicio activo no hay actividad prohibida, con
cualesquiera reglas. -/
theorem compatible_fuera_de_activo (r : Reglas) (c : Carrera) (a : Actividad) :
    r.compatible c false a = true := by
  simp [Reglas.compatible]

/-- Art. 127.1: en activo, Jueces, Magistrados y Fiscales no pueden ocupar
otro cargo público ni pertenecer a partidos o sindicatos, y sí a una
asociación profesional. -/
theorem compatible_vigente (c : Carrera) (a : Actividad) :
    vigente.compatible c true a = (a == .asociacionProfesional) := by
  cases c <;> cases a <;> rfl

/-- Art. 122: las materias del art. 122 son las únicas reservadas a ley
orgánica en el Título VI. -/
theorem reservas_organicas (m : Materia) :
    vigente.reserva m = some .leyOrganica ↔
      m = .organizacionJudicial ∨ m = .estatutoJudicial ∨ m = .estatutoConsejo ∨
      m = .vocalesJudiciales := by
  cases m <;> decide

/-- Art. 122.1: la ley orgánica puede regular las causas de remoción del
art. 117.2 y las demás materias que el Título remite a "la ley"; la ley
ordinaria no puede regular las del art. 122, y un reglamento ninguna. -/
example :
    vigente.puedeRegular .leyOrganica .causasDeRemocion = true ∧
    vigente.puedeRegular .leyOrdinaria .causasDeRemocion = true ∧
    vigente.puedeRegular .leyOrdinaria .estatutoJudicial = false ∧
    vigente.puedeRegular .reglamento .causasDeRemocion = false := by decide

/-- La ley orgánica puede regular toda materia reservada del Título VI. -/
theorem ley_organica_regula_todo (m : Materia) :
    vigente.puedeRegular .leyOrganica m = true := by
  cases m <;> decide

/-- La ley ordinaria puede regular exactamente las materias que el texto no
reserva a ley orgánica. -/
theorem ley_ordinaria_regula (m : Materia) :
    vigente.puedeRegular .leyOrdinaria m = (vigente.reserva m != some .leyOrganica) := by
  cases m <;> decide

/-- La reserva de ley orgánica es estricta con cualesquiera reglas: solo la
ley orgánica regula la materia. -/
theorem reserva_organica_estricta (r : Reglas) (n : Norma) (m : Materia)
    (h : r.reserva m = some .leyOrganica) :
    r.puedeRegular n m = (n == .leyOrganica) := by
  simp [Reglas.puedeRegular, h]

/-! ## Invariantes -/

/-- Propiedades del Título VI que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "cuotas_consejo_cuadran"
    descripcion := "Las cuotas judicial, del Congreso y del Senado suman los vocales."
    articulos := [art 122 3]
    vale := fun r => r.cuotasCuadran },
  { nombre := "consejo_presidido"
    descripcion := "El Consejo tiene un miembro más que vocales: su Presidente."
    articulos := [art 122 3]
    vale := fun r => r.miembrosConsejo == r.vocales + 1 },
  { nombre := "vocales_parlamentarios_con_mayoria_reforzada"
    descripcion := "La mayoría para elegir vocales exige al menos la absoluta."
    articulos := [art 122 3]
    vale := fun r => r.mayoriaVocales.exigeAlMenos .absoluta },
  { nombre := "mandato_vocales_en_anios"
    descripcion := "El mandato de los vocales es un número positivo de años."
    articulos := [art 122 3]
    vale := fun r => r.mandatoVocales.unidad == .anios && r.mandatoVocales.cantidad > 0 },
  { nombre := "nombramientos_completos_y_regios"
    descripcion := "Todo cargo del Título VI tiene regla de nombramiento y lo nombra el Rey."
    articulos := [art 122 3, art 123 2, art 124 4]
    vale := fun r =>
      [Cargo.vocal .judicial, .vocal .congreso, .vocal .senado, .presidenteTribunalSupremo,
        .fiscalGeneral].all fun c =>
        match r.nombramientos.lookup c with
        | some g => g.nombra == .rey
        | none => false },
  { nombre := "vocales_propuestos_por_su_camara"
    descripcion := "Los vocales de cada Cámara se nombran a propuesta de esa Cámara."
    articulos := [art 122 3]
    vale := fun r =>
      (r.nombramientos.lookup (.vocal .congreso)).map (·.propone) == some (some .congreso) &&
      (r.nombramientos.lookup (.vocal .senado)).map (·.propone) == some (some .senado) },
  { nombre := "consejo_gobierna_y_propone_presidente"
    descripcion := "El órgano de gobierno del poder judicial propone al Presidente del Tribunal Supremo."
    articulos := [art 122 2, art 123 2]
    vale := fun r =>
      (r.nombramientos.lookup .presidenteTribunalSupremo).map (·.propone)
        == some (some r.organoDeGobierno) },
  { nombre := "inamovilidad"
    descripcion := "Separar, suspender, trasladar o jubilar sin causa o sin garantías legales es inválido."
    articulos := [art 117 1, art 117 2]
    vale := fun r => r.tieneNota .inamovible &&
      [Medida.separacion, .suspension, .traslado, .jubilacion].all fun m =>
        !r.medidaValida ⟨m, false, true⟩ && !r.medidaValida ⟨m, true, false⟩ },
  { nombre := "exclusividad_sin_excepcion"
    descripcion := "No juzga quien no es Juzgado o Tribunal legal, ni un Tribunal de excepción."
    articulos := [art 117 3, art 117 6]
    vale := fun r => !r.puedeJuzgar ⟨false, true, false⟩ && !r.puedeJuzgar ⟨true, false, false⟩ &&
      !r.puedeJuzgar ⟨true, true, true⟩ && r.puedeJuzgar ⟨true, true, false⟩ },
  { nombre := "jurisdiccion_militar_limitada"
    descripcion := "Fuera del ámbito castrense no hay jurisdicción militar en normalidad, alarma ni excepción."
    articulos := [art 117 5, art 116]
    vale := fun r => r.unidadJurisdiccional &&
      !r.jurisdiccionMilitar ⟨false, none⟩ && !r.jurisdiccionMilitar ⟨false, some .alarma⟩ &&
      !r.jurisdiccionMilitar ⟨false, some .excepcion⟩ },
  { nombre := "sentencias_motivadas"
    descripcion := "Una sentencia sin motivar o no pronunciada en audiencia pública es inválida."
    articulos := [art 120 3]
    vale := fun r => !r.sentenciaValida ⟨false, true⟩ && !r.sentenciaValida ⟨true, false⟩ },
  { nombre := "gratuidad_minima"
    descripcion := "Quien acredita insuficiencia de recursos litiga gratis aunque la ley calle."
    articulos := [art 119]
    vale := fun r => r.gratuita false true },
  { nombre := "error_judicial_indemnizable"
    descripcion := "El error judicial y el funcionamiento anormal dan derecho a indemnización."
    articulos := [art 121]
    vale := fun r => r.indemnizable .errorJudicial && r.indemnizable .funcionamientoAnormal },
  { nombre := "fiscal_legal_e_imparcial"
    descripcion := "Legalidad e imparcialidad rigen al Ministerio Fiscal en todo caso y son principios suyos."
    articulos := [art 124 2]
    vale := fun r => r.principioEnTodoCaso .legalidad && r.principioEnTodoCaso .imparcialidad &&
      r.principiosFiscalEnTodoCaso.all r.principiosFiscal.contains },
  { nombre := "incompatibilidades_en_activo"
    descripcion := "En activo no caben otro cargo público, partido ni sindicato; sí la asociación profesional."
    articulos := [art 127 1]
    vale := fun r => [Carrera.judicial, .fiscal].all fun c =>
      !r.compatible c true .otroCargoPublico && !r.compatible c true .partidoPolitico &&
      !r.compatible c true .sindicato && r.compatible c true .asociacionProfesional },
  { nombre := "reservas_completas"
    descripcion := "Toda materia remitida a la ley tiene reserva, y las del art. 122 son de ley orgánica."
    articulos := [art 122 1, art 122 2, art 122 3]
    vale := fun r => Materia.todas.all (fun m => (r.reserva m).isSome) &&
      [Materia.organizacionJudicial, .estatutoJudicial, .estatutoConsejo,
        .vocalesJudiciales].all fun m =>
          r.puedeRegular .leyOrganica m && !r.puedeRegular .leyOrdinaria m }
]

/-- El texto vigente cumple todos los invariantes del Título VI. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-- Rebajar a ley ordinaria el estatuto de Jueces y Magistrados rompe el
invariante de las reservas. -/
example :
    ((invariantes.filter (!·.vale { vigente with
        reservas := (Materia.estatutoJudicial, Norma.leyOrdinaria) :: vigente.reservas })).map
      (·.nombre)) = ["reservas_completas"] := by decide

/-- Un Consejo de veinte vocales con trece judiciales rompe el invariante de
las cuotas. -/
example : (invariantes.all (·.vale { vigente with cuotaJudicial := 13 })) = false := by
  decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 117 1, .declarativo
    "Origen popular de la justicia y notas de Jueces y Magistrados: principios sin regla evaluable; se registran las notas y en nombre de quién se administra."
    [``Reglas.enNombreDe, ``Reglas.tieneNota]⟩,
  ⟨art 117 2, .formalizado [``Reglas.medidaValida, ``inamovilidad]⟩,
  ⟨art 117 3, .formalizado [``Reglas.puedeJuzgar, ``Reglas.reserva]⟩,
  ⟨art 117 4, .formalizado [``Reglas.funcionPermitida]⟩,
  ⟨art 117 5, .formalizado [``Reglas.unidadJurisdiccional, ``Reglas.jurisdiccionMilitar]⟩,
  ⟨art 117 6, .formalizado [``Reglas.tribunalAdmisible, ``Reglas.puedeJuzgar]⟩,
  ⟨art 118, .formalizado [``Reglas.obligadoCumplir, ``Reglas.obligadoColaborar]⟩,
  ⟨art 119, .formalizado [``Reglas.gratuita]⟩,
  ⟨art 120 1, .formalizado [``Reglas.actuacionValida]⟩,
  ⟨art 120 2, .declarativo
    "\"Predominantemente oral\" es un mandato de grado sin umbral evaluable; se registra el orden en que rige \"sobre todo\"."
    [``Reglas.oralidadReforzadaEn]⟩,
  ⟨art 120 3, .formalizado [``Reglas.sentenciaValida]⟩,
  ⟨art 121, .formalizado [``Reglas.indemnizable, ``Reglas.reserva]⟩,
  ⟨art 122 1, .declarativo
    "Mandato al legislador orgánico; se registran la reserva de ley orgánica y el Cuerpo único."
    [``Reglas.reserva, ``Reglas.puedeRegular, ``Reglas.cuerpoUnico]⟩,
  ⟨art 122 2, .formalizado [``Reglas.gobierna, ``Reglas.funcionesConsejo, ``Reglas.reserva]⟩,
  ⟨art 122 3, .formalizado [``Reglas.composicionValida, ``Reglas.vocalValido,
    ``Reglas.miembrosConsejo, ``Reglas.mandatoCumplido, ``Reglas.nombramientoValido]⟩,
  ⟨art 123 1, .formalizado [``Reglas.esSuperior]⟩,
  ⟨art 123 2, .formalizado [``Reglas.nombramientoValido]⟩,
  ⟨art 124 1, .declarativo
    "Misión del Ministerio Fiscal: fines de textura abierta (legalidad, derechos, interés público) sin regla evaluable."⟩,
  ⟨art 124 2, .declarativo
    "Principios de actuación sin regla evaluable; se registran y se distingue los que rigen en todo caso."
    [``Reglas.principiosFiscal, ``Reglas.principioEnTodoCaso]⟩,
  ⟨art 124 3, .formalizado [``Reglas.reserva]⟩,
  ⟨art 124 4, .formalizado [``Reglas.nombramientoValido]⟩,
  ⟨art 125, .formalizado [``Reglas.participacion, ``Reglas.juradoAdmisible]⟩,
  ⟨art 126, .formalizado [``Reglas.dependenciaPolicial]⟩,
  ⟨art 127 1, .formalizado [``Reglas.compatible, ``Reglas.reserva]⟩,
  ⟨art 127 2, .declarativo
    "Mandato al legislador de asegurar la total independencia; se registra la reserva de ley."
    [``Reglas.reserva]⟩
]

#guard coberturaCompleta (articulos 117 127) cobertura

end CE78.TituloVI
