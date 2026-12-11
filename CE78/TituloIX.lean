import CE78.Cobertura

/-!
# Título IX. Del Tribunal Constitucional (arts. 159–165)

Composición, requisitos, mandato y renovación del Tribunal Constitucional;
su Presidente; competencias; la impugnación del art. 161.2 como máquina de
estados con plazo; legitimación para los recursos; cuestión de
inconstitucionalidad y efectos de las sentencias.

Sigue la forma de `CE78.TituloX`: `Reglas`, `vigente`, funciones sobre
`Reglas`, teoremas, `invariantes` y `cobertura`.
-/

namespace CE78.TituloIX

/-! ## Tipos -/

/-- Art. 159.1: quién propone a un miembro del Tribunal. -/
inductive Proponente where
  | congreso | senado | gobierno | consejoGeneralPoderJudicial
  deriving DecidableEq, Repr

/-- El órgano que corresponde a cada proponente. -/
def Proponente.organo : Proponente → Organo
  | .congreso => .congreso
  | .senado => .senado
  | .gobierno => .gobierno
  | .consejoGeneralPoderJudicial => .consejoGeneralPoderJudicial

/-- Art. 159.2: categoría profesional de un candidato. `otra` es cualquiera
que el art. 159.2 no nombra. -/
inductive Categoria where
  | magistrado | fiscal | profesorDeUniversidad | funcionarioPublico | abogado | otra
  deriving DecidableEq, Repr

/-- Art. 159.4: actividades cuya compatibilidad con la condición de miembro
se pregunta. -/
inductive Actividad where
  | mandatoRepresentativo
  | cargoPolitico
  | cargoAdministrativo
  | funcionDirectivaEnPartido
  | funcionDirectivaEnSindicato
  | empleoEnPartido
  | empleoEnSindicato
  | carreraJudicial
  | carreraFiscal
  | actividadProfesional
  | actividadMercantil
  /-- Mera afiliación, sin funciones directivas ni empleo. -/
  | afiliacionAPartido
  /-- Mera afiliación, sin funciones directivas ni empleo. -/
  | afiliacionASindicato
  /-- Cualquier otra actividad; se indica si es incompatible para los
  miembros del poder judicial (dato del Título VI y de su ley). -/
  | otra (incompatibleParaPoderJudicial : Bool)
  deriving DecidableEq, Repr

/-- Art. 161.1 a), b) y c): competencias que la Constitución enumera. -/
inductive Tasada where
  | recursoDeInconstitucionalidad | recursoDeAmparo | conflictoDeCompetencia
  deriving DecidableEq, Repr

/-- Art. 161.1: una competencia que se pretende del Tribunal. -/
inductive Competencia where
  /-- Letras a), b) y c). -/
  | tasada (t : Tasada)
  /-- Letra d): materia atribuida por una norma de la clase indicada. -/
  | atribuida (por : Norma)
  deriving DecidableEq, Repr

/-- Art. 161.1 c): partes de un conflicto de competencia. -/
inductive Ente where
  | estado
  | comunidad (id : Nat)
  deriving DecidableEq, Repr

/-- Art. 162.1: recursos cuya legitimación fija la Constitución. -/
inductive Recurso where
  | inconstitucionalidad | amparo
  deriving DecidableEq, Repr

/-- Art. 162.1: quien pretende interponer un recurso. -/
inductive Recurrente where
  | organo (o : Organo)
  /-- Un grupo de `n` Diputados. -/
  | diputados (n : Nat)
  /-- Un grupo de `n` Senadores. -/
  | senadores (n : Nat)
  /-- Persona natural o jurídica; se indica si invoca un interés legítimo. -/
  | persona (invocaInteresLegitimo : Bool)
  deriving DecidableEq, Repr

/-- Art. 165: materias reservadas a la ley orgánica del Tribunal. -/
inductive MateriaOrganica where
  | funcionamiento | estatutoDeMiembros | procedimiento | condicionesDeAcciones
  /-- Art. 162.2: legitimación en los demás casos. -/
  | legitimacionEnLosDemasCasos
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Título IX como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Art. 159.1: número de miembros. -/
  miembros : Nat
  /-- Art. 159.1: quién los nombra. -/
  nombra : Organo
  /-- Art. 159.1: miembros a propuesta del Congreso. -/
  cuotaCongreso : Nat
  /-- Art. 159.1: miembros a propuesta del Senado. -/
  cuotaSenado : Nat
  /-- Art. 159.1: miembros a propuesta del Gobierno. -/
  cuotaGobierno : Nat
  /-- Art. 159.1: miembros a propuesta del Consejo General del Poder
  Judicial. -/
  cuotaConsejo : Nat
  /-- Art. 159.1: proponentes que deben acordar la propuesta por mayoría
  cualificada. -/
  proponentesConMayoria : List Proponente
  /-- Art. 159.1: esa mayoría. -/
  mayoriaPropuesta : Mayoria
  /-- Art. 159.2: categorías entre las que se nombra. -/
  categorias : List Categoria
  /-- Art. 159.2: años de ejercicio profesional que hay que superar ("más de
  quince"). -/
  aniosEjercicio : Nat
  /-- Art. 159.3: duración del mandato. -/
  mandato : Plazo
  /-- Art. 159.3: partes en que se divide el Tribunal para renovarse
  ("terceras partes"). -/
  partesRenovacion : Nat
  /-- Art. 159.3: cada cuánto se renueva una parte. -/
  periodoRenovacion : Plazo
  /-- Art. 159.4: actividades incompatibles que el texto enumera. -/
  incompatibilidades : List Actividad
  /-- Art. 159.4: en lo demás, rigen las incompatibilidades de los miembros
  del poder judicial. -/
  remiteAlPoderJudicial : Bool
  /-- Art. 159.5: independientes en el ejercicio de su mandato. -/
  independientes : Bool
  /-- Art. 159.5: inamovibles en el ejercicio de su mandato. -/
  inamovibles : Bool
  /-- Art. 160: quién nombra al Presidente. -/
  nombraPresidente : Organo
  /-- Art. 160: quién lo propone (el propio Tribunal, en pleno). -/
  proponePresidente : Organo
  /-- Art. 160: duración de la presidencia. -/
  mandatoPresidente : Plazo
  /-- Art. 161.1 a), b) y c): competencias enumeradas. -/
  competencias : List Tasada
  /-- Arts. 161.1 a) y 163: clases de norma con rango o fuerza de ley. -/
  normasConFuerzaDeLey : List Norma
  /-- Art. 161.1 a): las sentencias que aplicaron la norma declarada
  inconstitucional conservan el valor de cosa juzgada. -/
  cosaJuzgadaResiste : Bool
  /-- Art. 161.1 b): precepto que delimita los derechos amparables. -/
  remisionAmparo : Ref
  /-- Art. 161.1 c): cabe conflicto entre el Estado y una Comunidad. -/
  conflictoEstadoComunidad : Bool
  /-- Art. 161.1 c): cabe conflicto de las Comunidades entre sí. -/
  conflictoEntreComunidades : Bool
  /-- Art. 161.1 d): clases de norma que pueden atribuirle otras materias. -/
  normasAtributivas : List Norma
  /-- Art. 161.2: quién puede impugnar disposiciones y resoluciones
  autonómicas. -/
  impugnantes : List Organo
  /-- Art. 161.2: la impugnación suspende la disposición recurrida. -/
  suspensionAutomatica : Bool
  /-- Art. 161.2: plazo máximo para ratificar o levantar la suspensión. -/
  plazoSuspension : Plazo
  /-- Art. 162.1 a): órganos legitimados para el recurso de
  inconstitucionalidad. -/
  organosInconstitucionalidad : List Organo
  /-- Art. 162.1 a): Diputados necesarios. -/
  diputadosRecurso : Nat
  /-- Art. 162.1 a): Senadores necesarios. -/
  senadoresRecurso : Nat
  /-- Art. 162.1 b): órganos legitimados para el recurso de amparo. -/
  organosAmparo : List Organo
  /-- Art. 162.1 b): toda persona que invoque un interés legítimo puede
  recurrir en amparo. -/
  amparoPorInteresLegitimo : Bool
  /-- Art. 162.1 a): cualquier persona puede interponer el recurso de
  inconstitucionalidad. El texto no la nombra entre los legitimados. -/
  accionPopularInconstitucionalidad : Bool
  /-- Art. 162.1 b): los grupos de Diputados o Senadores que alcanzan el número
  de la letra a) pueden, como tales, recurrir en amparo. El texto no los nombra
  en la letra b). -/
  amparoDeGruposParlamentarios : Bool
  /-- Art. 163: la cuestión de inconstitucionalidad puede tener efectos
  suspensivos. -/
  cuestionSuspensiva : Bool
  /-- Art. 164.1: las sentencias se publican en el Boletín Oficial del
  Estado. -/
  publicacionEnBoletin : Bool
  /-- Art. 164.1: con los votos particulares, si los hay. -/
  publicaVotosParticulares : Bool
  /-- Art. 164.1: días desde la publicación hasta el valor de cosa juzgada
  ("a partir del día siguiente"). -/
  diasHastaCosaJuzgada : Nat
  /-- Art. 164.1: cabe recurso contra las sentencias. -/
  cabeRecurso : Bool
  /-- Art. 164.1: las que declaran la inconstitucionalidad de una ley tienen
  efectos frente a todos. -/
  frenteATodosInconstitucionalidad : Bool
  /-- Art. 164.1: también todas las que no se limitan a la estimación
  subjetiva de un derecho. -/
  frenteATodosNoSubjetivas : Bool
  /-- Art. 164.2: salvo que el fallo disponga otra cosa, subsiste la parte no
  afectada. -/
  subsistenciaPorDefecto : Bool
  /-- Arts. 162.2 y 165: materias reservadas a ley orgánica. -/
  materiasOrganicas : List MateriaOrganica
  deriving Repr

