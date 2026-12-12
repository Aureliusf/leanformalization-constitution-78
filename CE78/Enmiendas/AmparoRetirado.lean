import CE78.Reforma
import CE78.Invariantes

/-!
# Enmienda: retirar el amparo al derecho a la vida

Quita el acceso al recurso de amparo del art. 15 sin cambiar su nivel de
protección. Rompe el invariante `amparo_fundamentales` (art. 53.2).
-/

namespace CE78.Enmiendas.AmparoRetirado

open CE78 CE78.Reforma

/-- El art. 15 deja de tener amparo. -/
def enmienda : Enmienda :=
  { nombre := "amparo-retirado"
    descripcion := "Retira el amparo constitucional al derecho a la vida (art. 15)."
    articulos := [15, 53]
    edita := fun c =>
      { c with derechos :=
          c.derechos.map (fun d =>
            if d.articulo == 15 then { d with amparo := false } else d) } }

/-- Rompe exactamente el invariante de amparo. -/
theorem rompe_amparo :
    (rotosPor vigente (enmienda.aplicar vigente)).map (·.nombre) =
      ["amparo_fundamentales"] := by
  decide

end CE78.Enmiendas.AmparoRetirado
