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

/-- Lo que el Título II necesita saber de una persona. `nacimiento` es una
fecha ordinal (año, o día contado desde un origen): menor número, más edad.
La mayoría de edad la fija el art. 12, de otro Título; aquí entra como hecho. -/
structure Persona where
  id : Nat
  sexo : Sexo
  nacimiento : Nat
  vivo : Bool := true
  mayorDeEdad : Bool := true
  nacionalidad : Nacionalidad := .espanolaDeNacimiento
  /-- Abdicó o renunció a sus derechos sucesorios (art. 57.5). -/
  renuncia : Bool := false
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

/-- Condición previa que el texto impone a un acto del Rey. -/
inductive Condicion where
  /-- "a propuesta de" (art. 62 e). -/
  | propuestaDe (o : Organo)
  /-- "a petición de" (art. 62 g). -/
  | peticionDe (o : Organo)
  /-- "previa autorización de" (art. 63.3). -/
  | autorizacionDe (o : Organo)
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
  /-- Art. 56.3: la persona del Rey está sujeta a responsabilidad. -/
  reyResponsable : Bool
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
  /-- Art. 59.1: progenitores del Rey llamados a la Regencia, por orden. -/
  regenciaProgenitores : List Progenitor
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
  /-- Art. 60.1: progenitores llamados a la tutela a falta de testamento, por
  orden. -/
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
  /-- Arts. 62 e), 62 g) y 63.3: condiciones previas de cada acto. -/
  condiciones : List (Acto × Condicion)
  /-- Art. 62 i): la ley puede autorizar indultos generales. -/
  indultosGenerales : Bool
  /-- Art. 63: actos de relación internacional que corresponden al Rey. -/
  actosInternacionales : List Acto
  /-- Art. 64.1: quién refrenda por regla general. -/
  refrendoGeneral : List Refrendante
  /-- Art. 64.1: actos que refrenda el Presidente del Congreso. -/
  refrendoPresidenteCongreso : List Acto
  /-- Arts. 56.3 y 65.2: actos válidos sin refrendo. -/
  sinRefrendo : List Acto
  /-- Art. 64.2: de los actos del Rey responde quien los refrenda. -/
  respondeRefrendante : Bool
  /-- Art. 65.1: la dotación sale de los Presupuestos del Estado, que
  aprueban las Cortes. -/
  dotacionAprobadaPor : Organo
  /-- Art. 65.1: el Rey distribuye libremente la dotación. -/
  distribucionLibre : Bool
  deriving Repr

/-- El Título II en vigor.

INTERPRETACIÓN (art. 57.4): "contra la expresa prohibición del Rey y de las
Cortes Generales" exige las dos prohibiciones. Se rechaza la lectura
disyuntiva, en la que bastaría la de uno de los dos.

INTERPRETACIÓN (art. 58): la tutela del art. 60.1 no cuenta como "función
constitucional" vedada al consorte, porque el propio art. 60.1 llama al padre
o a la madre. Se rechaza leer el art. 58 como límite de la tutela.

INTERPRETACIÓN (art. 59.1): "el padre o la madre" no fija preferencia entre
ambos; cuando los dos viven y son aptos se sigue el orden de mención del
texto, primero el padre. Se rechaza dejar el caso indeterminado, que rompería
la entrada "inmediata" en la Regencia.

INTERPRETACIÓN (arts. 56.3 y 65): la excepción al refrendo es solo "lo
dispuesto en el artículo 65, 2". La libre distribución de la dotación del
art. 65.1 es un acto del Rey no exceptuado y sigue la regla general. Se
rechaza extender la excepción a todo el art. 65.

INTERPRETACIÓN (art. 64.1): "por el Presidente del Gobierno y, en su caso,
por los Ministros competentes" admite a cualquiera de los dos como
refrendante de un acto de la regla general; el modelo no decide qué Ministro
es competente. Se rechaza exigir siempre ambos refrendos. -/
def vigente : Reglas where
  jefeDelEstado := .rey
  tituloRey := "Rey de España"
  otrosTitulosCorona := true
  reyResponsable := false
  sexoPreferido := some .varon
  tituloHeredero := "Príncipe de Asturias"
  proveeExtincion := .cortesGenerales
  prohibenMatrimonio := [.rey, .cortesGenerales]
  exclusionAlcanzaDescendientes := true
  normaSucesion := .leyOrganica
  materiasNormaSucesion := [.abdicacion, .renuncia, .dudaDeHecho, .dudaDeDerecho]
  funcionesConsorte := [.regencia]
  regenciaProgenitores := [.padre, .madre]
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
    (.nombramientoMinistro, .propuestaDe .presidenteGobierno),
    (.separacionMinistro, .propuestaDe .presidenteGobierno),
    (.presidenciaConsejoMinistros, .peticionDe .presidenteGobierno),
    (.declaracionGuerra, .autorizacionDe .cortesGenerales),
    (.paz, .autorizacionDe .cortesGenerales)]
  indultosGenerales := false
  actosInternacionales := [.acreditacionEmbajadores, .consentimientoTratados,
    .declaracionGuerra, .paz]
  refrendoGeneral := [.presidenteGobierno, .ministroCompetente]
  refrendoPresidenteCongreso := [.propuestaCandidato, .nombramientoPresidente,
    .disolucionArt99]
  sinRefrendo := [.nombramientoCasa, .relevoCasa]
  respondeRefrendante := true
  dotacionAprobadaPor := .cortesGenerales
  distribucionLibre := true

