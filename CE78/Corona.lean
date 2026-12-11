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

/-- Art. 57.1: clave de sexo según se prefiera o no al varón. -/
def claveSexo : Bool → Sucesor → Nat
  | true, s => s.sexo
  | false, _ => 0

/-- Art. 57.1: preferencia por línea anterior, luego grado más próximo, luego
sexo (si se prefiere al varón), luego mayor edad. -/
def prefiere (varonPreferido : Bool) (a b : Sucesor) : Bool :=
  a.linea < b.linea ||
  (a.linea == b.linea &&
    (a.grado < b.grado ||
      (a.grado == b.grado &&
        (claveSexo varonPreferido a < claveSexo varonPreferido b ||
          (claveSexo varonPreferido a == claveSexo varonPreferido b &&
            a.edad > b.edad)))))

/-- Art. 57.1: nadie se prefiere a sí mismo. -/
theorem prefiere_irrefl (v : Bool) (a : Sucesor) : prefiere v a a = false := by
  simp [prefiere]

/-- Art. 57.1: la preferencia es asimétrica. -/
theorem prefiere_asimetrica (v : Bool) (a b : Sucesor) (h : prefiere v a b = true) :
    prefiere v b a = false := by
  rw [Bool.eq_false_iff]
  intro h'
  simp only [prefiere, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq,
    decide_eq_true_eq] at h h'
  omega

/-- Art. 57.1: la preferencia sucesoria es transitiva. -/
theorem prefiere_transitiva (v : Bool) (a b c : Sucesor) (hab : prefiere v a b = true)
    (hbc : prefiere v b c = true) : prefiere v a c = true := by
  simp only [prefiere, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq,
    decide_eq_true_eq] at hab hbc ⊢
  omega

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

/-- La preferencia sucesoria del texto en vigor: lee
`DatosCorona.varonPreferido`. -/
def prefiereVigente (a b : Sucesor) : Bool := prefiere vigente.varonPreferido a b

/-- Art. 57.1: el varón se prefiere a la mujer en el mismo grado y línea. -/
theorem varon_preferido : prefiereVigente ⟨0, 0, 0, 20⟩ ⟨0, 0, 1, 30⟩ = true := by decide

/-- Art. 57.1: la línea anterior se prefiere a la posterior. -/
theorem linea_preferida : prefiereVigente ⟨0, 5, 1, 10⟩ ⟨1, 0, 0, 50⟩ = true := by decide

/-- Art. 57.1: dentro de la misma línea, el grado más próximo. -/
theorem grado_preferido : prefiereVigente ⟨0, 1, 1, 10⟩ ⟨0, 2, 0, 50⟩ = true := by decide

/-- Si no se prefiere al varón, una mujer mayor se prefiere a un varón más joven
en el mismo grado y línea. -/
theorem sin_preferencia_varon : prefiere false ⟨0, 0, 1, 30⟩ ⟨0, 0, 0, 20⟩ = true := by decide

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


/-! ## Juramento, tratados y refrendo (arts. 61, 63 y 64) -/

/-- Art. 61: juramento del Rey, del Príncipe heredero y del Regente. -/
structure Juramento where
  guardaConstitucion : Bool
  respetaDerechosCiudadanos : Bool
  respetaCCAA : Bool
  /-- Art. 61.2: el Príncipe y el Regente juran además fidelidad al Rey. -/
  fidelidadAlRey : Bool
  /-- Art. 61.2: es Príncipe o Regente (no el Rey). -/
  esPrincipeORegente : Bool

/-- Art. 61: el juramento es válido si cubre la Constitución, los derechos y
las Comunidades Autónomas, y si el Príncipe o Regente añade fidelidad. -/
def Juramento.valido (j : Juramento) : Bool :=
  j.guardaConstitucion && j.respetaDerechosCiudadanos && j.respetaCCAA &&
  (!j.esPrincipeORegente || j.fidelidadAlRey)

/-- Art. 61.2: el Príncipe heredero jura fidelidad al Rey; sin ella el
juramento no es válido. -/
theorem principe_sin_fidelidad :
    (Juramento.valido ⟨true, true, true, false, true⟩) = false := rfl

/-- Art. 63.3: declarar la guerra y hacer la paz exige previa autorización de
las Cortes Generales. -/
def guerraPermitida (autorizaCortes : Bool) : Bool := autorizaCortes

