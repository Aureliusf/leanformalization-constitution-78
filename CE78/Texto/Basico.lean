/-!
# Tipos del catálogo textual

Un `Apartado` es una unidad de texto constitucional en vigor: el `id` es un
índice global estable, `ref` la cita humana (``66.1``, ``70.1.a)``) y `texto`
la redacción literal del BOE.

El `Estado` de un apartado se declara en su módulo de reglas (`CE78.Reglas.*`),
no aquí: el catálogo se regenera desde el XML y nunca se edita a mano.
-/

namespace CE78.Texto

/-- Una unidad de texto constitucional en vigor. -/
structure Apartado where
  /-- Índice global estable, en orden documental. -/
  id : Nat
  /-- Cita humana: `66.1`, `70.1.a)`, `148.1.3.ª`. -/
  ref : String
  /-- Redacción literal del BOE. -/
  texto : String
  deriving Repr, DecidableEq

/-- Qué se ha hecho con un apartado.

`formalizado` nombra la definición o el teorema de `CE78.Reglas.*` que lo
modela; `declarativo` dice por qué no se formaliza (principio abierto, norma
programática, precepto histórico). -/
inductive Estado where
  /-- Modelado por una definición o teorema, con su nombre cualificado. -/
  | formalizado (declaracion : String)
  /-- Se conserva el texto y se explica por qué no se modela. -/
  | declarativo (motivo : String)
  /-- Todavía sin decidir. La cobertura completa exige que no quede ninguno. -/
  | pendiente
  deriving Repr, DecidableEq

/-- Atajo para declarar la cobertura de un apartado en `CE78.Reglas.*`. -/
def Apartado.formalizado (a : Apartado) (declaracion : String) : Nat × Estado :=
  (a.id, .formalizado declaracion)

/-- Atajo para marcar un apartado como declarativo. -/
def Apartado.declarativo (a : Apartado) (motivo : String) : Nat × Estado :=
  (a.id, .declarativo motivo)

/-- Atajo para dejar constancia de que falta decidir el estado. -/
def Apartado.pendiente (a : Apartado) : Nat × Estado := (a.id, .pendiente)

end CE78.Texto
