import CE78.Nucleo

/-!
# Título preliminar (arts. 1 a 9)

Datos básicos del Estado: forma política, soberanía, lenguas, bandera, capital,
partidos y sindicatos, Fuerzas Armadas y principios del ordenamiento.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Preliminar

/-- Art. 1.3: formas políticas que el texto contempla. -/
inductive FormaPolitica where
  | monarquiaParlamentaria
  | republica
  deriving Repr, DecidableEq

/-- Art. 1.2: titular de la soberanía. -/
inductive Soberania where
  | nacional
  | popular
  deriving Repr, DecidableEq

/-- Datos del Título preliminar que una reforma puede cambiar. -/
structure DatosPreliminar where
  /-- Art. 1.1: el Estado es social y democrático de Derecho. -/
  estadoSocialDemocratico : Bool
  /-- Art. 1.2: la soberanía reside en el pueblo español. -/
  soberania : Soberania
  /-- Art. 1.2: titular de la soberanía. -/
  titularSoberania : String
  /-- Art. 1.3. -/
  forma : FormaPolitica
  /-- Art. 2: se reconoce el derecho a la autonomía. -/
  derechoAutonomia : Bool
  /-- Art. 2: se afirma la unidad de la Nación. -/
  unidadNacion : Bool
  /-- Art. 3.1: el castellano es lengua oficial del Estado. -/
  castellanoOficial : Bool
  /-- Art. 3.2: cabe cooficialidad en las Comunidades Autónomas. -/
  lenguasCooficialesEnCCAA : Bool
  /-- Art. 4.1: anchura de la franja amarilla respecto de cada roja. -/
  proporcionAmarilla : Nat
  /-- Art. 4.1: número de franjas horizontales. -/
  franjas : Nat
  /-- Art. 5. -/
  capital : String
  /-- Art. 6: los partidos deben tener estructura democrática. -/
  partidosDemocraticos : Bool
  /-- Art. 7: los sindicatos deben tener estructura democrática. -/
  sindicatosDemocraticos : Bool
  /-- Art. 8.1: ramas de las Fuerzas Armadas. -/
  ramasFuerzasArmadas : List String
  /-- Art. 9.3: principios garantizados. -/
  principios : List String
  deriving Repr

/-- El Título preliminar en vigor. -/
def vigente : DatosPreliminar where
  estadoSocialDemocratico := true
  soberania := .nacional
  titularSoberania := "pueblo español"
  forma := .monarquiaParlamentaria
  derechoAutonomia := true
  unidadNacion := true
  castellanoOficial := true
  lenguasCooficialesEnCCAA := true
  proporcionAmarilla := 2
  franjas := 3
  capital := "Madrid"
  partidosDemocraticos := true
  sindicatosDemocraticos := true
  ramasFuerzasArmadas := ["Ejército de Tierra", "Armada", "Ejército del Aire"]
  principios :=
    ["legalidad", "jerarquía normativa", "publicidad de las normas",
     "irretroactividad de las disposiciones sancionadoras no favorables o restrictivas de derechos individuales",
     "seguridad jurídica", "responsabilidad", "interdicción de la arbitrariedad de los poderes públicos"]

/-- Art. 1.2: la soberanía nacional reside en el pueblo español. -/
theorem soberania_en_el_pueblo : vigente.soberania = .nacional ∧
    vigente.titularSoberania = "pueblo español" := ⟨rfl, rfl⟩

/-- Art. 1.3: la forma política es la Monarquía parlamentaria. -/
theorem forma_monarquia_parlamentaria : vigente.forma = .monarquiaParlamentaria := rfl

/-- Art. 5: la capital es Madrid. -/
theorem capital_madrid : vigente.capital = "Madrid" := rfl

/-- Art. 4.1: la franja amarilla es de doble anchura que cada roja. -/
theorem amarilla_doble : vigente.proporcionAmarilla = 2 := rfl

/-- Art. 8.1: las Fuerzas Armadas tienen tres ramas. -/
theorem tres_ramas : vigente.ramasFuerzasArmadas.length = 3 := rfl

/-- Art. 9.3: la Constitución garantiza el principio de legalidad. -/
theorem legalidad_garantizada : "legalidad" ∈ vigente.principios := by decide

/-- Art. 9.3: garantiza la irretroactividad de las disposiciones sancionadoras
no favorables o restrictivas de derechos individuales. -/
theorem irretroactividad_garantizada :
    "irretroactividad de las disposiciones sancionadoras no favorables o restrictivas de derechos individuales"
      ∈ vigente.principios := by decide

/-- Art. 9.1: la Constitución vincula a ciudadanos y poderes públicos. -/
def sujetosAOrdenamiento : List String := ["ciudadanos", "poderes públicos"]

/-- Art. 2: unidad de la Nación y derecho a la autonomía no son datos
alternativos; el texto afirma ambos. -/
theorem unidad_y_autonomia : vigente.unidadNacion = true ∧
    vigente.derechoAutonomia = true := ⟨rfl, rfl⟩

end CE78.Preliminar
