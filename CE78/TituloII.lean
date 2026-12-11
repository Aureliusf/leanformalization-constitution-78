import CE78.Cobertura

/-!
# Título II. De la Corona (arts. 56–65)

El orden de sucesión del art. 57.1 como algoritmo sobre un árbol genealógico,
la Regencia (art. 59) y la tutela (art. 60) como funciones de decisión, los
juramentos (art. 61), las atribuciones del Rey (arts. 62 y 63) con sus
condiciones, y el refrendo (arts. 56.3, 64 y 65.2): quién refrenda cada acto,
cuándo vale un acto sin refrendo y quién responde de él.

Sigue la forma de `CE78/TituloX.lean`.
-/

namespace CE78.TituloII

/-! ## Personas -/

inductive Sexo where
  | varon | mujer
  deriving DecidableEq, Repr

inductive Nacionalidad where
  | espanolaDeNacimiento | espanolaAdquirida | extranjera
  deriving DecidableEq, Repr

/-- Art. 57.5: estado de la abdicación o renuncia de una persona. El precepto
remite su resolución a una ley orgánica, así que sus efectos entran como
hechos: lo que esa ley haya dispuesto.

INTERPRETACIÓN (art. 57.5): la abdicación o renuncia no produce por sí sola
ningún efecto en el orden; mientras la ley orgánica no la resuelve queda
`pendiente` y el modelo la trata como duda sin resolver. Resuelta, aparta a
quien la hizo, y alcanza o no a sus descendientes según lo que la ley haya
dispuesto. Se rechaza darle un efecto personal automático, que decidiría en
el modelo lo que el texto reserva a la ley orgánica. -/
inductive Renuncia where
  /-- Ni abdicó ni renunció. -/
  | ninguna
  /-- Abdicó (`abdicacion = true`) o renunció a sus derechos, y la ley
  orgánica aún no lo ha resuelto. -/
  | pendiente (abdicacion : Bool)
  /-- La ley orgánica la resolvió apartándolo; `alcanzaDescendientes` dice si
  apartó también a su línea. -/
  | resuelta (alcanzaDescendientes : Bool)
  deriving DecidableEq, Repr

/-- La renuncia resuelta aparta a la persona. -/
def Renuncia.aparta : Renuncia → Bool
  | .resuelta _ => true
  | _ => false

/-- La renuncia resuelta aparta también a los descendientes. -/
def Renuncia.apartaLinea : Renuncia → Bool
  | .resuelta d => d
  | _ => false

/-- La renuncia espera la ley orgánica. -/
def Renuncia.estaPendiente : Renuncia → Bool
  | .pendiente _ => true
  | _ => false

/-- Lo que el Título II necesita saber de una persona. `id` la identifica:
dos valores con el mismo `id` son la misma persona. `nacimiento` es una fecha
ordinal: menor número, más edad. Debe ser tan fina como haga falta para
distinguir a los hermanos (para gemelos, el orden de nacimiento); dos hermanos
con el mismo valor dejan sin decidir "la persona de más edad" y el modelo lo
trata como duda del art. 57.5 (`Reglas.dudas`), no por el orden en que se
escriban. La mayoría de edad la fija el art. 12, de otro Título; aquí entra
como hecho. -/
structure Persona where
  id : Nat
  sexo : Sexo
  nacimiento : Nat
  vivo : Bool := true
  mayorDeEdad : Bool := true
  nacionalidad : Nacionalidad := .espanolaDeNacimiento
  /-- Art. 57.5: su abdicación o renuncia y lo que la ley orgánica resolvió. -/
  renuncia : Renuncia := .ninguna
  /-- Art. 57.4: órganos que prohibieron expresamente el matrimonio que
  contrajo. Vacío si no se casó contra ninguna prohibición. -/
  matrimonioProhibidoPor : List Organo := []
  /-- Art. 60.1: permanece viudo. -/
  viudo : Bool := false
  /-- Art. 60.2: ejerce un cargo o representación política. -/
  cargoPolitico : Bool := false
  deriving DecidableEq, Repr

/-- Requisitos personales que exigen los arts. 59.4 y 60.1. -/
inductive Requisito where
  | mayorDeEdad
  | espanol
  | espanolDeNacimiento
  deriving DecidableEq, Repr

/-- ¿Cumple la persona el requisito? -/
def Persona.cumple (p : Persona) : Requisito → Bool
  | .mayorDeEdad => p.mayorDeEdad
  | .espanol => p.nacionalidad != .extranjera
  | .espanolDeNacimiento => p.nacionalidad == .espanolaDeNacimiento

/-- Árbol genealógico: una persona y las líneas de sus hijos, en cualquier
orden (el algoritmo las ordena). -/
inductive Arbol where
  | nodo (persona : Persona) (hijos : List Arbol)

def Arbol.persona : Arbol → Persona
  | .nodo p _ => p

def Arbol.hijos : Arbol → List Arbol
  | .nodo _ hs => hs

@[simp] theorem Arbol.persona_nodo (p : Persona) (hs : List Arbol) :
    (Arbol.nodo p hs).persona = p := rfl

@[simp] theorem Arbol.hijos_nodo (p : Persona) (hs : List Arbol) :
    (Arbol.nodo p hs).hijos = hs := rfl

/-- Una persona sin descendencia. -/
abbrev Arbol.hoja (p : Persona) : Arbol := .nodo p []

inductive Progenitor where
  | padre | madre
  deriving DecidableEq, Repr

/-- Parentesco con el Rey menor, para el art. 60.1. -/
inductive Parentesco where
  | padre | madre | ascendienteDirecto | otro
  deriving DecidableEq, Repr

def Progenitor.parentesco : Progenitor → Parentesco
  | .padre => .padre
  | .madre => .madre

/-! ## Actos y atribuciones del Rey -/

/-- Art. 62: las diez atribuciones, una por letra. -/
inductive Atribucion where
  /-- a) Sancionar y promulgar las leyes. -/
  | sancionarYPromulgar
  /-- b) Convocar y disolver las Cortes Generales y convocar elecciones. -/
  | convocarYDisolverCortes
  /-- c) Convocar a referéndum. -/
  | convocarReferendum
  /-- d) Proponer y nombrar al Presidente del Gobierno y poner fin a sus
  funciones. -/
  | presidenteDelGobierno
  /-- e) Nombrar y separar a los miembros del Gobierno. -/
  | miembrosDelGobierno
  /-- f) Expedir decretos, conferir empleos y conceder honores. -/
  | decretosEmpleosYHonores
  /-- g) Ser informado y presidir el Consejo de Ministros. -/
  | serInformado
  /-- h) El mando supremo de las Fuerzas Armadas. -/
  | mandoSupremo
  /-- i) Ejercer el derecho de gracia. -/
  | derechoDeGracia
  /-- j) El Alto Patronazgo de las Reales Academias. -/
  | altoPatronazgo
  deriving DecidableEq, Repr

/-- Letra del art. 62 que enuncia la atribución. -/
def Atribucion.letra : Atribucion → Char
  | .sancionarYPromulgar => 'a'
  | .convocarYDisolverCortes => 'b'
  | .convocarReferendum => 'c'
  | .presidenteDelGobierno => 'd'
  | .miembrosDelGobierno => 'e'
  | .decretosEmpleosYHonores => 'f'
  | .serInformado => 'g'
  | .mandoSupremo => 'h'
  | .derechoDeGracia => 'i'
  | .altoPatronazgo => 'j'

/-- Los actos del Rey que distinguen los arts. 62, 63, 64 y 65, al nivel de
detalle que el refrendo necesita.

INTERPRETACIÓN (art. 64.1): "la disolución prevista en el artículo 99" es un
acto distinto de la disolución ordinaria del art. 62 b); la primera la
refrenda el Presidente del Congreso y la segunda sigue la regla general. Se
rechaza extender el refrendo del Presidente del Congreso a toda disolución. -/
inductive Acto where
  | sancion | promulgacion
  | convocatoriaCortes | disolucionCortes | convocatoriaElecciones
  | disolucionArt99
  | convocatoriaReferendum
  | propuestaCandidato | nombramientoPresidente | cesePresidente
  | nombramientoMinistro | separacionMinistro
  | expedicionDecretos | empleosCivilesYMilitares | honoresYDistinciones
  | presidenciaConsejoMinistros
  | mandoSupremo
  | derechoDeGracia
  | altoPatronazgo
  | acreditacionEmbajadores
  | consentimientoTratados
  | declaracionGuerra | paz
  | distribucionDotacion
  | nombramientoCasa | relevoCasa
  deriving DecidableEq, Repr

/-- Todos los actos. -/
def Acto.todos : List Acto :=
  [.sancion, .promulgacion, .convocatoriaCortes, .disolucionCortes,
   .convocatoriaElecciones, .disolucionArt99, .convocatoriaReferendum,
   .propuestaCandidato, .nombramientoPresidente, .cesePresidente,
   .nombramientoMinistro, .separacionMinistro, .expedicionDecretos,
   .empleosCivilesYMilitares, .honoresYDistinciones, .presidenciaConsejoMinistros,
   .mandoSupremo, .derechoDeGracia, .altoPatronazgo, .acreditacionEmbajadores,
   .consentimientoTratados, .declaracionGuerra, .paz, .distribucionDotacion,
   .nombramientoCasa, .relevoCasa]

theorem Acto.mem_todos (a : Acto) : a ∈ Acto.todos := by cases a <;> decide

/-- Apartado que atribuye el acto al Rey. -/
def Acto.fundamento : Acto → Ref
  | .acreditacionEmbajadores => art 63 1
  | .consentimientoTratados => art 63 2
  | .declaracionGuerra | .paz => art 63 3
  | .distribucionDotacion => art 65 1
  | .nombramientoCasa | .relevoCasa => art 65 2
  | _ => art 62

/-- Atribución del art. 62 que el acto ejerce; `none` para los actos de los
arts. 63 y 65. -/
def Acto.atribucion : Acto → Option Atribucion
  | .sancion | .promulgacion => some .sancionarYPromulgar
  | .convocatoriaCortes | .disolucionCortes | .convocatoriaElecciones
  | .disolucionArt99 => some .convocarYDisolverCortes
  | .convocatoriaReferendum => some .convocarReferendum
  | .propuestaCandidato | .nombramientoPresidente | .cesePresidente =>
    some .presidenteDelGobierno
  | .nombramientoMinistro | .separacionMinistro => some .miembrosDelGobierno
  | .expedicionDecretos | .empleosCivilesYMilitares | .honoresYDistinciones =>
    some .decretosEmpleosYHonores
  | .presidenciaConsejoMinistros => some .serInformado
  | .mandoSupremo => some .mandoSupremo
  | .derechoDeGracia => some .derechoDeGracia
  | .altoPatronazgo => some .altoPatronazgo
  | _ => none

/-- Presupuesto que el texto impone a un acto del Rey. Los que dependen de
otro Título o de la ley (`terminosDeLaConstitucion`, `casoPrevistoEnLaConstitucion`,
`arregloALaLey`, `conformidadConConstitucionYLeyes`) entran como hechos del
caso: quien evalúa el acto afirma que se cumplen. -/
inductive Condicion where
  /-- "a propuesta de" (art. 62 e). -/
  | propuestaDe (o : Organo)
  /-- "a petición de" (art. 62 g). -/
  | peticionDe (o : Organo)
  /-- "previa autorización de" (art. 63.3). -/
  | autorizacionDe (o : Organo)
  /-- "en los términos previstos en la Constitución" (art. 62 b y d). -/
  | terminosDeLaConstitucion
  /-- "en los casos previstos en la Constitución" (art. 62 c). -/
  | casoPrevistoEnLaConstitucion
  /-- "acordados en" (art. 62 f: decretos acordados en el Consejo de
  Ministros). -/
  | acuerdoDe (o : Organo)
  /-- "con arreglo a las leyes" (art. 62 f) y "con arreglo a la ley"
  (art. 62 i). -/
  | arregloALaLey
  /-- "cuando lo estime oportuno" (art. 62 g): apreciación del propio Rey. -/
  | estimacionDelRey
  /-- "de conformidad con la Constitución y las leyes" (art. 63.2). -/
  | conformidadConConstitucionYLeyes
  deriving DecidableEq, Repr

/-- Quién puede refrendar (art. 64.1). `Base.Organo` no tiene al Presidente
del Congreso ni a los Ministros. -/
inductive Refrendante where
  | presidenteGobierno
  | ministroCompetente
  | presidenteCongreso
  deriving DecidableEq, Repr

/-- Sujetos a los que puede exigirse responsabilidad por un acto del Rey
(arts. 56.3 y 64.2). -/
inductive Sujeto where
  | rey
  | refrendante (x : Refrendante)
  deriving DecidableEq, Repr

/-- Funciones constitucionales que el art. 58 veda o permite al consorte. -/
inductive FuncionConstitucional where
  | regencia
  | actoDelRey (a : Acto)
  deriving DecidableEq, Repr

/-- Art. 61: contenido de los juramentos. -/
inductive Compromiso where
  /-- "desempeñar fielmente sus funciones". -/
  | desempenarFielmenteFunciones
  /-- "guardar y hacer guardar la Constitución y las leyes". -/
  | guardarConstitucionYLeyes
  /-- "respetar los derechos de los ciudadanos y de las Comunidades
  Autónomas". -/
  | respetarDerechos
  /-- "fidelidad al Rey". -/
  | fidelidadAlRey
  deriving DecidableEq, Repr

/-- Art. 61: quién jura. -/
inductive Jurante where
  | rey | principeHeredero | regente
  deriving DecidableEq, Repr

/-- Art. 61: cuándo se jura. -/
inductive Ocasion where
  | proclamacionAnteCortes | mayoriaDeEdad | tomaDeFunciones
  deriving DecidableEq, Repr

/-- Art. 57.5: materias sucesorias que resuelve la ley que el precepto
reserva. -/
inductive MateriaSucesoria where
  | abdicacion | renuncia | dudaDeHecho | dudaDeDerecho
  deriving DecidableEq, Repr

/-- Art. 59: hecho que pone término a una Regencia. -/
inductive TerminoRegencia where
  /-- Art. 59.1: "durante el tiempo de la minoría de edad del Rey". -/
  | mayoriaDeEdadDelRey
  /-- Art. 59.2: "hasta que el Príncipe heredero alcance la mayoría de edad". -/
  | mayoriaDeEdadDelHeredero
  /-- Deja de haber inhabilitación reconocida. -/
  | finDeLaInhabilitacion
  deriving DecidableEq, Repr

