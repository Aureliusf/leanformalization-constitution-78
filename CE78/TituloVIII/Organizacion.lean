import CE78.Cobertura

/-!
# Título VIII. De la Organización Territorial del Estado (arts. 137–147)

Capítulo primero (principios generales, arts. 137–139), Capítulo segundo
(Administración Local, arts. 140–142) y el comienzo del Capítulo tercero
(acceso a la autonomía y Estatutos, arts. 143–147).

Qué entidades territoriales gozan de autonomía, qué medidas y diferencias
estatutarias quedan vedadas, cómo se gobiernan municipios y provincias, cuándo
es válida la iniciativa autonómica del art. 143, qué pueden hacer las Cortes
por ley orgánica según el art. 144, qué acuerdos entre Comunidades Autónomas
se admiten y qué debe contener un Estatuto.

Los arts. 148–158 están en `CE78.TituloVIII.Competencias`.
-/

namespace CE78.TituloVIII.Organizacion

/-! ## Tipos -/

/-- Art. 137: las entidades en que se organiza territorialmente el Estado. -/
inductive EntidadTerritorial where
  | municipio
  | provincia
  | comunidadAutonoma
  deriving DecidableEq, Repr

/-- Art. 138.2: clases de privilegio que las diferencias entre Estatutos no
pueden implicar. -/
inductive ClasePrivilegio where
  | economico
  | social
  deriving DecidableEq, Repr

/-- Art. 139.2: libertades que ninguna autoridad puede obstaculizar. -/
inductive LibertadTerritorial where
  /-- "libertad de circulación [...] de las personas". -/
  | circulacionPersonas
  /-- "libertad de [...] establecimiento de las personas". -/
  | establecimientoPersonas
  /-- "libre circulación de bienes". -/
  | circulacionBienes
  deriving DecidableEq, Repr

/-- Art. 140: quiénes integran el Ayuntamiento. -/
inductive MiembroAyuntamiento where
  | alcalde
  | concejal
  deriving DecidableEq, Repr

/-- Art. 140: notas del sufragio por el que se elige a los Concejales. -/
inductive NotaSufragio where
  | universal | igual | libre | directo | secreto
  deriving DecidableEq, Repr

/-- Art. 140: quién puede elegir al Alcalde. -/
inductive ElectorAlcalde where
  | concejales
  | vecinos
  deriving DecidableEq, Repr

/-- Art. 141.4: formas de la administración propia de las islas. -/
inductive FormaInsular where
  | cabildo
  | consejo
  deriving DecidableEq, Repr

/-- Art. 142: fuentes de ingresos de una Hacienda local. Las tres primeras son
las que el texto nombra; `otras` reúne las demás. -/
inductive FuenteHacienda where
  | tributosPropios
  | participacionEstado
  | participacionComunidadAutonoma
  | otras
  deriving DecidableEq, Repr

/-- Art. 143.1: las tres vías de acceso al autogobierno. -/
inductive Via143 where
  /-- "las provincias limítrofes con características históricas, culturales y
  económicas comunes". -/
  | provinciasLimitrofes
  /-- "los territorios insulares". -/
  | territorioInsular
  /-- "las provincias con entidad regional histórica". -/
  | provinciaHistorica
  deriving DecidableEq, Repr

/-- Art. 144: lo que las Cortes Generales pueden hacer por ley orgánica. -/
inductive Supuesto144 where
  /-- Art. 144.a): autorizar la constitución de una comunidad autónoma de
  ámbito no superior a una provincia que no reúna las condiciones del
  art. 143.1. -/
  | autorizarUniprovincial
  /-- Art. 144.b): autorizar o acordar un Estatuto para territorios no
  integrados en la organización provincial. -/
  | estatutoNoProvincial
  /-- Art. 144.c): sustituir la iniciativa de las Corporaciones locales del
  art. 143.2. -/
  | sustituirIniciativa
  deriving DecidableEq, Repr

/-- Art. 146: grupos que componen, por cada provincia afectada, la asamblea que
elabora el proyecto de Estatuto. -/
inductive Integrante146 where
  /-- "los miembros de la Diputación u órgano interinsular". -/
  | miembrosCorporacion
  /-- "los Diputados [...] elegidos en ellas". -/
  | diputados
  /-- "los [...] Senadores elegidos en ellas". -/
  | senadores
  deriving DecidableEq, Repr

/-- Art. 147.2: contenidos que un Estatuto debe tener. Las letras c) y d) se
descomponen en sus elementos: c) pide denominación, organización y sede; d)
pide competencias y bases para el traspaso. -/
inductive Contenido147 where
  /-- Art. 147.2.a). -/
  | denominacion
  /-- Art. 147.2.b). -/
  | territorio
  /-- Art. 147.2.c): denominación de las instituciones autónomas propias. -/
  | denominacionInstituciones
  /-- Art. 147.2.c): organización de las instituciones. -/
  | organizacionInstituciones
  /-- Art. 147.2.c): sede de las instituciones. -/
  | sedeInstituciones
  /-- Art. 147.2.d): competencias asumidas. -/
  | competencias
  /-- Art. 147.2.d): bases para el traspaso de los servicios. -/
  | basesTraspaso
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas de los arts. 137–147 como datos. Una enmienda las cambia
sustituyendo campos. -/
structure Reglas where
  /-- Art. 137: entidades en que se organiza territorialmente el Estado y que
  gozan de autonomía para la gestión de sus intereses. -/
  entidades : List EntidadTerritorial
  /-- Art. 138.1: el Estado garantiza la solidaridad del art. 2 atendiendo en
  particular al hecho insular. -/
  atiendeHechoInsular : Bool
  /-- Art. 138.2: clases de privilegio vedadas a las diferencias entre
  Estatutos. -/
  privilegiosVedados : List ClasePrivilegio
  /-- Art. 139.1: mismos derechos y obligaciones en cualquier parte del
  territorio del Estado. -/
  igualdadTerritorial : Bool
  /-- Art. 139.2: libertades que ninguna autoridad puede obstaculizar. -/
  libertades139 : List LibertadTerritorial
  /-- Art. 139.2: la prohibición alcanza también a las medidas que obstaculizan
  "indirectamente". -/
  vedaIndirectas : Bool
  /-- Art. 140: integrantes del Ayuntamiento. -/
  ayuntamiento : List MiembroAyuntamiento
  /-- Art. 140: notas del sufragio de los Concejales. -/
  sufragioConcejales : List NotaSufragio
  /-- Art. 140: la elección de Concejales se hace "en la forma establecida por
  la ley". -/
  reservaEleccionConcejales : Norma
  /-- Art. 140: quién puede elegir a los Alcaldes. -/
  electoresAlcalde : List ElectorAlcalde
  /-- Art. 140: "La ley regulará" el régimen del concejo abierto. -/
  reservaConcejoAbierto : Norma
  /-- Art. 141.1: órgano que aprueba la alteración de los límites
  provinciales. -/
  organoLimites : Organo
  /-- Art. 141.1: clase de norma que la aprueba. -/
  normaLimites : Norma
  /-- Art. 141.2: las Corporaciones que no sean Diputaciones han de ser de
  carácter representativo. -/
  exigeRepresentativa : Bool
  /-- Art. 141.3: se pueden crear agrupaciones de municipios diferentes de la
  provincia. -/
  agrupacionesPermitidas : Bool
  /-- Art. 141.4: formas de la administración propia de las islas. -/
  formasInsulares : List FormaInsular
  /-- Art. 142: las Haciendas locales "deberán disponer de los medios
  suficientes" para las funciones que la ley atribuye a su Corporación. -/
  exigeMediosSuficientes : Bool
  /-- Art. 142: fuentes de las que las Haciendas locales se nutren
  "fundamentalmente". -/
  fuentesFundamentales : List FuenteHacienda
  /-- Art. 142: fracción (numerador, denominador) de los ingresos que esas
  fuentes deben superar para nutrir "fundamentalmente" la Hacienda. -/
  umbralFundamental : Nat × Nat
  /-- Art. 143.1: vías de acceso al autogobierno. -/
  vias143 : List Via143
  /-- Art. 143.2: la iniciativa corresponde a "todas" las Diputaciones
  interesadas o al órgano interinsular. -/
  exigeAcuerdoCorporacion : Bool
  /-- Art. 143.2: parte de los municipios de cada provincia o isla. -/
  mayoriaMunicipios : Mayoria
  /-- Art. 143.2: parte del censo electoral de cada provincia o isla que debe
  representar la población de esos municipios. -/
  mayoriaCenso : Mayoria
  /-- Art. 143.2: plazo para cumplir los requisitos desde el primer acuerdo. -/
  plazoIniciativa : Plazo
  /-- Art. 143.3: tiempo que debe pasar para reiterar la iniciativa que no
  prospera. -/
  plazoReiteracion : Plazo
  /-- Art. 144: órgano que actúa. -/
  organo144 : Organo
  /-- Art. 144: clase de norma. -/
  norma144 : Norma
  /-- Art. 144: supuestos en que las Cortes pueden actuar. -/
  supuestos144 : List Supuesto144
  /-- Art. 145.1: ¿se admite la federación de Comunidades Autónomas? -/
  federacionAdmitida : Bool
  /-- Art. 145.2: órgano al que se comunican los convenios de gestión y que
  autoriza los demás acuerdos de cooperación. -/
  organoAcuerdos : Organo
  /-- Art. 146: grupos que integran la asamblea por cada provincia afectada. -/
  integrantes146 : List Integrante146
  /-- Art. 146: órgano al que se eleva el proyecto. -/
  destino146 : Organo
  /-- Art. 146: el proyecto se tramita "como ley". -/
  tramitaComoLey : Bool
  /-- Art. 147.1: norma institucional básica de cada Comunidad Autónoma. -/
  normaInstitucionalBasica : Norma
  /-- Art. 147.2: contenido obligatorio de los Estatutos. -/
  contenido147 : List Contenido147
  /-- Art. 147.3: la reforma se ajusta al procedimiento del propio Estatuto. -/
  reformaSegunEstatuto : Bool
  /-- Art. 147.3: órgano que aprueba "en todo caso" la reforma. -/
  organoReforma : Organo
  /-- Art. 147.3: clase de norma que la aprueba. -/
  normaReforma : Norma
  deriving Repr

/-- Los arts. 137–147 en vigor.

INTERPRETACIÓN (art. 137): "las Comunidades Autónomas que se constituyan" entra
en la lista como clase de entidad, exista o no alguna. Se rechaza dejarla
fuera hasta que se constituya la primera.

INTERPRETACIÓN (art. 140): "en la forma establecida por la ley" y "La ley
regulará" no califican la ley; se registra `leyOrdinaria`. Se rechaza leer
aquí la reserva de ley orgánica del régimen electoral general, que procede del
art. 81.1 y pertenece a otro Título.

