import CE78.Hallazgo
import CE78.Hallazgos.Pruebas

/-!
# Hallazgos: lagunas

Casos que el texto admite y para los que no da regla: un procedimiento con un
estado del que no sale, un plazo sin comienzo o sin efecto, un empate sin
criterio, un órgano o un término que se usa y no se define.
-/

namespace CE78.Hallazgos

/-- Art. 99.1 y 99.5 con el art. 101.2. -/
def investiduraSinReloj : Hallazgo where
  nombre := "investidura-sin-reloj"
  clase := .laguna
  prueba := .lean
  titulo := "El plazo de dos meses del art. 99.5 no empieza si no hay primera votación"
  defecto := "La única salida de una investidura fallida es la disolución del art. 99.5, y sus \
    dos meses cuentan desde la primera votación. Ningún apartado fija plazo para que el Rey \
    proponga candidato ni para que se vote. Si no llega a votarse, el plazo no corre y el \
    Gobierno cesante sigue en funciones sin límite."
  objecion := "Propondrá es un imperativo, así que habrá una primera votación. Un deber sin \
    plazo no pone en marcha ningún reloj: el estado sin primera votación no tiene transición \
    que dependa del tiempo."
  citas := [
    (art 99 5, "Si transcurrido el plazo de dos meses, a partir de la primera votación de investidura"),
    (art 99 1, "propondrá un candidato a la Presidencia del Gobierno"),
    (art 101 2, "El Gobierno cesante continuará en funciones hasta la toma de posesión del nuevo Gobierno")]
  teoremas := [``investidura_sin_reloj, ``plazo_995_desde_la_votacion]

/-- Art. 59.1 con los arts. 57.5, 59.3 y 60.1. -/
def regenciaPadreOMadre : Hallazgo where
  nombre := "regencia-padre-o-madre"
  clase := .laguna
  prueba := .lean
  titulo := "El art. 59.1 llama a la Regencia al padre o la madre sin orden entre ellos"
  defecto := "Un Rey menor puede tener vivos a los dos progenitores: el art. 57.5 admite \
    abdicaciones y renuncias. El art. 59.1 llama entonces a dos personas con una o, en \
    singular y de inmediato, sin preferencia. La Regencia colectiva solo existe por \
    nombramiento de las Cortes (art. 59.3), previsto para cuando no hay nadie llamado."
  objecion := "Los redactores suponían muerto al Rey anterior, de modo que queda un solo \
    progenitor. El art. 60.1 sí exige viudedad para la tutela y el 59.1 no; y el orden de \
    sucesión del art. 57.1 desempata hasta por edad, mientras aquí no se desempata nada."
  citas := [
    (art 59 1, "el padre o la madre del Rey y, en su defecto, el pariente mayor de edad"),
    (art 59 1, "entrará a ejercer inmediatamente la Regencia"),
    (art 57 5, "Las abdicaciones y renuncias"),
    (art 59 3, "Si no hubiere ninguna persona a quien corresponda la Regencia"),
    (art 60 1, "será tutor el padre o la madre mientras permanezcan viudos")]
  teoremas := [``regencia_dos_progenitores]

/-- Art. 148.2 (citado por el art. 151.1) y D.T. 7.ª c), frente al art. 143.2. -/
def plazosSinInicio : Hallazgo where
  nombre := "plazos-sin-inicio"
  clase := .laguna
  prueba := .lectura
  titulo := "Los cinco años del art. 148.2 y los tres de la D.T. 7.ª c) no dicen desde cuándo"
  defecto := "Ninguno de los dos plazos tiene día inicial. El art. 151.1 cita los cinco años \
    como un plazo definido, pero su destino da una duración y no un comienzo: la aprobación \
    del Estatuto, su entrada en vigor, la constitución de la Comunidad o la de la propia \
    Constitución. Otros plazos del texto sí nombran el hecho que los abre (arts. 143.2, 99.5)."
  objecion := "El contexto sugiere desde el Estatuto y desde la Constitución. Son conjeturas \
    razonables; para el art. 148.2 hay al menos dos candidatos que difieren en años."
  citas := [
    (art 148 2, "Transcurridos cinco años, y mediante la reforma de sus Estatutos"),
    (art 151 1, "el plazo de cinco años, a que se refiere el apartado 2 del artículo 148"),
    (transitoria 7, "en el plazo de tres años"),
    (art 143 2, "en el plazo de seis meses desde el primer acuerdo adoptado")]

