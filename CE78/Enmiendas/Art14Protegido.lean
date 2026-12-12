import CE78.Reforma
import CE78.Invariantes

/-!
# Enmienda: proteger el art. 14

Añade el art. 14 a las partes protegidas del art. 168.1. Bajo el texto vigente
la reforma es ordinaria; una vez aprobada, reformar el art. 14 exigiría el
procedimiento agravado. Ilustra el efecto de una enmienda sobre el alcance
futuro del propio Título X.
-/

namespace CE78.Enmiendas.Art14Protegido

open CE78 CE78.Reforma

/-- Añade el rango (14, 14) a las partes protegidas. -/
def enmienda : Enmienda :=
  { nombre := "art14-protegido"
    descripcion := "Añade el artículo 14 a las partes protegidas del art. 168.1."
    articulos := [14, 168]
    edita := fun c =>
      { c with reforma :=
          { c.reforma with
            rangosProtegidos := c.reforma.rangosProtegidos ++ [(14, 14)] } } }

/-- Antes de la enmienda, reformar el art. 14 es ordinario. -/
theorem antes_ordinario :
    Reforma.procedimiento vigente (.parcial [14]) = .ordinario := by decide

/-- Después, es agravado. -/
theorem despues_agravado :
    Reforma.procedimiento (enmienda.aplicar vigente) (.parcial [14]) = .agravado := by
  decide

/-- La enmienda no rompe ningún invariante estructural. -/
theorem sin_roturas :
    (rotosPor vigente (enmienda.aplicar vigente)).map (·.nombre) = [] := by decide

end CE78.Enmiendas.Art14Protegido