/-! ## Sucesión (art. 57) -/

/-- Art. 57.4: la persona contrajo matrimonio contra la prohibición expresa
de todos los órganos que el precepto nombra. -/
def Reglas.excluido (r : Reglas) (p : Persona) : Bool :=
  !r.prohibenMatrimonio.isEmpty &&
  r.prohibenMatrimonio.all (p.matrimonioProhibidoPor.contains ·)

/-- Arts. 57.1, 57.4 y 57.5: la persona puede ser llamada al trono: vive, no
ha abdicado ni renunciado y no está excluida.

INTERPRETACIÓN (art. 57.5): la abdicación y la renuncia apartan solo a quien
las hace; sus descendientes conservan su lugar, como los de un premuerto. Se
rechaza que arrastren a la línea, efecto que el texto reserva expresamente a
la exclusión del art. 57.4 ("por sí y sus descendientes"). -/
def Reglas.llamable (r : Reglas) (p : Persona) : Bool :=
  p.vivo && !p.renuncia && !r.excluido p

/-- Art. 57.1: entre hermanos (mismo grado de la misma línea), `a` es
preferido a `b`: "el varón a la mujer, y en el mismo sexo, la persona de más
edad a la de menos". Sin sexo preferido solo decide la edad. -/
def Reglas.prefiere (r : Reglas) (a b : Persona) : Bool :=
  match r.sexoPreferido with
  | some s => if a.sexo = b.sexo then decide (a.nacimiento < b.nacimiento) else a.sexo == s
  | none => decide (a.nacimiento < b.nacimiento)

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
("representación"). Art. 57.4: la línea de un excluido queda fuera.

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
    if r.excluido p && r.exclusionAlcanzaDescendientes then []
    else (if r.llamable p then [p] else []) ++
      (r.ordenar (r.ramas hijos)).flatMap (·.2)
/-- Las líneas de una lista de hermanos, sin ordenar. -/
def Reglas.ramas (r : Reglas) : List Arbol → List Rama
  | [] => []
  | t :: ts => (t.persona, r.llamados t) :: r.ramas ts
end

/-- Art. 57.1: el orden de sucesión entre los descendientes de la raíz del
árbol.

INTERPRETACIÓN (art. 57.1): la raíz es el causante de quien parten las líneas
("los sucesores de S. M. Don Juan Carlos I de Borbón") y no figura en el
orden; quien ocupa el trono sí figura mientras sea llamable. -/
def Reglas.orden (r : Reglas) (a : Arbol) : List Persona :=
  (r.ordenar (r.ramas a.hijos)).flatMap (·.2)

/-- Art. 57.1: la persona llamada al trono cuando queda vacante. -/
def Reglas.sucesor (r : Reglas) (a : Arbol) : Option Persona := (r.orden a).head?

/-- Art. 57.1: el orden de sucesión detrás de quien reina. -/
def Reglas.ordenTras (r : Reglas) (a : Arbol) (rey : Persona) : List Persona :=
  (r.orden a).filter (·.id != rey.id)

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
  deriving DecidableEq, Repr

/-- Arts. 57.1 y 57.3: sucede el primer llamado; extinguidas todas las
líneas, provee el órgano del art. 57.3. -/
def Reglas.provision (r : Reglas) (a : Arbol) : Provision :=
  match r.sucesor a with
  | some p => .llamado p
  | none => .provee r.proveeExtincion

/-- Art. 57.5: clase de norma que resuelve la materia, si el precepto la
reserva. -/
def Reglas.normaPara (r : Reglas) (m : MateriaSucesoria) : Option Norma :=
  if r.materiasNormaSucesion.contains m then some r.normaSucesion else none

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

/-- Todo el que figura en el orden de sucesión vive, no ha renunciado y no
está excluido, con cualesquiera reglas y cualquier árbol. -/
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
  simp [Reglas.llamados, he, hd]

/-- El sucesor es único: el llamamiento designa a lo sumo a una persona. -/
theorem Reglas.sucesor_unico (r : Reglas) (a : Arbol) (p q : Persona)
    (hp : r.sucesor a = some p) (hq : r.sucesor a = some q) : p = q := by
  rw [hp] at hq; exact Option.some.inj hq

/-- El sucesor encabeza el orden y es llamable. -/
theorem Reglas.sucesor_llamable (r : Reglas) (a : Arbol) (p : Persona)
    (h : r.sucesor a = some p) : r.llamable p = true := by
  apply r.orden_llamable a
  simp only [Reglas.sucesor] at h
  exact List.mem_of_head? h

