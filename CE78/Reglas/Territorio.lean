import CE78.Constitucion
import CE78.Texto

/-!
# Título VIII. De la Organización Territorial del Estado (arts. 137-158)

Se modela el proceso autonómico como algoritmos sobre `Constitucion`, de modo
que una enmienda que cambie `vigente.territorio` (fracciones de municipios,
plazos, referéndum de reforma) o `vigente.cortes` (mayorías de armonización y
coerción) cambie los veredictos:

* acceso a la autonomía (arts. 143.1 y 144) y su iniciativa (arts. 143.2,
  143.3 y 151.1);
* elaboración del Estatuto por la vía del art. 151.2 como secuencia de pasos;
* listas de competencias de los arts. 148.1 y 149.1 y la cláusula residual
  del art. 149.3;
* instrumentos del art. 150, coerción del art. 155, recursos del art. 157 y
  Fondo de Compensación del art. 158.

Los principios abiertos (solidaridad, igualdad de derechos, autonomía
financiera) quedan como declarativos en `cubiertos`.
-/

namespace CE78.Reglas.Territorio

open CE78 CE78.Texto

/-! ## Vocabulario común -/

/-- Tipos de norma que el Título VIII exige o excluye (arts. 141.1, 144,
147.3, 150.2 y 157.3). Solo importa distinguir la ley orgánica del resto. -/
inductive Norma where
  | leyOrganica
  | leyOrdinaria
  | decretoLey
  | decretoLegislativo
  | reglamento
  deriving Repr, DecidableEq

/-- Autoridades que el Título VIII nombra como sujetos de una atribución
(arts. 152.1, 153, 154, 155 y 158.2). -/
inductive Autoridad where
  | gobierno
  | cortesGenerales
  | congreso
  | senado
  | rey
  | tribunalConstitucional
  | jurisdiccionContenciosa
  | tribunalCuentas
  | consejoEstado
  | asambleaComunidad
  | presidenteComunidad
  deriving Repr, DecidableEq

/-! ## Arts. 137-142: entidades territoriales y administración local -/

/-- Art. 137: las entidades en que se organiza territorialmente el Estado. -/
inductive EntidadTerritorial where
  | municipio
  | provincia
  | comunidadAutonoma
  deriving Repr, DecidableEq

/-- Art. 137: las tres entidades territoriales. -/
def entidadesTerritoriales : List EntidadTerritorial :=
  [.municipio, .provincia, .comunidadAutonoma]

/-- Art. 137: todas las entidades gozan de autonomía para la gestión de sus
respectivos intereses.

INTERPRETACIÓN: "que se constituyan" condiciona la existencia de cada
Comunidad, no su autonomía: una vez constituida, la goza. Se rechaza leer que
la autonomía de las Comunidades dependa de un acto distinto de su
constitución. -/
def gozaAutonomia : EntidadTerritorial → Bool
  | _ => true

theorem entidades_gozan_autonomia :
    entidadesTerritoriales.all gozaAutonomia = true := by decide

/-- Art. 140: cuerpos que podrían elegir a los órganos municipales. Los dos
últimos son las alternativas que el texto excluye. -/
inductive ElectorLocal where
  | vecinos
  | concejales
  | gobierno
  | diputacion
  deriving Repr, DecidableEq

/-- Art. 140: los Concejales son elegidos por los vecinos del municipio. -/
def concejalesElegiblesPor (e : ElectorLocal) : Bool := e == .vecinos

/-- Art. 140: los Alcaldes son elegidos por los Concejales o por los
vecinos.

INTERPRETACIÓN: la disyunción es cerrada; ninguna designación por otro órgano
(Gobierno, Diputación) es admisible. Se rechaza leer "o por los vecinos" como
ejemplo de una lista abierta. -/
def alcaldeElegiblePor (e : ElectorLocal) : Bool :=
  e == .concejales || e == .vecinos

theorem alcalde_no_designado :
    alcaldeElegiblePor .gobierno = false ∧ alcaldeElegiblePor .diputacion = false ∧
    concejalesElegiblesPor .concejales = false := by decide

/-- Art. 141.1: cualquier alteración de los límites provinciales la aprueban
las Cortes Generales mediante ley orgánica. -/
def alteracionLimitesProvinciales (aprobadaPor : Autoridad) (norma : Norma) : Bool :=
  aprobadaPor == .cortesGenerales && norma == .leyOrganica

theorem limites_exigen_ley_organica :
    alteracionLimitesProvinciales .cortesGenerales .leyOrdinaria = false ∧
    alteracionLimitesProvinciales .gobierno .decretoLey = false ∧
    alteracionLimitesProvinciales .cortesGenerales .leyOrganica = true := by decide

/-- Art. 142: fuentes de las Haciendas locales. -/
inductive FuenteHaciendaLocal where
  /-- Tributos propios. -/
  | tributosPropios
  /-- Participación en los tributos del Estado. -/
  | participacionEstado
  /-- Participación en los tributos de las Comunidades Autónomas. -/
  | participacionComunidades
  deriving Repr, DecidableEq

/-- Art. 142: las Haciendas locales se nutren fundamentalmente de estas tres
fuentes.

INTERPRETACIÓN: "fundamentalmente" hace la lista principal, no exhaustiva:
el checker no rechaza otras fuentes. Se rechaza leerla como enumeración
cerrada. -/
def fuentesHaciendaLocal : List FuenteHaciendaLocal :=
  [.tributosPropios, .participacionEstado, .participacionComunidades]

/-! ## Arts. 143-144: acceso a la autonomía -/

/-- Arts. 143.1 y 144: el ámbito territorial que pretende constituirse en
Comunidad Autónoma. -/
inductive AmbitoTerritorial where
  /-- Art. 143.1: provincias limítrofes; `rasgosComunes` indica si tienen
  características históricas, culturales y económicas comunes. -/
  | provinciasLimitrofes (rasgosComunes : Bool)
  /-- Art. 143.1: territorio insular. -/
  | insular
  /-- Una sola provincia; `entidadRegionalHistorica` según el art. 143.1. -/
  | provincia (entidadRegionalHistorica : Bool)
  /-- Art. 144.b: territorio no integrado en la organización provincial. -/
  | extraprovincial
  deriving Repr, DecidableEq

/-- Art. 143.1: el ámbito reúne las condiciones para acceder al
autogobierno. -/
def cumple143_1 : AmbitoTerritorial → Bool
  | .provinciasLimitrofes r => r
  | .insular => true
  | .provincia e => e
  | .extraprovincial => false

/-- Art. 144: ley de las Cortes Generales que autoriza, acuerda o sustituye. -/
structure Ley144 where
  norma : Norma
  /-- "por motivos de interés nacional". -/
  interesNacional : Bool
  deriving Repr, DecidableEq

/-- Art. 144 (encabezamiento): las Cortes actúan mediante ley orgánica y por
motivos de interés nacional.

INTERPRETACIÓN: el interés nacional es una apreciación política de las
Cortes; el checker la recibe como dato y no la evalúa. Se rechaza tratarlo
como condición verificable desde fuera. -/
def habilita144 (l : Ley144) : Bool := l.norma == .leyOrganica && l.interesNacional

/-- Art. 144.a: ámbito que no supera el de una provincia y no reúne las
condiciones del art. 143.1.

INTERPRETACIÓN: un territorio no integrado en la organización provincial no
"supera el de una provincia" ni deja de hacerlo; se encauza solo por el art.
144.b. Se rechaza aplicarle también el 144.a. -/
def via144a : AmbitoTerritorial → Bool
  | .provincia e => !e
  | _ => false

/-- Art. 144.b: Estatuto para territorios no integrados en la organización
provincial. -/
def via144b : AmbitoTerritorial → Bool
  | .extraprovincial => true
  | _ => false

/-- Arts. 143.1 y 144.a-b: el ámbito tiene una vía de acceso, dada la ley
orgánica del art. 144 cuando la vía la requiere. -/
abbrev accesoPosible (a : AmbitoTerritorial) (ley : Ley144) : Prop :=
  cumple143_1 a = true ∨ ((via144a a || via144b a) = true ∧ habilita144 ley = true)

/-- Arts. 143.1 y 144: el único ámbito sin vía de acceso es un conjunto de
provincias limítrofes sin características comunes. -/
theorem sin_via_acceso (a : AmbitoTerritorial) :
    (cumple143_1 a || via144a a || via144b a) = false ↔
      a = .provinciasLimitrofes false := by
  cases a with
  | provinciasLimitrofes r => cases r <;> decide
  | insular => decide
  | provincia e => cases e <;> decide
  | extraprovincial => decide

/-- Arts. 143.2 y 151.1: datos de la iniciativa en una provincia o isla. -/
structure ProvinciaIniciativa where
  /-- Acuerdo de la Diputación o del órgano interinsular. -/
  diputacion : Bool
  /-- Municipios que acuerdan la iniciativa. -/
  municipiosFavor : Nat
  /-- Municipios de la provincia o isla. -/
  totalMunicipios : Nat
  /-- Censo electoral de los municipios que acuerdan la iniciativa. -/
  censoFavor : Nat
  /-- Censo electoral de la provincia o isla. -/
  censoTotal : Nat
  deriving Repr, DecidableEq

/-- Art. 143.2: una iniciativa autonómica. -/
structure Iniciativa where
  provincias : List ProvinciaIniciativa
  /-- Días desde el primer acuerdo de alguna Corporación local interesada
  hasta que se cumple el último requisito. -/
  dias : Nat
  deriving Repr, DecidableEq

/-- Municipios a favor en todo el ámbito. -/
def totalFavor : List ProvinciaIniciativa → Nat
  | [] => 0
  | p :: ps => p.municipiosFavor + totalFavor ps

/-- Municipios de todo el ámbito. -/
def totalMunicipios : List ProvinciaIniciativa → Nat
  | [] => 0
  | p :: ps => p.totalMunicipios + totalMunicipios ps

/-- Art. 143.2: dos terceras partes de los municipios, con la fracción de
`c.territorio` (`den * favor ≥ num * total`). -/
abbrev dosTerciosMunicipios (c : Constitucion) (municipiosFavor totalMunicipios : Nat) : Prop :=
  c.territorio.iniciativaMunicipiosDen * municipiosFavor ≥
    c.territorio.iniciativaMunicipiosNum * totalMunicipios

/-- Arts. 143.2 y 151.1: los municipios a favor representan, al menos, la
mayoría del censo electoral de la provincia o isla.

