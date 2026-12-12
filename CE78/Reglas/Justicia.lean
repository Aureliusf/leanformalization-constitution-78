import CE78.Constitucion
import CE78.Texto

/-!
# Título VI. Del Poder Judicial (arts. 117–127)

Los parámetros del Consejo General del Poder Judicial proceden de
`Constitucion.justicia`. Las condiciones que dependen de la ley se reciben
como datos del caso.
-/

namespace CE78.Reglas.Justicia

open CE78 CE78.Texto

/-! ## Potestad jurisdiccional y garantías procesales -/

/-- Art. 117.1. Estatuto de los jueces y magistrados que administran justicia
en nombre del Rey. -/
inductive GarantiaJudicial where
  | independencia | inamovilidad | responsabilidad | sometimientoSoloALaLey
  deriving Repr, DecidableEq

/-- Art. 117.2. Requisitos necesarios para separar, suspender, trasladar o
jubilar a un juez o magistrado. -/
def respetaInamovilidad (causaLegal garantiasLegales : Bool) : Bool :=
  causaLegal && garantiasLegales

/-- Arts. 117.3 y 117.4. Funciones de los Juzgados y Tribunales. -/
inductive FuncionJudicial where
  | juzgar | hacerEjecutarLoJuzgado
  | otra (atribuidaExpresamentePorLey garantizaDerecho : Bool)
  deriving Repr, DecidableEq

/-- Arts. 117.3, 117.4 y 117.6. Solo los órganos judiciales determinados
por ley pueden juzgar y ejecutar lo juzgado conforme a las normas de
competencia y procedimiento. Se excluyen los tribunales de excepción. -/
def funcionAdmisible (organoJudicialLegal deExcepcion cumpleNormas : Bool)
    (funcion : FuncionJudicial) : Bool :=
  organoJudicialLegal && !deExcepcion && cumpleNormas &&
    match funcion with
    | .juzgar | .hacerEjecutarLoJuzgado => true
    | .otra expresa garantia => expresa && garantia

/-- Art. 117.5. Ámbitos en que cabe regular la jurisdicción militar.

INTERPRETACIÓN: el ámbito estrictamente castrense y el estado de sitio
son dos supuestos distintos. No se exige que concurran ambos. -/
def ambitoMilitar (estrictamenteCastrense estadoDeSitio : Bool) : Bool :=
  estrictamenteCastrense || estadoDeSitio

/-- Art. 118. Deberes ante jueces y tribunales. -/
inductive DeberProcesal where
  | cumplirResolucionFirme | colaborarEnProceso | colaborarEnEjecucion
  deriving Repr, DecidableEq

/-- Art. 118. La firmeza activa el deber de cumplimiento y el requerimiento
judicial activa el de colaboración en cada fase.

INTERPRETACIÓN: «firmes» califica tanto a las sentencias como a las
demás resoluciones. No se deduce aquí un deber de ejecución provisional. -/
def deberExigible (firme requeridaEnProceso requeridaEnEjecucion : Bool) :
    DeberProcesal → Bool
  | .cumplirResolucionFirme => firme
  | .colaborarEnProceso => requeridaEnProceso
  | .colaborarEnEjecucion => requeridaEnEjecucion

/-- Art. 119. La insuficiencia acreditada de recursos basta por sí sola. -/
def justiciaGratuita (previstaPorLey insuficienciaAcreditada : Bool) : Bool :=
  previstaPorLey || insuficienciaAcreditada

/-- Art. 120.1. Publicidad exigible salvo excepción legal de procedimiento. -/
def publicidadObligatoria (excepcionProcesal : Bool) : Bool := !excepcionProcesal

/-- Art. 120.3. La motivación y el pronunciamiento en audiencia pública
se exigen en toda sentencia. -/
def sentenciaConforme (motivada audienciaPublica : Bool) : Bool :=
  motivada && audienciaPublica

/-- Art. 121. Causas de indemnización estatal por daños ya acreditados. -/
def indemnizacionEstatal (danoPorErrorJudicial danoPorFuncionamientoAnormal : Bool) : Bool :=
  danoPorErrorJudicial || danoPorFuncionamientoAnormal

/-! ## Gobierno del Poder Judicial y Tribunal Supremo -/

/-- Art. 122.2. Materias destacadas del gobierno del Poder Judicial por el
CGPJ cuyo desarrollo corresponde a la ley orgánica. -/
inductive MateriaCGPJ where
  | nombramientos | ascensos | inspeccion | regimenDisciplinario
  deriving Repr, DecidableEq

/-- Art. 122.3. Suma de las tres procedencias de los vocales nombrados
por el Rey. El Presidente del Tribunal Supremo preside el Consejo y se
cuenta aparte. -/
def totalVocales (c : Constitucion) : Nat :=
  c.justicia.cgpjJudiciales + c.justicia.cgpjCongreso + c.justicia.cgpjSenado

