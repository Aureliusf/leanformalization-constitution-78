import CE78.Comun

/-!
# Título Preliminar, Título II y Título VI como datos

Fuente: BOE-A-1978-31229, texto consolidado. Arts. 1-9 (`ReglasPreliminar`),
56-65 (`ReglasCorona`) y 117-127 (`ReglasJudicatura`).

Cada regla es un campo de una estructura y las funciones reciben la estructura,
de modo que una enmienda puede cambiar el dato y con él el resultado. Las
decisiones de lectura van marcadas con `INTERPRETACIÓN`.
-/

namespace CE78

/-! # Título Preliminar (arts. 1-9) -/

namespace Preliminar

/-- Art. 1.1: rasgos del Estado. -/
inductive RasgoEstado where
  | social | democratico | deDerecho
  deriving Repr, DecidableEq

/-- Art. 1.1: valores superiores del ordenamiento jurídico. -/
inductive ValorSuperior where
  | libertad | justicia | igualdad | pluralismoPolitico
  deriving Repr, DecidableEq

/-- Art. 1.2: titular de la soberanía nacional. Las alternativas a
`puebloEspanol` solo existen para poder expresar enmiendas. -/
inductive Soberano where
  | puebloEspanol | rey | cortesGenerales
  deriving Repr, DecidableEq

/-- Art. 1.3: forma política del Estado. Las alternativas a
`monarquiaParlamentaria` solo existen para poder expresar enmiendas. -/
inductive FormaPolitica where
  | monarquiaParlamentaria | republica | otraMonarquia
  deriving Repr, DecidableEq

/-- Art. 2: titulares del derecho a la autonomía. -/
inductive EntidadAutonomica where
  | nacionalidad | region
  deriving Repr, DecidableEq

/-- Art. 4.1: colores de la bandera. -/
inductive Color where
  | rojo | amarillo | otro
  deriving Repr, DecidableEq

/-- Art. 4.1: franja horizontal con su anchura relativa. -/
structure Franja where
  color : Color
  anchura : Nat
  deriving Repr, DecidableEq

/-- Arts. 6 y 7: régimen de partidos, sindicatos y asociaciones empresariales. -/
structure ReglaAsociacion where
  creacionLibre : Bool
  actividadLibre : Bool
  exigeRespetoConstitucionYLey : Bool
  exigeDemocraciaInterna : Bool
  deriving Repr, DecidableEq

/-- Art. 8.1: componentes de las Fuerzas Armadas. -/
inductive Ejercito where
  | tierra | armada | aire
  deriving Repr, DecidableEq

/-- Art. 8.1: misiones de las Fuerzas Armadas. -/
inductive MisionMilitar where
  | garantizarSoberaniaIndependencia
  | defenderIntegridadTerritorial
  | defenderOrdenamientoConstitucional
  deriving Repr, DecidableEq

/-- Art. 9.1: sujetos a la Constitución y al ordenamiento. -/
inductive Sujeto where
  | ciudadanos | poderesPublicos
  deriving Repr, DecidableEq

/-- Art. 9.3: principios garantizados. -/
inductive Principio where
  | legalidad | jerarquiaNormativa | publicidadNormas | irretroactividad
  | seguridadJuridica | responsabilidad | interdiccionArbitrariedad
  deriving Repr, DecidableEq

end Preliminar

open Preliminar

/-- Reglas del Título Preliminar. -/
structure ReglasPreliminar where
  /-- Art. 1.1. -/
  rasgosEstado : List RasgoEstado
  /-- Art. 1.1. -/
  valoresSuperiores : List ValorSuperior
  /-- Art. 1.2: de él emanan además los poderes del Estado. -/
  soberano : Soberano
  /-- Art. 1.3. -/
  formaPolitica : FormaPolitica
  /-- Art. 2. -/
  unidadIndisoluble : Bool
  /-- Art. 2. -/
  autonomiaGarantizada : List EntidadAutonomica
  /-- Art. 2. -/
  solidaridadGarantizada : Bool
  /-- Art. 3.1. -/
  lenguaDelEstado : String
  /-- Art. 3.1. -/
  deberConocerLenguaDelEstado : Bool
  /-- Art. 3.1. -/
  derechoUsarLenguaDelEstado : Bool
  /-- Art. 3.2. -/
  cooficialidadSegunEstatutos : Bool
  /-- Art. 3.3. -/
  protegeModalidadesLinguisticas : Bool
  /-- Art. 4.1: franjas de arriba abajo. -/
  bandera : List Franja
  /-- Art. 4.2. -/
  estatutosPuedenReconocerBanderas : Bool
  /-- Art. 4.2: las banderas propias se usan junto a la de España en edificios
  públicos y actos oficiales. -/
  banderaEspanaJuntoAPropias : Bool
  /-- Art. 5. -/
  capital : String
  /-- Art. 6. -/
  partidos : ReglaAsociacion
  /-- Art. 7. -/
  sindicatosYEmpresariales : ReglaAsociacion
  /-- Art. 8.1. -/
  ejercitos : List Ejercito
  /-- Art. 8.1. -/
  misionesMilitares : List MisionMilitar
  /-- Art. 8.2. -/
  leyOrganizacionMilitar : TipoLey
  /-- Art. 9.1. -/
  sujetosALaConstitucion : List Sujeto
  /-- Art. 9.2. -/
  mandatoIgualdadEfectiva : Bool
  /-- Art. 9.3. -/
  principios : List Principio
  deriving Repr

/-- Texto en vigor de los arts. 1-9. -/
def vigentePreliminar : ReglasPreliminar where
  rasgosEstado := [.social, .democratico, .deDerecho]
  valoresSuperiores := [.libertad, .justicia, .igualdad, .pluralismoPolitico]
  soberano := .puebloEspanol
  formaPolitica := .monarquiaParlamentaria
  unidadIndisoluble := true
  autonomiaGarantizada := [.nacionalidad, .region]
  solidaridadGarantizada := true
  lenguaDelEstado := "castellano"
  deberConocerLenguaDelEstado := true
  derechoUsarLenguaDelEstado := true
  cooficialidadSegunEstatutos := true
  protegeModalidadesLinguisticas := true
  bandera := [⟨.rojo, 1⟩, ⟨.amarillo, 2⟩, ⟨.rojo, 1⟩]
  estatutosPuedenReconocerBanderas := true
  banderaEspanaJuntoAPropias := true
  capital := "Madrid"
  partidos := ⟨true, true, true, true⟩
  sindicatosYEmpresariales := ⟨true, true, true, true⟩
  ejercitos := [.tierra, .armada, .aire]
  misionesMilitares := [.garantizarSoberaniaIndependencia,
    .defenderIntegridadTerritorial, .defenderOrdenamientoConstitucional]
  leyOrganizacionMilitar := .organica
  sujetosALaConstitucion := [.ciudadanos, .poderesPublicos]
  mandatoIgualdadEfectiva := true
  principios := [.legalidad, .jerarquiaNormativa, .publicidadNormas,
    .irretroactividad, .seguridadJuridica, .responsabilidad,
    .interdiccionArbitrariedad]