/-- El Título IX en vigor.

INTERPRETACIÓN (art. 159.1): "con idéntica mayoría" da al Senado los mismos
tres quintos de sus miembros que al Congreso. Gobierno y Consejo General del
Poder Judicial proponen sin mayoría fijada por la Constitución. Se rechaza
extender los tres quintos a la propuesta del Consejo, que solo exige su ley
orgánica.

INTERPRETACIÓN (art. 159.4, afiliación): el primer párrafo regula la relación
con partidos y sindicatos y la limita a "funciones directivas" y "empleo al
servicio de los mismos"; "en lo demás" remite al poder judicial solo para lo
que ese párrafo no regula. La mera afiliación queda, por tanto, fuera de la
lista. Se rechaza importar por la remisión la prohibición de pertenecer a
partidos o sindicatos del art. 127.1.

INTERPRETACIÓN (art. 161.1 a): "leyes y disposiciones normativas con fuerza
de ley" son las leyes orgánicas, ordinarias y autonómicas, los Estatutos de
Autonomía, los decretos-leyes y los decretos legislativos. Se rechaza incluir
aquí los tratados y los reglamentos parlamentarios, que el texto no llama
leyes ni les atribuye fuerza de ley; su control llega por la letra d), que
deja a la ley orgánica atribuir "las demás materias". La lectura alternativa
es la del art. 27.2 de la Ley Orgánica 2/1979, del Tribunal Constitucional,
que declara susceptibles de declaración de inconstitucionalidad los tratados
internacionales y los Reglamentos de las Cámaras y de las Cortes Generales, y
tiene apoyo en que esas normas no se subordinan a la ley. Se rechaza como
lectura del texto constitucional porque esa ley no lo es. El dato es
`normasConFuerzaDeLey`: la lectura alternativa es añadirle `.tratado` y
`.reglamentoParlamentario`, y `fuerzaDeLey` la evalúa sin más cambios.

INTERPRETACIÓN (arts. 161.1 a y 163): "fuerza de ley" (161.1 a, 164.1) y
"rango de ley" (161.1 a, 163) designan el mismo conjunto de normas. Se
rechaza dar a la cuestión del art. 163 un objeto distinto del recurso.

INTERPRETACIÓN (art. 162.1 a): "en su caso, las Asambleas" legitima a las
Asambleas de las Comunidades que las tengan. Se rechaza leer "en su caso"
como legitimación subsidiaria respecto del órgano ejecutivo.

INTERPRETACIÓN (art. 164.1): "a partir del día siguiente de su publicación"
da un día como dato. -/
def vigente : Reglas where
  miembros := 12
  nombra := .rey
  cuotaCongreso := 4
  cuotaSenado := 4
  cuotaGobierno := 2
  cuotaConsejo := 2
  proponentesConMayoria := [.congreso, .senado]
  mayoriaPropuesta := .tresQuintos
  categorias := [.magistrado, .fiscal, .profesorDeUniversidad, .funcionarioPublico, .abogado]
  aniosEjercicio := 15
  mandato := anios 9
  partesRenovacion := 3
  periodoRenovacion := anios 3
  incompatibilidades := [.mandatoRepresentativo, .cargoPolitico, .cargoAdministrativo,
    .funcionDirectivaEnPartido, .funcionDirectivaEnSindicato, .empleoEnPartido,
    .empleoEnSindicato, .carreraJudicial, .carreraFiscal, .actividadProfesional,
    .actividadMercantil]
  remiteAlPoderJudicial := true
  independientes := true
  inamovibles := true
  nombraPresidente := .rey
  proponePresidente := .tribunalConstitucional
  mandatoPresidente := anios 3
  competencias := [.recursoDeInconstitucionalidad, .recursoDeAmparo, .conflictoDeCompetencia]
  normasConFuerzaDeLey := [.leyOrganica, .leyOrdinaria, .decretoLey, .decretoLegislativo,
    .estatutoAutonomia, .leyAutonomica]
  cosaJuzgadaResiste := true
  remisionAmparo := art 53 2
  conflictoEstadoComunidad := true
  conflictoEntreComunidades := true
  normasAtributivas := [.constitucion, .leyOrganica]
  impugnantes := [.gobierno]
  suspensionAutomatica := true
  plazoSuspension := meses 5
  organosInconstitucionalidad :=
    [.presidenteGobierno, .defensorDelPueblo, .gobiernoAutonomico, .asambleaAutonomica]
  diputadosRecurso := 50
  senadoresRecurso := 50
  organosAmparo := [.defensorDelPueblo, .ministerioFiscal]
  amparoPorInteresLegitimo := true
  accionPopularInconstitucionalidad := false
  amparoDeGruposParlamentarios := false
  cuestionSuspensiva := false
  publicacionEnBoletin := true
  publicaVotosParticulares := true
  diasHastaCosaJuzgada := 1
  cabeRecurso := false
  frenteATodosInconstitucionalidad := true
  frenteATodosNoSubjetivas := true
  subsistenciaPorDefecto := true
  materiasOrganicas := [.funcionamiento, .estatutoDeMiembros, .procedimiento,
    .condicionesDeAcciones, .legitimacionEnLosDemasCasos]

/-! ## Composición (arts. 159.1 y 159.2) -/

/-- Art. 159.1: miembros que propone cada órgano. -/
def Reglas.cuota (r : Reglas) : Proponente → Nat
  | .congreso => r.cuotaCongreso
  | .senado => r.cuotaSenado
  | .gobierno => r.cuotaGobierno
  | .consejoGeneralPoderJudicial => r.cuotaConsejo

/-- Art. 159.1: las cuotas suman el número de miembros. -/
def Reglas.cuotasCuadran (r : Reglas) : Bool :=
  r.cuotaCongreso + r.cuotaSenado + r.cuotaGobierno + r.cuotaConsejo == r.miembros

/-- Un candidato a miembro del Tribunal. -/
structure Candidato where
  proponente : Proponente
  categoria : Categoria
  /-- Es jurista de reconocida competencia. -/
  juristaDeReconocidaCompetencia : Bool
  /-- Años de ejercicio profesional. -/
  aniosEjercicio : Nat
  /-- Votación del órgano proponente, si la hubo. -/
  votacion : Option Votacion := none
  deriving DecidableEq, Repr

/-- Art. 159.2: el candidato pertenece a una de las categorías, es jurista de
reconocida competencia y supera los años de ejercicio exigidos.

INTERPRETACIÓN: "más de quince años" es estrictamente más. Se rechaza leerlo
como "al menos quince". -/
def Reglas.reuneRequisitos (r : Reglas) (c : Candidato) : Bool :=
  r.categorias.contains c.categoria && c.juristaDeReconocidaCompetencia &&
  decide (c.aniosEjercicio > r.aniosEjercicio)