/-- Art. 161.2. -/
def suspensionSinDesenlace : Hallazgo where
  nombre := "suspension-sin-desenlace"
  clase := .laguna
  prueba := .lectura
  titulo := "El art. 161.2 da cinco meses al Tribunal y no dice qué pasa si vencen en silencio"
  defecto := "La impugnación del Gobierno suspende el acto autonómico y el Tribunal debe \
    ratificar o levantar la suspensión en cinco meses. Si el plazo vence sin decisión, el \
    texto no dice si el acto sigue suspendido. Donde quiso un efecto por vencimiento lo \
    escribió: prórroga de los presupuestos (art. 134.4), disolución (art. 99.5)."
  objecion := "La suspensión continúa hasta que el Tribunal decida. Entonces el plazo no \
    obliga a nada, porque el estado antes y después del límite es idéntico."
  citas := [
    (art 161 2, "La impugnación producirá la suspensión de la disposición o resolución recurrida"),
    (art 161 2, "deberá ratificarla o levantarla en un plazo no superior a cinco meses")]

/-- Art. 78.2 frente a los arts. 155.1 y 115.1. -/
def diputacionPermanenteSinArticulo155 : Hallazgo where
  nombre := "diputacion-permanente-sin-articulo-155"
  clase := .laguna
  prueba := .lean
  titulo := "Disuelto el Senado, ningún órgano puede aprobar las medidas del art. 155"
  defecto := "Entre la disolución y las nuevas Cámaras, las Diputaciones Permanentes asumen \
    solo las facultades de los arts. 86 y 116, que corresponden al Congreso. La única decisión \
    exclusiva del Senado, la aprobación del art. 155.1, no está en la lista, y el art. 115.1 \
    permite disolver el Senado. Tampoco pasan la autorización de la guerra (art. 63.3) ni la \
    apreciación del art. 135.4."
  objecion := "La función de velar por los poderes de las Cámaras cubre lo demás. Pero la misma \
    frase separa asumir facultades, limitado a los arts. 86 y 116, de velar por los poderes; \
    leer velar como ejercer borra ese límite."
  citas := [
    (art 78 2, "la de asumir las facultades que correspondan a las Cámaras, de acuerdo con los artículos 86 y 116"),
    (art 78 2, "y la de velar por los poderes de las Cámaras cuando éstas no estén reunidas"),
    (art 155 1, "con la aprobación por mayoría absoluta del Senado"),
    (art 115 1, "la disolución del Congreso, del Senado o de las Cortes Generales")]
  teoremas := [``diputacion_sin_155]

/-- Solo el Gobierno continúa «en funciones» según el texto. -/
theorem enFunciones_soloGobierno : quienesDicen "en funciones" = [art 101 2] := by decide +kernel

/-- Arts. 122.3 y 159.3 frente a los arts. 101.2 y 78.3. -/
def consejoYTribunalSinProrroga : Hallazgo where
  nombre := "consejo-y-tribunal-sin-prorroga"
  clase := .laguna
  prueba := .lectura
  titulo := "Ni el Consejo General del Poder Judicial ni el Tribunal Constitucional tienen prórroga"
  defecto := "Sus miembros se nombran por cinco y nueve años, y ocho de cada órgano necesitan \
    tres quintos de una Cámara. Si esa mayoría no se alcanza, el texto no prevé segunda \
    vuelta, mayoría subsidiaria ni continuación de los salientes. Para el Gobierno y las \
    Diputaciones Permanentes sí escribió una cláusula de continuidad."
  objecion := "La continuidad se sigue de la necesidad de que el órgano exista. Es una \
    inferencia que el texto hace expresa en otros dos lugares y aquí no."
  citas := [
    (art 122 3, "veinte miembros nombrados por el Rey por un período de cinco años"),
    (art 122 3, "elegidos en ambos casos por mayoría de tres quintos de sus miembros"),
    (art 159 3, "serán designados por un período de nueve años"),
    (art 101 2, "continuará en funciones hasta la toma de posesión del nuevo Gobierno"),
    (art 78 3, "seguirán ejerciendo sus funciones hasta la constitución de las nuevas Cortes Generales")]
  teoremas := [``enFunciones_soloGobierno]