namespace ReglasPreliminar

/-- Art. 3.1-2: oficialidad de una lengua en una Comunidad Autónoma, dadas las
lenguas que declara oficiales su Estatuto. El argumento `esLenguaEspanola`
impide conferir cooficialidad a una lengua extranjera por mera inclusión.

INTERPRETACIÓN: una lengua distinta de la oficial del Estado debe ser española
y figurar en el Estatuto. Se rechaza que baste la enumeración estatutaria. -/
def esOficial (r : ReglasPreliminar) (lengua : String)
    (esLenguaEspanola : Bool) (segunEstatuto : List String) : Bool :=
  lengua == r.lenguaDelEstado ||
    (r.cooficialidadSegunEstatutos && esLenguaEspanola && segunEstatuto.contains lengua)

/-- Art. 9.3: si una disposición queda bajo la prohibición de retroactividad.

INTERPRETACIÓN: "sancionadoras no favorables o restrictivas de derechos
individuales" son dos clases, y basta pertenecer a una. Se rechaza leer
"restrictivas de derechos" como una precisión de las sancionadoras. -/
def retroactividadProhibida (r : ReglasPreliminar)
    (sancionadoraNoFavorable restrictivaDeDerechos : Bool) : Bool :=
  r.principios.contains .irretroactividad &&
    (sancionadoraNoFavorable || restrictivaDeDerechos)

end ReglasPreliminar

/-- Art. 3.1: el castellano es oficial diga lo que diga el Estatuto, también
tras cualquier enmienda, respecto de la lengua que esta fije para el Estado. -/
theorem lenguaDelEstado_oficial (r : ReglasPreliminar) (estatuto : List String) :
    r.esOficial r.lenguaDelEstado true estatuto = true := by
  simp [ReglasPreliminar.esOficial]

/-- Art. 4.1: la franja amarilla tiene doble anchura que cada roja y la bandera
es simétrica. -/
theorem bandera_vigente :
    vigentePreliminar.bandera.map (·.color) = [.rojo, .amarillo, .rojo] ∧
    vigentePreliminar.bandera.map (·.anchura) = [1, 2 * 1, 1] ∧
    vigentePreliminar.bandera.reverse = vigentePreliminar.bandera := by decide

/-- Arts. 1.2, 1.3 y 5. -/
theorem declaraciones_vigentes :
    vigentePreliminar.soberano = .puebloEspanol ∧
    vigentePreliminar.formaPolitica = .monarquiaParlamentaria ∧
    vigentePreliminar.capital = "Madrid" := ⟨rfl, rfl, rfl⟩

/-- Arts. 6 y 7: el mismo régimen para partidos y para sindicatos y
asociaciones empresariales, con democracia interna. -/
theorem asociaciones_vigentes :
    vigentePreliminar.partidos = vigentePreliminar.sindicatosYEmpresariales ∧
    vigentePreliminar.partidos.exigeDemocraciaInterna = true := by decide

/-! # Título II. De la Corona (arts. 56-65) -/

namespace Corona

/-- Art. 57.1. -/
inductive Sexo where
  | varon | mujer
  deriving Repr, DecidableEq

/-- Art. 57.1: criterios de preferencia entre personas del mismo grado. -/
inductive CriterioPreferencia where
  | varonAntesQueMujer
  | mayorAntesQueMenor
  deriving Repr, DecidableEq

/-- Art. 57: una persona del árbol sucesorio. `nacimiento` es una fecha
AAAAMMDD (menor significa más edad). `llamable` es falso para quien ha
fallecido, ha abdicado o renunciado, o ya reina.

INTERPRETACIÓN: esas causas apartan solo a la persona y sus descendientes
entran por representación. Los efectos de abdicaciones y renuncias los fija una
ley orgánica (art. 57.5), que queda fuera del modelo. -/
structure Pretendiente where
  nombre : String
  sexo : Sexo
  nacimiento : Nat
  llamable : Bool := true
  /-- Art. 57.4: casó contra la expresa prohibición del Rey. -/
  contraProhibicionDelRey : Bool := false
  /-- Art. 57.4: casó contra la expresa prohibición de las Cortes. -/
  contraProhibicionDeLasCortes : Bool := false
  deriving Repr

/-- Art. 57.1: una persona y sus líneas descendientes. -/
inductive Estirpe where
  | mk (persona : Pretendiente) (hijos : List Estirpe)

/-- Art. 57.1: la persona que encabeza una estirpe. -/
def Estirpe.persona : Estirpe → Pretendiente
  | .mk p _ => p

/-- Auxiliar: orden lexicográfico según los criterios del art. 57.1. -/
def precede : List CriterioPreferencia → Pretendiente → Pretendiente → Bool
  | [], _, _ => false
  | .varonAntesQueMujer :: cs, a, b =>
    if a.sexo = b.sexo then precede cs a b else a.sexo == .varon
  | .mayorAntesQueMenor :: cs, a, b =>
    if a.nacimiento = b.nacimiento then precede cs a b
    else decide (a.nacimiento < b.nacimiento)

/-- Auxiliar: inserción ordenada estable. Los empates conservan el orden de
entrada; para hermanos nacidos el mismo día, ese orden representa su orden de
nacimiento que la fecha AAAAMMDD no distingue (art. 57.1). -/
def insertar {α : Type} (antes : α → α → Bool) (x : α) : List α → List α
  | [] => [x]
  | y :: ys =>
    if antes x y then x :: y :: ys
    else if antes y x then y :: insertar antes x ys
    else x :: y :: ys

/-- Auxiliar: ordenación por inserción, reducible por `decide`. -/
def ordenar {α : Type} (antes : α → α → Bool) : List α → List α
  | [] => []
  | x :: xs => insertar antes x (ordenar antes xs)

