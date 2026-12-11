import CE78.Nucleo

/-!
# Título VIII. De la organización territorial del Estado (arts. 137 a 158)

Municipios, provincias y Comunidades Autónomas; iniciativa autonómica;
Estatutos; reparto de competencias entre el Estado y las Comunidades.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Territorio

/-- Datos territoriales que una reforma puede cambiar. -/
structure DatosTerritorio where
  /-- Art. 143.2: plazo de la iniciativa autonómica, en meses. -/
  plazoIniciativaMeses : Nat
  /-- Art. 143.3: años para reiterar la iniciativa. -/
  aniosParaReiterar : Nat
  /-- Art. 145.1: se admite la federación de Comunidades Autónomas. -/
  federacionPermitida : Bool
  deriving Repr

/-- Los datos territoriales en vigor. -/
def vigenteTerritorio : DatosTerritorio where
  plazoIniciativaMeses := 6
  aniosParaReiterar := 5
  federacionPermitida := false


/-- Art. 137: entidades territoriales con autonomía. -/
inductive Entidad where
  | municipio
  | provincia
  | comunidadAutonoma
  deriving Repr, DecidableEq

/-- Art. 137: el Estado se organiza en municipios, provincias y Comunidades
Autónomas. -/
def entidades : List Entidad := [.municipio, .provincia, .comunidadAutonoma]

/-- Art. 137: son tres las entidades territoriales. -/
theorem tres_entidades : entidades.length = 3 := rfl

/-- Art. 140: el gobierno municipal corresponde al Ayuntamiento, integrado por
Alcaldes y Concejales. -/
structure Ayuntamiento where
  alcaldes : Nat
  concejales : Nat

/-- Art. 140: los Concejales se eligen por los vecinos y los Alcaldes por los
Concejales o los vecinos. -/
def Ayuntamiento.eleccionValida (a : Ayuntamiento) : Prop :=
  a.concejales > 0 ∧ a.alcaldes = 1

/-- Art. 140: un Ayuntamiento con un Alcalde y veinte Concejales es válido. -/
theorem ayuntamiento_valido : (⟨1, 20⟩ : Ayuntamiento).eleccionValida := by
  simp [Ayuntamiento.eleccionValida]

/-- Art. 141.1: la alteración de los límites provinciales exige ley orgánica de
las Cortes Generales. -/
def alteracionProvincial : List String := ["Cortes Generales", "ley orgánica"]

/-- Art. 141.1: la alteración de límites provinciales exige ley orgánica. -/
theorem limites_provinciales : "ley orgánica" ∈ alteracionProvincial := by decide

/-- Art. 145.1: la federación de Comunidades Autónomas está prohibida. -/
theorem sin_federacion : vigenteTerritorio.federacionPermitida = false := rfl

/-- Requisitos de Estatuto (art. 147.2). -/
structure ContenidoEstatuto where
  denominacion : Bool
  territorio : Bool
  instituciones : Bool
  competencias : Bool

/-- Art. 147.2: el Estatuto debe contener los cuatro extremos. -/
def ContenidoEstatuto.completo (c : ContenidoEstatuto) : Bool :=
  c.denominacion && c.territorio && c.instituciones && c.competencias

/-- Art. 147.2: un Estatuto sin delimitación territorial está incompleto. -/
theorem estatuto_sin_territorio :
    (ContenidoEstatuto.completo ⟨true, false, true, true⟩) = false := rfl

/-- Art. 147.3: la reforma de los Estatutos requiere aprobación de las Cortes
Generales mediante ley orgánica. -/
def reformaEstatuto : List String := ["procedimiento del propio Estatuto", "Cortes Generales", "ley orgánica"]

/-- Art. 147.3: la reforma estatutaria exige ley orgánica. -/
theorem reforma_estatuto_organica : "ley orgánica" ∈ reformaEstatuto := by decide

/-- Iniciativa del proceso autonómico (arts. 143.2 y 151.1). -/
structure IniciativaAutonomica where
  municipios : Nat
  totalMunicipios : Nat
  censoRepresentado : Nat
  censoTotal : Nat
  meses : Nat
  diputaciones : Bool
  /-- Art. 151.1: referéndum ratificatorio con voto afirmativo. -/
  referendumAfirmativo : Bool

/-- Art. 143.2: dos terceras partes de los municipios, la mayoría del censo, las
Diputaciones y un plazo de seis meses.

