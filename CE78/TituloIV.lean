import CE78.Cobertura

/-!
# Título IV. Del Gobierno y de la Administración (arts. 97–107)

Composición e incompatibilidades del Gobierno, investidura de su Presidente
como máquina de estados con reloj (art. 99), cese y Gobierno en funciones
(art. 101), responsabilidad criminal (art. 102) y las reglas de la
Administración: principios, reservas de ley, acceso a archivos, control
judicial, responsabilidad patrimonial y Consejo de Estado.

El número de miembros del Congreso llega siempre dentro de una `Votacion` o
como parámetro: este módulo no fija el tamaño de la Cámara (art. 68.1).
-/

namespace CE78.TituloIV

/-! ## Tipos -/

/-- Art. 97: funciones que el texto atribuye al Gobierno. -/
inductive FuncionGobierno where
  | direccionPoliticaInterior
  | direccionPoliticaExterior
  | direccionAdministracionCivil
  | direccionAdministracionMilitar
  | direccionDefensaEstado
  | funcionEjecutiva
  | potestadReglamentaria
  deriving DecidableEq, Repr

/-- Art. 98.1: clases de miembros del Gobierno. -/
inductive ClaseMiembro where
  | presidente
  | vicepresidente
  | ministro
  /-- "Los demás miembros que establezca la ley". -/
  | otroLegal
  deriving DecidableEq, Repr

/-- Art. 98.3: actividades de un miembro del Gobierno, clasificadas como las
clasifica el texto. -/
inductive Actividad where
  /-- "Las propias del mandato parlamentario". -/
  | mandatoParlamentario
  /-- Cualquier otra función representativa. -/
  | otraFuncionRepresentativa
  /-- Función pública que deriva de su cargo. -/
  | funcionPublicaDelCargo
  /-- Función pública que no deriva de su cargo. -/
  | funcionPublicaAjena
  | actividadProfesional
  | actividadMercantil
  deriving DecidableEq, Repr

/-- Autoridad que refrenda el acto del Rey del art. 99.5. `Organo` de la base
no tiene al Presidente del Congreso, así que se declara aquí. -/
inductive Refrendante where
  | presidenteGobierno
  | ministroCompetente
  | presidenteCongreso
  deriving DecidableEq, Repr

/-- Art. 99.1: supuestos que abren el procedimiento de investidura.

INTERPRETACIÓN: "los demás supuestos constitucionales en que así proceda" son
la pérdida de una cuestión de confianza (art. 114.1, que remite al art. 99) y
la dimisión o el fallecimiento del Presidente (art. 101.1, que hacen cesar al
Gobierno sin designar sucesor). Se rechaza incluir la moción de censura del
art. 114.2: su candidato "se entenderá investido" sin pasar por este
procedimiento. -/
inductive SupuestoApertura where
  /-- "Después de cada renovación del Congreso de los Diputados". -/
  | renovacionCongreso
  /-- Art. 114.1: el Congreso niega su confianza al Gobierno. -/
  | perdidaConfianza
  | dimisionPresidente
  | fallecimientoPresidente
  deriving DecidableEq, Repr

/-- Art. 101.1: causas de cese del Gobierno. -/
inductive CausaCese where
  | eleccionesGenerales
  | perdidaConfianza
  | dimisionPresidente
  | fallecimientoPresidente
  deriving DecidableEq, Repr

/-- Art. 102: foro ante el que se exige la responsabilidad criminal. -/
inductive Foro where
  /-- "La Sala de lo Penal del Tribunal Supremo". -/
  | salaPenalTribunalSupremo
  | otro
  deriving DecidableEq, Repr

/-- Art. 102.2: delitos, según los distingue el texto. -/
inductive Delito where
  | traicion
  | contraSeguridadEstado
  | otro
  deriving DecidableEq, Repr

/-- Art. 102: los dos supuestos del artículo, el común del apartado 1 y el
cualificado del apartado 2. -/
inductive Supuesto102 where
  | comun
  | cualificado
  deriving DecidableEq, Repr

/-- Art. 103.1: principios de actuación de la Administración Pública. -/
inductive Principio where
  | eficacia
  | jerarquia
  | descentralizacion
  | desconcentracion
  | coordinacion
  deriving DecidableEq, Repr

/-- Art. 103.3: principios del acceso a la función pública. -/
inductive PrincipioAcceso where
  | merito
  | capacidad
  deriving DecidableEq, Repr

/-- Art. 104.1: misión de las Fuerzas y Cuerpos de seguridad. -/
inductive MisionSeguridad where
  | protegerLibreEjercicioDerechos
  | garantizarSeguridadCiudadana
  deriving DecidableEq, Repr

/-- Art. 105.a): vías de la audiencia de los ciudadanos. -/
inductive ViaAudiencia where
  | directa
  /-- "A través de las organizaciones y asociaciones reconocidas por la ley". -/
  | organizacionReconocida
  deriving DecidableEq, Repr

/-- Art. 105.b): materias que cierran el acceso a archivos y registros. -/
inductive LimiteAcceso where
  | seguridadYDefensaEstado
  | averiguacionDelitos
  | intimidadPersonas
  deriving DecidableEq, Repr

/-- Art. 106.1: lo que los Tribunales controlan. -/
inductive ObjetoControl where
  | potestadReglamentaria
  | legalidadActuacionAdministrativa
  | sometimientoAFines
  deriving DecidableEq, Repr

/-- Una reserva de ley: el apartado que la contiene, la clase de norma que
exige y la materia reservada. -/
structure Reserva where
  ref : Ref
  norma : Norma
  materia : String
  deriving Repr

/-- Art. 99.5: lo que ocurre al vencer el plazo sin investidura. -/
structure Disolucion where
  /-- Quién disuelve y convoca. -/
  organo : Organo
  /-- Cámaras que se disuelven. -/
  camaras : List Organo
  /-- Se convocan nuevas elecciones. -/
  convocaElecciones : Bool
  /-- Quién refrenda. -/
  refrendo : Refrendante
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Título IV como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Art. 97: funciones del Gobierno. -/
  funcionesGobierno : List FuncionGobierno
  /-- Art. 97: normas a las que se sujetan la función ejecutiva y la potestad
  reglamentaria ("de acuerdo con la Constitución y las leyes"). -/
  sujecionReglamento : List Norma
  /-- Art. 98.1: clases que el Gobierno tiene siempre (Presidente, Ministros). -/
  clasesNecesarias : List ClaseMiembro
  /-- Art. 98.1: clases que existen "en su caso" (Vicepresidentes). -/
  clasesEventuales : List ClaseMiembro
  /-- Art. 98.1: clases que solo existen si la ley las establece. -/
  clasesPorLey : List ClaseMiembro
  /-- Art. 98.1: clases con un único titular ("del Presidente", en singular). -/
  clasesUnipersonales : List ClaseMiembro
  /-- Art. 98.2: quién dirige la acción del Gobierno y coordina a los demás. -/
  dirigeAccion : ClaseMiembro
  /-- Art. 98.2: los demás miembros conservan competencia y responsabilidad
  directa en su gestión. -/
  responsabilidadDirectaMiembros : Bool
  /-- Art. 98.3: actividades que un miembro del Gobierno no puede ejercer. -/
  incompatibles : List Actividad
  /-- Art. 99.1: supuestos que abren la investidura ("después de cada
  renovación del Congreso de los Diputados, y en los demás supuestos
  constitucionales en que así proceda"). -/
  supuestosApertura : List SupuestoApertura
  /-- Art. 99.1: quién propone candidato. -/
  proponeCandidato : Organo
  /-- Art. 99.1: la propuesta exige consulta previa con los representantes
  designados por los Grupos políticos con representación parlamentaria. -/
  consultaPrevia : Bool
  /-- Art. 99.1: la propuesta se hace a través del Presidente del Congreso. -/
  viaPresidenteCongreso : Bool
  /-- Art. 99.2: el candidato expone su programa y solicita la confianza antes
  de votarse. -/
  exposicionPrograma : Bool
  /-- Art. 99.3: Cámara que otorga la confianza. -/
  camaraInvestidura : Organo
  /-- Art. 99.3: mayoría de la primera votación. -/
  mayoriaPrimera : Mayoria
  /-- Art. 99.3: mayoría de la segunda votación. -/
  mayoriaSegunda : Mayoria
  /-- Art. 99.3: tiempo entre la primera votación y la segunda. -/
  esperaSegunda : Plazo
  /-- Art. 99.3: quién nombra Presidente al candidato investido. -/
  nombraPresidente : Organo
  /-- Art. 99.4: fracasadas las dos votaciones se tramitan nuevas propuestas. -/
  sucesivasPropuestas : Bool
  /-- Art. 99.5: plazo desde la primera votación de investidura. -/
  plazoDisolucion : Plazo
  /-- Art. 99.5: consecuencia de vencer el plazo. -/
  disolucion : Disolucion
  /-- Art. 100: quién nombra y separa a los demás miembros del Gobierno. -/
  nombraMiembros : Organo
  /-- Art. 100: a propuesta de quién. -/
  proponeMiembros : Organo
  /-- Art. 101.1: causas de cese del Gobierno. -/
  causasCese : List CausaCese
  /-- Art. 101.2: el Gobierno cesante continúa en funciones hasta la toma de
  posesión del nuevo. -/
  cesanteContinuaEnFunciones : Bool
  /-- Art. 102.1: foro de la responsabilidad criminal del Gobierno. -/
  foroPenal : Foro
  /-- Art. 102.2: delitos cuya acusación exige iniciativa y aprobación del
  Congreso. -/
  delitosCualificados : List Delito
  /-- Art. 102.2: el supuesto exige que el delito sea "en el ejercicio de sus
  funciones". -/
  cualificadoSoloEnFunciones : Bool
  /-- Art. 102.2: fracción (numerador, denominador) de los miembros del
  Congreso que debe tomar la iniciativa. -/
  fraccionIniciativaAcusacion : Nat × Nat
  /-- Art. 102.2: mayoría del Congreso que debe aprobar la acusación. -/
  mayoriaAcusacion : Mayoria
  /-- Art. 102.3: supuestos del art. 102 a los que no se aplica la
  prerrogativa real de gracia. -/
  supuestosSinGracia : List Supuesto102
  /-- Art. 103.1: la Administración sirve con objetividad los intereses
  generales. -/
  objetividad : Bool
  /-- Art. 103.1: principios de actuación. -/
  principiosAdministracion : List Principio
  /-- Art. 103.1: sometimiento pleno a la ley y al Derecho. -/
  sometimientoPlenoLeyYDerecho : Bool
  /-- Art. 103.3: principios del acceso a la función pública. -/
  principiosAcceso : List PrincipioAcceso
  /-- Art. 104.1: de quién dependen las Fuerzas y Cuerpos de seguridad. -/
  dependenciaSeguridad : Organo
  /-- Art. 104.1: su misión. -/
  misionSeguridad : List MisionSeguridad
  /-- Art. 105.a): vías de la audiencia en la elaboración de disposiciones
  administrativas. -/
  viasAudiencia : List ViaAudiencia
  /-- Art. 105.b): materias excluidas del acceso a archivos y registros. -/
  limitesAcceso : List LimiteAcceso
  /-- Art. 105.c): el procedimiento garantiza, cuando proceda, la audiencia
  del interesado. -/
  audienciaInteresado : Bool
  /-- Art. 106.1: quién controla. -/
  controlador : Organo
  /-- Art. 106.1: qué controla. -/
  objetosControl : List ObjetoControl
  /-- Art. 106.2: la fuerza mayor excluye la indemnización. -/
  fuerzaMayorExcluye : Bool
  /-- Art. 106.2: la lesión ha de ser consecuencia del funcionamiento de los
  servicios públicos. -/
  exigeNexoServicios : Bool
  /-- Art. 107: supremo órgano consultivo. -/
  supremoConsultivo : Organo
  /-- Art. 107: de quién lo es. -/
  consultivoDe : Organo
  /-- Arts. 98.1, 98.4, 103.2, 103.3, 104.2, 105, 106.2 y 107: reservas de ley
  del Título. -/
  reservas : List Reserva
  deriving Repr

/-- El Título IV en vigor.

INTERPRETACIÓN (art. 98.1): "de los Ministros" no fija un número; el modelo
exige al menos un titular de cada clase necesaria. Se rechaza deducir del
plural un mínimo de dos Ministros.

INTERPRETACIÓN (art. 98.3): "las propias del mandato parlamentario" no
distingue entre Cámaras, y el modelo tampoco: `mandatoParlamentario` es una
sola actividad compatible. Se rechaza restringirla aquí a una Cámara concreta;
esa precisión, si existe, vive en otros Títulos.

