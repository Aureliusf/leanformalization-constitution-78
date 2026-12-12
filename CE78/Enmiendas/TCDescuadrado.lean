import CE78.Reforma
import CE78.Invariantes

/-!
# Enmienda: Tribunal Constitucional descuadrado

Sube a cinco los miembros propuestos por el Congreso sin tocar el total: el
Tribunal pasaría a tener trece miembros y el reparto del art. 159.1 dejaría de
sumar. Rompe el invariante `tc_suma`.
-/

namespace CE78.Enmiendas.TCDescuadrado

open CE78 CE78.Reforma

/-- Cinco vocales del Congreso sobre un total de doce. -/
def enmienda : Enmienda :=
  { nombre := "tc-descuadrado"
    descripcion := "Eleva a cinco los miembros del TC propuestos por el Congreso."
    articulos := [159]
    edita := fun c =>
      { c with constitucional :=
          { c.constitucional with porCongreso := 5 } } }

/-- Rompe exactamente la suma de composición. -/
theorem rompe_tc_suma :
    (rotosPor vigente (enmienda.aplicar vigente)).map (·.nombre) = ["tc_suma"] := by
  decide

end CE78.Enmiendas.TCDescuadrado
