import CE78.Texto.Basico

/-!
# Preámbulo

Catálogo literal generado por `scripts/generar.py` a partir de
`source/BOE-A-1978-31229.xml`. No editar a mano.
-/

namespace CE78.Texto.Preambulo

open CE78.Texto


/-! ## Preámbulo -/

/-- `preambulo.¶1` -/
def apreambulo_1 : Apartado :=
  { id := 533, ref := "preambulo.¶1",
    texto := "DON JUAN CARLOS I, REY DE ESPAÑA, A TODOS LOS QUE LA PRESENTE VIEREN Y ENTENDIEREN," }

/-- `preambulo.¶2` -/
def apreambulo_2 : Apartado :=
  { id := 534, ref := "preambulo.¶2",
    texto := "SABED: QUE LAS CORTES HAN APROBADO Y EL PUEBLO ESPAÑOL RATIFICADO LA SIGUIENTE CONSTITUCIÓN:" }

/-- `preambulo.¶3` -/
def apreambulo_3 : Apartado :=
  { id := 535, ref := "preambulo.¶3",
    texto := "PREÁMBULO" }

/-- `preambulo.¶4` -/
def apreambulo_4 : Apartado :=
  { id := 536, ref := "preambulo.¶4",
    texto := "La Nación española, deseando establecer la justicia, la libertad y la seguridad y promover el bien de cuantos la integran, en uso de su soberanía, proclama su voluntad de:" }

/-- `preambulo.¶5` -/
def apreambulo_5 : Apartado :=
  { id := 537, ref := "preambulo.¶5",
    texto := "Garantizar la convivencia democrática dentro de la Constitución y de las leyes conforme a un orden económico y social justo." }

/-- `preambulo.¶6` -/
def apreambulo_6 : Apartado :=
  { id := 538, ref := "preambulo.¶6",
    texto := "Consolidar un Estado de Derecho que asegure el imperio de la ley como expresión de la voluntad popular." }

/-- `preambulo.¶7` -/
def apreambulo_7 : Apartado :=
  { id := 539, ref := "preambulo.¶7",
    texto := "Proteger a todos los españoles y pueblos de España en el ejercicio de los derechos humanos, sus culturas y tradiciones, lenguas e instituciones." }

/-- `preambulo.¶8` -/
def apreambulo_8 : Apartado :=
  { id := 540, ref := "preambulo.¶8",
    texto := "Promover el progreso de la cultura y de la economía para asegurar a todos una digna calidad de vida." }

/-- `preambulo.¶9` -/
def apreambulo_9 : Apartado :=
  { id := 541, ref := "preambulo.¶9",
    texto := "Establecer una sociedad democrática avanzada, y" }

/-- `preambulo.¶10` -/
def apreambulo_10 : Apartado :=
  { id := 542, ref := "preambulo.¶10",
    texto := "Colaborar en el fortalecimiento de unas relaciones pacíficas y de eficaz cooperación entre todos los pueblos de la Tierra." }

/-- `preambulo.¶11` -/
def apreambulo_11 : Apartado :=
  { id := 543, ref := "preambulo.¶11",
    texto := "En consecuencia, las Cortes aprueban y el pueblo español ratifica la siguiente" }

/-- `preambulo.¶12` -/
def apreambulo_12 : Apartado :=
  { id := 544, ref := "preambulo.¶12",
    texto := "CONSTITUCIÓN" }

/-- Todos los apartados de este módulo. -/
def apartados : List Apartado := [
  apreambulo_1, apreambulo_2, apreambulo_3, apreambulo_4, apreambulo_5, apreambulo_6, apreambulo_7, apreambulo_8, apreambulo_9, apreambulo_10, apreambulo_11, apreambulo_12
]

end CE78.Texto.Preambulo