/-- Art. 57.3: el trono vacante siempre tiene provisión determinada, y el
órgano del art. 57.3 provee exactamente cuando no queda nadie llamado. -/
theorem Reglas.provision_extincion (r : Reglas) (a : Arbol) :
    r.provision a = .provee r.proveeExtincion ↔ r.orden a = [] := by
  simp only [Reglas.provision, Reglas.sucesor]
  cases h : r.orden a <;> simp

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

/-- Art. 57.1, "en el mismo grado, el varón a la mujer": con preferencia del
varón, el hijo varón menor precede a la hija mayor. -/
theorem Reglas.varon_menor_precede_a_hija_mayor (r : Reglas) (raiz hija hijo : Persona)
    (hr : r.sexoPreferido = some .varon)
    (h1 : hija.sexo = .mujer) (h2 : hijo.sexo = .varon)
    (l1 : r.llamable hija = true) (l2 : r.llamable hijo = true)
    (e1 : r.excluido hija = false) (e2 : r.excluido hijo = false) :
    r.orden (.nodo raiz [.hoja hija, .hoja hijo]) = [hijo, hija] := by
  rw [r.orden_dos]
  simp [Reglas.prefiere, Reglas.llamados, Reglas.ramas, Reglas.ordenar,
    hr, h1, h2, l1, l2, e1, e2]

/-- Suprimida la preferencia del varón, precede la primogénita aunque su
hermano sea varón. -/
theorem Reglas.sin_preferencia_precede_el_primogenito (r : Reglas)
    (raiz mayor menor : Persona) (hr : r.sexoPreferido = none)
    (hn : mayor.nacimiento < menor.nacimiento)
    (l1 : r.llamable mayor = true) (l2 : r.llamable menor = true)
    (e1 : r.excluido mayor = false) (e2 : r.excluido menor = false) :
    r.orden (.nodo raiz [.hoja mayor, .hoja menor]) = [mayor, menor] ∧
    r.sucesor (.nodo raiz [.hoja mayor, .hoja menor]) = some mayor := by
  have h : r.orden (.nodo raiz [.hoja mayor, .hoja menor]) = [mayor, menor] := by
    rw [r.orden_dos]
    have : ¬ menor.nacimiento < mayor.nacimiento := by omega
    simp [Reglas.prefiere, Reglas.llamados, Reglas.ramas, Reglas.ordenar,
      hr, this, l1, l2, e1, e2]
  exact ⟨h, by simp [Reglas.sucesor, h]⟩

/-- Art. 57.1, "representación": los descendientes del hermano preferido que
no puede ser llamado (premuerto o renunciante) ocupan su lugar y preceden a
toda la línea del otro hermano. -/
theorem Reglas.representacion (r : Reglas) (raiz primero : Persona)
    (hijos : List Arbol) (tb : Arbol)
    (hp : r.prefiere tb.persona primero = false)
    (hl : r.llamable primero = false) (he : r.excluido primero = false) :
    r.orden (.nodo raiz [.nodo primero hijos, tb]) =
      r.orden (.nodo primero hijos) ++ r.llamados tb := by
  rw [r.orden_dos]
  simp [hp, Reglas.llamados, hl, he, Reglas.orden]

/-! ### Ejemplos -/

/-- Dinastía de ejemplo: el causante (0); sus hijos, una mujer de 1963 (1),
otra de 1965 (2) y un varón de 1968 (3); dos nietos por (1), varón de 1998
(4) y mujer de 2000 (5); dos nietas por (3), de 2005 (6) y de 2007 (7). -/
def dinastia : Arbol :=
  .nodo ⟨0, .varon, 1938, true, true, .espanolaDeNacimiento, true, [], false, false⟩ [
    .nodo { id := 1, sexo := .mujer, nacimiento := 1963 } [
      .hoja { id := 4, sexo := .varon, nacimiento := 1998 },
      .hoja { id := 5, sexo := .mujer, nacimiento := 2000 }],
    .hoja { id := 2, sexo := .mujer, nacimiento := 1965 },
    .nodo { id := 3, sexo := .varon, nacimiento := 1968 } [
      .hoja { id := 6, sexo := .mujer, nacimiento := 2005 },
      .hoja { id := 7, sexo := .mujer, nacimiento := 2007 }]]

/-- Con las reglas vigentes va primero la línea del varón (3, 6, 7), después
la de la hija mayor (1, 4, 5) y al final la de la menor (2). Dentro de la
línea de (3), sus hijas preceden a las hermanas de él. -/
example : (vigente.orden dinastia).map (·.id) = [3, 6, 7, 1, 4, 5, 2] := by decide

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

/-- Art. 57.5: la renuncia se resuelve por ley orgánica. -/
example : vigente.normaPara .renuncia = some .leyOrganica := by decide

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