INTERPRETACIÓN: "la mayoría del censo" es más de la mitad del censo
(`2 * favor > total`), y "población" se mide por el censo electoral de esos
municipios, que es la magnitud con la que el texto la compara. Se rechaza
admitir la mitad exacta. -/
abbrev mayoriaCenso (p : ProvinciaIniciativa) : Prop := 2 * p.censoFavor > p.censoTotal

/-- Art. 143.2: plazo de seis meses para cumplir los requisitos, en días. -/
abbrev plazoIniciativa (c : Constitucion) : Plazo := c.territorio.iniciativaPlazoMeses * mes

/-- Art. 143.2: los requisitos se cumplen dentro del plazo, contado desde el
primer acuerdo de alguna Corporación local interesada.

INTERPRETACIÓN: el último día del plazo cuenta (`≤`). Se rechaza el cómputo
excluyente. -/
abbrev dentroPlazoIniciativa (c : Constitucion) (dias : Nat) : Prop := dias ≤ plazoIniciativa c

/-- Art. 143.2: requisitos de cada provincia o isla: acuerdo de su
Diputación u órgano interinsular y mayoría del censo, si `c` la exige. -/
abbrev requisitosProvincia143 (c : Constitucion) (p : ProvinciaIniciativa) : Prop :=
  p.diputacion = true ∧ (c.territorio.iniciativaCensoMayoria = true → mayoriaCenso p)

/-- Art. 143.2: la iniciativa del proceso autonómico.

INTERPRETACIÓN: las dos terceras partes se cuentan sobre todos los municipios
del ámbito, y la mayoría del censo en cada provincia o isla. El art. 143.2
solo dice "de cada provincia o isla" para el censo, mientras que el art. 151.1
dice expresamente "de cada una de las provincias" para los municipios. Se
rechaza exigir los dos tercios provincia por provincia. -/
abbrev iniciativa143 (c : Constitucion) (i : Iniciativa) : Prop :=
  0 < i.provincias.length ∧
  (∀ p ∈ i.provincias, requisitosProvincia143 c p) ∧
  dosTerciosMunicipios c (totalFavor i.provincias) (totalMunicipios i.provincias) ∧
  dentroPlazoIniciativa c i.dias

/-- Art. 144.c: las Cortes sustituyen, mediante ley orgánica, la iniciativa
de las Corporaciones locales.

INTERPRETACIÓN: la sustitución desplaza todos los requisitos del art. 143.2,
plazo incluido, porque todos son requisitos de la iniciativa de las
Corporaciones locales. Se rechaza exigir además los acuerdos municipales. -/
abbrev iniciativaValida (c : Constitucion) (i : Iniciativa) (sustitucion : Option Ley144) : Prop :=
  iniciativa143 c i ∨ sustitucion.any habilita144 = true

/-- Art. 143.3: espera para reiterar una iniciativa que no prospera, en
días. -/
abbrev plazoReiteracion (c : Constitucion) : Plazo := c.territorio.reiteracionAnios * anio

/-- Art. 143.3: la iniciativa que no prospera solo puede reiterarse pasados
cinco años.

INTERPRETACIÓN: "pasados cinco años" se cumple al completarse el plazo
(`≥`). Se rechaza exigir un día más. -/
abbrev puedeReiterar (c : Constitucion) (diasDesdeFracaso : Nat) : Prop :=
  diasDesdeFracaso ≥ plazoReiteracion c

theorem plazos_iniciativa_vigente :
    plazoIniciativa vigente = 180 ∧ plazoReiteracion vigente = 1825 := by decide

theorem dosTercios_vigente :
    dosTerciosMunicipios vigente 20 30 ∧ ¬ dosTerciosMunicipios vigente 19 30 := by decide

theorem reiteracion_vigente : puedeReiterar vigente 1825 ∧ ¬ puedeReiterar vigente 1824 := by
  decide

/-- Art. 144.c: sin ley orgánica no hay sustitución de la iniciativa. -/
theorem sustitucion_exige_ley_organica :
    habilita144 { norma := .leyOrdinaria, interesNacional := true } = false := by decide

/-! ## Art. 151.1: iniciativa agravada -/

/-- Arts. 151.1 y 151.2: resultado de un referéndum en una provincia. -/
structure ResultadoReferendum where
  /-- Electores inscritos. -/
  electores : Nat
  /-- Votos válidamente emitidos. -/
  validos : Nat
  /-- Votos afirmativos. -/
  afirmativos : Nat
  deriving Repr, DecidableEq

namespace ResultadoReferendum

/-- Art. 151.1: voto afirmativo de la mayoría absoluta de los electores. -/
abbrev ratificaElectores (r : ResultadoReferendum) : Prop := 2 * r.afirmativos > r.electores

/-- Art. 151.2.4.º y 5.º: mayoría de los votos válidamente emitidos.

INTERPRETACIÓN: "mayoría" es más de la mitad de los válidos, no la
mayoría relativa: la pregunta es binaria. -/
def aprobadoValidos (r : ResultadoReferendum) : Bool := 2 * r.afirmativos > r.validos

/-- La mayoría absoluta de los electores implica la mayoría de los votos
válidos: el art. 151.1 es más exigente que el art. 151.2. -/
theorem aprobado_de_ratifica {r : ResultadoReferendum} (h : r.ratificaElectores)
    (hv : r.validos ≤ r.electores) : r.aprobadoValidos = true := by
  unfold ratificaElectores at h
  simp [aprobadoValidos]
  omega

end ResultadoReferendum

/-- Art. 151.1: una provincia afectada por la iniciativa agravada. -/
structure ProvinciaIniciativa151 where
  base : ProvinciaIniciativa
  referendum : ResultadoReferendum
  deriving Repr, DecidableEq

/-- Art. 151.1: la iniciativa agravada. -/
structure Iniciativa151 where
  provincias : List ProvinciaIniciativa151
  dias : Nat
  deriving Repr, DecidableEq

/-- La misma iniciativa vista como iniciativa del art. 143.2. -/
def Iniciativa151.toIniciativa (i : Iniciativa151) : Iniciativa :=
  { provincias := i.provincias.map (·.base), dias := i.dias }

/-- Art. 151.1: tres cuartas partes de los municipios, con la fracción de
`c.territorio` (`den * favor ≥ num * total`). -/
abbrev tresCuartosMunicipios (c : Constitucion) (municipiosFavor totalMunicipios : Nat) : Prop :=
  c.territorio.iniciativa151MunicipiosDen * municipiosFavor ≥
    c.territorio.iniciativa151MunicipiosNum * totalMunicipios

/-- Art. 151.1: requisitos en cada provincia afectada: Diputación, tres
cuartos de sus municipios, mayoría del censo y ratificación por la mayoría
absoluta de sus electores. -/
abbrev requisitosProvincia151 (c : Constitucion) (p : ProvinciaIniciativa151) : Prop :=
  p.base.diputacion = true ∧
  tresCuartosMunicipios c p.base.municipiosFavor p.base.totalMunicipios ∧
  mayoriaCenso p.base ∧
  p.referendum.ratificaElectores

/-- Art. 151.1: iniciativa que exime del plazo de cinco años del art. 148.2.

INTERPRETACIÓN: el referéndum de ratificación forma parte de la iniciativa
agravada, aunque se celebre después del plazo del art. 143.2; el plazo se
aplica solo a los acuerdos de Diputaciones y municipios. Se rechaza exigir
que también el referéndum caiga dentro de los seis meses. -/
abbrev iniciativa151 (c : Constitucion) (i : Iniciativa151) : Prop :=
  0 < i.provincias.length ∧
  (∀ p ∈ i.provincias, requisitosProvincia151 c p) ∧
  dentroPlazoIniciativa c i.dias

theorem tresCuartos_vigente :
    tresCuartosMunicipios vigente 30 40 ∧ ¬ tresCuartosMunicipios vigente 29 40 := by decide

/-- Si cada provincia alcanza la fracción `n/d`, la alcanza el conjunto. -/
theorem fraccion_total {n d : Nat} : ∀ (ps : List ProvinciaIniciativa),
    (∀ p ∈ ps, d * p.municipiosFavor ≥ n * p.totalMunicipios) →
    d * totalFavor ps ≥ n * totalMunicipios ps
  | [], _ => by simp [totalFavor, totalMunicipios]
  | p :: ps, h => by
    have hp := h p (by simp)
    have ih := fraccion_total ps (fun q hq => h q (by simp [hq]))
    simp only [totalFavor, totalMunicipios, Nat.mul_add]
    exact Nat.add_le_add hp ih

/-- Arts. 143.2 y 151.1: en el texto en vigor, toda iniciativa agravada
cumple también los requisitos de la ordinaria. -/
theorem iniciativa151_implica_143 (i : Iniciativa151) (h : iniciativa151 vigente i) :
    iniciativa143 vigente i.toIniciativa := by
  obtain ⟨hne, hps, hplazo⟩ := h
  have hn : vigente.territorio.iniciativaMunicipiosNum = 2 := rfl
  have hd : vigente.territorio.iniciativaMunicipiosDen = 3 := rfl
  have hn' : vigente.territorio.iniciativa151MunicipiosNum = 3 := rfl
  have hd' : vigente.territorio.iniciativa151MunicipiosDen = 4 := rfl
  refine ⟨?_, ?_, ?_, hplazo⟩
  · simpa [Iniciativa151.toIniciativa] using hne
  · intro p hp
    simp only [Iniciativa151.toIniciativa, List.mem_map] at hp
    obtain ⟨q, hq, rfl⟩ := hp
    obtain ⟨hdip, _, hcenso, _⟩ := hps q hq
    exact ⟨hdip, fun _ => hcenso⟩
  · have htot := fraccion_total (n := 3) (d := 4) i.toIniciativa.provincias (by
      intro p hp
      simp only [Iniciativa151.toIniciativa, List.mem_map] at hp
      obtain ⟨q, hq, rfl⟩ := hp
      have h3 := (hps q hq).2.1
      unfold tresCuartosMunicipios at h3
      rw [hn', hd'] at h3
      exact h3)
    unfold dosTerciosMunicipios
    rw [hn, hd]
    omega

/-! ## Arts. 145-147: relaciones entre Comunidades y Estatutos -/

