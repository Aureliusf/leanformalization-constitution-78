import CE78.Hallazgo
import CE78.Hallazgos.Pruebas

/-!
# Hallazgos: asimetrías

Reglas o protecciones que el texto da en un sentido y no en el simétrico, sin
anunciar la diferencia.
-/

namespace CE78.Hallazgos

/-- Art. 68.6 frente al art. 69.6 (con el art. 115.1). -/
def senadoSinPlazos : Hallazgo where
  nombre := "senado-sin-plazos"
  clase := .asimetria
  prueba := .lean
  titulo := "El Congreso tiene plazo para elegirse y para ser convocado; el Senado, ninguno"
  defecto := "El art. 69.6 copia el art. 68.4 palabra por palabra para el Senado, y nada copia \
    el art. 68.6. Cuando expira el mandato del Senado o se le disuelve solo, cosa que el art. \
    115.1 permite, el texto no fija ni la ventana de las elecciones ni el plazo para convocar \
    la Cámara elegida."
  objecion := "Las elecciones del art. 68.6 son las de ambas Cámaras. Su lugar, en el artículo \
    del Congreso, y su segunda frase, que nombra al Congreso electo, van en contra; y aun así \
    los veinticinco días son solo del Congreso."
  citas := [
    (art 68 6, "Las elecciones tendrán lugar entre los treinta días y sesenta días desde la terminación del mandato"),
    (art 68 6, "El Congreso electo deberá ser convocado dentro de los veinticinco días siguientes"),
    (art 69 6, "El mandato de los Senadores termina cuatro años después de su elección o el día de la disolución de la Cámara"),
    (art 68 4, "El mandato de los Diputados termina cuatro años después de su elección o el día de la disolución de la Cámara"),
    (art 115 1, "la disolución del Congreso, del Senado o de las Cortes Generales")]
  teoremas := [``senado_sin_plazos]

/-- Art. 56.3 frente a los arts. 65.1, 65.2 y 60.1. -/
def refrendoSoloExceptuaLaCasa : Hallazgo where
  nombre := "refrendo-solo-exceptua-la-casa"
  clase := .asimetria
  prueba := .lectura
  titulo := "El art. 56.3 solo exceptúa del refrendo el art. 65.2; el 65.1 dice también libremente"
  defecto := "Los actos del Rey están siempre refrendados y carecen de validez sin refrendo, \
    con una sola excepción citada. La distribución libre de su dotación (art. 65.1) se \
    describe con el mismo adverbio que el acto exceptuado y queda bajo la regla de invalidez. \
    Lo mismo alcanza al testamento que nombra tutor (art. 60.1)."
  objecion := "El art. 56.3 solo cubre los actos como Jefe del Estado, y distribuir un \
    presupuesto doméstico o testar es privado. El texto dice sus actos sin calificar, y \
    creyó necesario exceptuar los nombramientos de la Casa, que no son menos domésticos."
  citas := [
    (art 56 3, "Sus actos estarán siempre refrendados en la forma establecida en el artículo 64"),
    (art 56 3, "careciendo de validez sin dicho refrendo, salvo lo dispuesto en el artículo 65, 2"),
    (art 65 1, "y distribuye libremente la misma"),
    (art 65 2, "El Rey nombra y releva libremente a los miembros civiles y militares de su Casa"),
    (art 60 1, "la persona que en su testamento hubiese nombrado el Rey difunto")]