/-- Arts. 59 y 60: persona candidata a la Regencia o a la tutela. -/
structure Candidato where
  nombre : String
  edad : Nat
  espanol : Bool := true
  espanolDeNacimiento : Bool := true
  viudo : Bool := false
  ejerceCargoPolitico : Bool := false
  deriving Repr, DecidableEq

/-- Art. 59.1-3: a quién corresponde la Regencia. -/
inductive Regencia where
  | padreOMadre (c : Candidato)
  | pariente (c : Candidato)
  | principeHeredero (c : Candidato)
  | nombradaPorCortes
  | noProcede
  deriving Repr, DecidableEq

/-- Art. 59.1-2: regente determinado por la propia Constitución, si lo hay. -/
def Regencia.titular : Regencia → Option Candidato
  | .padreOMadre c | .pariente c | .principeHeredero c => some c
  | .nombradaPorCortes | .noProcede => none

/-- Art. 60.1: origen del tutor del Rey menor. -/
inductive Tutela where
  | testamentario (c : Candidato)
  | padreOMadre (c : Candidato)
  | nombradoPorCortes
  deriving Repr, DecidableEq

/-- Art. 60.1: parentesco con el Rey. -/
inductive Parentesco where
  | padre | madre | ascendienteDirecto | otro
  deriving Repr, DecidableEq

/-- Art. 61: contenido del juramento. -/
inductive Compromiso where
  | desempenarFielmente
  | guardarYHacerGuardarConstitucionYLeyes
  | respetarDerechosCiudadanosYComunidades
  | fidelidadAlRey
  deriving Repr, DecidableEq

/-- Art. 61: quién jura. -/
inductive Jurante where
  | rey | principeHeredero | regente
  deriving Repr, DecidableEq

/-- Arts. 62 y 63: funciones del Rey. -/
inductive FuncionRey where
  | sancionarYPromulgarLeyes
  | convocarYDisolverCortes
  | convocarReferendum
  | proponerYNombrarPresidente
  | nombrarYSepararMinistros
  | expedirDecretosYConferirEmpleos
  | serInformadoYPresidirConsejo
  | mandoSupremoFuerzasArmadas
  | derechoDeGracia
  | patronazgoRealesAcademias
  | acreditarEmbajadores
  | consentimientoTratados
  | declararGuerraYHacerPaz
  deriving Repr, DecidableEq

/-- Arts. 64 y 65: clases de actos del Rey relevantes para el refrendo. -/
inductive ActoRey where
  | propuestaPresidente
  | nombramientoPresidente
  | disolucionArt99
  | nombramientoCasa
  | distribucionPresupuestoCasa
  | otro
  deriving Repr, DecidableEq

/-- Art. 64.1: quién puede refrendar. El Rey no figura: de sus actos responden
quienes los refrendan (art. 64.2). -/
inductive Refrendante where
  | presidenteGobierno
  | ministroCompetente
  | presidenteCongreso
  deriving Repr, DecidableEq

/-- Art. 57.3: resultado del orden sucesorio. -/
inductive Sucesion where
  | heredero (nombre : String)
  | proveenCortes
  deriving Repr, DecidableEq

end Corona

open Corona

/-- Reglas del Título II. -/
structure ReglasCorona where
  /-- Art. 12. -/
  edadMayoria : Nat
  /-- Art. 56.1. -/
  reyEsJefeDelEstado : Bool
  /-- Art. 56.2. -/
  tituloRey : String
  /-- Art. 56.3. -/
  reyInviolable : Bool
  /-- Art. 56.3. -/
  reySujetoAResponsabilidad : Bool
  /-- Art. 57.1: estirpe llamada a la Corona. -/
  causante : String
  /-- Art. 57.1: criterios dentro del mismo grado, por prioridad. -/
  preferencia : List CriterioPreferencia
  /-- Art. 57.2. -/
  tituloHeredero : String
  /-- Art. 57.4. -/
  exclusionExigeAmbasProhibiciones : Bool
  /-- Art. 57.4. -/
  exclusionAlcanzaDescendientes : Bool
  /-- Art. 57.5. -/
  leyDudasSucesorias : TipoLey
  /-- Art. 58: funciones constitucionales del consorte fuera de la Regencia. -/
  consorteAsumeFunciones : Bool
  /-- Art. 59.4. -/
  regenciaExigeEspanol : Bool
  /-- Art. 59.3: tamaños posibles de la Regencia nombrada por las Cortes. -/
  tamanosRegenciaCortes : List Nat
  /-- Art. 59.5. -/
  regenciaEnNombreDelRey : Bool
  /-- Art. 60.1. -/
  tutorExigeEspanolDeNacimiento : Bool
  /-- Art. 60.1. -/
  parentescosQueAcumulanRegenciaYTutela : List Parentesco
  /-- Art. 60.2. -/
  tutelaIncompatibleConCargoPolitico : Bool
  /-- Art. 61.1. -/
  juramentoRey : List Compromiso
  /-- Art. 61.2: lo que añaden Príncipe heredero y Regentes. -/
  juramentoAnadido : List Compromiso
  /-- Arts. 62 y 63. -/
  funciones : List FuncionRey
  /-- Art. 63.3. -/
  funcionesConAutorizacionDeCortes : List FuncionRey
  /-- Art. 62.i. -/
  indultosGeneralesPermitidos : Bool
  /-- Art. 64.1: firmas exigidas como regla general. -/
  refrendoGeneral : List Refrendante
  /-- Art. 64.1: actos refrendados por el Presidente del Congreso. -/
  actosDelPresidenteDelCongreso : List ActoRey
  /-- Arts. 56.3 y 65.2. -/
  actosSinRefrendo : List ActoRey
  /-- Art. 65.1. -/
  distribucionLibreDelPresupuestoCasa : Bool
  deriving Repr

/-- Texto en vigor de los arts. 56-65, con la edad del art. 12.

INTERPRETACIÓN (art. 12): la mayoría de edad a los dieciocho años vale también
para el Rey, el Príncipe heredero, el Regente y el tutor. Se rechaza que el
Título II admita una mayoría de edad propia.

INTERPRETACIÓN (art. 57.4): la exclusión exige la prohibición del Rey y también
la de las Cortes Generales. Se rechaza que baste una de las dos.

INTERPRETACIÓN (art. 64.1): "el Presidente del Gobierno y, en su caso, por los
Ministros competentes" exige siempre la firma del Presidente; la ministerial se
añade cuando procede (como el "en su caso" del art. 62.d). Se rechaza que la
firma de un Ministro sustituya a la del Presidente.