INTERPRETACIÓN (art. 143.2): "la mayoría del censo electoral" es más de la
mitad del censo (`Mayoria.absoluta`). Se rechaza la mayoría relativa, que no
tiene sentido para una sola magnitud.

INTERPRETACIÓN (art. 145.2): la comunicación de los convenios de gestión y la
autorización de los demás acuerdos tienen el mismo destinatario literal, "las
Cortes Generales"; se registra una sola vez. -/
def vigente : Reglas where
  entidades := [.municipio, .provincia, .comunidadAutonoma]
  atiendeHechoInsular := true
  privilegiosVedados := [.economico, .social]
  igualdadTerritorial := true
  libertades139 := [.circulacionPersonas, .establecimientoPersonas, .circulacionBienes]
  vedaIndirectas := true
  ayuntamiento := [.alcalde, .concejal]
  sufragioConcejales := [.universal, .igual, .libre, .directo, .secreto]
  reservaEleccionConcejales := .leyOrdinaria
  electoresAlcalde := [.concejales, .vecinos]
  reservaConcejoAbierto := .leyOrdinaria
  organoLimites := .cortesGenerales
  normaLimites := .leyOrganica
  exigeRepresentativa := true
  agrupacionesPermitidas := true
  formasInsulares := [.cabildo, .consejo]
  exigeMediosSuficientes := true
  fuentesFundamentales := [.tributosPropios, .participacionEstado,
    .participacionComunidadAutonoma]
  umbralFundamental := (1, 2)
  vias143 := [.provinciasLimitrofes, .territorioInsular, .provinciaHistorica]
  exigeAcuerdoCorporacion := true
  mayoriaMunicipios := .dosTercios
  mayoriaCenso := .absoluta
  plazoIniciativa := meses 6
  plazoReiteracion := anios 5
  organo144 := .cortesGenerales
  norma144 := .leyOrganica
  supuestos144 := [.autorizarUniprovincial, .estatutoNoProvincial, .sustituirIniciativa]
  federacionAdmitida := false
  organoAcuerdos := .cortesGenerales
  integrantes146 := [.miembrosCorporacion, .diputados, .senadores]
  destino146 := .cortesGenerales
  tramitaComoLey := true
  normaInstitucionalBasica := .estatutoAutonomia
  contenido147 := [.denominacion, .territorio, .denominacionInstituciones,
    .organizacionInstituciones, .sedeInstituciones, .competencias, .basesTraspaso]
  reformaSegunEstatuto := true
  organoReforma := .cortesGenerales
  normaReforma := .leyOrganica

/-! ## Principios generales (arts. 137–139) -/

/-- Art. 137: ¿goza esta clase de entidad de autonomía para la gestión de sus
intereses? -/
def Reglas.gozaDeAutonomia (r : Reglas) (e : EntidadTerritorial) : Bool :=
  r.entidades.contains e

/-- Una diferencia entre Estatutos de distintas Comunidades Autónomas, con las
clases de privilegio que implica. -/
structure DiferenciaEstatutaria where
  implica : List ClasePrivilegio
  deriving Repr

/-- Art. 138.2: la diferencia es admisible si no implica ningún privilegio de
las clases vedadas.

INTERPRETACIÓN: si la diferencia "implica" un privilegio es un dato de
entrada; el comprobador no lo deduce del contenido de los Estatutos. -/
def Reglas.diferenciaAdmisible (r : Reglas) (d : DiferenciaEstatutaria) : Bool :=
  !d.implica.any r.privilegiosVedados.contains

/-- Una medida de una autoridad, con las libertades que obstaculiza y si lo
hace directa o indirectamente. -/
structure Medida where
  obstaculiza : List LibertadTerritorial
  directa : Bool
  deriving Repr

/-- Art. 139.2: la medida es admisible si no obstaculiza ninguna de las
libertades protegidas, ni directa ni indirectamente.

INTERPRETACIÓN: "Ninguna autoridad" no distingue entre autoridades estatales,
autonómicas y locales, así que la función no recibe la autoridad. Se rechaza
limitar la prohibición a las autoridades territoriales. -/
def Reglas.medidaAdmisible (r : Reglas) (m : Medida) : Bool :=
  !(m.obstaculiza.any r.libertades139.contains && (m.directa || r.vedaIndirectas))

/-! ## Administración Local (arts. 140–142) -/

/-- El régimen de elección de un Ayuntamiento. -/
structure RegimenMunicipal where
  /-- Notas del sufragio con que los vecinos eligen a los Concejales. -/
  sufragio : List NotaSufragio
  /-- Quién elige al Alcalde. -/
  electorAlcalde : ElectorAlcalde
  deriving Repr

/-- Art. 140: los Concejales se eligen con todas las notas del sufragio y el
Alcalde lo eligen los Concejales o los vecinos.

INTERPRETACIÓN: "por los Concejales o por los vecinos" deja la opción al
legislador y admite cualquiera de las dos. Se rechaza leer un orden de
preferencia entre ellas. -/
def Reglas.regimenMunicipalValido (r : Reglas) (m : RegimenMunicipal) : Bool :=
  r.sufragioConcejales.all m.sufragio.contains && r.electoresAlcalde.contains m.electorAlcalde

/-- Una alteración de los límites provinciales: quién la aprueba y con qué
clase de norma. -/
structure AlteracionLimites where
  organo : Organo
  norma : Norma
  deriving Repr

/-- Art. 141.1: "Cualquier alteración de los límites provinciales habrá de ser
aprobada por las Cortes Generales mediante ley orgánica." -/
def Reglas.alteracionLimitesValida (r : Reglas) (a : AlteracionLimites) : Bool :=
  a.organo == r.organoLimites && a.norma == r.normaLimites

/-- Art. 141.2: a quién se encomienda el gobierno de una provincia. -/
inductive GobiernoProvincial where
  | diputacion
  | otraCorporacion (representativa : Bool)
  deriving DecidableEq, Repr

/-- Art. 141.2: "Diputaciones u otras Corporaciones de carácter
representativo".

INTERPRETACIÓN: "de carácter representativo" se exige a las "otras
Corporaciones"; la Diputación, nombrada expresamente, se admite siempre. Se
rechaza exigir a cada Diputación una comprobación aparte de su carácter
representativo. -/
def Reglas.gobiernoProvincialValido (r : Reglas) : GobiernoProvincial → Bool
  | .diputacion => true
  | .otraCorporacion rep => !r.exigeRepresentativa || rep

/-- Art. 141.3: ¿puede crearse una agrupación de municipios diferente de la
provincia? -/
def Reglas.puedeCrearseAgrupacion (r : Reglas) : Bool := r.agrupacionesPermitidas

/-- Art. 141.4: en los archipiélagos cada isla tiene administración propia en
forma de Cabildo o Consejo.

INTERPRETACIÓN: fuera de los archipiélagos el apartado no impone ni prohíbe
nada, y la función acepta cualquier dato. Se rechaza leerlo como prohibición
de Cabildos o Consejos en islas que no formen archipiélago. -/
def Reglas.administracionInsularValida (r : Reglas) (enArchipielago : Bool)
    (forma : Option FormaInsular) : Bool :=
  !enArchipielago ||
  (match forma with
    | some f => r.formasInsulares.contains f
    | none => false)

/-- Las cuentas de una Hacienda local: ingresos por fuente y coste de las
funciones que la ley atribuye a la Corporación. -/
structure Hacienda where
  ingresos : List (FuenteHacienda × Nat)
  costeFunciones : Nat
  deriving Repr

/-- Total de ingresos. -/
def Hacienda.total (h : Hacienda) : Nat := (h.ingresos.map (·.2)).sum

/-- Ingresos procedentes de las fuentes indicadas. -/
def Hacienda.de (h : Hacienda) (fs : List FuenteHacienda) : Nat :=
  ((h.ingresos.filter (fs.contains ·.1)).map (·.2)).sum

/-- Los ingresos cubren el coste de las funciones atribuidas por la ley. -/
def Hacienda.suficiente (h : Hacienda) : Bool := h.total ≥ h.costeFunciones

/-- Art. 142: "deberán disponer de los medios suficientes para el desempeño de
las funciones que la ley atribuye a las Corporaciones respectivas". Se exige
mientras el texto lo exija.

INTERPRETACIÓN: "medios suficientes" se mide comparando los ingresos con el
coste de las funciones, que es un dato de entrada. Se rechaza dejar la
suficiencia sin evaluar por ser el coste difícil de fijar: quien usa el
comprobador aporta la cifra. -/
def Reglas.mediosSuficientes (r : Reglas) (h : Hacienda) : Bool :=
  !r.exigeMediosSuficientes || h.suficiente

/-- Art. 142: "se nutrirán fundamentalmente de tributos propios y de
participación en los del Estado y de las Comunidades Autónomas".

INTERPRETACIÓN: "fundamentalmente" es de textura abierta y el texto no da
cifra. Se lee como que las tres fuentes, sumadas, superan la fracción
`umbralFundamental` de los ingresos, que en el texto vigente se fija en la
mitad: lo que aporta más que todo lo demás junto es lo fundamental. Se
rechaza la lectura que se conforma con que esas fuentes existan, que vacía el
adverbio, y la que exige que cada una por separado supere a las demás, que el
texto no pide al enumerarlas juntas. La mitad es la lectura mínima del
adverbio y es discutible; por eso el umbral es un dato de `Reglas` que una
enmienda o una lectura más exigente puede cambiar.

INTERPRETACIÓN: una Hacienda sin ingresos no se nutre de nada. Se rechaza
darla por nutrida fundamentalmente de las tres fuentes por vacuidad, y se
comprueba aparte para que el resultado no dependa del umbral. -/
def Reglas.nutridaFundamentalmente (r : Reglas) (h : Hacienda) : Bool :=
  h.total > 0 &&
  r.umbralFundamental.2 * h.de r.fuentesFundamentales > r.umbralFundamental.1 * h.total

/-- Art. 142: la Hacienda local cumple las dos exigencias. -/
def Reglas.haciendaConforme (r : Reglas) (h : Hacienda) : Bool :=
  r.mediosSuficientes h && r.nutridaFundamentalmente h

/-! ## Acceso al autogobierno (art. 143.1) -/

/-- Un territorio que aspira a constituirse en Comunidad Autónoma. -/
structure Territorio where
  /-- Número de provincias que comprende (0 si no está integrado en la
  organización provincial). -/
  provincias : Nat
  /-- Las provincias son limítrofes entre sí. -/
  limitrofes : Bool := false
  /-- Tienen "características históricas, culturales y económicas comunes". -/
  caracteristicasComunes : Bool := false
  /-- Es un territorio insular. -/
  insular : Bool := false
  /-- Tiene "entidad regional histórica". -/
  entidadRegionalHistorica : Bool := false
  /-- Está integrado en la organización provincial (art. 144.b). -/
  integradoEnProvincias : Bool := true
  deriving Repr

