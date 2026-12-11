import CE78.Cobertura

/-!
# Título preliminar (arts. 1–9)

Forma política, lenguas oficiales, bandera, capital, régimen de partidos,
sindicatos y asociaciones empresariales, Fuerzas Armadas y los principios del
art. 9.

Lo evaluable se modela como datos de `Reglas` y funciones sobre ellos: qué
lenguas son oficiales en un territorio, si una bandera concreta guarda las
proporciones del art. 4.1, si una exhibición de banderas respeta el art. 4.2,
si una organización cumple los arts. 6 y 7 y si una restricción de su
actividad tiene fundamento, qué norma puede regular las bases
de la organización militar y si una disposición puede aplicarse a la vista de
la publicidad y la irretroactividad del art. 9.3. Los valores y principios de
textura abierta (arts. 1.1, 2, 3.3, 9.2) quedan como declarativos, con lo que
el texto fija registrado como dato.
-/

namespace CE78.Preliminar

/-! ## Tipos -/

/-- Art. 1.1: las tres notas del Estado ("social y democrático de Derecho"). -/
inductive ClausulaEstado where
  | social | democratico | deDerecho
  deriving DecidableEq, Repr

/-- Art. 1.1: los valores superiores del ordenamiento jurídico. -/
inductive Valor where
  | libertad | justicia | igualdad | pluralismoPolitico
  deriving DecidableEq, Repr

/-- Arts. 1.2 y 2: sujetos colectivos que nombra el Título preliminar. -/
inductive SujetoColectivo where
  | puebloEspanol
  | nacionEspanola
  | nacionalidades
  | regiones
  deriving DecidableEq, Repr

/-- Art. 1.3: quién ocupa la Jefatura del Estado en la forma política. -/
inductive Jefatura where
  | monarquia | republica
  deriving DecidableEq, Repr

/-- Art. 1.3: relación entre Gobierno y Parlamento en la forma política. -/
inductive Regimen where
  | parlamentario | presidencial
  deriving DecidableEq, Repr

/-- Art. 1.3: la forma política del Estado.

INTERPRETACIÓN: "Monarquía parlamentaria" se descompone en una jefatura
(monarquía) y un régimen (parlamentario), para que una enmienda pueda cambiar
una nota sin la otra. Se rechaza tratarla como una etiqueta única e
indivisible. -/
structure FormaPolitica where
  jefatura : Jefatura
  regimen : Regimen
  deriving DecidableEq, Repr

/-- Art. 3: una lengua. El texto solo nombra el castellano; `otra` es
cualquier otra, identificada por su nombre. El nombre no dice si es una de
"las demás lenguas españolas": eso lo dice `LenguaDeclarada.espanola`. -/
inductive Lengua where
  | castellano
  | otra (nombre : String)
  deriving DecidableEq, Repr

/-- Art. 3.2: una lengua que un Estatuto declara oficial, con el hecho que el
texto exige de ella y que el nombre no contiene. -/
structure LenguaDeclarada where
  lengua : Lengua
  /-- Es una de "las demás lenguas españolas". Hecho de entrada: el texto no
  las enumera. -/
  espanola : Bool
  deriving DecidableEq, Repr

/-- Art. 4.1: colores de franja. El texto vigente solo usa rojo y amarillo; el
morado sirve para expresar banderas no conformes y enmiendas. -/
inductive Color where
  | rojo | amarillo | morado
  deriving DecidableEq, Repr

/-- Art. 4.1: disposición de las franjas. -/
inductive Orientacion where
  | horizontal | vertical
  deriving DecidableEq, Repr

/-- Art. 4.1: una franja, con su anchura en una unidad cualquiera. -/
structure Franja where
  color : Color
  anchura : Nat
  deriving DecidableEq, Repr

/-- Art. 4.1: una bandera de franjas, de arriba abajo (o de izquierda a
derecha si es vertical). -/
structure Bandera where
  orientacion : Orientacion
  franjas : List Franja
  deriving DecidableEq, Repr

/-- Art. 4.2: lugares en que la bandera autonómica se usa junto a la de
España. -/
inductive Lugar where
  /-- Edificio público de la Comunidad Autónoma. -/
  | edificioPublicoAutonomico
  /-- Acto oficial de la Comunidad Autónoma. -/
  | actoOficialAutonomico
  /-- Cualquier otro lugar, del que el art. 4.2 no dice nada. -/
  | otro
  deriving DecidableEq, Repr

/-- Art. 4.2: a quién obliga "Estas se utilizarán junto a la bandera de
España", es decir, en qué dirección corre el deber. -/
inductive DeberUsoConjunto where
  /-- La bandera autonómica, si se usa en esos lugares, va junto a la de
  España. No obliga a usarla. -/
  | autonomicaJuntoAEspana
  /-- En esos lugares han de ondear las dos: la autonómica reconocida y la de
  España. -/
  | ambasObligadas
  deriving DecidableEq, Repr

/-- Arts. 6 y 7: las tres clases de organización que regulan. -/
inductive Entidad where
  | partidoPolitico
  | sindicato
  | asociacionEmpresarial
  deriving DecidableEq, Repr

/-- Art. 6: funciones que el texto atribuye a los partidos políticos. -/
inductive FuncionPartido where
  /-- "expresan el pluralismo político". -/
  | expresarPluralismo
  /-- "concurren a la formación y manifestación de la voluntad popular". -/
  | formarVoluntadPopular
  /-- "son instrumento fundamental para la participación política". -/
  | instrumentoParticipacion
  deriving DecidableEq, Repr

/-- Art. 7: aquello a lo que contribuyen los sindicatos de trabajadores y las
asociaciones empresariales respecto de "los intereses económicos y sociales
que les son propios". -/
inductive FuncionArt7 where
  /-- "contribuyen a la defensa [...] de los intereses". -/
  | defensaInteresesPropios
  /-- "contribuyen a la [...] promoción de los intereses". -/
  | promocionInteresesPropios
  deriving DecidableEq, Repr