INTERPRETACIÓN (arts. 56.3 y 65): solo quedan sin refrendo los actos del art.
65.2, los únicos que exceptúa el art. 56.3. Se rechaza extender la excepción a
la distribución del art. 65.1 por ser "libre". -/
def vigenteCorona : ReglasCorona where
  edadMayoria := 18
  reyEsJefeDelEstado := true
  tituloRey := "Rey de España"
  reyInviolable := true
  reySujetoAResponsabilidad := false
  causante := "Juan Carlos I de Borbón"
  preferencia := [.varonAntesQueMujer, .mayorAntesQueMenor]
  tituloHeredero := "Príncipe de Asturias"
  exclusionExigeAmbasProhibiciones := true
  exclusionAlcanzaDescendientes := true
  leyDudasSucesorias := .organica
  consorteAsumeFunciones := false
  regenciaExigeEspanol := true
  tamanosRegenciaCortes := [1, 3, 5]
  regenciaEnNombreDelRey := true
  tutorExigeEspanolDeNacimiento := true
  parentescosQueAcumulanRegenciaYTutela := [.padre, .madre, .ascendienteDirecto]
  tutelaIncompatibleConCargoPolitico := true
  juramentoRey := [.desempenarFielmente, .guardarYHacerGuardarConstitucionYLeyes,
    .respetarDerechosCiudadanosYComunidades]
  juramentoAnadido := [.fidelidadAlRey]
  funciones := [.sancionarYPromulgarLeyes, .convocarYDisolverCortes,
    .convocarReferendum, .proponerYNombrarPresidente, .nombrarYSepararMinistros,
    .expedirDecretosYConferirEmpleos, .serInformadoYPresidirConsejo,
    .mandoSupremoFuerzasArmadas, .derechoDeGracia, .patronazgoRealesAcademias,
    .acreditarEmbajadores, .consentimientoTratados, .declararGuerraYHacerPaz]
  funcionesConAutorizacionDeCortes := [.declararGuerraYHacerPaz]
  indultosGeneralesPermitidos := false
  refrendoGeneral := [.presidenteGobierno]
  actosDelPresidenteDelCongreso :=
    [.propuestaPresidente, .nombramientoPresidente, .disolucionArt99]
  actosSinRefrendo := [.nombramientoCasa]
  distribucionLibreDelPresupuestoCasa := true

namespace ReglasCorona

/-- Arts. 12 y 59-61. -/
def mayorDeEdad (r : ReglasCorona) (edad : Nat) : Bool := decide (r.edadMayoria ≤ edad)

/-- Art. 57.4: exclusión por matrimonio prohibido. -/
def excluido (r : ReglasCorona) (p : Pretendiente) : Bool :=
  if r.exclusionExigeAmbasProhibiciones then
    p.contraProhibicionDelRey && p.contraProhibicionDeLasCortes
  else p.contraProhibicionDelRey || p.contraProhibicionDeLasCortes

mutual

/-- Art. 57.1 y 57.4: orden de llamamiento de una estirpe. Cada persona precede
a su descendencia (grado próximo antes que remoto) y la línea entera de un
hermano precede a la del siguiente (primogenitura y representación).

INTERPRETACIÓN: se llama solo a los descendientes del causante, que es la raíz
del árbol. Se rechaza llamar a líneas colaterales de la dinastía; agotada la
estirpe, proveen las Cortes (art. 57.3). -/
def linea (r : ReglasCorona) : Estirpe → List String
  | .mk p hijos =>
    if r.excluido p && r.exclusionAlcanzaDescendientes then []
    else
      (if p.llamable && !r.excluido p then [p.nombre] else []) ++
        (ordenar (fun a b => precede r.preferencia a.1 b.1) (r.lineas hijos)).flatMap (·.2)

/-- Auxiliar de `linea`: la línea de cada hermano, aún sin ordenar. -/
def lineas (r : ReglasCorona) : List Estirpe → List (Pretendiente × List String)
  | [] => []
  | h :: t => (h.persona, r.linea h) :: r.lineas t

end

/-- Art. 57.1 y 57.3: el primer llamado entre los descendientes del causante
o, extinguidas esas líneas, las Cortes. Otra raíz no pertenece a la sucesión. -/
def sucesion (r : ReglasCorona) (e : Estirpe) : Sucesion :=
  if e.persona.nombre != r.causante then .proveenCortes else
    match r.linea e with
    | [] => .proveenCortes
    | nombre :: _ => .heredero nombre

/-- Art. 59.4: requisitos para ejercer la Regencia.

INTERPRETACIÓN: alcanzan a todo regente, también al padre, la madre y el
Príncipe heredero. Se rechaza limitarlos a la Regencia nombrada por las Cortes. -/
def aptoRegencia (r : ReglasCorona) (c : Candidato) : Bool :=
  (!r.regenciaExigeEspanol || c.espanol) && r.mayorDeEdad c.edad

/-- Auxiliar: ordena los parientes por la sucesión constitucional y excluye a
quienes no pertenecen a esa línea (arts. 57.1 y 59.1). -/
def parientesEnOrden (orden : List String) (parientes : List Candidato) : List Candidato :=
  orden.filterMap fun nombre => parientes.find? (fun c => c.nombre == nombre)

/-- Art. 59.1 y 59.3: Regencia por minoría de edad. `ordenSucesorio` procede
de `linea`, no de un orden libre aportado por quien llama.

INTERPRETACIÓN: entre padre y madre el texto no fija preferencia; se toma el
primero apto de `padres`, en el orden que dé el caso. Se rechaza trasladar aquí
la preferencia del varón del art. 57.1. -/
def regenciaPorMinoria (r : ReglasCorona) (padres parientes : List Candidato)
    (ordenSucesorio : List String) : Regencia :=
  match padres.find? r.aptoRegencia with
  | some c => .padreOMadre c
  | none =>
    match (parientesEnOrden ordenSucesorio parientes).find? r.aptoRegencia with
    | some c => .pariente c
    | none => .nombradaPorCortes

/-- Art. 59.2: Regencia por inhabilitación reconocida por las Cortes. -/
def regenciaPorInhabilitacion (r : ReglasCorona) (reconocidaPorCortes : Bool)
    (heredero : Option Candidato) (padres parientes : List Candidato)
    (ordenSucesorio : List String) : Regencia :=
  if !reconocidaPorCortes then .noProcede
  else
    match heredero.filter r.aptoRegencia with
    | some c => .principeHeredero c
    | none => r.regenciaPorMinoria padres parientes ordenSucesorio

