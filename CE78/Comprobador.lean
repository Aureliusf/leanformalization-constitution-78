import CE78.Enmiendas.Prueba

/-!
# Comprobador de enmiendas

Las enmiendas y su informe viven en `CE78/Enmiendas/`. Aquí sólo se busca una
por nombre para la línea de órdenes.
-/

namespace CE78

/-- Busca una enmienda por nombre. -/
def buscarEnmienda (nombre : String) : Option Enmienda :=
  enmiendas.find? fun e => e.nombre == nombre

end CE78
