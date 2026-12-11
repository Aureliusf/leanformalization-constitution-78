import CE78.Constitucion

/-!
# Enmiendas

Una enmienda es una edición con nombre de la `Constitucion` más el alcance que
declara. El alcance decide el procedimiento de reforma (arts. 167 y 168); la
edición decide qué invariantes cambian.
-/

namespace CE78

/-- Una propuesta de reforma constitucional. -/
structure Enmienda where
  /-- Identificador para `ce78 comprobar <nombre>`. -/
  nombre : String
  descripcion : String
  /-- Art. 168.1: revisión total o preceptos a los que afecta. -/
  alcance : TituloX.Alcance
  /-- El texto reformado a partir del texto dado. -/
  aplica : Constitucion → Constitucion

/-- La enmienda que no cambia nada. -/
def Enmienda.identidad : Enmienda where
  nombre := "identidad"
  descripcion := "No cambia nada."
  alcance := .parcial []
  aplica := id

end CE78