/-- Art. 59.3-4: composición de la Regencia nombrada por las Cortes. -/
def regenciaDeCortesValida (r : ReglasCorona) (miembros : List Candidato) : Bool :=
  r.tamanosRegenciaCortes.contains miembros.length && miembros.all r.aptoRegencia

/-- Art. 60.1: tutor del Rey menor. `testamento` es la persona nombrada por el
Rey difunto.

INTERPRETACIÓN: si la persona nombrada no es mayor de edad y española de
nacimiento, se sigue como si no hubiera nombramiento. Se rechaza pasar
directamente a las Cortes.

INTERPRETACIÓN: al padre o la madre solo se les exige permanecer viudos. Se
rechaza extenderles los requisitos del tutor testamentario. -/
def tutor (r : ReglasCorona) (testamento : Option Candidato)
    (padres : List Candidato) : Tutela :=
  match testamento.filter (fun c =>
      r.mayorDeEdad c.edad && (!r.tutorExigeEspanolDeNacimiento || c.espanolDeNacimiento)) with
  | some c => .testamentario c
  | none =>
    match padres.find? (·.viudo) with
    | some c => .padreOMadre c
    | none => .nombradoPorCortes

/-- Art. 60.1: si una persona puede ser a la vez Regente y tutor.

INTERPRETACIÓN: el límite vale para cualquier tutor. Se rechaza aplicarlo solo
a los nombramientos de las Cortes, aunque la frase los siga. -/
def puedeAcumularRegenciaYTutela (r : ReglasCorona) (p : Parentesco) : Bool :=
  r.parentescosQueAcumulanRegenciaYTutela.contains p

/-- Art. 60.2: compatibilidad para ejercer la tutela. -/
def puedeEjercerTutela (r : ReglasCorona) (c : Candidato) : Bool :=
  !(r.tutelaIncompatibleConCargoPolitico && c.ejerceCargoPolitico)

/-- Art. 61.1-2: juramento que presta cada uno. -/
def juramento (r : ReglasCorona) : Jurante → List Compromiso
  | .rey => r.juramentoRey
  | .principeHeredero | .regente => r.juramentoRey ++ r.juramentoAnadido

/-- Arts. 62 y 63.3: si el Rey puede ejercer una función. -/
def funcionEjercible (r : ReglasCorona) (f : FuncionRey) (autorizadaPorCortes : Bool) : Bool :=
  r.funciones.contains f &&
    (!r.funcionesConAutorizacionDeCortes.contains f || autorizadaPorCortes)

/-- Arts. 56.3, 64.1 y 65.2: firmas que exige un acto. Si el caso exige
refrendo ministerial, se añade el Ministro competente al Presidente. -/
def refrendoExigido (r : ReglasCorona) (a : ActoRey) (requiereMinistro : Bool) :
    List Refrendante :=
  if r.actosSinRefrendo.contains a then []
  else if r.actosDelPresidenteDelCongreso.contains a then [.presidenteCongreso]
  else if requiereMinistro && !r.refrendoGeneral.contains .ministroCompetente then
    r.refrendoGeneral ++ [.ministroCompetente]
  else r.refrendoGeneral

/-- Art. 56.3: validez de un acto del Rey según quién lo firma. -/
def actoValido (r : ReglasCorona) (a : ActoRey) (requiereMinistro : Bool)
    (firmas : List Refrendante) : Bool :=
  r.actosSinRefrendo.contains a ||
    let exigido := r.refrendoExigido a requiereMinistro
    (!exigido.isEmpty && exigido.all firmas.contains)

/-- Art. 64.2: quién responde de un acto del Rey.

INTERPRETACIÓN: responden todos los firmantes, incluidos los ministros que se
añaden. Se rechaza que responda solo la firma exigida. En los actos sin refrendo
no responde nadie, porque el Rey no está sujeto a responsabilidad. -/
def responsables (r : ReglasCorona) (a : ActoRey) (firmas : List Refrendante) :
    List Refrendante :=
  if r.actosSinRefrendo.contains a then [] else firmas

end ReglasCorona

/-- Art. 12. -/
theorem mayoria_dieciocho (edad : Nat) :
    vigenteCorona.mayorDeEdad edad = true ↔ 18 ≤ edad := by
  exact decide_eq_true_iff

/-- Art. 56.3: en cualquier redacción, un acto no exceptuado carece de validez
sin refrendo. -/
theorem sin_refrendo_invalido (r : ReglasCorona) (a : ActoRey) (requiereMinistro : Bool)
    (h : r.actosSinRefrendo.contains a = false) : r.actoValido a requiereMinistro [] = false := by
  unfold ReglasCorona.actoValido
  rw [h]
  cases r.refrendoExigido a requiereMinistro <;> simp

/-- Arts. 56.3 y 65.2: la única excepción en vigor son los nombramientos de la
Casa. -/
theorem solo_casa_sin_refrendo (a : ActoRey) (requiereMinistro : Bool) :
    vigenteCorona.actoValido a requiereMinistro [] = true ↔ a = .nombramientoCasa := by
  cases a <;> cases requiereMinistro <;> decide

/-- Art. 64.1: cuando el caso exige refrendo ministerial, el Presidente del
Gobierno solo no basta y ambas firmas sí bastan. -/
example : vigenteCorona.actoValido .otro true [.presidenteGobierno] = false ∧
    vigenteCorona.actoValido .otro true [.presidenteGobierno, .ministroCompetente] = true := by
  decide

/-- Art. 64.1: el Presidente del Gobierno no basta para los actos que refrenda
el Presidente del Congreso. -/
theorem investidura_la_refrenda_el_congreso :
    ∀ a ∈ [ActoRey.propuestaPresidente, .nombramientoPresidente, .disolucionArt99],
      vigenteCorona.actoValido a false [.presidenteGobierno] = false ∧
      vigenteCorona.actoValido a false [.presidenteCongreso] = true := by decide

/-- Art. 56.3. -/
theorem rey_inviolable :
    vigenteCorona.reyInviolable = true ∧
    vigenteCorona.reySujetoAResponsabilidad = false := ⟨rfl, rfl⟩