/-- Art. 56.3: lo que cabría pretender frente al Rey. -/
inductive Exigencia where
  /-- Proceder contra su persona: lo impide la inviolabilidad. -/
  | procesoContraSuPersona
  /-- Hacerle responder de sus actos: lo impide la no sujeción a
  responsabilidad. -/
  | responsabilidadPorSusActos
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Título II como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Art. 56.1: el Rey es el Jefe del Estado. -/
  jefeDelEstado : Organo
  /-- Art. 56.2: título del Rey. -/
  tituloRey : String
  /-- Art. 56.2: puede usar los demás títulos que correspondan a la Corona. -/
  otrosTitulosCorona : Bool
  /-- Art. 56.3: la persona del Rey es inviolable. -/
  reyInviolable : Bool
  /-- Art. 56.3: la persona del Rey está sujeta a responsabilidad. -/
  reyResponsable : Bool
  /-- Art. 57.1: `Persona.id` de S. M. Don Juan Carlos I de Borbón, en cuyos
  sucesores es hereditaria la Corona. Todo árbol genealógico parte de él. -/
  fundador : Nat
  /-- Art. 57.1: sexo preferido en el mismo grado; `none` si no hay
  preferencia y solo decide la edad. -/
  sexoPreferido : Option Sexo
  /-- Art. 57.2: dignidad del Príncipe heredero. -/
  tituloHeredero : String
  /-- Art. 57.3: quién provee a la sucesión extinguidas todas las líneas. -/
  proveeExtincion : Organo
  /-- Art. 57.4: órganos cuya prohibición expresa del matrimonio excluye de
  la sucesión; hace falta la de todos. -/
  prohibenMatrimonio : List Organo
  /-- Art. 57.4: la exclusión alcanza a los descendientes. -/
  exclusionAlcanzaDescendientes : Bool
  /-- Art. 57.5: clase de norma que resuelve las materias sucesorias. -/
  normaSucesion : Norma
  /-- Art. 57.5: materias que resuelve esa norma. -/
  materiasNormaSucesion : List MateriaSucesoria
  /-- Art. 58: funciones constitucionales que puede asumir el consorte. -/
  funcionesConsorte : List FuncionConstitucional
  /-- Art. 59.1: progenitores del Rey llamados a la Regencia, sin orden entre
  ellos. -/
  regenciaProgenitores : List Progenitor
  /-- Art. 59.1: término de la Regencia por minoría de edad del Rey. -/
  terminoRegenciaMinoria : TerminoRegencia
  /-- Art. 59.2: término de la Regencia que se abre, como en el art. 59.1,
  por ser menor el Príncipe heredero. -/
  terminoRegenciaHerederoMenor : TerminoRegencia
  /-- Art. 59.3: quién nombra la Regencia a falta de persona llamada. -/
  nombraRegencia : Organo
  /-- Art. 59.3: número de personas que pueden componer la Regencia nombrada. -/
  composicionRegenciaElectiva : List Nat
  /-- Art. 59.4: requisitos para ejercer la Regencia. -/
  requisitosRegente : List Requisito
  /-- Art. 59.5: en nombre de quién se ejerce la Regencia. -/
  regenciaEnNombreDe : Organo
  /-- Art. 60.1: requisitos del tutor nombrado en testamento. -/
  requisitosTutorTestamentario : List Requisito
  /-- Art. 60.1: progenitores llamados a la tutela a falta de testamento, sin
  orden entre ellos. -/
  tutelaProgenitores : List Progenitor
  /-- Art. 60.1: el progenitor solo es tutor mientras permanezca viudo. -/
  tutelaExigeViudedad : Bool
  /-- Art. 60.1: quién nombra tutor en defecto de los anteriores. -/
  nombraTutor : Organo
  /-- Art. 60.1: parientes en quienes pueden acumularse Regencia y tutela. -/
  acumulanRegenciaYTutela : List Parentesco
  /-- Art. 60.2: la tutela es incompatible con todo cargo o representación
  política. -/
  tutelaIncompatibleConCargoPolitico : Bool
  /-- Art. 61.1: juramento del Rey. -/
  juramentoRey : List Compromiso
  /-- Art. 61.2: quiénes prestan "el mismo juramento". -/
  juranElMismo : List Jurante
  /-- Art. 61.2: lo que esos añaden al juramento del Rey. -/
  juramentoAnadido : List Compromiso
  /-- Art. 61: ocasión en que jura cada uno. -/
  ocasionJuramento : List (Jurante × Ocasion)
  /-- Art. 62: atribuciones que corresponden al Rey. -/
  atribuciones : List Atribucion
  /-- Arts. 62 b) a g), 62 i), 63.2 y 63.3: presupuestos de cada acto. -/
  condiciones : List (Acto × Condicion)
  /-- Art. 62 i): la ley puede autorizar indultos generales. -/
  indultosGenerales : Bool
  /-- Art. 63: actos de relación internacional que corresponden al Rey. -/
  actosInternacionales : List Acto
  /-- Art. 63.1: ante quién están acreditados los representantes extranjeros
  en España. -/
  acreditadosAnte : Organo
  /-- Art. 64.1: quién refrenda por regla general. -/
  refrendoGeneral : List Refrendante
  /-- Art. 64.1: actos de la regla general en los que cabe el refrendo de un
  Ministro competente ("en su caso"). -/
  refrendoMinisterial : List Acto
  /-- Art. 64.1: actos que refrenda el Presidente del Congreso. -/
  refrendoPresidenteCongreso : List Acto
  /-- Arts. 56.3 y 65.2: actos válidos sin refrendo. -/
  sinRefrendo : List Acto
  /-- Art. 64.2: de los actos del Rey responde quien los refrenda. -/
  respondeRefrendante : Bool
  /-- Art. 65.1: la dotación sale de los Presupuestos del Estado, que
  aprueban las Cortes. -/
  dotacionAprobadaPor : Organo
  /-- Art. 65: actos del Rey sobre su dotación y su Casa. -/
  actosCasa : List Acto
  /-- Arts. 65.1 y 65.2: actos que el Rey realiza "libremente": sin
  propuesta, petición, autorización ni conformidad de otro órgano. -/
  actosLibres : List Acto
  deriving Repr

/-- El Título II en vigor.

INTERPRETACIÓN (art. 56.3): "inviolable" y "no está sujeta a responsabilidad"
son dos garantías, cada una con su campo: la primera impide proceder contra
la persona del Rey y la segunda hacerle responder de sus actos. Se rechaza
leerlas como una sola, que dejaría sin dato propio la inviolabilidad.

INTERPRETACIÓN (art. 57.1): `fundador := 0` es una convención del modelo: los
árboles genealógicos dan a S. M. Don Juan Carlos I de Borbón el identificador
0. El texto lo nombra; el número no viene del texto.

INTERPRETACIÓN (art. 57.4): "contra la expresa prohibición del Rey y de las
Cortes Generales" exige las dos prohibiciones. Se rechaza la lectura
disyuntiva, en la que bastaría la de uno de los dos.

INTERPRETACIÓN (art. 58): la tutela del art. 60.1 no cuenta como "función
constitucional" vedada al consorte, porque el propio art. 60.1 llama al padre
o a la madre. Se rechaza leer el art. 58 como límite de la tutela.

INTERPRETACIÓN (art. 59.1): "el padre o la madre" no fija preferencia entre
ambos. Cuando los dos viven y pueden ser Regentes el modelo devuelve a ambos
como candidatos (`Regencia.concurrencia`) y no elige. Se rechaza seguir el
orden de mención, primero el padre: añadiría una preferencia que el texto
solo establece, por sexo, para la sucesión del art. 57.1. La misma lectura
vale para "el padre o la madre" de la tutela del art. 60.1.

INTERPRETACIÓN (arts. 56.3 y 65): la excepción al refrendo es solo "lo
dispuesto en el artículo 65, 2". La libre distribución de la dotación del
art. 65.1 es un acto del Rey no exceptuado y sigue la regla general. Se
rechaza extender la excepción a todo el art. 65.

INTERPRETACIÓN (art. 62 b): "en los términos previstos en la Constitución"
cierra la letra y alcanza a sus tres verbos: convocar las Cortes, disolverlas
y convocar elecciones. Se rechaza limitarlo a la convocatoria de elecciones,
que dejaría la disolución sin presupuesto alguno.

INTERPRETACIÓN (art. 62 d): "en los términos previstos en la Constitución"
alcanza a la propuesta del candidato, a su nombramiento ("en su caso") y al
fin de sus funciones. Se rechaza limitarlo al cese.

INTERPRETACIÓN (art. 62 f): "con arreglo a las leyes" alcanza a conferir
empleos y a conceder honores y distinciones; los decretos tienen su propio
presupuesto, haber sido "acordados en el Consejo de Ministros". Se rechaza
limitar la remisión a las leyes a los honores.

INTERPRETACIÓN (art. 62 g): "cuando lo estime oportuno" y "a petición del
Presidente del Gobierno" son dos presupuestos acumulados de la presidencia
del Consejo de Ministros. Se rechaza que la sola petición obligue al Rey a
presidir.

INTERPRETACIÓN (art. 64.1): "y, en su caso, por los Ministros competentes" no
dice cuál es el caso; el modelo lo registra acto por acto en
`refrendoMinisterial`. En el texto vigente cabe el refrendo ministerial en
todo acto de la regla general salvo en los que el propio Título II pone en
manos del Presidente del Gobierno: nombrar y separar Ministros "a propuesta
de su Presidente" (art. 62 e) y presidir el Consejo "a petición del
Presidente del Gobierno" (art. 62 g), que solo él refrenda. Que el Ministro
que firma sea el competente por la materia es un hecho que afirma quien
presenta el refrendo (`Refrendante.ministroCompetente`). Se rechaza hacer
intercambiables a Presidente y Ministro en todo acto, y se rechaza exigir
siempre ambos refrendos. -/
def vigente : Reglas where
  jefeDelEstado := .rey
  tituloRey := "Rey de España"
  otrosTitulosCorona := true
  reyInviolable := true
  reyResponsable := false
  fundador := 0
  sexoPreferido := some .varon
  tituloHeredero := "Príncipe de Asturias"
  proveeExtincion := .cortesGenerales
  prohibenMatrimonio := [.rey, .cortesGenerales]
  exclusionAlcanzaDescendientes := true
  normaSucesion := .leyOrganica
  materiasNormaSucesion := [.abdicacion, .renuncia, .dudaDeHecho, .dudaDeDerecho]
  funcionesConsorte := [.regencia]
  regenciaProgenitores := [.padre, .madre]
  terminoRegenciaMinoria := .mayoriaDeEdadDelRey
  terminoRegenciaHerederoMenor := .mayoriaDeEdadDelHeredero
  nombraRegencia := .cortesGenerales
  composicionRegenciaElectiva := [1, 3, 5]
  requisitosRegente := [.espanol, .mayorDeEdad]
  regenciaEnNombreDe := .rey
  requisitosTutorTestamentario := [.mayorDeEdad, .espanolDeNacimiento]
  tutelaProgenitores := [.padre, .madre]
  tutelaExigeViudedad := true
  nombraTutor := .cortesGenerales
  acumulanRegenciaYTutela := [.padre, .madre, .ascendienteDirecto]
  tutelaIncompatibleConCargoPolitico := true
  juramentoRey := [.desempenarFielmenteFunciones, .guardarConstitucionYLeyes,
    .respetarDerechos]
  juranElMismo := [.principeHeredero, .regente]
  juramentoAnadido := [.fidelidadAlRey]
  ocasionJuramento := [(.rey, .proclamacionAnteCortes),
    (.principeHeredero, .mayoriaDeEdad), (.regente, .tomaDeFunciones)]
  atribuciones := [.sancionarYPromulgar, .convocarYDisolverCortes,
    .convocarReferendum, .presidenteDelGobierno, .miembrosDelGobierno,
    .decretosEmpleosYHonores, .serInformado, .mandoSupremo, .derechoDeGracia,
    .altoPatronazgo]
  condiciones := [
    (.convocatoriaCortes, .terminosDeLaConstitucion),
    (.disolucionCortes, .terminosDeLaConstitucion),
    (.convocatoriaElecciones, .terminosDeLaConstitucion),
    (.disolucionArt99, .terminosDeLaConstitucion),
    (.convocatoriaReferendum, .casoPrevistoEnLaConstitucion),
    (.propuestaCandidato, .terminosDeLaConstitucion),
    (.nombramientoPresidente, .terminosDeLaConstitucion),
    (.cesePresidente, .terminosDeLaConstitucion),
    (.nombramientoMinistro, .propuestaDe .presidenteGobierno),
    (.separacionMinistro, .propuestaDe .presidenteGobierno),
    (.expedicionDecretos, .acuerdoDe .consejoMinistros),
    (.empleosCivilesYMilitares, .arregloALaLey),
    (.honoresYDistinciones, .arregloALaLey),
    (.presidenciaConsejoMinistros, .estimacionDelRey),
    (.presidenciaConsejoMinistros, .peticionDe .presidenteGobierno),
    (.derechoDeGracia, .arregloALaLey),
    (.consentimientoTratados, .conformidadConConstitucionYLeyes),
    (.declaracionGuerra, .autorizacionDe .cortesGenerales),
    (.paz, .autorizacionDe .cortesGenerales)]
  indultosGenerales := false
  actosInternacionales := [.acreditacionEmbajadores, .consentimientoTratados,
    .declaracionGuerra, .paz]
  acreditadosAnte := .rey
  refrendoGeneral := [.presidenteGobierno, .ministroCompetente]
  refrendoMinisterial := [.sancion, .promulgacion, .convocatoriaCortes,
    .disolucionCortes, .convocatoriaElecciones, .convocatoriaReferendum,
    .cesePresidente, .expedicionDecretos, .empleosCivilesYMilitares,
    .honoresYDistinciones, .mandoSupremo, .derechoDeGracia, .altoPatronazgo,
    .acreditacionEmbajadores, .consentimientoTratados, .declaracionGuerra, .paz,
    .distribucionDotacion]
  refrendoPresidenteCongreso := [.propuestaCandidato, .nombramientoPresidente,
    .disolucionArt99]
  sinRefrendo := [.nombramientoCasa, .relevoCasa]
  respondeRefrendante := true
  dotacionAprobadaPor := .cortesGenerales
  actosCasa := [.distribucionDotacion, .nombramientoCasa, .relevoCasa]
  actosLibres := [.distribucionDotacion, .nombramientoCasa, .relevoCasa]

/-! ## Sucesión (art. 57) -/

/-- Art. 57.4: la persona contrajo matrimonio contra la prohibición expresa
de todos los órganos que el precepto nombra. -/
def Reglas.excluido (r : Reglas) (p : Persona) : Bool :=
  !r.prohibenMatrimonio.isEmpty &&
  r.prohibenMatrimonio.all (p.matrimonioProhibidoPor.contains ·)

/-- Arts. 57.1, 57.4 y 57.5: la persona puede ser llamada al trono: vive, la
ley orgánica no la ha apartado por abdicación o renuncia y no está excluida.
Quien tiene la renuncia pendiente sigue siendo llamable; la duda la recoge
`Reglas.dudas`. -/
def Reglas.llamable (r : Reglas) (p : Persona) : Bool :=
  p.vivo && !p.renuncia.aparta && !r.excluido p

/-- Arts. 57.4 y 57.5: la línea entera de la persona queda fuera: por la
exclusión del art. 57.4, que alcanza a "sus descendientes", o porque la ley
orgánica que resolvió su renuncia apartó también a su línea. -/
def Reglas.lineaFuera (r : Reglas) (p : Persona) : Bool :=
  (r.excluido p && r.exclusionAlcanzaDescendientes) || p.renuncia.apartaLinea