/-- Art. 145: formas de relación entre Comunidades Autónomas. -/
inductive AcuerdoEntreComunidades where
  /-- Art. 145.1. -/
  | federacion
  /-- Art. 145.2: convenio para la gestión y prestación de servicios propios;
  `previstoEstatuto` indica si los Estatutos prevén el supuesto. -/
  | convenioServicios (previstoEstatuto : Bool)
  /-- Art. 145.2: acuerdo de cooperación. -/
  | cooperacion
  deriving Repr, DecidableEq

/-- Art. 145: qué exige cada acuerdo de las Cortes Generales. -/
inductive RegimenAcuerdo where
  | prohibido
  | comunicacionCortes
  | autorizacionCortes
  deriving Repr, DecidableEq

/-- Arts. 145.1 y 145.2: régimen de cada acuerdo.

INTERPRETACIÓN: un convenio de servicios que los Estatutos no prevén cae en
"los demás supuestos" y necesita autorización de las Cortes. Se rechaza que
baste la comunicación cuando falta la previsión estatutaria. -/
def regimenAcuerdo : AcuerdoEntreComunidades → RegimenAcuerdo
  | .federacion => .prohibido
  | .convenioServicios true => .comunicacionCortes
  | .convenioServicios false => .autorizacionCortes
  | .cooperacion => .autorizacionCortes

theorem federacion_prohibida : regimenAcuerdo .federacion = .prohibido := rfl

/-- Arts. 146 y 151.2.1.º: miembros de la asamblea que elabora el proyecto
de Estatuto. -/
inductive MiembroAsamblea where
  /-- Miembro de la Diputación u órgano interinsular. -/
  | miembroDiputacion
  /-- Diputado elegido en el ámbito. -/
  | diputado
  /-- Senador elegido en el ámbito. -/
  | senador
  deriving Repr, DecidableEq

/-- Art. 146: la asamblea de la vía ordinaria. El proyecto se eleva a las
Cortes para su tramitación como ley. -/
def asamblea146 : List MiembroAsamblea := [.miembroDiputacion, .diputado, .senador]

/-- Art. 151.2.1.º: la Asamblea de Parlamentarios de la vía agravada. -/
def asamblea151 : List MiembroAsamblea := [.diputado, .senador]

/-- La Asamblea del art. 151.2 es la del art. 146 sin los miembros de las
Diputaciones. -/
theorem asamblea151_sin_diputaciones :
    asamblea151.all asamblea146.contains = true ∧
    asamblea151.contains .miembroDiputacion = false := by decide

/-- Art. 147.2: contenido mínimo de un Estatuto de autonomía. -/
inductive ContenidoEstatuto where
  /-- Art. 147.2.a: denominación de la Comunidad. -/
  | denominacion
  /-- Art. 147.2.b: delimitación del territorio. -/
  | territorio
  /-- Art. 147.2.c: denominación, organización y sede de las instituciones. -/
  | instituciones
  /-- Art. 147.2.d: competencias asumidas y bases del traspaso de servicios. -/
  | competencias
  deriving Repr, DecidableEq

/-- Art. 147.2: lo que todo Estatuto debe contener. -/
def contenidoMinimo : List ContenidoEstatuto :=
  [.denominacion, .territorio, .instituciones, .competencias]

/-- Art. 147.2: un Estatuto contiene todo el contenido mínimo. -/
def estatutoCompleto (contenido : List ContenidoEstatuto) : Bool :=
  contenidoMinimo.all contenido.contains

theorem estatuto_sin_territorio_incompleto :
    estatutoCompleto [.denominacion, .instituciones, .competencias] = false := by decide

/-- Vía por la que se aprobó un Estatuto. -/
inductive ViaAcceso where
  /-- Arts. 143 y 146. -/
  | ordinaria143
  /-- Art. 151. -/
  | agravada151
  /-- Art. 144. -/
  | ley144
  deriving Repr, DecidableEq

/-- Arts. 147.3 y 152.2: reforma de un Estatuto.

INTERPRETACIÓN: la ley orgánica del art. 147.3 se exige "en todo caso",
también a los Estatutos del art. 151; el art. 152.2 añade el referéndum a
esos Estatutos y solo a ellos. Se rechaza que el art. 152.2 desplace al
147.3 y que el referéndum alcance a los Estatutos de la vía ordinaria. -/
abbrev reformaEstatutoValida (c : Constitucion) (via : ViaAcceso)
    (procedimientoEstatutario : Bool) (norma : Norma) (referendum : Bool) : Prop :=
  procedimientoEstatutario = true ∧ norma = .leyOrganica ∧
  (via = .agravada151 → c.territorio.reformaEstatutosReferendum = true → referendum = true)

theorem reforma151_exige_referendum :
    ¬ reformaEstatutoValida vigente .agravada151 true .leyOrganica false ∧
    reformaEstatutoValida vigente .ordinaria143 true .leyOrganica false ∧
    ¬ reformaEstatutoValida vigente .ordinaria143 true .leyOrdinaria true := by decide

/-! ## Art. 148: competencias asumibles por las Comunidades -/

/-- Art. 148.1: materias en que las Comunidades pueden asumir competencias. -/
inductive MateriaCCAA where
  /-- Art. 148.1.1.ª: organización de sus instituciones de autogobierno. -/
  | organizacionInstituciones
  /-- Art. 148.1.2.ª: alteraciones de términos municipales y funciones del
  Estado sobre las Corporaciones locales. -/
  | regimenLocal
  /-- Art. 148.1.3.ª: ordenación del territorio, urbanismo y vivienda. -/
  | ordenacionTerritorio
  /-- Art. 148.1.4.ª: obras públicas de interés de la Comunidad. -/
  | obrasPublicasComunidad
  /-- Art. 148.1.5.ª: ferrocarriles, carreteras y transporte intracomunitarios. -/
  | transporteIntracomunitario
  /-- Art. 148.1.6.ª: puertos de refugio y puertos y aeropuertos no
  comerciales. -/
  | puertosNoComerciales
  /-- Art. 148.1.7.ª: agricultura y ganadería. -/
  | agriculturaGanaderia
  /-- Art. 148.1.8.ª: montes y aprovechamientos forestales. -/
  | montes
  /-- Art. 148.1.9.ª: gestión en materia de medio ambiente. -/
  | gestionMedioAmbiente
  /-- Art. 148.1.10.ª: aprovechamientos hidráulicos de interés de la
  Comunidad; aguas minerales y termales. -/
  | aprovechamientosHidraulicos
  /-- Art. 148.1.11.ª: pesca en aguas interiores, marisqueo, acuicultura,
  caza y pesca fluvial. -/
  | pescaInteriorCaza
  /-- Art. 148.1.12.ª: ferias interiores. -/
  | feriasInteriores
  /-- Art. 148.1.13.ª: fomento del desarrollo económico de la Comunidad. -/
  | fomentoEconomico
  /-- Art. 148.1.14.ª: artesanía. -/
  | artesania
  /-- Art. 148.1.15.ª: museos, bibliotecas y conservatorios de interés para
  la Comunidad. -/
  | museosBibliotecas
  /-- Art. 148.1.16.ª: patrimonio monumental de interés de la Comunidad. -/
  | patrimonioMonumental
  /-- Art. 148.1.17.ª: fomento de la cultura, la investigación y la enseñanza
  de la lengua de la Comunidad. -/
  | culturaLengua
  /-- Art. 148.1.18.ª: turismo. -/
  | turismo
  /-- Art. 148.1.19.ª: deporte y ocio. -/
  | deporteOcio
  /-- Art. 148.1.20.ª: asistencia social. -/
  | asistenciaSocial
  /-- Art. 148.1.21.ª: sanidad e higiene. -/
  | sanidadHigiene
  /-- Art. 148.1.22.ª: vigilancia de edificios propios y coordinación de las
  policías locales. -/
  | vigilanciaPoliciasLocales
  deriving Repr, DecidableEq

/-- Art. 148.1: número ordinal de cada materia en el texto. -/
def MateriaCCAA.ordinal : MateriaCCAA → Nat
  | .organizacionInstituciones => 1
  | .regimenLocal => 2
  | .ordenacionTerritorio => 3
  | .obrasPublicasComunidad => 4
  | .transporteIntracomunitario => 5
  | .puertosNoComerciales => 6
  | .agriculturaGanaderia => 7
  | .montes => 8
  | .gestionMedioAmbiente => 9
  | .aprovechamientosHidraulicos => 10
  | .pescaInteriorCaza => 11
  | .feriasInteriores => 12
  | .fomentoEconomico => 13
  | .artesania => 14
  | .museosBibliotecas => 15
  | .patrimonioMonumental => 16
  | .culturaLengua => 17
  | .turismo => 18
  | .deporteOcio => 19
  | .asistenciaSocial => 20
  | .sanidadHigiene => 21
  | .vigilanciaPoliciasLocales => 22

/-- Art. 148.1: la lista, en el orden del texto. -/
def materiasCCAA : List MateriaCCAA :=
  [ .organizacionInstituciones, .regimenLocal, .ordenacionTerritorio,
    .obrasPublicasComunidad, .transporteIntracomunitario, .puertosNoComerciales,
    .agriculturaGanaderia, .montes, .gestionMedioAmbiente,
    .aprovechamientosHidraulicos, .pescaInteriorCaza, .feriasInteriores,
    .fomentoEconomico, .artesania, .museosBibliotecas, .patrimonioMonumental,
    .culturaLengua, .turismo, .deporteOcio, .asistenciaSocial, .sanidadHigiene,
    .vigilanciaPoliciasLocales ]

/-- Art. 148.1: 22 materias, en orden y sin repeticiones. -/
theorem materiasCCAA_ordinales : materiasCCAA.map MateriaCCAA.ordinal = List.range' 1 22 := by
  decide

/-- La lista contiene todas las materias del tipo. -/
theorem materiasCCAA_completa (m : MateriaCCAA) : m ∈ materiasCCAA := by
  cases m <;> decide

/-! ## Art. 149: competencias exclusivas del Estado -/

