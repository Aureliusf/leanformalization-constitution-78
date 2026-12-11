import CE78.Nucleo

/-!
# Título II. De la Corona (arts. 56 a 65)

Modela la sucesión hereditaria, la Regencia, la tutela y las funciones del Rey
sujetas a refrendo.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Corona

/-- Candidato a la sucesión con los criterios del art. 57.1. -/
structure Sucesor where
  /-- Línea de sucesión: menor es anterior. -/
  linea : Nat
  /-- Grado de parentesco: menor es más próximo. -/
  grado : Nat
  /-- Sexo a efectos de sucesión: 0 varón, 1 mujer. El art. 57.1 prefiere al
  varón. -/
  sexo : Nat
  /-- Edad: mayor es más edad. -/
  edad : Nat
  deriving Repr, DecidableEq

/-- Art. 57.1: preferencia por línea anterior, luego grado más próximo, luego
varón, luego mayor edad. -/
def prefiere (a b : Sucesor) : Bool :=
  a.linea < b.linea ||
  (a.linea == b.linea &&
    (a.grado < b.grado ||
      (a.grado == b.grado &&
        (a.sexo < b.sexo || (a.sexo == b.sexo && a.edad > b.edad)))))

/-- Art. 57.1: nadie se prefiere a sí mismo. -/
theorem prefiere_irrefl (a : Sucesor) : prefiere a a = false := by
  simp [prefiere]

/-- Art. 57.1: la preferencia es asimétrica. -/
theorem prefiere_asimetrica (a b : Sucesor) (h : prefiere a b = true) :
    prefiere b a = false := by
  rw [Bool.eq_false_iff]
  intro h'
  simp only [prefiere, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h h'
  
  omega

/-- Art. 57.1: el varón se prefiere a la mujer en el mismo grado y línea. -/
theorem varon_preferido : prefiere ⟨0, 0, 0, 20⟩ ⟨0, 0, 1, 30⟩ = true := by decide

/-- Art. 57.1: la línea anterior se prefiere a la posterior. -/
theorem linea_preferida : prefiere ⟨0, 5, 1, 10⟩ ⟨1, 0, 0, 50⟩ = true := by decide

/-- Art. 57.1: dentro de la misma línea, el grado más próximo. -/
theorem grado_preferido : prefiere ⟨0, 1, 1, 10⟩ ⟨0, 2, 0, 50⟩ = true := by decide

/-- Datos de la Corona que una reforma puede cambiar. -/
structure DatosCorona where
  /-- Art. 56.2: título del Jefe del Estado. -/
  titulo : String
  /-- Art. 56.3: la persona del Rey es inviolable. -/
  inviolable : Bool
  /-- Art. 56.3: los actos del Rey necesitan refrendo. -/
  refrendoObligatorio : Bool
  /-- Art. 57.1: la Corona es hereditaria. -/
  hereditaria : Bool
  /-- Art. 57.1: orden de preferencia del varón sobre la mujer. -/
  varonPreferido : Bool
  /-- Art. 58: el consorte no asume funciones constitucionales salvo Regencia. -/
  consorteSinFunciones : Bool
  /-- Art. 59.3: número de regentes posibles. -/
  regentesPosibles : List Nat
  /-- Art. 59.4: para la Regencia se exige ser español. -/
  regenciaEspanol : Bool
  /-- Art. 59.4: para la Regencia se exige mayoría de edad. -/
  regenciaMayorEdad : Bool
  /-- Art. 62: funciones del Rey. -/
  funciones : List String
  deriving Repr

/-- La Corona en vigor. -/
def vigente : DatosCorona where
  titulo := "Rey de España"
  inviolable := true
  refrendoObligatorio := true
  hereditaria := true
  varonPreferido := true
  consorteSinFunciones := true
  regentesPosibles := [1, 3, 5]
  regenciaEspanol := true
  regenciaMayorEdad := true
  funciones :=
    ["sancionar y promulgar las leyes", "convocar y disolver las Cortes Generales y convocar elecciones",
     "convocar a referéndum", "proponer y nombrar al Presidente del Gobierno",
     "nombrar y separar a los miembros del Gobierno", "expedir decretos y conferir empleos",
     "ser informado de los asuntos de Estado y presidir el Consejo de Ministros",
     "mando supremo de las Fuerzas Armadas", "ejercer el derecho de gracia",
     "Alto Patronazgo de las Reales Academias"]

/-- Art. 56.3: la persona del Rey es inviolable. -/
theorem rey_inviolable : vigente.inviolable = true := rfl

/-- Art. 56.3: sin refrendo los actos del Rey carecen de validez. -/
theorem refrendo_necesario : vigente.refrendoObligatorio = true := rfl

/-- Art. 59.3: la Regencia se compone de una, tres o cinco personas. -/
theorem regencia_valida (n : Nat) (h : n ∈ vigente.regentesPosibles) :
    n = 1 ∨ n = 3 ∨ n = 5 := by
  simp [vigente] at h
  
  omega

/-- Art. 59.3: una Regencia de dos personas no es posible. -/
theorem regencia_dos_invalida : 2 ∉ vigente.regentesPosibles := by decide

/-- Art. 59.4: la Regencia exige nacionalidad española y mayoría de edad. -/
theorem requisitos_regencia : vigente.regenciaEspanol = true ∧
    vigente.regenciaMayorEdad = true := ⟨rfl, rfl⟩

/-- Art. 57.1: la Corona es hereditaria. -/
theorem corona_hereditaria : vigente.hereditaria = true := rfl

/-- Art. 62 a): una de las funciones del Rey es sancionar y promulgar las
leyes. -/
theorem sancionar_promulgar : "sancionar y promulgar las leyes" ∈ vigente.funciones := by
  decide

end CE78.Corona