/-- Solo el art. 155.1 nombra a un Presidente de la Comunidad Autónoma. -/
theorem presidenteDeLaComunidad_soloArt155 :
    quienesDicen "Presidente de la Comunidad Autónoma" = [art 155 1] := by decide +kernel

/-- Art. 155.1 frente a los arts. 152.1, 147.2 c) y 69.5. -/
def presidenteAutonomicoPresupuesto : Hallazgo where
  nombre := "presidente-autonomico-presupuesto"
  clase := .laguna
  prueba := .lectura
  titulo := "El art. 155.1 presupone un Presidente que el texto solo exige a los Estatutos del 151"
  defecto := "Asamblea, Consejo de Gobierno y Presidente son obligatorios solo en los Estatutos \
    aprobados por el art. 151. Para los demás, el art. 147.2 c) deja las instituciones a cada \
    Estatuto, y el art. 69.5 prevé una Comunidad sin Asamblea. El art. 155.1 no tiene esa \
    cautela: su primer paso es un requerimiento a un Presidente, sin alternativa."
  objecion := "Todo Estatuto creará de hecho un Presidente. Es un dato sobre los Estatutos, no \
    algo que la Constitución fije."
  citas := [
    (art 155 1, "previo requerimiento al Presidente de la Comunidad Autónoma"),
    (art 152 1, "En los Estatutos aprobados por el procedimiento a que se refiere el artículo anterior"),
    (art 147 2, "La denominación, organización y sede de las instituciones autónomas propias"),
    (art 69 5, "a la Asamblea legislativa o, en su defecto, al órgano colegiado superior")]
  teoremas := [``presidenteDeLaComunidad_soloArt155]

/-- Art. 59.2 frente al art. 59.1. -/
def regenciaPorInhabilitacionSinFin : Hallazgo where
  nombre := "regencia-por-inhabilitacion-sin-fin"
  clase := .laguna
  prueba := .lectura
  titulo := "La Regencia por inhabilitación del Rey empieza por las Cortes y no tiene final"
  defecto := "La Regencia por minoría termina por sus propios términos, al acabar la minoría \
    de edad. La de inhabilitación empieza cuando las Cortes reconocen la imposibilidad, y el \
    texto no dice quién reconoce que ha cesado ni cuándo acaba. El único término escrito, la \
    mayoría de edad del heredero, cambia al Regente y no pone fin a la Regencia."
  objecion := "Las Cortes que reconocen la imposibilidad pueden reconocer su fin. Es una \
    inferencia por acto contrario; el texto no contiene esa facultad."
  citas := [
    (art 59 2, "y la imposibilidad fuere reconocida por las Cortes Generales"),
    (art 59 2, "hasta que el Príncipe heredero alcance la mayoría de edad"),
    (art 59 1, "y la ejercerá durante el tiempo de la minoría de edad del Rey")]

/-- Art. 60.1 con el art. 57.5. -/
def tutorSoloSiElReyHaMuerto : Hallazgo where
  nombre := "tutor-solo-si-el-rey-ha-muerto"
  clase := .laguna
  prueba := .lectura
  titulo := "El art. 60.1 supone muerto al Rey anterior: tras una abdicación ningún padre es tutor"
  defecto := "Los dos primeros llamados a la tutela presuponen una muerte: el testamento del \
    Rey difunto y un progenitor viudo. Si el Rey menor sucede por abdicación o renuncia, que \
    el art. 57.5 admite, no hay Rey difunto ni viudos, y el texto pasa al tutor nombrado por \
    las Cortes con ambos padres vivos. Esos mismos padres son llamados a la Regencia."
  objecion := "La ley orgánica del art. 57.5 puede resolverlo. Pero el art. 60.1 es una regla \
    cerrada de tres escalones y una ley orgánica no puede añadirle otro."
  citas := [
    (art 60 1, "la persona que en su testamento hubiese nombrado el Rey difunto"),
    (art 60 1, "será tutor el padre o la madre mientras permanezcan viudos"),
    (art 60 1, "En su defecto, lo nombrarán las Cortes Generales"),
    (art 57 5, "Las abdicaciones y renuncias")]

