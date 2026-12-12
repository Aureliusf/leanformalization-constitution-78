-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Modelo

namespace CE78.Texto.TituloX

/-- Art. 166 [a166, BOE-A-1978-31229]

La iniciativa de reforma constitucional se ejercerá en los términos previstos en los apartados 1 y 2 del artículo 87. -/
def a166 : Apartado := ⟨"166", "166", .formalizado [``CE78.iniciativaReforma]⟩

/-- Art. 167.1 [a167, BOE-A-1978-31229]

1. Los proyectos de reforma constitucional deberán ser aprobados por una mayoría de tres quintos de cada una de las Cámaras. Si no hubiera acuerdo entre ambas, se intentará obtenerlo mediante la creación de una Comisión de composición paritaria de Diputados y Senadores, que presentará un texto que será votado por el Congreso y el Senado. -/
def a167_1 : Apartado := ⟨"167", "167.1", .formalizado [``CE78.Reforma.viaOrdinaria, ``CE78.Reforma.ambas]⟩

/-- Art. 167.2 [a167, BOE-A-1978-31229]

2. De no lograrse la aprobación mediante el procedimiento del apartado anterior, y siempre que el texto hubiere obtenido el voto favorable de la mayoría absoluta del Senado, el Congreso, por mayoría de dos tercios, podrá aprobar la reforma. -/
def a167_2 : Apartado := ⟨"167", "167.2", .formalizado [``CE78.Reforma.viaOrdinaria]⟩

/-- Art. 167.3 [a167, BOE-A-1978-31229]

3. Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación cuando así lo soliciten, dentro de los quince días siguientes a su aprobación, una décima parte de los miembros de cualquiera de las Cámaras. -/
def a167_3 : Apartado := ⟨"167", "167.3", .formalizado [``CE78.Reforma.peticionValida, ``CE78.Reforma.resultado]⟩

/-- Art. 168.1 [a168, BOE-A-1978-31229]

1. Cuando se propusiere la revisión total de la Constitución o una parcial que afecte al Título preliminar, al Capítulo segundo, Sección primera del Título I, o al Título II, se procederá a la aprobación del principio por mayoría de dos tercios de cada Cámara, y a la disolución inmediata de las Cortes. -/
def a168_1 : Apartado := ⟨"168", "168.1", .formalizado [``CE78.Reforma.via, ``CE78.Reforma.viaAgravada]⟩

/-- Art. 168.2 [a168, BOE-A-1978-31229]

2. Las Cámaras elegidas deberán ratificar la decisión y proceder al estudio del nuevo texto constitucional, que deberá ser aprobado por mayoría de dos tercios de ambas Cámaras. -/
def a168_2 : Apartado := ⟨"168", "168.2", .formalizado [``CE78.Reforma.viaAgravada]⟩

/-- Art. 168.3 [a168, BOE-A-1978-31229]

3. Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación. -/
def a168_3 : Apartado := ⟨"168", "168.3", .formalizado [``CE78.Reforma.exigeReferendum, ``CE78.Reforma.resultado]⟩

/-- Art. 169 [a169, BOE-A-1978-31229]

No podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de alguno de los estados previstos en el artículo 116. -/
def a169 : Apartado := ⟨"169", "169", .formalizado [``CE78.Reforma.permiteInicio]⟩

def apartados : List Apartado :=
  [a166, a167_1, a167_2, a167_3, a168_1, a168_2, a168_3, a169]

end CE78.Texto.TituloX