/-- Art. 63.3: sin autorización de las Cortes no se declara la guerra. -/
theorem guerra_sin_cortes : guerraPermitida false = false := rfl

/-- Art. 63.2: el Rey manifiesta el consentimiento del Estado en los tratados. -/
def manifiestaTratados : Bool := true

/-- Art. 63.2: el Rey manifiesta el consentimiento internacional. -/
theorem rey_tratados : manifiestaTratados = true := rfl

/-- Art. 64: refrendantes de los actos del Rey. -/
inductive ActoReal where
  | ordinario
  | propuestaPresidenteGobierno
  | nombramientoPresidenteGobierno
  | disolucion99

/-- Art. 64.1: refrendante de cada acto. `serMinistroCompetente` indica si hay
ministro competente para los actos ordinarios. -/
def refrendante : ActoReal → Bool → String
  | .ordinario, true => "Presidente del Gobierno y Ministro competente"
  | .ordinario, false => "Presidente del Gobierno"
  | .propuestaPresidenteGobierno, _ => "Presidente del Congreso"
  | .nombramientoPresidenteGobierno, _ => "Presidente del Congreso"
  | .disolucion99, _ => "Presidente del Congreso"

/-- Art. 64.1: la propuesta y el nombramiento del Presidente y la disolución del
art. 99 los refrenda el Presidente del Congreso. -/
theorem refrendo_presidente_congreso :
    refrendante .propuestaPresidenteGobierno false = "Presidente del Congreso" ∧
    refrendante .nombramientoPresidenteGobierno false = "Presidente del Congreso" ∧
    refrendante .disolucion99 false = "Presidente del Congreso" := ⟨rfl, rfl, rfl⟩

/-- Art. 64.2: de los actos del Rey responden quienes los refrendan. -/
def responsabilidadRefrendante : Bool := true

/-- Art. 64.2: la responsabilidad es de los refrendantes. -/
theorem responsabilidad_refrendantes : responsabilidadRefrendante = true := rfl


/-! ## Tutoría y Casa del Rey (arts. 60 y 65) -/

/-- Art. 60.1: tutor del Rey menor. Puede ser el nombrado en testamento por el
Rey difunto, el padre o la madre viudos, o quien nombren las Cortes. -/
inductive Tutor where
  | testamentario
  | padreMadreViudos
  | cortesGenerales

/-- Art. 60.1: requisitos del tutor testamentario (mayor de edad y español de
nacimiento). -/
structure TutorTestamentario where
  mayorEdad : Bool
  espanolNacimiento : Bool

/-- Art. 60.1: el tutor testamentario debe cumplir ambos requisitos. -/
def TutorTestamentario.valido (t : TutorTestamentario) : Bool :=
  t.mayorEdad && t.espanolNacimiento

/-- Art. 60.1: sin españolía de nacimiento no vale. -/
theorem tutor_no_espanol : (TutorTestamentario.valido ⟨true, false⟩) = false := rfl

/-- Art. 60.1: Regente y tutor sólo se acumulan en padre, madre o ascendientes
directos. -/
def acumulaRegenciaTutela (esAscendienteDirecto : Bool) : Bool := esAscendienteDirecto

/-- Art. 60.1: un ascendiente directo puede acumular ambos cargos. -/
theorem regencia_tutela_ascendiente : acumulaRegenciaTutela true = true := rfl

/-- Art. 60.2: la tutela es incompatible con todo cargo o representación
política. -/
def tutelaIncompatibleConPolitica : Bool := true

/-- Art. 60.2: incompatibilidad de tutela y política. -/
theorem tutela_incompatible : tutelaIncompatibleConPolitica = true := rfl

/-- Art. 65.1: el Rey recibe una cantidad global y la distribuye libremente. -/
def cantidadGlobalCasaRey : Bool := true

/-- Art. 65.1: hay cantidad global. -/
theorem cantidad_global : cantidadGlobalCasaRey = true := rfl

/-- Art. 65.2: el Rey nombra y releva libremente a los miembros civiles y
militares de su Casa. -/
def reyNombraSuCasa : Bool := true

/-- Art. 65.2: sí nombra libremente. -/
theorem rey_casa : reyNombraSuCasa = true := rfl
end CE78.Corona