INTERPRETACIÓN (art. 99.3): la segunda votación es por "mayoría simple", que
es la `Mayoria.simple` de la base (más votos a favor que en contra). Se
rechaza leerla como mayoría de los presentes.

INTERPRETACIÓN (art. 102.2): "en el ejercicio de sus funciones" califica
tanto a la traición como a los delitos contra la seguridad del Estado. Se
rechaza la lectura que solo lo aplica al segundo término.

INTERPRETACIÓN (art. 102.3): "ninguno de los supuestos del presente
artículo" comprende el supuesto común del apartado 1 y el cualificado del
apartado 2. Se rechaza limitar la exclusión de la gracia a la traición y los
delitos contra la seguridad del Estado.

INTERPRETACIÓN (art. 105.b): "la seguridad y defensa del Estado" es un solo
límite; con la averiguación de los delitos y la intimidad de las personas son
tres. Se rechaza desdoblar seguridad y defensa en dos límites.

INTERPRETACIÓN (reservas): "la ley" sin adjetivo es ley ordinaria; solo los
arts. 104.2 y 107 dicen "ley orgánica". Se rechaza extender la reserva
orgánica por conexión de materia. -/
def vigente : Reglas where
  funcionesGobierno := [.direccionPoliticaInterior, .direccionPoliticaExterior,
    .direccionAdministracionCivil, .direccionAdministracionMilitar,
    .direccionDefensaEstado, .funcionEjecutiva, .potestadReglamentaria]
  sujecionReglamento := [.constitucion, .leyOrganica, .leyOrdinaria]
  clasesNecesarias := [.presidente, .ministro]
  clasesEventuales := [.vicepresidente]
  clasesPorLey := [.otroLegal]
  clasesUnipersonales := [.presidente]
  dirigeAccion := .presidente
  responsabilidadDirectaMiembros := true
  incompatibles := [.otraFuncionRepresentativa, .funcionPublicaAjena,
    .actividadProfesional, .actividadMercantil]
  supuestosApertura := [.renovacionCongreso, .perdidaConfianza, .dimisionPresidente,
    .fallecimientoPresidente]
  proponeCandidato := .rey
  consultaPrevia := true
  viaPresidenteCongreso := true
  exposicionPrograma := true
  camaraInvestidura := .congreso
  mayoriaPrimera := .absoluta
  mayoriaSegunda := .simple
  esperaSegunda := horas 48
  nombraPresidente := .rey
  sucesivasPropuestas := true
  plazoDisolucion := meses 2
  disolucion := ⟨.rey, [.congreso, .senado], true, .presidenteCongreso⟩
  nombraMiembros := .rey
  proponeMiembros := .presidenteGobierno
  causasCese := [.eleccionesGenerales, .perdidaConfianza, .dimisionPresidente,
    .fallecimientoPresidente]
  cesanteContinuaEnFunciones := true
  foroPenal := .salaPenalTribunalSupremo
  delitosCualificados := [.traicion, .contraSeguridadEstado]
  cualificadoSoloEnFunciones := true
  fraccionIniciativaAcusacion := (1, 4)
  mayoriaAcusacion := .absoluta
  supuestosSinGracia := [.comun, .cualificado]
  objetividad := true
  principiosAdministracion := [.eficacia, .jerarquia, .descentralizacion,
    .desconcentracion, .coordinacion]
  sometimientoPlenoLeyYDerecho := true
  principiosAcceso := [.merito, .capacidad]
  dependenciaSeguridad := .gobierno
  misionSeguridad := [.protegerLibreEjercicioDerechos, .garantizarSeguridadCiudadana]
  viasAudiencia := [.directa, .organizacionReconocida]
  limitesAcceso := [.seguridadYDefensaEstado, .averiguacionDelitos, .intimidadPersonas]
  audienciaInteresado := true
  controlador := .juecesYTribunales
  objetosControl := [.potestadReglamentaria, .legalidadActuacionAdministrativa,
    .sometimientoAFines]
  fuerzaMayorExcluye := true
  exigeNexoServicios := true
  supremoConsultivo := .consejoDeEstado
  consultivoDe := .gobierno
  reservas := [
    ⟨art 98 1, .leyOrdinaria, "demás miembros del Gobierno"⟩,
    ⟨art 98 4, .leyOrdinaria, "estatuto e incompatibilidades de los miembros del Gobierno"⟩,
    ⟨art 103 2, .leyOrdinaria,
      "creación, régimen y coordinación de los órganos de la Administración del Estado"⟩,
    ⟨art 103 3, .leyOrdinaria,
      "estatuto de los funcionarios públicos, acceso a la función pública, peculiaridades de su derecho a sindicación, sistema de incompatibilidades y garantías de imparcialidad"⟩,
    ⟨art 104 2, .leyOrganica,
      "funciones, principios básicos de actuación y estatutos de las Fuerzas y Cuerpos de seguridad"⟩,
    ⟨art 105, .leyOrdinaria,
      "audiencia de los ciudadanos, acceso a archivos y registros y procedimiento administrativo"⟩,
    ⟨art 106 2, .leyOrdinaria, "términos del derecho a indemnización"⟩,
    ⟨art 107, .leyOrganica, "composición y competencia del Consejo de Estado"⟩]

/-! ## Funciones del Gobierno (art. 97) -/

/-- Art. 97: ¿atribuye el texto esta función al Gobierno? -/
def Reglas.competeAlGobierno (r : Reglas) (f : FuncionGobierno) : Bool :=
  r.funcionesGobierno.contains f

/-- Art. 97: ¿está el reglamento del Gobierno subordinado a esta clase de
norma? -/
def Reglas.reglamentoSujetoA (r : Reglas) (n : Norma) : Bool :=
  r.sujecionReglamento.contains n

/-! ## Reservas de ley -/

/-- La clase de norma que el apartado reserva, si reserva alguna. -/
def Reglas.normaReservada (r : Reglas) (ref : Ref) : Option Norma :=
  (r.reservas.find? (·.ref == ref)).map (·.norma)

/-- ¿Respeta la reserva del apartado una regulación hecha por `n`?

INTERPRETACIÓN: se compara con la clase de norma que el apartado nombra. Si
un decreto-ley o un decreto legislativo pueden ocupar el lugar de "la ley" lo
deciden los arts. 82 a 86, fuera de este Título; aquí no se admite. -/
def Reglas.respetaReserva (r : Reglas) (ref : Ref) (n : Norma) : Bool :=
  match r.normaReservada ref with
  | some exigida => n == exigida
  | none => true

/-! ## Composición y dirección del Gobierno (arts. 98.1, 98.2 y 100) -/

/-- Una composición del Gobierno: cuántos miembros de cada clase y si una ley
ha establecido la clase `otroLegal`. -/
structure Composicion where
  presidentes : Nat
  vicepresidentes : Nat
  ministros : Nat
  otros : Nat
  /-- Una ley establece los "demás miembros". -/
  leyEstableceOtros : Bool
  deriving DecidableEq, Repr

/-- Miembros de una clase en la composición. -/
def Composicion.cuenta (g : Composicion) : ClaseMiembro → Nat
  | .presidente => g.presidentes
  | .vicepresidente => g.vicepresidentes
  | .ministro => g.ministros
  | .otroLegal => g.otros

/-- Las cuatro clases del art. 98.1. -/
def clases : List ClaseMiembro := [.presidente, .vicepresidente, .ministro, .otroLegal]

/-- Art. 98.1: ¿admite el texto esta clase de miembro? -/
def Reglas.claseAdmitida (r : Reglas) (c : ClaseMiembro) : Bool :=
  r.clasesNecesarias.contains c || r.clasesEventuales.contains c ||
  r.clasesPorLey.contains c

/-- Art. 98.1: la composición es válida si tiene las clases necesarias, un solo
titular en las unipersonales, ninguna clase no admitida, y las clases que
dependen de la ley solo cuando la ley las establece. -/
def Reglas.composicionValida (r : Reglas) (g : Composicion) : Bool :=
  r.clasesNecesarias.all (fun c => g.cuenta c ≥ 1) &&
  r.clasesUnipersonales.all (fun c => g.cuenta c ≤ 1) &&
  clases.all (fun c => g.cuenta c = 0 || r.claseAdmitida c) &&
  r.clasesPorLey.all (fun c => g.cuenta c = 0 || g.leyEstableceOtros)

/-- Art. 98.2: ¿dirige esta clase la acción del Gobierno y coordina a los
demás miembros? -/
def Reglas.dirige (r : Reglas) (c : ClaseMiembro) : Bool := c == r.dirigeAccion

/-- Nombramiento o separación de un miembro del Gobierno. -/
structure ActoMiembro where
  clase : ClaseMiembro
  /-- Quién firma el nombramiento o la separación. -/
  autor : Organo
  /-- Quién lo propuso, si alguien lo hizo. -/
  propuestoPor : Option Organo
  deriving DecidableEq, Repr

/-- Art. 100: el nombramiento o la separación de un miembro distinto del
Presidente es válido si lo hace el Rey a propuesta del Presidente.

INTERPRETACIÓN: "los demás miembros" excluye al que dirige el Gobierno, cuyo
nombramiento sigue el art. 99; para él esta función devuelve `false`. Se
rechaza aplicar el art. 100 al Presidente. -/
def Reglas.actoMiembroValido (r : Reglas) (a : ActoMiembro) : Bool :=
  !r.dirige a.clase && a.autor == r.nombraMiembros &&
  a.propuestoPor == some r.proponeMiembros

/-! ## Incompatibilidades (art. 98.3) -/

/-- Art. 98.3: ¿puede un miembro del Gobierno ejercer esta actividad? -/
def Reglas.actividadCompatible (r : Reglas) (a : Actividad) : Bool :=
  !r.incompatibles.contains a

/-- Art. 98.3: actividades del conjunto que el miembro del Gobierno no puede
ejercer. -/
def Reglas.infracciones (r : Reglas) (as : List Actividad) : List Actividad :=
  as.filter (!r.actividadCompatible ·)

/-- Art. 98.3: el conjunto de actividades es compatible con ser miembro del
Gobierno. -/
def Reglas.compatible (r : Reglas) (as : List Actividad) : Bool :=
  as.all r.actividadCompatible

/-! ## Investidura (art. 99) -/

/-- Duración de un plazo en horas, para el reloj de la investidura.

INTERPRETACIÓN: el art. 99 mezcla horas (apartado 3) y meses (apartado 5) y
no dice cómo se computan los meses. El modelo cuenta el día como 24 horas, el
mes como 30 días y el año como 365. Se rechaza el cómputo de fecha a fecha,
que exigiría un calendario y haría depender el plazo del mes de la primera
votación; los teoremas valen para cualquier duración. -/
def horasDe (p : Plazo) : Nat :=
  match p.unidad with
  | .horas => p.cantidad
  | .dias => 24 * p.cantidad
  | .meses => 720 * p.cantidad
  | .anios => 8760 * p.cantidad

/-- Un candidato, identificado por un número. -/
abbrev Candidato := Nat

/-- Art. 99.1: ¿abre este supuesto el procedimiento de investidura? -/
def Reglas.abre (r : Reglas) (s : SupuestoApertura) : Bool :=
  r.supuestosApertura.contains s

/-- Art. 99.1: una propuesta de candidato. -/
structure Propuesta where
  candidato : Candidato
  /-- Quién la formula. -/
  proponente : Organo
  /-- Hubo consulta previa con los representantes de los Grupos políticos. -/
  consultaGrupos : Bool
  /-- Se formula a través del Presidente del Congreso. -/
  porPresidenteCongreso : Bool
  deriving DecidableEq, Repr

/-- Art. 99.1: la propuesta la hace el Rey, previa consulta y a través del
Presidente del Congreso. -/
def Reglas.propuestaValida (r : Reglas) (p : Propuesta) : Bool :=
  p.proponente == r.proponeCandidato &&
  (!r.consultaPrevia || p.consultaGrupos) &&
  (!r.viaPresidenteCongreso || p.porPresidenteCongreso)

/-- Arts. 99.2, 99.3 y 79.1: ¿cuenta esta votación como votación de
investidura? La celebra la Cámara de la investidura, reunida con quórum, y su
resultado es coherente. `quorum` es la fracción del art. 79.1, que fija el
Título III.

INTERPRETACIÓN (arts. 99.3 y 79.1): una votación sin quórum, o de otra Cámara,
no es un acuerdo del Congreso y la máquina la ignora: ni inviste, ni cuenta
como votación fracasada, ni arranca el reloj del art. 99.5. Se rechaza
tratarla como una votación perdida, que consumiría un turno del candidato y
pondría en marcha el plazo de disolución sin que la Cámara haya acordado
nada. -/
def Reglas.votacionCuenta (r : Reglas) (quorum : Nat × Nat) (camara : Organo)
    (v : Votacion) : Bool :=
  camara == r.camaraInvestidura && v.valida quorum