/-- Art. 149.1: materias de competencia exclusiva del Estado. -/
inductive MateriaEstado where
  /-- Art. 149.1.1.ª: condiciones básicas de igualdad en derechos y deberes. -/
  | condicionesBasicasIgualdad
  /-- Art. 149.1.2.ª: nacionalidad, inmigración, emigración, extranjería y
  asilo. -/
  | nacionalidadExtranjeria
  /-- Art. 149.1.3.ª: relaciones internacionales. -/
  | relacionesInternacionales
  /-- Art. 149.1.4.ª: defensa y Fuerzas Armadas. -/
  | defensa
  /-- Art. 149.1.5.ª: Administración de Justicia. -/
  | administracionJusticia
  /-- Art. 149.1.6.ª: legislación mercantil, penal, penitenciaria y procesal. -/
  | legislacionMercantilPenalProcesal
  /-- Art. 149.1.7.ª: legislación laboral. -/
  | legislacionLaboral
  /-- Art. 149.1.8.ª: legislación civil. -/
  | legislacionCivil
  /-- Art. 149.1.9.ª: propiedad intelectual e industrial. -/
  | propiedadIntelectual
  /-- Art. 149.1.10.ª: régimen aduanero y arancelario; comercio exterior. -/
  | aduanasComercioExterior
  /-- Art. 149.1.11.ª: sistema monetario; bases del crédito, banca y seguros. -/
  | sistemaMonetario
  /-- Art. 149.1.12.ª: pesas y medidas; hora oficial. -/
  | pesasMedidasHora
  /-- Art. 149.1.13.ª: bases y coordinación de la planificación económica. -/
  | planificacionEconomica
  /-- Art. 149.1.14.ª: Hacienda general y Deuda del Estado. -/
  | haciendaGeneral
  /-- Art. 149.1.15.ª: fomento y coordinación de la investigación. -/
  | investigacionCientifica
  /-- Art. 149.1.16.ª: sanidad exterior, bases de la sanidad y productos
  farmacéuticos. -/
  | sanidadExterior
  /-- Art. 149.1.17.ª: legislación básica y régimen económico de la Seguridad
  Social. -/
  | seguridadSocial
  /-- Art. 149.1.18.ª: bases del régimen jurídico de las Administraciones,
  procedimiento común, expropiación, contratos y responsabilidad. -/
  | regimenAdministraciones
  /-- Art. 149.1.19.ª: pesca marítima. -/
  | pescaMaritima
  /-- Art. 149.1.20.ª: marina mercante, puertos y aeropuertos de interés
  general, espacio aéreo. -/
  | marinaPuertosAeropuertos
  /-- Art. 149.1.21.ª: transportes supraautonómicos, comunicaciones, tráfico,
  correos y telecomunicaciones. -/
  | transportesComunicaciones
  /-- Art. 149.1.22.ª: aguas supraautonómicas e instalaciones eléctricas. -/
  | aguasEnergiaElectrica
  /-- Art. 149.1.23.ª: legislación básica de medio ambiente, montes y vías
  pecuarias. -/
  | medioAmbienteBasico
  /-- Art. 149.1.24.ª: obras públicas de interés general o supraautonómicas. -/
  | obrasPublicasGenerales
  /-- Art. 149.1.25.ª: bases de régimen minero y energético. -/
  | mineroEnergetico
  /-- Art. 149.1.26.ª: armas y explosivos. -/
  | armasExplosivos
  /-- Art. 149.1.27.ª: normas básicas de prensa, radio, televisión y medios de
  comunicación social. -/
  | mediosComunicacion
  /-- Art. 149.1.28.ª: patrimonio cultural frente a la exportación;
  museos, bibliotecas y archivos estatales. -/
  | patrimonioCultural
  /-- Art. 149.1.29.ª: seguridad pública. -/
  | seguridadPublica
  /-- Art. 149.1.30.ª: títulos académicos y normas básicas del art. 27. -/
  | titulosEducacion
  /-- Art. 149.1.31.ª: estadística para fines estatales. -/
  | estadistica
  /-- Art. 149.1.32.ª: autorización de consultas populares por referéndum. -/
  | autorizacionReferendum
  deriving Repr, DecidableEq

/-- Art. 149.1: número ordinal de cada materia en el texto. -/
def MateriaEstado.ordinal : MateriaEstado → Nat
  | .condicionesBasicasIgualdad => 1
  | .nacionalidadExtranjeria => 2
  | .relacionesInternacionales => 3
  | .defensa => 4
  | .administracionJusticia => 5
  | .legislacionMercantilPenalProcesal => 6
  | .legislacionLaboral => 7
  | .legislacionCivil => 8
  | .propiedadIntelectual => 9
  | .aduanasComercioExterior => 10
  | .sistemaMonetario => 11
  | .pesasMedidasHora => 12
  | .planificacionEconomica => 13
  | .haciendaGeneral => 14
  | .investigacionCientifica => 15
  | .sanidadExterior => 16
  | .seguridadSocial => 17
  | .regimenAdministraciones => 18
  | .pescaMaritima => 19
  | .marinaPuertosAeropuertos => 20
  | .transportesComunicaciones => 21
  | .aguasEnergiaElectrica => 22
  | .medioAmbienteBasico => 23
  | .obrasPublicasGenerales => 24
  | .mineroEnergetico => 25
  | .armasExplosivos => 26
  | .mediosComunicacion => 27
  | .patrimonioCultural => 28
  | .seguridadPublica => 29
  | .titulosEducacion => 30
  | .estadistica => 31
  | .autorizacionReferendum => 32

/-- Art. 149.1: la lista, en el orden del texto. -/
def materiasEstado : List MateriaEstado :=
  [ .condicionesBasicasIgualdad, .nacionalidadExtranjeria, .relacionesInternacionales,
    .defensa, .administracionJusticia, .legislacionMercantilPenalProcesal,
    .legislacionLaboral, .legislacionCivil, .propiedadIntelectual,
    .aduanasComercioExterior, .sistemaMonetario, .pesasMedidasHora,
    .planificacionEconomica, .haciendaGeneral, .investigacionCientifica,
    .sanidadExterior, .seguridadSocial, .regimenAdministraciones, .pescaMaritima,
    .marinaPuertosAeropuertos, .transportesComunicaciones, .aguasEnergiaElectrica,
    .medioAmbienteBasico, .obrasPublicasGenerales, .mineroEnergetico,
    .armasExplosivos, .mediosComunicacion, .patrimonioCultural, .seguridadPublica,
    .titulosEducacion, .estadistica, .autorizacionReferendum ]

/-- Art. 149.1: 32 materias, en orden y sin repeticiones. -/
theorem materiasEstado_ordinales : materiasEstado.map MateriaEstado.ordinal = List.range' 1 32 := by
  decide

/-- La lista contiene todas las materias del tipo. -/
theorem materiasEstado_completa (m : MateriaEstado) : m ∈ materiasEstado := by
  cases m <;> decide

/-- Art. 149.1: materias cuya regla contiene una salvedad ("sin perjuicio")
que deja funciones a las Comunidades: 6.ª, 7.ª, 8.ª, 17.ª, 18.ª, 19.ª, 23.ª,
27.ª, 28.ª y 29.ª.

INTERPRETACIÓN: solo cuentan las salvedades que nombran a las Comunidades
Autónomas. Las materias reducidas a "bases" (11.ª, 13.ª, 16.ª, 25.ª) dejan
implícitamente el desarrollo, pero el texto no lo atribuye; se rechaza
inferirlo. -/
def MateriaEstado.dejaFuncionesCCAA : MateriaEstado → Bool
  | .legislacionMercantilPenalProcesal => true
  | .legislacionLaboral => true
  | .legislacionCivil => true
  | .seguridadSocial => true
  | .regimenAdministraciones => true
  | .pescaMaritima => true
  | .medioAmbienteBasico => true
  | .mediosComunicacion => true
  | .patrimonioCultural => true
  | .seguridadPublica => true
  | _ => false

theorem salvedades_149 :
    (materiasEstado.filter MateriaEstado.dejaFuncionesCCAA).map MateriaEstado.ordinal =
      [6, 7, 8, 17, 18, 19, 23, 27, 28, 29] := by decide

/-- Arts. 148 y 149: una materia competencial. -/
inductive Materia where
  /-- Materia de la lista del art. 148.1. -/
  | autonomica (m : MateriaCCAA)
  /-- Materia de la lista del art. 149.1. -/
  | estatal (m : MateriaEstado)
  /-- Art. 149.3: materia no atribuida expresamente al Estado. -/
  | noAtribuida (nombre : String)
  deriving Repr, DecidableEq

/-- Art. 149.1: la materia está atribuida expresamente al Estado.

INTERPRETACIÓN: solo se consideran las atribuciones del art. 149.1; las que
la Constitución hace al Estado en otros preceptos (por ejemplo, arts. 81 o
135) quedan fuera de este módulo. -/
def Materia.atribuidaEstado : Materia → Bool
  | .estatal _ => true
  | _ => false

/-- Art. 148.1: lo que puede asumir un Estatuto antes de ampliar. -/
def asumibleInicial : Materia → Bool
  | .autonomica _ => true
  | _ => false

/-- Arts. 148.2 y 149.3: lo que puede asumir un Estatuto dentro del marco del
art. 149: las materias del art. 148.1, las no atribuidas al Estado y, de las
del art. 149.1, solo las que tienen salvedad a favor de las Comunidades.

INTERPRETACIÓN: en una materia con salvedad, lo asumible es la función que
la salvedad deja (ejecución, desarrollo, gestión), no la materia entera; el
checker lo marca como asumible y no distingue funciones. Se rechaza tratar
las materias con salvedad como enteramente cerradas. -/
def asumibleTrasAmpliacion : Materia → Bool
  | .autonomica _ => true
  | .noAtribuida _ => true
  | .estatal m => m.dejaFuncionesCCAA

theorem asumibleInicial_implica_ampliacion (m : Materia) (h : asumibleInicial m = true) :
    asumibleTrasAmpliacion m = true := by
  cases m <;> simp_all [asumibleInicial, asumibleTrasAmpliacion]

/-- Art. 148.2: plazo para ampliar competencias, en días. -/
abbrev plazoAmpliacion (c : Constitucion) : Plazo := c.territorio.ampliacionAnios * anio

/-- Arts. 148.2 y 151.1: la ampliación está disponible: por la vía del art.
151 sin esperar, y por las demás tras el plazo.

INTERPRETACIÓN: los Estatutos del art. 144 siguen el régimen del art. 148.2,
porque el art. 151.1 solo exime a la iniciativa agravada. Se rechaza
eximirlos del plazo. -/
def ampliacionDisponible (c : Constitucion) (via : ViaAcceso) (diasDesdeEstatuto : Nat) : Bool :=
  via == .agravada151 || decide (diasDesdeEstatuto ≥ plazoAmpliacion c)