/-- Art. 159.1: si el proponente es una Cámara, la propuesta reunió la
mayoría exigida. -/
def Reglas.propuestaValida (r : Reglas) (c : Candidato) : Bool :=
  if r.proponentesConMayoria.contains c.proponente then
    match c.votacion with
    | some v => r.mayoriaPropuesta.alcanzada v
    | none => false
  else true

/-- Arts. 159.1 y 159.2: el candidato reúne los requisitos y fue propuesto
en forma. -/
def Reglas.candidatoValido (r : Reglas) (c : Candidato) : Bool :=
  r.reuneRequisitos c && r.propuestaValida c

/-- Art. 159.1: el nombramiento lo hace el Rey y recae en un candidato
válido. -/
def Reglas.nombramientoValido (r : Reglas) (quienNombra : Organo) (c : Candidato) : Bool :=
  quienNombra == r.nombra && r.candidatoValido c

/-- Miembros de una lista propuestos por un órgano. -/
def numero (p : Proponente) (l : List Candidato) : Nat := l.countP (·.proponente == p)

/-- Art. 159.1: la composición tiene el número de miembros y las cuotas del
texto, y todos sus miembros son válidos. -/
def Reglas.composicionValida (r : Reglas) (l : List Candidato) : Bool :=
  l.length == r.miembros &&
  numero .congreso l == r.cuotaCongreso &&
  numero .senado l == r.cuotaSenado &&
  numero .gobierno l == r.cuotaGobierno &&
  numero .consejoGeneralPoderJudicial l == r.cuotaConsejo &&
  l.all r.candidatoValido

/-! ## Mandato y renovación (art. 159.3) -/

/-- Art. 159.3: miembros que se renuevan en cada turno. -/
def Reglas.renovadosPorTurno (r : Reglas) : Nat := r.miembros / r.partesRenovacion

/-- Art. 159.3: el número de miembros se divide exactamente en las partes de
renovación. -/
def Reglas.partesExactas (r : Reglas) : Bool :=
  r.partesRenovacion > 0 && r.miembros % r.partesRenovacion == 0

/-- Art. 159.3: renovar todas las partes, una por período, dura exactamente
un mandato. -/
def Reglas.renovacionCubreMandato (r : Reglas) : Bool :=
  r.mandato.unidad == r.periodoRenovacion.unidad &&
  r.partesRenovacion * r.periodoRenovacion.cantidad == r.mandato.cantidad

/-- Art. 159.3: ¿toca renovación `n` años después de la constitución del
Tribunal?

INTERPRETACIÓN: "cada tres" se cuenta desde la constitución del Tribunal en
años enteros. La primera renovación parcial la ordena la disposición
transitoria novena, fuera de este Título. -/
def Reglas.tocaRenovacion (r : Reglas) (n : Nat) : Bool :=
  n > 0 && n % r.periodoRenovacion.cantidad == 0

/-- Art. 159.3: parte del Tribunal (de `0` a `partesRenovacion - 1`) que se
renueva en la renovación número `k`. -/
def Reglas.parteRenovada (r : Reglas) (k : Nat) : Nat := k % r.partesRenovacion

/-- Art. 159.3: ¿ha terminado el mandato de un miembro designado hace `n`
años? -/
def Reglas.mandatoCumplido (r : Reglas) (n : Nat) : Bool := n ≥ r.mandato.cantidad

/-! ## Incompatibilidades e independencia (arts. 159.4 y 159.5) -/

/-- Art. 159.4: ¿es la actividad incompatible con la condición de miembro?
Las enumeradas lo son; las demás, cuando lo son para los miembros del poder
judicial. -/
def Reglas.incompatible (r : Reglas) : Actividad → Bool
  | .otra pj => r.remiteAlPoderJudicial && pj
  | a => r.incompatibilidades.contains a

/-- Art. 159.4: un miembro con estas actividades no incurre en
incompatibilidad. -/
def Reglas.compatible (r : Reglas) (as : List Actividad) : Bool := as.all (!r.incompatible ·)

/-- Art. 159.5: ¿puede removerse a un miembro durante su mandato por
decisión de otro órgano? No, si son inamovibles.

INTERPRETACIÓN: "inamovibles en el ejercicio de su mandato" veda la remoción
por otros poderes; las causas de cese que fije la ley orgánica del art. 165
y aprecie el propio Tribunal no se modelan. -/
def Reglas.removiblePorOtroOrgano (r : Reglas) : Bool := !r.inamovibles

/-! ## Presidente (art. 160) -/

/-- Un nombramiento de Presidente del Tribunal. -/
structure NombramientoPresidente where
  /-- El nombrado es miembro del Tribunal. -/
  esMiembro : Bool
  nombra : Organo
  propone : Organo
  /-- La propuesta la acordó el Tribunal en pleno. -/
  enPleno : Bool
  deriving DecidableEq, Repr

/-- Art. 160: el Presidente es miembro del Tribunal, lo nombra el Rey y lo
propone el Tribunal en pleno. -/
def Reglas.presidenteValido (r : Reglas) (n : NombramientoPresidente) : Bool :=
  n.esMiembro && n.nombra == r.nombraPresidente && n.propone == r.proponePresidente &&
  n.enPleno

/-- Art. 160: ¿ha terminado la presidencia iniciada hace `n` años? -/
def Reglas.presidenciaCumplida (r : Reglas) (n : Nat) : Bool := n ≥ r.mandatoPresidente.cantidad

/-! ## Competencias (art. 161.1) -/

/-- Art. 161.1: ¿es competente el Tribunal? En las materias enumeradas y en
las que le atribuyan la Constitución o una ley orgánica. -/
def Reglas.competente (r : Reglas) : Competencia → Bool
  | .tasada t => r.competencias.contains t
  | .atribuida n => r.normasAtributivas.contains n

/-- Arts. 161.1 a) y 163: ¿tiene la norma rango o fuerza de ley, de modo que
cabe contra ella recurso o cuestión de inconstitucionalidad? -/
def Reglas.fuerzaDeLey (r : Reglas) (n : Norma) : Bool := r.normasConFuerzaDeLey.contains n

/-- Art. 161.1 a): ¿puede revisarse una sentencia firme que aplicó la norma
declarada inconstitucional? No: conserva el valor de cosa juzgada. -/
def Reglas.revisaCosaJuzgada (r : Reglas) : Bool := !r.cosaJuzgadaResiste

/-- Art. 161.1 b): ¿cabe amparo por violación del derecho del artículo `n`?
Solo si el Tribunal tiene la competencia del recurso de amparo. `tutelados`
son los artículos a los que alcanza el precepto de remisión (art. 53.2), que
pertenece al Título I y se recibe como dato. -/
def Reglas.amparable (r : Reglas) (tutelados : List Nat) (n : Nat) : Bool :=
  r.competencias.contains .recursoDeAmparo && tutelados.contains n

/-- Art. 161.1 c): ¿cabe conflicto de competencia entre estos dos entes?
Solo si el Tribunal tiene la competencia de los conflictos, y entonces entre
el Estado y una Comunidad, o entre dos Comunidades distintas. -/
def Reglas.conflictoAdmisible (r : Reglas) (a b : Ente) : Bool :=
  r.competencias.contains .conflictoDeCompetencia &&
  match a, b with
  | .estado, .estado => false
  | .estado, .comunidad _ => r.conflictoEstadoComunidad
  | .comunidad _, .estado => r.conflictoEstadoComunidad
  | .comunidad x, .comunidad y => r.conflictoEntreComunidades && x != y

/-! ## Impugnación de disposiciones autonómicas (art. 161.2) -/

/-- Art. 161.2: estado de una disposición o resolución autonómica. -/
inductive Disposicion where
  /-- No impugnada: se aplica. -/
  | aplicable
  /-- Impugnada sin suspensión (solo si una enmienda suprime la suspensión
  automática). -/
  | impugnada
  /-- Suspendida por la impugnación, a la espera de que el Tribunal decida;
  `meses` son los transcurridos desde la impugnación. -/
  | suspendida (meses : Nat)
  /-- El Tribunal ratificó la suspensión. -/
  | ratificada
  /-- El Tribunal levantó la suspensión. -/
  | levantada
  deriving DecidableEq, Repr