/-- Los hechos de los que depende la Regencia. -/
structure SituacionRegencia where
  rey : EstadoRey
  padre : Option Persona := none
  madre : Option Persona := none
  /-- Orden de sucesión detrás del Rey (`Reglas.ordenTras`); su cabeza es el
  Príncipe heredero. -/
  llamados : List Persona := []
  deriving Repr

def SituacionRegencia.progenitor (s : SituacionRegencia) : Progenitor → Option Persona
  | .padre => s.padre
  | .madre => s.madre

/-- Título por el que una persona es llamada a la Regencia. -/
inductive TituloRegencia where
  /-- Art. 59.1: padre o madre del Rey. -/
  | progenitor (g : Progenitor)
  /-- Art. 59.1: pariente mayor de edad más próximo a suceder. -/
  | pariente
  /-- Art. 59.2: Príncipe heredero. -/
  | heredero
  deriving DecidableEq, Repr

/-- Resultado del art. 59. -/
inductive Regencia where
  /-- El Rey ejerce su autoridad: no hay Regencia. -/
  | noProcede
  /-- Arts. 59.1 y 59.2: Regencia de la persona llamada. -/
  | legitima (p : Persona) (t : TituloRegencia)
  /-- Art. 59.3: Regencia nombrada por el órgano de `nombraRegencia`. -/
  | electiva
  deriving DecidableEq, Repr

/-- Art. 59.4: la persona puede ejercer la Regencia. -/
def Reglas.aptoRegente (r : Reglas) (p : Persona) : Bool :=
  p.vivo && r.requisitosRegente.all p.cumple

/-- Art. 59.1: el primer progenitor del Rey, en el orden de
`regenciaProgenitores`, que puede ser Regente. -/
def Reglas.progenitorRegente (r : Reglas) (s : SituacionRegencia) :
    Option (Persona × Progenitor) :=
  r.regenciaProgenitores.findSome? fun g =>
    match s.progenitor g with
    | some p => if r.aptoRegente p then some (p, g) else none
    | none => none

/-- Art. 59.1 (y art. 59.3 en su defecto): progenitor del Rey; a falta de él,
el primero del orden de sucesión que pueda ser Regente; si no hay nadie,
Regencia nombrada.

INTERPRETACIÓN (arts. 59.1 y 59.4): los requisitos del art. 59.4 filtran a
los llamados: el progenitor o pariente que no es español o no es mayor de
edad se salta y se pasa al siguiente ("en su defecto"). Se rechaza que el
llamamiento de una persona inhábil agote el art. 59.1 y lleve directamente a
la Regencia nombrada del art. 59.3. -/
def Reglas.regenciaPorMinoria (r : Reglas) (s : SituacionRegencia) : Regencia :=
  match r.progenitorRegente s with
  | some (p, g) => .legitima p (.progenitor g)
  | none =>
    match s.llamados.find? r.aptoRegente with
    | some p => .legitima p .pariente
    | none => .electiva

/-- Art. 59: quién ejerce la Regencia.

INTERPRETACIÓN (art. 59.2): sin reconocimiento de la imposibilidad por las
Cortes Generales no se abre la Regencia. Se rechaza que baste la
inhabilitación de hecho.

INTERPRETACIÓN (art. 59.2): "Si no lo fuere" se refiere solo a la minoría de
edad del Príncipe heredero, y solo entonces se procede como en el art. 59.1.
Si no hay Príncipe heredero, o es mayor de edad pero no cumple el art. 59.4,
no hay "persona a quien corresponda la Regencia" y se aplica el art. 59.3. Se
rechaza extender la remisión al art. 59.1 a esos casos, que el texto no
menciona. -/
def Reglas.regencia (r : Reglas) (s : SituacionRegencia) : Regencia :=
  match s.rey with
  | .capaz => .noProcede
  | .menor => r.regenciaPorMinoria s
  | .inhabilitado false => .noProcede
  | .inhabilitado true =>
    match s.llamados.head? with
    | none => .electiva
    | some h =>
      if h.mayorDeEdad then
        if r.aptoRegente h then .legitima h .heredero else .electiva
      else r.regenciaPorMinoria s

/-- Arts. 59.3 y 59.4: la Regencia nombrada es válida si su número de
miembros es uno de los admitidos y todos pueden ser Regentes. -/
def Reglas.regenciaElectivaValida (r : Reglas) (ps : List Persona) : Bool :=
  r.composicionRegenciaElectiva.contains ps.length && ps.all r.aptoRegente

theorem Reglas.progenitorRegente_apto (r : Reglas) (s : SituacionRegencia)
    (p : Persona) (g : Progenitor) (h : r.progenitorRegente s = some (p, g)) :
    r.aptoRegente p = true := by
  obtain ⟨g', _, hg⟩ := List.exists_of_findSome?_eq_some h
  split at hg
  · split at hg
    · rename_i q _ hq
      cases hg; exact hq
    · cases hg
  · cases hg