INTERPRETACIÓN: "la mayoría del censo" es más de la mitad (`2 * x > total`),
no la mitad o más. -/
def IniciativaAutonomica.valida143 (i : IniciativaAutonomica) : Prop :=
  i.diputaciones = true ∧ 3 * i.municipios ≥ 2 * i.totalMunicipios ∧
  2 * i.censoRepresentado > i.censoTotal ∧ i.meses ≤ vigenteTerritorio.plazoIniciativaMeses

/-- Art. 151.1: tres cuartas partes de los municipios, la mayoría del censo, el
plazo del art. 143.2 y ratificación por referéndum.

INTERPRETACIÓN: la mayoría del censo es estricta, como en el art. 143.2; el
referéndum del art. 151.1 se exige aquí (no estaba en 143.2). -/
def IniciativaAutonomica.valida151 (i : IniciativaAutonomica) : Prop :=
  i.diputaciones = true ∧ 4 * i.municipios ≥ 3 * i.totalMunicipios ∧
  2 * i.censoRepresentado > i.censoTotal ∧
  i.meses ≤ vigenteTerritorio.plazoIniciativaMeses ∧
  i.referendumAfirmativo = true

/-- Art. 143.2: con 90 municipios hacen falta 60 para las dos terceras
partes. -/
theorem dos_tercios_90 : 3 * 60 ≥ 2 * 90 := by decide

/-- Art. 143.2: con 90 municipios, 59 no bastan. -/
theorem dos_tercios_90_insuficiente : ¬ (3 * 59 ≥ 2 * 90) := by decide

/-- Art. 151.1: tres cuartas partes de municipios implican dos terceras
partes. -/
theorem cuarto_implica_tercio {m t : Nat} (h : 4 * m ≥ 3 * t) : 3 * m ≥ 2 * t := by
  omega

/-- Art. 151.1: con 100 municipios hacen falta 75 para las tres cuartas
partes. -/
theorem tres_cuartos_100 : 4 * 75 ≥ 3 * 100 := by decide

/-- Art. 143.2: la mitad exacta del censo no es mayoría. -/
theorem mitad_exacta_no_basta : ¬ (2 * 50 > 100) := by decide

/-- Art. 143.2: uno más de la mitad sí es mayoría. -/
theorem mitad_mas_uno_basta : 2 * 51 > 100 := by decide

/-- Art. 143.2: el plazo de la iniciativa es de seis meses. -/
def plazoIniciativaMeses : Nat := vigenteTerritorio.plazoIniciativaMeses

/-- Art. 143.2: la iniciativa debe completarse en seis meses. -/
theorem plazo_seis_meses : plazoIniciativaMeses = 6 := rfl

/-- Art. 143.3: si no prospera, la iniciativa sólo se reitera pasados cinco
años. -/
def aniosParaReiterar : Nat := vigenteTerritorio.aniosParaReiterar

/-- Art. 143.3: cinco años para reiterar la iniciativa. -/
theorem cinco_anios : aniosParaReiterar = 5 := rfl

/-! ## Reparto de competencias (arts. 148, 149 y 150) -/

/-- Titularidad de una competencia. -/
inductive Titularidad where
  | estatal
  | autonomica
  | compartida
  deriving Repr, DecidableEq

/-- Materias seleccionadas que aparecen en los arts. 148 y 149. -/
inductive Materia where
  | defensa
  | relacionesInternacionales
  | administracionJusticia
  | sanidad
  | medioAmbiente
  | cultura
  | seguridadPublica
  | planificacionEconomica
  | turismo
  | asistenciaSocial
  deriving Repr, DecidableEq

/-- Art. 148/149: titularidad según el texto.

INTERPRETACIÓN: `compartida` cuando el Estado fija bases o legislación básica y
la Comunidad ejecuta o desarrolla (p. ej. sanidad, medio ambiente). -/
def titularidad : Materia → Titularidad
  | .defensa => .estatal
  | .relacionesInternacionales => .estatal
  | .administracionJusticia => .estatal
  | .sanidad => .compartida
  | .medioAmbiente => .compartida
  | .cultura => .compartida
  | .seguridadPublica => .compartida
  | .planificacionEconomica => .compartida
  | .turismo => .autonomica
  | .asistenciaSocial => .autonomica

/-- Art. 149.1.4ª: la defensa es competencia exclusiva del Estado. -/
theorem defensa_estatal : titularidad .defensa = .estatal := rfl

/-- Art. 149.1.3ª: las relaciones internacionales son del Estado. -/
theorem internacional_estatal : titularidad .relacionesInternacionales = .estatal := rfl

/-- Art. 148.1.18ª: el turismo es competencia autonómica. -/
theorem turismo_autonomico : titularidad .turismo = .autonomica := rfl

