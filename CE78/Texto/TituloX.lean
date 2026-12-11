import CE78.Nucleo

/-!
# Título X. De la reforma constitucional

Texto en vigor transcrito de `source/BOE-A-1978-31229.xml`.
Cada apartado declara su estado de formalización en `Nucleo`.
Generado por `scripts/generar.py`; no editar a mano.
-/

namespace CE78.Texto.TituloX
/-- Artículo 166

La iniciativa de reforma constitucional se ejercerá en los términos previstos en los apartados 1 y 2 del artículo 87.

Estado: formalizado. -/
def a166 : Apartado := ⟨.articulo 166, none, .formalizado⟩

/-- Artículo 167.1

Los proyectos de reforma constitucional deberán ser aprobados por una mayoría de tres quintos de cada una de las Cámaras. Si no hubiera acuerdo entre ambas, se intentará obtenerlo mediante la creación de una Comisión de composición paritaria de Diputados y Senadores, que presentará un texto que será votado por el Congreso y el Senado.

Estado: formalizado. -/
def a167_1 : Apartado := ⟨.articulo 167, some "1", .formalizado⟩

/-- Artículo 167.2

De no lograrse la aprobación mediante el procedimiento del apartado anterior, y siempre que el texto hubiere obtenido el voto favorable de la mayoría absoluta del Senado, el Congreso, por mayoría de dos tercios, podrá aprobar la reforma.

Estado: formalizado. -/
def a167_2 : Apartado := ⟨.articulo 167, some "2", .formalizado⟩

/-- Artículo 167.3

Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación cuando así lo soliciten, dentro de los quince días siguientes a su aprobación, una décima parte de los miembros de cualquiera de las Cámaras.

Estado: formalizado. -/
def a167_3 : Apartado := ⟨.articulo 167, some "3", .formalizado⟩

/-- Artículo 168.1

Cuando se propusiere la revisión total de la Constitución o una parcial que afecte al Título preliminar, al Capítulo segundo, Sección primera del Título I, o al Título II, se procederá a la aprobación del principio por mayoría de dos tercios de cada Cámara, y a la disolución inmediata de las Cortes.

Estado: formalizado. -/
def a168_1 : Apartado := ⟨.articulo 168, some "1", .formalizado⟩

/-- Artículo 168.2

Las Cámaras elegidas deberán ratificar la decisión y proceder al estudio del nuevo texto constitucional, que deberá ser aprobado por mayoría de dos tercios de ambas Cámaras.

Estado: formalizado. -/
def a168_2 : Apartado := ⟨.articulo 168, some "2", .formalizado⟩

/-- Artículo 168.3

Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación.

Estado: formalizado. -/
def a168_3 : Apartado := ⟨.articulo 168, some "3", .formalizado⟩

/-- Artículo 169

No podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de alguno de los estados previstos en el artículo 116.

Estado: formalizado. -/
def a169 : Apartado := ⟨.articulo 169, none, .formalizado⟩

end CE78.Texto.TituloX