/-- Art. 148.2: la ampliación exige además la reforma del Estatuto. -/
abbrev puedeAmpliar (c : Constitucion) (via : ViaAcceso) (diasDesdeEstatuto : Nat)
    (reformaEstatuto : Bool) : Prop :=
  reformaEstatuto = true ∧ ampliacionDisponible c via diasDesdeEstatuto = true

/-- Arts. 148 y 151.1: ¿puede el Estatuto asumir la materia? -/
def asumible (c : Constitucion) (via : ViaAcceso) (diasDesdeEstatuto : Nat) (m : Materia) : Bool :=
  if ampliacionDisponible c via diasDesdeEstatuto then asumibleTrasAmpliacion m
  else asumibleInicial m

theorem relaciones_internacionales_no_asumibles (c : Constitucion) (via : ViaAcceso) (d : Nat) :
    asumible c via d (.estatal .relacionesInternacionales) = false := by
  unfold asumible
  split <;> rfl

theorem ampliacion_vigente :
    asumible vigente .ordinaria143 1000 (.noAtribuida "x") = false ∧
    asumible vigente .ordinaria143 1825 (.noAtribuida "x") = true ∧
    asumible vigente .agravada151 0 (.noAtribuida "x") = true := by decide

/-- Art. 149.3, segunda frase: la competencia corresponde al Estado si la
materia le está atribuida o si ningún Estatuto la ha asumido (cláusula
residual). `asumidas` son las materias asumidas por el Estatuto aplicable. -/
abbrev correspondeAlEstado (asumidas : List Materia) (m : Materia) : Prop :=
  m.atribuidaEstado = true ∨ m ∉ asumidas

/-- Art. 149.3: no hay materia sin titular. -/
theorem clausula_cierre (asumidas : List Materia) (m : Materia) :
    correspondeAlEstado asumidas m ∨ m ∈ asumidas := by
  by_cases h : m ∈ asumidas
  · exact Or.inr h
  · exact Or.inl (Or.inr h)

/-- Art. 149.3, tercera frase: en conflicto prevalece la norma estatal salvo
en lo atribuido a la competencia exclusiva de la Comunidad. -/
def prevaleceNormaEstatal (exclusivaComunidad : Bool) : Bool := !exclusivaComunidad

/-- Art. 149.3, cuarta frase: el derecho estatal es en todo caso supletorio
del autonómico. -/
def derechoEstatalSupletorio : Bool := true

/-! ## Art. 150: leyes marco, de transferencia y de armonización -/

/-- Art. 150.1: una ley marco. -/
structure LeyMarco where
  materia : Materia
  /-- Número de Comunidades destinatarias ("todas o alguna"). -/
  destinatarias : Nat
  /-- Fija principios, bases y directrices. -/
  principiosBases : Bool
  /-- Establece la modalidad del control de las Cortes. -/
  modalidadControl : Bool
  deriving Repr, DecidableEq

/-- Art. 150.1: requisitos de la ley marco, sobre materia de competencia
estatal según el art. 149.3. -/
abbrev leyMarcoValida (asumidas : List Materia) (l : LeyMarco) : Prop :=
  correspondeAlEstado asumidas l.materia ∧ 0 < l.destinatarias ∧
  l.principiosBases = true ∧ l.modalidadControl = true

/-- Art. 150.2: una ley de transferencia o delegación. -/
structure Transferencia where
  materia : Materia
  /-- Facultades susceptibles de transferencia "por su propia naturaleza". -/
  susceptible : Bool
  norma : Norma
  /-- Prevé la transferencia de medios financieros. -/
  mediosFinancieros : Bool
  /-- Prevé las formas de control que se reserva el Estado. -/
  formasControl : Bool
  deriving Repr, DecidableEq

/-- Art. 150.2: requisitos de la transferencia o delegación.

INTERPRETACIÓN: la susceptibilidad "por su propia naturaleza" es un juicio
material que el checker recibe como dato. Se rechaza derivarla de la lista
del art. 149.1. -/
abbrev transferenciaValida (asumidas : List Materia) (t : Transferencia) : Prop :=
  correspondeAlEstado asumidas t.materia ∧ t.susceptible = true ∧
  t.norma = .leyOrganica ∧ t.mediosFinancieros = true ∧ t.formasControl = true

/-- Art. 150.3: las Cortes aprecian la necesidad de armonizar por mayoría
absoluta de cada Cámara (`c.cortes.mayoriaArmonizacion`). -/
abbrev apreciacionArmonizacion (c : Constitucion) (congreso senado : Votacion) : Prop :=
  c.cortes.mayoriaArmonizacion.cumple congreso ∧ c.cortes.mayoriaArmonizacion.cumple senado

/-- Art. 150.3: ley de armonización, aun sobre materias de competencia
autonómica, cuando lo exija el interés general. -/
abbrev leyArmonizacionValida (c : Constitucion) (interesGeneral : Bool)
    (congreso senado : Votacion) : Prop :=
  interesGeneral = true ∧ apreciacionArmonizacion c congreso senado

/-- Art. 150.3: en el texto en vigor, mayoría absoluta de los miembros de
cada Cámara. -/
theorem armonizacion_vigente (congreso senado : Votacion) :
    apreciacionArmonizacion vigente congreso senado ↔
      2 * congreso.aFavor > congreso.miembros ∧ 2 * senado.aFavor > senado.miembros :=
  Iff.rfl

theorem armonizacion_ejemplo :
    apreciacionArmonizacion vigente ⟨350, 350, 176⟩ ⟨265, 265, 133⟩ ∧
    ¬ apreciacionArmonizacion vigente ⟨350, 350, 175⟩ ⟨265, 265, 133⟩ := by decide

/-- Art. 150.2: una transferencia por ley ordinaria no es válida. -/
theorem transferencia_exige_ley_organica (asumidas : List Materia) (t : Transferencia)
    (h : t.norma = .leyOrdinaria) : ¬ transferenciaValida asumidas t := by
  intro hv
  rw [hv.2.2.1] at h
  cases h

/-! ## Art. 151.2: elaboración del Estatuto por la vía agravada -/

/-- Art. 151.2.1.º: la Asamblea de Parlamentarios aprueba el proyecto por
mayoría absoluta de sus miembros. La mayoría es dato de `c.territorio`. -/
abbrev mayoriaAsamblea151 (c : Constitucion) : Mayoria := c.territorio.mayoriaAsamblea151

/-- Art. 151.2.2.º: plazo de la Comisión Constitucional del Congreso, en
días. -/
abbrev plazoComision (c : Constitucion) : Plazo := c.territorio.comisionConstitucionalMeses * mes

/-- Art. 151.2: los pasos del procedimiento. -/
inductive Paso151 where
  /-- Art. 151.2.1.º: el Gobierno convoca a Diputados y Senadores del ámbito
  para que se constituyan en Asamblea. -/
  | convocatoriaAsamblea
  /-- Art. 151.2.1.º: votación del proyecto en la Asamblea. -/
  | proyectoAsamblea (votacion : Votacion)
  /-- Art. 151.2.2.º: examen en la Comisión Constitucional con la delegación
  de la Asamblea; `dias` hasta el acuerdo y si hubo acuerdo. -/
  | examenComision (dias : Nat) (acuerdo : Bool)
  /-- Art. 151.2.3.º y 5.º: referéndum en las provincias del ámbito. -/
  | referendum (resultados : List ResultadoReferendum)
  /-- Art. 151.2.4.º: voto de ratificación de los plenos de cada Cámara. -/
  | ratificacionCortes (congreso senado : Bool)
  /-- Art. 151.2.5.º: tramitación como proyecto de ley y aprobación por las
  Cortes. -/
  | aprobacionCortes (aprobado : Bool)
  /-- Art. 151.2.4.º: sanción y promulgación por el Rey. -/
  | sancionPromulgacion
  deriving Repr

/-- Art. 151.2: fase del procedimiento tras cada paso. -/
inductive Fase151 where
  | inicio
  | convocada
  | proyectoAprobado
  /-- Acuerdo en la Comisión dentro de plazo (4.º). -/
  | acuerdo
  /-- Sin acuerdo en plazo (5.º). -/
  | sinAcuerdo
  | aprobadoCortes
  | referendado
  | listoSancion
  | promulgado
  | fallido
  deriving Repr, DecidableEq

/-- Art. 151.3: provincias que aprueban el proyecto; entre ellas puede
constituirse la Comunidad aunque otras lo rechacen. -/
def provinciasConstituyentes (rs : List ResultadoReferendum) : List ResultadoReferendum :=
  rs.filter (·.aprobadoValidos)

/-- Arts. 151.2.4.º, 151.2.5.º y 151.3: el referéndum permite seguir.

INTERPRETACIÓN: basta una provincia que apruebe, porque el art. 151.3 dice
que el rechazo de "una o varias" no impide la constitución entre las
restantes. Se rechaza exigir la aprobación en cada provincia, lectura aislada
del 4.º. -/
def algunaAprueba (rs : List ResultadoReferendum) : Bool := !(provinciasConstituyentes rs).isEmpty

/-- Art. 151.2: transición de una fase con un paso. Toda secuencia fuera del
orden del texto lleva a `fallido`.

INTERPRETACIÓN: un acuerdo alcanzado fuera de los dos meses no es "dicho
acuerdo" del 3.º, y el procedimiento sigue por el 5.º. Se rechaza aceptar
acuerdos tardíos. -/
def paso (c : Constitucion) : Fase151 → Paso151 → Fase151
  | .inicio, .convocatoriaAsamblea => .convocada
  | .convocada, .proyectoAsamblea v =>
      if (mayoriaAsamblea151 c).cumple v then .proyectoAprobado else .fallido
  | .proyectoAprobado, .examenComision d a =>
      if a = true ∧ d ≤ plazoComision c then .acuerdo else .sinAcuerdo
  | .acuerdo, .referendum rs => if algunaAprueba rs then .referendado else .fallido
  | .referendado, .ratificacionCortes cg sn =>
      if cg = true ∧ sn = true then .listoSancion else .fallido
  | .sinAcuerdo, .aprobacionCortes ap => if ap = true then .aprobadoCortes else .fallido
  | .aprobadoCortes, .referendum rs => if algunaAprueba rs then .listoSancion else .fallido
  | .listoSancion, .sancionPromulgacion => .promulgado
  | _, _ => .fallido

/-- Art. 151.2: fase final de una secuencia de pasos. -/
def ejecutar (c : Constitucion) (ps : List Paso151) : Fase151 := ps.foldl (paso c) .inicio