/-- Solo el art. 74.1 habla de la sesión conjunta. -/
theorem sesionConjunta_soloArt74 : quienesDicen "sesión conjunta" = [art 74 1] := by
  decide +kernel

/-- Art. 74.1 frente a los arts. 74.2 y 79.2. -/
def sesionConjuntaSinComputo : Hallazgo where
  nombre := "sesion-conjunta-sin-computo"
  clase := .laguna
  prueba := .lectura
  titulo := "La sesión conjunta del art. 74.1 no dice si vota como un cuerpo o por Cámaras"
  defecto := "Las decisiones del Título II (proveer a la sucesión, reconocer la inhabilitación, \
    nombrar la Regencia, autorizar la guerra) se toman en sesión conjunta. El texto no dice \
    si la mayoría es la del conjunto o la de cada Cámara; el art. 74.2 fija mayoría de cada \
    Cámara solo para otros tres casos. El resultado cambia: en un solo cómputo, el Congreso \
    puede imponerse a todo el Senado."
  objecion := "El art. 72.2 remite las sesiones conjuntas a un Reglamento de las Cortes \
    Generales. Es una delegación real, pero deja a un reglamento quién puede autorizar una \
    guerra, cuando para las demás decisiones el cómputo lo fija la Constitución."
  citas := [
    (art 74 1, "Las Cámaras se reunirán en sesión conjunta para ejercer las competencias no legislativas"),
    (art 74 2, "se adoptarán por mayoría de cada una de las Cámaras"),
    (art 79 2, "deberán ser aprobados por la mayoría de los miembros presentes")]
  teoremas := [``sesionConjunta_soloArt74]

/-- Los seis lugares que nombran al Consejo de Ministros; el art. 98, que
define el Gobierno, no está entre ellos. -/
theorem consejoDeMinistros_dondeAparece :
    quienesDicen "Consejo de Ministros" =
      [art 62, art 88, art 112, art 115 1, art 116 2, art 116 3] := by decide +kernel

/-- Arts. 62 f) y g), 88, 112, 115.1, 116.2 y 116.3 frente al art. 98.1. -/
def consejoDeMinistrosSinDefinir : Hallazgo where
  nombre := "consejo-de-ministros-sin-definir"
  clase := .laguna
  prueba := .lectura
  titulo := "El Consejo de Ministros decide en seis preceptos y ninguno dice quién lo forma"
  defecto := "El texto define el Gobierno (art. 98.1) y encomienda decretos, proyectos de ley, \
    los estados de alarma y de excepción y la deliberación previa a la disolución a un \
    Consejo de Ministros cuya composición no da. El art. 98.1 admite miembros del Gobierno \
    que no son Ministros; si se sientan en el Consejo no puede saberse por el texto."
  objecion := "El Consejo es el Gobierno reunido. Es lo natural, pero entonces miembros que \
    no son Ministros votan en un Consejo de Ministros, y el art. 116.2 usa los dos nombres en \
    una misma frase como si fueran cosas distintas."
  citas := [
    (art 98 1, "El Gobierno se compone del Presidente, de los Vicepresidentes, en su caso, de los Ministros"),
    (art 98 1, "y de los demás miembros que establezca la ley"),
    (art 116 2, "declarado por el Gobierno mediante decreto acordado en Consejo de Ministros"),
    (art 88, "Los proyectos de ley serán aprobados en Consejo de Ministros")]
  teoremas := [``consejoDeMinistros_dondeAparece]

/-- «Elecciones generales» aparece una sola vez. -/
theorem eleccionesGenerales_soloArt101 :
    quienesDicen "elecciones generales" = [art 101 1] := by decide +kernel

