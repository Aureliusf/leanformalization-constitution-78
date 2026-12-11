import CE78.Texto

/-!
# Comprobación de cobertura

Cada módulo declara `cobertura : List Cobertura` y comprueba con `#guard` que
cubre exactamente los apartados de sus preceptos: ninguno pendiente, ninguno
repetido y ninguno ajeno.
-/

namespace CE78

/-- Apartados del texto vigente cuyo precepto cumple `suyo`. -/
def apartadosDe (suyo : Precepto → Bool) : List Ref :=
  (texto.filter (suyo ·.ref.precepto)).map (·.ref)

/-- Apartados de `suyo` que `cob` no cubre. -/
def pendientes (suyo : Precepto → Bool) (cob : List Cobertura) : List Ref :=
  (apartadosDe suyo).filter fun r => !cob.any (·.ref == r)

/-- Entradas de `cob` repetidas o que no corresponden a un apartado de `suyo`. -/
def sobrantes (suyo : Precepto → Bool) (cob : List Cobertura) : List Ref :=
  let refs := cob.map (·.ref)
  refs.filter fun r => !(apartadosDe suyo).contains r || refs.count r > 1

/-- `cob` cubre exactamente los apartados de `suyo`. -/
def coberturaCompleta (suyo : Precepto → Bool) (cob : List Cobertura) : Bool :=
  (pendientes suyo cob).isEmpty && (sobrantes suyo cob).isEmpty

/-- Los artículos `desde`–`hasta`. -/
def articulos (desde hasta : Nat) : Precepto → Bool
  | .art n => desde ≤ n && n ≤ hasta
  | _ => false

/-- Ubicación del artículo `n` en el texto vigente. -/
def ubicacionDe (n : Nat) : Option Ubicacion :=
  (texto.find? (·.ref.precepto == .art n)).bind (·.ubicacion)

end CE78