/-- Art. 57.3: proveen las Cortes exactamente cuando no queda nadie llamado. -/
theorem proveenCortes_iff (r : ReglasCorona) (e : Estirpe) :
    r.sucesion e = .proveenCortes ↔ e.persona.nombre != r.causante || r.linea e = [] := by
  unfold ReglasCorona.sucesion
  split
  · simp_all
  · rename_i h
    simp_all
    cases r.linea e <;> simp

/-- Art. 57.4: la exclusión arrastra a toda la descendencia. -/
theorem excluido_sin_linea (r : ReglasCorona) (p : Pretendiente) (hijos : List Estirpe)
    (hp : r.excluido p = true) (hd : r.exclusionAlcanzaDescendientes = true) :
    r.linea (.mk p hijos) = [] := by
  simp [ReglasCorona.linea, hp, hd]

/-- Arts. 59.1 y 59.4: en cualquier redacción, quien asume la Regencia por
minoría cumple los requisitos. -/
theorem regente_por_minoria_apto (r : ReglasCorona) (padres parientes : List Candidato)
    (ordenSucesorio : List String) (c : Candidato)
    (h : (r.regenciaPorMinoria padres parientes ordenSucesorio).titular = some c) :
    r.aptoRegencia c = true := by
  unfold ReglasCorona.regenciaPorMinoria at h
  split at h
  · rename_i hf
    cases h
    exact List.find?_some hf
  · split at h
    · rename_i hf
      cases h
      exact List.find?_some hf
    · cases h

/-- Art. 59.2: habiendo Príncipe heredero apto, la Regencia es suya. -/
theorem regencia_del_heredero (r : ReglasCorona) (c : Candidato)
    (padres parientes : List Candidato) (ordenSucesorio : List String)
    (h : r.aptoRegencia c = true) :
    r.regenciaPorInhabilitacion true (some c) padres parientes ordenSucesorio = .principeHeredero c := by
  simp [ReglasCorona.regenciaPorInhabilitacion, Option.filter, h]

/-- Art. 59.3: toda Regencia nombrada por las Cortes tiene un número impar de
miembros. -/
theorem regencia_de_cortes_impar (miembros : List Candidato)
    (h : vigenteCorona.regenciaDeCortesValida miembros = true) :
    miembros.length % 2 = 1 := by
  have h' : miembros.length = 1 ∨ miembros.length = 3 ∨ miembros.length = 5 := by
    simp [ReglasCorona.regenciaDeCortesValida, vigenteCorona] at h
    exact h.1
  omega

/-- Art. 60.1: el Regente solo puede ser además tutor si es padre, madre o
ascendiente directo. -/
theorem acumulacion_solo_ascendientes (p : Parentesco) :
    vigenteCorona.puedeAcumularRegenciaYTutela p = true ↔ p ≠ .otro := by
  cases p <;> decide

/-- Art. 63.3: declarar la guerra o hacer la paz exige autorización. -/
theorem guerra_exige_autorizacion :
    vigenteCorona.funcionEjercible .declararGuerraYHacerPaz false = false ∧
    vigenteCorona.funcionEjercible .declararGuerraYHacerPaz true = true := by decide

namespace Corona

/-- Auxiliar de los ejemplos del art. 57: dos hijas mayores y un hijo menor con
dos hijas. -/
def estirpeEjemplo (hijo : Pretendiente) : Estirpe :=
  .mk { nombre := "R", sexo := .varon, nacimiento := 19380000, llamable := false }
    [.mk { nombre := "A", sexo := .mujer, nacimiento := 19630000 } [],
     .mk { nombre := "B", sexo := .mujer, nacimiento := 19650000 } [],
     .mk hijo
      [.mk { nombre := "D", sexo := .mujer, nacimiento := 20070000 } [],
       .mk { nombre := "C", sexo := .mujer, nacimiento := 20050000 } []]]

/-- Auxiliar de los ejemplos del art. 57. -/
def hijoEjemplo : Pretendiente := { nombre := "H", sexo := .varon, nacimiento := 19680000 }

end Corona

/-- Art. 57.1: varón antes que mujer, mayor antes que menor y la línea entera
antes de la siguiente. -/
example : vigenteCorona.linea (estirpeEjemplo hijoEjemplo) = ["H", "C", "D", "A", "B"] := by
  decide

/-- Art. 57.1: por representación, las hijas de quien no puede suceder siguen
por delante de sus tías. -/
example : vigenteCorona.linea (estirpeEjemplo { hijoEjemplo with llamable := false })
    = ["C", "D", "A", "B"] := by decide

/-- Art. 57.4: con las dos prohibiciones cae toda la línea; con una sola, no. -/
example :
    vigenteCorona.linea (estirpeEjemplo { hijoEjemplo with
      contraProhibicionDelRey := true, contraProhibicionDeLasCortes := true })
      = ["A", "B"] ∧
    vigenteCorona.linea (estirpeEjemplo { hijoEjemplo with contraProhibicionDelRey := true })
      = ["H", "C", "D", "A", "B"] := by decide

/-- Art. 57.1 como dato: una enmienda que suprima la preferencia del varón
cambia el orden. -/
example : ({ vigenteCorona with preferencia := [.mayorAntesQueMenor] } : ReglasCorona).linea
    (estirpeEjemplo hijoEjemplo) = ["A", "B", "H", "C", "D"] := by decide

/-! # Título VI. Del Poder Judicial (arts. 117-127) -/

namespace Judicatura

/-- Art. 117.1. -/
inductive Garantia where
  | independencia | inamovilidad | responsabilidad | sometimientoSoloALaLey
  deriving Repr, DecidableEq

/-- Art. 117.2: medidas que afectan a la inamovilidad. -/
inductive Medida where
  | separacion | suspension | traslado | jubilacion
  deriving Repr, DecidableEq

/-- Arts. 122-124: órganos que intervienen en los nombramientos. -/
inductive Organo where
  | rey | gobierno | consejoGeneralPoderJudicial
  deriving Repr, DecidableEq

/-- Arts. 123.2 y 124.4: quién nombra, quién propone y a quién se oye. -/
structure Nombramiento where
  nombra : Organo
  propone : Organo
  oido : Option Organo
  deriving Repr, DecidableEq

/-- Art. 124.2: principios del Ministerio Fiscal. -/
inductive PrincipioFiscal where
  | unidadDeActuacion | dependenciaJerarquica | legalidad | imparcialidad
  deriving Repr, DecidableEq

end Judicatura

open Judicatura