theorem Reglas.regenciaPorMinoria_apto (r : Reglas) (s : SituacionRegencia)
    (p : Persona) (t : TituloRegencia) (h : r.regenciaPorMinoria s = .legitima p t) :
    r.aptoRegente p = true := by
  simp only [Reglas.regenciaPorMinoria] at h
  split at h
  · rename_i q g hq
    cases h; exact r.progenitorRegente_apto s _ g hq
  · split at h
    · rename_i q hq
      cases h; exact (List.find?_some hq)
    · cases h

/-- Art. 59.4: con cualesquiera reglas, quien resulta llamado a la Regencia
cumple los requisitos para ejercerla. -/
theorem Reglas.regente_apto (r : Reglas) (s : SituacionRegencia) (p : Persona)
    (t : TituloRegencia) (h : r.regencia s = .legitima p t) :
    r.aptoRegente p = true := by
  simp only [Reglas.regencia] at h
  split at h
  · cases h
  · exact r.regenciaPorMinoria_apto s p t h
  · cases h
  · split at h
    · cases h
    · split at h
      · split at h
        · rename_i hq
          cases h; exact hq
        · cases h
      · exact r.regenciaPorMinoria_apto s p t h

theorem Reglas.regenciaPorMinoria_determinada (r : Reglas) (s : SituacionRegencia) :
    r.regenciaPorMinoria s ≠ .noProcede := by
  simp only [Reglas.regenciaPorMinoria]
  split
  · simp
  · split <;> simp

/-- Ausencia de bloqueo (art. 59): siendo el Rey menor, o reconocida su
inhabilitación, siempre hay Regencia determinada, de una persona llamada o
nombrada, con cualesquiera reglas y cualquier situación familiar. -/
theorem Reglas.regencia_determinada (r : Reglas) (s : SituacionRegencia)
    (h : s.rey = .menor ∨ s.rey = .inhabilitado true) :
    r.regencia s ≠ .noProcede := by
  simp only [Reglas.regencia]
  rcases h with h | h <;> rw [h] <;> simp only
  · exact r.regenciaPorMinoria_determinada s
  · split
    · simp
    · split
      · split <;> simp
      · exact r.regenciaPorMinoria_determinada s

/-- No hay Regencia mientras el Rey es capaz. -/
theorem Reglas.sin_regencia_si_capaz (r : Reglas) (s : SituacionRegencia)
    (h : s.rey = .capaz) : r.regencia s = .noProcede := by
  simp [Reglas.regencia, h]

/-- Art. 59.3: la Regencia nombrada vigente solo es válida con una, tres o
cinco personas. -/
theorem electiva_una_tres_o_cinco (ps : List Persona)
    (h : vigente.regenciaElectivaValida ps = true) :
    ps.length = 1 ∨ ps.length = 3 ∨ ps.length = 5 := by
  simp only [Reglas.regenciaElectivaValida, vigente, Bool.and_eq_true] at h
  simpa using h.1

/-- Arts. 59.3 y 59.4: y lo es con cualquiera de esos números si todos los
nombrados pueden ser Regentes. -/
theorem electiva_valida (ps : List Persona)
    (hn : ps.length = 1 ∨ ps.length = 3 ∨ ps.length = 5)
    (ha : ∀ p ∈ ps, vigente.aptoRegente p = true) :
    vigente.regenciaElectivaValida ps = true := by
  simp only [Reglas.regenciaElectivaValida, Bool.and_eq_true, List.all_eq_true]
  refine ⟨?_, ha⟩
  rcases hn with h | h | h <;> rw [h] <;> decide

/-- Una Regencia nombrada de dos personas no es válida. -/
example (a b : Persona) : vigente.regenciaElectivaValida [a, b] = false := by
  simp [Reglas.regenciaElectivaValida, vigente]

private def madreEj : Persona := { id := 10, sexo := .mujer, nacimiento := 1972 }
private def tioEj : Persona := { id := 11, sexo := .varon, nacimiento := 1970 }
private def hermanaEj : Persona :=
  { id := 12, sexo := .mujer, nacimiento := 2012, mayorDeEdad := false }

/-- Art. 59.1: Rey menor con madre apta: Regente la madre. -/
example :
    vigente.regencia {
      rey := .menor
      madre := some madreEj
      llamados := [hermanaEj, tioEj] } = .legitima madreEj (.progenitor .madre) := by decide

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

/-- Art. 59.2: heredera menor: se procede como en el art. 59.1. -/
example :
    vigente.regencia {
      rey := .inhabilitado true
      madre := some madreEj
      llamados := [hermanaEj, tioEj] } = .legitima madreEj (.progenitor .madre) := by decide

/-- Art. 59.3: Rey menor sin nadie: Regencia nombrada por las Cortes. -/
example : vigente.regencia { rey := .menor } = .electiva ∧
    vigente.nombraRegencia = .cortesGenerales := by decide

/-! ## Tutela (art. 60) -/