/-- Art. 161.2: lo que puede ocurrirle a la disposición. -/
inductive Evento where
  | impugna (o : Organo)
  | pasaUnMes
  | ratifica
  | levanta
  deriving DecidableEq, Repr

/-- Art. 161.2: transición de la impugnación. `none` cuando el evento no cabe
en Derecho.

INTERPRETACIÓN (cómputo): el plazo se cuenta en meses enteros desde la
impugnación y el Tribunal puede decidir hasta el quinto mes inclusive ("no
superior a cinco meses").

INTERPRETACIÓN (silencio): el texto impone al Tribunal decidir dentro del
plazo y no prevé qué ocurre si no lo hace. El modelo no deja pasar otro mes
con la suspensión sin decidir: esa traza no es conforme a la Constitución.
Se rechaza tanto el alzamiento automático como la prórroga tácita, porque el
texto no dice ninguna de las dos cosas. -/
def Reglas.paso (r : Reglas) : Disposicion → Evento → Option Disposicion
  | .aplicable, .impugna o =>
    if r.impugnantes.contains o then
      some (if r.suspensionAutomatica then .suspendida 0 else .impugnada)
    else none
  | .suspendida n, .pasaUnMes =>
    if n + 1 ≤ r.plazoSuspension.cantidad then some (.suspendida (n + 1)) else none
  | .suspendida _, .ratifica => some .ratificada
  | .suspendida _, .levanta => some .levantada
  | _, _ => none

/-- Art. 161.2: ejecuta una secuencia de eventos; `none` si alguno no
cabe. -/
def Reglas.ejecuta (r : Reglas) : Disposicion → List Evento → Option Disposicion
  | d, [] => some d
  | d, e :: es =>
    match r.paso d e with
    | some d' => r.ejecuta d' es
    | none => none

/-- Art. 161.2: ¿está suspendida la disposición? -/
def Disposicion.enSuspenso : Disposicion → Bool
  | .suspendida _ | .ratificada => true
  | _ => false

/-- Art. 161.2: la suspensión sin decidir no ha superado el plazo. -/
def Reglas.enPlazo (r : Reglas) : Disposicion → Bool
  | .suspendida n => n ≤ r.plazoSuspension.cantidad
  | _ => true

/-! ## Legitimación (art. 162) -/

/-- Art. 162.1: ¿está legitimado el recurrente para interponer el recurso?

INTERPRETACIÓN: "50 Diputados, 50 Senadores" son al menos cincuenta de la
misma Cámara. Diputados y Senadores no se suman entre sí. Se rechaza exigir
exactamente cincuenta.

INTERPRETACIÓN: la lista de la letra a) es cerrada y no nombra a las
personas, así que en el texto vigente ninguna puede interponer el recurso de
inconstitucionalidad, invoque o no un interés legítimo. La exclusión es el
dato `accionPopularInconstitucionalidad`, que una enmienda puede cambiar.

INTERPRETACIÓN: en el amparo, los Diputados o Senadores agrupados no tienen
legitimación como grupo; cada uno la tiene como persona que invoque un
interés legítimo. La exclusión es el dato `amparoDeGruposParlamentarios`; si
una enmienda lo activa, el grupo necesita el mismo número que la letra a)
fija para su Cámara, que es el único que el texto da. -/
def Reglas.legitimado (r : Reglas) : Recurso → Recurrente → Bool
  | .inconstitucionalidad, .organo o => r.organosInconstitucionalidad.contains o
  | .inconstitucionalidad, .diputados n => decide (n ≥ r.diputadosRecurso)
  | .inconstitucionalidad, .senadores n => decide (n ≥ r.senadoresRecurso)
  | .inconstitucionalidad, .persona _ => r.accionPopularInconstitucionalidad
  | .amparo, .organo o => r.organosAmparo.contains o
  | .amparo, .persona interes => r.amparoPorInteresLegitimo && interes
  | .amparo, .diputados n =>
    r.amparoDeGruposParlamentarios && decide (n ≥ r.diputadosRecurso)
  | .amparo, .senadores n =>
    r.amparoDeGruposParlamentarios && decide (n ≥ r.senadoresRecurso)

/-- Arts. 162.2 y 165: ¿está la materia reservada a ley orgánica? -/
def Reglas.reservadaALeyOrganica (r : Reglas) (m : MateriaOrganica) : Bool :=
  r.materiasOrganicas.contains m

/-- Arts. 162.2 y 165: ¿puede una norma de esta clase regular la materia? -/
def Reglas.puedeRegular (r : Reglas) (n : Norma) (m : MateriaOrganica) : Bool :=
  !r.reservadaALeyOrganica m || n == .leyOrganica

/-! ## Cuestión de inconstitucionalidad (art. 163) -/

/-- Una cuestión de inconstitucionalidad. -/
structure Cuestion where
  /-- La plantea un órgano judicial. -/
  organoJudicial : Bool
  /-- En el curso de un proceso. -/
  enProceso : Bool
  /-- Clase de la norma cuestionada. -/
  norma : Norma
  /-- La norma es aplicable al caso. -/
  aplicableAlCaso : Bool
  /-- El fallo depende de su validez. -/
  falloDependeDeSuValidez : Bool
  /-- El órgano considera que puede ser contraria a la Constitución. -/
  dudaDeConstitucionalidad : Bool
  deriving DecidableEq, Repr

/-- Art. 163: la cuestión reúne todas las condiciones del texto. -/
def Reglas.cuestionProcedente (r : Reglas) (c : Cuestion) : Bool :=
  c.organoJudicial && c.enProceso && r.fuerzaDeLey c.norma && c.aplicableAlCaso &&
  c.falloDependeDeSuValidez && c.dudaDeConstitucionalidad

/-- Art. 163: ¿puede la ley dar a la cuestión un efecto así? Cualquiera,
salvo el suspensivo. -/
def Reglas.efectoAdmisible (r : Reglas) (suspensivo : Bool) : Bool :=
  !suspensivo || r.cuestionSuspensiva

/-! ## Sentencias (art. 164) -/

/-- Una sentencia del Tribunal Constitucional. -/
structure Sentencia where
  /-- Día de su publicación en el Boletín Oficial del Estado, si se
  publicó. -/
  diaPublicacion : Option Nat
  /-- Votos particulares formulados. -/
  votosParticulares : Nat
  /-- Votos particulares publicados con ella. -/
  votosPublicados : Nat
  /-- Declara la inconstitucionalidad de una ley o norma con fuerza de ley. -/
  declaraInconstitucionalidad : Bool
  /-- Se limita a la estimación subjetiva de un derecho. -/
  limitadaAEstimacionSubjetiva : Bool
  /-- El fallo dispone sobre la vigencia de la parte no afectada. -/
  falloDisponeOtraCosa : Bool
  deriving DecidableEq, Repr

/-- Art. 164.1: la sentencia se publicó en el Boletín con todos sus votos
particulares. -/
def Reglas.publicacionValida (r : Reglas) (s : Sentencia) : Bool :=
  (!r.publicacionEnBoletin || s.diaPublicacion.isSome) &&
  (!r.publicaVotosParticulares || s.votosPublicados == s.votosParticulares)

/-- Art. 164.1: ¿tiene la sentencia valor de cosa juzgada el día `dia`? A
partir del día siguiente al de su publicación.

INTERPRETACIÓN: una sentencia no publicada no alcanza el valor de cosa
juzgada del art. 164.1. Se rechaza contarlo desde la notificación a las
partes. -/
def Reglas.cosaJuzgada (r : Reglas) (s : Sentencia) (dia : Nat) : Bool :=
  match s.diaPublicacion with
  | some d => decide (dia ≥ d + r.diasHastaCosaJuzgada)
  | none => false

/-- Art. 164.1: ¿cabe recurso contra la sentencia? -/
def Reglas.recurrible (r : Reglas) (_s : Sentencia) : Bool := r.cabeRecurso

/-- Art. 164.1: ¿tiene la sentencia plenos efectos frente a todos? Las que
declaran la inconstitucionalidad y todas las que no se limitan a la
estimación subjetiva de un derecho. -/
def Reglas.frenteATodos (r : Reglas) (s : Sentencia) : Bool :=
  (r.frenteATodosInconstitucionalidad && s.declaraInconstitucionalidad) ||
  (r.frenteATodosNoSubjetivas && !s.limitadaAEstimacionSubjetiva)