/-- Quien puede ser llamado no tiene su línea fuera. -/
theorem Reglas.lineaFuera_of_llamable (r : Reglas) (p : Persona)
    (h : r.llamable p = true) : r.lineaFuera p = false := by
  simp only [Reglas.llamable, Bool.and_eq_true, Bool.not_eq_true'] at h
  cases hr : p.renuncia <;>
    simp_all [Reglas.lineaFuera, Renuncia.aparta, Renuncia.apartaLinea]

/-- Art. 57.1: entre hermanos (mismo grado de la misma línea), `a` es
preferido a `b`: "el varón a la mujer, y en el mismo sexo, la persona de más
edad a la de menos". Sin sexo preferido solo decide la edad. Si los datos no
deciden, no prefiere a ninguno (`Reglas.empate`). -/
def Reglas.prefiere (r : Reglas) (a b : Persona) : Bool :=
  match r.sexoPreferido with
  | some s => if a.sexo = b.sexo then decide (a.nacimiento < b.nacimiento) else a.sexo == s
  | none => decide (a.nacimiento < b.nacimiento)

/-- Art. 57.1: los datos no deciden cuál de los dos hermanos es preferido. -/
def Reglas.empate (r : Reglas) (a b : Persona) : Bool :=
  !r.prefiere a b && !r.prefiere b a

/-- La línea de un hijo: su cabeza y los llamados dentro de ella, ya en
orden. -/
abbrev Rama := Persona × List Persona

/-- Coloca una línea entre las ya ordenadas, detrás de las preferidas a ella. -/
def Reglas.insertar (r : Reglas) (x : Rama) : List Rama → List Rama
  | [] => [x]
  | y :: ys => if r.prefiere y.1 x.1 then y :: r.insertar x ys else x :: y :: ys

/-- Ordena las líneas de los hermanos por la preferencia del art. 57.1. -/
def Reglas.ordenar (r : Reglas) : List Rama → List Rama
  | [] => []
  | x :: xs => r.insertar x (r.ordenar xs)

mutual
/-- Art. 57.1: llamados dentro de la línea que encabeza una persona, en orden.
Va primero ella ("el grado más próximo al más remoto") y después las líneas
de sus hijos, cada una entera antes de la siguiente ("la línea anterior a las
posteriores"). Si ella no es llamable, sus descendientes ocupan su lugar
("representación"). Arts. 57.4 y 57.5: la línea que queda fuera
(`Reglas.lineaFuera`) no aporta a nadie.

INTERPRETACIÓN (art. 57.1): la preferencia del varón y la de la edad operan
"en el mismo grado" de "la misma línea", es decir, entre hermanos; ordenan las
líneas, y dentro de cada línea se repite la regla. Así la hija del
primogénito precede al hermano varón de este. Se rechaza la lectura agnaticia
en la que cualquier varón de una línea posterior precede a una mujer de la
anterior, que contradice "preferida siempre la línea anterior".

INTERPRETACIÓN (art. 57.4): "sus descendientes" son todos los del árbol, sin
distinguir los nacidos antes del matrimonio prohibido. -/
def Reglas.llamados (r : Reglas) : Arbol → List Persona
  | .nodo p hijos =>
    if r.lineaFuera p then []
    else (if r.llamable p then [p] else []) ++
      (r.ordenar (r.ramas hijos)).flatMap (·.2)
/-- Las líneas de una lista de hermanos, sin ordenar. -/
def Reglas.ramas (r : Reglas) : List Arbol → List Rama
  | [] => []
  | t :: ts => (t.persona, r.llamados t) :: r.ramas ts
end

/-- Art. 57.1: el orden regular entre los descendientes de la raíz del árbol,
sin comprobar todavía que la raíz sea el fundador ni que no haya dudas; eso
lo hace `Reglas.ordenCierto`.

INTERPRETACIÓN (art. 57.1): la raíz es el causante de quien parten las líneas
("los sucesores de S. M. Don Juan Carlos I de Borbón") y no figura en el
orden, porque nadie es sucesor de sí mismo; quien ocupa el trono sí figura
mientras sea llamable. Se rechaza poner al fundador a la cabeza del orden. -/
def Reglas.orden (r : Reglas) (a : Arbol) : List Persona :=
  (r.ordenar (r.ramas a.hijos)).flatMap (·.2)

/-- Art. 57.1: el árbol parte del fundador de la dinastía que el precepto
nombra. -/
def Reglas.deLaDinastia (r : Reglas) (a : Arbol) : Bool :=
  a.persona.id == r.fundador

/-- Art. 57.5: una duda "que ocurra en el orden de sucesión" y que el modelo
no resuelve. -/
inductive Duda where
  /-- Dos hermanos con líneas llamadas entre los que los datos no deciden
  quién es preferido (mismo sexo, o sin preferencia de sexo, y misma fecha). -/
  | empate (a b : Persona)
  /-- Abdicación o renuncia que la ley orgánica aún no ha resuelto. -/
  | renunciaPendiente (p : Persona)
  deriving DecidableEq, Repr

/-- Art. 57.5: materia a la que pertenece la duda. -/
def Duda.materia : Duda → MateriaSucesoria
  | .empate .. => .dudaDeHecho
  | .renunciaPendiente p =>
    match p.renuncia with
    | .pendiente true => .abdicacion
    | _ => .renuncia

/-- Art. 57.1: empates entre las líneas de unos hermanos. Solo cuentan las
líneas que aportan algún llamado. -/
def Reglas.empates (r : Reglas) : List Rama → List Duda
  | [] => []
  | x :: xs =>
    ((xs.filter fun y => !x.2.isEmpty && !y.2.isEmpty && r.empate x.1 y.1).map
      fun y => Duda.empate x.1 y.1) ++ r.empates xs

mutual
/-- Art. 57.5: dudas dentro de la línea que encabeza una persona. -/
def Reglas.dudasLinea (r : Reglas) : Arbol → List Duda
  | .nodo p hijos =>
    if r.lineaFuera p then []
    else (if r.llamable p && p.renuncia.estaPendiente then [.renunciaPendiente p] else []) ++
      r.empates (r.ramas hijos) ++ r.dudasLineas hijos
/-- Dudas dentro de las líneas de unos hermanos. -/
def Reglas.dudasLineas (r : Reglas) : List Arbol → List Duda
  | [] => []
  | t :: ts => r.dudasLinea t ++ r.dudasLineas ts
end

/-- Arts. 57.1 y 57.5: dudas sin resolver en el orden de sucesión: hermanos
entre los que los datos no deciden y renuncias pendientes de ley orgánica.

INTERPRETACIÓN (art. 57.5): cualquier duda pendiente en el árbol, afecte o no
al primer llamado, deja el orden sin determinar hasta que la ley orgánica la
resuelva, porque el precepto remite "cualquier duda de hecho o de derecho que
ocurra en el orden de sucesión". Se rechaza resolverla en el modelo por el
orden en que el árbol lista a los hermanos. -/
def Reglas.dudas (r : Reglas) (a : Arbol) : List Duda :=
  r.empates (r.ramas a.hijos) ++ r.dudasLineas a.hijos

/-- Art. 57.5: clase de norma que resuelve la materia, si el precepto la
reserva. -/
def Reglas.normaPara (r : Reglas) (m : MateriaSucesoria) : Option Norma :=
  if r.materiasNormaSucesion.contains m then some r.normaSucesion else none

/-- Art. 57.5: clase de norma que resuelve la duda. -/
def Reglas.resuelve (r : Reglas) (d : Duda) : Option Norma := r.normaPara d.materia

/-- Arts. 57.1 y 57.5: el orden de sucesión está determinado: el árbol parte
del fundador y no hay dudas pendientes. -/
def Reglas.cierto (r : Reglas) (a : Arbol) : Bool :=
  r.deLaDinastia a && (r.dudas a).isEmpty

/-- Arts. 57.1 y 57.5: el orden de sucesión cuando está determinado; vacío si
el árbol no parte del fundador o hay dudas pendientes (`Reglas.provision`
distingue los casos). -/
def Reglas.ordenCierto (r : Reglas) (a : Arbol) : List Persona :=
  if r.cierto a then r.orden a else []

/-- Art. 57.1: la persona llamada al trono cuando queda vacante, si el orden
está determinado. -/
def Reglas.sucesor (r : Reglas) (a : Arbol) : Option Persona := (r.ordenCierto a).head?

/-- Art. 57.1: el orden de sucesión detrás de quien reina. -/
def Reglas.ordenTras (r : Reglas) (a : Arbol) (rey : Persona) : List Persona :=
  (r.ordenCierto a).filter (·.id != rey.id)

/-- Art. 57.2: el Príncipe heredero es el primer llamado detrás del Rey, en
cada momento ("desde su nacimiento o desde que se produzca el hecho que
origine el llamamiento"); a él corresponde `tituloHeredero`. -/
def Reglas.principeHeredero (r : Reglas) (a : Arbol) (rey : Persona) : Option Persona :=
  (r.ordenTras a rey).head?

/-- Cómo se cubre el trono vacante. -/
inductive Provision where
  /-- Art. 57.1: por llamamiento. -/
  | llamado (p : Persona)
  /-- Art. 57.3: provee el órgano indicado. -/
  | provee (o : Organo)
  /-- Art. 57.5: hay dudas que debe resolver antes la norma reservada
  (`Reglas.resuelve`). -/
  | pendiente (dudas : List Duda)
  /-- Art. 57.1: el árbol no parte del fundador de la dinastía; de él no
  resulta llamamiento alguno. -/
  | sinTitulo
  deriving DecidableEq, Repr

/-- Arts. 57.1, 57.3 y 57.5: sucede el primer llamado entre los sucesores del
fundador; si hay dudas, quedan pendientes de la norma reservada; extinguidas
todas las líneas, provee el órgano del art. 57.3. -/
def Reglas.provision (r : Reglas) (a : Arbol) : Provision :=
  if !r.deLaDinastia a then .sinTitulo
  else if !(r.dudas a).isEmpty then .pendiente (r.dudas a)
  else
    match (r.orden a).head? with
    | some p => .llamado p
    | none => .provee r.proveeExtincion

/-! ### Propiedades del orden -/

theorem Reglas.mem_insertar (r : Reglas) (x y : Rama) (l : List Rama) :
    y ∈ r.insertar x l ↔ y = x ∨ y ∈ l := by
  induction l with
  | nil => simp [Reglas.insertar]
  | cons z zs ih =>
    simp only [Reglas.insertar]
    split
    · simp only [List.mem_cons, ih]
      constructor
      · rintro (h | h | h) <;> simp [h]
      · rintro (h | h | h) <;> simp [h]
    · simp

theorem Reglas.mem_ordenar (r : Reglas) (y : Rama) (l : List Rama) :
    y ∈ r.ordenar l ↔ y ∈ l := by
  induction l with
  | nil => simp [Reglas.ordenar]
  | cons z zs ih => simp [Reglas.ordenar, Reglas.mem_insertar, ih]

mutual
/-- Solo figuran en una línea personas llamables. -/
theorem Reglas.llamados_llamable (r : Reglas) :
    (t : Arbol) → ∀ q ∈ r.llamados t, r.llamable q = true
  | .nodo p hijos => by
    intro q hq
    simp only [Reglas.llamados] at hq
    split at hq
    · simp at hq
    · rw [List.mem_append] at hq
      rcases hq with hq | hq
      · split at hq <;> simp_all
      · rw [List.mem_flatMap] at hq
        obtain ⟨x, hx, hqx⟩ := hq
        exact r.ramas_llamable hijos x ((r.mem_ordenar x _).1 hx) q hqx
theorem Reglas.ramas_llamable (r : Reglas) :
    (ts : List Arbol) → ∀ x ∈ r.ramas ts, ∀ q ∈ x.2, r.llamable q = true
  | [] => by simp [Reglas.ramas]
  | t :: ts => by
    intro x hx q hq
    simp only [Reglas.ramas, List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact r.llamados_llamable t q hq
    · exact r.ramas_llamable ts x hx q hq
end

/-- Todo el que figura en el orden de sucesión vive, no ha sido apartado por
abdicación o renuncia y no está excluido, con cualesquiera reglas y cualquier
árbol. -/
theorem Reglas.orden_llamable (r : Reglas) (a : Arbol) (q : Persona)
    (hq : q ∈ r.orden a) : r.llamable q = true := by
  simp only [Reglas.orden, List.mem_flatMap] at hq
  obtain ⟨x, hx, hqx⟩ := hq
  exact r.ramas_llamable a.hijos x ((r.mem_ordenar x _).1 hx) q hqx

/-- Art. 57.4: nadie excluido figura en el orden de sucesión. -/
theorem Reglas.excluido_fuera_del_orden (r : Reglas) (a : Arbol) (q : Persona)
    (h : r.excluido q = true) : q ∉ r.orden a := by
  intro hq
  have := r.orden_llamable a q hq
  simp [Reglas.llamable, h] at this

/-- Art. 57.4: la exclusión arrastra a los descendientes: la línea de un
excluido queda vacía, tenga los hijos que tenga. -/
theorem Reglas.excluido_arrastra (r : Reglas) (p : Persona) (hijos : List Arbol)
    (he : r.excluido p = true) (hd : r.exclusionAlcanzaDescendientes = true) :
    r.llamados (.nodo p hijos) = [] := by
  simp [Reglas.llamados, Reglas.lineaFuera, he, hd]

/-- Art. 57.5: la renuncia que la ley orgánica resolvió con alcance a los
descendientes deja vacía la línea; la que resolvió solo para el renunciante
deja a sus descendientes en su lugar. -/
theorem Reglas.renuncia_resuelta (r : Reglas) (p : Persona) (hijos : List Arbol) :
    (p.renuncia = .resuelta true → r.llamados (.nodo p hijos) = []) ∧
    (p.renuncia = .resuelta false → r.excluido p = false →
      r.llamados (.nodo p hijos) = r.orden (.nodo p hijos)) := by
  constructor
  · intro h
    simp [Reglas.llamados, Reglas.lineaFuera, Renuncia.apartaLinea, h]
  · intro h he
    simp [Reglas.llamados, Reglas.lineaFuera, Reglas.llamable, Renuncia.apartaLinea,
      Renuncia.aparta, Reglas.orden, h, he]

/-- El sucesor es único: el llamamiento designa a lo sumo a una persona. -/
theorem Reglas.sucesor_unico (r : Reglas) (a : Arbol) (p q : Persona)
    (hp : r.sucesor a = some p) (hq : r.sucesor a = some q) : p = q := by
  rw [hp] at hq; exact Option.some.inj hq

/-- El sucesor encabeza el orden y es llamable. -/
theorem Reglas.sucesor_llamable (r : Reglas) (a : Arbol) (p : Persona)
    (h : r.sucesor a = some p) : r.llamable p = true := by
  apply r.orden_llamable a
  simp only [Reglas.sucesor, Reglas.ordenCierto] at h
  split at h
  · exact List.mem_of_head? h
  · simp at h

/-- Arts. 57.1 y 57.5: solo hay sucesor si el árbol parte del fundador y no
queda ninguna duda pendiente. -/
theorem Reglas.sucesor_cierto (r : Reglas) (a : Arbol) (p : Persona)
    (h : r.sucesor a = some p) : r.deLaDinastia a = true ∧ r.dudas a = [] := by
  simp only [Reglas.sucesor, Reglas.ordenCierto] at h
  split at h
  · rename_i hc
    simpa [Reglas.cierto] using hc
  · simp at h

/-- Art. 57.1: de un árbol que no parte del fundador no resulta llamamiento. -/
theorem Reglas.sin_fundador_sin_titulo (r : Reglas) (a : Arbol)
    (h : r.deLaDinastia a = false) :
    r.provision a = .sinTitulo ∧ r.sucesor a = none := by
  simp [Reglas.provision, Reglas.sucesor, Reglas.ordenCierto, Reglas.cierto, h]

/-- El trono se cubre por llamamiento exactamente cuando hay sucesor. -/
theorem Reglas.provision_llamado (r : Reglas) (a : Arbol) (p : Persona) :
    r.provision a = .llamado p ↔ r.sucesor a = some p := by
  simp only [Reglas.provision, Reglas.sucesor, Reglas.ordenCierto, Reglas.cierto]
  by_cases hd : r.deLaDinastia a = true
  · by_cases he : (r.dudas a).isEmpty = true
    · simp only [hd, he]
      cases r.orden a <;> simp
    · simp [hd, he]
  · simp [hd]

/-- Art. 57.3: el órgano del art. 57.3 provee exactamente cuando el orden
está determinado y no queda nadie llamado. -/
theorem Reglas.provision_extincion (r : Reglas) (a : Arbol) :
    r.provision a = .provee r.proveeExtincion ↔ r.cierto a = true ∧ r.orden a = [] := by
  simp only [Reglas.provision, Reglas.cierto]
  by_cases hd : r.deLaDinastia a = true
  · by_cases he : (r.dudas a).isEmpty = true
    · simp only [hd, he]
      cases r.orden a <;> simp
    · simp [hd, he]
  · simp [hd]

/-- La preferencia es asimétrica: nunca se prefiere a la vez a cada uno de
dos hermanos sobre el otro. -/
theorem Reglas.prefiere_asimetrica (r : Reglas) (a b : Persona)
    (h : r.prefiere a b = true) : r.prefiere b a = false := by
  simp only [Reglas.prefiere] at *
  split at h
  · rename_i s
    by_cases hs : a.sexo = b.sexo
    · simp only [hs, ite_true, decide_eq_true_eq] at h
      simp only [hs, ite_true, decide_eq_false_iff_not]; omega
    · have hs' : ¬ b.sexo = a.sexo := fun e => hs e.symm
      simp only [hs, ite_false, beq_iff_eq] at h
      simp only [hs', ite_false, beq_eq_false_iff_ne, ne_eq]
      exact fun e => hs (h.trans e.symm)
  · simp only [decide_eq_true_eq] at h
    simp only [decide_eq_false_iff_not]; omega

/-- La preferencia decide entre dos hermanos nacidos en fechas distintas. -/
theorem Reglas.prefiere_total (r : Reglas) (a b : Persona)
    (h : a.nacimiento ≠ b.nacimiento) :
    r.prefiere a b = true ∨ r.prefiere b a = true := by
  simp only [Reglas.prefiere]
  cases r.sexoPreferido with
  | none => simp only [decide_eq_true_eq]; omega
  | some s =>
    by_cases hs : a.sexo = b.sexo
    · simp only [hs, ite_true, decide_eq_true_eq]; omega
    · have hs' : ¬ b.sexo = a.sexo := fun e => hs e.symm
      simp only [hs, hs', ite_false, beq_iff_eq]
      cases ha : a.sexo <;> cases hb : b.sexo <;> cases s <;> simp_all

/-- Solo quedan sin decidir dos hermanos con la misma fecha de nacimiento. -/
theorem Reglas.empate_misma_fecha (r : Reglas) (a b : Persona)
    (h : r.empate a b = true) : a.nacimiento = b.nacimiento := by
  by_cases hn : a.nacimiento = b.nacimiento
  · exact hn
  · rcases r.prefiere_total a b hn with h' | h' <;> simp [Reglas.empate, h'] at h

/-- Dos líneas: va entera primero la del hermano preferido. -/
theorem Reglas.orden_dos (r : Reglas) (p : Persona) (ta tb : Arbol) :
    r.orden (.nodo p [ta, tb]) =
      if r.prefiere tb.persona ta.persona then r.llamados tb ++ r.llamados ta
      else r.llamados ta ++ r.llamados tb := by
  simp only [Reglas.orden, Arbol.hijos_nodo, Reglas.ramas, Reglas.ordenar, Reglas.insertar]
  split <;> simp

/-- Determinismo: el orden no depende de cómo se escriban los hermanos en el
árbol, siempre que la preferencia decida entre ellos. -/
theorem Reglas.orden_no_depende_del_listado (r : Reglas) (p : Persona) (ta tb : Arbol)
    (h : r.prefiere ta.persona tb.persona = true ∨ r.prefiere tb.persona ta.persona = true) :
    r.orden (.nodo p [ta, tb]) = r.orden (.nodo p [tb, ta]) := by
  rw [r.orden_dos, r.orden_dos]
  rcases h with h | h
  · simp [h, r.prefiere_asimetrica _ _ h]
  · simp [h, r.prefiere_asimetrica _ _ h]

/-- Arts. 57.1 y 57.5: cuando la preferencia no decide entre dos hermanos con
líneas llamadas, el empate queda registrado como duda, se escriban en el
orden que se escriban, y no hay sucesor mientras no se resuelva. -/
theorem Reglas.empate_es_duda (r : Reglas) (p : Persona) (ta tb : Arbol)
    (he : r.empate ta.persona tb.persona = true)
    (ha : r.llamados ta ≠ []) (hb : r.llamados tb ≠ []) :
    Duda.empate ta.persona tb.persona ∈ r.dudas (.nodo p [ta, tb]) ∧
    r.sucesor (.nodo p [ta, tb]) = none := by
  have hm : Duda.empate ta.persona tb.persona ∈ r.dudas (.nodo p [ta, tb]) := by
    simp [Reglas.dudas, Reglas.ramas, Reglas.empates, he, ha, hb]
  refine ⟨hm, ?_⟩
  cases hs : r.sucesor (.nodo p [ta, tb]) with
  | none => rfl
  | some q =>
    have := (r.sucesor_cierto _ q hs).2
    rw [this] at hm
    simp at hm

/-- Art. 57.1, "en el mismo grado, el varón a la mujer": con preferencia del
varón, el hijo varón menor precede a la hija mayor. -/
theorem Reglas.varon_menor_precede_a_hija_mayor (r : Reglas) (raiz hija hijo : Persona)
    (hr : r.sexoPreferido = some .varon)
    (h1 : hija.sexo = .mujer) (h2 : hijo.sexo = .varon)
    (l1 : r.llamable hija = true) (l2 : r.llamable hijo = true) :
    r.orden (.nodo raiz [.hoja hija, .hoja hijo]) = [hijo, hija] := by
  have e1 := r.lineaFuera_of_llamable _ l1
  have e2 := r.lineaFuera_of_llamable _ l2
  rw [r.orden_dos]
  simp [Reglas.prefiere, Reglas.llamados, Reglas.ramas, Reglas.ordenar,
    hr, h1, h2, l1, l2, e1, e2]

/-- Suprimida la preferencia del varón, precede la primogénita aunque su
hermano sea varón. -/
theorem Reglas.sin_preferencia_precede_el_primogenito (r : Reglas)
    (raiz mayor menor : Persona) (hr : r.sexoPreferido = none)
    (hn : mayor.nacimiento < menor.nacimiento)
    (l1 : r.llamable mayor = true) (l2 : r.llamable menor = true) :
    r.orden (.nodo raiz [.hoja mayor, .hoja menor]) = [mayor, menor] := by
  have e1 := r.lineaFuera_of_llamable _ l1
  have e2 := r.lineaFuera_of_llamable _ l2
  rw [r.orden_dos]
  have : ¬ menor.nacimiento < mayor.nacimiento := by omega
  simp [Reglas.prefiere, Reglas.llamados, Reglas.ramas, Reglas.ordenar,
    hr, this, l1, l2, e1, e2]

/-- Art. 57.1, "representación": los descendientes del hermano preferido que
no puede ser llamado (premuerto, o apartado él solo por la ley orgánica que
resolvió su renuncia) ocupan su lugar y preceden a toda la línea del otro
hermano. -/
theorem Reglas.representacion (r : Reglas) (raiz primero : Persona)
    (hijos : List Arbol) (tb : Arbol)
    (hp : r.prefiere tb.persona primero = false)
    (hl : r.llamable primero = false) (hf : r.lineaFuera primero = false) :
    r.orden (.nodo raiz [.nodo primero hijos, tb]) =
      r.orden (.nodo primero hijos) ++ r.llamados tb := by
  rw [r.orden_dos]
  simp [hp, Reglas.llamados, hl, hf, Reglas.orden]

/-! ### Ejemplos -/

/-- Dinastía de ejemplo: el fundador (0), que abdicó y cuya abdicación resolvió
la ley orgánica; sus hijos, una mujer de 1963 (1), otra de 1965 (2) y un
varón de 1968 (3); dos nietos por (1), varón de 1998 (4) y mujer de 2000 (5);
dos nietas por (3), de 2005 (6) y de 2007 (7). -/
def dinastia : Arbol :=
  .nodo { id := 0, sexo := .varon, nacimiento := 1938, renuncia := .resuelta false } [
    .nodo { id := 1, sexo := .mujer, nacimiento := 1963 } [
      .hoja { id := 4, sexo := .varon, nacimiento := 1998 },
      .hoja { id := 5, sexo := .mujer, nacimiento := 2000 }],
    .hoja { id := 2, sexo := .mujer, nacimiento := 1965 },
    .nodo { id := 3, sexo := .varon, nacimiento := 1968 } [
      .hoja { id := 6, sexo := .mujer, nacimiento := 2005 },
      .hoja { id := 7, sexo := .mujer, nacimiento := 2007 }]]

/-- Con las reglas vigentes va primero la línea del varón (3, 6, 7), después
la de la hija mayor (1, 4, 5) y al final la de la menor (2). Dentro de la
línea de (3), sus hijas preceden a las hermanas de él. El árbol parte del
fundador y no tiene dudas, así que el orden está determinado. -/
example : (vigente.orden dinastia).map (·.id) = [3, 6, 7, 1, 4, 5, 2] ∧
    vigente.cierto dinastia = true ∧
    (vigente.ordenCierto dinastia).map (·.id) = [3, 6, 7, 1, 4, 5, 2] := by decide

/-- Las reglas vigentes tras una enmienda que suprimiera la preferencia del
varón del art. 57.1: cambia un solo campo. -/
def sinPreferenciaDelVaron : Reglas := { vigente with sexoPreferido := none }

/-- Sin preferencia del varón, las líneas siguen la edad: 1, 2 y 3. En la
línea de (1) la edad sigue decidiendo entre sus hijos. -/
example : (sinPreferenciaDelVaron.orden dinastia).map (·.id) =
    [1, 4, 5, 2, 3, 6, 7] := by decide

/-- Art. 57.2: reinando (3), la heredera es (6). -/
example : (vigente.principeHeredero dinastia
    { id := 3, sexo := .varon, nacimiento := 1968 }).map Persona.id = some 6 := by decide

/-- Árbol pequeño para los casos de exclusión: (1) varón con un hijo (3); (2)
su hermana menor. -/
def ramaCon (primogenito : Persona) : Arbol :=
  .nodo { id := 0, sexo := .varon, nacimiento := 1900, vivo := false } [
    .nodo primogenito [.hoja { id := 3, sexo := .varon, nacimiento := 1960 }],
    .hoja { id := 2, sexo := .mujer, nacimiento := 1932 }]

/-- Representación: premuerto (1), su hijo (3) precede a (2). -/
example : (vigente.orden (ramaCon
    { id := 1, sexo := .varon, nacimiento := 1930, vivo := false })).map (·.id) = [3, 2] := by
  decide

/-- Art. 57.4: prohibido el matrimonio de (1) por el Rey y por las Cortes,
quedan fuera él y su hijo (3). -/
example : (vigente.orden (ramaCon
    { id := 1, sexo := .varon, nacimiento := 1930,
      matrimonioProhibidoPor := [.cortesGenerales, .rey] })).map (·.id) = [2] := by decide

/-- Art. 57.4: la prohibición de solo el Rey no excluye. -/
example : (vigente.orden (ramaCon
    { id := 1, sexo := .varon, nacimiento := 1930,
      matrimonioProhibidoPor := [.rey] })).map (·.id) = [1, 3, 2] := by decide

/-- Art. 57.3: sin descendientes llamables proveen las Cortes Generales. -/
example : vigente.provision (.hoja { id := 0, sexo := .varon, nacimiento := 1900 }) =
    .provee .cortesGenerales := by decide

/-- Art. 57.1: un árbol que no parte del fundador no da llamamiento, aunque
tenga descendientes. -/
example : vigente.provision
    (.nodo { id := 99, sexo := .varon, nacimiento := 1900 }
      [.hoja { id := 1, sexo := .varon, nacimiento := 1930 }]) = .sinTitulo := by decide

private def gemeloA : Persona := { id := 1, sexo := .varon, nacimiento := 1990 }
private def gemeloB : Persona := { id := 2, sexo := .varon, nacimiento := 1990 }
private def raizEj : Persona := { id := 0, sexo := .varon, nacimiento := 1950, vivo := false }

/-- Arts. 57.1 y 57.5: dos hermanos del mismo sexo y la misma fecha. Antes el
orden dependía de cómo se listaran; ahora es una duda de hecho pendiente de
ley orgánica, se listen como se listen, y no hay sucesor. Con una fecha más
fina (el orden de nacimiento) el orden queda determinado. -/
example :
    vigente.provision (.nodo raizEj [.hoja gemeloA, .hoja gemeloB]) =
      .pendiente [.empate gemeloA gemeloB] ∧
    vigente.provision (.nodo raizEj [.hoja gemeloB, .hoja gemeloA]) =
      .pendiente [.empate gemeloB gemeloA] ∧
    vigente.sucesor (.nodo raizEj [.hoja gemeloA, .hoja gemeloB]) = none ∧
    vigente.resuelve (.empate gemeloA gemeloB) = some .leyOrganica ∧
    vigente.provision (.nodo raizEj
      [.hoja { gemeloB with nacimiento := 1991 }, .hoja gemeloA]) = .llamado gemeloA := by
  decide

/-- Art. 57.5: la renuncia de (1) no tiene efecto por sí sola: pendiente de la
ley orgánica es una duda; resuelta solo para él, su hijo (3) ocupa su lugar;
resuelta con alcance a su línea, sucede (2). -/
example :
    vigente.provision (ramaCon
      { id := 1, sexo := .varon, nacimiento := 1930, renuncia := .pendiente false }) =
      .pendiente [.renunciaPendiente
        { id := 1, sexo := .varon, nacimiento := 1930, renuncia := .pendiente false }] ∧
    (vigente.ordenCierto (ramaCon
      { id := 1, sexo := .varon, nacimiento := 1930, renuncia := .resuelta false })).map
        (·.id) = [3, 2] ∧
    (vigente.ordenCierto (ramaCon
      { id := 1, sexo := .varon, nacimiento := 1930, renuncia := .resuelta true })).map
        (·.id) = [2] := by decide

/-- Art. 57.5: la renuncia y la abdicación se resuelven por ley orgánica. -/
example : vigente.normaPara .renuncia = some .leyOrganica ∧
    vigente.resuelve (.renunciaPendiente
      { id := 1, sexo := .varon, nacimiento := 1930, renuncia := .pendiente true }) =
      some .leyOrganica := by decide

/-! ## Consorte (art. 58) -/

/-- Art. 58: ¿puede el consorte asumir esta función constitucional? -/
def Reglas.consortePuedeAsumir (r : Reglas) (f : FuncionConstitucional) : Bool :=
  r.funcionesConsorte.contains f

/-- El consorte no puede realizar ningún acto del Rey. -/
theorem consorte_sin_actos (a : Acto) :
    vigente.consortePuedeAsumir (.actoDelRey a) = false := by cases a <;> decide

/-- El consorte sí puede ejercer la Regencia. -/
theorem consorte_regente : vigente.consortePuedeAsumir .regencia = true := by decide

/-! ## Regencia (art. 59) -/

/-- Estado del Rey a efectos del art. 59. -/
inductive EstadoRey where
  | capaz
  /-- Art. 59.1. -/
  | menor
  /-- Art. 59.2: inhabilitado; la imposibilidad puede estar o no reconocida
  por las Cortes Generales. -/
  | inhabilitado (reconocidaPorCortes : Bool)
  deriving DecidableEq, Repr

/-- Los hechos de los que depende la Regencia en un momento dado. La Regencia
no guarda estado: cuando cambian los hechos (el Rey o el heredero alcanzan la
mayoría de edad, las Cortes nombran) se evalúa de nuevo sobre la situación
nueva, y así se modelan su entrada y su término. -/
structure SituacionRegencia where
  rey : EstadoRey
  padre : Option Persona := none
  madre : Option Persona := none
  /-- Orden de sucesión detrás del Rey (`Reglas.ordenTras`); su cabeza es el
  Príncipe heredero. -/
  llamados : List Persona := []
  /-- Art. 59.3: personas que el órgano de `nombraRegencia` ha nombrado; vacío
  mientras no nombre. -/
  nombrada : List Persona := []
  deriving Repr

def SituacionRegencia.progenitor (s : SituacionRegencia) : Progenitor → Option Persona
  | .padre => s.padre
  | .madre => s.madre

/-- Arts. 59.1 y 59.2: hay causa de Regencia: el Rey es menor, o está
inhabilitado y las Cortes Generales han reconocido la imposibilidad. -/
def SituacionRegencia.abierta (s : SituacionRegencia) : Bool :=
  match s.rey with
  | .menor => true
  | .inhabilitado true => true
  | _ => false

/-- Título por el que una persona es llamada a la Regencia. -/
inductive TituloRegencia where
  /-- Art. 59.1: padre o madre del Rey. -/
  | progenitor (g : Progenitor)
  /-- Art. 59.1: pariente mayor de edad más próximo a suceder. -/
  | pariente
  /-- Art. 59.2: Príncipe heredero. -/
  | heredero
  deriving DecidableEq, Repr

/-- Resultado del art. 59 en una situación. -/
inductive Regencia where
  /-- El Rey ejerce su autoridad: no hay Regencia. -/
  | noProcede
  /-- Arts. 59.1 y 59.2: Regencia de la persona llamada, que "entrará a
  ejercer inmediatamente": no necesita nombramiento. -/
  | legitima (p : Persona) (t : TituloRegencia)
  /-- Art. 59.1: el padre y la madre pueden ambos ser Regentes y el texto no
  fija preferencia entre ellos. -/
  | concurrencia (candidatos : List (Persona × Progenitor))
  /-- Art. 59.3: Regencia ya nombrada, con una composición válida. -/
  | electiva (regentes : List Persona)
  /-- Art. 59.3: nadie llamado; falta que el órgano indicado nombre la
  Regencia. -/
  | pendienteDeNombramiento (o : Organo)
  /-- Art. 59.3: nadie llamado y las reglas no admiten ninguna composición de
  la Regencia nombrada: bloqueo. -/
  | imposible
  deriving DecidableEq, Repr

/-- Art. 59.4: la persona puede ejercer la Regencia. -/
def Reglas.aptoRegente (r : Reglas) (p : Persona) : Bool :=
  p.vivo && r.requisitosRegente.all p.cumple

/-- Art. 59.1: los progenitores del Rey que pueden ser Regentes. -/
def Reglas.progenitoresRegentes (r : Reglas) (s : SituacionRegencia) :
    List (Persona × Progenitor) :=
  r.regenciaProgenitores.filterMap fun g =>
    match s.progenitor g with
    | some p => if r.aptoRegente p then some (p, g) else none
    | none => none

/-- Las personas de la lista son distintas entre sí (por `Persona.id`). -/
def idsDistintos : List Persona → Bool
  | [] => true
  | p :: ps => ps.all (·.id != p.id) && idsDistintos ps

/-- Art. 59.3: las reglas admiten alguna composición de la Regencia nombrada
con al menos una persona. -/
def Reglas.composicionPosible (r : Reglas) : Bool :=
  r.composicionRegenciaElectiva.any (· > 0)

/-- Arts. 59.3 y 59.4: la Regencia nombrada es válida si tiene alguna persona,
su número es uno de los admitidos, son personas distintas y todas pueden ser
Regentes.

INTERPRETACIÓN (art. 59.3): "se compondrá de una, tres o cinco personas"
cuenta personas distintas; la misma persona nombrada tres veces es una
Regencia de una. Se rechaza contar nombramientos. -/
def Reglas.regenciaElectivaValida (r : Reglas) (ps : List Persona) : Bool :=
  !ps.isEmpty && r.composicionRegenciaElectiva.contains ps.length &&
  ps.all r.aptoRegente && idsDistintos ps

/-- Art. 59.3: a falta de persona llamada, la Regencia es la nombrada si ya
hay un nombramiento válido; si no, está pendiente del órgano que nombra; y si
las reglas no admiten ninguna composición, es imposible. -/
def Reglas.regenciaNombrada (r : Reglas) (s : SituacionRegencia) : Regencia :=
  if r.regenciaElectivaValida s.nombrada then .electiva s.nombrada
  else if r.composicionPosible then .pendienteDeNombramiento r.nombraRegencia
  else .imposible

/-- Art. 59.1 (y art. 59.3 en su defecto): progenitor del Rey; a falta de él,
el primero del orden de sucesión que pueda ser Regente; si no hay nadie,
Regencia nombrada. Si el padre y la madre pueden ambos, concurren.

INTERPRETACIÓN (arts. 59.1 y 59.4): los requisitos del art. 59.4 filtran a
los llamados: el progenitor o pariente que no es español o no es mayor de
edad se salta y se pasa al siguiente ("en su defecto"). Se rechaza que el
llamamiento de una persona inhábil agote el art. 59.1 y lleve directamente a
la Regencia nombrada del art. 59.3. -/
def Reglas.regenciaPorMinoria (r : Reglas) (s : SituacionRegencia) : Regencia :=
  match r.progenitoresRegentes s with
  | [] =>
    match s.llamados.find? r.aptoRegente with
    | some p => .legitima p .pariente
    | none => r.regenciaNombrada s
  | [(p, g)] => .legitima p (.progenitor g)
  | cs => .concurrencia cs

/-- Art. 59.2: reconocida la inhabilitación, es Regente el Príncipe heredero
mayor de edad; si es menor se procede como en el art. 59.1.

INTERPRETACIÓN (art. 59.2): "Si no lo fuere" se refiere solo a la minoría de
edad del Príncipe heredero, y solo entonces se procede como en el art. 59.1.
Si no hay Príncipe heredero, o es mayor de edad pero no cumple el art. 59.4,
no hay "persona a quien corresponda la Regencia" y se aplica el art. 59.3. Se
rechaza extender la remisión al art. 59.1 a esos casos, que el texto no
menciona. -/
def Reglas.regenciaPorInhabilitacion (r : Reglas) (s : SituacionRegencia) : Regencia :=
  match s.llamados.head? with
  | none => r.regenciaNombrada s
  | some h =>
    if h.mayorDeEdad then
      if r.aptoRegente h then .legitima h .heredero else r.regenciaNombrada s
    else r.regenciaPorMinoria s

/-- Art. 59: la Regencia que corresponde en la situación.

INTERPRETACIÓN (art. 59.2): sin reconocimiento de la imposibilidad por las
Cortes Generales no se abre la Regencia. Se rechaza que baste la
inhabilitación de hecho. -/
def Reglas.regencia (r : Reglas) (s : SituacionRegencia) : Regencia :=
  match s.rey with
  | .capaz => .noProcede
  | .menor => r.regenciaPorMinoria s
  | .inhabilitado false => .noProcede
  | .inhabilitado true => r.regenciaPorInhabilitacion s

/-- Arts. 59.1 a 59.3: quiénes ejercen la Regencia en la situación. La persona
llamada la ejerce desde que se da la situación ("inmediatamente"), sin esperar
nombramiento; la nombrada, desde que hay nombramiento válido. Mientras haya
concurrencia o falte el nombramiento no la ejerce nadie. -/
def Reglas.regentes (r : Reglas) (s : SituacionRegencia) : List Persona :=
  match r.regencia s with
  | .legitima p _ => [p]
  | .electiva ps => ps
  | _ => []

/-- Arts. 59.1 y 59.2: hecho que pondrá término a la Regencia abierta en la
situación; `none` si no hay causa de Regencia.

INTERPRETACIÓN (art. 59.2): el texto no dice hasta cuándo dura la Regencia
del Príncipe heredero mayor de edad, ni la nombrada por inhabilitación del
Rey. El modelo le pone por término el fin de la inhabilitación reconocida,
que es su causa. Se rechaza tenerla por indefinida. -/
def Reglas.terminoRegencia (r : Reglas) (s : SituacionRegencia) : Option TerminoRegencia :=
  match s.rey with
  | .capaz => none
  | .menor => some r.terminoRegenciaMinoria
  | .inhabilitado false => none
  | .inhabilitado true =>
    match s.llamados.head? with
    | none => some .finDeLaInhabilitacion
    | some h =>
      if h.mayorDeEdad then some .finDeLaInhabilitacion
      else some r.terminoRegenciaHerederoMenor

/-- El hecho que pone término a la Regencia ya se ha producido en la
situación. -/
def TerminoRegencia.cumplido (t : TerminoRegencia) (s : SituacionRegencia) : Bool :=
  match t with
  | .mayoriaDeEdadDelRey => s.rey != .menor
  | .mayoriaDeEdadDelHeredero => s.llamados.head?.any (·.mayorDeEdad)
  | .finDeLaInhabilitacion => s.rey != .inhabilitado true

/-- Lo que cada resultado del art. 59 promete: el llamado y los nombrados
pueden ser Regentes, la Regencia nombrada es válida, solo queda pendiente de
nombramiento si alguna composición es posible y solo es imposible si no lo es
ninguna. -/
def Reglas.regenciaCorrecta (r : Reglas) : Regencia → Bool
  | .noProcede => true
  | .legitima p _ => r.aptoRegente p
  | .concurrencia cs => cs.all (r.aptoRegente ·.1)
  | .electiva ps => r.regenciaElectivaValida ps
  | .pendienteDeNombramiento _ => r.composicionPosible
  | .imposible => !r.composicionPosible

theorem Reglas.progenitoresRegentes_aptos (r : Reglas) (s : SituacionRegencia)
    (x : Persona × Progenitor) (hx : x ∈ r.progenitoresRegentes s) :
    r.aptoRegente x.1 = true := by
  simp only [Reglas.progenitoresRegentes, List.mem_filterMap] at hx
  obtain ⟨g, _, hg⟩ := hx
  split at hg
  · split at hg
    · rename_i q _ hq
      cases hg; exact hq
    · cases hg
  · cases hg

theorem Reglas.regenciaNombrada_correcta (r : Reglas) (s : SituacionRegencia) :
    r.regenciaCorrecta (r.regenciaNombrada s) = true := by
  simp only [Reglas.regenciaNombrada]
  split
  · simpa [Reglas.regenciaCorrecta]
  · split <;> simp_all [Reglas.regenciaCorrecta]

theorem Reglas.regenciaPorMinoria_correcta (r : Reglas) (s : SituacionRegencia) :
    r.regenciaCorrecta (r.regenciaPorMinoria s) = true := by
  simp only [Reglas.regenciaPorMinoria]
  split
  · split
    · rename_i q hq
      simpa [Reglas.regenciaCorrecta] using List.find?_some hq
    · exact r.regenciaNombrada_correcta s
  · rename_i p g hpg
    exact r.progenitoresRegentes_aptos s (p, g) (by rw [hpg]; simp)
  · simp only [Reglas.regenciaCorrecta, List.all_eq_true]
    exact fun x hx => r.progenitoresRegentes_aptos s x hx

/-- Con cualesquiera reglas y cualquier situación, el resultado del art. 59
cumple lo que promete (`Reglas.regenciaCorrecta`). -/
theorem Reglas.regencia_correcta (r : Reglas) (s : SituacionRegencia) :
    r.regenciaCorrecta (r.regencia s) = true := by
  simp only [Reglas.regencia]
  split
  · rfl
  · exact r.regenciaPorMinoria_correcta s
  · rfl
  · simp only [Reglas.regenciaPorInhabilitacion]
    split
    · exact r.regenciaNombrada_correcta s
    · split
      · split
        · rename_i hq
          exact hq
        · exact r.regenciaNombrada_correcta s
      · exact r.regenciaPorMinoria_correcta s

/-- Art. 59.4: con cualesquiera reglas, quien resulta llamado a la Regencia
cumple los requisitos para ejercerla. -/
theorem Reglas.regente_apto (r : Reglas) (s : SituacionRegencia) (p : Persona)
    (t : TituloRegencia) (h : r.regencia s = .legitima p t) :
    r.aptoRegente p = true := by
  have := r.regencia_correcta s
  rw [h] at this
  exact this

/-- Arts. 59.3 y 59.4: la Regencia nombrada que resulta es siempre válida. -/
theorem Reglas.regencia_electiva_valida (r : Reglas) (s : SituacionRegencia)
    (ps : List Persona) (h : r.regencia s = .electiva ps) :
    r.regenciaElectivaValida ps = true := by
  have := r.regencia_correcta s
  rw [h] at this
  exact this

/-- Art. 59.4: todos los que ejercen la Regencia pueden ejercerla. -/
theorem Reglas.regentes_aptos (r : Reglas) (s : SituacionRegencia) (p : Persona)
    (hp : p ∈ r.regentes s) : r.aptoRegente p = true := by
  simp only [Reglas.regentes] at hp
  split at hp
  · rename_i q t hq
    simp only [List.mem_singleton] at hp
    subst hp
    exact r.regente_apto s _ t hq
  · rename_i ps hq
    have := r.regencia_electiva_valida s ps hq
    simp only [Reglas.regenciaElectivaValida, Bool.and_eq_true, List.all_eq_true] at this
    exact this.1.2 p hp
  · simp at hp

/-- Arts. 59.1 y 59.2, "inmediatamente": la persona llamada ejerce la Regencia
sin que nadie la nombre. -/
theorem Reglas.regencia_legitima_inmediata (r : Reglas) (s : SituacionRegencia)
    (p : Persona) (t : TituloRegencia) (h : r.regencia s = .legitima p t) :
    r.regentes s = [p] := by
  simp [Reglas.regentes, h]

theorem Reglas.regenciaNombrada_procede (r : Reglas) (s : SituacionRegencia) :
    r.regenciaNombrada s ≠ .noProcede := by
  simp only [Reglas.regenciaNombrada]
  split
  · simp
  · split <;> simp

theorem Reglas.regenciaPorMinoria_procede (r : Reglas) (s : SituacionRegencia) :
    r.regenciaPorMinoria s ≠ .noProcede := by
  simp only [Reglas.regenciaPorMinoria]
  split
  · split
    · simp
    · exact r.regenciaNombrada_procede s
  · simp
  · simp

theorem Reglas.regenciaPorInhabilitacion_procede (r : Reglas) (s : SituacionRegencia) :
    r.regenciaPorInhabilitacion s ≠ .noProcede := by
  simp only [Reglas.regenciaPorInhabilitacion]
  split
  · exact r.regenciaNombrada_procede s
  · split
    · split
      · simp
      · exact r.regenciaNombrada_procede s
    · exact r.regenciaPorMinoria_procede s

/-- Arts. 59.1 y 59.2, duración: con cualesquiera reglas hay Regencia
exactamente mientras hay causa: el Rey es menor o su inhabilitación está
reconocida. Cuando el Rey alcanza la mayoría de edad o cesa la inhabilitación,
la misma función devuelve `noProcede`. -/
theorem Reglas.regencia_noProcede_iff (r : Reglas) (s : SituacionRegencia) :
    r.regencia s = .noProcede ↔ s.abierta = false := by
  simp only [Reglas.regencia, SituacionRegencia.abierta]
  cases s.rey with
  | capaz => simp
  | menor => simpa using r.regenciaPorMinoria_procede s
  | inhabilitado b =>
    cases b
    · simp
    · simpa using r.regenciaPorInhabilitacion_procede s

/-- Ausencia de bloqueo (art. 59): habiendo causa de Regencia, y si las reglas
admiten alguna composición de la Regencia nombrada, la Regencia nunca queda
sin salida: o hay persona llamada (una, o el padre y la madre en
concurrencia), o está nombrada, o está pendiente de que nombre el órgano del
art. 59.3. Sin esa condición puede ser `imposible`: véase el ejemplo de la
enmienda que vacía las composiciones. -/
theorem Reglas.regencia_disponible (r : Reglas) (s : SituacionRegencia)
    (ha : s.abierta = true) (hc : r.composicionPosible = true) :
    r.regencia s ≠ .noProcede ∧ r.regencia s ≠ .imposible := by
  constructor
  · intro h
    rw [(r.regencia_noProcede_iff s).1 h] at ha
    cases ha
  · intro h
    have := r.regencia_correcta s
    rw [h] at this
    simp [Reglas.regenciaCorrecta, hc] at this

/-- No hay Regencia mientras el Rey es capaz. -/
theorem Reglas.sin_regencia_si_capaz (r : Reglas) (s : SituacionRegencia)
    (h : s.rey = .capaz) : r.regencia s = .noProcede := by
  simp [Reglas.regencia, h]

/-- Art. 59.2, transición: reconocida la inhabilitación, en cuanto el Príncipe
heredero es mayor de edad y puede ser Regente, la Regencia es suya, hubiera
antes la Regencia que hubiera y vivan o no el padre y la madre del Rey. -/
theorem Reglas.heredero_releva (r : Reglas) (s : SituacionRegencia) (h : Persona)
    (hr : s.rey = .inhabilitado true) (hh : s.llamados.head? = some h)
    (hm : h.mayorDeEdad = true) (ha : r.aptoRegente h = true) :
    r.regencia s = .legitima h .heredero := by
  simp [Reglas.regencia, Reglas.regenciaPorInhabilitacion, hr, hh, hm, ha]

/-- Hay término de la Regencia exactamente cuando hay causa de Regencia. -/
theorem Reglas.termino_iff_abierta (r : Reglas) (s : SituacionRegencia) :
    (r.terminoRegencia s).isSome = s.abierta := by
  simp only [Reglas.terminoRegencia, SituacionRegencia.abierta]
  cases s.rey with
  | capaz => rfl
  | menor => rfl
  | inhabilitado b =>
    cases b
    · rfl
    · simp only
      split
      · rfl
      · split <;> rfl

/-- Arts. 59.1 y 59.2: en el texto vigente, mientras hay causa de Regencia su
término no se ha cumplido: la de la minoría dura "el tiempo de la minoría de
edad del Rey" y la abierta por ser menor el heredero dura "hasta que el
Príncipe heredero alcance la mayoría de edad". -/
theorem termino_no_cumplido (s : SituacionRegencia) (t : TerminoRegencia)
    (h : vigente.terminoRegencia s = some t) : t.cumplido s = false := by
  simp only [Reglas.terminoRegencia] at h
  split at h
  · cases h
  · rename_i hr
    cases h
    simp [TerminoRegencia.cumplido, vigente, hr]
  · cases h
  · rename_i hr
    split at h
    · cases h
      simp [TerminoRegencia.cumplido, hr]
    · rename_i x hx
      split at h
      · cases h
        simp [TerminoRegencia.cumplido, hr]
      · rename_i hm
        cases h
        simp [TerminoRegencia.cumplido, vigente, hx, hm]

/-- Art. 59.3: la Regencia nombrada vigente solo es válida con una, tres o
cinco personas. -/
theorem electiva_una_tres_o_cinco (ps : List Persona)
    (h : vigente.regenciaElectivaValida ps = true) :
    ps.length = 1 ∨ ps.length = 3 ∨ ps.length = 5 := by
  simp only [Reglas.regenciaElectivaValida, vigente, Bool.and_eq_true] at h
  simpa using h.1.1.2

/-- Art. 59.3: las personas de una Regencia nombrada válida son distintas,
con cualesquiera reglas. -/
theorem Reglas.electiva_distintos (r : Reglas) (ps : List Persona)
    (h : r.regenciaElectivaValida ps = true) : idsDistintos ps = true := by
  simp only [Reglas.regenciaElectivaValida, Bool.and_eq_true] at h
  exact h.2

/-- Arts. 59.3 y 59.4: y lo es con cualquiera de esos números si los
nombrados son personas distintas y todos pueden ser Regentes. -/
theorem electiva_valida (ps : List Persona)
    (hn : ps.length = 1 ∨ ps.length = 3 ∨ ps.length = 5)
    (hd : idsDistintos ps = true)
    (ha : ∀ p ∈ ps, vigente.aptoRegente p = true) :
    vigente.regenciaElectivaValida ps = true := by
  have hne : ps.isEmpty = false := by
    cases ps with
    | nil => simp at hn
    | cons => rfl
  simp only [Reglas.regenciaElectivaValida, Bool.and_eq_true, List.all_eq_true, hne, hd]
  refine ⟨⟨⟨rfl, ?_⟩, ha⟩, trivial⟩
  rcases hn with h | h | h <;> rw [h] <;> decide

/-- Una Regencia nombrada de dos personas no es válida. -/
example (a b : Persona) : vigente.regenciaElectivaValida [a, b] = false := by
  simp [Reglas.regenciaElectivaValida, vigente]

/-- Art. 59.3: la misma persona nombrada tres veces no compone una Regencia
de tres. -/
example (p : Persona) : vigente.regenciaElectivaValida [p, p, p] = false := by
  simp [Reglas.regenciaElectivaValida, idsDistintos]

/-- Personas de prueba: `n` personas distintas, mayores de edad y españolas
de nacimiento. -/
def testigos : Nat → List Persona
  | 0 => []
  | n + 1 => { id := n, sexo := .varon, nacimiento := 0 } :: testigos n

theorem testigos_length (n : Nat) : (testigos n).length = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [testigos, ih]

theorem testigos_id (n : Nat) : ∀ q ∈ testigos n, q.id < n := by
  induction n with
  | zero => simp [testigos]
  | succ n ih =>
    intro q hq
    simp only [testigos, List.mem_cons] at hq
    rcases hq with rfl | hq
    · exact Nat.lt_succ_self n
    · exact Nat.lt_succ_of_lt (ih q hq)

theorem testigos_distintos (n : Nat) : idsDistintos (testigos n) = true := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [testigos, idsDistintos, Bool.and_eq_true, List.all_eq_true, ih, and_true]
    intro q hq
    have := testigos_id n q hq
    simp only [bne_iff_ne, ne_eq]
    omega

theorem Reglas.testigos_aptos (r : Reglas) (n : Nat) :
    ∀ q ∈ testigos n, r.aptoRegente q = true := by
  induction n with
  | zero => simp [testigos]
  | succ n ih =>
    intro q hq
    simp only [testigos, List.mem_cons] at hq
    rcases hq with rfl | hq
    · simp only [Reglas.aptoRegente, Bool.true_and, List.all_eq_true]
      intro req _
      cases req <;> rfl
    · exact ih q hq

/-- Art. 59.3, disponibilidad: si las reglas admiten alguna composición de al
menos una persona, existe una Regencia nombrada válida, con cualesquiera
requisitos del art. 59.4. El órgano que nombra siempre puede nombrar. -/
theorem Reglas.regencia_nombrable (r : Reglas) (hc : r.composicionPosible = true) :
    ∃ ps, r.regenciaElectivaValida ps = true := by
  simp only [Reglas.composicionPosible, List.any_eq_true, decide_eq_true_eq] at hc
  obtain ⟨n, hn, hpos⟩ := hc
  refine ⟨testigos n, ?_⟩
  have hne : (testigos n).isEmpty = false := by
    cases n with
    | zero => omega
    | succ m => rfl
  simp only [Reglas.regenciaElectivaValida, Bool.and_eq_true, List.all_eq_true, hne,
    testigos_length, testigos_distintos, List.contains_iff_mem]
  exact ⟨⟨⟨rfl, hn⟩, r.testigos_aptos n⟩, trivial⟩

private def madreEj : Persona := { id := 10, sexo := .mujer, nacimiento := 1972 }
private def tioEj : Persona := { id := 11, sexo := .varon, nacimiento := 1970 }
private def hermanaEj : Persona :=
  { id := 12, sexo := .mujer, nacimiento := 2012, mayorDeEdad := false }
private def padreEj : Persona := { id := 13, sexo := .varon, nacimiento := 1968 }

/-- Art. 59.1: Rey menor con madre apta: Regente la madre, que la ejerce sin
nombramiento. -/
example :
    vigente.regencia {
      rey := .menor
      madre := some madreEj
      llamados := [hermanaEj, tioEj] } = .legitima madreEj (.progenitor .madre) ∧
    vigente.regentes {
      rey := .menor
      madre := some madreEj
      llamados := [hermanaEj, tioEj] } = [madreEj] := by decide

/-- Art. 59.1: padre y madre aptos: el texto no prefiere a ninguno y el modelo
devuelve a los dos, sin elegir al padre. Si uno no puede ser Regente, lo es el
otro. -/
example :
    vigente.regencia { rey := .menor, padre := some padreEj, madre := some madreEj } =
      .concurrencia [(padreEj, .padre), (madreEj, .madre)] ∧
    vigente.regencia {
      rey := .menor
      padre := some { padreEj with nacionalidad := .extranjera }
      madre := some madreEj } = .legitima madreEj (.progenitor .madre) := by decide

/-- Art. 59.1: sin progenitores, el primer llamado mayor de edad; la hermana
menor se salta. -/
example : vigente.regencia { rey := .menor, llamados := [hermanaEj, tioEj] } =
    .legitima tioEj .pariente := by decide

/-- Art. 59.4: la madre extranjera no puede ser Regente; pasa al pariente. -/
example :
    vigente.regencia {
      rey := .menor
      madre := some { madreEj with nacionalidad := .extranjera }
      llamados := [hermanaEj, tioEj] } = .legitima tioEj .pariente := by decide

/-- Art. 59.2: inhabilitación reconocida y heredero mayor de edad. -/
example : vigente.regencia { rey := .inhabilitado true, llamados := [tioEj] } =
    .legitima tioEj .heredero := by decide

/-- Art. 59.2: heredera menor: se procede como en el art. 59.1, "hasta que el
Príncipe heredero alcance la mayoría de edad"; alcanzada, la Regencia pasa a
la heredera. -/
example :
    vigente.regencia {
      rey := .inhabilitado true
      madre := some madreEj
      llamados := [hermanaEj, tioEj] } = .legitima madreEj (.progenitor .madre) ∧
    vigente.terminoRegencia {
      rey := .inhabilitado true
      madre := some madreEj
      llamados := [hermanaEj, tioEj] } = some .mayoriaDeEdadDelHeredero ∧
    vigente.regencia {
      rey := .inhabilitado true
      madre := some madreEj
      llamados := [{ hermanaEj with mayorDeEdad := true }, tioEj] } =
        .legitima { hermanaEj with mayorDeEdad := true } .heredero := by decide

/-- Art. 59.1: la Regencia por minoría dura la minoría de edad del Rey. -/
example :
    vigente.terminoRegencia { rey := .menor, madre := some madreEj } =
      some .mayoriaDeEdadDelRey ∧
    vigente.regencia { rey := .capaz, madre := some madreEj } = .noProcede := by decide

/-- Art. 59.3: Rey menor sin nadie: la Regencia está pendiente de que la
nombren las Cortes Generales y no la ejerce nadie; nombrada una persona apta,
es la Regencia. -/
example :
    vigente.regencia { rey := .menor } = .pendienteDeNombramiento .cortesGenerales ∧
    vigente.regentes { rey := .menor } = [] ∧
    vigente.regencia { rey := .menor, nombrada := [tioEj] } = .electiva [tioEj] ∧
    vigente.regencia { rey := .menor, nombrada := [tioEj, madreEj] } =
      .pendienteDeNombramiento .cortesGenerales := by decide

/-- Art. 59.3: con una enmienda que vacíe las composiciones permitidas la
Regencia nombrada deja de ser posible, y el modelo lo dice en lugar de seguir
devolviendo una Regencia electiva. -/
example :
    ({ vigente with composicionRegenciaElectiva := [] } : Reglas).regencia { rey := .menor } =
      .imposible := by decide

/-! ## Tutela (art. 60) -/

/-- Los hechos de los que depende la tutela del Rey menor. -/
structure SituacionTutela where
  /-- Persona nombrada en el testamento del Rey difunto. -/
  testamento : Option Persona := none
  padre : Option Persona := none
  madre : Option Persona := none
  /-- Art. 60.1: persona que el órgano de `nombraTutor` ha nombrado. -/
  nombrado : Option Persona := none
  /-- `Persona.id` de los ascendientes directos del Rey distintos del padre y
  de la madre. -/
  ascendientes : List Nat := []
  /-- Quienes ejercen la Regencia (`Reglas.regentes`). -/
  regentes : List Persona := []
  deriving Repr

def SituacionTutela.progenitor (s : SituacionTutela) : Progenitor → Option Persona
  | .padre => s.padre
  | .madre => s.madre

/-- Parentesco de la persona con el Rey menor. -/
def SituacionTutela.parentesco (s : SituacionTutela) (p : Persona) : Parentesco :=
  if s.padre.any (·.id == p.id) then .padre
  else if s.madre.any (·.id == p.id) then .madre
  else if s.ascendientes.contains p.id then .ascendienteDirecto
  else .otro

/-- La persona ejerce la Regencia. -/
def SituacionTutela.esRegente (s : SituacionTutela) (p : Persona) : Bool :=
  s.regentes.any (·.id == p.id)

/-- Art. 60.1: título por el que se designa al tutor. -/
inductive TituloTutela where
  /-- Nombrado en el testamento del Rey difunto. -/
  | testamentaria
  /-- El padre o la madre viudos. -/
  | legitima (g : Progenitor)
  /-- Nombrado por el órgano de `nombraTutor`. -/
  | dativa
  deriving DecidableEq, Repr

/-- Arts. 60.1 y 60.2: lo que impide al designado ejercer la tutela. -/
inductive Impedimento where
  /-- Art. 60.1: es Regente y no es padre, madre ni ascendiente directo. -/
  | acumulacionConRegencia
  /-- Art. 60.2: ejerce un cargo o representación política. -/
  | cargoPolitico
  deriving DecidableEq, Repr

/-- Resultado del art. 60: quién está designado tutor, por qué título, y qué
le impide ejercer; sin impedimentos, ejerce la tutela. -/
inductive Tutela where
  | designado (p : Persona) (t : TituloTutela) (impedimentos : List Impedimento)
  /-- Art. 60.1: el padre y la madre cumplen ambos y el texto no fija
  preferencia entre ellos. -/
  | concurrencia (candidatos : List (Persona × Progenitor))
  /-- Art. 60.1: falta que nombre el órgano indicado. -/
  | pendienteDeNombramiento (o : Organo)
  deriving DecidableEq, Repr

/-- Art. 60.1: el nombrado en testamento cumple los requisitos. -/
def Reglas.aptoTutorTestamentario (r : Reglas) (p : Persona) : Bool :=
  p.vivo && r.requisitosTutorTestamentario.all p.cumple

/-- Art. 60.1: los progenitores que pueden ser tutores: viven y, si se exige,
permanecen viudos. -/
def Reglas.progenitoresTutores (r : Reglas) (s : SituacionTutela) :
    List (Persona × Progenitor) :=
  r.tutelaProgenitores.filterMap fun g =>
    match s.progenitor g with
    | some p =>
      if p.vivo && (!r.tutelaExigeViudedad || p.viudo) then some (p, g) else none
    | none => none

/-- Arts. 60.1 y 60.2: el tutor puede ejercer la tutela: no acumula Regencia y
tutela, salvo que sea de los parientes admitidos, ni ejerce cargo o
representación política.

INTERPRETACIÓN (art. 60.1): la prohibición de acumular "los cargos de Regente
y de tutor" vale para todo tutor, también el testamentario, y no solo para el
que nombran las Cortes Generales, porque su excepción menciona al padre y a la
madre, que nunca son tutores por nombramiento de las Cortes. Se rechaza
limitarla al tutor dativo. -/
def Reglas.tutelaCompatible (r : Reglas) (parentesco : Parentesco) (esRegente : Bool)
    (cargoPolitico : Bool) : Bool :=
  (!esRegente || r.acumulanRegenciaYTutela.contains parentesco) &&
  !(r.tutelaIncompatibleConCargoPolitico && cargoPolitico)

/-- Arts. 60.1 y 60.2: impedimentos del designado para ejercer la tutela en
la situación: ser Regente sin ser de los parientes admitidos, y ejercer cargo
o representación política. -/
def Reglas.impedimentos (r : Reglas) (s : SituacionTutela) (p : Persona) : List Impedimento :=
  (if s.esRegente p && !r.acumulanRegenciaYTutela.contains (s.parentesco p)
    then [.acumulacionConRegencia] else []) ++
  (if r.tutelaIncompatibleConCargoPolitico && p.cargoPolitico then [.cargoPolitico] else [])

/-- Arts. 60.1 y 60.2: tutor del Rey menor, con lo que le impide ejercer. Es
designado el nombrado en testamento que cumpla los requisitos; si no, el padre
o la madre viudos; en su defecto, el que nombre el órgano de `nombraTutor`, y
mientras no nombre la tutela está pendiente.

INTERPRETACIÓN (art. 60.1): el nombramiento testamentario de quien no es
mayor de edad y español de nacimiento se tiene por no hecho y se pasa al
padre o a la madre. Se rechaza que el nombramiento inválido cierre el paso a
los progenitores y lleve directamente a las Cortes Generales.

INTERPRETACIÓN (art. 60.1): "siempre que sea mayor de edad y español de
nacimiento" califica solo al tutor testamentario; al que nombran las Cortes
Generales el texto no le pone requisitos personales y el modelo solo exige
que viva. Se rechaza extenderle los del testamentario.

INTERPRETACIÓN (arts. 60.1 y 60.2): la prohibición de acumular y la
incompatibilidad con cargo político se refieren al ejercicio y no cambian la
designación: el designado incurso en ellas sigue designado y el modelo
devuelve el impedimento, sin pasar al siguiente llamado. Se rechaza tratarlas
como causas que hagan correr el llamamiento, que el texto no prevé. -/
def Reglas.tutor (r : Reglas) (s : SituacionTutela) : Tutela :=
  match s.testamento.filter r.aptoTutorTestamentario with
  | some p => .designado p .testamentaria (r.impedimentos s p)
  | none =>
    match r.progenitoresTutores s with
    | [] =>
      match s.nombrado.filter (·.vivo) with
      | some p => .designado p .dativa (r.impedimentos s p)
      | none => .pendienteDeNombramiento r.nombraTutor
    | [(p, g)] => .designado p (.legitima g) (r.impedimentos s p)
    | cs => .concurrencia cs

/-- Arts. 60.1 y 60.2: quien ejerce la tutela: el designado sin impedimentos. -/
def Reglas.tutorEnEjercicio (r : Reglas) (s : SituacionTutela) : Option Persona :=
  match r.tutor s with
  | .designado p _ [] => some p
  | _ => none

/-- Los impedimentos son exactamente lo que `tutelaCompatible` rechaza. -/
theorem Reglas.impedimentos_nil_iff (r : Reglas) (s : SituacionTutela) (p : Persona) :
    r.impedimentos s p = [] ↔
      r.tutelaCompatible (s.parentesco p) (s.esRegente p) p.cargoPolitico = true := by
  simp only [Reglas.impedimentos, Reglas.tutelaCompatible]
  cases s.esRegente p <;> cases r.acumulanRegenciaYTutela.contains (s.parentesco p) <;>
    cases r.tutelaIncompatibleConCargoPolitico <;> cases p.cargoPolitico <;> simp

/-- Los impedimentos que acompañan al designado son los suyos en la situación. -/
theorem Reglas.tutor_impedimentos (r : Reglas) (s : SituacionTutela) (p : Persona)
    (t : TituloTutela) (is : List Impedimento) (h : r.tutor s = .designado p t is) :
    is = r.impedimentos s p := by
  simp only [Reglas.tutor] at h
  split at h
  · cases h; rfl
  · split at h
    · split at h
      · cases h; rfl
      · cases h
    · cases h; rfl
    · cases h

/-- Arts. 60.1 y 60.2: con cualesquiera reglas, quien ejerce la tutela es
compatible: no acumula indebidamente la Regencia ni, estando en vigor la
incompatibilidad, ejerce cargo político. -/
theorem Reglas.tutor_en_ejercicio_compatible (r : Reglas) (s : SituacionTutela)
    (p : Persona) (h : r.tutorEnEjercicio s = some p) :
    r.tutelaCompatible (s.parentesco p) (s.esRegente p) p.cargoPolitico = true := by
  simp only [Reglas.tutorEnEjercicio] at h
  split at h
  · rename_i q t ht
    cases h
    exact (r.impedimentos_nil_iff s _).1 (r.tutor_impedimentos s _ t [] ht).symm
  · cases h

/-- Art. 60.1: el tutor testamentario designado cumple siempre los requisitos. -/
theorem Reglas.tutor_testamentario_apto (r : Reglas) (s : SituacionTutela) (p : Persona)
    (is : List Impedimento) (h : r.tutor s = .designado p .testamentaria is) :
    r.aptoTutorTestamentario p = true := by
  simp only [Reglas.tutor] at h
  split at h
  · rename_i q hq
    cases h
    exact (Option.filter_eq_some_iff.1 hq).2
  · split at h
    · split at h <;> cases h
    · cases h
    · cases h

/-- Art. 60.1: la tutela queda pendiente del nombramiento de las Cortes solo
si no hay tutor testamentario válido ni progenitor que pueda serlo. -/
theorem Reglas.tutor_pendiente (r : Reglas) (s : SituacionTutela) (o : Organo)
    (h : r.tutor s = .pendienteDeNombramiento o) :
    s.testamento.filter r.aptoTutorTestamentario = none ∧ r.progenitoresTutores s = [] ∧
    o = r.nombraTutor := by
  simp only [Reglas.tutor] at h
  split at h
  · cases h
  · rename_i hq
    split at h
    · rename_i hg
      split at h
      · cases h
      · cases h
        exact ⟨hq, hg, rfl⟩
    · cases h
    · cases h

/-- Art. 60.2: con la incompatibilidad en vigor, ningún tutor compatible
ejerce cargo político. -/
theorem Reglas.tutor_sin_cargo_politico (r : Reglas) (par : Parentesco) (reg cargo : Bool)
    (hr : r.tutelaIncompatibleConCargoPolitico = true)
    (h : r.tutelaCompatible par reg cargo = true) : cargo = false := by
  simp [Reglas.tutelaCompatible, hr] at h
  exact h.2

/-- Art. 60.2: con la incompatibilidad en vigor, quien ejerce la tutela no
tiene cargo ni representación política. -/
theorem Reglas.tutor_en_ejercicio_sin_cargo (r : Reglas) (s : SituacionTutela)
    (p : Persona) (hr : r.tutelaIncompatibleConCargoPolitico = true)
    (h : r.tutorEnEjercicio s = some p) : p.cargoPolitico = false :=
  r.tutor_sin_cargo_politico _ _ _ hr (r.tutor_en_ejercicio_compatible s p h)

/-- Art. 60.1: Regente y tutor a la vez solo el padre, la madre o un
ascendiente directo. -/
theorem acumulacion_solo_ascendientes (par : Parentesco) :
    vigente.tutelaCompatible par true false = true ↔ par ≠ .otro := by
  cases par <;> decide

/-- Art. 60.1: el testamento prevalece sobre la madre viuda; sin testamento
válido es tutora la madre viuda; si volvió a casarse, la tutela está pendiente
de que nombren las Cortes, y nombrado alguien, es tutor dativo. -/
example :
    vigente.tutor {
      testamento := some tioEj
      madre := some { madreEj with viudo := true } } = .designado tioEj .testamentaria [] ∧
    vigente.tutor {
      testamento := some { tioEj with nacionalidad := .espanolaAdquirida }
      madre := some { madreEj with viudo := true } } =
        .designado { madreEj with viudo := true } (.legitima .madre) [] ∧
    vigente.tutor { madre := some madreEj } = .pendienteDeNombramiento .cortesGenerales ∧
    vigente.tutor { madre := some madreEj, nombrado := some tioEj } =
      .designado tioEj .dativa [] := by decide

/-- Art. 60.2: el tutor testamentario con cargo político está designado pero
no puede ejercer; antes el modelo lo devolvía como tutor sin más. -/
example :
    vigente.tutor { testamento := some { tioEj with cargoPolitico := true } } =
      .designado { tioEj with cargoPolitico := true } .testamentaria [.cargoPolitico] ∧
    vigente.tutorEnEjercicio { testamento := some { tioEj with cargoPolitico := true } } =
      none ∧
    vigente.tutorEnEjercicio { testamento := some tioEj } = some tioEj := by decide

/-- Art. 60.1: el tutor que además es Regente solo puede serlo si es padre,
madre o ascendiente directo del Rey: el tío Regente no puede ejercer la
tutela; la madre viuda y Regente, sí; el abuelo Regente, también. -/
example :
    vigente.tutor { testamento := some tioEj, regentes := [tioEj] } =
      .designado tioEj .testamentaria [.acumulacionConRegencia] ∧
    vigente.tutorEnEjercicio {
      madre := some { madreEj with viudo := true }
      regentes := [{ madreEj with viudo := true }] } = some { madreEj with viudo := true } ∧
    vigente.tutorEnEjercicio {
      testamento := some tioEj
      ascendientes := [tioEj.id]
      regentes := [tioEj] } = some tioEj := by decide

/-! ## Juramentos (art. 61) -/

/-- Art. 61: contenido del juramento de cada uno. El Príncipe heredero y los
Regentes prestan "el mismo juramento" que el Rey "así como el de fidelidad al
Rey". -/
def Reglas.juramento (r : Reglas) (j : Jurante) : List Compromiso :=
  if j = .rey then r.juramentoRey
  else if r.juranElMismo.contains j then r.juramentoRey ++ r.juramentoAnadido
  else []

/-- Art. 61: ocasión en que jura. -/
def Reglas.ocasion (r : Reglas) (j : Jurante) : Option Ocasion :=
  (r.ocasionJuramento.find? (·.1 == j)).map (·.2)

/-- Art. 61: lo jurado cubre todo el juramento debido. -/
def Reglas.juramentoCompleto (r : Reglas) (j : Jurante) (prestado : List Compromiso) : Bool :=
  (r.juramento j).all prestado.contains

/-- Art. 61.2: quien presta "el mismo juramento" jura todo lo que jura el Rey,
con cualesquiera reglas. -/
theorem Reglas.juramento_incluye_el_del_rey (r : Reglas) (j : Jurante)
    (hj : r.juranElMismo.contains j = true) (c : Compromiso) (hc : c ∈ r.juramentoRey) :
    c ∈ r.juramento j := by
  simp only [Reglas.juramento]
  split
  · exact hc
  · simp [hc]

/-- Art. 61: el Rey no jura fidelidad al Rey; el heredero y el Regente sí. -/
example : Compromiso.fidelidadAlRey ∉ vigente.juramento .rey ∧
    Compromiso.fidelidadAlRey ∈ vigente.juramento .principeHeredero ∧
    Compromiso.fidelidadAlRey ∈ vigente.juramento .regente := by decide

/-- Art. 61: cada uno jura en su ocasión. -/
example : vigente.ocasion .rey = some .proclamacionAnteCortes ∧
    vigente.ocasion .principeHeredero = some .mayoriaDeEdad ∧
    vigente.ocasion .regente = some .tomaDeFunciones := by decide

/-! ## Atribuciones y actos (arts. 62, 63 y 65) -/

/-- Art. 62: la atribución corresponde al Rey. -/
def Reglas.corresponde (r : Reglas) (a : Atribucion) : Bool := r.atribuciones.contains a

/-- Arts. 62, 63 y 65: el acto corresponde al Rey: ejerce una atribución del
art. 62, o es un acto internacional del art. 63, o es de los que el art. 65
le da sobre su dotación y su Casa. Cada grupo tiene su propio dato en
`Reglas`. -/
def Reglas.actoDelRey (r : Reglas) (a : Acto) : Bool :=
  match a.atribucion with
  | some t => r.corresponde t
  | none => r.actosInternacionales.contains a || r.actosCasa.contains a

/-- Arts. 62, 63.2 y 63.3: presupuestos del acto. -/
def Reglas.condicionesDe (r : Reglas) (a : Acto) : List Condicion :=
  (r.condiciones.filter (·.1 == a)).map (·.2)

/-- Arts. 62, 63.2 y 63.3: el acto corresponde al Rey y se han cumplido
todos sus presupuestos (propuesta, petición, autorización, acuerdo, términos
de la Constitución, arreglo a la ley). `cumplidas` son los hechos del caso. -/
def Reglas.procede (r : Reglas) (a : Acto) (cumplidas : List Condicion) : Bool :=
  r.actoDelRey a && (r.condicionesDe a).all cumplidas.contains

/-- Art. 62 i): la ley "no podrá autorizar indultos generales". -/
def Reglas.graciaAdmisible (r : Reglas) (indultoGeneral : Bool) : Bool :=
  !indultoGeneral || r.indultosGenerales

/-- Arts. 65.1 y 65.2: el Rey realiza el acto "libremente". -/
def Reglas.libre (r : Reglas) (a : Acto) : Bool := r.actosLibres.contains a

/-- Art. 65.1: el reparto de la "cantidad global" es válido si no la excede;
siendo libre la distribución, no necesita la conformidad de otro órgano. -/
def Reglas.distribucionValida (r : Reglas) (dotacion : Nat) (partidas : List Nat)
    (conformidad : Option Organo) : Bool :=
  decide (partidas.sum ≤ dotacion) && (r.libre .distribucionDotacion || conformidad.isSome)

/-- Art. 63.1: los representantes extranjeros en España están válidamente
acreditados si lo están ante el órgano que el precepto señala. -/
def Reglas.acreditacionExtranjeraValida (r : Reglas) (ante : Organo) : Bool :=
  ante == r.acreditadosAnte

/-- Art. 62: las diez atribuciones corresponden al Rey. -/
theorem corresponde_todas (a : Atribucion) : vigente.corresponde a = true := by
  cases a <;> decide

/-- Todos los actos del modelo corresponden al Rey en el texto vigente. -/
theorem actoDelRey_todos (a : Acto) : vigente.actoDelRey a = true := by
  cases a <;> decide

/-- Art. 65: los actos sobre la dotación y la Casa son del Rey por su propio
dato, no por estar exentos de refrendo: una enmienda que suprimiera la
exención del art. 65.2 los dejaría como actos del Rey, libres y con refrendo;
y otra que quitara al Rey el nombramiento de su Casa lo dejaría sin el acto
aunque siguiera en la lista de exentos. -/
example :
    ({ vigente with sinRefrendo := [] } : Reglas).actoDelRey .nombramientoCasa = true ∧
    ({ vigente with sinRefrendo := [] } : Reglas).libre .nombramientoCasa = true ∧
    ({ vigente with actosCasa := [.distribucionDotacion] } : Reglas).actoDelRey
      .nombramientoCasa = false := by decide

/-- Art. 63.1: los representantes extranjeros están acreditados ante el Rey,
no ante el Gobierno. -/
example : vigente.acreditacionExtranjeraValida .rey = true ∧
    vigente.acreditacionExtranjeraValida .gobierno = false := by decide

/-- Art. 63.3: sin autorización previa de las Cortes Generales el Rey no
declara la guerra ni hace la paz. -/
theorem guerra_y_paz_con_autorizacion :
    vigente.procede .declaracionGuerra [] = false ∧
    vigente.procede .paz [] = false ∧
    vigente.procede .declaracionGuerra [.autorizacionDe .cortesGenerales] = true ∧
    vigente.procede .paz [.autorizacionDe .cortesGenerales] = true := by decide

/-- Art. 62 e) y g): los Ministros se nombran y separan a propuesta del
Presidente del Gobierno, y el Rey preside el Consejo de Ministros cuando lo
estima oportuno y a petición del Presidente: ninguna de las dos cosas basta
sola. -/
theorem ministros_a_propuesta :
    vigente.procede .nombramientoMinistro [] = false ∧
    vigente.procede .separacionMinistro [] = false ∧
    vigente.procede .nombramientoMinistro [.propuestaDe .presidenteGobierno] = true ∧
    vigente.procede .presidenciaConsejoMinistros [] = false ∧
    vigente.procede .presidenciaConsejoMinistros [.peticionDe .presidenteGobierno] = false ∧
    vigente.procede .presidenciaConsejoMinistros [.estimacionDelRey] = false ∧
    vigente.procede .presidenciaConsejoMinistros
      [.estimacionDelRey, .peticionDe .presidenteGobierno] = true := by
  decide

/-- Art. 62 b), c), d), f) e i) y art. 63.2: los actos que el texto sujeta a
la Constitución, a la ley o a un acuerdo previo no proceden sin ese
presupuesto, y proceden con él. -/
theorem actos_con_presupuesto :
    vigente.procede .disolucionCortes [] = false ∧
    vigente.procede .disolucionCortes [.terminosDeLaConstitucion] = true ∧
    vigente.procede .convocatoriaReferendum [] = false ∧
    vigente.procede .convocatoriaReferendum [.casoPrevistoEnLaConstitucion] = true ∧
    vigente.procede .cesePresidente [] = false ∧
    vigente.procede .expedicionDecretos [] = false ∧
    vigente.procede .expedicionDecretos [.acuerdoDe .consejoMinistros] = true ∧
    vigente.procede .honoresYDistinciones [] = false ∧
    vigente.procede .derechoDeGracia [] = false ∧
    vigente.procede .derechoDeGracia [.arregloALaLey] = true ∧
    vigente.procede .consentimientoTratados [] = false ∧
    vigente.procede .consentimientoTratados [.conformidadConConstitucionYLeyes] = true := by
  decide