/-- Art. 143.1: ¿cumple el territorio las condiciones de esta vía?

INTERPRETACIÓN: "las provincias limítrofes" pide al menos dos provincias; una
sola provincia no es limítrofe consigo misma. Se rechaza admitir por esta vía
a una provincia aislada.

INTERPRETACIÓN: "las provincias con entidad regional histórica" es la vía de
la provincia única: el plural enumera las provincias que están en ese caso,
cada una de las cuales accede por sí sola. Se rechaza leerlo como una segunda
vía para agrupar varias provincias, que ya cubre el primer inciso.

INTERPRETACIÓN: las características "históricas, culturales y económicas" son
acumulativas y se reciben como un solo dato; el comprobador no las aprecia. -/
def Via143.cumple : Via143 → Territorio → Bool
  | .provinciasLimitrofes, t => t.provincias ≥ 2 && t.limitrofes && t.caracteristicasComunes
  | .territorioInsular, t => t.insular
  | .provinciaHistorica, t => t.provincias == 1 && t.entidadRegionalHistorica

/-- Art. 143.1: el territorio puede acceder a su autogobierno por alguna de
las vías. -/
def Reglas.puedeAcceder (r : Reglas) (t : Territorio) : Bool :=
  r.vias143.any (·.cumple t)

/-! ## Iniciativa del proceso autonómico (art. 143.2) -/

/-- El apoyo a la iniciativa en una provincia o isla. -/
structure DatoProvincia where
  /-- Municipios de la provincia o isla. -/
  municipios : Nat
  /-- Municipios que han acordado la iniciativa. -/
  municipiosAFavor : Nat
  /-- Censo electoral de la provincia o isla. -/
  censo : Nat
  /-- Censo electoral de los municipios que han acordado la iniciativa. -/
  censoAFavor : Nat
  /-- Acuerdo de la Diputación o del órgano interinsular correspondiente. -/
  acuerdoCorporacion : Bool
  deriving DecidableEq, Repr

/-- El dato es coherente: no hay más apoyos que municipios ni que censo. -/
abbrev DatoProvincia.coherente (p : DatoProvincia) : Prop :=
  p.municipiosAFavor ≤ p.municipios ∧ p.censoAFavor ≤ p.censo

/-- `aFavor` de `total`, como votación para medirla con una `Mayoria`. -/
def recuento (total aFavor : Nat) : Votacion :=
  { miembros := total, presentes := total, aFavor := aFavor }

/-- Art. 143.2: la provincia o isla reúne los requisitos: acuerdo de su
Diputación u órgano interinsular, y la parte exigida de sus municipios con la
parte exigida de su censo.

INTERPRETACIÓN: "de cada provincia o isla" rige tanto las dos terceras partes
de los municipios como la mayoría del censo, y las dos se cuentan provincia a
provincia. Se rechaza contar los dos tercios sobre el conjunto de municipios
de todas las provincias interesadas, que dejaría a una provincia arrastrar a
otra.

INTERPRETACIÓN: "cuya población represente [...] la mayoría del censo
electoral" se mide con el censo electoral de los municipios que apoyan
(`censoAFavor`), no con su población de derecho. Se rechaza comparar
población total con censo, que son magnitudes distintas. -/
def Reglas.provinciaCumple (r : Reglas) (p : DatoProvincia) : Bool :=
  (!r.exigeAcuerdoCorporacion || p.acuerdoCorporacion) &&
  r.mayoriaMunicipios.alcanzada (recuento p.municipios p.municipiosAFavor) &&
  r.mayoriaCenso.alcanzada (recuento p.censo p.censoAFavor)

/-- Art. 143.2: los requisitos se cumplen en todas las provincias o islas
interesadas.

INTERPRETACIÓN: una iniciativa sin ninguna provincia o isla no cumple nada.
Se rechaza darla por cumplida por vacuidad. -/
def Reglas.requisitos (r : Reglas) (ps : List DatoProvincia) : Bool :=
  !ps.isEmpty && ps.all r.provinciaCumple

/-- Una iniciativa autonómica: apoyos reunidos y meses completos
transcurridos desde el primer acuerdo hasta reunirlos. -/
structure Iniciativa where
  provincias : List DatoProvincia
  mesesCompletos : Nat
  deriving DecidableEq, Repr

/-- Art. 143.2: con `m` meses completos transcurridos desde el primer
acuerdo, se está todavía dentro del plazo.

INTERPRETACIÓN: el plazo se cuenta en meses completos transcurridos desde el
primer acuerdo, y se está en plazo mientras no se hayan completado los seis.
Con esa unidad no se distingue el acuerdo adoptado el último día del plazo
(en plazo, pero con seis meses completos) del adoptado después: se rechaza
admitir `mesesCompletos = 6`, que daría por buenos acuerdos tardíos.

INTERPRETACIÓN: los meses transcurridos se comparan con un plazo expresado en
meses, la unidad del texto. Con el plazo en otra unidad nada está en plazo;
se rechaza comparar la cantidad sin su unidad. -/
def Reglas.enPlazo (r : Reglas) (m : Nat) : Bool :=
  r.plazoIniciativa.unidad == .meses && decide (m < r.plazoIniciativa.cantidad)

/-- Art. 143.2: la iniciativa es válida si reúne los requisitos dentro del
plazo desde el primer acuerdo. -/
def Reglas.iniciativaValida (r : Reglas) (i : Iniciativa) : Bool :=
  r.requisitos i.provincias && r.enPlazo i.mesesCompletos

/-! ## El proceso en el tiempo (arts. 143.2 y 143.3) -/

/-- Fase del proceso de iniciativa en un territorio. El tiempo se lleva
siempre en meses completos. -/
inductive Fase where
  /-- No hay ningún acuerdo. -/
  | sinIniciativa
  /-- Hay un primer acuerdo y han pasado `meses` meses completos. -/
  | abierta (meses : Nat)
  /-- Los requisitos del art. 143.2 se cumplieron en plazo. -/
  | cumplida
  /-- La iniciativa no prosperó, hace `meses` meses completos. -/
  | fracasada (meses : Nat)
  deriving DecidableEq, Repr

/-- Lo que puede ocurrir en el proceso. -/
inductive Evento where
  /-- Una Corporación local adopta un acuerdo; `ps` son los apoyos reunidos
  tras él. -/
  | acuerdo (ps : List DatoProvincia)
  | pasaMes
  | pasaAnio
  deriving Repr

/-- Meses que hace transcurrir un evento: un año son doce meses. -/
def Evento.meses : Evento → Nat
  | .acuerdo _ => 0
  | .pasaMes => 1
  | .pasaAnio => 12

/-- Meses que hace transcurrir una secuencia de eventos. -/
def mesesDe (es : List Evento) : Nat := (es.map Evento.meses).sum

/-- Art. 143.3: el plazo de reiteración en meses, convertido con su unidad.
`none` si está en una unidad que no se mide en meses.

INTERPRETACIÓN: un año son doce meses. Un plazo en días u horas no se
convierte, porque los meses no tienen duración fija; con él la iniciativa
fracasada no llega a ser reiterable. Se rechaza comparar la cantidad sin su
unidad. -/
def Reglas.mesesReiteracion (r : Reglas) : Option Nat :=
  match r.plazoReiteracion.unidad with
  | .meses => some r.plazoReiteracion.cantidad
  | .anios => some (12 * r.plazoReiteracion.cantidad)
  | _ => none

/-- Art. 143.3: con `m` meses completos desde el fracaso, la iniciativa puede
reiterarse. -/
def Reglas.reiterable (r : Reglas) (m : Nat) : Bool :=
  match r.mesesReiteracion with
  | some n => decide (n ≤ m)
  | none => false

/-- Arts. 143.2 y 143.3: pasa un mes. El proceso abierto vence al completarse
el plazo; el fracasado acumula tiempo de espera. -/
def Reglas.pasoMes (r : Reglas) : Fase → Fase
  | .abierta m => if r.enPlazo (m + 1) then .abierta (m + 1) else .fracasada 0
  | .fracasada m => .fracasada (m + 1)
  | f => f

/-- Pasan `k` meses, uno a uno. -/
def Reglas.pasanMeses (r : Reglas) : Nat → Fase → Fase
  | 0, f => f
  | k + 1, f => r.pasanMeses k (r.pasoMes f)

/-- Arts. 143.2 y 143.3: transición del proceso.

INTERPRETACIÓN (art. 143.3): la iniciativa "no prospera" cuando vence el
plazo del art. 143.2 sin reunir los requisitos. Se rechaza extenderlo a los
fracasos posteriores (un proyecto de Estatuto rechazado por las Cortes), que
el art. 143 no regula.

INTERPRETACIÓN (art. 143.3): los cinco años se cuentan desde el vencimiento
del plazo, que es cuando la iniciativa deja de prosperar, y "pasados cinco
años" se cumple al completarse el quinto. Se rechaza contarlos desde el primer
acuerdo.

INTERPRETACIÓN: hay un solo reloj, en meses, para las dos fases que cuentan
tiempo. El paso de un año es el paso de doce meses en cualquier fase: vence
una iniciativa abierta y suma doce meses a la espera de una fracasada. Se
rechaza llevar los meses del art. 143.2 y los años del art. 143.3 en relojes
separados, con los que un año no vencería el plazo de seis meses y sesenta
meses no cumplirían los cinco años. -/
def Reglas.paso (r : Reglas) (f : Fase) : Evento → Fase
  | .pasaMes => r.pasoMes f
  | .pasaAnio => r.pasanMeses 12 f
  | .acuerdo ps =>
    match f with
    | .sinIniciativa => if r.requisitos ps then .cumplida else .abierta 0
    | .abierta m => if r.requisitos ps then .cumplida else .abierta m
    | .fracasada m =>
      if r.reiterable m then (if r.requisitos ps then .cumplida else .abierta 0)
      else .fracasada m
    | .cumplida => .cumplida

/-- El proceso tras una secuencia de eventos. -/
def Reglas.tras (r : Reglas) (f : Fase) (es : List Evento) : Fase := es.foldl r.paso f

/-- Art. 143.3: ¿puede reiterarse la iniciativa en esta fase? -/
def Reglas.puedeReiterarse (r : Reglas) : Fase → Bool
  | .fracasada m => r.reiterable m
  | _ => false

/-! ## Intervención de las Cortes (art. 144) -/

/-- Un acto de los previstos en el art. 144. -/
structure Acto144 where
  supuesto : Supuesto144
  organo : Organo
  norma : Norma
  /-- Se adopta "por motivos de interés nacional". -/
  interesNacional : Bool
  territorio : Territorio
  deriving Repr