/-- Art. 164.2: ¿subsiste la vigencia de la ley en la parte no afectada por
la inconstitucionalidad? Sí, salvo que el fallo disponga otra cosa. -/
def Reglas.subsisteParteNoAfectada (r : Reglas) (s : Sentencia) : Bool :=
  r.subsistenciaPorDefecto && !s.falloDisponeOtraCosa

/-! ## Consecuencias: composición y renovación -/

/-- Art. 159.1: cuatro, cuatro, dos y dos suman los doce miembros. -/
theorem cuotas_vigente :
    vigente.cuota .congreso + vigente.cuota .senado + vigente.cuota .gobierno +
      vigente.cuota .consejoGeneralPoderJudicial = vigente.miembros := by decide

/-- Art. 159.3: un tercio de doce es cuatro, y tres renovaciones cada tres
años cubren el mandato de nueve. -/
theorem renovacion_vigente :
    vigente.renovadosPorTurno = 4 ∧
    vigente.partesRenovacion * vigente.periodoRenovacion.cantidad = vigente.mandato.cantidad ∧
    vigente.mandato = anios 9 := by decide

/-- Cada tercio coincide con un bloque de proponentes: Congreso, Senado, y
Gobierno con el Consejo General del Poder Judicial. -/
theorem tercios_por_proponente :
    vigente.cuota .congreso = vigente.renovadosPorTurno ∧
    vigente.cuota .senado = vigente.renovadosPorTurno ∧
    vigente.cuota .gobierno + vigente.cuota .consejoGeneralPoderJudicial
      = vigente.renovadosPorTurno := by decide

/-- Las Cámaras proponen dos tercios del Tribunal. -/
theorem camaras_dos_tercios :
    3 * (vigente.cuota .congreso + vigente.cuota .senado) = 2 * vigente.miembros := by decide

/-- Toda lista de candidatos se reparte entre los cuatro proponentes. -/
theorem numero_suma (l : List Candidato) :
    numero .congreso l + numero .senado l + numero .gobierno l +
      numero .consejoGeneralPoderJudicial l = l.length := by
  induction l with
  | nil => rfl
  | cons c t ih =>
    simp only [numero, List.countP_cons, List.length_cons] at *
    cases c.proponente <;> simp <;> omega

/-- Si existe una composición válida, las cuotas suman el número de
miembros: una enmienda que cambie el número sin ajustar las cuotas deja al
Tribunal sin composición posible. -/
theorem cuotasCuadran_of_composicionValida (r : Reglas) (l : List Candidato)
    (h : r.composicionValida l) : r.cuotasCuadran := by
  have hs := numero_suma l
  simp only [Reglas.composicionValida, Bool.and_eq_true, beq_iff_eq] at h
  simp only [Reglas.cuotasCuadran, beq_iff_eq]
  omega

/-- Forma contrapuesta: sin cuotas que cuadren no hay composición válida. -/
theorem sin_composicion (r : Reglas) (h : r.cuotasCuadran = false) (l : List Candidato) :
    r.composicionValida l = false := by
  cases hc : r.composicionValida l
  · rfl
  · have := cuotasCuadran_of_composicionValida r l hc
    simp [h] at this

/-- Si las partes son exactas, renovar todas las partes renueva a todos los
miembros, ni uno más ni uno menos. -/
theorem renovacion_completa (r : Reglas) (h : r.partesExactas) :
    r.partesRenovacion * r.renovadosPorTurno = r.miembros := by
  simp only [Reglas.partesExactas, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at h
  exact Nat.mul_div_cancel' (Nat.dvd_of_mod_eq_zero h.2)

/-- Si las partes no son exactas, las renovaciones parciales dejan miembros
sin renovar dentro del ciclo. -/
theorem renovacion_incompleta (r : Reglas)
    (h : r.miembros % r.partesRenovacion ≠ 0) :
    r.partesRenovacion * r.renovadosPorTurno < r.miembros := by
  have := Nat.div_add_mod r.miembros r.partesRenovacion
  simp only [Reglas.renovadosPorTurno]
  omega

/-- Tras un ciclo completo de renovaciones vuelve a renovarse la misma
parte. -/
theorem parteRenovada_ciclica (r : Reglas) (k : Nat) :
    r.parteRenovada (k + r.partesRenovacion) = r.parteRenovada k := by
  simp [Reglas.parteRenovada]

/-- Un candidato válido propuesto por una Cámara fue votado, y si la mayoría
exigida es al menos la absoluta, la reunió en una Cámara no vacía. -/
theorem propuesta_parlamentaria_absoluta (r : Reglas) (c : Candidato)
    (hp : r.proponentesConMayoria.contains c.proponente)
    (hm : r.mayoriaPropuesta.exigeAlMenos .absoluta) (h : r.candidatoValido c) :
    ∃ v, c.votacion = some v ∧ (v.miembros > 0 → Mayoria.absoluta.alcanzada v) := by
  simp only [Reglas.candidatoValido, Bool.and_eq_true] at h
  have he := h.2
  simp only [Reglas.propuestaValida, hp, ite_true] at he
  split at he
  · rename_i v hv
    exact ⟨v, hv, fun hpos => Mayoria.alcanzada_of_exigeAlMenos hpos hm he⟩
  · cases he

/-- Un candidato válido supera los años de ejercicio exigidos, con
cualesquiera reglas. -/
theorem candidato_ejercicio (r : Reglas) (c : Candidato) (h : r.candidatoValido c) :
    c.aniosEjercicio > r.aniosEjercicio := by
  simp only [Reglas.candidatoValido, Reglas.reuneRequisitos, Bool.and_eq_true,
    decide_eq_true_eq] at h
  exact h.1.2

/-- Quince años exactos no bastan; el Gobierno propone sin votación; el
Congreso necesita 210 de 350; un candidato de categoría ajena no vale. -/
example :
    vigente.candidatoValido ⟨.gobierno, .abogado, true, 15, none⟩ = false ∧
    vigente.candidatoValido ⟨.gobierno, .abogado, true, 16, none⟩ = true ∧
    vigente.candidatoValido ⟨.congreso, .magistrado, true, 30, none⟩ = false ∧
    vigente.candidatoValido ⟨.congreso, .magistrado, true, 30, some ⟨350, 350, 209, 141⟩⟩
      = false ∧
    vigente.candidatoValido ⟨.congreso, .magistrado, true, 30, some ⟨350, 350, 210, 140⟩⟩
      = true ∧
    vigente.candidatoValido ⟨.gobierno, .otra, true, 30, none⟩ = false := by decide

/-- Una composición de cuatro, cuatro, dos y dos es válida; con tres del
Gobierno y uno del Consejo no lo es. -/
example :
    let c : Candidato := ⟨.congreso, .profesorDeUniversidad, true, 20, some ⟨350, 350, 210, 140⟩⟩
    let s : Candidato := ⟨.senado, .magistrado, true, 20, some ⟨266, 266, 160, 106⟩⟩
    let g : Candidato := ⟨.gobierno, .abogado, true, 20, none⟩
    let j : Candidato := ⟨.consejoGeneralPoderJudicial, .fiscal, true, 20, none⟩
    vigente.composicionValida [c, c, c, c, s, s, s, s, g, g, j, j] = true ∧
    vigente.composicionValida [c, c, c, c, s, s, s, s, g, g, g, j] = false := by decide

/-! ## Consecuencias: incompatibilidades y Presidente -/

/-- Art. 159.4: la mera afiliación a un partido o sindicato no está en la
lista; las funciones directivas y el empleo sí. -/
theorem afiliacion_compatible :
    vigente.incompatible .afiliacionAPartido = false ∧
    vigente.incompatible .afiliacionASindicato = false ∧
    vigente.incompatible .funcionDirectivaEnPartido = true ∧
    vigente.incompatible .empleoEnSindicato = true := by decide

/-- Arts. 159.2 y 159.4: Magistrados y Fiscales son elegibles, pero el
ejercicio de sus carreras es incompatible: quien es nombrado deja de
ejercerlas. -/
theorem carrera_elegible_e_incompatible :
    vigente.categorias.contains .magistrado = true ∧
    vigente.categorias.contains .fiscal = true ∧
    vigente.incompatible .carreraJudicial = true ∧
    vigente.incompatible .carreraFiscal = true := by decide

/-- Art. 159.4: la remisión alcanza exactamente a lo que es incompatible para
el poder judicial. -/
theorem remision_poder_judicial (pj : Bool) : vigente.incompatible (.otra pj) = pj := by
  cases pj <;> rfl

/-- Art. 160: la presidencia dura un período de renovación, y caben tres
presidencias en un mandato. -/
theorem presidencia_vigente :
    vigente.mandatoPresidente = vigente.periodoRenovacion ∧
    vigente.partesRenovacion * vigente.mandatoPresidente.cantidad
      = vigente.mandato.cantidad := by decide

/-- Art. 160: no es Presidente válido quien no es miembro, ni el propuesto
por órgano distinto del Tribunal en pleno. -/
example :
    vigente.presidenteValido ⟨true, .rey, .tribunalConstitucional, true⟩ = true ∧
    vigente.presidenteValido ⟨false, .rey, .tribunalConstitucional, true⟩ = false ∧
    vigente.presidenteValido ⟨true, .rey, .gobierno, true⟩ = false ∧
    vigente.presidenteValido ⟨true, .rey, .tribunalConstitucional, false⟩ = false := by decide

/-! ## Consecuencias: competencias -/

/-- Art. 161.1 d): solo la Constitución o una ley orgánica pueden atribuir
nuevas materias al Tribunal. -/
theorem atribucion_vigente (n : Norma) :
    vigente.competente (.atribuida n) = (n == .constitucion || n == .leyOrganica) := by
  cases n <;> rfl