/-- Cumplir más condiciones nunca impide un acto, con cualesquiera reglas. -/
theorem Reglas.procede_mono (r : Reglas) (a : Acto) (c c' : List Condicion)
    (hs : ∀ x ∈ c, x ∈ c') (h : r.procede a c = true) : r.procede a c' = true := by
  simp only [Reglas.procede, Bool.and_eq_true, List.all_eq_true, List.contains_iff_mem] at *
  exact ⟨h.1, fun x hx => hs x (h.2 x hx)⟩

/-- Art. 62 i): no caben indultos generales; sí los particulares. -/
example : vigente.graciaAdmisible true = false ∧ vigente.graciaAdmisible false = true := by
  decide

/-- Art. 65.1: el Rey distribuye la dotación sin conformidad de nadie, pero no
más de lo recibido. -/
theorem distribucion_libre (dotacion : Nat) (partidas : List Nat) :
    vigente.distribucionValida dotacion partidas none = true ↔ partidas.sum ≤ dotacion := by
  simp [Reglas.distribucionValida, Reglas.libre, vigente]

/-- Art. 65.2: el Rey nombra y releva "libremente" a los miembros de su Casa:
los dos actos proceden sin presupuesto alguno. -/
theorem casa_libre :
    vigente.libre .nombramientoCasa = true ∧ vigente.libre .relevoCasa = true ∧
    vigente.procede .nombramientoCasa [] = true ∧
    vigente.procede .relevoCasa [] = true := by decide

/-! ## Refrendo y responsabilidad (arts. 56.3, 64 y 65.2) -/

/-- Arts. 56.3 y 65.2: el acto vale sin refrendo. -/
def Reglas.exento (r : Reglas) (a : Acto) : Bool := r.sinRefrendo.contains a

/-- Art. 64.1: quién puede refrendar el acto. Vacío para los exentos. En la
regla general, el Ministro competente solo figura si el acto está entre los
de `refrendoMinisterial`. -/
def Reglas.refrendantes (r : Reglas) (a : Acto) : List Refrendante :=
  if r.exento a then []
  else if r.refrendoPresidenteCongreso.contains a then [.presidenteCongreso]
  else r.refrendoGeneral.filter fun x =>
    x != .ministroCompetente || r.refrendoMinisterial.contains a

/-- Art. 56.3: validez del acto según quién lo refrenda (`none`: nadie). Sin
refrendo de quien corresponde el acto carece de validez, salvo los exentos. -/
def Reglas.refrendoValido (r : Reglas) (a : Acto) (refrendo : Option Refrendante) : Bool :=
  r.exento a ||
  match refrendo with
  | some x => (r.refrendantes a).contains x
  | none => false

/-- Art. 56.3: lo que cabe exigir al Rey: proceder contra su persona, si no
es inviolable; hacerle responder de sus actos, si está sujeto a
responsabilidad. -/
def Reglas.exigibleAlRey (r : Reglas) : Exigencia → Bool
  | .procesoContraSuPersona => !r.reyInviolable
  | .responsabilidadPorSusActos => r.reyResponsable

/-- Arts. 56.3 y 64.2: quién responde de un acto del Rey. -/
def Reglas.responsables (r : Reglas) (refrendo : Option Refrendante) : List Sujeto :=
  (if r.reyResponsable then [.rey] else []) ++
  (if r.respondeRefrendante then refrendo.toList.map .refrendante else [])

/-- Arts. 56.3, 62, 63 y 64: el acto es válido: corresponde al Rey, se
cumplieron sus presupuestos y lleva el refrendo debido. -/
def Reglas.actoValido (r : Reglas) (a : Acto) (cumplidas : List Condicion)
    (refrendo : Option Refrendante) : Bool :=
  r.procede a cumplidas && r.refrendoValido a refrendo

/-- Art. 56.3: con cualesquiera reglas, un acto no exento carece de validez
sin refrendo. -/
theorem Reglas.sin_refrendo_invalido (r : Reglas) (a : Acto) (h : r.exento a = false) :
    r.refrendoValido a none = false := by
  simp [Reglas.refrendoValido, h]

/-- Con cualesquiera reglas, el refrendo no suple los presupuestos del acto:
un acto que no procede no es válido, lo refrende quien lo refrende. -/
theorem Reglas.refrendo_no_suple (r : Reglas) (a : Acto) (cumplidas : List Condicion)
    (refrendo : Option Refrendante) (h : r.procede a cumplidas = false) :
    r.actoValido a cumplidas refrendo = false := by
  simp [Reglas.actoValido, h]

/-- Arts. 62 b) y f): el refrendo no valida por sí solo la disolución de las
Cortes ni un decreto que no acordó el Consejo de Ministros; antes el modelo
los daba por válidos con la lista de condiciones vacía. -/
example :
    vigente.actoValido .disolucionCortes [] (some .presidenteGobierno) = false ∧
    vigente.actoValido .expedicionDecretos [] (some .presidenteGobierno) = false ∧
    vigente.actoValido .disolucionCortes [.terminosDeLaConstitucion]
      (some .presidenteGobierno) = true ∧
    vigente.actoValido .expedicionDecretos [.acuerdoDe .consejoMinistros]
      (some .presidenteGobierno) = true := by decide