/-- Art. 168.1 frente a los arts. 55.1 y 53.2. -/
def garantiasFueraDelArticulo168 : Hallazgo where
  nombre := "garantias-fuera-del-articulo-168"
  clase := .asimetria
  prueba := .lectura
  titulo := "El art. 168 blinda la Sección primera y no los artículos que la suspenden o garantizan"
  defecto := "Los arts. 15 a 29 exigen dos tercios, disolución y referéndum. El art. 55, que \
    dice cuáles de ellos pueden suspenderse, y el art. 53, que les da fuerza vinculante, \
    contenido esencial y amparo, están fuera de la Sección primera y se reforman por el art. \
    167. Añadir un número a la lista del art. 55.1 o suprimir el art. 53.2 vacía un derecho \
    de la Sección primera sin tocarla."
  objecion := "Una reforma del art. 55 que alcance a un derecho de la Sección primera la \
    afecta en el sentido del art. 168.1. Esa lectura hace depender el procedimiento de los \
    efectos y no del lugar del texto reformado, que es como está escrito el art. 168.1."
  citas := [
    (art 168 1, "al Capítulo segundo, Sección primera del Título I, o al Título II"),
    (art 55 1, "Los derechos reconocidos en los artículos 17, 18, apartados 2 y 3"),
    (art 55 1, "podrán ser suspendidos"),
    (art 53 2, "reconocidos en el artículo 14 y la Sección primera del Capítulo segundo")]

/-- Art. 25.2 frente al art. 35.1. -/
def trabajoDelPresoYDelLibre : Hallazgo where
  nombre := "trabajo-del-preso-y-del-libre"
  clase := .asimetria
  prueba := .lectura
  titulo := "El trabajo remunerado del preso tiene amparo y art. 168; el derecho al trabajo, no"
  defecto := "El art. 25.2 está en la Sección primera: el derecho del condenado a un trabajo \
    remunerado y a la Seguridad Social tiene procedimiento preferente, amparo y reforma \
    agravada, y es de todo condenado. El derecho general al trabajo está en la Sección \
    segunda, sin amparo y con reforma ordinaria, y es solo de los españoles."
  objecion := "El art. 25.2 es una regla especial para quien está bajo custodia del Estado. \
    Explica el contenido, no que la protección más fuerte resulte de la colocación."
  citas := [
    (art 25 2, "En todo caso, tendrá derecho a un trabajo remunerado"),
    (art 25 2, "y a los beneficios correspondientes de la Seguridad Social"),
    (art 35 1, "Todos los españoles tienen el deber de trabajar y el derecho al trabajo")]

/-- «Español de nacimiento» aparece una sola vez. -/
theorem espanolDeNacimiento_soloArt60 :
    quienesDicen "español de nacimiento" = [art 60 1] := by decide +kernel

/-- Art. 60.1 frente a los arts. 59.4 y 11.2. -/
def tutorMasExigidoQueElRegente : Hallazgo where
  nombre := "tutor-mas-exigido-que-el-regente"
  clase := .asimetria
  prueba := .lectura
  titulo := "El tutor testamentario ha de ser español de nacimiento; al Regente le basta ser español"
  defecto := "El tutor nombrado en testamento debe ser español de nacimiento, categoría que \
    aparece una vez y no se define; la única que el texto dota de efectos es español de \
    origen (art. 11.2). Al Regente, que ejerce las funciones del Rey, le basta ser español. \
    El progenitor tutor y el tutor nombrado por las Cortes no tienen requisito escrito."
  objecion := "De nacimiento es un sinónimo antiguo de de origen, y la regla viene de \
    constituciones anteriores. Aun así el cargo menor lleva la prueba más estricta y más vaga."
  citas := [
    (art 60 1, "siempre que sea mayor de edad y español de nacimiento"),
    (art 59 4, "Para ejercer la Regencia es preciso ser español y mayor de edad"),
    (art 11 2, "Ningún español de origen podrá ser privado de su nacionalidad")]
  teoremas := [``espanolDeNacimiento_soloArt60]

/-- Las asimetrías, de la más firme a la más discutible. -/
def asimetrias : List Hallazgo := [
  senadoSinPlazos,
  refrendoSoloExceptuaLaCasa,
  garantiasFueraDelArticulo168,
  trabajoDelPresoYDelLibre,
  tutorMasExigidoQueElRegente]

theorem asimetrias_citados : asimetrias.all (·.citado) = true := by decide +kernel

end CE78.Hallazgos