/-- Reglas del Título VI. -/
structure ReglasJudicatura where
  /-- Art. 117.1: la justicia emana del pueblo. -/
  justiciaEmanaDelPueblo : Bool
  /-- Art. 117.1. -/
  justiciaEnNombreDelRey : Bool
  /-- Art. 117.1. -/
  garantiasJueces : List Garantia
  /-- Art. 117.2. -/
  medidasSoloPorCausaLegal : List Medida
  /-- Art. 117.3. -/
  potestadExclusivaDeJuzgadosYTribunales : Bool
  /-- Art. 117.4. -/
  funcionesAdicionalesPorLeyEnGarantiaDeDerechos : Bool
  /-- Art. 117.5. -/
  unidadJurisdiccional : Bool
  /-- Art. 117.5. -/
  jurisdiccionMilitarEnAmbitoCastrense : Bool
  /-- Art. 117.5. -/
  jurisdiccionMilitarEnEstadoDeSitio : Bool
  /-- Art. 117.6. -/
  tribunalesDeExcepcion : Bool
  /-- Art. 118. -/
  obligatorioCumplirResolucionesFirmes : Bool
  /-- Art. 119. -/
  gratuidadPorInsuficienciaDeRecursos : Bool
  /-- Art. 120.1. -/
  actuacionesPublicas : Bool
  /-- Art. 120.2. -/
  procedimientoPredominantementeOral : Bool
  /-- Art. 120.3. -/
  sentenciasMotivadasEnAudienciaPublica : Bool
  /-- Art. 121. -/
  indemnizacionPorErrorOFuncionamientoAnormal : Bool
  /-- Art. 122.1. -/
  cuerpoUnicoDeCarrera : Bool
  /-- Art. 122.3: preside el Consejo el Presidente del Tribunal Supremo. -/
  presidenteTSPresideCGPJ : Bool
  /-- Art. 122.3: vocales, sin contar al Presidente. -/
  vocales : Nat
  /-- Art. 122.3. -/
  mandatoVocalesAnos : Nat
  /-- Art. 122.3. -/
  vocalesEntreJueces : Nat
  /-- Art. 122.3. -/
  vocalesDelCongreso : Nat
  /-- Art. 122.3. -/
  vocalesDelSenado : Nat
  /-- Art. 122.3: fracción de miembros exigida en cada Cámara. -/
  numeradorEleccionVocales : Nat
  /-- Art. 122.3. -/
  denominadorEleccionVocales : Nat
  /-- Art. 122.3: años de ejercicio que hay que superar. -/
  anosEjercicioJuristas : Nat
  /-- Art. 123.1. -/
  supremoEnTodaEspana : Bool
  /-- Art. 123.1. -/
  supremoSuperiorSalvoGarantiasConstitucionales : Bool
  /-- Art. 123.2. -/
  nombramientoPresidenteTS : Nombramiento
  /-- Art. 123.2: duración del mandato fijada por la Constitución, si la hay. -/
  mandatoPresidenteTSAnos : Option Nat
  /-- Art. 124.2. -/
  principiosFiscalia : List PrincipioFiscal
  /-- Art. 124.4. -/
  nombramientoFiscalGeneral : Nombramiento
  /-- Art. 125. -/
  accionPopular : Bool
  /-- Art. 125. -/
  jurado : Bool
  /-- Art. 125. -/
  tribunalesConsuetudinarios : Bool
  /-- Art. 126. -/
  policiaJudicialDependeDeJuecesYFiscales : Bool
  /-- Art. 127.1. -/
  prohibidoOtroCargoEnActivo : Bool
  /-- Art. 127.1. -/
  prohibidaAfiliacionEnActivo : Bool
  /-- Art. 127.2. -/
  incompatibilidadesAseguranIndependencia : Bool
  deriving Repr

/-- Texto en vigor de los arts. 117-127.

INTERPRETACIÓN (art. 123.2): la Constitución no fija la duración del mandato del
Presidente del Tribunal Supremo y la remite a la ley. Se rechaza tomar como
constitucional un plazo legal, o el de cinco años de los vocales (art. 122.3). -/
def vigenteJudicatura : ReglasJudicatura where
  justiciaEmanaDelPueblo := true
  justiciaEnNombreDelRey := true
  garantiasJueces :=
    [.independencia, .inamovilidad, .responsabilidad, .sometimientoSoloALaLey]
  medidasSoloPorCausaLegal := [.separacion, .suspension, .traslado, .jubilacion]
  potestadExclusivaDeJuzgadosYTribunales := true
  funcionesAdicionalesPorLeyEnGarantiaDeDerechos := true
  unidadJurisdiccional := true
  jurisdiccionMilitarEnAmbitoCastrense := true
  jurisdiccionMilitarEnEstadoDeSitio := true
  tribunalesDeExcepcion := false
  obligatorioCumplirResolucionesFirmes := true
  gratuidadPorInsuficienciaDeRecursos := true
  actuacionesPublicas := true
  procedimientoPredominantementeOral := true
  sentenciasMotivadasEnAudienciaPublica := true
  indemnizacionPorErrorOFuncionamientoAnormal := true
  cuerpoUnicoDeCarrera := true
  presidenteTSPresideCGPJ := true
  vocales := 20
  mandatoVocalesAnos := 5
  vocalesEntreJueces := 12
  vocalesDelCongreso := 4
  vocalesDelSenado := 4
  numeradorEleccionVocales := 3
  denominadorEleccionVocales := 5
  anosEjercicioJuristas := 15
  supremoEnTodaEspana := true
  supremoSuperiorSalvoGarantiasConstitucionales := true
  nombramientoPresidenteTS := ⟨.rey, .consejoGeneralPoderJudicial, none⟩
  mandatoPresidenteTSAnos := none
  principiosFiscalia :=
    [.unidadDeActuacion, .dependenciaJerarquica, .legalidad, .imparcialidad]
  nombramientoFiscalGeneral := ⟨.rey, .gobierno, some .consejoGeneralPoderJudicial⟩
  accionPopular := true
  jurado := true
  tribunalesConsuetudinarios := true
  policiaJudicialDependeDeJuecesYFiscales := true
  prohibidoOtroCargoEnActivo := true
  prohibidaAfiliacionEnActivo := true
  incompatibilidadesAseguranIndependencia := true

namespace ReglasJudicatura

