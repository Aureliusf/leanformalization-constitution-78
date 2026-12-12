import CE78.Reforma
import CE78.Checker
import CE78.Invariantes

/-!
# Enmienda: proteger el art. 168 (doble reforma)

El art. 168 no se protege a sí mismo. Esta enmienda lo añade a las partes
protegidas: bajo el texto vigente se aprueba por el art. 167, pero después
cualquier reforma del art. 168 exigirá el art. 168.
-/

namespace CE78.Enmiendas.Art168Protegido

open CE78 CE78.Reforma

/-- Añade el rango (168, 168) a las partes protegidas. -/
def enmienda : Enmienda :=
  { nombre := "art168-protegido"
    descripcion := "Añade el artículo 168 a las partes protegidas del art. 168.1."
    articulos := [168]
    edita := fun c =>
      { c with reforma :=
          { c.reforma with
            rangosProtegidos := c.reforma.rangosProtegidos ++ [(168, 168)] } } }

/-- Antes, reformar el art. 168 es ordinario. -/
theorem antes_ordinario :
    Reforma.procedimiento vigente (.parcial [168]) = .ordinario := by decide

/-- Después, es agravado: la enmienda se protege a sí misma para el futuro. -/
theorem despues_agravado :
    Reforma.procedimiento (enmienda.aplicar vigente) (.parcial [168]) = .agravado := by
  decide

/-- El checker avisa de que la enmienda cambia su propio procedimiento. -/
theorem doble_reforma_detectada :
    (Checker.advertencias enmienda (enmienda.aplicar vigente)).length = 1 := by
  decide

end CE78.Enmiendas.Art168Protegido
