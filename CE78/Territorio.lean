import CE78.Nucleo

/-!
# Título VIII. De la organización territorial del Estado (arts. 137 a 158)

Municipios, provincias y Comunidades Autónomas; iniciativa autonómica;
Estatutos; reparto de competencias entre el Estado y las Comunidades.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Territorio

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

/-- Art. 145.1: no se admite la federación de Comunidades Autónomas. -/
def federacionPermitida : Bool := false

/-- Art. 145.1: la federación de Comunidades Autónomas está prohibida. -/
theorem sin_federacion : federacionPermitida = false := rfl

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

/-- Art. 143.2: dos terceras partes de los municipios, la mayoría del censo, las
Diputaciones y un plazo de seis meses. -/
def IniciativaAutonomica.valida143 (i : IniciativaAutonomica) : Prop :=
  i.diputaciones = true ∧ 3 * i.municipios ≥ 2 * i.totalMunicipios ∧
  2 * i.censoRepresentado ≥ i.censoTotal ∧ i.meses ≤ 6

/-- Art. 151.1: tres cuartas partes de los municipios y la mayoría del censo,
sin el plazo de cinco años. -/
def IniciativaAutonomica.valida151 (i : IniciativaAutonomica) : Prop :=
  i.diputaciones = true ∧ 4 * i.municipios ≥ 3 * i.totalMunicipios ∧
  2 * i.censoRepresentado ≥ i.censoTotal

/-- Art. 143.2: con 90 municipios hacen falta 60 para las dos terceras
partes. -/
theorem dos_tercios_90 : 3 * 60 ≥ 2 * 90 := by decide

/-- Art. 143.2: con 90 municipios, 59 no bastan. -/
theorem dos_tercios_90_insuficiente : ¬ (3 * 59 ≥ 2 * 90) := by decide

/-- Art. 151.1: con 100 municipios hacen falta 75 para las tres cuartas
partes. -/
theorem tres_cuartos_100 : 4 * 75 ≥ 3 * 100 := by decide

/-- Art. 143.2: el plazo de la iniciativa es de seis meses. -/
def plazoIniciativaMeses : Nat := 6

/-- Art. 143.2: la iniciativa debe completarse en seis meses. -/
theorem plazo_seis_meses : plazoIniciativaMeses = 6 := rfl

/-- Art. 143.3: si no prospera, la iniciativa sólo se reitera pasados cinco
años. -/
def aniosParaReiterar : Nat := 5

/-- Art. 143.3: cinco años para reiterar la iniciativa. -/
theorem cinco_anios : aniosParaReiterar = 5 := rfl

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

end CE78.Territorio