/-- Art. 144: el acto es válido si lo adoptan las Cortes Generales por ley
orgánica, por motivos de interés nacional, y el territorio está en el supuesto
invocado.

INTERPRETACIÓN (art. 144.a): "no supere el de una provincia y no reúna las
condiciones del apartado 1 del artículo 143" son dos condiciones acumulativas
del supuesto. Se rechaza leer la segunda como alternativa, que permitiría
usar la letra a) para un territorio que ya puede acceder por el art. 143.

INTERPRETACIÓN: el interés nacional es un dato de entrada; lo aprecian las
Cortes y el comprobador no lo revisa. -/
def Reglas.acto144Valido (r : Reglas) (a : Acto144) : Bool :=
  r.supuestos144.contains a.supuesto && a.organo == r.organo144 &&
  a.norma == r.norma144 && a.interesNacional &&
  (match a.supuesto with
    | .autorizarUniprovincial => a.territorio.provincias ≤ 1 && !r.puedeAcceder a.territorio
    | .estatutoNoProvincial => !a.territorio.integradoEnProvincias
    | .sustituirIniciativa => true)

/-- Arts. 143.2 y 144.c): hay iniciativa si la de las Corporaciones locales es
válida o si las Cortes la sustituyen.

INTERPRETACIÓN (art. 144.c): "la iniciativa de las Corporaciones locales a que
se refiere el apartado 2 del artículo 143" comprende la de las Diputaciones u
órganos interinsulares y la de los municipios, y la sustitución suple las dos.
Se rechaza que solo supla la de los municipios. -/
def Reglas.hayIniciativa (r : Reglas) (i : Iniciativa) (sustitucion : Option Acto144) : Bool :=
  r.iniciativaValida i ||
  (match sustitucion with
    | some a => a.supuesto == .sustituirIniciativa && r.acto144Valido a
    | none => false)

/-! ## Acuerdos entre Comunidades Autónomas (art. 145) -/

/-- Un acuerdo entre Comunidades Autónomas. -/
structure Acuerdo where
  /-- Constituye una federación de Comunidades Autónomas. -/
  federa : Bool := false
  /-- Es un convenio "para la gestión y prestación de servicios propios". -/
  gestionServiciosPropios : Bool
  /-- Los Estatutos prevén el supuesto, y el convenio cumple sus requisitos y
  términos. -/
  previstoEnEstatutos : Bool
  /-- Órgano al que se ha comunicado, si se ha comunicado. -/
  comunicadoA : Option Organo := none
  /-- Órgano que lo ha autorizado, si lo ha sido. -/
  autorizadoPor : Option Organo := none
  deriving Repr

/-- Art. 145.2: el acuerdo es un convenio de gestión y prestación de servicios
propios celebrado en los supuestos que prevén los Estatutos. -/
def Acuerdo.esConvenioEstatutario (a : Acuerdo) : Bool :=
  a.gestionServiciosPropios && a.previstoEnEstatutos

/-- Art. 145: ninguna federación; los convenios de gestión previstos en los
Estatutos se comunican a las Cortes; los demás acuerdos de cooperación
necesitan su autorización.

INTERPRETACIÓN (art. 145.2): "En los demás supuestos" abarca todo acuerdo que
no sea un convenio de gestión previsto en los Estatutos, incluido el convenio
de gestión que los Estatutos no prevén, que queda sujeto a autorización. Se
rechaza tenerlo por prohibido.

INTERPRETACIÓN (art. 145.2): la comunicación a las Cortes es condición del
convenio estatutario; su "carácter y efectos" los fija cada Estatuto y no se
modelan. Se rechaza tener por válido el convenio no comunicado.

INTERPRETACIÓN (art. 145.2): la autorización de las Cortes basta también para
un convenio estatutario, porque autorizar es más que recibir comunicación. Se
rechaza exigir además la comunicación al acuerdo ya autorizado. -/
def Reglas.acuerdoValido (r : Reglas) (a : Acuerdo) : Bool :=
  (!a.federa || r.federacionAdmitida) &&
  (a.autorizadoPor == some r.organoAcuerdos ||
    (a.esConvenioEstatutario && a.comunicadoA == some r.organoAcuerdos))

/-! ## Elaboración del Estatuto (art. 146) -/

/-- El proyecto de Estatuto del art. 146 y cómo se elaboró. -/
structure ProyectoEstatuto where
  /-- Grupos presentes en la asamblea por cada provincia afectada. -/
  asamblea : List (List Integrante146)
  /-- La asamblea incluye a alguien ajeno a los grupos del art. 146. -/
  ajenos : Bool := false
  /-- Órgano al que se eleva. -/
  elevadoA : Organo
  /-- Se tramita como ley. -/
  comoLey : Bool
  deriving Repr

/-- Art. 146: la asamblea reúne, por cada provincia afectada, a los miembros
de la Diputación u órgano interinsular y a los Diputados y Senadores elegidos
en ella, y a nadie más.

INTERPRETACIÓN: "compuesta por" es una enumeración cerrada. Se rechaza admitir
otros miembros. -/
def Reglas.asambleaValida (r : Reglas) (p : ProyectoEstatuto) : Bool :=
  !p.asamblea.isEmpty && !p.ajenos &&
  p.asamblea.all fun grupos => r.integrantes146.all grupos.contains

/-- Art. 146: el proyecto lo elabora la asamblea debida, se eleva a las Cortes
Generales y se tramita como ley.

INTERPRETACIÓN: el art. 146 dice "como ley", sin calificarla. Que esa ley sea
orgánica resulta del art. 81.1, de otro Título, y aquí no se exige. -/
def Reglas.proyectoValido (r : Reglas) (p : ProyectoEstatuto) : Bool :=
  r.asambleaValida p && p.elevadoA == r.destino146 && (!r.tramitaComoLey || p.comoLey)

/-! ## Contenido y reforma del Estatuto (art. 147) -/

/-- Una institución autónoma propia, tal como la regula un Estatuto. -/
structure Institucion where
  denominacion : Option String
  organizada : Bool
  sede : Option String
  deriving Repr

/-- Lo que un Estatuto dice sobre las materias del art. 147.2. -/
structure Estatuto where
  denominacion : Option String := none
  /-- Delimitación del territorio (provincias, islas o municipios). -/
  territorio : List String := []
  instituciones : List Institucion := []
  competencias : List String := []
  basesTraspaso : Bool := false
  deriving Repr

/-- Art. 147.2: ¿tiene el Estatuto este contenido?

INTERPRETACIÓN (art. 147.2.a): se comprueba que hay denominación. Que sea la
"que mejor corresponda a su identidad histórica" no es evaluable.

INTERPRETACIÓN (art. 147.2.c): debe haber al menos una institución propia y
todas han de tener denominación, organización y sede. Se rechaza dar por
cumplida la letra c) con una lista vacía de instituciones.

INTERPRETACIÓN (art. 147.2.d): "Las competencias asumidas" pide al menos una.
Se rechaza admitir un Estatuto que no asume ninguna. Que estén "dentro del
marco establecido en la Constitución" lo comprueban los arts. 148 y 149. -/
def Estatuto.tiene (e : Estatuto) : Contenido147 → Bool
  | .denominacion => e.denominacion.isSome
  | .territorio => !e.territorio.isEmpty
  | .denominacionInstituciones =>
    !e.instituciones.isEmpty && e.instituciones.all (·.denominacion.isSome)
  | .organizacionInstituciones =>
    !e.instituciones.isEmpty && e.instituciones.all (·.organizada)
  | .sedeInstituciones =>
    !e.instituciones.isEmpty && e.instituciones.all (·.sede.isSome)
  | .competencias => !e.competencias.isEmpty
  | .basesTraspaso => e.basesTraspaso

/-- Art. 147.2: contenidos obligatorios que faltan en el Estatuto. -/
def Reglas.faltante (r : Reglas) (e : Estatuto) : List Contenido147 :=
  r.contenido147.filter (!e.tiene ·)

/-- Art. 147.2: el Estatuto tiene todo el contenido obligatorio. -/
def Reglas.estatutoValido (r : Reglas) (e : Estatuto) : Bool := (r.faltante e).isEmpty

/-- Una reforma de un Estatuto. -/
structure ReformaEstatuto where
  /-- Sigue el procedimiento que establece el propio Estatuto. -/
  segunEstatuto : Bool
  /-- Órgano que la aprueba. -/
  aprobadaPor : Organo
  norma : Norma
  deriving Repr

/-- Art. 147.3: la reforma se ajusta al procedimiento del Estatuto y, "en todo
caso", la aprueban las Cortes Generales mediante ley orgánica.

INTERPRETACIÓN: "en todo caso" hace la aprobación por ley orgánica acumulativa
con el procedimiento estatutario. Se rechaza que el Estatuto pueda prever una
reforma sin las Cortes. -/
def Reglas.reformaEstatutoValida (r : Reglas) (x : ReformaEstatuto) : Bool :=
  (!r.reformaSegunEstatuto || x.segunEstatuto) &&
  x.aprobadaPor == r.organoReforma && x.norma == r.normaReforma

/-! ## Consecuencias: principios y Administración Local -/

/-- Las tres clases de entidad gozan de autonomía (art. 137). -/
theorem autonomia_de_todas (e : EntidadTerritorial) : vigente.gozaDeAutonomia e = true := by
  cases e <;> decide