/-- Art. 161.1 a): los reglamentos y, en la lectura literal, los tratados no
son objeto del recurso de inconstitucionalidad; los decretos-leyes sí. -/
theorem objeto_recurso :
    vigente.fuerzaDeLey .reglamento = false ∧ vigente.fuerzaDeLey .tratado = false ∧
    vigente.fuerzaDeLey .decretoLey = true ∧ vigente.fuerzaDeLey .leyAutonomica = true := by
  decide

/-- Art. 161.1 c): el conflicto de competencia es simétrico, con cualesquiera
reglas. -/
theorem conflicto_simetrico (r : Reglas) (a b : Ente) :
    r.conflictoAdmisible a b = r.conflictoAdmisible b a := by
  cases a with
  | estado => cases b <;> rfl
  | comunidad x =>
    cases b with
    | estado => rfl
    | comunidad y =>
      have hxy : (x != y) = (y != x) := by unfold bne; rw [BEq.comm]
      simp only [Reglas.conflictoAdmisible, hxy]

/-- Art. 161.1 b) y c): sin la competencia en la lista del art. 161.1 no hay
amparo ni conflicto que admitir, con cualesquiera reglas. -/
theorem sin_competencia_no_hay_proceso (r : Reglas) :
    (r.competencias.contains .recursoDeAmparo = false →
      ∀ tutelados n, r.amparable tutelados n = false) ∧
    (r.competencias.contains .conflictoDeCompetencia = false →
      ∀ a b, r.conflictoAdmisible a b = false) := by
  constructor
  · intro h tutelados n
    rw [Reglas.amparable, h, Bool.false_and]
  · intro h a b
    unfold Reglas.conflictoAdmisible; rw [h, Bool.false_and]

/-- Art. 161.1 b) y c): en el texto vigente cabe amparo por un artículo
tutelado y conflicto entre el Estado y una Comunidad; una enmienda que quite
la competencia de la lista los cierra. La lista de artículos es de ejemplo. -/
example :
    let sinAmparo : Reglas :=
      { vigente with competencias := [.recursoDeInconstitucionalidad, .conflictoDeCompetencia] }
    let sinConflicto : Reglas :=
      { vigente with competencias := [.recursoDeInconstitucionalidad, .recursoDeAmparo] }
    vigente.amparable [14, 15] 14 = true ∧ vigente.amparable [14, 15] 33 = false ∧
    sinAmparo.amparable [14, 15] 14 = false ∧
    vigente.conflictoAdmisible .estado (.comunidad 1) = true ∧
    vigente.conflictoAdmisible (.comunidad 1) (.comunidad 2) = true ∧
    sinConflicto.conflictoAdmisible .estado (.comunidad 1) = false ∧
    sinConflicto.conflictoAdmisible (.comunidad 1) (.comunidad 2) = false := by decide

/-- Art. 161.1 c): nadie tiene un conflicto consigo mismo, con cualesquiera
reglas. -/
theorem sin_conflicto_propio (r : Reglas) (a : Ente) : r.conflictoAdmisible a a = false := by
  cases a <;> simp [Reglas.conflictoAdmisible]

/-! ## Consecuencias: impugnación del art. 161.2 -/

/-- Cada transición conserva el plazo. -/
theorem enPlazo_paso (r : Reglas) (d d' : Disposicion) (e : Evento)
    (hd : r.enPlazo d) (h : r.paso d e = some d') : r.enPlazo d' := by
  cases d <;> cases e <;> simp only [Reglas.paso] at h <;> try (cases h; done)
  all_goals first
    | (split at h
       · cases h
         first
           | (split <;> rfl)
           | (simp only [Reglas.enPlazo, decide_eq_true_eq]; assumption)
       · cases h)
    | (cases h; rfl)
    | skip
  all_goals exact hd

/-- Toda ejecución conserva el plazo. -/
theorem enPlazo_ejecuta (r : Reglas) (es : List Evento) (d d' : Disposicion)
    (hd : r.enPlazo d) (h : r.ejecuta d es = some d') : r.enPlazo d' := by
  induction es generalizing d with
  | nil => simp only [Reglas.ejecuta, Option.some.injEq] at h; exact h ▸ hd
  | cons e es ih =>
    simp only [Reglas.ejecuta] at h
    split at h
    · rename_i d1 h1; exact ih d1 (enPlazo_paso r d d1 e hd h1) h
    · cases h

/-- Art. 161.2, cota: en ninguna traza conforme a la Constitución una
disposición lleva suspendida sin decisión del Tribunal más meses que el
plazo, con cualesquiera reglas. -/
theorem suspension_acotada (r : Reglas) (es : List Evento) (n : Nat)
    (h : r.ejecuta .aplicable es = some (.suspendida n)) :
    n ≤ r.plazoSuspension.cantidad := by
  have := enPlazo_ejecuta r es .aplicable (.suspendida n) rfl h
  simpa [Reglas.enPlazo] using this

/-- Con el texto vigente, la cota es de cinco meses. -/
theorem suspension_cinco_meses (es : List Evento) (n : Nat)
    (h : vigente.ejecuta .aplicable es = some (.suspendida n)) : n ≤ 5 :=
  suspension_acotada vigente es n h

/-- Art. 161.2, sin bloqueo: mientras la suspensión está pendiente, el
Tribunal siempre puede ratificarla o levantarla. -/
theorem decision_siempre_posible (r : Reglas) (n : Nat) :
    r.paso (.suspendida n) .ratifica = some .ratificada ∧
    r.paso (.suspendida n) .levanta = some .levantada := ⟨rfl, rfl⟩

/-- Art. 161.2: agotado el plazo no cabe esperar más; solo decidir. -/
theorem decision_forzosa (r : Reglas) :
    r.paso (.suspendida r.plazoSuspension.cantidad) .pasaUnMes = none := by
  simp [Reglas.paso]

/-- Art. 161.2: en el texto vigente la impugnación del Gobierno suspende de
inmediato, y ningún otro órgano puede impugnar por esta vía. -/
theorem impugnacion_vigente (o : Organo) :
    vigente.paso .aplicable (.impugna o) =
      if o = .gobierno then some (.suspendida 0) else none := by
  cases o <;> rfl

/-- Art. 161.2: la decisión del Tribunal es definitiva en esta máquina; no
hay transición desde `ratificada` ni desde `levantada`. -/
theorem decision_definitiva (r : Reglas) (e : Evento) :
    r.paso .ratificada e = none ∧ r.paso .levantada e = none := by
  cases e <;> exact ⟨rfl, rfl⟩

/-- Una traza completa: impugnación, cinco meses y ratificación. Un sexto mes
sin decidir no cabe. -/
example :
    vigente.ejecuta .aplicable [.impugna .gobierno, .pasaUnMes, .pasaUnMes, .pasaUnMes,
      .pasaUnMes, .pasaUnMes, .ratifica] = some .ratificada ∧
    vigente.ejecuta .aplicable [.impugna .gobierno, .pasaUnMes, .pasaUnMes, .pasaUnMes,
      .pasaUnMes, .pasaUnMes, .pasaUnMes] = none ∧
    vigente.ejecuta .aplicable [.impugna .senado] = none := by decide

/-! ## Consecuencias: legitimación, cuestión y sentencias -/

/-- Art. 162.1 a): cincuenta Diputados o cincuenta Senadores bastan, cuarenta
y nueve no. -/
example :
    vigente.legitimado .inconstitucionalidad (.diputados 50) = true ∧
    vigente.legitimado .inconstitucionalidad (.diputados 49) = false ∧
    vigente.legitimado .inconstitucionalidad (.senadores 50) = true ∧
    vigente.legitimado .inconstitucionalidad (.senadores 49) = false := by decide

/-- Art. 162.1 a): si un grupo de parlamentarios está legitimado, también lo
está uno mayor, con cualesquiera reglas. -/
theorem legitimado_mono (r : Reglas) (n m : Nat) (hnm : n ≤ m) :
    (r.legitimado .inconstitucionalidad (.diputados n) →
      r.legitimado .inconstitucionalidad (.diputados m)) ∧
    (r.legitimado .inconstitucionalidad (.senadores n) →
      r.legitimado .inconstitucionalidad (.senadores m)) := by
  simp only [Reglas.legitimado, decide_eq_true_eq]
  constructor <;> intro h <;> omega

/-- Art. 162.1 a): en el texto vigente ninguna persona, ni con interés
legítimo, puede interponer el recurso de inconstitucionalidad. -/
theorem sin_accion_popular_de_inconstitucionalidad (i : Bool) :
    vigente.legitimado .inconstitucionalidad (.persona i) = false := by
  cases i <;> decide

/-- Art. 162.1 a): con cualesquiera reglas, una persona está legitimada para
el recurso de inconstitucionalidad exactamente cuando las reglas abren la
acción popular. -/
theorem accion_popular_segun_reglas (r : Reglas) (i : Bool) :
    r.legitimado .inconstitucionalidad (.persona i) = r.accionPopularInconstitucionalidad :=
  rfl