/-- Los hechos de los que depende la tutela del Rey menor. -/
structure SituacionTutela where
  /-- Persona nombrada en el testamento del Rey difunto. -/
  testamento : Option Persona := none
  padre : Option Persona := none
  madre : Option Persona := none
  deriving Repr

def SituacionTutela.progenitor (s : SituacionTutela) : Progenitor → Option Persona
  | .padre => s.padre
  | .madre => s.madre

/-- Resultado del art. 60.1. -/
inductive Tutela where
  | testamentaria (p : Persona)
  | legitima (p : Persona) (g : Progenitor)
  /-- Nombrada por el órgano de `nombraTutor`. -/
  | dativa
  deriving DecidableEq, Repr

/-- Art. 60.1: el nombrado en testamento cumple los requisitos. -/
def Reglas.aptoTutorTestamentario (r : Reglas) (p : Persona) : Bool :=
  p.vivo && r.requisitosTutorTestamentario.all p.cumple

/-- Art. 60.1: el progenitor puede ser tutor: vive y, si se exige, permanece
viudo. -/
def Reglas.progenitorTutor (r : Reglas) (s : SituacionTutela) :
    Option (Persona × Progenitor) :=
  r.tutelaProgenitores.findSome? fun g =>
    match s.progenitor g with
    | some p =>
      if p.vivo && (!r.tutelaExigeViudedad || p.viudo) then some (p, g) else none
    | none => none

/-- Art. 60.1: tutor del Rey menor: el nombrado en testamento que cumpla los
requisitos; si no, el padre o la madre viudos; en su defecto, lo nombra el
órgano de `nombraTutor`.

INTERPRETACIÓN (art. 60.1): el nombramiento testamentario de quien no es
mayor de edad y español de nacimiento se tiene por no hecho y se pasa al
padre o a la madre. Se rechaza que el nombramiento inválido cierre el paso a
los progenitores y lleve directamente a las Cortes Generales. -/
def Reglas.tutor (r : Reglas) (s : SituacionTutela) : Tutela :=
  match s.testamento.filter r.aptoTutorTestamentario with
  | some p => .testamentaria p
  | none =>
    match r.progenitorTutor s with
    | some (p, g) => .legitima p g
    | none => .dativa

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

/-- Art. 60.1: el tutor testamentario designado cumple siempre los requisitos. -/
theorem Reglas.tutor_testamentario_apto (r : Reglas) (s : SituacionTutela) (p : Persona)
    (h : r.tutor s = .testamentaria p) : r.aptoTutorTestamentario p = true := by
  simp only [Reglas.tutor] at h
  split at h
  · rename_i q hq
    cases h
    exact (Option.filter_eq_some_iff.1 hq).2
  · split at h <;> cases h

/-- Art. 60.1: la tutela pasa a las Cortes solo si no hay tutor testamentario
válido ni progenitor que pueda serlo. -/
theorem Reglas.tutor_dativo_iff (r : Reglas) (s : SituacionTutela) :
    r.tutor s = .dativa ↔
      s.testamento.filter r.aptoTutorTestamentario = none ∧ r.progenitorTutor s = none := by
  simp only [Reglas.tutor]
  split
  · rename_i hq; simp [hq]
  · rename_i hq
    split
    · rename_i hg; simp [hq, hg]
    · rename_i hg; simp [hq, hg]

/-- Art. 60.2: con la incompatibilidad en vigor, ningún tutor compatible
ejerce cargo político. -/
theorem Reglas.tutor_sin_cargo_politico (r : Reglas) (par : Parentesco) (reg cargo : Bool)
    (hr : r.tutelaIncompatibleConCargoPolitico = true)
    (h : r.tutelaCompatible par reg cargo = true) : cargo = false := by
  simp [Reglas.tutelaCompatible, hr] at h
  exact h.2

/-- Art. 60.1: Regente y tutor a la vez solo el padre, la madre o un
ascendiente directo. -/
theorem acumulacion_solo_ascendientes (par : Parentesco) :
    vigente.tutelaCompatible par true false = true ↔ par ≠ .otro := by
  cases par <;> decide

/-- Art. 60.1: el testamento prevalece sobre la madre viuda; sin testamento
válido es tutora la madre viuda; si volvió a casarse, nombran las Cortes. -/
example :
    vigente.tutor {
      testamento := some tioEj
      madre := some { madreEj with viudo := true } } = .testamentaria tioEj ∧
    vigente.tutor {
      testamento := some { tioEj with nacionalidad := .espanolaAdquirida }
      madre := some { madreEj with viudo := true } } =
        .legitima { madreEj with viudo := true } .madre ∧
    vigente.tutor { madre := some madreEj } = .dativa := by decide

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
art. 62, o es un acto internacional del art. 63, o es de los del art. 65. -/
def Reglas.actoDelRey (r : Reglas) (a : Acto) : Bool :=
  match a.atribucion with
  | some t => r.corresponde t
  | none => r.actosInternacionales.contains a || a.fundamento.precepto == .art 65