/-- Art. 151.2: la secuencia es un procedimiento completo que acaba con la
promulgación del Estatuto. -/
abbrev esProcedimiento151 (c : Constitucion) (ps : List Paso151) : Prop :=
  ejecutar c ps = .promulgado

/-- `fallido` es absorbente: un paso fuera de orden no se subsana. -/
theorem fallido_absorbente (c : Constitucion) : ∀ ps : List Paso151,
    ps.foldl (paso c) .fallido = .fallido
  | [] => rfl
  | p :: ps => by
    have : paso c .fallido p = .fallido := by cases p <;> rfl
    simp only [List.foldl_cons, this]
    exact fallido_absorbente c ps

/-- Solo la sanción y promulgación lleva a `promulgado`. -/
theorem paso_promulgado {c : Constitucion} {s : Fase151} {p : Paso151}
    (h : paso c s p = .promulgado) : p = .sancionPromulgacion := by
  cases s <;> cases p <;> first
    | rfl
    | (simp only [paso] at h; done)
    | (simp only [paso] at h; split at h <;> cases h)
    | cases h

/-- Art. 151.2: todo procedimiento completo termina con la sanción y
promulgación del Rey. -/
theorem promulgacion_ultimo_paso {c : Constitucion} {ps : List Paso151}
    (h : esProcedimiento151 c ps) : ps.getLast? = some .sancionPromulgacion := by
  rcases List.eq_nil_or_concat ps with rfl | ⟨L, b, rfl⟩
  · cases h
  · simp only [List.concat_eq_append] at h ⊢
    simp only [esProcedimiento151, ejecutar, List.foldl_append, List.foldl_cons,
      List.foldl_nil] at h
    rw [paso_promulgado h]
    exact List.getLast?_concat

/-- Art. 151.2.4.º: vía con acuerdo en la Comisión. -/
def ejemploConAcuerdo : List Paso151 :=
  [ .convocatoriaAsamblea, .proyectoAsamblea ⟨40, 38, 30⟩, .examenComision 50 true,
    .referendum [⟨1000, 700, 500⟩, ⟨800, 600, 250⟩], .ratificacionCortes true true,
    .sancionPromulgacion ]

/-- Art. 151.2.5.º: vía sin acuerdo en la Comisión. -/
def ejemploSinAcuerdo : List Paso151 :=
  [ .convocatoriaAsamblea, .proyectoAsamblea ⟨40, 38, 30⟩, .examenComision 60 false,
    .aprobacionCortes true, .referendum [⟨1000, 700, 500⟩], .sancionPromulgacion ]

theorem ejemplos_151 :
    esProcedimiento151 vigente ejemploConAcuerdo ∧ esProcedimiento151 vigente ejemploSinAcuerdo := by
  decide

/-- Art. 151.2.2.º: un acuerdo al día 61 queda fuera de plazo y la vía del
4.º ya no es posible. -/
theorem acuerdo_tardio :
    ¬ esProcedimiento151 vigente
      [ .convocatoriaAsamblea, .proyectoAsamblea ⟨40, 38, 30⟩, .examenComision 61 true,
        .referendum [⟨1000, 700, 500⟩], .ratificacionCortes true true,
        .sancionPromulgacion ] := by
  decide

/-- Art. 151.2.1.º: sin mayoría absoluta de la Asamblea no hay proyecto. -/
theorem asamblea_sin_mayoria :
    ¬ esProcedimiento151 vigente
      [ .convocatoriaAsamblea, .proyectoAsamblea ⟨40, 40, 20⟩, .examenComision 50 true,
        .referendum [⟨1000, 700, 500⟩], .ratificacionCortes true true,
        .sancionPromulgacion ] := by
  decide

/-- Art. 151.3: con todas las provincias en contra no hay Comunidad. -/
theorem referendum_rechazado :
    ¬ esProcedimiento151 vigente
      [ .convocatoriaAsamblea, .proyectoAsamblea ⟨40, 38, 30⟩, .examenComision 50 true,
        .referendum [⟨1000, 700, 300⟩], .ratificacionCortes true true,
        .sancionPromulgacion ] := by
  decide

/-! ## Art. 152: Comunidades de la vía agravada -/

/-- Art. 152.1: organización institucional de un Estatuto del art. 151. -/
structure OrganizacionAutonomica where
  /-- Asamblea Legislativa elegida por sufragio universal. -/
  asambleaSufragioUniversal : Bool
  /-- Representación proporcional que asegure la de las zonas del
  territorio. -/
  representacionProporcional : Bool
  /-- Consejo de Gobierno con funciones ejecutivas y administrativas. -/
  consejoGobierno : Bool
  /-- Quién elige al Presidente. -/
  presidenteElegidoPor : Autoridad
  /-- El Presidente es miembro de la Asamblea. -/
  presidenteMiembroAsamblea : Bool
  /-- Quién nombra al Presidente. -/
  presidenteNombradoPor : Autoridad
  /-- Presidente y Consejo responden políticamente ante la Asamblea. -/
  responsabilidadAnteAsamblea : Bool
  /-- Art. 152.1, párrafo segundo: un Tribunal Superior de Justicia culmina
  la organización judicial en la Comunidad. -/
  tribunalSuperiorJusticia : Bool
  deriving Repr, DecidableEq

/-- Art. 152.1, párrafos primero y segundo: requisitos de la organización
institucional. -/
def organizacion152Valida (o : OrganizacionAutonomica) : Bool :=
  o.asambleaSufragioUniversal && o.representacionProporcional && o.consejoGobierno &&
  o.presidenteElegidoPor == .asambleaComunidad && o.presidenteMiembroAsamblea &&
  o.presidenteNombradoPor == .rey && o.responsabilidadAnteAsamblea &&
  o.tribunalSuperiorJusticia

/-- Art. 152.1, párrafo tercero: una instancia procesal sucesiva es admisible
si radica en la misma Comunidad que el órgano competente en primera
instancia, salvo el Tribunal Supremo (art. 123).

INTERPRETACIÓN: "sin perjuicio de lo dispuesto en el artículo 123" exime
solo las instancias ante el Tribunal Supremo. Se rechaza extender la
excepción a otros órganos de ámbito nacional. -/
def instanciaAdmisible (comunidadPrimera comunidadRecurso : Nat) (tribunalSupremo : Bool) : Bool :=
  tribunalSupremo || comunidadPrimera == comunidadRecurso

theorem presidente_no_designado_por_gobierno :
    organizacion152Valida
      { asambleaSufragioUniversal := true, representacionProporcional := true,
        consejoGobierno := true, presidenteElegidoPor := .gobierno,
        presidenteMiembroAsamblea := true, presidenteNombradoPor := .rey,
        responsabilidadAnteAsamblea := true, tribunalSuperiorJusticia := true } = false := by
  decide

/-! ## Arts. 153-155: control y coerción -/

/-- Art. 153: objetos del control de la actividad de las Comunidades. -/
inductive ObjetoControl where
  /-- Art. 153.a: constitucionalidad de sus disposiciones con fuerza de
  ley. -/
  | normasConFuerzaLey
  /-- Art. 153.b: ejercicio de funciones delegadas del art. 150.2. -/
  | funcionesDelegadas
  /-- Art. 153.c: administración autónoma y normas reglamentarias. -/
  | administracionReglamentos
  /-- Art. 153.d: control económico y presupuestario. -/
  | economicoPresupuestario
  deriving Repr, DecidableEq

/-- Art. 153: órgano que ejerce cada control. -/
def organoControl : ObjetoControl → Autoridad
  | .normasConFuerzaLey => .tribunalConstitucional
  | .funcionesDelegadas => .gobierno
  | .administracionReglamentos => .jurisdiccionContenciosa
  | .economicoPresupuestario => .tribunalCuentas

/-- Art. 153.b: el control del Gobierno requiere dictamen previo del Consejo
de Estado. -/
def requiereDictamenConsejoEstado : ObjetoControl → Bool
  | .funcionesDelegadas => true
  | _ => false

/-- Art. 153: cada control corresponde a un órgano distinto. -/
theorem organos_control_distintos (a b : ObjetoControl) (h : organoControl a = organoControl b) :
    a = b := by
  cases a <;> cases b <;> first | rfl | cases h

/-- Art. 154: el Delegado que dirige la Administración del Estado en la
Comunidad lo nombra el Gobierno. -/
def nombraDelegado : Autoridad := .gobierno

/-- Art. 155.1: datos de una propuesta de medidas de coerción. -/
structure Coercion where
  /-- La Comunidad no cumple sus obligaciones o atenta gravemente al interés
  general de España. -/
  incumplimiento : Bool
  /-- Requerimiento previo al Presidente de la Comunidad. -/
  requerimiento : Bool
  /-- El requerimiento fue atendido. -/
  requerimientoAtendido : Bool
  /-- Votación en el Senado. -/
  senado : Votacion
  deriving Repr

/-- Art. 155.1: el Gobierno puede adoptar las medidas necesarias.

INTERPRETACIÓN: la mayoría absoluta del Senado se cuenta sobre sus miembros
de derecho (`Mayoria.absoluta`), no sobre los presentes. El incumplimiento
y el atentado al interés general son apreciaciones que el checker recibe
como dato. -/
abbrev coercionValida (c : Constitucion) (x : Coercion) : Prop :=
  x.incumplimiento = true ∧ x.requerimiento = true ∧ x.requerimientoAtendido = false ∧
  c.cortes.mayoriaCoercion.cumple x.senado

/-- Art. 155.2: para ejecutar las medidas el Gobierno puede dar instrucciones
a todas las autoridades de las Comunidades; sin medidas aprobadas no hay
instrucciones. -/
abbrev instruccionesPermitidas (c : Constitucion) (x : Coercion) : Prop := coercionValida c x

theorem coercion_sin_requerimiento (c : Constitucion) (x : Coercion)
    (h : x.requerimiento = false) : ¬ coercionValida c x := by
  intro hv
  rw [hv.2.1] at h
  cases h

theorem coercion_vigente :
    coercionValida vigente ⟨true, true, false, ⟨265, 200, 133⟩⟩ ∧
    ¬ coercionValida vigente ⟨true, true, false, ⟨265, 200, 132⟩⟩ ∧
    ¬ coercionValida vigente ⟨true, true, true, ⟨265, 265, 265⟩⟩ := by decide

/-! ## Arts. 156-158: financiación -/