/-- Art. 101.1 frente a los arts. 99.1 y 115.1. -/
def eleccionesGeneralesSinDefinir : Hallazgo where
  nombre := "elecciones-generales-sin-definir"
  clase := .laguna
  prueba := .lectura
  titulo := "El Gobierno cesa tras elecciones generales; la investidura se abre al renovar el Congreso"
  defecto := "Elecciones generales aparece una vez y no se define, mientras el art. 115.1 \
    permite disolver una sola Cámara. Tras unas elecciones solo al Senado el texto no dice si \
    el Gobierno cesa; si cesa, el art. 99.1 no abre investidura, porque el Congreso no se ha \
    renovado. Dos artículos que deben activarse juntos dependen de términos distintos."
  objecion := "Elecciones generales significa elecciones al Congreso. Entonces generales es \
    un segundo nombre de lo que el art. 99.1 llama renovación del Congreso."
  citas := [
    (art 101 1, "El Gobierno cesa tras la celebración de elecciones generales"),
    (art 99 1, "Después de cada renovación del Congreso de los Diputados"),
    (art 115 1, "la disolución del Congreso, del Senado o de las Cortes Generales")]
  teoremas := [``eleccionesGenerales_soloArt101]

/-- Art. 69.3 (redacción de 2026) frente al art. 141.4. -/
def islaConCabildoFueraDeLaLista : Hallazgo where
  nombre := "isla-con-cabildo-fuera-de-la-lista"
  clase := .laguna
  prueba := .lectura
  titulo := "El art. 69.3 define la circunscripción por criterio abierto y reparte por lista cerrada"
  defecto := "La circunscripción se define por una propiedad, tener Cabildo o Consejo Insular, \
    y los escaños por once nombres. El art. 141.4 ordena que las islas de los archipiélagos \
    tengan ese órgano, sin lista. Una isla que lo tenga y no esté entre las once es \
    circunscripción sin número de Senadores, y solo una reforma constitucional lo arregla."
  objecion := "La lista es la regla y el criterio la describe. Entonces con Cabildo o Consejo \
    Insular es redacción sobrante."
  citas := [
    (art 69 3, "cada isla con Cabildo o Consejo Insular constituirá una circunscripción"),
    (art 69 3, "y uno a cada una de las siguientes islas"),
    (art 141 4, "las islas tendrán además su administración propia en forma de Cabildos o Consejos")]

/-- El texto no contiene la palabra «empate» ni, por tanto, «desempate». -/
theorem nadieDice_empate : nadieDice "empate" = true := by decide +kernel

/-- Art. 74.2 y art. 167.1 y 167.2. -/
def comisionParitariaSinRegla : Hallazgo where
  nombre := "comision-paritaria-sin-regla"
  clase := .laguna
  prueba := .lectura
  titulo := "Las comisiones paritarias de los arts. 74.2 y 167.1 no tienen regla de decisión"
  defecto := "Una comisión con igual número de Diputados y Senadores puede partirse por \
    mitades, que es justo el desacuerdo que la creó. El texto no fija mayoría interna, plazo \
    ni efecto si no presenta texto. En el art. 74.2 lo absorbe la decisión final del Congreso; \
    en el art. 167.2 el paso siguiente depende de que el texto de la comisión haya sido votado."
  objecion := "El texto del art. 167.2 puede ser el proyecto ya votado en el Senado, y los \
    Reglamentos fijan el funcionamiento de las comisiones. La primera lectura hace \
    prescindible una comisión que el art. 167.1 manda crear."
  citas := [
    (art 74 2, "una Comisión Mixta compuesta de igual número de Diputados y Senadores"),
    (art 167 1, "una Comisión de composición paritaria de Diputados y Senadores, que presentará un texto"),
    (art 167 2, "siempre que el texto hubiere obtenido el voto favorable de la mayoría absoluta del Senado")]
  teoremas := [``nadieDice_empate, ``tribunal_par_sin_desempate]