/-- Art. 122.3. Composición del Consejo y mandato de los vocales, sin
atribuir ese mismo plazo a la presidencia del Tribunal Supremo. -/
def composicionValida (c : Constitucion) (presidePresidenteSupremo nombradosPorRey : Bool)
    (judiciales congreso senado anios : Nat) : Bool :=
  let j := c.justicia
  presidePresidenteSupremo && nombradosPorRey && anios == j.cgpjAnios &&
    judiciales == j.cgpjJudiciales && congreso == j.cgpjCongreso &&
    senado == j.cgpjSenado && totalVocales c == j.cgpjVocales

/-- Art. 122.3. Comprobación del reparto de vocales. -/
theorem sumaVocales : totalVocales vigente = vigente.justicia.cgpjVocales := by decide

/-- Art. 122.3. Cupos, total y mandato de los vocales en el texto vigente. -/
theorem composicionVigente :
    composicionValida vigente true true 12 4 4 5 = true ∧
    vigente.justicia.cgpjVocales = 20 ∧ vigente.justicia.cgpjMayoria = .tresQuintos := by
  decide

/-- Art. 122.3. Mayoría sobre los miembros de la Cámara proponente.
La elección del turno judicial queda remitida a la ley orgánica. -/
abbrev mayoriaVocales (c : Constitucion) (v : Votacion) : Prop :=
  c.justicia.cgpjMayoria.cumple v

/-- Art. 122.3. Los tres quintos exigidos en cada Cámara no vacía
implican mayoría absoluta. -/
theorem mayoriaAbsolutaDePropuesta {v : Votacion} (hm : 0 < v.miembros)
    (h : mayoriaVocales vigente v) : v.mayoriaAbsoluta :=
  Votacion.mayoriaAbsoluta_de_tresQuintos hm h

/-- Art. 122.3. Candidatos para los dos turnos de acceso al CGPJ. -/
inductive Candidatura where
  | judicial (juezOMagistrado : Bool)
  | parlamentaria (camara : Camara) (abogadoUOtroJurista competenciaReconocida : Bool)
      (aniosCompletos : Nat) (fraccionAdicional : Bool)
  deriving Repr, DecidableEq

/-- Art. 122.3. Requisitos personales expresos para cada turno.

INTERPRETACIÓN: «todos ellos» se refiere a los abogados y demás juristas
propuestos por las Cámaras. No se extiende al turno judicial, abierto a
todas las categorías en los términos de la ley orgánica.

INTERPRETACIÓN: el límite se refiere al ejercicio profesional, no a la edad.
Se exige superarlo estrictamente. Una fracción de año adicional basta sin
necesidad de completar otro año. -/
def elegible (c : Constitucion) : Candidatura → Bool
  | .judicial juezOMagistrado => juezOMagistrado
  | .parlamentaria _ jurista competente anios fraccion =>
    jurista && competente && (anios > c.justicia.antiguedadMinima ||
      (anios == c.justicia.antiguedadMinima && fraccion))

/-- Art. 122.3. El aniversario exacto aún no supera el umbral. -/
theorem limiteEjercicio :
    elegible vigente (.parlamentaria .congreso true true 15 false) = false ∧
    elegible vigente (.parlamentaria .congreso true true 15 true) = true := by decide

/-- Art. 123.1. Superioridad del Tribunal Supremo en toda España en todos
los órdenes, con la salvedad de las garantías constitucionales.

INTERPRETACIÓN: la excepción delimita la superioridad que atribuye este
artículo. No designa por sí misma otro órgano superior. -/
def superioridadSupremo (materiaDeGarantiasConstitucionales : Bool) : Bool :=
  !materiaDeGarantiasConstitucionales

/-- Arts. 122.3 y 123.2. El Presidente del Tribunal Supremo, que preside
también el CGPJ, es nombrado por el Rey a propuesta del Consejo. -/
def nombramientoPresidenteSupremo (porRey propuestaCGPJ : Bool) : Bool :=
  porRey && propuestaCGPJ

/-! ## Ministerio Fiscal, participación y policía judicial -/

/-- Art. 124.1. Fines de la actuación del Ministerio Fiscal, de oficio o
a petición de los interesados. -/
inductive MisionFiscal where
  | defenderLegalidad | defenderDerechosCiudadanos | defenderInteresPublicoTutelado
  | velarPorIndependenciaTribunales | procurarSatisfaccionInteresSocial
  deriving Repr, DecidableEq

/-- Art. 124.2. Principios que rigen la actuación por órganos propios. -/
inductive PrincipioFiscal where
  | unidadDeActuacion | dependenciaJerarquica | legalidad | imparcialidad
  deriving Repr, DecidableEq

