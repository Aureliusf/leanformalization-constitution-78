import CE78.Nucleo

/-!
# Disposiciones adicionales, transitorias, derogatoria y final

Clasifica las disposiciones y formaliza la entrada en vigor y la derogación.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Disposiciones

/-- Clases de disposición presentes en la Constitución. -/
inductive Clase where
  | adicional
  | transitoria
  | derogatoria
  | final
  deriving Repr, DecidableEq

/-- Número de disposiciones de cada clase (source/README.md). -/
def numero : Clase → Nat
  | .adicional => 4
  | .transitoria => 9
  | .derogatoria => 1
  | .final => 1

/-- Datos de las disposiciones que una reforma puede cambiar. -/
structure DatosDisposiciones where
  adicionales : Nat
  transitorias : Nat
  derogatorias : Nat
  finales : Nat
  /-- Disposición final: entra en vigor al publicarse. -/
  entraEnVigorAlPublicarse : Bool
  /-- Disposición final: se publica en las demás lenguas de España. -/
  publicadaEnDemasLenguas : Bool
  /-- Disposición derogatoria 3: deroga las disposiciones contrarias. -/
  derogaCuantasSeOpongan : Bool
  deriving Repr

/-- Las disposiciones en vigor. -/
def vigente : DatosDisposiciones where
  adicionales := 4
  transitorias := 9
  derogatorias := 1
  finales := 1
  entraEnVigorAlPublicarse := true
  publicadaEnDemasLenguas := true
  derogaCuantasSeOpongan := true

/-- Hay cuatro disposiciones adicionales. -/
theorem cuatro_adicionales : numero .adicional = 4 := rfl

/-- Hay nueve disposiciones transitorias. -/
theorem nueve_transitorias : numero .transitoria = 9 := rfl

/-- Hay una disposición derogatoria y una final. -/
theorem una_derogatoria_y_final : numero .derogatoria = 1 ∧ numero .final = 1 :=
  ⟨rfl, rfl⟩

/-- Disposición final: la Constitución entra en vigor el mismo día de la
publicación de su texto oficial en el BOE. -/
def entraEnVigorAlPublicarse : Bool := true

/-- Disposición final: entra en vigor con la publicación. -/
theorem vigor_con_publicacion : entraEnVigorAlPublicarse = true := rfl

/-- Disposición final: se publica también en las demás lenguas de España. -/
def publicadaEnDemasLenguas : Bool := true

/-- Disposición final: publicación en las demás lenguas. -/
theorem publicacion_lenguas : publicadaEnDemasLenguas = true := rfl

/-- Disposición derogatoria: normas derogadas expresamente. -/
def derogadas : List String :=
  ["Ley 1/1977, de Reforma Política",
   "Ley de Principios del Movimiento Nacional (1958)",
   "Fuero de los Españoles (1945)",
   "Fuero del Trabajo (1938)",
   "Ley Constitutiva de las Cortes (1942)",
   "Ley de Sucesión en la Jefatura del Estado (1947)",
   "Ley Orgánica del Estado (1967)",
   "Ley de Referéndum Nacional (1945)",
   "Ley de 25 de octubre de 1839 (en lo que afecte a Álava, Guipúzcoa y Vizcaya)",
   "Ley de 21 de julio de 1876"]

/-- La derogatoria menciona expresamente la Ley para la Reforma Política. -/
theorem deroga_reforma_politica : "Ley 1/1977, de Reforma Política" ∈ derogadas := by
  decide

/-- Disposición derogatoria 3: quedan derogadas cuantas disposiciones se
opongan a la Constitución. -/
def derogaCuantasSeOpongan : Bool := true

/-- Derogación de las disposiciones contrarias. -/
theorem derogacion_general : derogaCuantasSeOpongan = true := rfl

/-- Disposición adicional primera: se amparan los derechos históricos de los
territorios forales. -/
def amparaLosFueros : Bool := true

/-- Adicional primera: protección de los derechos forales. -/
theorem fueros_amparados : amparaLosFueros = true := rfl

/-- Disposición adicional segunda: la mayoría de edad del art. 12 no perjudica
las situaciones del Derecho privado foral. -/
def mayoriaEdadNoPerjudicaFueros : Bool := true

/-- Adicional segunda: no se perjudica el derecho foral. -/
theorem mayoria_edad_fueros : mayoriaEdadNoPerjudicaFueros = true := rfl

end CE78.Disposiciones
