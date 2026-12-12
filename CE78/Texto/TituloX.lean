import CE78.Texto.Basico

/-!
# Título X. De la reforma constitucional

Catálogo literal generado por `scripts/generar.py` a partir de
`source/BOE-A-1978-31229.xml`. No editar a mano.
-/

namespace CE78.Texto.TituloX

open CE78.Texto


/-! ## Artículo 166 -/

/-- `166` -/
def a166 : Apartado :=
  { id := 525, ref := "166",
    texto := "La iniciativa de reforma constitucional se ejercerá en los términos previstos en los apartados 1 y 2 del artículo 87." }

/-! ## Artículo 167 -/

/-- `167.1` -/
def a167_1 : Apartado :=
  { id := 526, ref := "167.1",
    texto := "1. Los proyectos de reforma constitucional deberán ser aprobados por una mayoría de tres quintos de cada una de las Cámaras. Si no hubiera acuerdo entre ambas, se intentará obtenerlo mediante la creación de una Comisión de composición paritaria de Diputados y Senadores, que presentará un texto que será votado por el Congreso y el Senado." }

/-- `167.2` -/
def a167_2 : Apartado :=
  { id := 527, ref := "167.2",
    texto := "2. De no lograrse la aprobación mediante el procedimiento del apartado anterior, y siempre que el texto hubiere obtenido el voto favorable de la mayoría absoluta del Senado, el Congreso, por mayoría de dos tercios, podrá aprobar la reforma." }

/-- `167.3` -/
def a167_3 : Apartado :=
  { id := 528, ref := "167.3",
    texto := "3. Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación cuando así lo soliciten, dentro de los quince días siguientes a su aprobación, una décima parte de los miembros de cualquiera de las Cámaras." }

/-! ## Artículo 168 -/

/-- `168.1` -/
def a168_1 : Apartado :=
  { id := 529, ref := "168.1",
    texto := "1. Cuando se propusiere la revisión total de la Constitución o una parcial que afecte al Título preliminar, al Capítulo segundo, Sección primera del Título I, o al Título II, se procederá a la aprobación del principio por mayoría de dos tercios de cada Cámara, y a la disolución inmediata de las Cortes." }

/-- `168.2` -/
def a168_2 : Apartado :=
  { id := 530, ref := "168.2",
    texto := "2. Las Cámaras elegidas deberán ratificar la decisión y proceder al estudio del nuevo texto constitucional, que deberá ser aprobado por mayoría de dos tercios de ambas Cámaras." }

/-- `168.3` -/
def a168_3 : Apartado :=
  { id := 531, ref := "168.3",
    texto := "3. Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación." }

/-! ## Artículo 169 -/

/-- `169` -/
def a169 : Apartado :=
  { id := 532, ref := "169",
    texto := "No podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de alguno de los estados previstos en el artículo 116." }

/-- Todos los apartados de este módulo. -/
def apartados : List Apartado := [
  a166, a167_1, a167_2, a167_3, a168_1, a168_2, a168_3, a169
]

end CE78.Texto.TituloX