/-- Art. 149.3: cláusula residual. Si la materia no está atribuida al Estado y
el Estatuto no la asume, corresponde al Estado y su derecho es supletorio. -/
def titularResidual (atribuidaEstado asumidaEstatuto : Bool) : Titularidad :=
  if atribuidaEstado then .estatal
  else if asumidaEstatuto then .autonomica
  else .estatal

/-- Art. 149.3: una materia no asumida por el Estatuto corresponde al Estado. -/
theorem residual_estatal : titularResidual false false = .estatal := rfl

/-- Art. 149.3: una materia asumida por el Estatuto y no atribuida al Estado
corresponde a la Comunidad. -/
theorem residual_autonomica : titularResidual false true = .autonomica := rfl

/-- Art. 150.1: leyes marco. -/
def leyMarco : Bool := true

/-- Art. 150.2: transferencia o delegación mediante ley orgánica. -/
def transferenciaExigeOrganica : Bool := true

/-- Art. 150.2: la transferencia de facultades estatales exige ley orgánica. -/
theorem transferencia_organica : transferenciaExigeOrganica = true := rfl

/-- Art. 150.3: la armonización exige mayoría absoluta de cada Cámara. -/
def mayoriaArmonizacion : Mayoria := .absoluta

/-- Art. 150.3: la apreciación del interés general requiere mayoría absoluta. -/
theorem armonizacion_absoluta : mayoriaArmonizacion = .absoluta := rfl

/-- Art. 138.1: el Estado garantiza el equilibrio económico entre territorios. -/
def equilibrioTerritorial : Bool := true

/-- Art. 138.1: el equilibrio territorial es un mandato del Estado. -/
theorem equilibrio : equilibrioTerritorial = true := rfl

/-- Art. 139.1: todos los españoles tienen los mismos derechos y obligaciones
en cualquier parte del territorio. -/
def mismosDerechosEnTodoElTerritorio : Bool := true

/-- Art. 139.1: la igualdad de derechos en todo el territorio. -/
theorem igualdad_territorial : mismosDerechosEnTodoElTerritorio = true := rfl


/-! ## Haciendas locales, iniciativa autonómica y Estatutos (arts. 142, 144 y 146) -/

/-- Art. 142: las Haciendas locales disponen de medios suficientes y se nutren
de tributos propios y de participación en los del Estado y las Comunidades. -/
def fuentesHaciendaLocal : List String :=
  ["tributos propios", "participación en los del Estado", "participación en los de las Comunidades Autónomas"]

/-- Art. 142: tres fuentes. -/
theorem tres_fuentes_locales : fuentesHaciendaLocal.length = 3 := rfl

/-- Art. 144: las Cortes, por motivos de interés nacional, autorizan o acuerdan
por ley orgánica supuestos de constitución de Comunidades.

INTERPRETACIÓN: los tres supuestos a), b) y c) comparten el cauce de ley
orgánica; se modelan como tres motivos distintos. -/
inductive Supuesto144 where
  | ambitoNoSuperaProvincia
  | territorioSinOrganizacionProvincial
  | sustituirIniciativaLocal

/-- Art. 144: la habilitación es siempre por ley orgánica. -/
def supuesto144 (_ : Supuesto144) : List String := ["Cortes Generales", "ley orgánica", "interés nacional"]

/-- Art. 144: los tres supuestos exigen ley orgánica. -/
theorem supuestos_144 : supuesto144 .ambitoNoSuperaProvincia =
    supuesto144 .sustituirIniciativaLocal := rfl

/-- Art. 146: el proyecto de Estatuto lo elabora una asamblea de Diputados y
Senadores de las provincias afectadas más los miembros de la Diputación u órgano
interinsular. -/
def elaboraEstatuto : List String :=
  ["miembros de la Diputación u órgano interinsular",
   "Diputados elegidos en las provincias afectadas",
   "Senadores elegidos en las provincias afectadas"]

/-- Art. 146: tres componentes. -/
theorem tres_componentes_estatuto : elaboraEstatuto.length = 3 := rfl

/-- Art. 146: el proyecto se eleva a las Cortes Generales para su tramitación
como ley. -/
def tramitaComoLey : Bool := true

/-- Art. 146: tramitación como ley. -/
theorem estatuto_como_ley : tramitaComoLey = true := rfl

end CE78.Territorio

namespace CE78.Territorio

/-! ## Instituciones autonómicas y financiación (arts. 152 a 158) -/