/-- Arts. 56.3 y 65.2: en el texto vigente todo acto del Rey necesita
refrendo, salvo nombrar y relevar a los miembros de su Casa. -/
theorem refrendo_necesario (a : Acto) :
    vigente.refrendoValido a none = true ↔ a = .nombramientoCasa ∨ a = .relevoCasa := by
  cases a <;> decide

/-- Art. 64.1: todo acto no exento tiene quien lo refrende. -/
theorem refrendo_determinado (a : Acto) (h : vigente.exento a = false) :
    vigente.refrendantes a ≠ [] := by
  cases a <;> revert h <;> decide

/-- Art. 64.1: el Presidente del Congreso refrenda exactamente la propuesta y
el nombramiento del Presidente del Gobierno y la disolución del art. 99; el
Presidente del Gobierno no puede refrendar esos actos. -/
theorem refrendo_presidente_congreso (a : Acto) :
    vigente.refrendoValido a (some .presidenteCongreso) = true ∧ vigente.exento a = false ↔
      a = .propuestaCandidato ∨ a = .nombramientoPresidente ∨ a = .disolucionArt99 := by
  cases a <;> decide

/-- Art. 64.1: con cualesquiera reglas, un Ministro solo refrenda válidamente
un acto no exento si el acto está entre los de refrendo ministerial. -/
theorem Reglas.refrendo_ministerial (r : Reglas) (a : Acto) (he : r.exento a = false)
    (hc : r.refrendoPresidenteCongreso.contains a = false)
    (h : r.refrendoValido a (some .ministroCompetente) = true) :
    r.refrendoMinisterial.contains a = true := by
  simp only [Reglas.refrendoValido, he, Bool.false_or, Reglas.refrendantes, hc,
    Bool.false_eq_true, ite_false, List.contains_iff_mem, List.mem_filter] at h
  simpa using h.2

