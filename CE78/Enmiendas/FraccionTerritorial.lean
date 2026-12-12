import CE78.Reforma
import CE78.Invariantes

/-!
# Enmienda: fracción territorial imposible

Pone cuatro tercios como fracción de municipios para la iniciativa autonómica.
La fracción deja de ser válida: rompe `territorio_fracciones`.
-/

namespace CE78.Enmiendas.FraccionTerritorial

open CE78 CE78.Reforma

/-- Cuatro tercios: numerador mayor que denominador. -/
def enmienda : Enmienda :=
  { nombre := "fraccion-territorial"
    descripcion := "Sustituye los dos tercios del art. 143.2 por cuatro tercios."
    articulos := [143]
    edita := fun c =>
      { c with territorio :=
          { c.territorio with iniciativaMunicipiosNum := 4 } } }

/-- Rompe exactamente la validez de las fracciones. -/
theorem rompe_fracciones :
    (rotosPor vigente (enmienda.aplicar vigente)).map (·.nombre) =
      ["territorio_fracciones"] := by
  decide

end CE78.Enmiendas.FraccionTerritorial