/-- Art. 156.2: funciones en que las Comunidades pueden colaborar con el
Estado en sus recursos tributarios. -/
inductive FuncionTributaria where
  | recaudacion
  | gestion
  | liquidacion
  deriving Repr, DecidableEq

/-- Art. 156.2: las tres funciones de colaboración. -/
def funcionesColaboracion : List FuncionTributaria := [.recaudacion, .gestion, .liquidacion]

/-- Art. 157.1: recursos de las Comunidades Autónomas. -/
inductive RecursoCCAA where
  /-- Art. 157.1.a: impuestos cedidos total o parcialmente. -/
  | impuestoCedido
  /-- Art. 157.1.a: recargos sobre impuestos estatales. -/
  | recargo
  /-- Art. 157.1.a: otras participaciones en los ingresos del Estado. -/
  | participacionIngresos
  /-- Art. 157.1.b: impuestos propios. -/
  | impuestoPropio
  /-- Art. 157.1.b: tasas. -/
  | tasa
  /-- Art. 157.1.b: contribuciones especiales. -/
  | contribucionEspecial
  /-- Art. 157.1.c: transferencias del Fondo de Compensación
  interterritorial. -/
  | fondoCompensacion
  /-- Art. 157.1.c: otras asignaciones de los Presupuestos Generales. -/
  | asignacionPresupuestos
  /-- Art. 157.1.d: rendimientos de su patrimonio. -/
  | rendimientoPatrimonio
  /-- Art. 157.1.d: ingresos de derecho privado. -/
  | ingresoDerechoPrivado
  /-- Art. 157.1.e: operaciones de crédito. -/
  | operacionCredito
  deriving Repr, DecidableEq

/-- Art. 157.1: letra en que aparece cada recurso. -/
def RecursoCCAA.letra : RecursoCCAA → Char
  | .impuestoCedido | .recargo | .participacionIngresos => 'a'
  | .impuestoPropio | .tasa | .contribucionEspecial => 'b'
  | .fondoCompensacion | .asignacionPresupuestos => 'c'
  | .rendimientoPatrimonio | .ingresoDerechoPrivado => 'd'
  | .operacionCredito => 'e'

/-- Art. 157.1: los recursos, en el orden del texto.

INTERPRETACIÓN: "estarán constituidos por" enumera los recursos de forma
cerrada. Se rechaza leer la lista como ejemplificativa. -/
def recursosCCAA : List RecursoCCAA :=
  [ .impuestoCedido, .recargo, .participacionIngresos, .impuestoPropio, .tasa,
    .contribucionEspecial, .fondoCompensacion, .asignacionPresupuestos,
    .rendimientoPatrimonio, .ingresoDerechoPrivado, .operacionCredito ]

theorem recursosCCAA_letras :
    (recursosCCAA.map RecursoCCAA.letra).eraseDups = ['a', 'b', 'c', 'd', 'e'] := by decide

theorem recursosCCAA_completa (r : RecursoCCAA) : r ∈ recursosCCAA := by
  cases r <;> decide

/-- Art. 157.2: una medida tributaria autonómica es admisible si no recae
sobre bienes situados fuera de su territorio ni obstaculiza la libre
circulación de mercancías o servicios. -/
def medidaTributariaAdmitida (bienesFueraTerritorio obstaculizaCirculacion : Bool) : Bool :=
  !bienesFueraTerritorio && !obstaculizaCirculacion

/-- Art. 158.1: criterios de la asignación en los Presupuestos Generales. -/
inductive CriterioAsignacion where
  /-- Volumen de los servicios y actividades estatales asumidos. -/
  | volumenServicios
  /-- Garantía de un nivel mínimo en los servicios públicos fundamentales. -/
  | nivelMinimoServicios
  deriving Repr, DecidableEq

/-- Art. 158.1: los dos criterios de la asignación. -/
def criteriosAsignacion : List CriterioAsignacion := [.volumenServicios, .nivelMinimoServicios]

/-- Art. 158.2: destino del gasto de un fondo. -/
inductive DestinoGasto where
  | inversion
  | corriente
  deriving Repr, DecidableEq

/-- Art. 158.2: beneficiarios posibles del Fondo de Compensación. -/
inductive BeneficiarioFondo where
  | comunidad
  | provincia
  | municipio
  deriving Repr, DecidableEq

/-- Art. 158.2: un Fondo de Compensación. -/
structure FondoCompensacion where
  destino : DestinoGasto
  distribuidoPor : Autoridad
  beneficiarios : List BeneficiarioFondo
  deriving Repr, DecidableEq

/-- Art. 158.2: el Fondo se destina a gastos de inversión y lo distribuyen
las Cortes Generales entre Comunidades y, en su caso, provincias.

INTERPRETACIÓN: "y provincias, en su caso" admite provincias como
beneficiarias pero no exige que las haya; los municipios no lo son. Se
rechaza leer que toda distribución deba incluir provincias. -/
def fondoCompensacionValido (f : FondoCompensacion) : Bool :=
  f.destino == .inversion && f.distribuidoPor == .cortesGenerales &&
  f.beneficiarios.all (fun b => b == .comunidad || b == .provincia)

/-- Arts. 157.1.c y 158.2: las transferencias del Fondo son recurso de las
Comunidades. -/
theorem fondo_es_recurso : RecursoCCAA.fondoCompensacion ∈ recursosCCAA := by decide

theorem fondo_gasto_corriente_invalido :
    fondoCompensacionValido ⟨.corriente, .cortesGenerales, [.comunidad]⟩ = false ∧
    fondoCompensacionValido ⟨.inversion, .gobierno, [.comunidad]⟩ = false ∧
    fondoCompensacionValido ⟨.inversion, .cortesGenerales, [.comunidad, .provincia]⟩ = true := by
  decide