/-- Art. 64.1, "en su caso": el Ministro competente refrenda la sanción de una
ley, pero no el nombramiento de un Ministro ni la presidencia del Consejo, que
refrenda el Presidente del Gobierno. -/
example :
    vigente.refrendoValido .sancion (some .ministroCompetente) = true ∧
    vigente.refrendoValido .nombramientoMinistro (some .ministroCompetente) = false ∧
    vigente.refrendoValido .nombramientoMinistro (some .presidenteGobierno) = true ∧
    vigente.refrendoValido .presidenciaConsejoMinistros (some .ministroCompetente) = false := by
  decide

/-- Art. 64.1: la disolución ordinaria la refrenda el Presidente del Gobierno
y la del art. 99 no. -/
example :
    vigente.refrendoValido .disolucionCortes (some .presidenteGobierno) = true ∧
    vigente.refrendoValido .disolucionArt99 (some .presidenteGobierno) = false := by decide

/-- Art. 56.3: en el texto vigente no cabe proceder contra la persona del Rey
ni hacerle responder de sus actos. -/
theorem rey_inviolable_e_irresponsable (e : Exigencia) :
    vigente.exigibleAlRey e = false := by
  cases e <;> decide

/-- Art. 56.3: las dos garantías son datos separados: una enmienda que hiciera
responsable al Rey no tocaría su inviolabilidad. -/
example :
    ({ vigente with reyResponsable := true } : Reglas).exigibleAlRey
      .responsabilidadPorSusActos = true ∧
    ({ vigente with reyResponsable := true } : Reglas).exigibleAlRey
      .procesoContraSuPersona = false := by decide