/-- Fase del procedimiento de investidura. -/
inductive Fase where
  /-- No hay investidura abierta: falta el supuesto del art. 99.1. -/
  | cerrado
  /-- Se produjo el supuesto `s`; a la espera de la primera propuesta
  (art. 99.1). -/
  | abierto (s : SupuestoApertura)
  /-- Fracasó un candidato; a la espera de una propuesta sucesiva
  (art. 99.4). -/
  | sinCandidato
  /-- Hay candidato propuesto, que aún no ha expuesto su programa. -/
  | propuesto (c : Candidato)
  /-- El candidato expuso su programa y pidió la confianza (art. 99.2). -/
  | expuesto (c : Candidato)
  /-- No alcanzó la mayoría en la primera votación, celebrada en la hora
  `primera`; pendiente de la segunda (art. 99.3). -/
  | pendienteSegunda (c : Candidato) (primera : Nat)
  /-- La Cámara otorgó la confianza: procede el nombramiento (art. 99.3). -/
  | investido (c : Candidato)
  /-- Venció el plazo del art. 99.5 sin investidura: la disolución procede,
  pero aún no se ha ejecutado. -/
  | disolucionPendiente
  /-- Disolución ejecutada y elecciones convocadas (art. 99.5). -/
  | disuelto
  deriving DecidableEq, Repr

/-- La fase es final: investidura o disolución ejecutada. -/
def Fase.terminal : Fase → Bool
  | .investido _ | .disuelto => true
  | _ => false

/-- La investidura ya no admite candidatos: hay investido, hay disolución, o
la disolución está pendiente de ejecutarse. -/
def Fase.resuelta : Fase → Bool
  | .investido _ | .disuelto | .disolucionPendiente => true
  | _ => false

/-- Estado de la investidura: la fase y el reloj del art. 99.5, que guarda la
hora de la primera votación de investidura o `none` si no ha habido ninguna. -/
structure Investidura where
  fase : Fase
  reloj : Option Nat
  deriving DecidableEq, Repr

/-- Antes del supuesto de apertura no hay procedimiento, y el reloj está
parado. -/
def Investidura.inicial : Investidura := ⟨.cerrado, none⟩

/-- Lo que puede ocurrir en un instante. -/
inductive Accion where
  /-- Art. 99.1: se produce un supuesto que abre la investidura. -/
  | apertura (s : SupuestoApertura)
  /-- Arts. 99.1 y 99.4: propuesta de candidato. -/
  | propuesta (p : Propuesta)
  /-- Art. 99.2: exposición del programa y solicitud de confianza, ante la
  Cámara `ante`. -/
  | exposicion (ante : Organo)
  /-- Art. 99.3: votación de la Cámara `camara`. -/
  | votacion (camara : Organo) (v : Votacion)
  /-- Art. 99.5: se intenta ejecutar la disolución. `vedada` es un hecho del
  caso: el art. 116.5 la prohíbe en ese instante (lo decide el Título V). -/
  | disolucion (vedada : Bool)
  /-- Solo pasa el tiempo. -/
  | espera
  deriving DecidableEq, Repr

/-- Un suceso fechado. `hora` cuenta horas desde un origen común; quien usa la
máquina entrega los sucesos en orden cronológico. -/
structure Evento where
  hora : Nat
  accion : Accion
  deriving DecidableEq, Repr

/-- Art. 99.5: ¿ha transcurrido el plazo en la hora dada?

INTERPRETACIÓN: el plazo corre "a partir de la primera votación de
investidura". Sin primera votación el reloj está parado y el plazo no vence
nunca; se rechaza contarlo desde la constitución de la Cámara, desde la
propuesta o desde la exposición del programa.

INTERPRETACIÓN: "la primera votación de investidura" es la primera de todo
el procedimiento, no la primera de cada candidato: las sucesivas propuestas
del art. 99.4 no reinician el reloj. Se rechaza un plazo por candidato. -/
def Reglas.vencido (r : Reglas) (e : Investidura) (hora : Nat) : Bool :=
  match e.reloj with
  | some t0 => decide (hora ≥ t0 + horasDe r.plazoDisolucion)
  | none => false

/-- Art. 99: función de transición de la investidura. `quorum` es la fracción
del art. 79.1.

Las fases finales no cambian. Vencido el plazo, cualquier suceso deja la
disolución pendiente (99.5), y solo el suceso `disolucion` sin veda la ejecuta.
Antes del plazo: el supuesto de apertura abre el procedimiento (99.1), la
propuesta válida fija candidato (99.1 y 99.4), el candidato expone ante la
Cámara de la investidura (99.2), la primera votación inviste con la mayoría de
la primera o deja pendiente la segunda, y la segunda inviste con su mayoría o
devuelve a la espera de una propuesta sucesiva (99.3 y 99.4). Un suceso que no
toca en la fase actual no cambia nada.

INTERPRETACIÓN (art. 99.1): "después de cada renovación del Congreso [...] y
en los demás supuestos constitucionales en que así proceda" condiciona la
propuesta: sin un supuesto de `supuestosApertura` no hay procedimiento y la
propuesta se ignora. Se rechaza que el Rey pueda proponer candidato en
cualquier momento. La primera propuesta (fase `abierto`) y las sucesivas del
art. 99.4 (fase `sinCandidato`) son fases distintas.