/-- Arts. 6 y 7: límites de la libertad de creación y de actividad ("dentro
del respeto a la Constitución y a la ley"). -/
inductive Limite where
  | constitucion | ley
  deriving DecidableEq, Repr

/-- Arts. 6 y 7: el régimen común de creación, actividad y organización. -/
structure RegimenAsociativo where
  /-- "Su creación [...] [es] libre". -/
  creacionLibre : Bool
  /-- "el ejercicio de su actividad [es] libre". -/
  actividadLibre : Bool
  /-- "dentro del respeto a la Constitución y a la ley". -/
  limites : List Limite
  /-- "Su estructura interna [...] deberá ser democrática". -/
  estructuraDemocratica : Bool
  /-- "Su [...] funcionamiento deberá ser democrático". -/
  funcionamientoDemocratico : Bool
  deriving DecidableEq, Repr

/-- Art. 8.1: los tres ejércitos que constituyen las Fuerzas Armadas. -/
inductive Ejercito where
  | tierra | armada | aire
  deriving DecidableEq, Repr

/-- Art. 8.1: lo que las Fuerzas Armadas tienen por misión garantizar o
defender. -/
inductive Mision where
  | soberania
  | independencia
  | integridadTerritorial
  | ordenamientoConstitucional
  deriving DecidableEq, Repr

/-- Art. 9.1: quiénes están sujetos a la Constitución y al resto del
ordenamiento. -/
inductive Sujeto where
  | ciudadanos | poderesPublicos
  deriving DecidableEq, Repr

/-- Art. 9.2: los tres mandatos a los poderes públicos. -/
inductive MandatoPromocion where
  /-- "promover las condiciones para que la libertad y la igualdad [...] sean
  reales y efectivas". -/
  | promoverCondiciones
  /-- "remover los obstáculos que impidan o dificulten su plenitud". -/
  | removerObstaculos
  /-- "facilitar la participación de todos los ciudadanos". -/
  | facilitarParticipacion
  deriving DecidableEq, Repr

/-- Art. 9.3: los principios que la Constitución garantiza. -/
inductive Principio where
  | legalidad
  | jerarquiaNormativa
  | publicidadNormas
  | irretroactividad
  | seguridadJuridica
  | responsabilidadPoderesPublicos
  | interdiccionArbitrariedad
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Título preliminar como datos. Una enmienda las cambia
sustituyendo campos. -/
structure Reglas where
  /-- Art. 1.1: notas con que se constituye el Estado. -/
  clausulasEstado : List ClausulaEstado
  /-- Art. 1.1: valores superiores del ordenamiento jurídico. -/
  valoresSuperiores : List Valor
  /-- Art. 1.2: en quién reside la soberanía nacional. -/
  titularSoberania : SujetoColectivo
  /-- Art. 1.2: los poderes del Estado emanan del titular de la soberanía. -/
  poderesEmananDelTitular : Bool
  /-- Art. 1.3: forma política del Estado. -/
  formaPolitica : FormaPolitica
  /-- Art. 2: la unidad de la Nación española es indisoluble y su patria
  indivisible. -/
  unidadIndisoluble : Bool
  /-- Art. 2: titulares del derecho a la autonomía. -/
  titularesAutonomia : List SujetoColectivo
  /-- Art. 2: se garantiza la solidaridad entre nacionalidades y regiones. -/
  solidaridad : Bool
  /-- Art. 3.1: lengua española oficial del Estado. -/
  lenguaEstado : Lengua
  /-- Art. 3.1: todos los españoles tienen el deber de conocerla. -/
  deberConocerLenguaEstado : Bool
  /-- Art. 3.1: todos los españoles tienen el derecho a usarla. -/
  derechoUsarLenguaEstado : Bool
  /-- Art. 3.2: las demás lenguas españolas son oficiales en su Comunidad
  Autónoma. -/
  cooficialidad : Bool
  /-- Art. 3.2: solo pueden ser cooficiales "las demás lenguas españolas". -/
  cooficialesSoloEspanolas : Bool
  /-- Art. 3.2: norma que determina la cooficialidad ("de acuerdo con sus
  Estatutos"). -/
  normaCooficialidad : Norma
  /-- Art. 3.3: las modalidades lingüísticas son patrimonio cultural objeto de
  especial respeto y protección. -/
  proteccionModalidades : Bool
  /-- Art. 4.1: patrón de la bandera de España. Las anchuras son relativas:
  solo cuenta su proporción. -/
  bandera : Bandera
  /-- Art. 4.2: norma que puede reconocer banderas y enseñas autonómicas. -/
  normaBanderasAutonomicas : Norma
  /-- Art. 4.2: lugares en que la bandera autonómica se usa junto a la de
  España. -/
  lugaresUsoConjunto : List Lugar
  /-- Art. 4.2: dirección del deber de uso conjunto en esos lugares. -/
  deberUsoConjunto : DeberUsoConjunto
  /-- Art. 5: municipio capital del Estado. -/
  capital : String
  /-- Art. 6: funciones de los partidos políticos. -/
  funcionesPartidos : List FuncionPartido
  /-- Art. 6: régimen de creación, actividad y organización de los partidos. -/
  regimenPartidos : RegimenAsociativo
  /-- Art. 7: organizaciones a las que se aplica. -/
  entidadesArt7 : List Entidad
  /-- Art. 7: funciones de sindicatos y asociaciones empresariales. -/
  funcionesArt7 : List FuncionArt7
  /-- Art. 7: régimen de creación, actividad y organización de sindicatos y
  asociaciones empresariales. -/
  regimenArt7 : RegimenAsociativo
  /-- Art. 8.1: ejércitos que constituyen las Fuerzas Armadas. -/
  fuerzasArmadas : List Ejercito
  /-- Art. 8.1: misión de las Fuerzas Armadas. -/
  misiones : List Mision
  /-- Art. 8.2: clase de norma que regula las bases de la organización
  militar. -/
  normaOrganizacionMilitar : Norma
  /-- Art. 9.1: sujetos a la Constitución y al resto del ordenamiento. -/
  sujetos : List Sujeto
  /-- Art. 9.2: a quién corresponden los mandatos de promoción. -/
  obligadoPromocion : Sujeto
  /-- Art. 9.2: mandatos de promoción. -/
  mandatosPromocion : List MandatoPromocion
  /-- Art. 9.3: principios garantizados. -/
  principios : List Principio
  deriving Repr

/-- El régimen que los arts. 6 y 7 enuncian con las mismas palabras: creación
y actividad libres dentro del respeto a la Constitución y a la ley; estructura
interna y funcionamiento democráticos. -/
def regimenLibreYDemocratico : RegimenAsociativo where
  creacionLibre := true
  actividadLibre := true
  limites := [.constitucion, .ley]
  estructuraDemocratica := true
  funcionamientoDemocratico := true

/-- El Título preliminar en vigor.

INTERPRETACIÓN (art. 1.2): el titular de la soberanía es "el pueblo español",
uno solo. Se rechaza leer el art. 2 ("nacionalidades y regiones") como un
reparto de la soberanía entre varios sujetos: el art. 2 les reconoce
autonomía, no soberanía.

INTERPRETACIÓN (art. 4.1): "tres franjas horizontales, roja, amarilla y roja,
siendo la amarilla de doble anchura que cada una de las rojas" fija el orden,
los colores y la proporción 1:2:1 entre anchuras. Se rechaza leer que fija
medidas absolutas o la proporción entre largo y ancho de la bandera, que el
texto no menciona.

INTERPRETACIÓN (art. 7): "contribuyen a la defensa y promoción de los
intereses económicos y sociales que les son propios" se registra como dos
funciones, defensa y promoción, comunes a sindicatos y asociaciones
empresariales, cada cual respecto de sus intereses propios. Se rechaza
repartirlas (defensa para unos, promoción para otras), que el texto no hace.

INTERPRETACIÓN (art. 8.1): "constituidas por el Ejército de Tierra, la Armada
y el Ejército del Aire" es una lista cerrada. Se rechaza incluir otros
cuerpos armados que el precepto no nombra.

INTERPRETACIÓN (art. 8.1): "garantizar la soberanía e independencia de
España, defender su integridad territorial y el ordenamiento constitucional"
se registra como cuatro objetos de la misión. Se rechaza fundir soberanía e
independencia en uno solo: el texto las nombra por separado.

INTERPRETACIÓN (art. 9.3): "la responsabilidad y la interdicción de la
arbitrariedad de los poderes públicos" son dos principios y "de los poderes
públicos" califica a ambos; la lista tiene siete. Se rechaza leer una
"responsabilidad" genérica sin sujeto. -/
def vigente : Reglas where
  clausulasEstado := [.social, .democratico, .deDerecho]
  valoresSuperiores := [.libertad, .justicia, .igualdad, .pluralismoPolitico]
  titularSoberania := .puebloEspanol
  poderesEmananDelTitular := true
  formaPolitica := ⟨.monarquia, .parlamentario⟩
  unidadIndisoluble := true
  titularesAutonomia := [.nacionalidades, .regiones]
  solidaridad := true
  lenguaEstado := .castellano
  deberConocerLenguaEstado := true
  derechoUsarLenguaEstado := true
  cooficialidad := true
  cooficialesSoloEspanolas := true
  normaCooficialidad := .estatutoAutonomia
  proteccionModalidades := true
  bandera := ⟨.horizontal, [⟨.rojo, 1⟩, ⟨.amarillo, 2⟩, ⟨.rojo, 1⟩]⟩
  normaBanderasAutonomicas := .estatutoAutonomia
  lugaresUsoConjunto := [.edificioPublicoAutonomico, .actoOficialAutonomico]
  deberUsoConjunto := .autonomicaJuntoAEspana
  capital := "Madrid"
  funcionesPartidos := [.expresarPluralismo, .formarVoluntadPopular,
    .instrumentoParticipacion]
  regimenPartidos := regimenLibreYDemocratico
  entidadesArt7 := [.sindicato, .asociacionEmpresarial]
  funcionesArt7 := [.defensaInteresesPropios, .promocionInteresesPropios]
  regimenArt7 := regimenLibreYDemocratico
  fuerzasArmadas := [.tierra, .armada, .aire]
  misiones := [.soberania, .independencia, .integridadTerritorial,
    .ordenamientoConstitucional]
  normaOrganizacionMilitar := .leyOrganica
  sujetos := [.ciudadanos, .poderesPublicos]
  obligadoPromocion := .poderesPublicos
  mandatosPromocion := [.promoverCondiciones, .removerObstaculos,
    .facilitarParticipacion]
  principios := [.legalidad, .jerarquiaNormativa, .publicidadNormas,
    .irretroactividad, .seguridadJuridica, .responsabilidadPoderesPublicos,
    .interdiccionArbitrariedad]

/-! ## Soberanía y forma política (art. 1) -/

/-- Art. 1.2: ¿reside la soberanía nacional en este sujeto? -/
def Reglas.esSoberano (r : Reglas) (s : SujetoColectivo) : Bool :=
  s == r.titularSoberania

/-- Art. 1.2: ¿emanan los poderes del Estado de este sujeto? Solo del titular
de la soberanía, y solo si el texto lo dice. -/
def Reglas.fuenteDePoderes (r : Reglas) (s : SujetoColectivo) : Bool :=
  r.poderesEmananDelTitular && r.esSoberano s

/-- Art. 1.3: ¿es el Estado una Monarquía? -/
def Reglas.esMonarquia (r : Reglas) : Bool := r.formaPolitica.jefatura == .monarquia

/-- Art. 1.3: ¿es parlamentaria la forma política? -/
def Reglas.esParlamentaria (r : Reglas) : Bool :=
  r.formaPolitica.regimen == .parlamentario

/-- Art. 2: ¿tiene este sujeto reconocido el derecho a la autonomía? -/
def Reglas.tieneAutonomia (r : Reglas) (s : SujetoColectivo) : Bool :=
  r.titularesAutonomia.contains s

/-! ## Lenguas (art. 3) -/

/-- Art. 3.1: ¿es la lengua oficial del Estado? -/
def Reglas.oficialEnEstado (r : Reglas) (l : Lengua) : Bool := l == r.lenguaEstado

/-- Art. 3.2: ¿puede esta declaración estatutaria hacer cooficial su lengua?
Solo si la lengua es una de las españolas, mientras las reglas lo exijan.

INTERPRETACIÓN (art. 3.2): "Las demás lenguas españolas" limita la
cooficialidad a las lenguas españolas, y serlo es un hecho que el modelo
recibe con cada declaración porque el texto no las enumera. Se rechaza que
baste con que el Estatuto nombre una lengua cualquiera para hacerla oficial. -/
def Reglas.declaracionEficaz (r : Reglas) (d : LenguaDeclarada) : Bool :=
  !r.cooficialesSoloEspanolas || d.espanola

/-- Arts. 3.1 y 3.2: ¿es `l` oficial en una Comunidad Autónoma cuyo Estatuto
declara oficiales las lenguas `declaradas`? Lo es la del Estado en todo caso y,
si rige la cooficialidad, las que el Estatuto declare eficazmente.

INTERPRETACIÓN (art. 3.2): "serán también oficiales [...] de acuerdo con sus
Estatutos" hace depender la cooficialidad de que el Estatuto la declare. Se
rechaza la lectura por la que toda lengua española hablada en una Comunidad es
oficial en ella sin declaración estatutaria.

INTERPRETACIÓN (art. 3.2): "también" significa que la lengua propia se suma a
la del Estado y no la desplaza. Se rechaza que un Estatuto pueda dejar de
tener por oficial el castellano en su territorio. -/
def Reglas.oficialEn (r : Reglas) (declaradas : List LenguaDeclarada) (l : Lengua) : Bool :=
  r.oficialEnEstado l ||
    (r.cooficialidad && declaradas.any fun d => d.lengua == l && r.declaracionEficaz d)

/-- Art. 3.2: ¿puede esta clase de norma declarar la cooficialidad? -/
def Reglas.puedeDeclararCooficial (r : Reglas) (n : Norma) : Bool :=
  r.cooficialidad && n == r.normaCooficialidad

/-- Art. 3.1: ¿hay deber de conocer la lengua `l`?

INTERPRETACIÓN: el deber de conocimiento se predica solo de la lengua oficial
del Estado ("el deber de conocerla"). Se rechaza extenderlo a las lenguas
cooficiales, de las que el art. 3.2 solo dice que son oficiales. -/
def Reglas.deberDeConocer (r : Reglas) (l : Lengua) : Bool :=
  r.deberConocerLenguaEstado && r.oficialEnEstado l

/-- Art. 3.1: ¿garantiza el art. 3.1 el derecho a usar la lengua `l`? Solo
habla de la lengua del Estado. -/
def Reglas.derechoAUsar (r : Reglas) (l : Lengua) : Bool :=
  r.derechoUsarLenguaEstado && r.oficialEnEstado l

/-! ## Bandera (art. 4) -/

/-- Art. 4.1: anchura total de la bandera, suma de las de sus franjas. -/
def Bandera.anchuraTotal (b : Bandera) : Nat := (b.franjas.map (·.anchura)).sum

/-- Art. 4.1: la bandera tiene alguna franja y ninguna de anchura cero. -/
def Bandera.bienFormada (b : Bandera) : Bool :=
  !b.franjas.isEmpty && b.franjas.all (0 < ·.anchura)

/-- Las franjas `fs` repiten los colores de `ps` y guardan con ellas la razón
que hay entre `f` y `p`: `f'.anchura / p'.anchura = f.anchura / p.anchura`,
comparado sin dividir. -/
def mismaRazon (p f : Franja) : List Franja → List Franja → Bool
  | [], [] => true
  | p' :: ps, f' :: fs =>
    p'.color == f'.color && f'.anchura * p.anchura == f.anchura * p'.anchura &&
      mismaRazon p f ps fs
  | _, _ => false

/-- Art. 4.1: las franjas `fs` reproducen el patrón `ps`: mismo número, mismos
colores en el mismo orden y anchuras proporcionales. -/
def proporcional : List Franja → List Franja → Bool
  | p :: ps, f :: fs =>
    decide (0 < p.anchura) && decide (0 < f.anchura) && mismaRazon p f (p :: ps) (f :: fs)
  | _, _ => false

/-- Art. 4.1: ¿es `b` la bandera de España? Misma orientación que el patrón,
mismos colores y anchuras en la misma proporción, cualquiera que sea la
unidad de medida. -/
def Reglas.conforme (r : Reglas) (b : Bandera) : Bool :=
  b.orientacion == r.bandera.orientacion && proporcional r.bandera.franjas b.franjas

/-- Art. 4.2: una exhibición de banderas en un lugar. -/
structure Exhibicion where
  lugar : Lugar
  /-- Ondea la bandera de España. -/
  banderaEspana : Bool
  /-- Ondea una bandera o enseña propia de la Comunidad Autónoma. -/
  banderaAutonomica : Bool
  /-- Clase de norma que reconoce una bandera propia de la Comunidad Autónoma,
  si alguna lo hace, ondee o no esa bandera en la exhibición. -/
  reconocidaPor : Option Norma
  deriving DecidableEq, Repr

/-- Art. 4.2: ¿puede esta clase de norma reconocer banderas autonómicas? -/
def Reglas.puedeReconocerBandera (r : Reglas) (n : Norma) : Bool :=
  n == r.normaBanderasAutonomicas

/-- Art. 4.2: ¿exige el lugar el uso conjunto con la bandera de España? -/
def Reglas.exigeUsoConjunto (r : Reglas) (l : Lugar) : Bool :=
  r.lugaresUsoConjunto.contains l

/-- Art. 4.2: ¿tiene la Comunidad de la exhibición una bandera reconocida por
la norma competente? -/
def Reglas.banderaReconocida (r : Reglas) (e : Exhibicion) : Bool :=
  match e.reconocidaPor with
  | some n => r.puedeReconocerBandera n
  | none => false

/-- Art. 4.2: ¿obligan las reglas a que en la exhibición ondeen las dos
banderas? Solo si el deber corre en esa dirección, el lugar es de uso conjunto
y hay bandera autonómica reconocida. -/
def Reglas.obligaAmbas (r : Reglas) (e : Exhibicion) : Bool :=
  r.deberUsoConjunto == .ambasObligadas && r.exigeUsoConjunto e.lugar &&
    r.banderaReconocida e

/-- Art. 4.2: ¿respeta la exhibición la regla de uso conjunto? Si ondea una
bandera autonómica, ha de estar reconocida por la norma competente y, en los
lugares del art. 4.2, ir junto a la de España. Si además el deber obliga a
ambas, en esos lugares han de ondear las dos.

INTERPRETACIÓN: "Estas se utilizarán junto a la bandera de España" condiciona
el uso de la bandera autonómica a la presencia de la de España
(`deberUsoConjunto := .autonomicaJuntoAEspana`): fija cómo se usa, no que se
use. Se rechaza la lectura por la que el futuro "se utilizarán" impone exhibir
la bandera autonómica reconocida en todo edificio público y acto oficial de la
Comunidad (`.ambasObligadas`), con la que la bandera de España sola dejaría de
ser una exhibición válida allí donde haya bandera reconocida.

INTERPRETACIÓN: la regla solo alcanza a "sus edificios públicos" y "sus actos
oficiales". Se rechaza extenderla a lugares distintos. -/
def Reglas.exhibicionValida (r : Reglas) (e : Exhibicion) : Bool :=
  (!e.banderaAutonomica ||
    (r.banderaReconocida e && (!r.exigeUsoConjunto e.lugar || e.banderaEspana))) &&
  (!r.obligaAmbas e || (e.banderaAutonomica && e.banderaEspana))

/-! ## Capital (art. 5) -/

/-- Art. 5: ¿es este municipio la capital del Estado? -/
def Reglas.esCapital (r : Reglas) (municipio : String) : Bool := municipio == r.capital

/-! ## Partidos, sindicatos y asociaciones empresariales (arts. 6 y 7) -/

/-- Arts. 6 y 7: régimen aplicable a cada clase de organización, si el Título
preliminar la regula. -/
def Reglas.regimen (r : Reglas) : Entidad → Option RegimenAsociativo
  | .partidoPolitico => some r.regimenPartidos
  | e => if r.entidadesArt7.contains e then some r.regimenArt7 else none

/-- Art. 6: ¿atribuye el texto esta función a los partidos políticos? -/
def Reglas.esFuncionPartido (r : Reglas) (f : FuncionPartido) : Bool :=
  r.funcionesPartidos.contains f

/-- Art. 7: ¿atribuye el texto esta función a la clase de organización `e`?
Solo a las que el art. 7 nombra. -/
def Reglas.esFuncionArt7 (r : Reglas) (e : Entidad) (f : FuncionArt7) : Bool :=
  r.entidadesArt7.contains e && r.funcionesArt7.contains f

/-- Arts. 6 y 7: una organización concreta, con lo que de ella importa al
texto. -/
structure Organizacion where
  clase : Entidad
  respetaConstitucion : Bool
  respetaLey : Bool
  estructuraDemocratica : Bool
  funcionamientoDemocratico : Bool
  deriving DecidableEq, Repr

/-- Arts. 6 y 7: ¿respeta la organización el límite `l`? -/
def Organizacion.respeta (o : Organizacion) : Limite → Bool
  | .constitucion => o.respetaConstitucion
  | .ley => o.respetaLey

/-- Arts. 6 y 7: ¿cumple la organización el régimen `g`? Respeta cada límite y
es democrática en lo que el régimen exige. -/
def RegimenAsociativo.cumplidoPor (g : RegimenAsociativo) (o : Organizacion) : Bool :=
  g.limites.all o.respeta &&
  (!g.estructuraDemocratica || o.estructuraDemocratica) &&
  (!g.funcionamientoDemocratico || o.funcionamientoDemocratico)

/-- Arts. 6 y 7: ¿cumple la organización las exigencias constitucionales de su
clase? Una clase que el Título preliminar no regula no tiene exigencias aquí. -/
def Reglas.organizacionConforme (r : Reglas) (o : Organizacion) : Bool :=
  match r.regimen o.clase with
  | some g => g.cumplidoPor o
  | none => true

/-- Arts. 6 y 7: ¿puede someterse la creación de esta clase de organización a
una decisión discrecional del poder público? No si su creación es libre.

INTERPRETACIÓN: "Su creación [...] [es] libre dentro del respeto a la
Constitución y a la ley" excluye la autorización discrecional y admite los
límites que pongan la Constitución y la ley. Se rechaza leer "libre" como
ausencia de todo requisito legal. -/
def Reglas.admiteAutorizacionDiscrecional (r : Reglas) (e : Entidad) : Bool :=
  match r.regimen e with
  | some g => !g.creacionLibre
  | none => true

/-- Arts. 6 y 7: ¿es admisible una restricción de la actividad de esta clase
de organización? `fundamento` es el límite en que se apoya, si se apoya en
alguno. Donde la actividad es libre, solo vale la que se funda en uno de los
límites del régimen.

INTERPRETACIÓN: "el ejercicio de su actividad [es] libre dentro del respeto a
la Constitución y a la ley" admite las restricciones que se fundan en la
Constitución o en la ley y excluye las que el poder público imponga sin ese
fundamento. Se rechaza leer "libre" como actividad sin límite alguno y, en el
otro extremo, como libertad que cede ante cualquier decisión administrativa. -/
def Reglas.restriccionActividadValida (r : Reglas) (e : Entidad)
    (fundamento : Option Limite) : Bool :=
  match r.regimen e with
  | some g =>
    !g.actividadLibre ||
      (match fundamento with
        | some l => g.limites.contains l
        | none => false)
  | none => true

/-! ## Fuerzas Armadas (art. 8) -/

/-- Art. 8.1: ¿forma parte de las Fuerzas Armadas? -/
def Reglas.integraFuerzasArmadas (r : Reglas) (e : Ejercito) : Bool :=
  r.fuerzasArmadas.contains e

/-- Art. 8.1: ¿está entre las misiones de las Fuerzas Armadas? -/
def Reglas.esMision (r : Reglas) (m : Mision) : Bool := r.misiones.contains m

/-- Art. 8.2: ¿puede esta clase de norma regular las bases de la organización
militar?

INTERPRETACIÓN: "Una ley orgánica regulará" es una reserva: solo esa clase de
norma puede hacerlo. Se rechaza leerlo como mero encargo al legislador que
dejaría la materia abierta a la ley ordinaria o al decreto-ley. -/
def Reglas.puedeRegularBasesMilitares (r : Reglas) (n : Norma) : Bool :=
  n == r.normaOrganizacionMilitar

/-! ## Sujeción y principios (art. 9) -/

/-- Art. 9.1: ¿está sujeto a la Constitución y al resto del ordenamiento? -/
def Reglas.sujeto (r : Reglas) (s : Sujeto) : Bool := r.sujetos.contains s

/-- Art. 9.3: ¿garantiza la Constitución este principio? -/
def Reglas.garantiza (r : Reglas) (p : Principio) : Bool := r.principios.contains p

/-- Art. 9.3: una disposición, con lo que importa a la publicidad y a la
irretroactividad. -/
structure Disposicion where
  publicada : Bool
  /-- Se aplica a hechos anteriores a su entrada en vigor. -/
  retroactiva : Bool
  sancionadora : Bool
  /-- Favorable para su destinatario. -/
  favorable : Bool
  restrictivaDeDerechosIndividuales : Bool
  deriving DecidableEq, Repr

/-- Art. 9.3: ¿pertenece la disposición a las clases cuya retroactividad se
prohíbe?

INTERPRETACIÓN: "disposiciones sancionadoras no favorables o restrictivas de
derechos individuales" nombra dos clases: las sancionadoras no favorables y
las restrictivas de derechos individuales, sean o no sancionadoras. Se
rechaza la lectura "sancionadoras que sean no favorables o restrictivas", que
dejaría fuera a las restrictivas no sancionadoras. -/
def Disposicion.deRetroaccionVedada (d : Disposicion) : Bool :=
  (d.sancionadora && !d.favorable) || d.restrictivaDeDerechosIndividuales

/-- Art. 9.3: ¿supera la disposición los dos controles del art. 9.3 que el
modelo evalúa? Ha de estar publicada si se garantiza la publicidad de las
normas, y no ser retroactiva siendo de las clases vedadas si se garantiza la
irretroactividad. Los demás principios del art. 9.3 (legalidad, jerarquía,
seguridad jurídica, responsabilidad, interdicción de la arbitrariedad) son de
textura abierta y no se evalúan aquí: `aplicable` no afirma que la disposición
sea válida por lo demás. -/
def Reglas.aplicable (r : Reglas) (d : Disposicion) : Bool :=
  (!r.garantiza .publicidadNormas || d.publicada) &&
  (!r.garantiza .irretroactividad || !d.retroactiva || !d.deRetroaccionVedada)

/-! ## Consecuencias -/

/-- Art. 1.2: con cualesquiera reglas, la soberanía reside en un único
sujeto. -/
theorem soberano_unico (r : Reglas) (s t : SujetoColectivo)
    (hs : r.esSoberano s) (ht : r.esSoberano t) : s = t := by
  simp [Reglas.esSoberano] at hs ht; rw [hs, ht]

/-- Art. 1.2: los poderes del Estado solo emanan del soberano. -/
theorem fuente_es_soberano (r : Reglas) (s : SujetoColectivo)
    (h : r.fuenteDePoderes s) : r.esSoberano s := by
  simp [Reglas.fuenteDePoderes] at h; exact h.2

/-- Arts. 1.2 y 2: en el texto vigente quien tiene autonomía no tiene
soberanía, y el soberano no es titular del derecho a la autonomía. -/
theorem autonomia_no_es_soberania (s : SujetoColectivo) :
    ¬ (vigente.esSoberano s ∧ vigente.tieneAutonomia s) := by
  cases s <;> decide

/-- Art. 1.3: el Estado vigente es una Monarquía parlamentaria. -/
theorem monarquia_parlamentaria :
    vigente.esMonarquia = true ∧ vigente.esParlamentaria = true := by decide

/-- Art. 3: la lengua del Estado es oficial en toda Comunidad Autónoma, diga
lo que diga su Estatuto y con cualesquiera reglas. -/
theorem lenguaEstado_oficial_en_todas (r : Reglas) (declaradas : List LenguaDeclarada) :
    r.oficialEn declaradas r.lenguaEstado = true := by
  simp [Reglas.oficialEn, Reglas.oficialEnEstado]

/-- Art. 3.2: sin declaración estatutaria solo es oficial la lengua del
Estado. -/
theorem sin_estatuto_solo_estado (r : Reglas) (l : Lengua) :
    r.oficialEn [] l = r.oficialEnEstado l := by
  simp [Reglas.oficialEn]

/-- Art. 3.2: ampliar la lista de lenguas que declara un Estatuto no quita la
oficialidad a ninguna. -/
theorem oficialEn_mono (r : Reglas) (a b : List LenguaDeclarada) (l : Lengua)
    (h : r.oficialEn a l) : r.oficialEn (a ++ b) l := by
  simp only [Reglas.oficialEn, Bool.or_eq_true, Bool.and_eq_true, List.any_append] at *
  rcases h with h | ⟨h1, h2⟩
  · exact .inl h
  · exact .inr ⟨h1, .inl h2⟩

/-- Art. 3.2: una lengua distinta de la del Estado solo es oficial donde el
Estatuto la declara con una declaración eficaz, con cualesquiera reglas. -/
theorem cooficial_exige_estatuto (r : Reglas) (declaradas : List LenguaDeclarada)
    (l : Lengua) (hl : l ≠ r.lenguaEstado) (h : r.oficialEn declaradas l) :
    ∃ d ∈ declaradas, d.lengua = l ∧ r.declaracionEficaz d = true := by
  simp [Reglas.oficialEn, Reglas.oficialEnEstado, hl] at h
  exact h.2

/-- Art. 3.2: en el texto vigente, una lengua distinta del castellano solo es
oficial si el Estatuto la declara y es una de las lenguas españolas. -/
theorem cooficial_exige_lengua_espanola (declaradas : List LenguaDeclarada) (l : Lengua)
    (hl : l ≠ .castellano) (h : vigente.oficialEn declaradas l) :
    ⟨l, true⟩ ∈ declaradas := by
  obtain ⟨⟨l', e⟩, hd, hl', he⟩ := cooficial_exige_estatuto vigente declaradas l hl h
  simp [Reglas.declaracionEficaz, vigente] at he hl'
  subst he hl'
  exact hd

/-- Art. 3.2: el Estatuto que declara una lengua española la hace oficial; el
que nombra una lengua que no lo es no la hace oficial, aunque la declare. -/
example :
    vigente.oficialEn [⟨.otra "catalán", true⟩] (.otra "catalán") = true ∧
    vigente.oficialEn [⟨.otra "inglés", false⟩] (.otra "inglés") = false ∧
    vigente.oficialEn [⟨.otra "inglés", false⟩] .castellano = true := by decide

/-- Art. 3.1: el deber de conocer una lengua implica que es la oficial del
Estado, con cualesquiera reglas. -/
theorem deber_solo_lengua_estado (r : Reglas) (l : Lengua)
    (h : r.deberDeConocer l) : l = r.lenguaEstado := by
  simp [Reglas.deberDeConocer, Reglas.oficialEnEstado] at h; exact h.2

/-- Art. 3.1: en el texto vigente el castellano se debe conocer y se puede
usar. -/
theorem castellano_deber_y_derecho :
    vigente.deberDeConocer .castellano = true ∧
    vigente.derechoAUsar .castellano = true := by decide

/-- Art. 3.2: la cooficialidad la declara el Estatuto, no una ley orgánica ni
una ley autonómica. -/
theorem cooficialidad_por_estatuto :
    vigente.puedeDeclararCooficial .estatutoAutonomia = true ∧
    vigente.puedeDeclararCooficial .leyOrganica = false ∧
    vigente.puedeDeclararCooficial .leyAutonomica = false := by decide

/-- La razón entre franjas se conserva de una lista a sí misma. -/
theorem mismaRazon_refl (p : Franja) (qs : List Franja) : mismaRazon p p qs qs = true := by
  induction qs with
  | nil => rfl
  | cons q qs ih => simp [mismaRazon, ih, Nat.mul_comm]

/-- Art. 4.1: si el patrón está bien formado, él mismo es una bandera
conforme, con cualesquiera reglas. -/
theorem patron_conforme (r : Reglas) (h : r.bandera.bienFormada) :
    r.conforme r.bandera = true := by
  simp only [Reglas.conforme, beq_self_eq_true, Bool.true_and]
  simp only [Bandera.bienFormada] at h
  cases hf : r.bandera.franjas with
  | nil => simp [hf] at h
  | cons p ps =>
    simp only [hf, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp [proporcional, h.2.1, mismaRazon_refl]

/-- Art. 4.1: toda bandera horizontal roja, amarilla y roja con la amarilla de
doble anchura es la bandera de España, a cualquier escala. -/
theorem bandera_a_cualquier_escala (a : Nat) (ha : a > 0) :
    vigente.conforme ⟨.horizontal, [⟨.rojo, a⟩, ⟨.amarillo, 2 * a⟩, ⟨.rojo, a⟩]⟩ = true := by
  simp [Reglas.conforme, vigente, proporcional, mismaRazon]
  omega

/-- Art. 4.1: y solo esas lo son: una bandera conforme tiene exactamente tres
franjas horizontales, roja, amarilla y roja, con anchuras `a`, `2a` y `a`. -/
theorem conforme_vigente (b : Bandera) (h : vigente.conforme b) :
    ∃ a, a > 0 ∧ b = ⟨.horizontal, [⟨.rojo, a⟩, ⟨.amarillo, 2 * a⟩, ⟨.rojo, a⟩]⟩ := by
  obtain ⟨o, fs⟩ := b
  rcases fs with _ | ⟨⟨c1, a1⟩, _ | ⟨⟨c2, a2⟩, _ | ⟨⟨c3, a3⟩, _ | ⟨f4, fs⟩⟩⟩⟩ <;>
    simp [Reglas.conforme, vigente, proporcional, mismaRazon] at h
  obtain ⟨ho, h1, hc1, ⟨hc2, h2⟩, hc3, h3⟩ := h
  refine ⟨a1, h1, ?_⟩
  subst ho hc1 hc2 hc3
  have e2 : a2 = 2 * a1 := by omega
  subst e2 h3
  rfl

/-- Art. 4.1: en la bandera de España la franja amarilla ocupa la mitad de la
anchura total. -/
theorem amarilla_es_la_mitad (b : Bandera) (h : vigente.conforme b) :
    ∃ a, b.franjas[1]? = some ⟨.amarillo, a⟩ ∧ 2 * a = b.anchuraTotal := by
  obtain ⟨a, _, rfl⟩ := conforme_vigente b h
  exact ⟨2 * a, rfl, by simp [Bandera.anchuraTotal]; omega⟩

/-- Art. 4.1: ni la bandera vertical ni la tricolor con franjas iguales son la
bandera de España. -/
example :
    vigente.conforme ⟨.vertical, [⟨.rojo, 1⟩, ⟨.amarillo, 2⟩, ⟨.rojo, 1⟩]⟩ = false ∧
    vigente.conforme ⟨.horizontal, [⟨.rojo, 1⟩, ⟨.amarillo, 1⟩, ⟨.morado, 1⟩]⟩ = false ∧
    vigente.conforme ⟨.horizontal, [⟨.rojo, 1⟩, ⟨.amarillo, 1⟩, ⟨.rojo, 1⟩]⟩ = false := by
  decide

/-- Art. 4.2: con cualesquiera reglas, una exhibición válida con bandera
autonómica en un lugar de uso conjunto incluye la bandera de España. -/
theorem autonomica_junto_a_espana (r : Reglas) (e : Exhibicion)
    (hv : r.exhibicionValida e) (ha : e.banderaAutonomica)
    (hl : r.exigeUsoConjunto e.lugar) : e.banderaEspana = true := by
  simp [Reglas.exhibicionValida, ha, hl] at hv
  exact hv.1.2

/-- Art. 4.2: con cualesquiera reglas, una bandera autonómica que ninguna
norma reconoce no puede exhibirse válidamente. -/
theorem autonomica_exige_reconocimiento (r : Reglas) (e : Exhibicion)
    (ha : e.banderaAutonomica) (hn : e.reconocidaPor = none) :
    r.exhibicionValida e = false := by
  simp [Reglas.exhibicionValida, Reglas.banderaReconocida, ha, hn]

/-- Art. 4.2: donde ninguna norma reconoce bandera autonómica, la de España
sola es una exhibición válida con cualesquiera reglas. -/
theorem espana_sola_valida (r : Reglas) (l : Lugar) :
    r.exhibicionValida ⟨l, true, false, none⟩ = true := by
  simp [Reglas.exhibicionValida, Reglas.obligaAmbas, Reglas.banderaReconocida]

/-- Art. 4.2: mientras el deber solo condicione a la bandera autonómica, una
exhibición sin ella es válida, haya o no bandera reconocida. -/
theorem sin_autonomica_valida (r : Reglas) (e : Exhibicion)
    (hd : r.deberUsoConjunto = .autonomicaJuntoAEspana) (ha : e.banderaAutonomica = false) :
    r.exhibicionValida e = true := by
  simp [Reglas.exhibicionValida, Reglas.obligaAmbas, hd, ha]

/-- Art. 4.2: si el deber obliga a ambas, en un lugar de uso conjunto con
bandera reconocida solo vale la exhibición que tiene las dos. -/
theorem ambas_obligadas (r : Reglas) (e : Exhibicion)
    (hd : r.deberUsoConjunto = .ambasObligadas) (hl : r.exigeUsoConjunto e.lugar)
    (hr : r.banderaReconocida e) (hv : r.exhibicionValida e) :
    e.banderaAutonomica = true ∧ e.banderaEspana = true := by
  simp [Reglas.exhibicionValida, Reglas.obligaAmbas, hd, hl, hr] at hv
  exact hv.2

/-- Art. 4.2: la bandera autonómica reconocida por el Estatuto y ausente de un
acto oficial de la Comunidad. Con la lectura vigente la exhibición es válida;
con la lectura que obliga a ambas no lo es, y vuelve a serlo al izarla. -/
example :
    vigente.exhibicionValida
      ⟨.actoOficialAutonomico, true, false, some .estatutoAutonomia⟩ = true ∧
    { vigente with deberUsoConjunto := .ambasObligadas }.exhibicionValida
      ⟨.actoOficialAutonomico, true, false, some .estatutoAutonomia⟩ = false ∧
    { vigente with deberUsoConjunto := .ambasObligadas }.exhibicionValida
      ⟨.actoOficialAutonomico, true, true, some .estatutoAutonomia⟩ = true ∧
    { vigente with deberUsoConjunto := .ambasObligadas }.exhibicionValida
      ⟨.otro, true, false, some .estatutoAutonomia⟩ = true := by decide

/-- Art. 4.2: en un edificio público autonómico, la bandera autonómica
reconocida por el Estatuto vale junto a la de España y no vale sola; fuera de
los lugares del art. 4.2 puede ondear sola. -/
example :
    vigente.exhibicionValida
      ⟨.edificioPublicoAutonomico, true, true, some .estatutoAutonomia⟩ = true ∧
    vigente.exhibicionValida
      ⟨.edificioPublicoAutonomico, false, true, some .estatutoAutonomia⟩ = false ∧
    vigente.exhibicionValida ⟨.otro, false, true, some .estatutoAutonomia⟩ = true ∧
    vigente.exhibicionValida
      ⟨.actoOficialAutonomico, true, true, some .leyAutonomica⟩ = false := by decide

/-- Art. 5: en el texto vigente la capital es Madrid y ningún otro
municipio. -/
theorem capital_madrid (municipio : String) :
    vigente.esCapital municipio = true ↔ municipio = "Madrid" := by
  simp [Reglas.esCapital, vigente]

/-- Art. 5: resultado estructural: como `capital` es un solo valor, dos
municipios que las mismas reglas tienen por capital son el mismo, con
cualesquiera reglas. No dice cuál es; eso lo fija `capital_madrid`. -/
theorem capital_unica (r : Reglas) (a b : String) (ha : r.esCapital a) (hb : r.esCapital b) :
    a = b := by
  simp [Reglas.esCapital] at ha hb; rw [ha, hb]

/-- Arts. 6 y 7: el texto vigente da a partidos, sindicatos y asociaciones
empresariales el mismo régimen. -/
theorem mismo_regimen (e : Entidad) : vigente.regimen e = some regimenLibreYDemocratico := by
  cases e <;> decide

/-- Arts. 6 y 7: en el texto vigente, una organización conforme tiene
estructura y funcionamiento democráticos y respeta la Constitución y la ley. -/
theorem conforme_es_democratica (o : Organizacion) (h : vigente.organizacionConforme o) :
    o.estructuraDemocratica = true ∧ o.funcionamientoDemocratico = true ∧
    o.respetaConstitucion = true ∧ o.respetaLey = true := by
  simp only [Reglas.organizacionConforme, mismo_regimen] at h
  simp [RegimenAsociativo.cumplidoPor, regimenLibreYDemocratico, Organizacion.respeta] at h
  exact ⟨h.1.2, h.2, h.1.1.1, h.1.1.2⟩

/-- Arts. 6 y 7: añadir un límite al régimen nunca convierte en conforme a una
organización que no lo cumplía. -/
theorem cumplidoPor_mono (g : RegimenAsociativo) (l : Limite) (o : Organizacion)
    (h : { g with limites := l :: g.limites }.cumplidoPor o) : g.cumplidoPor o := by
  simp only [RegimenAsociativo.cumplidoPor, List.all_cons, Bool.and_eq_true] at *
  exact ⟨⟨h.1.1.2, h.1.2⟩, h.2⟩

/-- Arts. 6 y 7: la creación de partidos, sindicatos y asociaciones
empresariales no admite autorización discrecional. -/
theorem creacion_libre (e : Entidad) : vigente.admiteAutorizacionDiscrecional e = false := by
  cases e <;> decide

/-- Arts. 6 y 7: en el texto vigente, la actividad de partidos, sindicatos y
asociaciones empresariales solo se restringe con fundamento en la Constitución
o en la ley. -/
theorem actividad_libre (e : Entidad) (f : Option Limite) :
    vigente.restriccionActividadValida e f = true ↔ f.isSome = true := by
  cases e <;> cases f <;> first | decide | (rename_i l; cases l <;> decide)

/-- Arts. 6 y 7: con cualesquiera reglas, donde la actividad es libre una
restricción sin fundamento no vale. -/
theorem restriccion_sin_fundamento (r : Reglas) (e : Entidad) (g : RegimenAsociativo)
    (hg : r.regimen e = some g) (hl : g.actividadLibre = true) :
    r.restriccionActividadValida e none = false := by
  simp [Reglas.restriccionActividadValida, hg, hl]

/-- Art. 7: sindicatos y asociaciones empresariales contribuyen a la defensa y
a la promoción de sus intereses propios; el art. 7 no atribuye esas funciones
a los partidos, cuyas funciones son las del art. 6. -/
theorem funciones_art7 (f : FuncionArt7) :
    vigente.esFuncionArt7 .sindicato f = true ∧
    vigente.esFuncionArt7 .asociacionEmpresarial f = true ∧
    vigente.esFuncionArt7 .partidoPolitico f = false := by
  cases f <;> decide

/-- Art. 6: las tres funciones de los partidos están atribuidas. -/
theorem funciones_partidos (f : FuncionPartido) : vigente.esFuncionPartido f = true := by
  cases f <;> decide

/-- Art. 8.1: las Fuerzas Armadas vigentes son exactamente los tres
ejércitos. -/
theorem fuerzas_armadas_completas (e : Ejercito) : vigente.integraFuerzasArmadas e = true := by
  cases e <;> decide

/-- Art. 8.2: solo la ley orgánica regula las bases de la organización
militar. -/
theorem bases_militares_ley_organica (n : Norma) :
    vigente.puedeRegularBasesMilitares n = true ↔ n = .leyOrganica := by
  cases n <;> decide

/-- Art. 9.1: en el texto vigente nadie queda fuera de la sujeción a la
Constitución. -/
theorem sujecion_universal (s : Sujeto) : vigente.sujeto s = true := by
  cases s <;> decide

/-- Art. 9.3: los siete principios están garantizados. -/
theorem principios_garantizados (p : Principio) : vigente.garantiza p = true := by
  cases p <;> decide

/-- Art. 9.3: con las reglas vigentes, una disposición aplicable está
publicada. -/
theorem aplicable_publicada (d : Disposicion) (h : vigente.aplicable d) :
    d.publicada = true := by
  have hp : vigente.garantiza .publicidadNormas = true := by decide
  simp [Reglas.aplicable, hp] at h
  exact h.1

/-- Art. 9.3: con las reglas vigentes, ninguna disposición sancionadora no
favorable ni restrictiva de derechos individuales se aplica hacia atrás. -/
theorem sin_retroaccion_desfavorable (d : Disposicion) (h : vigente.aplicable d)
    (hv : d.deRetroaccionVedada) : d.retroactiva = false := by
  have hi : vigente.garantiza .irretroactividad = true := by decide
  simp [Reglas.aplicable, hi, hv] at h
  exact h.2

/-- Art. 9.3, a contrario: la disposición sancionadora favorable y no
restrictiva puede ser retroactiva. -/
theorem retroaccion_favorable :
    vigente.aplicable
      { publicada := true, retroactiva := true, sancionadora := true, favorable := true,
        restrictivaDeDerechosIndividuales := false } = true := by decide

/-- Art. 9.3: con cualesquiera reglas, una disposición publicada y no
retroactiva supera los controles de publicidad e irretroactividad, que son los
únicos que `Reglas.aplicable` evalúa. No prueba que sea aplicable sin más: su
conformidad con los demás principios del art. 9.3 queda fuera. -/
theorem publicada_no_retroactiva_aplicable (r : Reglas) (d : Disposicion)
    (hp : d.publicada) (hr : d.retroactiva = false) : r.aplicable d = true := by
  simp [Reglas.aplicable, hp, hr]

/-- Art. 9.3: retirar un principio de la lista nunca vuelve inaplicable una
disposición que lo era con él. -/
theorem aplicable_mono (r : Reglas) (p : Principio) (d : Disposicion)
    (h : { r with principios := p :: r.principios }.aplicable d) : r.aplicable d := by
  simp only [Reglas.aplicable, Reglas.garantiza, List.contains_cons, Bool.and_eq_true,
    Bool.or_eq_true, Bool.not_eq_true'] at *
  obtain ⟨h1, h2⟩ := h
  constructor
  · rcases h1 with h1 | h1
    · left; cases hc : r.principios.contains .publicidadNormas <;> simp_all
    · exact .inr h1
  · rcases h2 with (h2 | h2) | h2
    · left; left; cases hc : r.principios.contains .irretroactividad <;> simp_all
    · exact .inl (.inr h2)
    · exact .inr h2

/-! ## Invariantes -/

/-- La lista no repite ningún elemento. -/
def sinRepetidos {α : Type} [DecidableEq α] (l : List α) : Bool :=
  l.all fun x => l.count x == 1

/-- Propiedades del Título preliminar que el comprobador vigila ante una
enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "poderes_emanan_del_soberano"
    descripcion := "Los poderes del Estado emanan del titular de la soberanía, que no es a la vez titular del derecho a la autonomía."
    articulos := [art 1 2, art 2]
    vale := fun r => r.fuenteDePoderes r.titularSoberania &&
      !r.tieneAutonomia r.titularSoberania },
  { nombre := "estado_democratico_con_pluralismo"
    descripcion := "Un Estado que se dice democrático propugna el pluralismo político, que los partidos expresan."
    articulos := [art 1 1, art 6]
    vale := fun r => !r.clausulasEstado.contains .democratico ||
      (r.valoresSuperiores.contains .pluralismoPolitico &&
        r.funcionesPartidos.contains .expresarPluralismo) },
  { nombre := "deber_de_conocer_con_derecho_a_usar"
    descripcion := "La lengua que se debe conocer se tiene derecho a usar."
    articulos := [art 3 1]
    vale := fun r => !r.deberDeConocer r.lenguaEstado || r.derechoAUsar r.lenguaEstado },
  { nombre := "cooficialidad_por_estatuto"
    descripcion := "La cooficialidad de las demás lenguas la declara el Estatuto de Autonomía."
    articulos := [art 3 2]
    vale := fun r => r.puedeDeclararCooficial .estatutoAutonomia },
  { nombre := "bandera_bien_formada"
    descripcion := "El patrón de la bandera tiene franjas, ninguna de anchura cero, y es conforme a sí mismo."
    articulos := [art 4 1]
    vale := fun r => r.bandera.bienFormada && r.conforme r.bandera },
  { nombre := "banderas_autonomicas_junto_a_la_de_espana"
    descripcion := "En edificios públicos y actos oficiales autonómicos la bandera autonómica no ondea sin la de España."
    articulos := [art 4 2]
    vale := fun r => [Lugar.edificioPublicoAutonomico, .actoOficialAutonomico].all fun l =>
      !r.exhibicionValida ⟨l, false, true, some r.normaBanderasAutonomicas⟩ &&
      r.exhibicionValida ⟨l, true, true, some r.normaBanderasAutonomicas⟩ },
  { nombre := "lenguas_cooficiales_espanolas"
    descripcion := "Una lengua que no es española no se hace oficial por declararla un Estatuto; una española sí."
    articulos := [art 3 2]
    vale := fun r => !r.oficialEn [⟨.otra "x", false⟩] (.otra "x") &&
      r.oficialEn [⟨.otra "x", true⟩] (.otra "x") },
  { nombre := "mismo_regimen_arts_6_y_7"
    descripcion := "Partidos, sindicatos y asociaciones empresariales comparten régimen de libertad y democracia interna."
    articulos := [art 6, art 7]
    vale := fun r => [Entidad.partidoPolitico, .sindicato, .asociacionEmpresarial].all
      fun e => r.regimen e == some r.regimenPartidos },
  { nombre := "democracia_interna"
    descripcion := "Una organización sin estructura o sin funcionamiento democráticos no es conforme, y su creación no admite autorización discrecional."
    articulos := [art 6, art 7]
    vale := fun r => [Entidad.partidoPolitico, .sindicato, .asociacionEmpresarial].all
      fun e => !r.organizacionConforme ⟨e, true, true, false, true⟩ &&
        !r.organizacionConforme ⟨e, true, true, true, false⟩ &&
        r.organizacionConforme ⟨e, true, true, true, true⟩ &&
        !r.admiteAutorizacionDiscrecional e },
  { nombre := "actividad_libre_dentro_de_la_ley"
    descripcion := "La actividad de partidos, sindicatos y asociaciones empresariales no se restringe sin fundamento en la Constitución o en la ley, y sí con él."
    articulos := [art 6, art 7]
    vale := fun r => [Entidad.partidoPolitico, .sindicato, .asociacionEmpresarial].all
      fun e => !r.restriccionActividadValida e none &&
        r.restriccionActividadValida e (some .constitucion) &&
        r.restriccionActividadValida e (some .ley) },
  { nombre := "funciones_art7"
    descripcion := "Sindicatos y asociaciones empresariales contribuyen a la defensa y a la promoción de sus intereses propios."
    articulos := [art 7]
    vale := fun r => [Entidad.sindicato, .asociacionEmpresarial].all fun e =>
      r.esFuncionArt7 e .defensaInteresesPropios &&
      r.esFuncionArt7 e .promocionInteresesPropios },
  { nombre := "fuerzas_armadas_sin_repetidos"
    descripcion := "Las Fuerzas Armadas tienen al menos un ejército y ninguno repetido; lo mismo sus misiones."
    articulos := [art 8 1]
    vale := fun r => !r.fuerzasArmadas.isEmpty && sinRepetidos r.fuerzasArmadas &&
      !r.misiones.isEmpty && sinRepetidos r.misiones },
  { nombre := "defensa_del_ordenamiento_por_sujetos_a_el"
    descripcion := "Las Fuerzas Armadas defienden el ordenamiento constitucional y los poderes públicos están sujetos a él."
    articulos := [art 8 1, art 9 1]
    vale := fun r => r.esMision .ordenamientoConstitucional && r.sujeto .poderesPublicos },
  { nombre := "bases_militares_ley_organica"
    descripcion := "Las bases de la organización militar se reservan a la ley orgánica."
    articulos := [art 8 2]
    vale := fun r => r.puedeRegularBasesMilitares .leyOrganica &&
      !r.puedeRegularBasesMilitares .leyOrdinaria &&
      !r.puedeRegularBasesMilitares .decretoLey },
  { nombre := "promocion_a_cargo_de_sujetos"
    descripcion := "Los obligados por los mandatos del art. 9.2 están sujetos a la Constitución según el art. 9.1."
    articulos := [art 9 1, art 9 2]
    vale := fun r => r.sujeto r.obligadoPromocion },
  { nombre := "principios_sin_repetidos"
    descripcion := "La lista del art. 9.3 no repite principios e incluye la legalidad y la jerarquía normativa."
    articulos := [art 9 3]
    vale := fun r => sinRepetidos r.principios && r.garantiza .legalidad &&
      r.garantiza .jerarquiaNormativa },
  { nombre := "publicidad_e_irretroactividad"
    descripcion := "No se aplica una disposición sin publicar ni, hacia atrás, una sancionadora no favorable o restrictiva de derechos."
    articulos := [art 9 3]
    vale := fun r => !r.aplicable ⟨false, false, false, true, false⟩ &&
      !r.aplicable ⟨true, true, true, false, false⟩ &&
      !r.aplicable ⟨true, true, false, true, true⟩ &&
      r.aplicable ⟨true, true, true, true, false⟩ }
]

/-- El texto vigente cumple todos los invariantes del Título preliminar. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 1 1, .declarativo
    "Cláusula de Estado social y democrático de Derecho y valores superiores: textura abierta. Se registran las tres notas y los cuatro valores."
    [``Reglas.clausulasEstado, ``Reglas.valoresSuperiores]⟩,
  ⟨art 1 2, .formalizado [``Reglas.titularSoberania, ``Reglas.esSoberano,
    ``Reglas.fuenteDePoderes]⟩,
  ⟨art 1 3, .formalizado [``Reglas.formaPolitica, ``Reglas.esMonarquia,
    ``Reglas.esParlamentaria]⟩,
  ⟨art 2, .declarativo
    "Unidad de la Nación, derecho a la autonomía y solidaridad: principios de textura abierta. Se registran la indisolubilidad, los titulares de la autonomía y la solidaridad."
    [``Reglas.unidadIndisoluble, ``Reglas.titularesAutonomia, ``Reglas.tieneAutonomia,
      ``Reglas.solidaridad]⟩,
  ⟨art 3 1, .formalizado [``Reglas.lenguaEstado, ``Reglas.oficialEnEstado,
    ``Reglas.deberDeConocer, ``Reglas.derechoAUsar]⟩,
  ⟨art 3 2, .formalizado [``Reglas.cooficialesSoloEspanolas, ``Reglas.declaracionEficaz,
    ``Reglas.oficialEn, ``Reglas.puedeDeclararCooficial]⟩,
  ⟨art 3 3, .declarativo
    "Mandato de especial respeto y protección de las modalidades lingüísticas, sin contenido evaluable."
    [``Reglas.proteccionModalidades]⟩,
  ⟨art 4 1, .formalizado [``Reglas.bandera, ``Reglas.conforme, ``proporcional]⟩,
  ⟨art 4 2, .formalizado [``Reglas.puedeReconocerBandera, ``Reglas.exigeUsoConjunto,
    ``Reglas.deberUsoConjunto, ``Reglas.banderaReconocida, ``Reglas.obligaAmbas,
    ``Reglas.exhibicionValida]⟩,
  ⟨art 5, .formalizado [``Reglas.capital, ``Reglas.esCapital]⟩,
  ⟨art 6, .formalizado [``Reglas.funcionesPartidos, ``Reglas.esFuncionPartido,
    ``Reglas.regimenPartidos, ``Reglas.regimen, ``Reglas.organizacionConforme,
    ``Reglas.admiteAutorizacionDiscrecional, ``Reglas.restriccionActividadValida]⟩,
  ⟨art 7, .formalizado [``Reglas.entidadesArt7, ``Reglas.funcionesArt7,
    ``Reglas.esFuncionArt7, ``Reglas.regimenArt7, ``Reglas.regimen,
    ``Reglas.organizacionConforme, ``Reglas.admiteAutorizacionDiscrecional,
    ``Reglas.restriccionActividadValida]⟩,
  ⟨art 8 1, .formalizado [``Reglas.fuerzasArmadas, ``Reglas.integraFuerzasArmadas,
    ``Reglas.misiones, ``Reglas.esMision]⟩,
  ⟨art 8 2, .formalizado [``Reglas.normaOrganizacionMilitar,
    ``Reglas.puedeRegularBasesMilitares]⟩,
  ⟨art 9 1, .formalizado [``Reglas.sujetos, ``Reglas.sujeto]⟩,
  ⟨art 9 2, .declarativo
    "Mandato a los poderes públicos de promover la libertad y la igualdad reales y efectivas: textura abierta. Se registran el obligado y los tres mandatos."
    [``Reglas.obligadoPromocion, ``Reglas.mandatosPromocion]⟩,
  ⟨art 9 3, .formalizado [``Reglas.principios, ``Reglas.garantiza,
    ``Disposicion.deRetroaccionVedada, ``Reglas.aplicable]⟩
]

#guard coberturaCompleta (articulos 1 9) cobertura

end CE78.Preliminar