/-- Una diferencia estatutaria que implica un privilegio económico o social
nunca es admisible (art. 138.2). -/
theorem privilegio_inadmisible (d : DiferenciaEstatutaria) (c : ClasePrivilegio)
    (h : c ∈ d.implica) : vigente.diferenciaAdmisible d = false := by
  simp only [Reglas.diferenciaAdmisible, Bool.not_eq_false', List.any_eq_true]
  exact ⟨c, h, by cases c <;> decide⟩

/-- Añadir privilegios a una diferencia inadmisible no la vuelve admisible, con
cualesquiera reglas. -/
theorem diferencia_mono (r : Reglas) (d : DiferenciaEstatutaria) (mas : List ClasePrivilegio)
    (h : r.diferenciaAdmisible d = false) :
    r.diferenciaAdmisible ⟨d.implica ++ mas⟩ = false := by
  simp only [Reglas.diferenciaAdmisible, Bool.not_eq_false', List.any_append,
    Bool.or_eq_true] at *
  exact .inl h

/-- Una medida que obstaculiza cualquiera de las libertades del art. 139.2 es
inadmisible, sea directa o indirecta. -/
theorem obstaculo_inadmisible (m : Medida) (l : LibertadTerritorial)
    (h : l ∈ m.obstaculiza) : vigente.medidaAdmisible m = false := by
  have : m.obstaculiza.any vigente.libertades139.contains = true :=
    List.any_eq_true.mpr ⟨l, h, by cases l <;> decide⟩
  unfold Reglas.medidaAdmisible
  rw [this]
  simp [vigente]

/-- Una medida que no obstaculiza nada es admisible, con cualesquiera reglas. -/
theorem medida_inocua (r : Reglas) (d : Bool) : r.medidaAdmisible ⟨[], d⟩ = true := by
  simp [Reglas.medidaAdmisible]

/-- Un régimen municipal válido elige a los Concejales por sufragio universal,
igual, libre, directo y secreto (art. 140). -/
theorem concejales_cinco_notas (m : RegimenMunicipal) (h : vigente.regimenMunicipalValido m)
    (n : NotaSufragio) : n ∈ m.sufragio := by
  simp only [Reglas.regimenMunicipalValido, Bool.and_eq_true, List.all_eq_true] at h
  have := h.1 n (by cases n <;> decide)
  simpa using this

/-- Los dos modos de elegir al Alcalde son válidos (art. 140). -/
theorem alcalde_dos_modos (e : ElectorAlcalde) :
    vigente.regimenMunicipalValido ⟨vigente.sufragioConcejales, e⟩ = true := by
  cases e <;> decide

/-- Sin sufragio secreto el régimen municipal no es válido. -/
example : vigente.regimenMunicipalValido
    ⟨[.universal, .igual, .libre, .directo], .concejales⟩ = false := by decide

/-- Los límites provinciales solo se alteran por las Cortes Generales mediante
ley orgánica (art. 141.1). -/
theorem limites_por_ley_organica (a : AlteracionLimites)
    (h : vigente.alteracionLimitesValida a) :
    a.organo = .cortesGenerales ∧ a.norma = .leyOrganica := by
  simpa [Reglas.alteracionLimitesValida, vigente] using h

/-- Una ley ordinaria no altera los límites provinciales. -/
example : vigente.alteracionLimitesValida ⟨.cortesGenerales, .leyOrdinaria⟩ = false := by
  decide

/-- Una Corporación no representativa no puede gobernar la provincia
(art. 141.2). -/
theorem gobierno_provincial_representativo (g : GobiernoProvincial)
    (h : vigente.gobiernoProvincialValido g) : g = .diputacion ∨ g = .otraCorporacion true := by
  cases g with
  | diputacion => exact .inl rfl
  | otraCorporacion rep => cases rep <;> simp_all [Reglas.gobiernoProvincialValido, vigente]

/-- En un archipiélago la isla necesita Cabildo o Consejo; sin ninguno, la
administración insular no es válida (art. 141.4). -/
theorem isla_con_cabildo_o_consejo (f : Option FormaInsular) :
    vigente.administracionInsularValida true f = f.isSome := by
  cases f with
  | none => rfl
  | some x => cases x <;> rfl

/-- Una Hacienda local que vive de transferencias ajenas a las tres fuentes
del art. 142 no se nutre fundamentalmente de ellas, aunque sea suficiente. -/
example :
    let h : Hacienda := ⟨[(.tributosPropios, 20), (.participacionEstado, 20), (.otras, 60)], 90⟩
    h.suficiente = true ∧ vigente.nutridaFundamentalmente h = false := by decide

/-- Y una que reúne más de la mitad entre las tres fuentes sí. -/
example : vigente.haciendaConforme
    ⟨[(.tributosPropios, 30), (.participacionEstado, 20),
      (.participacionComunidadAutonoma, 5), (.otras, 45)], 90⟩ = true := by decide

/-- Art. 142: una Hacienda conforme con el texto vigente cubre el coste de sus
funciones y se nutre fundamentalmente de las tres fuentes. -/
theorem hacienda_conforme_suficiente (h : Hacienda) (hc : vigente.haciendaConforme h = true) :
    h.total ≥ h.costeFunciones ∧ vigente.nutridaFundamentalmente h = true := by
  simpa [Reglas.haciendaConforme, Reglas.mediosSuficientes, Hacienda.suficiente, vigente]
    using hc

/-- Art. 142: sin medios suficientes la Hacienda no es conforme, aunque viva
solo de tributos propios; lo sería si el texto dejara de exigirlos. -/
example :
    vigente.haciendaConforme ⟨[(.tributosPropios, 80)], 90⟩ = false ∧
    { vigente with exigeMediosSuficientes := false }.haciendaConforme
      ⟨[(.tributosPropios, 80)], 90⟩ = true := by decide

/-- Art. 142: una Hacienda sin ingresos no se nutre de nada, y la mitad exacta
no es "fundamentalmente". Con un umbral enmendado a dos tercios, el 55 % deja
de bastar. -/
example :
    vigente.nutridaFundamentalmente ⟨[], 0⟩ = false ∧
    vigente.nutridaFundamentalmente ⟨[(.tributosPropios, 0)], 0⟩ = false ∧
    vigente.nutridaFundamentalmente ⟨[(.tributosPropios, 50), (.otras, 50)], 0⟩ = false ∧
    vigente.nutridaFundamentalmente ⟨[(.tributosPropios, 55), (.otras, 45)], 0⟩ = true ∧
    { vigente with umbralFundamental := (2, 3) }.nutridaFundamentalmente
      ⟨[(.tributosPropios, 55), (.otras, 45)], 0⟩ = false := by decide

/-! ## Consecuencias: iniciativa autonómica -/

/-- Más apoyos, mismo total: una mayoría alcanzada sigue alcanzada. -/
theorem recuento_mono (m : Mayoria) (n a a' : Nat) (h : a ≤ a')
    (hm : m.alcanzada (recuento n a) = true) : m.alcanzada (recuento n a') = true := by
  cases m with
  | simple => simp [recuento] at *; omega
  | absoluta => simp [recuento] at *; omega
  | fraccion num den =>
    simp only [recuento, Mayoria.alcanzada_fraccion] at *
    exact Nat.le_trans hm (Nat.mul_le_mul_left _ h)

/-- Art. 143.2: unos requisitos cumplidos lo están en CADA provincia o isla,
con cualesquiera reglas. -/
theorem requisitos_cada_provincia (r : Reglas) (ps : List DatoProvincia)
    (h : r.requisitos ps = true) : ∀ p ∈ ps, r.provinciaCumple p = true := by
  simp only [Reglas.requisitos, Bool.and_eq_true, List.all_eq_true] at h
  exact h.2

/-- Con las reglas vigentes, cada provincia o isla de una iniciativa válida
aporta el acuerdo de su Diputación u órgano interinsular, dos tercios de sus
municipios y más de la mitad de su censo. -/
theorem iniciativa_exige_todo (i : Iniciativa) (h : vigente.iniciativaValida i = true) :
    ∀ p ∈ i.provincias, p.acuerdoCorporacion = true ∧
      3 * p.municipiosAFavor ≥ 2 * p.municipios ∧ 2 * p.censoAFavor > p.censo := by
  intro p hp
  simp only [Reglas.iniciativaValida, Bool.and_eq_true] at h
  have := requisitos_cada_provincia _ _ h.1 p hp
  simpa [Reglas.provinciaCumple, vigente, recuento, and_assoc] using this

/-- Una iniciativa válida se cumplió antes de completarse el plazo, que está
expresado en meses. -/
theorem iniciativa_en_plazo (r : Reglas) (i : Iniciativa) (h : r.iniciativaValida i = true) :
    r.plazoIniciativa.unidad = .meses ∧ i.mesesCompletos < r.plazoIniciativa.cantidad := by
  simp only [Reglas.iniciativaValida, Reglas.enPlazo, Bool.and_eq_true, beq_iff_eq,
    decide_eq_true_eq] at h
  exact h.2

/-- El plazo se compara con su unidad: con el plazo enmendado a seis años, una
iniciativa reunida al tercer mes no está en plazo, porque los meses
transcurridos no se comparan con una cantidad de años. -/
example :
    vigente.iniciativaValida ⟨[⟨90, 60, 1000, 501, true⟩], 3⟩ = true ∧
    { vigente with plazoIniciativa := anios 6 }.iniciativaValida
      ⟨[⟨90, 60, 1000, 501, true⟩], 3⟩ = false := by decide

/-- Basta una provincia que falle para que no haya requisitos cumplidos. -/
theorem una_provincia_bloquea (r : Reglas) (ps qs : List DatoProvincia) (p : DatoProvincia)
    (h : r.provinciaCumple p = false) : r.requisitos (ps ++ p :: qs) = false := by
  simp [Reglas.requisitos, h]

/-- `q` tiene al menos los apoyos de `p`, con los mismos totales. -/
abbrev DatoProvincia.alMenos (q p : DatoProvincia) : Prop :=
  q.municipios = p.municipios ∧ q.censo = p.censo ∧
  p.municipiosAFavor ≤ q.municipiosAFavor ∧ p.censoAFavor ≤ q.censoAFavor ∧
  (p.acuerdoCorporacion = true → q.acuerdoCorporacion = true)

/-- Monotonía en una provincia: más apoyos nunca hacen perder los requisitos,
con cualesquiera reglas. -/
theorem provinciaCumple_mono (r : Reglas) (p q : DatoProvincia) (hq : q.alMenos p)
    (h : r.provinciaCumple p = true) : r.provinciaCumple q = true := by
  obtain ⟨hm, hc, hma, hca, hac⟩ := hq
  simp only [Reglas.provinciaCumple, Bool.and_eq_true, Bool.or_eq_true,
    Bool.not_eq_true'] at *
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · exact h1.elim .inl fun h => .inr (hac h)
  · rw [hm]; exact recuento_mono _ _ _ _ hma h2
  · rw [hc]; exact recuento_mono _ _ _ _ hca h3

/-- Monotonía de la iniciativa: si los apoyos crecen en todas las provincias,
los requisitos cumplidos siguen cumplidos. -/
theorem requisitos_mono (r : Reglas) (ps : List DatoProvincia)
    (f : DatoProvincia → DatoProvincia) (hf : ∀ p, (f p).alMenos p)
    (h : r.requisitos ps = true) : r.requisitos (ps.map f) = true := by
  simp only [Reglas.requisitos, Bool.and_eq_true, List.all_eq_true, List.isEmpty_map,
    List.mem_map] at *
  refine ⟨h.1, ?_⟩
  rintro _ ⟨p, hp, rfl⟩
  exact provinciaCumple_mono r p (f p) (hf p) (h.2 p hp)

/-- Con todos los municipios y el acuerdo de la Diputación, una provincia con
censo cumple los requisitos vigentes. -/
theorem unanimidad_cumple (n c : Nat) (hc : c > 0) :
    vigente.provinciaCumple ⟨n, n, c, c, true⟩ = true := by
  simp [Reglas.provinciaCumple, vigente, recuento]; omega

/-- Dos tercios de los municipios no bastan si su censo no pasa de la mitad:
municipios pequeños no arrastran a la capital. -/
example : vigente.provinciaCumple ⟨90, 80, 1000, 500, true⟩ = false := by decide

/-- Ni basta la mayoría del censo sin dos tercios de los municipios. -/
example : vigente.provinciaCumple ⟨90, 59, 1000, 900, true⟩ = false := by decide

/-- Ni las dos cosas sin el acuerdo de la Diputación. -/
example : vigente.provinciaCumple ⟨90, 60, 1000, 501, false⟩ = false := by decide

/-- Los umbrales exactos: 60 de 90 municipios y 501 de 1000 electores. -/
example : vigente.provinciaCumple ⟨90, 60, 1000, 501, true⟩ = true := by decide

/-- Una iniciativa con una provincia conforme y otra no, no es válida; y la
misma iniciativa reunida al sexto mes completo llega tarde. -/
example :
    vigente.iniciativaValida ⟨[⟨90, 60, 1000, 501, true⟩, ⟨50, 20, 800, 700, true⟩], 3⟩ = false ∧
    vigente.iniciativaValida ⟨[⟨90, 60, 1000, 501, true⟩], 5⟩ = true ∧
    vigente.iniciativaValida ⟨[⟨90, 60, 1000, 501, true⟩], 6⟩ = false := by decide

/-! ## Consecuencias: el proceso en el tiempo -/

/-- El proceso fracasado acumula los meses que pasan. -/
theorem pasanMeses_fracasada (r : Reglas) (k m : Nat) :
    r.pasanMeses k (.fracasada m) = .fracasada (m + k) := by
  induction k generalizing m with
  | zero => rfl
  | succ k ih =>
    simp only [Reglas.pasanMeses, Reglas.pasoMes]
    rw [ih]; congr 1; omega

/-- El paso del tiempo no altera una iniciativa cumplida. -/
theorem pasanMeses_cumplida (r : Reglas) (k : Nat) : r.pasanMeses k .cumplida = .cumplida := by
  induction k with
  | zero => rfl
  | succ k ih => simpa [Reglas.pasanMeses, Reglas.pasoMes] using ih

/-- `k` eventos `pasaMes` son el paso de `k` meses. -/
theorem tras_meses (r : Reglas) (f : Fase) (k : Nat) :
    r.tras f (List.replicate k .pasaMes) = r.pasanMeses k f := by
  induction k generalizing f with
  | zero => rfl
  | succ k ih =>
    simp only [Reglas.tras, List.replicate_succ, List.foldl_cons, Reglas.paso,
      Reglas.pasanMeses]
    exact ih _

/-- Un solo reloj: el paso de un año es el de doce meses, en cualquier fase y
con cualesquiera reglas. -/
theorem anio_doce_meses (r : Reglas) (f : Fase) :
    r.paso f .pasaAnio = r.tras f (List.replicate 12 .pasaMes) := by
  rw [tras_meses]; rfl

/-- Si con más meses la iniciativa aún no es reiterable, con menos tampoco. -/
theorem reiterable_mono (r : Reglas) {a b : Nat} (h : a ≤ b)
    (hb : r.reiterable b = false) : r.reiterable a = false := by
  unfold Reglas.reiterable at hb ⊢
  cases hn : r.mesesReiteracion with
  | none => rfl
  | some n =>
    rw [hn] at hb
    simp only [decide_eq_false_iff_not] at hb ⊢
    omega

/-- Art. 143.3: tras un fracaso, mientras no se complete el plazo de
reiteración el proceso sigue fracasado, ocurra lo que ocurra: ningún acuerdo
lo reabre. El tiempo se cuenta en meses, vengan como meses o como años. Vale
con cualesquiera reglas. -/
theorem fracaso_bloquea (r : Reglas) (es : List Evento) (m : Nat)
    (h : r.reiterable (m + mesesDe es) = false) :
    r.tras (.fracasada m) es = .fracasada (m + mesesDe es) := by
  induction es generalizing m with
  | nil => simp [Reglas.tras, mesesDe]
  | cons e es ih =>
    have hd : mesesDe (e :: es) = e.meses + mesesDe es := by simp [mesesDe]
    rw [hd] at h ⊢
    cases e with
    | acuerdo ps =>
      simp only [Evento.meses, Nat.zero_add] at h ⊢
      have hm : r.reiterable m = false := reiterable_mono r (Nat.le_add_right _ _) h
      have := ih m h
      simp only [Reglas.tras, List.foldl_cons, Reglas.paso, hm, Bool.false_eq_true,
        ↓reduceIte] at this ⊢
      exact this
    | pasaMes =>
      have := ih (m + 1) (by rw [Nat.add_assoc]; exact h)
      simp only [Reglas.tras, List.foldl_cons, Reglas.paso, Reglas.pasoMes,
        Evento.meses] at this ⊢
      rw [this, Nat.add_assoc]
    | pasaAnio =>
      have := ih (m + 12) (by rw [Nat.add_assoc]; exact h)
      simp only [Reglas.tras, List.foldl_cons, Reglas.paso, pasanMeses_fracasada,
        Evento.meses] at this ⊢
      rw [this, Nat.add_assoc]

/-- Con las reglas vigentes, un fracaso bloquea la iniciativa cinco años:
mientras los eventos sumen menos de sesenta meses, la fase sigue siendo
`fracasada`, haya los acuerdos que haya. -/
theorem fracaso_bloquea_cinco_anios (es : List Evento) (h : mesesDe es < 60) :
    vigente.tras (.fracasada 0) es = .fracasada (mesesDe es) := by
  have := fracaso_bloquea vigente es 0
    (by simp [Reglas.reiterable, Reglas.mesesReiteracion, vigente]; omega)
  simpa using this

/-- Pasados los cinco años, un acuerdo reabre el proceso. -/
example : vigente.tras (.fracasada 0)
    [.pasaAnio, .pasaAnio, .pasaAnio, .pasaAnio, .pasaAnio, .acuerdo []] = .abierta 0 := by
  decide

/-- Y a los cuatro años no. -/
example : vigente.tras (.fracasada 0)
    [.pasaAnio, .pasaAnio, .pasaAnio, .pasaAnio, .acuerdo []] = .fracasada 48 := by decide

/-- Los cinco años se cumplen igual contados mes a mes: sesenta meses reabren
el proceso y cincuenta y nueve no. -/
example :
    vigente.tras (.fracasada 0) (List.replicate 60 .pasaMes ++ [.acuerdo []]) = .abierta 0 ∧
    vigente.tras (.fracasada 0) (List.replicate 59 .pasaMes ++ [.acuerdo []])
      = .fracasada 59 := by decide

/-- El paso de un año vence la iniciativa abierta: el plazo de seis meses se
agota a mitad de año y quedan seis meses de espera corridos. -/
example :
    vigente.paso (.abierta 0) .pasaAnio = .fracasada 6 ∧
    vigente.tras (.abierta 0) [.pasaAnio, .acuerdo [⟨90, 60, 1000, 501, true⟩]]
      = .fracasada 6 := by decide

/-- Una iniciativa cumplida ya no se pierde: `cumplida` es estado final. -/
theorem cumplida_final (r : Reglas) (es : List Evento) : r.tras .cumplida es = .cumplida := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    cases e <;>
      simpa [Reglas.tras, Reglas.paso, Reglas.pasoMes, pasanMeses_cumplida] using ih

/-- El paso de los meses suma espera a un proceso fracasado y no lo saca de
esa fase. -/
theorem fracasada_meses (r : Reglas) (m k : Nat) :
    r.tras (.fracasada m) (List.replicate k .pasaMes) = .fracasada (m + k) := by
  rw [tras_meses, pasanMeses_fracasada]

/-- Quien está en plazo con más meses lo estaba con menos. -/
theorem enPlazo_mono (r : Reglas) {a b : Nat} (h : a ≤ b) (hb : r.enPlazo b = true) :
    r.enPlazo a = true := by
  simp only [Reglas.enPlazo, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hb ⊢
  exact ⟨hb.1, by omega⟩

/-- Art. 143.2: el proceso abierto no queda pendiente sin término. Si no se
reúnen los requisitos, pasados los meses que agotan el plazo la iniciativa
está fracasada. Vale con cualesquiera reglas. -/
theorem abierta_vence (r : Reglas) (k m : Nat) (hk : k ≥ 1)
    (h : r.enPlazo (m + k) = false) :
    ∃ a, r.tras (.abierta m) (List.replicate k .pasaMes) = .fracasada a := by
  rw [tras_meses]
  induction k generalizing m with
  | zero => omega
  | succ k ih =>
    simp only [Reglas.pasanMeses, Reglas.pasoMes]
    split
    · rename_i h1
      cases k with
      | zero => simp [h1] at h
      | succ k =>
        exact ih (m + 1) (by omega) (by rw [Nat.add_assoc, Nat.add_comm 1]; exact h)
    · exact ⟨0 + k, pasanMeses_fracasada r k 0⟩

/-- Mientras el plazo no vence, el proceso sigue abierto. -/
theorem abierta_en_plazo (r : Reglas) (k m : Nat) (h : r.enPlazo (m + k) = true) :
    r.tras (.abierta m) (List.replicate k .pasaMes) = .abierta (m + k) := by
  rw [tras_meses]
  induction k generalizing m with
  | zero => rfl
  | succ k ih =>
    have h1 : r.enPlazo (m + 1) = true := enPlazo_mono r (by omega) h
    simp only [Reglas.pasanMeses, Reglas.pasoMes, h1, ↓reduceIte]
    rw [ih (m + 1) (by rw [Nat.add_assoc, Nat.add_comm 1]; exact h)]
    congr 1; omega

/-- Un acuerdo que reúne los requisitos con el proceso abierto lo cumple. -/
theorem acuerdo_cumple (r : Reglas) (m : Nat) (ps : List DatoProvincia)
    (h : r.requisitos ps = true) : r.paso (.abierta m) (.acuerdo ps) = .cumplida := by
  simp [Reglas.paso, h]

/-- El recorrido completo: primer acuerdo insuficiente, cinco meses, y un
acuerdo que reúne los requisitos antes de completarse el sexto. Con un mes
más, fracasa. -/
example :
    vigente.tras .sinIniciativa
      [.acuerdo [⟨90, 1, 1000, 10, false⟩], .pasaMes, .pasaMes, .pasaMes, .pasaMes, .pasaMes,
        .acuerdo [⟨90, 60, 1000, 501, true⟩]] = .cumplida ∧
    vigente.tras .sinIniciativa
      [.acuerdo [⟨90, 1, 1000, 10, false⟩], .pasaMes, .pasaMes, .pasaMes, .pasaMes, .pasaMes,
        .pasaMes, .acuerdo [⟨90, 60, 1000, 501, true⟩]] = .fracasada 0 := by decide

/-! ## Consecuencias: arts. 143.1 y 144 -/

/-- Arts. 143.1 y 144.a): las dos puertas se excluyen. Un territorio que las
Cortes pueden autorizar por la letra a) no puede acceder por el art. 143.1,
con cualesquiera reglas. -/
theorem via144a_excluye_143 (r : Reglas) (a : Acto144)
    (hs : a.supuesto = .autorizarUniprovincial) (h : r.acto144Valido a = true) :
    r.puedeAcceder a.territorio = false ∧ a.territorio.provincias ≤ 1 := by
  simp only [Reglas.acto144Valido, hs, Bool.and_eq_true, Bool.not_eq_true',
    decide_eq_true_eq] at h
  exact ⟨h.2.2, h.2.1⟩

/-- Todo acto válido del art. 144 es una ley orgánica de las Cortes Generales
adoptada por motivos de interés nacional. -/
theorem acto144_ley_organica (a : Acto144) (h : vigente.acto144Valido a = true) :
    a.organo = .cortesGenerales ∧ a.norma = .leyOrganica ∧ a.interesNacional = true := by
  simp only [Reglas.acto144Valido, vigente, Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨h.1.1.1.2, h.1.1.2, h.1.2⟩

/-- Art. 144.c): la sustitución suple toda la iniciativa local, incluso sin
ningún apoyo. -/
example :
    vigente.hayIniciativa ⟨[], 0⟩
      (some ⟨.sustituirIniciativa, .cortesGenerales, .leyOrganica, true, { provincias := 1 }⟩)
      = true ∧
    vigente.hayIniciativa ⟨[], 0⟩ none = false := by decide

/-- Una ley ordinaria no sustituye la iniciativa. -/
example : vigente.hayIniciativa ⟨[], 0⟩
    (some ⟨.sustituirIniciativa, .cortesGenerales, .leyOrdinaria, true, { provincias := 1 }⟩)
    = false := by decide

/-- Sin sustitución, hay iniciativa exactamente cuando la local es válida. -/
theorem hayIniciativa_sin_sustitucion (r : Reglas) (i : Iniciativa) :
    r.hayIniciativa i none = r.iniciativaValida i := by
  simp [Reglas.hayIniciativa]

/-- Una provincia sola sin entidad regional histórica no accede por el
art. 143.1, pero las Cortes pueden autorizarla por el 144.a); si la tiene,
accede por el 143.1 y la letra a) no se le aplica. -/
example :
    vigente.puedeAcceder { provincias := 1 } = false ∧
    vigente.acto144Valido ⟨.autorizarUniprovincial, .cortesGenerales, .leyOrganica, true,
      { provincias := 1 }⟩ = true ∧
    vigente.puedeAcceder { provincias := 1, entidadRegionalHistorica := true } = true ∧
    vigente.acto144Valido ⟨.autorizarUniprovincial, .cortesGenerales, .leyOrganica, true,
      { provincias := 1, entidadRegionalHistorica := true }⟩ = false := by decide