/-! ## Cobertura -/

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloVIII.a137.formalizado "CE78.Reglas.Territorio.gozaAutonomia"
  , TituloVIII.a138_1.declarativo "principio de solidaridad y equilibrio territorial: mandato abierto sin magnitud verificable"
  , TituloVIII.a138_2.declarativo "prohibición de privilegios económicos o sociales: requiere un juicio material sobre el contenido de los Estatutos"
  , TituloVIII.a139_1.declarativo "igualdad de derechos en todo el territorio: principio abierto"
  , TituloVIII.a139_2.declarativo "libertad de circulación y establecimiento: prohibición material sin requisito comprobable"
  , TituloVIII.a140.formalizado "CE78.Reglas.Territorio.alcaldeElegiblePor"
  , TituloVIII.a141_1.formalizado "CE78.Reglas.Territorio.alteracionLimitesProvinciales"
  , TituloVIII.a141_2.declarativo "órgano de gobierno provincial abierto ('u otras Corporaciones de carácter representativo')"
  , TituloVIII.a141_3.declarativo "facultad de crear agrupaciones de municipios sin requisitos"
  , TituloVIII.a141_4.declarativo "administración insular propia: atribución orgánica sin regla verificable"
  , TituloVIII.a142.formalizado "CE78.Reglas.Territorio.fuentesHaciendaLocal"
  , TituloVIII.a143_1.formalizado "CE78.Reglas.Territorio.cumple143_1"
  , TituloVIII.a143_2.formalizado "CE78.Reglas.Territorio.iniciativa143"
  , TituloVIII.a143_3.formalizado "CE78.Reglas.Territorio.puedeReiterar"
  , TituloVIII.a144.formalizado "CE78.Reglas.Territorio.habilita144"
  , TituloVIII.a144_a.formalizado "CE78.Reglas.Territorio.via144a"
  , TituloVIII.a144_b.formalizado "CE78.Reglas.Territorio.via144b"
  , TituloVIII.a144_c.formalizado "CE78.Reglas.Territorio.iniciativaValida"
  , TituloVIII.a145_1.formalizado "CE78.Reglas.Territorio.federacion_prohibida"
  , TituloVIII.a145_2.formalizado "CE78.Reglas.Territorio.regimenAcuerdo"
  , TituloVIII.a146.formalizado "CE78.Reglas.Territorio.asamblea146"
  , TituloVIII.a147_1.declarativo "posición del Estatuto en el ordenamiento: calificación jurídica sin regla verificable"
  , TituloVIII.a147_2.formalizado "CE78.Reglas.Territorio.estatutoCompleto"
  , TituloVIII.a147_2_a.formalizado "CE78.Reglas.Territorio.ContenidoEstatuto.denominacion"
  , TituloVIII.a147_2_b.formalizado "CE78.Reglas.Territorio.ContenidoEstatuto.territorio"
  , TituloVIII.a147_2_c.formalizado "CE78.Reglas.Territorio.ContenidoEstatuto.instituciones"
  , TituloVIII.a147_2_d.formalizado "CE78.Reglas.Territorio.ContenidoEstatuto.competencias"
  , TituloVIII.a147_3.formalizado "CE78.Reglas.Territorio.reformaEstatutoValida"
  , TituloVIII.a148_1.formalizado "CE78.Reglas.Territorio.materiasCCAA"
  , TituloVIII.a148_1_1.formalizado "CE78.Reglas.Territorio.MateriaCCAA.organizacionInstituciones"
  , TituloVIII.a148_1_2.formalizado "CE78.Reglas.Territorio.MateriaCCAA.regimenLocal"
  , TituloVIII.a148_1_3.formalizado "CE78.Reglas.Territorio.MateriaCCAA.ordenacionTerritorio"
  , TituloVIII.a148_1_4.formalizado "CE78.Reglas.Territorio.MateriaCCAA.obrasPublicasComunidad"
  , TituloVIII.a148_1_5.formalizado "CE78.Reglas.Territorio.MateriaCCAA.transporteIntracomunitario"
  , TituloVIII.a148_1_6.formalizado "CE78.Reglas.Territorio.MateriaCCAA.puertosNoComerciales"
  , TituloVIII.a148_1_7.formalizado "CE78.Reglas.Territorio.MateriaCCAA.agriculturaGanaderia"
  , TituloVIII.a148_1_8.formalizado "CE78.Reglas.Territorio.MateriaCCAA.montes"
  , TituloVIII.a148_1_9.formalizado "CE78.Reglas.Territorio.MateriaCCAA.gestionMedioAmbiente"
  , TituloVIII.a148_1_10.formalizado "CE78.Reglas.Territorio.MateriaCCAA.aprovechamientosHidraulicos"
  , TituloVIII.a148_1_11.formalizado "CE78.Reglas.Territorio.MateriaCCAA.pescaInteriorCaza"
  , TituloVIII.a148_1_12.formalizado "CE78.Reglas.Territorio.MateriaCCAA.feriasInteriores"
  , TituloVIII.a148_1_13.formalizado "CE78.Reglas.Territorio.MateriaCCAA.fomentoEconomico"
  , TituloVIII.a148_1_14.formalizado "CE78.Reglas.Territorio.MateriaCCAA.artesania"
  , TituloVIII.a148_1_15.formalizado "CE78.Reglas.Territorio.MateriaCCAA.museosBibliotecas"
  , TituloVIII.a148_1_16.formalizado "CE78.Reglas.Territorio.MateriaCCAA.patrimonioMonumental"
  , TituloVIII.a148_1_17.formalizado "CE78.Reglas.Territorio.MateriaCCAA.culturaLengua"
  , TituloVIII.a148_1_18.formalizado "CE78.Reglas.Territorio.MateriaCCAA.turismo"
  , TituloVIII.a148_1_19.formalizado "CE78.Reglas.Territorio.MateriaCCAA.deporteOcio"
  , TituloVIII.a148_1_20.formalizado "CE78.Reglas.Territorio.MateriaCCAA.asistenciaSocial"
  , TituloVIII.a148_1_21.formalizado "CE78.Reglas.Territorio.MateriaCCAA.sanidadHigiene"
  , TituloVIII.a148_1_22.formalizado "CE78.Reglas.Territorio.MateriaCCAA.vigilanciaPoliciasLocales"
  , TituloVIII.a148_2.formalizado "CE78.Reglas.Territorio.puedeAmpliar"
  , TituloVIII.a149_1.formalizado "CE78.Reglas.Territorio.materiasEstado"
  , TituloVIII.a149_1_1.formalizado "CE78.Reglas.Territorio.MateriaEstado.condicionesBasicasIgualdad"
  , TituloVIII.a149_1_2.formalizado "CE78.Reglas.Territorio.MateriaEstado.nacionalidadExtranjeria"
  , TituloVIII.a149_1_3.formalizado "CE78.Reglas.Territorio.MateriaEstado.relacionesInternacionales"
  , TituloVIII.a149_1_4.formalizado "CE78.Reglas.Territorio.MateriaEstado.defensa"
  , TituloVIII.a149_1_5.formalizado "CE78.Reglas.Territorio.MateriaEstado.administracionJusticia"
  , TituloVIII.a149_1_6.formalizado "CE78.Reglas.Territorio.MateriaEstado.legislacionMercantilPenalProcesal"
  , TituloVIII.a149_1_7.formalizado "CE78.Reglas.Territorio.MateriaEstado.legislacionLaboral"
  , TituloVIII.a149_1_8.formalizado "CE78.Reglas.Territorio.MateriaEstado.legislacionCivil"
  , TituloVIII.a149_1_9.formalizado "CE78.Reglas.Territorio.MateriaEstado.propiedadIntelectual"
  , TituloVIII.a149_1_10.formalizado "CE78.Reglas.Territorio.MateriaEstado.aduanasComercioExterior"
  , TituloVIII.a149_1_11.formalizado "CE78.Reglas.Territorio.MateriaEstado.sistemaMonetario"
  , TituloVIII.a149_1_12.formalizado "CE78.Reglas.Territorio.MateriaEstado.pesasMedidasHora"
  , TituloVIII.a149_1_13.formalizado "CE78.Reglas.Territorio.MateriaEstado.planificacionEconomica"
  , TituloVIII.a149_1_14.formalizado "CE78.Reglas.Territorio.MateriaEstado.haciendaGeneral"
  , TituloVIII.a149_1_15.formalizado "CE78.Reglas.Territorio.MateriaEstado.investigacionCientifica"
  , TituloVIII.a149_1_16.formalizado "CE78.Reglas.Territorio.MateriaEstado.sanidadExterior"
  , TituloVIII.a149_1_17.formalizado "CE78.Reglas.Territorio.MateriaEstado.seguridadSocial"
  , TituloVIII.a149_1_18.formalizado "CE78.Reglas.Territorio.MateriaEstado.regimenAdministraciones"
  , TituloVIII.a149_1_19.formalizado "CE78.Reglas.Territorio.MateriaEstado.pescaMaritima"
  , TituloVIII.a149_1_20.formalizado "CE78.Reglas.Territorio.MateriaEstado.marinaPuertosAeropuertos"
  , TituloVIII.a149_1_21.formalizado "CE78.Reglas.Territorio.MateriaEstado.transportesComunicaciones"
  , TituloVIII.a149_1_22.formalizado "CE78.Reglas.Territorio.MateriaEstado.aguasEnergiaElectrica"
  , TituloVIII.a149_1_23.formalizado "CE78.Reglas.Territorio.MateriaEstado.medioAmbienteBasico"
  , TituloVIII.a149_1_24.formalizado "CE78.Reglas.Territorio.MateriaEstado.obrasPublicasGenerales"
  , TituloVIII.a149_1_25.formalizado "CE78.Reglas.Territorio.MateriaEstado.mineroEnergetico"
  , TituloVIII.a149_1_26.formalizado "CE78.Reglas.Territorio.MateriaEstado.armasExplosivos"
  , TituloVIII.a149_1_27.formalizado "CE78.Reglas.Territorio.MateriaEstado.mediosComunicacion"
  , TituloVIII.a149_1_28.formalizado "CE78.Reglas.Territorio.MateriaEstado.patrimonioCultural"
  , TituloVIII.a149_1_29.formalizado "CE78.Reglas.Territorio.MateriaEstado.seguridadPublica"
  , TituloVIII.a149_1_30.formalizado "CE78.Reglas.Territorio.MateriaEstado.titulosEducacion"
  , TituloVIII.a149_1_31.formalizado "CE78.Reglas.Territorio.MateriaEstado.estadistica"
  , TituloVIII.a149_1_32.formalizado "CE78.Reglas.Territorio.MateriaEstado.autorizacionReferendum"
  , TituloVIII.a149_2.declarativo "servicio de la cultura como deber del Estado: mandato abierto, concurrente con las competencias autonómicas"
  , TituloVIII.a149_3.formalizado "CE78.Reglas.Territorio.correspondeAlEstado"
  , TituloVIII.a150_1.formalizado "CE78.Reglas.Territorio.leyMarcoValida"
  , TituloVIII.a150_2.formalizado "CE78.Reglas.Territorio.transferenciaValida"
  , TituloVIII.a150_3.formalizado "CE78.Reglas.Territorio.leyArmonizacionValida"
  , TituloVIII.a151_1.formalizado "CE78.Reglas.Territorio.iniciativa151"
  , TituloVIII.a151_2.formalizado "CE78.Reglas.Territorio.esProcedimiento151"
  , TituloVIII.a151_2_1.formalizado "CE78.Reglas.Territorio.mayoriaAsamblea151"
  , TituloVIII.a151_2_2.formalizado "CE78.Reglas.Territorio.plazoComision"
  , TituloVIII.a151_2_3.formalizado "CE78.Reglas.Territorio.Paso151.referendum"
  , TituloVIII.a151_2_4.formalizado "CE78.Reglas.Territorio.Paso151.ratificacionCortes"
  , TituloVIII.a151_2_5.formalizado "CE78.Reglas.Territorio.Paso151.aprobacionCortes"
  , TituloVIII.a151_3.formalizado "CE78.Reglas.Territorio.provinciasConstituyentes"
  , TituloVIII.a152_1.formalizado "CE78.Reglas.Territorio.organizacion152Valida"
  , TituloVIII.a152_1_2.formalizado "CE78.Reglas.Territorio.OrganizacionAutonomica.tribunalSuperiorJusticia"
  , TituloVIII.a152_1_3.formalizado "CE78.Reglas.Territorio.instanciaAdmisible"
  , TituloVIII.a152_2.formalizado "CE78.Reglas.Territorio.reformaEstatutoValida"
  , TituloVIII.a152_3.declarativo "facultad estatutaria de crear circunscripciones propias sin requisito verificable"
  , TituloVIII.a153.formalizado "CE78.Reglas.Territorio.organoControl"
  , TituloVIII.a153_a.formalizado "CE78.Reglas.Territorio.ObjetoControl.normasConFuerzaLey"
  , TituloVIII.a153_b.formalizado "CE78.Reglas.Territorio.requiereDictamenConsejoEstado"
  , TituloVIII.a153_c.formalizado "CE78.Reglas.Territorio.ObjetoControl.administracionReglamentos"
  , TituloVIII.a153_d.formalizado "CE78.Reglas.Territorio.ObjetoControl.economicoPresupuestario"
  , TituloVIII.a154.formalizado "CE78.Reglas.Territorio.nombraDelegado"
  , TituloVIII.a155_1.formalizado "CE78.Reglas.Territorio.coercionValida"
  , TituloVIII.a155_2.formalizado "CE78.Reglas.Territorio.instruccionesPermitidas"
  , TituloVIII.a156_1.declarativo "autonomía financiera con principios de coordinación y solidaridad: principio abierto"
  , TituloVIII.a156_2.formalizado "CE78.Reglas.Territorio.funcionesColaboracion"
  , TituloVIII.a157_1.formalizado "CE78.Reglas.Territorio.recursosCCAA"
  , TituloVIII.a157_1_a.formalizado "CE78.Reglas.Territorio.RecursoCCAA.impuestoCedido"
  , TituloVIII.a157_1_b.formalizado "CE78.Reglas.Territorio.RecursoCCAA.impuestoPropio"
  , TituloVIII.a157_1_c.formalizado "CE78.Reglas.Territorio.RecursoCCAA.fondoCompensacion"
  , TituloVIII.a157_1_d.formalizado "CE78.Reglas.Territorio.RecursoCCAA.rendimientoPatrimonio"
  , TituloVIII.a157_1_e.formalizado "CE78.Reglas.Territorio.RecursoCCAA.operacionCredito"
  , TituloVIII.a157_2.formalizado "CE78.Reglas.Territorio.medidaTributariaAdmitida"
  , TituloVIII.a157_3.declarativo "habilitación facultativa a una ley orgánica sin contenido verificable"
  , TituloVIII.a158_1.formalizado "CE78.Reglas.Territorio.criteriosAsignacion"
  , TituloVIII.a158_2.formalizado "CE78.Reglas.Territorio.fondoCompensacionValido" ]

end CE78.Reglas.Territorio
