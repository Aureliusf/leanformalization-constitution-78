import CE78.Hallazgos.Contradicciones
import CE78.Hallazgos.Remisiones
import CE78.Hallazgos.Lagunas
import CE78.Hallazgos.Aritmetica
import CE78.Hallazgos.Agotado
import CE78.Hallazgos.Erratas
import CE78.Hallazgos.Asimetrias

/-!
# Hallazgos sobre la letra de la Constitución

La lista completa de defectos del texto vigente, por clases. Cada hallazgo
lleva sus citas, y `hallazgos_citados` demuestra que todas están, literales,
en el apartado que se les atribuye.
-/

namespace CE78.Hallazgos

/-- Todos los hallazgos, por clases y, dentro de cada una, del más firme al
más discutible. -/
def hallazgos : List Hallazgo :=
  contradicciones ++ remisiones ++ lagunas ++ aritmetica ++ agotado ++ erratas ++ asimetrias

/-- Todas las citas de todos los hallazgos están en el texto vigente. -/
theorem hallazgos_citados : hallazgos.all (·.citado) = true := by
  simp only [hallazgos, List.all_append, contradicciones_citados, remisiones_citados,
    lagunas_citados, aritmetica_citados, agotado_citados, erratas_citados, asimetrias_citados,
    Bool.and_self]

/-- ¿Son distintos todos los elementos de la lista? -/
def sinRepetidos : List String → Bool
  | [] => true
  | x :: xs => !xs.contains x && sinRepetidos xs

-- Los nombres identifican a los hallazgos: no se repiten.
#guard sinRepetidos (hallazgos.map (·.nombre))

-- Cada archivo de clase contiene solo hallazgos de su clase.
#guard contradicciones.all (·.clase == .contradiccion) && remisiones.all (·.clase == .remision) &&
  lagunas.all (·.clase == .laguna) && aritmetica.all (·.clase == .aritmetica) &&
  agotado.all (·.clase == .agotado) && erratas.all (·.clase == .errata) &&
  asimetrias.all (·.clase == .asimetria)

end CE78.Hallazgos