/-- Art. 117.2: licitud de separar, suspender, trasladar o jubilar a un Juez o
Magistrado. -/
def medidaLicita (r : ReglasJudicatura) (m : Medida)
    (causaLegal garantiasLegales : Bool) : Bool :=
  !r.medidasSoloPorCausaLegal.contains m || (causaLegal && garantiasLegales)

/-- Art. 117.5: casos en que cabe la jurisdicción militar.

INTERPRETACIÓN: el ámbito estrictamente castrense y el estado de sitio son dos
supuestos independientes. Se rechaza que en estado de sitio deba tratarse además
de materia castrense. -/
def jurisdiccionMilitarPosible (r : ReglasJudicatura) (ambitoCastrense : Bool)
    (estado : Option EstadoExcepcional) : Bool :=
  (r.jurisdiccionMilitarEnAmbitoCastrense && ambitoCastrense) ||
    (r.jurisdiccionMilitarEnEstadoDeSitio && estado == some .sitio)

/-- Art. 119: gratuidad de la justicia. -/
def justiciaGratuita (r : ReglasJudicatura)
    (loDisponeLaLey insuficienciaAcreditada : Bool) : Bool :=
  loDisponeLaLey || (r.gratuidadPorInsuficienciaDeRecursos && insuficienciaAcreditada)

/-- Art. 122.3: las tres procedencias suman el número de vocales. Invariante
para enmiendas. -/
abbrev composicionCoherente (r : ReglasJudicatura) : Prop :=
  r.vocalesEntreJueces + r.vocalesDelCongreso + r.vocalesDelSenado = r.vocales

/-- Art. 122.3: elección de un vocal por el Congreso o el Senado.

INTERPRETACIÓN: la mayoría de tres quintos rige para los ocho vocales que
proponen las Cámaras; cómo se eligen los doce judiciales queda a la ley
orgánica. Se rechaza exigir también para ellos la elección parlamentaria. -/
abbrev eleccionVocalValida (r : ReglasJudicatura) (miembrosCamara : Nat)
    (v : Votacion) : Prop :=
  v.valida ∧ v.miembros = miembrosCamara ∧
    v.alMenosFraccion r.numeradorEleccionVocales r.denominadorEleccionVocales

/-- Art. 122.3: requisito de antigüedad de un vocal jurista ("más de").

INTERPRETACIÓN: "todos ellos" se refiere a los juristas propuestos por las
Cámaras. Se rechaza extender esta antigüedad a los doce Jueces y Magistrados,
cuya selección regula la ley orgánica. -/
def antiguedadSuficiente (r : ReglasJudicatura) (anos : Nat) : Bool :=
  decide (r.anosEjercicioJuristas < anos)

/-- Arts. 123.2 y 124.4: si un nombramiento siguió el cauce previsto.
`oidos` son los órganos consultados.

INTERPRETACIÓN: "oído" exige la consulta, no un parecer favorable. Se rechaza
que el informe del Consejo vincule. -/
def nombramientoValido (regla : Nombramiento) (nombrador proponente : Organo)
    (oidos : List Organo) : Bool :=
  nombrador == regla.nombra && proponente == regla.propone && regla.oido.all oidos.contains

/-- Art. 125: intervención del Jurado.

INTERPRETACIÓN: solo en procesos penales que la ley determine. Se rechaza que la
ley pueda llevar el Jurado a otros órdenes. -/
def juradoPosible (r : ReglasJudicatura) (penal determinadoPorLey : Bool) : Bool :=
  r.jurado && penal && determinadoPorLey

/-- Art. 127.1: compatibilidad de Jueces, Magistrados y Fiscales. -/
def situacionCompatible (r : ReglasJudicatura)
    (enActivo otroCargoPublico partidoOSindicato : Bool) : Bool :=
  !enActivo ||
    (!(r.prohibidoOtroCargoEnActivo && otroCargoPublico) &&
      !(r.prohibidaAfiliacionEnActivo && partidoOSindicato))

end ReglasJudicatura

/-- Art. 117.1-2: independencia, inamovilidad y ninguna medida sin causa y
garantías legales. -/
theorem inamovilidad_vigente (m : Medida) (causa garantias : Bool) :
    vigenteJudicatura.medidaLicita m causa garantias = (causa && garantias) := by
  cases m <;> cases causa <;> cases garantias <;> decide

/-- Arts. 117.1 y 117.6. -/
theorem independencia_vigente :
    .independencia ∈ vigenteJudicatura.garantiasJueces ∧
    .inamovilidad ∈ vigenteJudicatura.garantiasJueces ∧
    vigenteJudicatura.tribunalesDeExcepcion = false := by decide

/-- Art. 122.3: 12 + 4 + 4 = 20. -/
theorem cgpj_coherente : vigenteJudicatura.composicionCoherente := by decide

/-- Art. 122.3: la elección por las Cámaras es la de tres quintos. -/
theorem eleccionVocal_tresQuintos (v : Votacion) :
    vigenteJudicatura.eleccionVocalValida 350 v ↔
      (v.valida ∧ v.miembros = 350 ∧ v.tresQuintos) := Iff.rfl

/-- Art. 122.3: quince años exactos no bastan. -/
theorem antiguedad_mas_de_quince :
    vigenteJudicatura.antiguedadSuficiente 15 = false ∧
    vigenteJudicatura.antiguedadSuficiente 16 = true := by decide

/-- Art. 123.2: nombra el Rey a propuesta del Consejo, sin plazo
constitucional. -/
theorem presidenteTS_vigente :
    vigenteJudicatura.nombramientoPresidenteTS
      = ⟨.rey, .consejoGeneralPoderJudicial, none⟩ ∧
    vigenteJudicatura.mandatoPresidenteTSAnos = none := ⟨rfl, rfl⟩

/-- Art. 124.4: sin oír al Consejo, el nombramiento del Fiscal General no sigue
el cauce. -/
theorem fiscalGeneral_oido_CGPJ :
    ReglasJudicatura.nombramientoValido vigenteJudicatura.nombramientoFiscalGeneral
      .rey .gobierno [] = false ∧
    ReglasJudicatura.nombramientoValido vigenteJudicatura.nombramientoFiscalGeneral
      .rey .gobierno [.consejoGeneralPoderJudicial] = true := by decide

/-- Art. 127.1: en activo, ni otro cargo público ni partido o sindicato. -/
theorem incompatibilidad_en_activo (cargo afiliado : Bool) :
    vigenteJudicatura.situacionCompatible true cargo afiliado = (!cargo && !afiliado) := by
  cases cargo <;> cases afiliado <;> decide

end CE78
