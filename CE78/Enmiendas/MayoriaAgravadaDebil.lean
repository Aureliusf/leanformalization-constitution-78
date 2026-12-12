import CE78.Reforma
import CE78.Invariantes

/-!
# Enmienda: rebajar la mayoría agravada por debajo de la ordinaria

Deja el art. 168 con mayoría absoluta mientras el art. 167 sigue exigiendo tres
quintos. El procedimiento agravado dejaría de ser más exigente que el
ordinario: rompe `mayorias_reforma`.
-/

namespace CE78.Enmiendas.MayoriaAgravadaDebil

open CE78 CE78.Reforma

/-- La mayoría agravada pasa a absoluta. -/
def enmienda : Enmienda :=
  { nombre := "mayoria-agravada-debil"
    descripcion := "Rebaja la mayoría del art. 168 a mayoría absoluta."
    articulos := [168]
    edita := fun c =>
      { c with reforma := { c.reforma with mayoriaAgravada := .absoluta } } }

/-- Rompe exactamente el orden de mayorías. -/
theorem rompe_mayorias :
    (rotosPor vigente (enmienda.aplicar vigente)).map (·.nombre) =
      ["mayorias_reforma"] := by
  decide

end CE78.Enmiendas.MayoriaAgravadaDebil