/-- Art. 56.3: si las reglas no hacen responsable al Rey, el Rey no responde
de ningún acto, lo refrende quien lo refrende. -/
theorem Reglas.rey_irresponsable (r : Reglas) (h : r.reyResponsable = false)
    (refrendo : Option Refrendante) : Sujeto.rey ∉ r.responsables refrendo := by
  cases hr : r.respondeRefrendante <;> simp [Reglas.responsables, h, hr]

/-- Art. 56.3: el Rey nunca es responsable en el texto vigente. -/
theorem rey_nunca_responsable (refrendo : Option Refrendante) :
    Sujeto.rey ∉ vigente.responsables refrendo :=
  vigente.rey_irresponsable rfl refrendo

/-- Arts. 56.3 y 64.2: no hay acto válido sin responsable, salvo los exentos:
si responde el refrendante, de todo acto válido y no exento responde alguien. -/
theorem Reglas.acto_valido_tiene_responsable (r : Reglas) (a : Acto)
    (refrendo : Option Refrendante) (hr : r.respondeRefrendante = true)
    (he : r.exento a = false) (hv : r.refrendoValido a refrendo = true) :
    ∃ x, refrendo = some x ∧ Sujeto.refrendante x ∈ r.responsables refrendo := by
  cases refrendo with
  | none => simp [Reglas.refrendoValido, he] at hv
  | some x => exact ⟨x, rfl, by simp [Reglas.responsables, hr]⟩