/-- Arts. 62 e), 62 g) y 63.3: condiciones previas del acto. -/
def Reglas.condicionesDe (r : Reglas) (a : Acto) : List Condicion :=
  (r.condiciones.filter (·.1 == a)).map (·.2)

/-- Arts. 62 e), 62 g) y 63.3: se han cumplido las condiciones previas del
acto (propuesta, petición o autorización). -/
def Reglas.procede (r : Reglas) (a : Acto) (cumplidas : List Condicion) : Bool :=
  r.actoDelRey a && (r.condicionesDe a).all cumplidas.contains

/-- Art. 62 i): la ley "no podrá autorizar indultos generales". -/
def Reglas.graciaAdmisible (r : Reglas) (indultoGeneral : Bool) : Bool :=
  !indultoGeneral || r.indultosGenerales

/-- Art. 65.1: el reparto de la "cantidad global" es válido si no la excede;
siendo libre la distribución, no necesita la conformidad de otro órgano. -/
def Reglas.distribucionValida (r : Reglas) (dotacion : Nat) (partidas : List Nat)
    (conformidad : Option Organo) : Bool :=
  decide (partidas.sum ≤ dotacion) && (r.distribucionLibre || conformidad.isSome)

/-- Art. 62: las diez atribuciones corresponden al Rey. -/
theorem corresponde_todas (a : Atribucion) : vigente.corresponde a = true := by
  cases a <;> decide

/-- Todos los actos del modelo corresponden al Rey en el texto vigente. -/
theorem actoDelRey_todos (a : Acto) : vigente.actoDelRey a = true := by
  cases a <;> decide

/-- Art. 63.3: sin autorización previa de las Cortes Generales el Rey no
declara la guerra ni hace la paz. -/
theorem guerra_y_paz_con_autorizacion :
    vigente.procede .declaracionGuerra [] = false ∧
    vigente.procede .paz [] = false ∧
    vigente.procede .declaracionGuerra [.autorizacionDe .cortesGenerales] = true ∧
    vigente.procede .paz [.autorizacionDe .cortesGenerales] = true := by decide

/-- Art. 62 e) y g): los Ministros se nombran y separan a propuesta del
Presidente del Gobierno, y el Rey preside el Consejo de Ministros a petición
suya. -/
theorem ministros_a_propuesta :
    vigente.procede .nombramientoMinistro [] = false ∧
    vigente.procede .separacionMinistro [] = false ∧
    vigente.procede .nombramientoMinistro [.propuestaDe .presidenteGobierno] = true ∧
    vigente.procede .presidenciaConsejoMinistros [] = false ∧
    vigente.procede .presidenciaConsejoMinistros [.peticionDe .presidenteGobierno] = true := by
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
  simp [Reglas.distribucionValida, vigente]

/-! ## Refrendo y responsabilidad (arts. 56.3, 64 y 65.2) -/

/-- Arts. 56.3 y 65.2: el acto vale sin refrendo. -/
def Reglas.exento (r : Reglas) (a : Acto) : Bool := r.sinRefrendo.contains a

/-- Art. 64.1: quién puede refrendar el acto. Vacío para los exentos. -/
def Reglas.refrendantes (r : Reglas) (a : Acto) : List Refrendante :=
  if r.exento a then []
  else if r.refrendoPresidenteCongreso.contains a then [.presidenteCongreso]
  else r.refrendoGeneral

/-- Art. 56.3: validez del acto según quién lo refrenda (`none`: nadie). Sin
refrendo de quien corresponde el acto carece de validez, salvo los exentos. -/
def Reglas.refrendoValido (r : Reglas) (a : Acto) (refrendo : Option Refrendante) : Bool :=
  r.exento a ||
  match refrendo with
  | some x => (r.refrendantes a).contains x
  | none => false

/-- Arts. 56.3 y 64.2: quién responde de un acto del Rey. -/
def Reglas.responsables (r : Reglas) (refrendo : Option Refrendante) : List Sujeto :=
  (if r.reyResponsable then [.rey] else []) ++
  (if r.respondeRefrendante then refrendo.toList.map .refrendante else [])

/-- Arts. 56.3, 62, 63 y 64: el acto es válido: corresponde al Rey, se
cumplieron sus condiciones previas y lleva el refrendo debido. -/
def Reglas.actoValido (r : Reglas) (a : Acto) (cumplidas : List Condicion)
    (refrendo : Option Refrendante) : Bool :=
  r.procede a cumplidas && r.refrendoValido a refrendo

/-- Art. 56.3: con cualesquiera reglas, un acto no exento carece de validez
sin refrendo. -/
theorem Reglas.sin_refrendo_invalido (r : Reglas) (a : Acto) (h : r.exento a = false) :
    r.refrendoValido a none = false := by
  simp [Reglas.refrendoValido, h]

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