/-- Art. 69.5 frente al art. 69.6. -/
def senadoresDesignadosSinMandato : Hallazgo where
  nombre := "senadores-designados-sin-mandato"
  clase := .laguna
  prueba := .lectura
  titulo := "El mandato de los Senadores cuenta desde su elección; los del art. 69.5 son designados"
  defecto := "Los apartados 2 a 4 dicen elegir; el 5 dice designar y designación. El apartado \
    6 mide todo mandato desde la elección. Para un Senador designado no hay elección desde la \
    que contar, y si se le designa a mitad de legislatura el texto da dos finales posibles: \
    cuatro años desde la designación o la disolución de la Cámara."
  objecion := "Elección incluye la designación por una Asamblea, y los Estatutos concretan el \
    mandato. Entonces el art. 69.5 no tenía motivo para evitar la palabra, y el final del \
    mandato lo fija el art. 69.6 para todos los Senadores."
  citas := [
    (art 69 5, "Las Comunidades Autónomas designarán además un Senador"),
    (art 69 6, "El mandato de los Senadores termina cuatro años después de su elección"),
    (art 69 2, "En cada provincia se elegirán cuatro Senadores")]

/-- Art. 61.2 frente al art. 57.2. -/
def juramentoDelHerederoMayor : Hallazgo where
  nombre := "juramento-del-heredero-mayor"
  clase := .laguna
  prueba := .lectura
  titulo := "El heredero jura al alcanzar la mayoría de edad; quien hereda ya mayor no tiene momento"
  defecto := "El art. 57.2 prevé que se llegue a heredero por un hecho posterior al nacimiento. \
    Si esa persona ya es mayor de edad, el único momento que fija el art. 61.2 ha pasado y el \
    juramento de fidelidad al Rey y a la Constitución no llega a ser exigible."
  objecion := "Ese heredero jura al convertirse en heredero. Es lo sensato y no es lo que \
    dice el art. 61.2."
  citas := [
    (art 61 2, "El Príncipe heredero, al alcanzar la mayoría de edad"),
    (art 61 2, "prestarán el mismo juramento"),
    (art 57 2, "desde su nacimiento o desde que se produzca el hecho que origine el llamamiento")]

/-- Art. 113.3 frente al art. 115.2. -/
def censuraSinPlazoMaximo : Hallazgo where
  nombre := "censura-sin-plazo-maximo"
  clase := .laguna
  prueba := .lectura
  titulo := "La moción de censura tiene espera mínima, no máxima, y mientras tanto impide disolver"
  defecto := "El art. 113.3 fija cinco días mínimos antes de votar la moción y ningún máximo. \
    Mientras la moción esté en trámite el Presidente no puede proponer la disolución, de modo \
    que una décima parte de los Diputados congela esa facultad todo el tiempo que la votación \
    tarde en celebrarse."
  objecion := "El Reglamento del Congreso fija la fecha de la votación. Vale para el \
    calendario, pero el bloqueo constitucional de la disolución queda en manos de una norma \
    que controla la mayoría de la Cámara."
  citas := [
    (art 113 3, "no podrá ser votada hasta que transcurran cinco días desde su presentación"),
    (art 115 2, "no podrá presentarse cuando esté en trámite una moción de censura"),
    (art 113 2, "deberá ser propuesta al menos por la décima parte de los Diputados")]

/-- Las lagunas, de la más firme a la más discutible. -/
def lagunas : List Hallazgo := [
  investiduraSinReloj,
  regenciaPadreOMadre,
  plazosSinInicio,
  suspensionSinDesenlace,
  diputacionPermanenteSinArticulo155,
  presidenteAutonomicoPresupuesto,
  consejoYTribunalSinProrroga,
  regenciaPorInhabilitacionSinFin,
  tutorSoloSiElReyHaMuerto,
  sesionConjuntaSinComputo,
  consejoDeMinistrosSinDefinir,
  eleccionesGeneralesSinDefinir,
  islaConCabildoFueraDeLaLista,
  comisionParitariaSinRegla,
  senadoresDesignadosSinMandato,
  juramentoDelHerederoMayor,
  censuraSinPlazoMaximo]

theorem lagunas_citados : lagunas.all (·.citado) = true := by decide +kernel

end CE78.Hallazgos