/-- Art. 124.2. La unidad y la dependencia jerárquica no dispensan de la
legalidad ni de la imparcialidad. -/
def actuacionFiscalConforme (organosPropios : Bool) (respeta : PrincipioFiscal → Bool) : Bool :=
  organosPropios && respeta .unidadDeActuacion && respeta .dependenciaJerarquica &&
    respeta .legalidad && respeta .imparcialidad

/-- Art. 124.4. Nombramiento del Fiscal General del Estado.

INTERPRETACIÓN: oír al CGPJ exige consulta, sin exigir dictamen favorable
ni atribuirle la propuesta que corresponde al Gobierno. -/
def nombramientoFiscalGeneral (porRey propuestaGobierno oidoCGPJ : Bool) : Bool :=
  porRey && propuestaGobierno && oidoCGPJ

/-- Art. 125. Vías de participación ciudadana en la Administración de
Justicia. La ley delimita los procesos penales en que interviene el jurado. -/
inductive ParticipacionCiudadana where
  | accionPopular | juradoPenal | tribunalesConsuetudinariosYTradicionales
  deriving Repr, DecidableEq

/-- Art. 126. Autoridades de las que depende la policía judicial en la
averiguación del delito y el descubrimiento y aseguramiento del delincuente. -/
inductive AutoridadPoliciaJudicial where
  | jueces | tribunales | ministerioFiscal
  deriving Repr, DecidableEq

/-- Art. 127.1. Prohibiciones comunes a jueces, magistrados y fiscales.

INTERPRETACIÓN: se comprueban solo las prohibiciones expresas en activo.
La asociación profesional no se equipara a la afiliación sindical. Las
demás incompatibilidades dependen de la ley del art. 127.2. -/
def incompatibleEnActivo (enActivo otroCargoPublico afiliadoPartido afiliadoSindicato : Bool) :
    Bool :=
  enActivo && (otroCargoPublico || afiliadoPartido || afiliadoSindicato)

/-! ## Cobertura -/

/-- Arts. 117–127. Estado de cada apartado del título VI. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloVI.a117_1.formalizado "CE78.Reglas.Justicia.GarantiaJudicial"
  , TituloVI.a117_2.formalizado "CE78.Reglas.Justicia.respetaInamovilidad"
  , TituloVI.a117_3.formalizado "CE78.Reglas.Justicia.funcionAdmisible"
  , TituloVI.a117_4.formalizado "CE78.Reglas.Justicia.funcionAdmisible"
  , TituloVI.a117_5.formalizado "CE78.Reglas.Justicia.ambitoMilitar"
  , TituloVI.a117_6.formalizado "CE78.Reglas.Justicia.funcionAdmisible"
  , TituloVI.a118.formalizado "CE78.Reglas.Justicia.deberExigible"
  , TituloVI.a119.formalizado "CE78.Reglas.Justicia.justiciaGratuita"
  , TituloVI.a120_1.formalizado "CE78.Reglas.Justicia.publicidadObligatoria"
  , TituloVI.a120_2.declarativo "El predominio de la oralidad carece de un umbral cuantitativo."
  , TituloVI.a120_3.formalizado "CE78.Reglas.Justicia.sentenciaConforme"
  , TituloVI.a121.formalizado "CE78.Reglas.Justicia.indemnizacionEstatal"
  , TituloVI.a122_1.declarativo "La ley orgánica concreta la organización y el estatuto del cuerpo judicial único."
  , TituloVI.a122_2.formalizado "CE78.Reglas.Justicia.MateriaCGPJ"
  , TituloVI.a122_3.formalizado "CE78.Reglas.Justicia.composicionValida"
  , TituloVI.a123_1.formalizado "CE78.Reglas.Justicia.superioridadSupremo"
  , TituloVI.a123_2.formalizado "CE78.Reglas.Justicia.nombramientoPresidenteSupremo"
  , TituloVI.a124_1.formalizado "CE78.Reglas.Justicia.MisionFiscal"
  , TituloVI.a124_2.formalizado "CE78.Reglas.Justicia.actuacionFiscalConforme"
  , TituloVI.a124_3.declarativo "El estatuto orgánico del Ministerio Fiscal se remite a la ley."
  , TituloVI.a124_4.formalizado "CE78.Reglas.Justicia.nombramientoFiscalGeneral"
  , TituloVI.a125.formalizado "CE78.Reglas.Justicia.ParticipacionCiudadana"
  , TituloVI.a126.formalizado "CE78.Reglas.Justicia.AutoridadPoliciaJudicial"
  , TituloVI.a127_1.formalizado "CE78.Reglas.Justicia.incompatibleEnActivo"
  , TituloVI.a127_2.declarativo "La ley debe concretar las incompatibilidades que aseguren la independencia judicial." ]

end CE78.Reglas.Justicia