/-- Art. 144.b): solo para territorios no integrados en la organización
provincial. -/
example :
    vigente.acto144Valido ⟨.estatutoNoProvincial, .cortesGenerales, .leyOrganica, true,
      { provincias := 0, integradoEnProvincias := false }⟩ = true ∧
    vigente.acto144Valido ⟨.estatutoNoProvincial, .cortesGenerales, .leyOrganica, true,
      { provincias := 1 }⟩ = false := by decide

/-! ## Consecuencias: arts. 145–147 -/

/-- Art. 145.1: ningún acuerdo que federe Comunidades Autónomas es válido, ni
con autorización de las Cortes. -/
theorem federacion_nunca (a : Acuerdo) (h : a.federa = true) :
    vigente.acuerdoValido a = false := by
  simp [Reglas.acuerdoValido, vigente, h]

/-- Art. 145.2: un acuerdo válido o está autorizado por las Cortes o es un
convenio estatutario de gestión comunicado a ellas. -/
theorem acuerdo_cortes (a : Acuerdo) (h : vigente.acuerdoValido a = true) :
    a.autorizadoPor = some .cortesGenerales ∨
    (a.gestionServiciosPropios = true ∧ a.previstoEnEstatutos = true ∧
      a.comunicadoA = some .cortesGenerales) := by
  simp only [Reglas.acuerdoValido, vigente, Acuerdo.esConvenioEstatutario, Bool.and_eq_true,
    Bool.or_eq_true, beq_iff_eq] at h
  rcases h.2 with h | h
  · exact .inl h
  · exact .inr ⟨h.1.1, h.1.2, h.2⟩