/-- Art. 64.1: la disolución ordinaria la refrenda el Presidente del Gobierno
y la del art. 99 no. -/
example :
    vigente.refrendoValido .disolucionCortes (some .presidenteGobierno) = true ∧
    vigente.refrendoValido .disolucionArt99 (some .presidenteGobierno) = false := by decide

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
  { nombre := "actos_con_atribucion"
    descripcion := "Todo acto con refrendo o condición es un acto que corresponde al Rey."
    articulos := [art 62, art 63 1, art 63 2, art 63 3, art 64 1]
    vale := fun r => r.refrendoPresidenteCongreso.all r.actoDelRey &&
      r.condiciones.all (r.actoDelRey ·.1) },
  { nombre := "guerra_y_paz_autorizadas"
    descripcion := "Declarar la guerra y hacer la paz exigen autorización previa."
    articulos := [art 63 3]
    vale := fun r => !r.procede .declaracionGuerra [] && !r.procede .paz [] },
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
  ⟨art 56 3, .formalizado [``Reglas.reyResponsable, ``Reglas.refrendoValido,
    ``Reglas.responsables, ``Reglas.exento]⟩,
  ⟨art 57 1, .formalizado [``Reglas.sexoPreferido, ``Reglas.prefiere, ``Reglas.llamados,
    ``Reglas.orden, ``Reglas.sucesor]⟩,
  ⟨art 57 2, .formalizado [``Reglas.principeHeredero, ``Reglas.tituloHeredero]⟩,
  ⟨art 57 3, .formalizado [``Reglas.proveeExtincion, ``Reglas.provision]⟩,
  ⟨art 57 4, .formalizado [``Reglas.prohibenMatrimonio, ``Reglas.excluido,
    ``Reglas.exclusionAlcanzaDescendientes, ``Reglas.llamados]⟩,
  ⟨art 57 5, .formalizado [``Reglas.normaSucesion, ``Reglas.normaPara, ``Reglas.llamable]⟩,
  ⟨art 58, .formalizado [``Reglas.funcionesConsorte, ``Reglas.consortePuedeAsumir]⟩,
  ⟨art 59 1, .formalizado [``Reglas.regenciaProgenitores, ``Reglas.progenitorRegente,
    ``Reglas.regenciaPorMinoria, ``Reglas.regencia]⟩,
  ⟨art 59 2, .formalizado [``Reglas.regencia]⟩,
  ⟨art 59 3, .formalizado [``Reglas.nombraRegencia, ``Reglas.composicionRegenciaElectiva,
    ``Reglas.regenciaElectivaValida]⟩,
  ⟨art 59 4, .formalizado [``Reglas.requisitosRegente, ``Reglas.aptoRegente]⟩,
  ⟨art 59 5, .declarativo
    "Naturaleza de la Regencia (mandato constitucional, en nombre del Rey): sin regla evaluable."
    [``Reglas.regenciaEnNombreDe]⟩,
  ⟨art 60 1, .formalizado [``Reglas.requisitosTutorTestamentario, ``Reglas.tutor,
    ``Reglas.nombraTutor, ``Reglas.acumulanRegenciaYTutela, ``Reglas.tutelaCompatible]⟩,
  ⟨art 60 2, .formalizado [``Reglas.tutelaIncompatibleConCargoPolitico,
    ``Reglas.tutelaCompatible]⟩,
  ⟨art 61 1, .formalizado [``Reglas.juramentoRey, ``Reglas.juramento, ``Reglas.ocasion]⟩,
  ⟨art 61 2, .formalizado [``Reglas.juranElMismo, ``Reglas.juramentoAnadido,
    ``Reglas.juramento, ``Reglas.juramentoCompleto]⟩,
  ⟨art 62, .formalizado [``Atribucion, ``Reglas.atribuciones, ``Reglas.corresponde,
    ``Reglas.condiciones, ``Reglas.procede, ``Reglas.graciaAdmisible]⟩,
  ⟨art 63 1, .formalizado [``Reglas.actosInternacionales, ``Reglas.actoDelRey]⟩,
  ⟨art 63 2, .formalizado [``Reglas.actosInternacionales, ``Reglas.actoDelRey]⟩,
  ⟨art 63 3, .formalizado [``Reglas.condiciones, ``Reglas.procede]⟩,
  ⟨art 64 1, .formalizado [``Reglas.refrendoGeneral, ``Reglas.refrendoPresidenteCongreso,
    ``Reglas.refrendantes, ``Reglas.refrendoValido]⟩,
  ⟨art 64 2, .formalizado [``Reglas.respondeRefrendante, ``Reglas.responsables]⟩,
  ⟨art 65 1, .formalizado [``Reglas.dotacionAprobadaPor, ``Reglas.distribucionLibre,
    ``Reglas.distribucionValida]⟩,
  ⟨art 65 2, .formalizado [``Reglas.sinRefrendo, ``Reglas.exento]⟩
]

#guard coberturaCompleta (articulos 56 65) cobertura

end CE78.TituloII