/-- Art. 162.1 b): en el texto vigente ningún grupo de Diputados o Senadores
está legitimado como tal para el amparo, sea cual sea su tamaño. -/
theorem sin_amparo_de_grupo (n : Nat) :
    vigente.legitimado .amparo (.diputados n) = false ∧
    vigente.legitimado .amparo (.senadores n) = false := by
  simp [Reglas.legitimado, vigente]

/-- Una enmienda que abra la acción popular legitima a cualquier persona, y
una que abra el amparo de grupo legitima a cincuenta Diputados y no a
cuarenta y nueve. -/
example :
    ({ vigente with accionPopularInconstitucionalidad := true }).legitimado
      .inconstitucionalidad (.persona false) = true ∧
    ({ vigente with amparoDeGruposParlamentarios := true }).legitimado
      .amparo (.diputados 50) = true ∧
    ({ vigente with amparoDeGruposParlamentarios := true }).legitimado
      .amparo (.diputados 49) = false := by decide

/-- Art. 162.1: los órganos legitimados en cada recurso son exactamente los
del texto; el Defensor del Pueblo es el único legitimado en ambos. -/
theorem organos_legitimados (o : Organo) :
    (vigente.legitimado .inconstitucionalidad (.organo o) =
      (o == .presidenteGobierno || o == .defensorDelPueblo || o == .gobiernoAutonomico ||
        o == .asambleaAutonomica)) ∧
    (vigente.legitimado .amparo (.organo o) =
      (o == .defensorDelPueblo || o == .ministerioFiscal)) ∧
    ((vigente.legitimado .inconstitucionalidad (.organo o) &&
      vigente.legitimado .amparo (.organo o)) = (o == .defensorDelPueblo)) := by
  cases o <;> decide

/-- Art. 162.1 b): en amparo, la persona está legitimada exactamente cuando
invoca un interés legítimo. -/
theorem amparo_interes_legitimo (i : Bool) : vigente.legitimado .amparo (.persona i) = i := by
  cases i <;> rfl

/-- Art. 163: la ley no puede dar efectos suspensivos a la cuestión. -/
theorem cuestion_nunca_suspensiva : vigente.efectoAdmisible true = false := by decide

/-- Art. 163: no procede la cuestión contra un reglamento, ni la que plantea
quien no es órgano judicial. -/
example :
    vigente.cuestionProcedente ⟨true, true, .leyOrdinaria, true, true, true⟩ = true ∧
    vigente.cuestionProcedente ⟨true, true, .reglamento, true, true, true⟩ = false ∧
    vigente.cuestionProcedente ⟨false, true, .leyOrdinaria, true, true, true⟩ = false ∧
    vigente.cuestionProcedente ⟨true, true, .leyOrdinaria, true, false, true⟩ = false := by
  decide

/-- Art. 164.1: una vez alcanzado, el valor de cosa juzgada no se pierde con
el paso de los días, con cualesquiera reglas. -/
theorem cosaJuzgada_mono (r : Reglas) (s : Sentencia) (d d' : Nat) (hd : d ≤ d')
    (h : r.cosaJuzgada s d) : r.cosaJuzgada s d' := by
  unfold Reglas.cosaJuzgada at *
  split at h
  · simp only [decide_eq_true_eq] at *; omega
  · cases h

/-- Art. 164.1: el día de la publicación la sentencia aún no tiene valor de
cosa juzgada; el siguiente, sí. -/
theorem cosaJuzgada_dia_siguiente (s : Sentencia) (d : Nat) (h : s.diaPublicacion = some d) :
    vigente.cosaJuzgada s d = false ∧ vigente.cosaJuzgada s (d + 1) = true := by
  simp [Reglas.cosaJuzgada, h, vigente]

/-- Art. 164.1: una sentencia sin publicar nunca tiene valor de cosa juzgada,
con cualesquiera reglas. -/
theorem sin_publicar_sin_cosaJuzgada (r : Reglas) (s : Sentencia) (d : Nat)
    (h : s.diaPublicacion = none) : r.cosaJuzgada s d = false := by
  simp [Reglas.cosaJuzgada, h]

/-- Art. 164.1: toda sentencia que declara la inconstitucionalidad tiene
efectos frente a todos, y solo carece de ellos la que se limita a la
estimación subjetiva de un derecho sin declararla. -/
theorem frenteATodos_vigente (s : Sentencia) :
    vigente.frenteATodos s =
      (s.declaraInconstitucionalidad || !s.limitadaAEstimacionSubjetiva) := by
  simp [Reglas.frenteATodos, vigente]

/-- Art. 164.1: ninguna sentencia del Tribunal es recurrible. -/
theorem irrecurrible (s : Sentencia) : vigente.recurrible s = false := rfl

/-! ## Invariantes -/