/-- Art. 145.2: un acuerdo de cooperación que no es convenio estatutario de
gestión no vale sin autorización, por mucho que se comunique. -/
theorem cooperacion_exige_autorizacion (r : Reglas) (a : Acuerdo)
    (hc : a.esConvenioEstatutario = false) (h : r.acuerdoValido a = true) :
    a.autorizadoPor = some r.organoAcuerdos := by
  simp only [Reglas.acuerdoValido, hc, Bool.false_and, Bool.or_false, Bool.and_eq_true,
    beq_iff_eq] at h
  exact h.2

/-- La comunicación basta para el convenio de gestión previsto en los
Estatutos, y no para el que los Estatutos no prevén. -/
example :
    vigente.acuerdoValido
      { gestionServiciosPropios := true, previstoEnEstatutos := true
        comunicadoA := some .cortesGenerales } = true ∧
    vigente.acuerdoValido
      { gestionServiciosPropios := true, previstoEnEstatutos := false
        comunicadoA := some .cortesGenerales } = false ∧
    vigente.acuerdoValido
      { gestionServiciosPropios := false, previstoEnEstatutos := false
        autorizadoPor := some .cortesGenerales } = true := by decide

/-- Art. 146: en un proyecto válido cada provincia afectada aporta los tres
grupos, y el proyecto va a las Cortes Generales para tramitarse como ley. -/
theorem proyecto_tres_grupos (p : ProyectoEstatuto) (h : vigente.proyectoValido p = true) :
    (∀ g ∈ p.asamblea, ∀ i : Integrante146, i ∈ g) ∧
    p.ajenos = false ∧ p.elevadoA = .cortesGenerales ∧ p.comoLey = true := by
  simp only [Reglas.proyectoValido, Reglas.asambleaValida, vigente, Bool.and_eq_true,
    List.all_eq_true, Bool.not_eq_true', beq_iff_eq, Bool.not_true, Bool.or_eq_true] at h
  refine ⟨fun g hg i => ?_, h.1.1.1.2, h.1.2, by simpa using h.2⟩
  have := h.1.1.2 g hg i (by cases i <;> decide)
  simpa using this

/-- Una asamblea sin los Senadores de una provincia no elabora un proyecto
válido. -/
example : vigente.proyectoValido
    { asamblea := [[.miembrosCorporacion, .diputados, .senadores],
        [.miembrosCorporacion, .diputados]]
      elevadoA := .cortesGenerales, comoLey := true } = false := by decide

/-- Art. 147.2: un Estatuto es válido exactamente cuando tiene cada contenido
obligatorio, con cualesquiera reglas. -/
theorem estatutoValido_iff (r : Reglas) (e : Estatuto) :
    r.estatutoValido e = true ↔ ∀ c ∈ r.contenido147, e.tiene c = true := by
  simp [Reglas.estatutoValido, Reglas.faltante, List.filter_eq_nil_iff]

/-- Con el contenido vigente, un Estatuto válido tiene denominación,
territorio, alguna institución propia y alguna competencia. -/
theorem estatuto_minimo (e : Estatuto) (h : vigente.estatutoValido e = true) :
    e.denominacion.isSome = true ∧ e.territorio ≠ [] ∧ e.instituciones ≠ [] ∧
    e.competencias ≠ [] ∧ e.basesTraspaso = true := by
  rw [estatutoValido_iff] at h
  have h1 := h .denominacion (by decide)
  have h2 := h .territorio (by decide)
  have h3 := h .organizacionInstituciones (by decide)
  have h4 := h .competencias (by decide)
  have h5 := h .basesTraspaso (by decide)
  simp only [Estatuto.tiene, Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff]
    at h1 h2 h3 h4 h5
  exact ⟨h1, h2, h3.1, h4, h5⟩

/-- Exigir menos contenido nunca invalida un Estatuto válido. -/
theorem estatutoValido_mono (r : Reglas) (e : Estatuto) (cs : List Contenido147)
    (hsub : ∀ c ∈ cs, c ∈ r.contenido147) (h : r.estatutoValido e = true) :
    { r with contenido147 := cs }.estatutoValido e = true := by
  rw [estatutoValido_iff] at *
  exact fun c hc => h c (hsub c hc)

/-- El Estatuto vacío no es válido, y le falta todo. -/
example : vigente.estatutoValido {} = false ∧
    vigente.faltante {} = vigente.contenido147 := by decide

/-- Un Estatuto completo, y el mismo sin sede para una institución. -/
example :
    vigente.estatutoValido
      { denominacion := some "Comunidad", territorio := ["Provincia"]
        instituciones := [⟨some "Asamblea", true, some "Capital"⟩]
        competencias := ["art. 148.1.1.ª"], basesTraspaso := true } = true ∧
    vigente.faltante
      { denominacion := some "Comunidad", territorio := ["Provincia"]
        instituciones := [⟨some "Asamblea", true, none⟩]
        competencias := ["art. 148.1.1.ª"], basesTraspaso := true } = [.sedeInstituciones] := by
  decide

/-- Art. 147.3: ninguna reforma de Estatuto vale sin seguir el procedimiento
del propio Estatuto ni sin ley orgánica de las Cortes Generales. -/
theorem reforma_estatuto_ley_organica (x : ReformaEstatuto)
    (h : vigente.reformaEstatutoValida x = true) :
    x.segunEstatuto = true ∧ x.aprobadaPor = .cortesGenerales ∧ x.norma = .leyOrganica := by
  simpa [Reglas.reformaEstatutoValida, vigente, and_assoc] using h

/-! ## Invariantes -/

/-- Propiedades de los arts. 137–147 que el comprobador vigila ante una
enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "entidades_locales_autonomas"
    descripcion := "Municipios y provincias gozan de autonomía; las Comunidades Autónomas, cuando se constituyan."
    articulos := [art 137, art 140, art 141 1]
    vale := fun r => r.gozaDeAutonomia .municipio && r.gozaDeAutonomia .provincia &&
      r.gozaDeAutonomia .comunidadAutonoma },
  { nombre := "sin_privilegios_estatutarios"
    descripcion := "Ninguna diferencia entre Estatutos puede implicar privilegios económicos ni sociales."
    articulos := [art 138 2]
    vale := fun r => !r.diferenciaAdmisible ⟨[.economico]⟩ &&
      !r.diferenciaAdmisible ⟨[.social]⟩ && r.diferenciaAdmisible ⟨[]⟩ },
  { nombre := "libre_circulacion"
    descripcion := "Ninguna medida, directa o indirecta, obstaculiza la circulación de personas y bienes ni el establecimiento."
    articulos := [art 139 2]
    vale := fun r => [LibertadTerritorial.circulacionPersonas, .establecimientoPersonas,
      .circulacionBienes].all fun l =>
        !r.medidaAdmisible ⟨[l], true⟩ && !r.medidaAdmisible ⟨[l], false⟩ },
  { nombre := "sufragio_municipal"
    descripcion := "Los Concejales se eligen por sufragio universal, igual, libre, directo y secreto, y hay quien elija al Alcalde."
    articulos := [art 140]
    vale := fun r => [NotaSufragio.universal, .igual, .libre, .directo, .secreto].all
        r.sufragioConcejales.contains &&
      !r.electoresAlcalde.isEmpty && r.ayuntamiento.contains .alcalde &&
      r.ayuntamiento.contains .concejal },
  { nombre := "reservas_de_ley_organica"
    descripcion := "Límites provinciales, actos del art. 144 y reforma de Estatutos corresponden a las Cortes Generales por ley orgánica."
    articulos := [art 141 1, art 144, art 147 3]
    vale := fun r => r.organoLimites == .cortesGenerales && r.normaLimites == .leyOrganica &&
      r.organo144 == .cortesGenerales && r.norma144 == .leyOrganica &&
      r.organoReforma == .cortesGenerales && r.normaReforma == .leyOrganica },
  { nombre := "islas_con_administracion_propia"
    descripcion := "En los archipiélagos hay al menos una forma de administración insular y sin ella la isla no cumple."
    articulos := [art 141 4]
    vale := fun r => !r.formasInsulares.isEmpty && !r.administracionInsularValida true none },
  { nombre := "hacienda_local_con_fuentes"
    descripcion := "Las Haciendas locales tienen fuentes fundamentales; una Hacienda suficiente que solo vive de ellas es conforme, y no lo es la insuficiente ni la que no tiene ingresos."
    articulos := [art 142]
    vale := fun r => r.exigeMediosSuficientes && !r.fuentesFundamentales.isEmpty &&
      !r.haciendaConforme ⟨[], 0⟩ &&
      r.fuentesFundamentales.all fun f =>
        r.haciendaConforme ⟨[(f, 1)], 1⟩ && !r.haciendaConforme ⟨[(f, 1)], 2⟩ },
  { nombre := "acceso_no_vacio"
    descripcion := "Hay alguna vía de acceso a la autonomía y un territorio sin ninguna cualidad no accede."
    articulos := [art 143 1]
    vale := fun r => !r.vias143.isEmpty && !r.puedeAcceder { provincias := 1 } },
  { nombre := "iniciativa_alcanzable"
    descripcion := "Las partes exigidas de municipios y censo son alcanzables: el apoyo unánime cumple y el apoyo nulo no."
    articulos := [art 143 2]
    vale := fun r => r.mayoriaMunicipios.alcanzable 3 && r.mayoriaCenso.alcanzable 3 &&
      r.requisitos [⟨3, 3, 3, 3, true⟩] && !r.requisitos [⟨3, 0, 3, 0, true⟩] &&
      !r.requisitos [] },
  { nombre := "iniciativa_en_cada_provincia"
    descripcion := "Una provincia sin apoyos ni acuerdo de su Diputación impide la iniciativa aunque las demás sean unánimes."
    articulos := [art 143 2]
    vale := fun r => !r.requisitos [⟨3, 3, 3, 3, true⟩, ⟨3, 0, 3, 0, false⟩] &&
      !r.requisitos [⟨3, 3, 3, 3, false⟩] },
  { nombre := "censo_mas_de_la_mitad"
    descripcion := "Los municipios que apoyan deben representar más de la mitad del censo: la mitad exacta no basta."
    articulos := [art 143 2]
    vale := fun r => !r.provinciaCumple ⟨4, 4, 4, 2, true⟩ },
  { nombre := "plazos_iniciativa"
    descripcion := "El plazo de la iniciativa es positivo y en meses, y el veto de reiteración, en años, es más largo que él."
    articulos := [art 143 2, art 143 3]
    vale := fun r => r.plazoIniciativa.unidad == .meses && r.plazoIniciativa.cantidad > 0 &&
      r.plazoReiteracion.unidad == .anios &&
      12 * r.plazoReiteracion.cantidad > r.plazoIniciativa.cantidad },
  { nombre := "fracaso_bloquea"
    descripcion := "La iniciativa fracasada no puede reiterarse de inmediato, y sí cuando se completa el plazo de reiteración."
    articulos := [art 143 3]
    vale := fun r => !r.puedeReiterarse (.fracasada 0) &&
      r.paso (.fracasada 0) (.acuerdo [⟨3, 3, 3, 3, true⟩]) == .fracasada 0 &&
      r.puedeReiterarse (.fracasada (12 * r.plazoReiteracion.cantidad)) },
  { nombre := "art144_subsidiario"
    descripcion := "La letra a) del art. 144 no alcanza a quien ya puede acceder por el art. 143.1, y la letra c) suple la iniciativa local."
    articulos := [art 143 1, art 143 2, art 144]
    vale := fun r =>
      !r.acto144Valido ⟨.autorizarUniprovincial, r.organo144, r.norma144, true,
        { provincias := 1, entidadRegionalHistorica := true }⟩ &&
      r.hayIniciativa ⟨[], 0⟩
        (some ⟨.sustituirIniciativa, r.organo144, r.norma144, true, { provincias := 1 }⟩) },
  { nombre := "sin_federacion"
    descripcion := "No se admite la federación de Comunidades Autónomas, ni autorizada por las Cortes."
    articulos := [art 145 1, art 145 2]
    vale := fun r => !r.acuerdoValido
      { federa := true, gestionServiciosPropios := true, previstoEnEstatutos := true
        comunicadoA := some r.organoAcuerdos, autorizadoPor := some r.organoAcuerdos } },
  { nombre := "cooperacion_controlada"
    descripcion := "Un acuerdo entre Comunidades Autónomas ni comunicado ni autorizado no es válido, y las Cortes son quienes controlan."
    articulos := [art 145 2]
    vale := fun r => r.organoAcuerdos == .cortesGenerales &&
      !r.acuerdoValido { gestionServiciosPropios := true, previstoEnEstatutos := true } },
  { nombre := "asamblea_del_146"
    descripcion := "La asamblea que elabora el Estatuto reúne a Diputación, Diputados y Senadores, y el proyecto va a las Cortes como ley."
    articulos := [art 146]
    vale := fun r => [Integrante146.miembrosCorporacion, .diputados, .senadores].all
        r.integrantes146.contains &&
      r.destino146 == .cortesGenerales && r.tramitaComoLey },
  { nombre := "contenido_minimo_estatuto"
    descripcion := "El contenido obligatorio de los Estatutos no es vacío: exige denominación, territorio, instituciones y competencias, y el Estatuto vacío no vale."
    articulos := [art 147 2]
    vale := fun r => !r.contenido147.isEmpty && !r.estatutoValido {} &&
      [Contenido147.denominacion, .territorio, .denominacionInstituciones,
        .competencias].all r.contenido147.contains },
  { nombre := "estatuto_norma_basica"
    descripcion := "El Estatuto es la norma institucional básica y su reforma sigue su propio procedimiento."
    articulos := [art 147 1, art 147 3]
    vale := fun r => r.normaInstitucionalBasica == .estatutoAutonomia &&
      r.reformaSegunEstatuto }
]

