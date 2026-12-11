import CE78.Cita

/-!
# Hallazgos sobre la letra

Un `Hallazgo` es un defecto del texto vigente: una contradicción, una
remisión rota, una laguna, una cuenta que no sale, una disposición agotada,
una errata. Cada uno lleva las citas en que se apoya, y un teorema demuestra
que todas están en el texto. Los que además se siguen de las reglas
formalizadas nombran los teoremas que los prueban.
-/

namespace CE78

/-- Clases de defecto. -/
inductive ClaseHallazgo where
  /-- Dos reglas vigentes que no pueden cumplirse a la vez como están escritas. -/
  | contradiccion
  /-- Una remisión a un lugar que no existe, que no es el que la frase
  necesita o que no dice lo que la remisión supone. -/
  | remision
  /-- Un caso sin regla, un procedimiento sin salida o un plazo sin efecto. -/
  | laguna
  /-- Cuotas que no suman o fracciones que no caben. -/
  | aritmetica
  /-- Una disposición que regula algo ya ocurrido y no puede volver a aplicarse. -/
  | agotado
  /-- Errata, desliz gramatical o terminología incoherente. -/
  | errata
  /-- Una protección o una regla que vale en un sentido y no en el simétrico. -/
  | asimetria
  deriving DecidableEq, Repr

/-- Qué respalda el hallazgo. -/
inductive Prueba where
  /-- Las citas están demostradas y el defecto es un teorema sobre las reglas
  o sobre el propio texto. -/
  | lean
  /-- Las citas están demostradas; el defecto es una lectura de esas citas. -/
  | lectura
  deriving DecidableEq, Repr

/-- Un defecto de la letra de la Constitución. -/
structure Hallazgo where
  nombre : String
  clase : ClaseHallazgo
  prueba : Prueba
  titulo : String
  /-- Qué falla, en dos o tres frases. -/
  defecto : String
  /-- La mejor lectura bajo la cual no hay defecto. -/
  objecion : String
  /-- Citas literales: apartado y palabras. -/
  citas : List (Ref × String)
  /-- Teoremas que prueban el defecto, si los hay. -/
  teoremas : List Lean.Name := []

/-- ¿Están todas las citas del hallazgo en el texto vigente? -/
def Hallazgo.citado (h : Hallazgo) : Bool := h.citas.all fun (r, q) => dice r q

instance : ToString ClaseHallazgo where
  toString
    | .contradiccion => "contradicción"
    | .remision => "remisión"
    | .laguna => "laguna"
    | .aritmetica => "aritmética"
    | .agotado => "agotado"
    | .errata => "errata"
    | .asimetria => "asimetría"

instance : ToString Prueba where
  toString
    | .lean => "Lean"
    | .lectura => "lectura"

end CE78