/-- Propiedades del Título IX que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "cuotas_tribunal_cuadran"
    descripcion := "Las cuotas de Congreso, Senado, Gobierno y Consejo suman los miembros."
    articulos := [art 159 1]
    vale := fun r => r.cuotasCuadran },
  { nombre := "renovacion_por_partes_exactas"
    descripcion := "El número de miembros es divisible por las partes de renovación."
    articulos := [art 159 1, art 159 3]
    vale := fun r => r.partesExactas },
  { nombre := "renovaciones_cubren_mandato"
    descripcion := "Renovar todas las partes, una por período, dura exactamente un mandato."
    articulos := [art 159 3]
    vale := fun r => r.renovacionCubreMandato },
  { nombre := "propuesta_parlamentaria_reforzada"
    descripcion := "Las dos Cámaras proponen por una mayoría que exige al menos la absoluta."
    articulos := [art 159 1]
    vale := fun r => r.proponentesConMayoria.contains .congreso &&
      r.proponentesConMayoria.contains .senado &&
      r.mayoriaPropuesta.exigeAlMenos .absoluta },
  { nombre := "requisitos_no_vacios"
    descripcion := "Hay alguna categoría elegible, y Magistrados y Fiscales lo son."
    articulos := [art 159 2]
    vale := fun r => r.categorias.contains .magistrado && r.categorias.contains .fiscal &&
      !r.categorias.contains .otra },
  { nombre := "carreras_incompatibles"
    descripcion := "El ejercicio de las carreras judicial y fiscal y el mandato representativo son incompatibles."
    articulos := [art 159 2, art 159 4]
    vale := fun r => r.incompatible .carreraJudicial && r.incompatible .carreraFiscal &&
      r.incompatible .mandatoRepresentativo },
  { nombre := "inamovilidad"
    descripcion := "Ningún otro órgano puede remover a un miembro durante su mandato."
    articulos := [art 159 5]
    vale := fun r => r.independientes && !r.removiblePorOtroOrgano },
  { nombre := "presidencia_dentro_del_mandato"
    descripcion := "La presidencia se mide como el mandato y no dura más que él."
    articulos := [art 159 3, art 160]
    vale := fun r => r.mandatoPresidente.unidad == r.mandato.unidad &&
      r.mandatoPresidente.cantidad > 0 &&
      r.mandatoPresidente.cantidad ≤ r.mandato.cantidad },
  { nombre := "competencias_tasadas"
    descripcion := "El Tribunal conoce de las tres materias enumeradas y una ley ordinaria no le atribuye otras."
    articulos := [art 161 1]
    vale := fun r => r.competente (.tasada .recursoDeInconstitucionalidad) &&
      r.competente (.tasada .recursoDeAmparo) &&
      r.competente (.tasada .conflictoDeCompetencia) &&
      r.competente (.atribuida .constitucion) && !r.competente (.atribuida .leyOrdinaria) &&
      !r.competente (.atribuida .reglamento) },
  { nombre := "recurso_y_cuestion_solo_contra_leyes"
    descripcion := "Las leyes tienen fuerza de ley; el reglamento y la Constitución no."
    articulos := [art 161 1, art 163]
    vale := fun r => r.fuerzaDeLey .leyOrganica && r.fuerzaDeLey .leyOrdinaria &&
      !r.fuerzaDeLey .reglamento && !r.fuerzaDeLey .constitucion },
  { nombre := "suspension_automatica_y_acotada"
    descripcion := "La impugnación del Gobierno suspende, y el plazo para decidir es un número positivo de meses."
    articulos := [art 161 2]
    vale := fun r => r.paso .aplicable (.impugna .gobierno) == some (.suspendida 0) &&
      r.plazoSuspension.unidad == .meses && r.plazoSuspension.cantidad > 0 &&
      (r.paso (.suspendida r.plazoSuspension.cantidad) .pasaUnMes).isNone },
  { nombre := "legitimacion_de_minorias"
    descripcion := "El recurso de inconstitucionalidad lo interpone una minoría parlamentaria, no un solo parlamentario ni un particular."
    articulos := [art 162 1]
    vale := fun r => !r.legitimado .inconstitucionalidad (.diputados 1) &&
      !r.legitimado .inconstitucionalidad (.senadores 1) &&
      !r.legitimado .inconstitucionalidad (.persona true) &&
      !r.legitimado .inconstitucionalidad (.persona false) },
  { nombre := "defensor_legitimado_en_ambos"
    descripcion := "El Defensor del Pueblo está legitimado para los dos recursos, y en amparo también quien invoca interés legítimo."
    articulos := [art 162 1]
    vale := fun r => r.legitimado .inconstitucionalidad (.organo .defensorDelPueblo) &&
      r.legitimado .amparo (.organo .defensorDelPueblo) &&
      r.legitimado .amparo (.persona true) && !r.legitimado .amparo (.persona false) },
  { nombre := "cuestion_nunca_suspensiva"
    descripcion := "La ley no puede dar efectos suspensivos a la cuestión de inconstitucionalidad."
    articulos := [art 163]
    vale := fun r => !r.efectoAdmisible true && r.efectoAdmisible false },
  { nombre := "sentencias_firmes_tras_publicarse"
    descripcion := "Las sentencias no son recurribles y solo tienen cosa juzgada después de publicarse."
    articulos := [art 164 1]
    vale := fun r => !r.cabeRecurso && r.publicacionEnBoletin && r.diasHastaCosaJuzgada > 0 },
  { nombre := "inconstitucionalidad_frente_a_todos"
    descripcion := "La declaración de inconstitucionalidad de una ley tiene efectos frente a todos."
    articulos := [art 164 1]
    vale := fun r => r.frenteATodos ⟨some 0, 0, 0, true, true, false⟩ },
  { nombre := "reserva_de_ley_organica"
    descripcion := "Funcionamiento, estatuto, procedimiento, acciones y legitimación restante son de ley orgánica."
    articulos := [art 162 2, art 165]
    vale := fun r => [MateriaOrganica.funcionamiento, .estatutoDeMiembros, .procedimiento,
      .condicionesDeAcciones, .legitimacionEnLosDemasCasos].all fun m =>
        r.puedeRegular .leyOrganica m && !r.puedeRegular .leyOrdinaria m }
]

/-- El texto vigente cumple todos los invariantes del Título IX. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-- Una enmienda que abra a cualquier persona el recurso de
inconstitucionalidad rompe el invariante de la legitimación de minorías. -/
example :
    ((invariantes.filter
        (!·.vale { vigente with accionPopularInconstitucionalidad := true })).map (·.nombre)) =
      ["legitimacion_de_minorias"] := by decide

/-- Una enmienda que eleve a trece el número de miembros rompe a la vez las
cuotas y la renovación por terceras partes. -/
example :
    ((invariantes.filter (!·.vale { vigente with miembros := 13 })).map (·.nombre)) =
      ["cuotas_tribunal_cuadran", "renovacion_por_partes_exactas"] := by decide

/-- Quince miembros con cuotas de cinco, cinco, tres y dos conservan todos
los invariantes: la divisibilidad por tres se mantiene. -/
example :
    let quince : Reglas :=
      { vigente with miembros := 15, cuotaCongreso := 5, cuotaSenado := 5, cuotaGobierno := 3 }
    invariantes.all (·.vale quince) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 159 1, .formalizado [``Reglas.composicionValida, ``Reglas.propuestaValida,
    ``Reglas.nombramientoValido, ``Reglas.cuotasCuadran]⟩,
  ⟨art 159 2, .formalizado [``Reglas.reuneRequisitos, ``Reglas.candidatoValido]⟩,
  ⟨art 159 3, .formalizado [``Reglas.renovadosPorTurno, ``Reglas.partesExactas,
    ``Reglas.renovacionCubreMandato, ``Reglas.tocaRenovacion, ``Reglas.mandatoCumplido]⟩,
  ⟨art 159 4, .formalizado [``Reglas.incompatible, ``Reglas.compatible]⟩,
  ⟨art 159 5, .declarativo
    "Independencia e inamovilidad: garantía sin causas ni procedimiento en el texto; se registra que ningún otro órgano puede remover."
    [``Reglas.independientes, ``Reglas.removiblePorOtroOrgano]⟩,
  ⟨art 160, .formalizado [``Reglas.presidenteValido, ``Reglas.presidenciaCumplida]⟩,
  ⟨art 161 1, .formalizado [``Reglas.competente, ``Reglas.fuerzaDeLey,
    ``Reglas.revisaCosaJuzgada, ``Reglas.amparable, ``Reglas.conflictoAdmisible]⟩,
  ⟨art 161 2, .formalizado [``Reglas.paso, ``Reglas.ejecuta, ``suspension_acotada]⟩,
  ⟨art 162 1, .formalizado [``Reglas.legitimado]⟩,
  ⟨art 162 2, .formalizado [``Reglas.reservadaALeyOrganica, ``Reglas.puedeRegular]⟩,
  ⟨art 163, .formalizado [``Reglas.cuestionProcedente, ``Reglas.efectoAdmisible]⟩,
  ⟨art 164 1, .formalizado [``Reglas.publicacionValida, ``Reglas.cosaJuzgada,
    ``Reglas.recurrible, ``Reglas.frenteATodos]⟩,
  ⟨art 164 2, .formalizado [``Reglas.subsisteParteNoAfectada]⟩,
  ⟨art 165, .formalizado [``Reglas.reservadaALeyOrganica, ``Reglas.puedeRegular]⟩
]

#guard coberturaCompleta (articulos 159 165) cobertura

end CE78.TituloIX