/-- Art. 65.2: de los actos sin refrendo no responde nadie. -/
example : vigente.refrendoValido .nombramientoCasa none = true ∧
    vigente.actoValido .nombramientoCasa [] none = true ∧
    vigente.responsables none = [] := by decide

/-- Art. 65.1: distribuir la dotación sí necesita refrendo (lectura literal
del art. 56.3). -/
example : vigente.refrendoValido .distribucionDotacion none = false ∧
    vigente.actoValido .distribucionDotacion [] (some .presidenteGobierno) = true := by decide

/-- Arts. 63.3 y 64.1: la declaración de guerra exige a la vez autorización
de las Cortes y refrendo. -/
example :
    vigente.actoValido .declaracionGuerra [.autorizacionDe .cortesGenerales] none = false ∧
    vigente.actoValido .declaracionGuerra [] (some .presidenteGobierno) = false ∧
    vigente.actoValido .declaracionGuerra [.autorizacionDe .cortesGenerales]
      (some .presidenteGobierno) = true := by decide

/-! ## Invariantes -/

/-- Propiedades del Título II que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "responsabilidad_cubierta"
    descripcion := "Si el Rey no responde de sus actos, responde quien los refrenda."
    articulos := [art 56 3, art 64 2]
    vale := fun r => r.reyResponsable || r.respondeRefrendante },
  { nombre := "inviolabilidad_cubierta"
    descripcion := "Si la persona del Rey es inviolable, de sus actos responde quien los refrenda."
    articulos := [art 56 3, art 64 2]
    vale := fun r => !r.reyInviolable || r.respondeRefrendante },
  { nombre := "refrendo_determinado"
    descripcion := "Todo acto del Rey no exento tiene quien lo refrende."
    articulos := [art 56 3, art 64 1]
    vale := fun r => Acto.todos.all fun a => r.exento a || !(r.refrendantes a).isEmpty },
  { nombre := "exentos_solo_art_65_2"
    descripcion := "Solo valen sin refrendo los actos del art. 65.2."
    articulos := [art 56 3, art 65 2]
    vale := fun r => r.sinRefrendo.all (·.fundamento == art 65 2) },
  { nombre := "refrendo_congreso_no_exento"
    descripcion := "Ningún acto que refrenda el Presidente del Congreso está exento de refrendo."
    articulos := [art 64 1, art 65 2]
    vale := fun r => r.refrendoPresidenteCongreso.all (!r.exento ·) },
  { nombre := "refrendo_ministerial_en_regla_general"
    descripcion := "El refrendo ministerial solo cabe en actos de la regla general: ni exentos ni del Presidente del Congreso."
    articulos := [art 64 1]
    vale := fun r => r.refrendoMinisterial.all fun a =>
      !r.exento a && !r.refrendoPresidenteCongreso.contains a },
  { nombre := "actos_con_atribucion"
    descripcion := "Todo acto con refrendo o condición es un acto que corresponde al Rey."
    articulos := [art 62, art 63 1, art 63 2, art 63 3, art 64 1]
    vale := fun r => r.refrendoPresidenteCongreso.all r.actoDelRey &&
      r.condiciones.all (r.actoDelRey ·.1) },
  { nombre := "actos_reglados_con_presupuesto"
    descripcion := "Disolver las Cortes, convocar a referéndum, expedir decretos y obligar al Estado por tratado no proceden sin su presupuesto."
    articulos := [art 62, art 63 2]
    vale := fun r => !r.procede .disolucionCortes [] && !r.procede .convocatoriaReferendum [] &&
      !r.procede .expedicionDecretos [] && !r.procede .consentimientoTratados [] },
  { nombre := "guerra_y_paz_autorizadas"
    descripcion := "Declarar la guerra y hacer la paz exigen autorización previa."
    articulos := [art 63 3]
    vale := fun r => !r.procede .declaracionGuerra [] && !r.procede .paz [] },
  { nombre := "acreditacion_ante_el_jefe_del_estado"
    descripcion := "Los representantes extranjeros están acreditados ante el Jefe del Estado."
    articulos := [art 56 1, art 63 1]
    vale := fun r => r.acreditacionExtranjeraValida r.jefeDelEstado },
  { nombre := "actos_libres_sin_condicion"
    descripcion := "Los actos que el Rey realiza libremente le corresponden y no tienen presupuestos."
    articulos := [art 65 1, art 65 2]
    vale := fun r => r.actosLibres.all fun a => r.procede a [] },
  { nombre := "exclusion_exige_prohibicion"
    descripcion := "Nadie queda excluido de la sucesión sin matrimonio prohibido."
    articulos := [art 57 4]
    vale := fun r => !r.excluido { id := 0, sexo := .varon, nacimiento := 0 } },
  { nombre := "sucesion_por_ley_organica"
    descripcion := "Abdicaciones, renuncias y dudas sucesorias se resuelven por la norma reservada."
    articulos := [art 57 5]
    vale := fun r => [MateriaSucesoria.abdicacion, .renuncia, .dudaDeHecho,
      .dudaDeDerecho].all fun m => (r.normaPara m).isSome },
  { nombre := "consorte_puede_ser_regente"
    descripcion := "Si un progenitor del Rey está llamado a la Regencia, el consorte puede asumirla."
    articulos := [art 58, art 59 1]
    vale := fun r => r.regenciaProgenitores.isEmpty || r.consortePuedeAsumir .regencia },
  { nombre := "consorte_sin_actos_del_rey"
    descripcion := "El consorte no realiza actos del Rey."
    articulos := [art 58]
    vale := fun r => Acto.todos.all fun a => !r.consortePuedeAsumir (.actoDelRey a) },
  { nombre := "regente_mayor_de_edad"
    descripcion := "La Regencia exige la mayoría de edad que piden los arts. 59.1 y 59.2."
    articulos := [art 59 1, art 59 2, art 59 4]
    vale := fun r => r.requisitosRegente.contains .mayorDeEdad },
  { nombre := "regencia_dura_su_causa"
    descripcion := "La Regencia por minoría del Rey o del heredero no termina mientras dura la minoría, y termina con ella."
    articulos := [art 59 1, art 59 2]
    vale := fun r =>
      !r.terminoRegenciaMinoria.cumplido { rey := .menor } &&
      r.terminoRegenciaMinoria.cumplido { rey := .capaz } &&
      !r.terminoRegenciaHerederoMenor.cumplido
        { rey := .inhabilitado true,
          llamados := [{ id := 1, sexo := .varon, nacimiento := 0, mayorDeEdad := false }] } &&
      r.terminoRegenciaHerederoMenor.cumplido
        { rey := .inhabilitado true,
          llamados := [{ id := 1, sexo := .varon, nacimiento := 0 }] } },
  { nombre := "regencia_electiva_posible"
    descripcion := "La Regencia nombrada admite alguna composición y ninguna vacía."
    articulos := [art 59 3]
    vale := fun r => !r.composicionRegenciaElectiva.isEmpty &&
      r.composicionRegenciaElectiva.all (· > 0) },
  { nombre := "regencia_electiva_impar"
    descripcion := "La Regencia nombrada tiene siempre un número impar de miembros."
    articulos := [art 59 3]
    vale := fun r => r.composicionRegenciaElectiva.all (· % 2 == 1) },
  { nombre := "progenitores_acumulan_regencia_y_tutela"
    descripcion := "Los progenitores llamados a la Regencia y a la tutela pueden acumularlas."
    articulos := [art 59 1, art 60 1]
    vale := fun r => r.regenciaProgenitores.all fun g =>
      !r.tutelaProgenitores.contains g || r.tutelaCompatible g.parentesco true false },
  { nombre := "juramento_incluye_el_del_rey"
    descripcion := "El heredero y el Regente juran todo lo que jura el Rey, y todos tienen ocasión."
    articulos := [art 61 1, art 61 2]
    vale := fun r => [Jurante.rey, .principeHeredero, .regente].all fun j =>
      r.juramentoCompleto .rey (r.juramento j) && (r.ocasion j).isSome &&
      !(r.juramento j).isEmpty },
  { nombre := "sin_indultos_generales"
    descripcion := "El derecho de gracia no alcanza a los indultos generales."
    articulos := [art 62]
    vale := fun r => !r.graciaAdmisible true && r.graciaAdmisible false }
]

/-- El texto vigente cumple todos los invariantes del Título II. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 56 1, .declarativo
    "Jefatura del Estado, símbolo, arbitraje y moderación: principios sin regla evaluable; las funciones expresas están en los arts. 62 y 63."
    [``Reglas.jefeDelEstado, ``Reglas.actoDelRey]⟩,
  ⟨art 56 2, .declarativo "Título del Rey: dato sin regla evaluable."
    [``Reglas.tituloRey, ``Reglas.otrosTitulosCorona]⟩,
  ⟨art 56 3, .formalizado [``Reglas.reyInviolable, ``Reglas.reyResponsable,
    ``Reglas.exigibleAlRey, ``Reglas.refrendoValido, ``Reglas.responsables, ``Reglas.exento]⟩,
  ⟨art 57 1, .formalizado [``Reglas.fundador, ``Reglas.deLaDinastia, ``Reglas.sexoPreferido,
    ``Reglas.prefiere, ``Reglas.empate, ``Reglas.llamados, ``Reglas.orden,
    ``Reglas.ordenCierto, ``Reglas.sucesor]⟩,
  ⟨art 57 2, .formalizado [``Reglas.principeHeredero, ``Reglas.tituloHeredero]⟩,
  ⟨art 57 3, .formalizado [``Reglas.proveeExtincion, ``Reglas.provision]⟩,
  ⟨art 57 4, .formalizado [``Reglas.prohibenMatrimonio, ``Reglas.excluido,
    ``Reglas.exclusionAlcanzaDescendientes, ``Reglas.lineaFuera, ``Reglas.llamados]⟩,
  ⟨art 57 5, .formalizado [``Reglas.normaSucesion, ``Reglas.normaPara, ``Renuncia,
    ``Reglas.llamable, ``Reglas.lineaFuera, ``Duda, ``Reglas.dudas, ``Reglas.resuelve,
    ``Reglas.provision]⟩,
  ⟨art 58, .formalizado [``Reglas.funcionesConsorte, ``Reglas.consortePuedeAsumir]⟩,
  ⟨art 59 1, .formalizado [``Reglas.regenciaProgenitores, ``Reglas.progenitoresRegentes,
    ``Reglas.regenciaPorMinoria, ``Reglas.regencia, ``Reglas.regentes,
    ``Reglas.terminoRegenciaMinoria, ``Reglas.terminoRegencia]⟩,
  ⟨art 59 2, .formalizado [``Reglas.regenciaPorInhabilitacion, ``Reglas.regencia,
    ``Reglas.terminoRegenciaHerederoMenor, ``Reglas.terminoRegencia,
    ``TerminoRegencia.cumplido]⟩,
  ⟨art 59 3, .formalizado [``Reglas.nombraRegencia, ``Reglas.composicionRegenciaElectiva,
    ``Reglas.composicionPosible, ``Reglas.regenciaElectivaValida, ``Reglas.regenciaNombrada]⟩,
  ⟨art 59 4, .formalizado [``Reglas.requisitosRegente, ``Reglas.aptoRegente]⟩,
  ⟨art 59 5, .declarativo
    "Naturaleza de la Regencia (mandato constitucional, en nombre del Rey): sin regla evaluable."
    [``Reglas.regenciaEnNombreDe]⟩,
  ⟨art 60 1, .formalizado [``Reglas.requisitosTutorTestamentario,
    ``Reglas.tutelaProgenitores, ``Reglas.progenitoresTutores, ``Reglas.tutor,
    ``Reglas.nombraTutor, ``Reglas.acumulanRegenciaYTutela, ``Reglas.tutelaCompatible,
    ``Reglas.impedimentos, ``Reglas.tutorEnEjercicio]⟩,
  ⟨art 60 2, .formalizado [``Reglas.tutelaIncompatibleConCargoPolitico,
    ``Reglas.tutelaCompatible, ``Reglas.impedimentos, ``Reglas.tutorEnEjercicio]⟩,
  ⟨art 61 1, .formalizado [``Reglas.juramentoRey, ``Reglas.juramento, ``Reglas.ocasion]⟩,
  ⟨art 61 2, .formalizado [``Reglas.juranElMismo, ``Reglas.juramentoAnadido,
    ``Reglas.juramento, ``Reglas.juramentoCompleto]⟩,
  ⟨art 62, .formalizado [``Atribucion, ``Reglas.atribuciones, ``Reglas.corresponde,
    ``Condicion, ``Reglas.condiciones, ``Reglas.procede, ``Reglas.graciaAdmisible]⟩,
  ⟨art 63 1, .formalizado [``Reglas.actosInternacionales, ``Reglas.actoDelRey,
    ``Reglas.acreditadosAnte, ``Reglas.acreditacionExtranjeraValida]⟩,
  ⟨art 63 2, .formalizado [``Reglas.actosInternacionales, ``Reglas.actoDelRey,
    ``Reglas.condiciones, ``Reglas.procede]⟩,
  ⟨art 63 3, .formalizado [``Reglas.condiciones, ``Reglas.procede]⟩,
  ⟨art 64 1, .formalizado [``Reglas.refrendoGeneral, ``Reglas.refrendoMinisterial,
    ``Reglas.refrendoPresidenteCongreso, ``Reglas.refrendantes, ``Reglas.refrendoValido]⟩,
  ⟨art 64 2, .formalizado [``Reglas.respondeRefrendante, ``Reglas.responsables]⟩,
  ⟨art 65 1, .formalizado [``Reglas.dotacionAprobadaPor, ``Reglas.actosCasa,
    ``Reglas.actosLibres, ``Reglas.libre, ``Reglas.distribucionValida]⟩,
  ⟨art 65 2, .formalizado [``Reglas.actosCasa, ``Reglas.actosLibres, ``Reglas.libre,
    ``Reglas.sinRefrendo, ``Reglas.exento]⟩
]

#guard coberturaCompleta (articulos 56 65) cobertura

end CE78.TituloII
