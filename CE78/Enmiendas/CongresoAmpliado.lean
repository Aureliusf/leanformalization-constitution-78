import CE78.Reforma
import CE78.Invariantes

/-!
# Enmienda: ampliar el Congreso a 450 Diputados

Cambia un número del art. 68.1 sin descuadrar ninguna relación estructural: el
rango sigue siendo válido y no hay invariante que lo ate a 400. Es el ejemplo
de enmienda compatible, para contrastar con las que rompen invariantes.
-/

namespace CE78.Enmiendas.CongresoAmpliado

open CE78 CE78.Reforma

/-- El máximo pasa de 400 a 450. -/
def enmienda : Enmienda :=
  { nombre := "congreso-ampliado"
    descripcion := "Eleva de 400 a 450 el máximo de Diputados del art. 68.1."
    articulos := [68]
    edita := fun c =>
      { c with cortes := { c.cortes with diputadosMax := 450 } } }

/-- No rompe ningún invariante. -/
theorem sin_roturas :
    (rotosPor vigente (enmienda.aplicar vigente)).map (·.nombre) = [] := by decide

/-- El procedimiento es el ordinario: el art. 68 no está protegido. -/
theorem procedimiento_ordinario :
    Reforma.procedimiento vigente (.parcial [68]) = .ordinario := by decide

end CE78.Enmiendas.CongresoAmpliado