/-- El texto vigente cumple todos los invariantes de los arts. 137–147. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 137, .formalizado [``Reglas.entidades, ``Reglas.gozaDeAutonomia]⟩,
  ⟨art 138 1, .declarativo
    "Garantía estatal de la solidaridad y del equilibrio económico entre territorios: principio de textura abierta. Se registra la atención al hecho insular."
    [``Reglas.atiendeHechoInsular]⟩,
  ⟨art 138 2, .formalizado [``Reglas.privilegiosVedados, ``Reglas.diferenciaAdmisible]⟩,
  ⟨art 139 1, .declarativo
    "Igualdad de derechos y obligaciones en todo el territorio: principio sin procedimiento ni umbral evaluable."
    [``Reglas.igualdadTerritorial]⟩,
  ⟨art 139 2, .formalizado [``Reglas.libertades139, ``Reglas.medidaAdmisible]⟩,
  ⟨art 140, .formalizado [``Reglas.ayuntamiento, ``Reglas.regimenMunicipalValido,
    ``Reglas.reservaEleccionConcejales, ``Reglas.reservaConcejoAbierto]⟩,
  ⟨art 141 1, .formalizado [``Reglas.alteracionLimitesValida]⟩,
  ⟨art 141 2, .formalizado [``Reglas.gobiernoProvincialValido]⟩,
  ⟨art 141 3, .formalizado [``Reglas.puedeCrearseAgrupacion]⟩,
  ⟨art 141 4, .formalizado [``Reglas.administracionInsularValida]⟩,
  ⟨art 142, .formalizado [``Reglas.exigeMediosSuficientes, ``Reglas.mediosSuficientes,
    ``Reglas.umbralFundamental, ``Reglas.nutridaFundamentalmente,
    ``Reglas.haciendaConforme]⟩,
  ⟨art 143 1, .formalizado [``Via143.cumple, ``Reglas.puedeAcceder]⟩,
  ⟨art 143 2, .formalizado [``Reglas.provinciaCumple, ``Reglas.requisitos,
    ``Reglas.enPlazo, ``Reglas.iniciativaValida, ``Reglas.pasoMes, ``Reglas.paso]⟩,
  ⟨art 143 3, .formalizado [``Reglas.mesesReiteracion, ``Reglas.reiterable, ``Reglas.paso,
    ``Reglas.puedeReiterarse]⟩,
  ⟨art 144, .formalizado [``Reglas.acto144Valido, ``Reglas.hayIniciativa]⟩,
  ⟨art 145 1, .formalizado [``Reglas.federacionAdmitida, ``Reglas.acuerdoValido]⟩,
  ⟨art 145 2, .formalizado [``Acuerdo.esConvenioEstatutario, ``Reglas.acuerdoValido]⟩,
  ⟨art 146, .formalizado [``Reglas.asambleaValida, ``Reglas.proyectoValido]⟩,
  ⟨art 147 1, .declarativo
    "Reconocimiento y amparo estatal del Estatuto como parte del ordenamiento: sin contenido evaluable. Se registra qué norma es la institucional básica."
    [``Reglas.normaInstitucionalBasica]⟩,
  ⟨art 147 2, .formalizado [``Estatuto.tiene, ``Reglas.faltante, ``Reglas.estatutoValido]⟩,
  ⟨art 147 3, .formalizado [``Reglas.reformaEstatutoValida]⟩
]

#guard coberturaCompleta (articulos 137 147) cobertura

end CE78.TituloVIII.Organizacion
