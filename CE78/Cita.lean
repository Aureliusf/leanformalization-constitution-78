import CE78.Texto
import CE78.TextoCodigo

/-!
# Citas demostradas

`dice r "…"` afirma que el apartado `r` del texto vigente contiene esas
palabras, y `by decide +kernel` lo demuestra: el núcleo de Lean busca la cita
dentro del texto. Un hallazgo sobre la letra de la Constitución se apoya así
en teoremas y no en una transcripción.

El núcleo no despliega un `String` largo, de modo que la búsqueda se hace
sobre `Texto.codigos`, que guarda cada apartado como un número (ver
`Codigo`). `scripts/genera` escribe el texto y los números a partir del mismo
XML del BOE, `scripts/genera --check` falla si alguno deja de corresponder y
el `#guard` del final de este archivo comprueba que coinciden.
-/

namespace CE78

/-- Base de la codificación: un punto de código Unicode por cifra. -/
def baseTexto : Nat := 1114112

/-- Una cadena como número, con la codificación de `Codigo`. -/
def codifica (s : String) : Nat :=
  s.toList.foldl (fun n c => n * baseTexto + c.toNat) 0

/-- ¿Aparece `q`, de módulo `m` (la base elevada a su longitud), en alguna
posición de `t`? Recorre `t` quitando un carácter cada vez. -/
def buscaEn (q m : Nat) : Nat → Nat → Bool
  | _, 0 => false
  | t, pasos + 1 => t % m == q || buscaEn q m (t / baseTexto) pasos

/-- ¿Contiene el apartado codificado la cita? -/
def Codigo.dice (c : Codigo) (cita : String) : Bool :=
  buscaEn (codifica cita) (baseTexto ^ cita.length) c.codigo (c.largo + 1)

/-- El apartado codificado de una referencia. -/
def codigoDe (r : Ref) : Option Codigo := Texto.codigos.find? (·.ref == r)

/-- ¿Existe el apartado en el texto vigente? -/
def existe (r : Ref) : Bool := (codigoDe r).isSome

/-- ¿Dice el apartado `r` la cita, literalmente? -/
def dice (r : Ref) (cita : String) : Bool :=
  match codigoDe r with
  | some c => c.dice cita
  | none => false

/-- Los apartados que contienen la cita, en el orden del texto. -/
def quienesDicen (cita : String) : List Ref :=
  let q := codifica cita
  let m := baseTexto ^ cita.length
  (Texto.codigos.filter fun c => buscaEn q m c.codigo (c.largo + 1)).map (·.ref)

/-- ¿No aparece la cita en ningún apartado? -/
def nadieDice (cita : String) : Bool := (quienesDicen cita).isEmpty

/-- Apartados de un precepto. -/
def apartadosDelPrecepto (p : Precepto) : List Nat :=
  (Texto.codigos.filter (·.ref.precepto == p)).map (·.ref.apartado)

/-- Palabras de los apartados que cumplen `f`. -/
def palabrasDe (f : Ref → Bool) : Nat :=
  ((Texto.codigos.filter (f ·.ref)).map (·.palabras)).sum

/-- Palabras del texto vigente. -/
def palabrasTotales : Nat := palabrasDe fun _ => true

-- Los números de `Texto.codigos` son el texto de `CE78.texto`, apartado por
-- apartado. Se comprueba evaluando: el núcleo no despliega cadenas tan largas.
#guard texto.map (fun a => (a.ref, a.texto.length, codifica a.texto)) ==
  Texto.codigos.map (fun c => (c.ref, c.largo, c.codigo))

end CE78