INTERPRETACIÓN (arts. 99.5 y 116.5): el vencimiento del plazo y la ejecución
de la disolución son dos pasos. El art. 116.5 ("no podrá procederse a la
disolución del Congreso mientras estén declarados algunos de los estados")
es una prohibición expresa y prevalece sobre el mandato del art. 99.5: con la
veda en vigor la disolución queda pendiente y se ejecuta cuando el suceso
`disolucion` llega sin veda. Se rechaza que el art. 99.5 ignore la veda y
disuelva de todos modos.

INTERPRETACIÓN (art. 99.5): vencido el plazo ya no cabe investidura, tampoco
mientras la disolución está pendiente por la veda: "transcurrido el plazo"
sin confianza, el texto solo prevé disolver. Se rechaza reabrir las
votaciones durante la veda, y se rechaza dejar terminar una segunda votación
pendiente al vencer el plazo.

INTERPRETACIÓN (art. 99.3): "cuarenta y ocho horas después de la anterior" es
un mínimo: la segunda votación vale desde ese instante, y una votación
anterior se ignora. Se rechaza leerlo como hora exacta, que dejaría al
candidato sin segunda votación, y al procedimiento sin más salida que la
disolución, por un retraso de una hora.

INTERPRETACIÓN (art. 99.3): "la misma propuesta" es el mismo candidato; la
máquina no admite otro entre la primera votación y la segunda.

INTERPRETACIÓN (art. 99.4): las "sucesivas propuestas" pueden recaer en un
candidato nuevo o en uno ya rechazado; el texto no lo prohíbe.

INTERPRETACIÓN (art. 99.2): sin exposición del programa no hay votación
válida; una votación sobre un candidato solo propuesto se ignora y no arranca
el reloj. La exposición ante otra Cámara tampoco vale. -/
def Reglas.paso (r : Reglas) (quorum : Nat × Nat) (e : Investidura) (ev : Evento) :
    Investidura :=
  if e.fase.terminal then e
  else if e.fase = .disolucionPendiente then
    match ev.accion with
    | .disolucion vedada => if vedada then e else { e with fase := .disuelto }
    | _ => e
  else if r.vencido e ev.hora then { e with fase := .disolucionPendiente }
  else match e.fase, ev.accion with
    | .cerrado, .apertura s => if r.abre s then { e with fase := .abierto s } else e
    | .abierto _, .propuesta p =>
      if r.propuestaValida p then { e with fase := .propuesto p.candidato } else e
    | .sinCandidato, .propuesta p =>
      if r.propuestaValida p then { e with fase := .propuesto p.candidato } else e
    | .propuesto c, .exposicion ante =>
      if ante == r.camaraInvestidura then { e with fase := .expuesto c } else e
    | .propuesto c, .votacion camara v =>
      if r.exposicionPrograma || !r.votacionCuenta quorum camara v then e
      else { fase := if r.mayoriaPrimera.alcanzada v then .investido c
                     else .pendienteSegunda c ev.hora
             reloj := some (e.reloj.getD ev.hora) }
    | .expuesto c, .votacion camara v =>
      if r.votacionCuenta quorum camara v then
        { fase := if r.mayoriaPrimera.alcanzada v then .investido c
                  else .pendienteSegunda c ev.hora
          reloj := some (e.reloj.getD ev.hora) }
      else e
    | .pendienteSegunda c primera, .votacion camara v =>
      if r.votacionCuenta quorum camara v &&
          decide (ev.hora ≥ primera + horasDe r.esperaSegunda) then
        { e with fase := if r.mayoriaSegunda.alcanzada v then .investido c
                         else if r.sucesivasPropuestas then .sinCandidato
                         else .pendienteSegunda c primera }
      else e
    | _, _ => e

/-- Estado tras una secuencia de sucesos. -/
def Reglas.ejecuta (r : Reglas) (quorum : Nat × Nat) (e : Investidura)
    (evs : List Evento) : Investidura :=
  evs.foldl (r.paso quorum) e

/-- Art. 99.5: lo que el Rey hace cuando la investidura acaba en disolución.
Con la disolución solo pendiente no hay acto todavía. -/
def Reglas.consecuenciaDisolucion (r : Reglas) (e : Investidura) : Option Disolucion :=
  if e.fase = .disuelto then some r.disolucion else none

/-- Art. 99.3: el candidato investido. -/
def Investidura.presidente (e : Investidura) : Option Candidato :=
  match e.fase with
  | .investido c => some c
  | _ => none

/-- Art. 99.3: el nombramiento que cierra la investidura: quién es nombrado,
quién le nombra y qué Cámara le otorgó la confianza. -/
structure Nombramiento where
  candidato : Candidato
  /-- Quién nombra. -/
  nombra : Organo
  /-- Cámara que otorgó la confianza. -/
  confianzaDe : Organo
  deriving DecidableEq, Repr

/-- Art. 99.3: "el Rey le nombrará Presidente". El órgano que nombra y la
Cámara salen de las reglas, así que una enmienda que los cambie cambia el
resultado. -/
def Reglas.nombramiento (r : Reglas) (e : Investidura) : Option Nombramiento :=
  e.presidente.map fun c => ⟨c, r.nombraPresidente, r.camaraInvestidura⟩

/-! ### Teoremas de la investidura -/

/-- Una fase final es investidura o disolución. -/
theorem Fase.terminal_iff (f : Fase) :
    f.terminal = true ↔ (∃ c, f = .investido c) ∨ f = .disuelto := by
  cases f <;> simp [Fase.terminal]

/-- Una fase resuelta es investidura, disolución o disolución pendiente. -/
theorem Fase.resuelta_iff (f : Fase) :
    f.resuelta = true ↔
      (∃ c, f = .investido c) ∨ f = .disuelto ∨ f = .disolucionPendiente := by
  cases f <;> simp [Fase.resuelta]

/-- Determinismo: la transición es una función, así que el mismo estado y el
mismo suceso dan un único estado siguiente. -/
theorem paso_determinista (r : Reglas) (q : Nat × Nat) (e : Investidura) (ev : Evento)
    (e₁ e₂ : Investidura) (h₁ : r.paso q e ev = e₁) (h₂ : r.paso q e ev = e₂) : e₁ = e₂ :=
  h₁.symm.trans h₂

/-- Determinismo sobre secuencias: la misma secuencia de sucesos desde el
mismo estado acaba en el mismo estado. -/
theorem ejecuta_determinista (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (evs : List Evento) (e₁ e₂ : Investidura) (h₁ : r.ejecuta q e evs = e₁)
    (h₂ : r.ejecuta q e evs = e₂) : e₁ = e₂ :=
  h₁.symm.trans h₂

/-- Las fases finales absorben: ni la investidura ni la disolución se
deshacen. -/
theorem paso_terminal (r : Reglas) (q : Nat × Nat) (e : Investidura) (ev : Evento)
    (h : e.fase.terminal = true) : r.paso q e ev = e := by
  simp [Reglas.paso, h]

theorem ejecuta_terminal (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (evs : List Evento) (h : e.fase.terminal = true) : r.ejecuta q e evs = e := by
  induction evs with
  | nil => rfl
  | cons ev evs ih => simpa [Reglas.ejecuta, paso_terminal r q e ev h] using ih

/-- Investidura y disolución se excluyen: ningún estado es las dos cosas, y un
candidato investido lo sigue siendo tras cualquier secuencia. -/
theorem investido_firme (r : Reglas) (q : Nat × Nat) (e : Investidura) (c : Candidato)
    (evs : List Evento) (h : e.fase = .investido c) :
    (r.ejecuta q e evs).fase = .investido c ∧ (r.ejecuta q e evs).fase ≠ .disuelto := by
  rw [ejecuta_terminal r q e evs (by simp [h, Fase.terminal])]
  simp [h]

/-- El reloj, una vez en marcha, no se reinicia: ni las nuevas propuestas ni
las nuevas votaciones cambian la hora de la primera votación. -/
theorem paso_reloj (r : Reglas) (q : Nat × Nat) (e : Investidura) (ev : Evento) (t0 : Nat)
    (h : e.reloj = some t0) : (r.paso q e ev).reloj = some t0 := by
  unfold Reglas.paso
  repeat' split
  all_goals simp_all

theorem ejecuta_reloj (r : Reglas) (q : Nat × Nat) (e : Investidura) (evs : List Evento)
    (t0 : Nat) (h : e.reloj = some t0) : (r.ejecuta q e evs).reloj = some t0 := by
  induction evs generalizing e with
  | nil => exact h
  | cons ev evs ih => exact ih (r.paso q e ev) (paso_reloj r q e ev t0 h)

/-- Arts. 99.5 y 116.5: con la disolución pendiente, solo el suceso
`disolucion` sin veda cambia el estado. La veda mantiene la disolución
pendiente y no reabre la investidura. -/
theorem veda_mantiene_pendiente (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (ev : Evento) (h : e.fase = .disolucionPendiente)
    (hv : ev.accion ≠ .disolucion false) : r.paso q e ev = e := by
  rcases ev with ⟨hora, acc⟩
  cases acc with
  | disolucion vedada => cases vedada <;> simp_all [Reglas.paso, Fase.terminal]
  | _ => simp [Reglas.paso, h, Fase.terminal]

/-- Arts. 99.5 y 116.5: levantada la veda, la disolución pendiente se
ejecuta. -/
theorem levantada_veda_disuelve (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (hora : Nat) (h : e.fase = .disolucionPendiente) :
    (r.paso q e ⟨hora, .disolucion false⟩).fase = .disuelto := by
  simp [Reglas.paso, h, Fase.terminal]

/-- Una fase resuelta sigue resuelta: de la disolución pendiente solo se sale
hacia la disolución. -/
theorem paso_resuelta (r : Reglas) (q : Nat × Nat) (e : Investidura) (ev : Evento)
    (h : e.fase.resuelta = true) : (r.paso q e ev).fase.resuelta = true := by
  rcases (Fase.resuelta_iff _).mp h with ⟨c, hc⟩ | hd | hp
  · rw [paso_terminal r q e ev (by simp [hc, Fase.terminal])]; exact h
  · rw [paso_terminal r q e ev (by simp [hd, Fase.terminal])]; exact h
  · unfold Reglas.paso
    simp only [hp, Fase.terminal]
    repeat' split
    all_goals simp_all [Fase.resuelta]

theorem ejecuta_resuelta (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (evs : List Evento) (h : e.fase.resuelta = true) :
    (r.ejecuta q e evs).fase.resuelta = true := by
  induction evs generalizing e with
  | nil => exact h
  | cons ev evs ih => exact ih (r.paso q e ev) (paso_resuelta r q e ev h)

/-- Art. 99.5: transcurrido el plazo desde la primera votación sin
investidura, cualquier suceso deja la disolución pendiente. Vencer el plazo
no disuelve por sí solo. -/
theorem vencido_deja_pendiente (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (ev : Evento) (t0 : Nat) (hr : e.reloj = some t0)
    (hv : ev.hora ≥ t0 + horasDe r.plazoDisolucion) (hn : e.fase.resuelta = false) :
    (r.paso q e ev).fase = .disolucionPendiente := by
  have ht : e.fase.terminal = false := by
    cases hf : e.fase <;> simp_all [Fase.terminal, Fase.resuelta]
  have hp : e.fase ≠ .disolucionPendiente := by
    intro hf; simp [hf, Fase.resuelta] at hn
  simp [Reglas.paso, Reglas.vencido, hr, hv, ht, hp]

/-- Terminación, sin bloqueo indefinido: con el reloj en marcha desde `t0`,
toda secuencia de sucesos que llegue a la hora `t0 + plazo` acaba en
Presidente investido, en disolución o en disolución pendiente, pase lo que
pase antes y después. -/
theorem terminacion (r : Reglas) (q : Nat × Nat) (e : Investidura) (t0 : Nat)
    (antes despues : List Evento) (ev : Evento)
    (hr : e.reloj = some t0) (hv : ev.hora ≥ t0 + horasDe r.plazoDisolucion) :
    (∃ c, (r.ejecuta q e (antes ++ ev :: despues)).fase = .investido c) ∨
    (r.ejecuta q e (antes ++ ev :: despues)).fase = .disuelto ∨
    (r.ejecuta q e (antes ++ ev :: despues)).fase = .disolucionPendiente := by
  rw [← Fase.resuelta_iff]
  have hfin : (r.paso q (r.ejecuta q e antes) ev).fase.resuelta = true := by
    cases ht : (r.ejecuta q e antes).fase.resuelta with
    | true => exact paso_resuelta r q _ ev ht
    | false =>
      rw [vencido_deja_pendiente r q _ ev t0 (ejecuta_reloj r q e antes t0 hr) hv ht]; rfl
  have : r.ejecuta q e (antes ++ ev :: despues) =
      r.ejecuta q (r.paso q (r.ejecuta q e antes) ev) despues := by
    simp [Reglas.ejecuta, List.foldl_append]
  rw [this]
  exact ejecuta_resuelta r q _ despues hfin

/-- Terminación con la veda levantada: si además, después de vencer el plazo,
llega el suceso `disolucion` sin veda del art. 116.5, la secuencia acaba en
Presidente investido o en disolución. La disolución pendiente solo dura lo
que dura la veda. -/
theorem terminacion_levantada_veda (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (t0 hora : Nat) (antes despues : List Evento) (ev : Evento)
    (hr : e.reloj = some t0) (hv : ev.hora ≥ t0 + horasDe r.plazoDisolucion) :
    (∃ c, (r.ejecuta q e (antes ++ ev :: despues ++ [⟨hora, .disolucion false⟩])).fase
      = .investido c) ∨
    (r.ejecuta q e (antes ++ ev :: despues ++ [⟨hora, .disolucion false⟩])).fase
      = .disuelto := by
  have hsplit : r.ejecuta q e (antes ++ ev :: despues ++ [⟨hora, .disolucion false⟩]) =
      r.paso q (r.ejecuta q e (antes ++ ev :: despues)) ⟨hora, .disolucion false⟩ := by
    simp [Reglas.ejecuta, List.foldl_append]
  rw [hsplit, ← Fase.terminal_iff]
  rcases terminacion r q e t0 antes despues ev hr hv with ⟨c, hc⟩ | hd | hp
  · rw [paso_terminal r q _ _ (by simp [hc, Fase.terminal])]; simp [hc, Fase.terminal]
  · rw [paso_terminal r q _ _ (by simp [hd, Fase.terminal])]; simp [hd, Fase.terminal]
  · rw [levantada_veda_disuelve r q _ hora hp]; rfl

/-- La disolución solo se ejecuta desde la disolución pendiente, con el
suceso `disolucion` y sin veda. -/
theorem disuelto_exige_pendiente (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (ev : Evento) (hn : e.fase ≠ .disuelto) (hd : (r.paso q e ev).fase = .disuelto) :
    e.fase = .disolucionPendiente ∧ ev.accion = .disolucion false := by
  unfold Reglas.paso at hd
  repeat' split at hd
  all_goals simp_all

/-- La disolución pendiente solo llega por el reloj: exige que haya habido una
primera votación y que el plazo haya transcurrido desde ella. -/
theorem pendiente_exige_plazo (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (ev : Evento) (hn : e.fase ≠ .disolucionPendiente)
    (hd : (r.paso q e ev).fase = .disolucionPendiente) :
    ∃ t0, e.reloj = some t0 ∧ ev.hora ≥ t0 + horasDe r.plazoDisolucion := by
  unfold Reglas.paso at hd
  split at hd
  · exact absurd hd hn
  · split at hd
    · rename_i hv
      unfold Reglas.vencido at hv
      split at hv
      · rename_i t0 ht0
        exact ⟨t0, ht0, by simpa using hv⟩
      · cases hv
    · repeat' split at hd
      all_goals simp_all

/-- Lo que no es una votación no arranca el reloj. -/
theorem reloj_solo_con_votacion (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (ev : Evento) (hr : e.reloj = none) (hv : ∀ cam v, ev.accion ≠ .votacion cam v) :
    (r.paso q e ev).reloj = none := by
  unfold Reglas.paso
  repeat' split
  all_goals simp_all

/-- El reloj solo arranca con la primera votación: mientras no se vote, por
mucho tiempo que pase y por muchas propuestas que haya, no corre plazo y no
hay disolución, ni ejecutada ni pendiente. -/
theorem sin_votacion_no_hay_disolucion (r : Reglas) (q : Nat × Nat) (evs : List Evento)
    (hv : ∀ ev ∈ evs, ∀ cam v, ev.accion ≠ .votacion cam v) :
    (r.ejecuta q .inicial evs).reloj = none ∧
    (r.ejecuta q .inicial evs).fase ≠ .disuelto ∧
    (r.ejecuta q .inicial evs).fase ≠ .disolucionPendiente := by
  suffices h : ∀ e : Investidura, e.reloj = none → e.fase ≠ .disuelto →
      e.fase ≠ .disolucionPendiente →
      (r.ejecuta q e evs).reloj = none ∧ (r.ejecuta q e evs).fase ≠ .disuelto ∧
      (r.ejecuta q e evs).fase ≠ .disolucionPendiente from
    h .inicial rfl (by simp [Investidura.inicial]) (by simp [Investidura.inicial])
  induction evs with
  | nil => intro e hr hf hp; exact ⟨hr, hf, hp⟩
  | cons ev evs ih =>
    intro e hr hf hp
    have hev := hv ev (List.mem_cons_self ..)
    refine ih (fun ev' h' => hv ev' (List.mem_cons_of_mem _ h')) (r.paso q e ev)
      (reloj_solo_con_votacion r q e ev hr hev) ?_ ?_
    · intro hd
      exact hp (disuelto_exige_pendiente r q e ev hf hd).1
    · intro hd
      obtain ⟨t0, ht0, _⟩ := pendiente_exige_plazo r q e ev hp hd
      rw [hr] at ht0; cases ht0

/-- Art. 99.1: sin supuesto de apertura no hay investidura. Mientras ningún
suceso sea una apertura, el procedimiento sigue cerrado, haya las propuestas
y votaciones que haya. -/
theorem sin_apertura_sigue_cerrado (r : Reglas) (q : Nat × Nat) (evs : List Evento)
    (h : ∀ ev ∈ evs, ∀ s, ev.accion ≠ .apertura s) :
    r.ejecuta q .inicial evs = .inicial := by
  induction evs with
  | nil => rfl
  | cons ev evs ih =>
    have hev := h ev (List.mem_cons_self ..)
    have hpaso : r.paso q .inicial ev = .inicial := by
      unfold Reglas.paso
      repeat' split
      all_goals simp_all [Investidura.inicial, Fase.terminal, Reglas.vencido]
    simpa [Reglas.ejecuta, hpaso] using ih (fun ev' h' => h ev' (List.mem_cons_of_mem _ h'))

/-- Art. 99.3: el candidato que expuso su programa y obtiene la mayoría de la
primera votación, en una votación de la Cámara de la investidura con quórum,
queda investido, salvo que el plazo ya hubiera vencido. -/
theorem primera_inviste (r : Reglas) (q : Nat × Nat) (e : Investidura) (c : Candidato)
    (hora : Nat) (cam : Organo) (v : Votacion) (hf : e.fase = .expuesto c)
    (hp : r.vencido e hora = false) (hq : r.votacionCuenta q cam v = true)
    (hm : r.mayoriaPrimera.alcanzada v = true) :
    (r.paso q e ⟨hora, .votacion cam v⟩).fase = .investido c := by
  simp [Reglas.paso, hf, hp, hq, hm, Fase.terminal]

/-- Art. 99.3, texto vigente: la mayoría absoluta del Congreso en una primera
votación válida inviste. En la primera votación de todo el procedimiento el
reloj aún está parado, así que no hay plazo que pueda haber vencido. -/
theorem absoluta_en_primera_inviste (q : Nat × Nat) (c : Candidato) (hora : Nat)
    (v : Votacion) (hq : v.valida q = true) (h : 2 * v.aFavor > v.miembros) :
    (vigente.paso q ⟨.expuesto c, none⟩ ⟨hora, .votacion .congreso v⟩).fase
      = .investido c :=
  primera_inviste vigente q _ c hora .congreso v rfl rfl
    (by simpa [Reglas.votacionCuenta, vigente] using hq) (by simpa [vigente] using h)

/-- Art. 99.3: sin la mayoría de la primera votación no hay investidura en
ella; queda pendiente la segunda. -/
theorem primera_sin_mayoria (r : Reglas) (q : Nat × Nat) (e : Investidura) (c : Candidato)
    (hora : Nat) (cam : Organo) (v : Votacion) (hf : e.fase = .expuesto c)
    (hp : r.vencido e hora = false) (hq : r.votacionCuenta q cam v = true)
    (hm : r.mayoriaPrimera.alcanzada v = false) :
    (r.paso q e ⟨hora, .votacion cam v⟩).fase = .pendienteSegunda c hora := by
  simp [Reglas.paso, hf, hp, hq, hm, Fase.terminal]

/-- Art. 99.3, texto vigente: la mayoría simple no basta en la primera
votación. Con 170 a favor y 160 en contra de 350 queda pendiente la segunda. -/
theorem simple_no_basta_en_primera :
    Mayoria.simple.alcanzada ⟨350, 350, 170, 160⟩ = true ∧
    (vigente.paso (1, 2) ⟨.expuesto 1, none⟩
      ⟨0, .votacion .congreso ⟨350, 350, 170, 160⟩⟩).fase
      = .pendienteSegunda 1 0 := by decide

/-- Arts. 99.3 y 79.1: nadie queda investido sin una votación de la Cámara de
la investidura, coherente y con quórum, que alcance la mayoría de su turno. -/
theorem investido_exige_mayoria (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (ev : Evento) (c : Candidato) (hn : e.fase.terminal = false)
    (hi : (r.paso q e ev).fase = .investido c) :
    ∃ cam v, ev.accion = .votacion cam v ∧ r.votacionCuenta q cam v = true ∧
      (r.mayoriaPrimera.alcanzada v = true ∨ r.mayoriaSegunda.alcanzada v = true) := by
  unfold Reglas.paso at hi
  simp only [hn] at hi
  repeat' split at hi
  all_goals simp_all [Fase.terminal]
  all_goals exact ⟨_, _, ⟨rfl, rfl⟩, by simp_all, by simp_all⟩

/-- Art. 79.1: una votación sin quórum, o incoherente, no inviste a nadie,
con cualesquiera reglas y mayorías. -/
theorem sin_quorum_no_inviste (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (hora : Nat) (cam : Organo) (v : Votacion) (c : Candidato)
    (hn : e.fase.terminal = false) (hq : v.valida q = false) :
    (r.paso q e ⟨hora, .votacion cam v⟩).fase ≠ .investido c := by
  intro hi
  obtain ⟨cam', v', hacc, hcuenta, _⟩ := investido_exige_mayoria r q e _ c hn hi
  cases hacc
  simp [Reglas.votacionCuenta, hq] at hcuenta

/-- Arts. 99.2 y 99.3: la confianza la otorga la Cámara de la investidura; la
votación de otro órgano no inviste. -/
theorem otra_camara_no_inviste (r : Reglas) (q : Nat × Nat) (e : Investidura)
    (hora : Nat) (cam : Organo) (v : Votacion) (c : Candidato)
    (hn : e.fase.terminal = false) (hc : cam ≠ r.camaraInvestidura) :
    (r.paso q e ⟨hora, .votacion cam v⟩).fase ≠ .investido c := by
  intro hi
  obtain ⟨cam', v', hacc, hcuenta, _⟩ := investido_exige_mayoria r q e _ c hn hi
  cases hacc
  simp [Reglas.votacionCuenta, hc] at hcuenta

/-- Texto vigente: todo investido reunió, en una votación coherente y con
quórum, más votos a favor que en contra. -/
theorem investido_mas_votos_a_favor (q : Nat × Nat) (e : Investidura) (ev : Evento)
    (c : Candidato) (hn : e.fase.terminal = false)
    (hi : (vigente.paso q e ev).fase = .investido c) :
    ∃ cam v, ev.accion = .votacion cam v ∧ v.valida q = true ∧
      v.aFavor > v.enContra := by
  obtain ⟨cam, v, hv, hq, hm⟩ := investido_exige_mayoria vigente q e ev c hn hi
  have hval : v.valida q = true := by
    simp only [Reglas.votacionCuenta, Bool.and_eq_true] at hq; exact hq.2
  have hc : v.coherente := by
    simp only [Votacion.valida, Bool.and_eq_true, decide_eq_true_eq] at hval; exact hval.1
  refine ⟨cam, v, hv, hval, ?_⟩
  rcases hm with hm | hm
  · exact (Mayoria.alcanzada_simple v).mp (Mayoria.simple_of_absoluta hc hm)
  · exact (Mayoria.alcanzada_simple v).mp hm

/-- Una investidura en segunda votación tras la renovación del Congreso: 170
a favor y 160 en contra no bastan a la hora 20, y bastan 48 horas después. -/
example :
    (vigente.ejecuta (1, 2) .inicial [
      ⟨0, .apertura .renovacionCongreso⟩,
      ⟨1, .propuesta ⟨7, .rey, true, true⟩⟩,
      ⟨10, .exposicion .congreso⟩,
      ⟨20, .votacion .congreso ⟨350, 350, 170, 160⟩⟩,
      ⟨68, .votacion .congreso ⟨350, 350, 170, 160⟩⟩]) = ⟨.investido 7, some 20⟩ := by
  decide

/-- Art. 99.1: sin supuesto de apertura, una propuesta en regla no fija
candidato (antes lo fijaba); con él, sí. -/
example :
    (vigente.ejecuta (1, 2) .inicial [⟨0, .propuesta ⟨7, .rey, true, true⟩⟩]).fase
      = .cerrado ∧
    (vigente.ejecuta (1, 2) .inicial [⟨0, .apertura .dimisionPresidente⟩,
      ⟨1, .propuesta ⟨7, .rey, true, true⟩⟩]).fase = .propuesto 7 := by decide

/-- Una propuesta sin consulta previa no fija candidato. -/
example :
    (vigente.ejecuta (1, 2) .inicial [⟨0, .apertura .renovacionCongreso⟩,
      ⟨1, .propuesta ⟨7, .rey, false, true⟩⟩]).fase
      = .abierto .renovacionCongreso := by decide

/-- Art. 79.1: una segunda votación con un solo Diputado presente en un
Congreso de 350, que vota a favor, no inviste (antes investía): sigue
pendiente la segunda votación. -/
example :
    (vigente.ejecuta (1, 2) ⟨.pendienteSegunda 7 20, some 20⟩ [
      ⟨68, .votacion .congreso ⟨350, 1, 1, 0⟩⟩]) = ⟨.pendienteSegunda 7 20, some 20⟩ := by
  decide

/-- Art. 99.3: la segunda votación vale desde las 48 horas. A las 47 se
ignora; a las 49 inviste (antes se ignoraba y solo quedaba la disolución). -/
example :
    (vigente.ejecuta (1, 2) ⟨.pendienteSegunda 7 20, some 20⟩ [
      ⟨67, .votacion .congreso ⟨350, 350, 170, 160⟩⟩]).fase = .pendienteSegunda 7 20 ∧
    (vigente.ejecuta (1, 2) ⟨.pendienteSegunda 7 20, some 20⟩ [
      ⟨69, .votacion .congreso ⟨350, 350, 170, 160⟩⟩]).fase = .investido 7 := by decide

/-- Arts. 99.2 y 99.3: la exposición y la votación son ante el Congreso. La
votación del Senado no inviste, y si una enmienda lleva la investidura al
Senado, la misma votación del Congreso deja de investir. -/
example :
    (vigente.paso (1, 2) ⟨.expuesto 7, none⟩
      ⟨20, .votacion .senado ⟨266, 266, 200, 0⟩⟩).fase = .expuesto 7 ∧
    (vigente.paso (1, 2) ⟨.propuesto 7, none⟩ ⟨10, .exposicion .senado⟩).fase
      = .propuesto 7 ∧
    (vigente.paso (1, 2) ⟨.expuesto 7, none⟩
      ⟨20, .votacion .congreso ⟨350, 350, 200, 0⟩⟩).fase = .investido 7 ∧
    ({ vigente with camaraInvestidura := .senado }.paso (1, 2) ⟨.expuesto 7, none⟩
      ⟨20, .votacion .congreso ⟨350, 350, 200, 0⟩⟩).fase = .expuesto 7 := by decide

/-- Art. 99.3, texto vigente: al investido le nombra el Rey, con la confianza
del Congreso; cambiar `nombraPresidente` cambia el nombramiento. -/
theorem nombramiento_vigente (c : Candidato) (reloj : Option Nat) :
    vigente.nombramiento ⟨.investido c, reloj⟩ = some ⟨c, .rey, .congreso⟩ ∧
    { vigente with nombraPresidente := .congreso }.nombramiento ⟨.investido c, reloj⟩
      = some ⟨c, .congreso, .congreso⟩ ∧
    vigente.nombramiento ⟨.disolucionPendiente, reloj⟩ = none := by
  refine ⟨rfl, rfl, rfl⟩

/-- Dos candidatos fracasados y dos meses desde la primera votación: vencido
el plazo la disolución queda pendiente, y el suceso `disolucion` sin veda la
ejecuta. Las 1440 horas son dos meses de 30 días, según el cómputo de
`horasDe`. -/
example :
    (vigente.ejecuta (1, 2) .inicial [
      ⟨0, .apertura .renovacionCongreso⟩,
      ⟨1, .propuesta ⟨7, .rey, true, true⟩⟩,
      ⟨10, .exposicion .congreso⟩,
      ⟨20, .votacion .congreso ⟨350, 350, 170, 180⟩⟩,
      ⟨50, .votacion .congreso ⟨350, 350, 180, 170⟩⟩,
      ⟨68, .votacion .congreso ⟨350, 350, 170, 180⟩⟩,
      ⟨100, .propuesta ⟨8, .rey, true, true⟩⟩,
      ⟨110, .exposicion .congreso⟩,
      ⟨120, .votacion .congreso ⟨350, 350, 160, 190⟩⟩,
      ⟨168, .votacion .congreso ⟨350, 350, 160, 190⟩⟩,
      ⟨1460, .espera⟩]) = ⟨.disolucionPendiente, some 20⟩ ∧
    (vigente.ejecuta (1, 2) ⟨.disolucionPendiente, some 20⟩ [
      ⟨1460, .disolucion false⟩]) = ⟨.disuelto, some 20⟩ := by decide

/-- Arts. 99.5 y 116.5: vencido el plazo con un estado del art. 116 declarado,
la disolución no se ejecuta (antes la máquina disolvía sin consultarlo), y
una votación tardía tampoco inviste; levantada la veda, disuelve. Las 1440
horas del plazo son dos meses de 30 días, según el cómputo de `horasDe`. -/
example :
    (vigente.ejecuta (1, 2) ⟨.sinCandidato, some 20⟩ [
      ⟨1460, .disolucion true⟩]).fase = .disolucionPendiente ∧
    (vigente.ejecuta (1, 2) ⟨.sinCandidato, some 20⟩ [
      ⟨1460, .disolucion true⟩,
      ⟨1470, .disolucion true⟩,
      ⟨1480, .votacion .congreso ⟨350, 350, 300, 0⟩⟩]).fase = .disolucionPendiente ∧
    (vigente.ejecuta (1, 2) ⟨.sinCandidato, some 20⟩ [
      ⟨1460, .disolucion true⟩,
      ⟨1470, .disolucion true⟩,
      ⟨2000, .disolucion false⟩]).fase = .disuelto ∧
    vigente.consecuenciaDisolucion ⟨.disolucionPendiente, some 20⟩ = none := by decide

/-- Art. 99.5, texto vigente: la disolución alcanza a ambas Cámaras y la
refrenda el Presidente del Congreso. -/
theorem disolucion_vigente :
    vigente.consecuenciaDisolucion ⟨.disuelto, some 0⟩ =
      some ⟨.rey, [.congreso, .senado], true, .presidenteCongreso⟩ := by decide

/-! ## Cese y Gobierno en funciones (art. 101) -/

/-- Situación del Gobierno. `vacante` no la prevé el texto vigente: existe en
el modelo para que una enmienda que suprima el art. 101.2 tenga dónde caer y
el teorema de continuidad diga algo. -/
inductive SituacionGobierno where
  | plenitud
  | enFunciones
  | vacante
  deriving DecidableEq, Repr

/-- Sucesos que cambian la situación del Gobierno. -/
inductive Suceso where
  /-- Se produce una causa de cese. -/
  | causa (c : CausaCese)
  /-- Toma posesión el nuevo Gobierno. -/
  | tomaPosesionNuevoGobierno
  deriving DecidableEq, Repr

/-- Art. 101.1: ¿hace cesar al Gobierno esta causa?

INTERPRETACIÓN: "tras la celebración de elecciones generales" sitúa el cese
en la celebración, no en la disolución de las Cámaras ni en la convocatoria.
`eleccionesGenerales` representa la celebración.

INTERPRETACIÓN: "los casos de pérdida de la confianza parlamentaria
previstos en la Constitución" son los de los arts. 113 y 114, que este módulo
no importa; aquí son una sola causa, `perdidaConfianza`. -/
def Reglas.cesa (r : Reglas) (c : CausaCese) : Bool := r.causasCese.contains c

/-- Arts. 101.1 y 101.2: transición de la situación del Gobierno.

INTERPRETACIÓN: una nueva causa de cese sobre un Gobierno ya cesante no
cambia nada: sigue en funciones. La toma de posesión de un nuevo Gobierno
restablece la plenitud desde cualquier situación. -/
def Reglas.pasoGobierno (r : Reglas) : SituacionGobierno → Suceso → SituacionGobierno
  | .plenitud, .causa c =>
    if r.cesa c then
      if r.cesanteContinuaEnFunciones then .enFunciones else .vacante
    else .plenitud
  | _, .tomaPosesionNuevoGobierno => .plenitud
  | s, .causa _ => s

/-- Situación tras una secuencia de sucesos. -/
def Reglas.evolucion (r : Reglas) (s : SituacionGobierno) (ss : List Suceso) :
    SituacionGobierno :=
  ss.foldl r.pasoGobierno s

/-- ¿Hay Gobierno, en plenitud o en funciones? -/
def SituacionGobierno.hayGobierno : SituacionGobierno → Bool
  | .vacante => false
  | _ => true

/-- Continuidad, un paso: si el cesante continúa en funciones (art. 101.2),
ningún suceso deja al Estado sin Gobierno. -/
theorem pasoGobierno_continuidad (r : Reglas) (s : SituacionGobierno) (x : Suceso)
    (h : r.cesanteContinuaEnFunciones = true) (hs : s.hayGobierno = true) :
    (r.pasoGobierno s x).hayGobierno = true := by
  cases s <;> cases x <;> simp_all [Reglas.pasoGobierno, SituacionGobierno.hayGobierno]
  rename_i c
  cases hc : r.cesa c <;> rfl

/-- Continuidad: con el art. 101.2, siempre hay Gobierno, en plenitud o en
funciones, tras cualquier secuencia de ceses y tomas de posesión. -/
theorem continuidad (r : Reglas) (s : SituacionGobierno) (ss : List Suceso)
    (h : r.cesanteContinuaEnFunciones = true) (hs : s.hayGobierno = true) :
    (r.evolucion s ss).hayGobierno = true := by
  induction ss generalizing s with
  | nil => exact hs
  | cons x ss ih => exact ih (r.pasoGobierno s x) (pasoGobierno_continuidad r s x h hs)

/-- Art. 101.2: el Gobierno en funciones lo sigue siendo mientras no tome
posesión el nuevo. -/
theorem en_funciones_hasta_toma (r : Reglas) (ss : List Suceso)
    (h : ∀ x ∈ ss, x ≠ .tomaPosesionNuevoGobierno) :
    r.evolucion .enFunciones ss = .enFunciones := by
  induction ss with
  | nil => rfl
  | cons x ss ih =>
    have hx := h x (List.mem_cons_self ..)
    cases x with
    | tomaPosesionNuevoGobierno => exact absurd rfl hx
    | causa c =>
      exact ih (fun y hy => h y (List.mem_cons_of_mem _ hy))

/-- Art. 101.2: la toma de posesión del nuevo Gobierno pone fin a la
situación de funciones. -/
theorem toma_restablece (r : Reglas) (s : SituacionGobierno) :
    r.pasoGobierno s .tomaPosesionNuevoGobierno = .plenitud := by
  cases s <;> rfl

/-- Art. 101.1: un Gobierno en plenitud solo deja de estarlo por una causa de
cese de la lista. -/
theorem cese_exige_causa (r : Reglas) (x : Suceso)
    (h : r.pasoGobierno .plenitud x ≠ .plenitud) :
    ∃ c, x = .causa c ∧ r.cesa c = true := by
  cases x with
  | tomaPosesionNuevoGobierno => exact absurd rfl h
  | causa c =>
    refine ⟨c, rfl, ?_⟩
    cases hc : r.cesa c with
    | true => rfl
    | false => simp [Reglas.pasoGobierno, hc] at h

/-- Art. 101, texto vigente: las cuatro causas hacen cesar al Gobierno y lo
dejan en funciones. -/
theorem toda_causa_deja_en_funciones (c : CausaCese) :
    vigente.pasoGobierno .plenitud (.causa c) = .enFunciones := by
  cases c <;> decide

/-! ## Responsabilidad criminal (art. 102) -/

/-- Una acusación penal contra un miembro del Gobierno. -/
structure Acusacion where
  delito : Delito
  /-- El delito se imputa en el ejercicio de sus funciones. -/
  enEjercicioFunciones : Bool
  /-- Diputados que toman la iniciativa. -/
  firmantes : Nat
  /-- Votación del Congreso sobre la acusación; sus `miembros` son los del
  Congreso. -/
  votacion : Votacion
  deriving DecidableEq, Repr

/-- Art. 102.1: ¿es este el foro competente? -/
def Reglas.foroCompetente (r : Reglas) (f : Foro) : Bool := f == r.foroPenal

/-- Art. 102.2: ¿cae la acusación en el supuesto cualificado? -/
def Reglas.cualificada (r : Reglas) (a : Acusacion) : Bool :=
  r.delitosCualificados.contains a.delito &&
  (!r.cualificadoSoloEnFunciones || a.enEjercicioFunciones)

/-- Art. 102: supuesto del artículo en el que cae la acusación. -/
def Reglas.supuesto (r : Reglas) (a : Acusacion) : Supuesto102 :=
  if r.cualificada a then .cualificado else .comun

/-- Art. 102.2: `n` Diputados de un Congreso de `miembros` bastan para tomar
la iniciativa. -/
def Reglas.bastanParaAcusar (r : Reglas) (n miembros : Nat) : Bool :=
  r.fraccionIniciativaAcusacion.2 * n ≥ r.fraccionIniciativaAcusacion.1 * miembros

/-- Arts. 102.1, 102.2 y 79.1: ¿puede plantearse la acusación? La cualificada
exige la iniciativa de la fracción del Congreso y la aprobación por su
mayoría, en una votación coherente y con quórum (`quorum` es la fracción del
art. 79.1, que fija el Título III); la común no exige nada del Congreso en
este artículo.

INTERPRETACIÓN: "sólo podrá ser planteada por iniciativa de la cuarta parte"
se cuenta sobre los miembros de derecho del Congreso, como la mayoría
absoluta del mismo apartado. Se rechaza contarla sobre los presentes. -/
def Reglas.acusacionPlanteable (r : Reglas) (quorum : Nat × Nat) (a : Acusacion) : Bool :=
  !r.cualificada a ||
  (r.bastanParaAcusar a.firmantes a.votacion.miembros &&
    a.votacion.valida quorum && r.mayoriaAcusacion.alcanzada a.votacion)

/-- Art. 102.3: ¿cabe la prerrogativa real de gracia para lo que se exige en
esta acusación? -/
def Reglas.graciaAplicable (r : Reglas) (a : Acusacion) : Bool :=
  !r.supuestosSinGracia.contains (r.supuesto a)

/-- Texto vigente: 88 Diputados de 350 bastan para la iniciativa y 87 no. -/
example : vigente.bastanParaAcusar 88 350 = true ∧
    vigente.bastanParaAcusar 87 350 = false := by decide

/-- Art. 102.2: más firmantes nunca quitan la iniciativa, con cualesquiera
reglas. -/
theorem bastanParaAcusar_mono (r : Reglas) (n n' miembros : Nat) (h : n ≤ n')
    (hb : r.bastanParaAcusar n miembros = true) : r.bastanParaAcusar n' miembros = true := by
  simp only [Reglas.bastanParaAcusar, decide_eq_true_eq] at *
  exact Nat.le_trans hb (Nat.mul_le_mul_left _ h)

/-- Texto vigente: una acusación por traición o contra la seguridad del
Estado en el ejercicio de las funciones solo prospera con la cuarta parte en
la iniciativa y más de la mitad del Congreso a favor, en una votación
coherente y con quórum. -/
theorem acusacion_cualificada_vigente (q : Nat × Nat) (a : Acusacion)
    (hd : a.delito = .traicion ∨ a.delito = .contraSeguridadEstado)
    (hf : a.enEjercicioFunciones = true) (h : vigente.acusacionPlanteable q a = true) :
    4 * a.firmantes ≥ a.votacion.miembros ∧ a.votacion.valida q = true ∧
    2 * a.votacion.aFavor > a.votacion.miembros := by
  have hq : vigente.cualificada a = true := by
    rcases hd with hd | hd <;> simp [Reglas.cualificada, vigente, hd, hf]
  simp only [Reglas.acusacionPlanteable, hq, Bool.not_true, Bool.false_or,
    Bool.and_eq_true] at h
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  refine ⟨?_, h2, ?_⟩
  · simpa [Reglas.bastanParaAcusar, vigente] using h1
  · simpa [vigente] using h3

/-- Arts. 102.2 y 79.1, texto vigente: 200 votos a favor con 200 presentes
aprueban la acusación por traición; los mismos 200 votos con un solo presente
anotado no son una votación coherente y no la aprueban (antes la aprobaban). -/
example :
    vigente.acusacionPlanteable (1, 2) ⟨.traicion, true, 88, ⟨350, 200, 200, 0⟩⟩ = true ∧
    vigente.acusacionPlanteable (1, 2) ⟨.traicion, true, 88, ⟨350, 1, 200, 0⟩⟩ = false := by
  decide

/-- Art. 102.1, texto vigente: el foro es la Sala de lo Penal del Tribunal
Supremo, y ningún otro. -/
theorem foro_vigente (f : Foro) :
    vigente.foroCompetente f = true ↔ f = .salaPenalTribunalSupremo := by
  cases f <;> decide

/-- Texto vigente: fuera del ejercicio de las funciones, o por otro delito, la
acusación no necesita al Congreso. -/
theorem acusacion_comun_vigente (q : Nat × Nat) (a : Acusacion)
    (h : a.delito = .otro ∨ a.enEjercicioFunciones = false) :
    vigente.acusacionPlanteable q a = true := by
  rcases h with h | h <;> simp [Reglas.acusacionPlanteable, Reglas.cualificada, vigente, h]

/-- Art. 102.3, texto vigente: no cabe la gracia en ninguna acusación contra
un miembro del Gobierno. -/
theorem sin_gracia_vigente (a : Acusacion) : vigente.graciaAplicable a = false := by
  simp only [Reglas.graciaAplicable, Reglas.supuesto]
  split <;> decide

/-! ## Administración, seguridad y control (arts. 103–107) -/

/-- Art. 103.1: ¿es este un principio de actuación de la Administración? La
lista ("eficacia, jerarquía, descentralización, desconcentración y
coordinación") es cerrada y se evalúa. Queda fuera juzgar si una actuación
concreta es eficaz, objetiva o conforme a Derecho: eso es textura abierta. -/
def Reglas.esPrincipio (r : Reglas) (p : Principio) : Bool :=
  r.principiosAdministracion.contains p

/-- Art. 103.1: lo que el apartado exige de la Administración como dato:
servicio objetivo a los intereses generales, la lista completa de principios
y sometimiento pleno a la ley y al Derecho. -/
def Reglas.administracionSometida (r : Reglas) : Bool :=
  r.objetividad && r.sometimientoPlenoLeyYDerecho &&
  [Principio.eficacia, .jerarquia, .descentralizacion, .desconcentracion,
    .coordinacion].all r.esPrincipio

/-- Art. 103.3: ¿rige este principio el acceso a la función pública? -/
def Reglas.rigeAcceso (r : Reglas) (p : PrincipioAcceso) : Bool :=
  r.principiosAcceso.contains p

/-- Art. 104.1: ¿dependen las Fuerzas y Cuerpos de seguridad de este órgano?
La dependencia ("bajo la dependencia del Gobierno") y las dos misiones se
evalúan. Queda fuera juzgar si una actuación concreta protege los derechos o
garantiza la seguridad ciudadana. -/
def Reglas.seguridadDependeDe (r : Reglas) (o : Organo) : Bool :=
  o == r.dependenciaSeguridad

/-- Art. 104.1: ¿forma parte de su misión? -/
def Reglas.esMisionSeguridad (r : Reglas) (m : MisionSeguridad) : Bool :=
  r.misionSeguridad.contains m

/-- Art. 105.a): ¿es válida esta vía de audiencia? La de organizaciones y
asociaciones exige que la ley las reconozca. -/
def Reglas.audienciaValida (r : Reglas) (v : ViaAudiencia) (reconocidaPorLey : Bool) :
    Bool :=
  r.viasAudiencia.contains v &&
  match v with
  | .directa => true
  | .organizacionReconocida => reconocidaPorLey

/-- Art. 105.b): límites que cierran el acceso a un documento que afecta a
las materias dadas. -/
def Reglas.limitesQueCierran (r : Reglas) (afecta : List LimiteAcceso) : List LimiteAcceso :=
  afecta.filter r.limitesAcceso.contains

/-- Art. 105.b): el acceso a una parte de un archivo o registro procede si
esa parte no afecta a ninguna materia excluida. `afecta` son las materias a
las que afecta la parte que se pide. -/
def Reglas.accesoProcede (r : Reglas) (afecta : List LimiteAcceso) : Bool :=
  (r.limitesQueCierran afecta).isEmpty

/-- Art. 105.b): partes de un documento a las que procede el acceso. Cada
parte se da por las materias a las que afecta.

INTERPRETACIÓN: "salvo en lo que afecte" excluye del derecho solo lo
afectado: el límite cierra la parte que afecta a la materia y deja abierta
la que no. Se rechaza que una parte afectada cierre el documento entero, que
el texto no dice. Cómo se separan las partes queda a la ley. -/
def Reglas.partesAccesibles (r : Reglas) (partes : List (List LimiteAcceso)) :
    List (List LimiteAcceso) :=
  partes.filter r.accesoProcede

/-- Art. 105.b): ¿procede el acceso, total o parcial, al documento? -/
def Reglas.accesoParcialProcede (r : Reglas) (partes : List (List LimiteAcceso)) : Bool :=
  partes.any r.accesoProcede

/-- Art. 105.c): ¿debe el procedimiento dar audiencia al interesado? Solo
"cuando proceda", que el llamante indica. -/
def Reglas.audienciaDebida (r : Reglas) (procede : Bool) : Bool :=
  r.audienciaInteresado && procede

/-- Art. 106.1: ¿controla este órgano este objeto? -/
def Reglas.controla (r : Reglas) (o : Organo) (x : ObjetoControl) : Bool :=
  o == r.controlador && r.objetosControl.contains x

/-- Una lesión por la que un particular reclama (art. 106.2). -/
structure Lesion where
  /-- Lesión en alguno de sus bienes y derechos. -/
  enBienesODerechos : Bool
  /-- Se debe a fuerza mayor. -/
  fuerzaMayor : Bool
  /-- Es consecuencia del funcionamiento de los servicios públicos. -/
  porServiciosPublicos : Bool
  deriving DecidableEq, Repr

/-- Art. 106.2: la lesión da derecho a indemnización.

INTERPRETACIÓN: "funcionamiento de los servicios públicos" no distingue entre
funcionamiento normal y anormal, y el modelo tampoco. Se rechaza exigir
funcionamiento anormal, que el texto no pide aquí. -/
def Reglas.indemnizable (r : Reglas) (l : Lesion) : Bool :=
  l.enBienesODerechos &&
  !(r.fuerzaMayorExcluye && l.fuerzaMayor) &&
  (!r.exigeNexoServicios || l.porServiciosPublicos)

/-- Art. 107: ¿es este el supremo órgano consultivo de aquel?

INTERPRETACIÓN: el texto no hace sus dictámenes preceptivos ni vinculantes;
eso queda a la ley orgánica y no se modela. -/
def Reglas.esSupremoConsultivo (r : Reglas) (consultivo de : Organo) : Bool :=
  consultivo == r.supremoConsultivo && de == r.consultivoDe

/-- Art. 98.3, texto vigente: el mandato parlamentario es compatible con ser
miembro del Gobierno; cualquier otra función representativa no lo es. -/
theorem mandato_parlamentario_compatible :
    vigente.compatible [.mandatoParlamentario, .funcionPublicaDelCargo] = true ∧
    vigente.compatible [.mandatoParlamentario, .otraFuncionRepresentativa] = false := by
  decide

/-- Art. 98.3, texto vigente: ninguna actividad profesional o mercantil es
compatible, se acompañe de lo que se acompañe. -/
theorem profesional_incompatible (as : List Actividad)
    (h : .actividadProfesional ∈ as ∨ .actividadMercantil ∈ as) :
    vigente.compatible as = false := by
  rw [Bool.eq_false_iff]
  intro hc
  simp only [Reglas.compatible, List.all_eq_true] at hc
  rcases h with h | h <;> exact absurd (hc _ h) (by decide)

/-- Art. 98.3: un conjunto es compatible exactamente cuando no tiene
infracciones, con cualesquiera reglas. -/
theorem compatible_iff_sin_infracciones (r : Reglas) (as : List Actividad) :
    r.compatible as = true ↔ r.infracciones as = [] := by
  simp [Reglas.compatible, Reglas.infracciones, List.filter_eq_nil_iff]

/-- Art. 98.3: la unión de dos conjuntos es compatible si y solo si lo son
ambos. -/
theorem compatible_append (r : Reglas) (as bs : List Actividad) :
    r.compatible (as ++ bs) = (r.compatible as && r.compatible bs) := by
  simp [Reglas.compatible]

/-- Art. 98.1, texto vigente: un Presidente y un Ministro forman Gobierno; sin
Presidente, con dos, o con "demás miembros" que ninguna ley establece, no. -/
theorem composicion_vigente :
    vigente.composicionValida ⟨1, 0, 1, 0, false⟩ = true ∧
    vigente.composicionValida ⟨1, 3, 22, 0, false⟩ = true ∧
    vigente.composicionValida ⟨0, 1, 5, 0, false⟩ = false ∧
    vigente.composicionValida ⟨2, 0, 5, 0, false⟩ = false ∧
    vigente.composicionValida ⟨1, 0, 5, 2, false⟩ = false ∧
    vigente.composicionValida ⟨1, 0, 5, 2, true⟩ = true := by decide

/-- Art. 100, texto vigente: sin propuesta del Presidente del Gobierno no hay
nombramiento ni separación válidos. -/
theorem sin_propuesta_no_hay_acto (a : ActoMiembro)
    (h : a.propuestoPor ≠ some .presidenteGobierno) :
    vigente.actoMiembroValido a = false := by
  simp [Reglas.actoMiembroValido, vigente, h]

/-- Art. 100, texto vigente: el Rey nombra a un Ministro a propuesta del
Presidente; el art. 100 no sirve para nombrar al Presidente. -/
example :
    vigente.actoMiembroValido ⟨.ministro, .rey, some .presidenteGobierno⟩ = true ∧
    vigente.actoMiembroValido ⟨.presidente, .rey, some .presidenteGobierno⟩ = false ∧
    vigente.actoMiembroValido ⟨.ministro, .presidenteGobierno, some .presidenteGobierno⟩
      = false := by decide

/-- Art. 105.b), texto vigente: cada uno de los tres límites cierra el acceso,
y sin ninguno el acceso procede. -/
theorem acceso_vigente (l : LimiteAcceso) :
    vigente.accesoProcede [l] = false ∧ vigente.accesoProcede [] = true := by
  cases l <;> decide

/-- Art. 105.b), texto vigente: un documento con una parte que afecta a la
intimidad y otra que no afecta a nada no se cierra entero (antes sí): se
accede a la segunda parte. -/
example :
    vigente.partesAccesibles [[.intimidadPersonas], []] = [[]] ∧
    vigente.accesoParcialProcede [[.intimidadPersonas], []] = true ∧
    vigente.accesoParcialProcede [[.intimidadPersonas], [.averiguacionDelitos]] = false := by
  decide

/-- Art. 105.b): una parte que no afecta a ninguna materia es accesible con
cualesquiera reglas, afecten a lo que afecten las demás partes. -/
theorem parte_no_afectada_accesible (r : Reglas) (antes despues : List (List LimiteAcceso)) :
    [] ∈ r.partesAccesibles (antes ++ [] :: despues) := by
  simp [Reglas.partesAccesibles, Reglas.accesoProcede, Reglas.limitesQueCierran]

/-- Art. 105.b): si el acceso procede para un conjunto de materias, procede
para cualquier parte de él. -/
theorem accesoProcede_sublista (r : Reglas) (as bs : List LimiteAcceso)
    (h : r.accesoProcede (as ++ bs) = true) : r.accesoProcede as = true := by
  simp only [Reglas.accesoProcede, Reglas.limitesQueCierran, List.isEmpty_iff,
    List.filter_eq_nil_iff] at *
  exact fun a ha => h a (List.mem_append_left _ ha)

/-- Art. 106.2, texto vigente: la fuerza mayor excluye siempre la
indemnización, y sin nexo con los servicios públicos tampoco la hay. -/
theorem indemnizable_vigente (l : Lesion) :
    vigente.indemnizable l = true ↔
      l.enBienesODerechos = true ∧ l.fuerzaMayor = false ∧
      l.porServiciosPublicos = true := by
  rcases l with ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> decide

/-- Arts. 104.2 y 107, texto vigente: las dos reservas de ley orgánica del
Título; una ley ordinaria no las satisface. -/
theorem reservas_organicas :
    vigente.normaReservada (art 104 2) = some .leyOrganica ∧
    vigente.normaReservada (art 107) = some .leyOrganica ∧
    vigente.respetaReserva (art 104 2) .leyOrdinaria = false ∧
    vigente.respetaReserva (art 107) .leyOrdinaria = false ∧
    vigente.respetaReserva (art 103 3) .leyOrdinaria = true ∧
    vigente.respetaReserva (art 103 3) .reglamento = false := by decide

/-! ## Comparación de mayorías -/

/-- `implica m m'`: toda votación coherente de un órgano no vacío que alcanza
`m` alcanza `m'`. Extiende `Mayoria.exigeAlMenos` al caso en que `m'` es la
mayoría simple. Comparación sintáctica: suficiente, no necesaria. -/
def implica (m m' : Mayoria) : Bool :=
  m == m' || m.exigeAlMenos m' ||
  (m' == .simple && (m == .absoluta || m.exigeAlMenos .absoluta))

theorem alcanzada_of_implica {m m' : Mayoria} {v : Votacion} (hm : v.miembros > 0)
    (hc : v.coherente) (h : implica m m' = true) (hv : m.alcanzada v = true) :
    m'.alcanzada v = true := by
  simp only [implica, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  rcases h with (h | h) | ⟨h1, h2⟩
  · exact h ▸ hv
  · exact Mayoria.alcanzada_of_exigeAlMenos hm h hv
  · subst h1
    rcases h2 with h2 | h2
    · exact Mayoria.simple_of_absoluta hc (h2 ▸ hv)
    · exact Mayoria.simple_of_absoluta hc (Mayoria.alcanzada_of_exigeAlMenos hm h2 hv)

/-- Una mayoría que cualquier órgano no vacío puede reunir si todos votan a
favor. -/
def siempreAlcanzable : Mayoria → Bool
  | .simple => true
  | .absoluta => true
  | .fraccion num den => decide (den > 0 ∧ num ≤ den)

/-- Art. 99.3: si la mayoría de la primera votación implica la de la segunda,
quien habría sido investido en la primera con un resultado lo sería también
en la segunda con el mismo resultado. La segunda vuelta nunca es más difícil. -/
theorem segunda_no_mas_dificil (r : Reglas) (v : Votacion)
    (h : implica r.mayoriaPrimera r.mayoriaSegunda = true) (hm : v.miembros > 0)
    (hc : v.coherente) (hv : r.mayoriaPrimera.alcanzada v = true) :
    r.mayoriaSegunda.alcanzada v = true :=
  alcanzada_of_implica hm hc h hv

/-- Art. 102.2: si la mayoría de aprobación implica la fracción de la
iniciativa, los votos que aprueban la acusación bastarían para iniciarla: la
iniciativa nunca es el requisito más exigente. -/
theorem aprobacion_basta_para_iniciativa (r : Reglas) (v : Votacion)
    (h : implica r.mayoriaAcusacion
      (.fraccion r.fraccionIniciativaAcusacion.1 r.fraccionIniciativaAcusacion.2) = true)
    (hm : v.miembros > 0) (hc : v.coherente) (hv : r.mayoriaAcusacion.alcanzada v = true) :
    r.bastanParaAcusar v.aFavor v.miembros = true := by
  have := alcanzada_of_implica hm hc h hv
  simpa [Reglas.bastanParaAcusar] using this

/-! ## Invariantes -/

/-- Propiedades del Título IV que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "gobierno_con_presidente_unico"
    descripcion := "El Gobierno tiene siempre un Presidente, y solo uno, que lo dirige."
    articulos := [art 98 1, art 98 2]
    vale := fun r => r.clasesNecesarias.contains r.dirigeAccion &&
      r.clasesUnipersonales.contains r.dirigeAccion &&
      r.composicionValida ⟨1, 0, 1, 0, false⟩ &&
      !r.composicionValida ⟨0, 0, 1, 0, false⟩ &&
      !r.composicionValida ⟨2, 0, 1, 0, false⟩ },
  { nombre := "demas_miembros_solo_por_ley"
    descripcion := "Los miembros no nombrados por el texto exigen una ley que los establezca."
    articulos := [art 98 1]
    vale := fun r => !r.composicionValida ⟨1, 0, 1, 1, false⟩ &&
      (r.normaReservada (art 98 1)).isSome },
  { nombre := "mandato_parlamentario_compatible"
    descripcion := "El mandato parlamentario es compatible con ser miembro del Gobierno; la actividad profesional o mercantil no."
    articulos := [art 98 3]
    vale := fun r => r.compatible [.mandatoParlamentario, .funcionPublicaDelCargo] &&
      !r.actividadCompatible .actividadProfesional &&
      !r.actividadCompatible .actividadMercantil },
  { nombre := "propuesta_regia_con_consulta"
    descripcion := "El candidato lo propone el Rey, previa consulta y a través del Presidente del Congreso."
    articulos := [art 99 1]
    vale := fun r => r.propuestaValida ⟨0, .rey, true, true⟩ &&
      !r.propuestaValida ⟨0, .rey, false, true⟩ &&
      !r.propuestaValida ⟨0, .rey, true, false⟩ },
  { nombre := "investidura_exige_apertura"
    descripcion := "La investidura se abre tras cada renovación del Congreso y no sin supuesto que la abra."
    articulos := [art 99 1]
    -- La fracción de quórum es indiferente aquí: no hay votaciones.
    vale := fun r => r.abre .renovacionCongreso &&
      (r.paso (0, 1) .inicial ⟨0, .propuesta ⟨0, r.proponeCandidato, true, true⟩⟩).fase
        == .cerrado },
  { nombre := "investidura_con_quorum"
    descripcion := "Solo inviste una votación de la Cámara de la investidura, coherente y con quórum."
    articulos := [art 99 2, art 99 3]
    -- Con todos los miembros a favor y un solo presente anotado, la votación
    -- alcanza cualquier mayoría pero no es coherente con ninguna fracción.
    vale := fun r =>
      (r.paso (0, 1) ⟨.expuesto 0, none⟩
        ⟨0, .votacion r.camaraInvestidura ⟨2, 1, 2, 0⟩⟩).fase == .expuesto 0 &&
      (r.paso (0, 1) ⟨.pendienteSegunda 0 0, some 0⟩
        ⟨horasDe r.esperaSegunda, .votacion r.camaraInvestidura ⟨2, 1, 2, 0⟩⟩).fase
        == .pendienteSegunda 0 0 },
  { nombre := "segunda_no_mas_dificil"
    descripcion := "La mayoría de la primera votación de investidura implica la de la segunda."
    articulos := [art 99 3]
    vale := fun r => implica r.mayoriaPrimera r.mayoriaSegunda },
  { nombre := "investidura_alcanzable"
    descripcion := "Las mayorías de investidura puede reunirlas el Congreso."
    articulos := [art 99 3]
    vale := fun r => siempreAlcanzable r.mayoriaPrimera &&
      siempreAlcanzable r.mayoriaSegunda },
  { nombre := "segunda_dentro_del_plazo"
    descripcion := "La segunda votación cabe dentro del plazo de disolución, que no es nulo."
    articulos := [art 99 3, art 99 5]
    vale := fun r => decide (0 < horasDe r.esperaSegunda) &&
      decide (horasDe r.esperaSegunda < horasDe r.plazoDisolucion) },
  { nombre := "investidura_sin_bloqueo"
    descripcion := "Fracasada la investidura, vencido el plazo se disuelven las Cámaras y se convocan elecciones, salvo mientras la disolución esté vedada."
    articulos := [art 99 4, art 99 5]
    -- La fracción de quórum es indiferente aquí: no hay votaciones.
    vale := fun r => r.sucesivasPropuestas && r.disolucion.convocaElecciones &&
      r.disolucion.camaras.contains r.camaraInvestidura &&
      (r.ejecuta (0, 1) ⟨.sinCandidato, some 0⟩ [
        ⟨horasDe r.plazoDisolucion, .espera⟩,
        ⟨horasDe r.plazoDisolucion, .disolucion false⟩]).fase == .disuelto &&
      (r.ejecuta (0, 1) ⟨.sinCandidato, some 0⟩ [
        ⟨horasDe r.plazoDisolucion, .espera⟩,
        ⟨horasDe r.plazoDisolucion, .disolucion true⟩]).fase == .disolucionPendiente },
  { nombre := "miembros_a_propuesta_del_presidente"
    descripcion := "Los demás miembros los nombra y separa el Rey a propuesta del Presidente."
    articulos := [art 100, art 98 2]
    vale := fun r => r.actoMiembroValido ⟨.ministro, .rey, some .presidenteGobierno⟩ &&
      !r.actoMiembroValido ⟨.ministro, .rey, none⟩ },
  { nombre := "continuidad_del_gobierno"
    descripcion := "Toda causa de cese deja un Gobierno en funciones: nunca hay vacío."
    articulos := [art 101 1, art 101 2]
    vale := fun r => r.cesanteContinuaEnFunciones &&
      [CausaCese.eleccionesGenerales, .perdidaConfianza, .dimisionPresidente,
        .fallecimientoPresidente].all fun c =>
        r.pasoGobierno .plenitud (.causa c) == .enFunciones },
  { nombre := "acusacion_coherente"
    descripcion := "La iniciativa de la acusación no pide más que su aprobación, y ambas son alcanzables."
    articulos := [art 102 2]
    vale := fun r => implica r.mayoriaAcusacion
        (.fraccion r.fraccionIniciativaAcusacion.1 r.fraccionIniciativaAcusacion.2) &&
      siempreAlcanzable r.mayoriaAcusacion &&
      siempreAlcanzable
        (.fraccion r.fraccionIniciativaAcusacion.1 r.fraccionIniciativaAcusacion.2) },
  { nombre := "sin_gracia_en_art_102"
    descripcion := "La prerrogativa de gracia no alcanza a ningún supuesto del art. 102."
    articulos := [art 102 1, art 102 2, art 102 3]
    vale := fun r => r.supuestosSinGracia.contains .comun &&
      r.supuestosSinGracia.contains .cualificado },
  { nombre := "reservas_de_ley_organica"
    descripcion := "Fuerzas y Cuerpos de seguridad y Consejo de Estado se regulan por ley orgánica."
    articulos := [art 104 2, art 107]
    vale := fun r => r.normaReservada (art 104 2) == some .leyOrganica &&
      r.normaReservada (art 107) == some .leyOrganica },
  { nombre := "fuerza_mayor_no_indemniza"
    descripcion := "La fuerza mayor excluye la indemnización; la lesión por los servicios públicos la genera."
    articulos := [art 106 2]
    vale := fun r => !r.indemnizable ⟨true, true, true⟩ &&
      r.indemnizable ⟨true, false, true⟩ && !r.indemnizable ⟨true, false, false⟩ },
  { nombre := "control_judicial_del_reglamento"
    descripcion := "La potestad reglamentaria que el art. 97 da al Gobierno la controlan los Tribunales."
    articulos := [art 97, art 106 1]
    vale := fun r => !r.competeAlGobierno .potestadReglamentaria ||
      r.controla .juecesYTribunales .potestadReglamentaria },
  { nombre := "administracion_sometida_a_derecho"
    descripcion := "La Administración sirve con objetividad, conforme a los cinco principios y con sometimiento pleno a la ley y al Derecho."
    articulos := [art 103 1]
    vale := fun r => r.administracionSometida },
  { nombre := "seguridad_bajo_el_gobierno"
    descripcion := "Las Fuerzas y Cuerpos de seguridad dependen del Gobierno y tienen sus dos misiones."
    articulos := [art 104 1]
    vale := fun r => r.seguridadDependeDe .gobierno &&
      r.esMisionSeguridad .protegerLibreEjercicioDerechos &&
      r.esMisionSeguridad .garantizarSeguridadCiudadana }
]

/-- El texto vigente cumple todos los invariantes del Título IV. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 97, .formalizado [``Reglas.competeAlGobierno, ``Reglas.reglamentoSujetoA]⟩,
  ⟨art 98 1, .formalizado [``Reglas.composicionValida, ``Reglas.claseAdmitida]⟩,
  ⟨art 98 2, .formalizado [``Reglas.dirige, ``Reglas.responsabilidadDirectaMiembros]⟩,
  ⟨art 98 3, .formalizado [``Reglas.compatible, ``Reglas.infracciones]⟩,
  ⟨art 98 4, .formalizado [``Reglas.normaReservada, ``Reglas.respetaReserva]⟩,
  ⟨art 99 1, .formalizado [``Reglas.abre, ``Reglas.propuestaValida, ``Reglas.paso]⟩,
  ⟨art 99 2, .formalizado [``Reglas.exposicionPrograma, ``Reglas.paso]⟩,
  ⟨art 99 3, .formalizado [``Reglas.votacionCuenta, ``Reglas.paso,
    ``Reglas.nombramiento]⟩,
  ⟨art 99 4, .formalizado [``Reglas.sucesivasPropuestas, ``Reglas.paso]⟩,
  ⟨art 99 5, .formalizado [``Reglas.vencido, ``Reglas.paso,
    ``Reglas.consecuenciaDisolucion]⟩,
  ⟨art 100, .formalizado [``Reglas.actoMiembroValido]⟩,
  ⟨art 101 1, .formalizado [``Reglas.cesa, ``Reglas.pasoGobierno]⟩,
  ⟨art 101 2, .formalizado [``Reglas.pasoGobierno, ``continuidad]⟩,
  ⟨art 102 1, .formalizado [``Reglas.foroCompetente]⟩,
  ⟨art 102 2, .formalizado [``Reglas.cualificada, ``Reglas.bastanParaAcusar,
    ``Reglas.acusacionPlanteable]⟩,
  ⟨art 102 3, .formalizado [``Reglas.graciaAplicable]⟩,
  -- Art. 103.1: se evalúan la lista de principios, la objetividad y el
  -- sometimiento pleno; queda fuera juzgar una actuación concreta.
  ⟨art 103 1, .formalizado [``Reglas.esPrincipio, ``Reglas.administracionSometida]⟩,
  ⟨art 103 2, .formalizado [``Reglas.normaReservada, ``Reglas.respetaReserva]⟩,
  ⟨art 103 3, .formalizado [``Reglas.rigeAcceso, ``Reglas.respetaReserva]⟩,
  -- Art. 104.1: se evalúan la dependencia y las dos misiones; queda fuera
  -- juzgar si una actuación concreta las cumple.
  ⟨art 104 1, .formalizado [``Reglas.seguridadDependeDe, ``Reglas.esMisionSeguridad]⟩,
  ⟨art 104 2, .formalizado [``Reglas.normaReservada, ``Reglas.respetaReserva]⟩,
  ⟨art 105, .formalizado [``Reglas.audienciaValida, ``Reglas.accesoProcede,
    ``Reglas.partesAccesibles, ``Reglas.audienciaDebida, ``Reglas.respetaReserva]⟩,
  ⟨art 106 1, .formalizado [``Reglas.controla]⟩,
  ⟨art 106 2, .formalizado [``Reglas.indemnizable, ``Reglas.respetaReserva]⟩,
  ⟨art 107, .formalizado [``Reglas.esSupremoConsultivo, ``Reglas.respetaReserva]⟩
]

#guard coberturaCompleta (articulos 97 107) cobertura

end CE78.TituloIV