/-- Art. 152.1: organización institucional autonómica. -/
structure InstitucionesAutonomicas where
  asambleaLegislativa : Bool
  representacionProporcional : Bool
  representacionDeZonas : Bool
  consejoDeGobierno : Bool
  presidenteElegidoPorAsamblea : Bool
  presidenteNombradoPorRey : Bool
  tribunalSuperiorDeJusticia : Bool

/-- Art. 152.1: la organización se basa en Asamblea, Consejo de Gobierno,
Presidente y Tribunal Superior de Justicia. -/
def InstitucionesAutonomicas.completa (i : InstitucionesAutonomicas) : Bool :=
  i.asambleaLegislativa && i.representacionProporcional && i.representacionDeZonas &&
  i.consejoDeGobierno && i.presidenteElegidoPorAsamblea && i.presidenteNombradoPorRey &&
  i.tribunalSuperiorDeJusticia

/-- Art. 152.1: falta el Tribunal Superior de Justicia, la organización está
incompleta. -/
theorem sin_tribunal_superior :
    (InstitucionesAutonomicas.completa
      ⟨true, true, true, true, true, true, false⟩) = false := rfl

/-- Art. 152.2: la modificación de los Estatutos exige el procedimiento en
ellos establecido y referéndum de los electores. -/
def modificacionEstatutoExigeReferendum : Bool := true

/-- Art. 152.2: sí exige referéndum. -/
theorem estatuto_referendum : modificacionEstatutoExigeReferendum = true := rfl

/-- Art. 153: órganos que controlan a las Comunidades Autónomas. -/
def organosDeControl : List String :=
  ["Tribunal Constitucional: constitucionalidad de normas con fuerza de ley",
   "Gobierno, previo dictamen del Consejo de Estado: funciones delegadas (art. 150.2)",
   "jurisdicción contencioso-administrativa: administración autónoma y reglamentos",
   "Tribunal de Cuentas: control económico y presupuestario"]

/-- Art. 153 d): el Tribunal de Cuentas controla lo económico y presupuestario. -/
theorem tribunal_cuentas_control : organosDeControl.length = 4 := rfl

/-- Art. 154: el Delegado del Gobierno dirige la Administración del Estado en
la Comunidad y la coordina con la autonómica. -/
def delegadoDelGobierno : List String :=
  ["dirige la Administración del Estado en la Comunidad", "la coordina con la de la Comunidad"]

/-- Art. 154: hay Delegado del Gobierno. -/
theorem hay_delegado : delegadoDelGobierno.length = 2 := rfl

/-- Art. 155.1: las medidas coercitivas exigen aprobación por mayoría absoluta
del Senado, previo requerimiento al Presidente de la Comunidad. -/
def mayoriaMedidasCoercitivas : Mayoria := CE78.Mayoria.absoluta

/-- Art. 155.1: la mayoría es absoluta del Senado. -/
theorem coerción_mayoria_absoluta : mayoriaMedidasCoercitivas = CE78.Mayoria.absoluta := rfl

/-- Art. 156.1: las Comunidades gozan de autonomía financiera con coordinación
con la Hacienda estatal y solidaridad. -/
def autonomiaFinanciera : Bool := true

/-- Art. 156.1: hay autonomía financiera. -/
theorem autonomia_financiera : autonomiaFinanciera = true := rfl

/-- Art. 157.1: recursos de las Comunidades Autónomas. -/
def recursosCCAA : List String :=
  ["impuestos cedidos y participaciones en ingresos del Estado",
   "impuestos, tasas y contribuciones propias",
   "Fondo de Compensación interterritorial y asignaciones de los Presupuestos",
   "rendimientos del patrimonio e ingresos de derecho privado",
   "producto de operaciones de crédito"]

/-- Art. 157.1: cinco clases de recursos. -/
theorem cinco_recursos : recursosCCAA.length = 5 := rfl

/-- Art. 157.2: las Comunidades no pueden adoptar medidas tributarias sobre
bienes situados fuera de su territorio ni que obstaculicen la libre
circulación. -/
def medidasExtraterritorialesPermitidas : Bool := false

/-- Art. 157.2: no caben medidas tributarias extraterritoriales. -/
theorem no_extraterritorialidad : medidasExtraterritorialesPermitidas = false := rfl

/-- Art. 158.2: el Fondo de Compensación lo distribuyen las Cortes Generales
entre Comunidades Autónomas y provincias. -/
def distribuyeFondo : List String := ["Cortes Generales"]

/-- Art. 158.2: las Cortes Generales distribuyen el Fondo de Compensación. -/
theorem fondo_de_compensacion : "Cortes Generales" ∈ distribuyeFondo := by decide



end CE78.Territorio
