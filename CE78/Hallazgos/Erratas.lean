import CE78.Hallazgo

/-!
# Hallazgos: erratas y terminología

Deslices gramaticales del texto oficial y cosas nombradas de dos maneras.
Cuando el defecto consiste en que una frase está en el texto, o en que dos
grafías o nombres de lo mismo conviven, el teorema de citas es la prueba y el
hallazgo lleva `prueba := .lean`. Los demás dependen de una lectura.
-/

namespace CE78.Hallazgos

/-- Art. 151.2.5.º, art. 151.3 y D.T. 2.ª. -/
def apartadoNumeroYParrafo : Hallazgo where
  nombre := "apartado-numero-y-parrafo"
  clase := .errata
  prueba := .lean
  titulo := "El art. 151 llama a sus divisiones apartado, número y párrafo, con los nombres cruzados"
  defecto := "El ordinal 5.º del art. 151.2 llama apartado 2 de este número al ordinal 2.º: \
    apartado es el ordinal y número el bloque que lo contiene. La línea siguiente llama \
    párrafos a los mismos ordinales y apartado al bloque, y la D.T. 2.ª lo llama número. Con \
    el uso del resto del texto, el apartado 2 de este número no designa nada."
  objecion := "El contexto deja claro el destino. Para un lector sí; ninguna asignación única \
    de las tres palabras a los dos niveles resuelve las cuatro citas."
  citas := [
    (art 151 2, "De no alcanzarse el acuerdo a que se refiere el apartado 2 de este número"),
    (art 151 2, "en los términos del párrafo anterior"),
    (art 151 3, "En los casos de los párrafos 4.º y 5.º del apartado anterior"),
    (transitoria 2, "el artículo 151, número 2")]

/-- Art. 136.1 frente al art. 136.2. -/
def gestionEconomicaDeEstado : Hallazgo where
  nombre := "gestion-economica-de-estado"
  clase := .errata
  prueba := .lean
  titulo := "El art. 136.1 dice gestión económica de Estado, sin artículo"
  defecto := "Falta el artículo: de Estado por del Estado, como muestran el paralelo del \
    sector público en la misma frase y las cuentas del Estado del apartado siguiente."
  objecion := "De Estado podría leerse como adjetivo, igual que en asuntos de Estado. El \
    paralelismo con del sector público lo desmiente."
  citas := [
    (art 136 1, "de la gestión económica de Estado, así como del sector público"),
    (art 136 2, "Las cuentas del Estado y del sector público estatal")]

/-- Art. 116.6. -/
def declaracionNoModificaran : Hallazgo where
  nombre := "declaracion-no-modificaran"
  clase := .errata
  prueba := .lean
  titulo := "El art. 116.6 pone un sujeto singular con verbo plural: la declaración no modificarán"
  defecto := "El sujeto, la declaración, es singular y el verbo, modificarán, plural. Además \
    reconocidos, masculino plural, concuerda con el Gobierno y sus agentes y no con el \
    principio de responsabilidad, que es lo que la Constitución reconoce."
  objecion := "El plural se contagia de los tres estados enumerados. Explica el desliz, no lo \
    corrige."
  citas := [
    (art 116 6, "La declaración de los estados de alarma, de excepción y de sitio no modificarán"),
    (art 116 6, "de sus agentes reconocidos en la Constitución y en las leyes")]

/-- Art. 37.2 frente al art. 28.2. -/
def leyQuePuedanEstablecer : Hallazgo where
  nombre := "ley-que-puedan-establecer"
  clase := .errata
  prueba := .lean
  titulo := "El art. 37.2 dice la ley que regule y las limitaciones que puedan establecer"
  defecto := "Puedan no tiene sujeto plural. Si el sujeto es la ley, debería decir pueda; si \
    son los trabajadores y empresarios, serían ellos y no la ley quienes limitan sus propias \
    medidas de conflicto. La frase paralela del art. 28.2 no tiene ese inciso."
  objecion := "Es un impersonal al que le falta el se: puedan establecerse. De un modo u otro \
    hay una palabra equivocada o ausente."
  citas := [
    (art 37 2, "sin perjuicio de las limitaciones que puedan establecer, incluirá las garantías precisas"),
    (art 28 2, "La ley que regule el ejercicio de este derecho establecerá las garantías precisas")]

/-- Art. 116.5 frente al art. 169. -/
def algunosDeLosEstados : Hallazgo where
  nombre := "algunos-de-los-estados"
  clase := .errata
  prueba := .lean
  titulo := "El art. 116.5 veda disolver con algunos estados declarados; el art. 169 dice alguno"
  defecto := "La misma condición se escribe en plural en el art. 116.5 y en singular en el art. \
    169. Leído a la letra, el plural con verbo plural pide al menos dos estados declarados a \
    la vez, y un solo estado de alarma no impediría disolver el Congreso."
  objecion := "Algunos es un plural laxo por cualquiera de ellos. Es el sentido querido; la \
    cláusula gemela muestra que el redactor conocía el singular."
  citas := [
    (art 116 5, "mientras estén declarados algunos de los estados comprendidos en el presente artículo"),
    (art 169, "de vigencia de alguno de los estados previstos en el artículo 116")]

/-- Art. 168.2 frente a los arts. 168.1 y 167.1. -/
def dosTerciosDeAmbasCamaras : Hallazgo where
  nombre := "dos-tercios-de-ambas-camaras"
  clase := .errata
  prueba := .lean
  titulo := "El art. 168.2 pide dos tercios de ambas Cámaras donde el 168.1 dice de cada Cámara"
  defecto := "Las demás mayorías dobles son distributivas: de cada Cámara o de cada una de las \
    Cámaras. Solo la votación final del procedimiento agravado dice de ambas, fórmula que \
    admite también un cómputo conjunto. En ese cómputo el umbral se alcanza con menos de dos \
    tercios del Senado si el Congreso lo supera con holgura."
  objecion := "Ambas es aquí una variante de estilo de cada. Probable, pero es el único lugar \
    donde aparece y el lugar donde más importa el cómputo."
  citas := [
    (art 168 2, "que deberá ser aprobado por mayoría de dos tercios de ambas Cámaras"),
    (art 168 1, "por mayoría de dos tercios de cada Cámara"),
    (art 167 1, "una mayoría de tres quintos de cada una de las Cámaras")]

/-- Solo el art. 144 escribe «comunidad autónoma» en minúscula. -/
theorem comunidadAutonoma_minusculaSoloArt144 :
    quienesDicen "comunidad autónoma" = [art 144] := by decide +kernel

/-- Art. 144 a) frente al resto del texto (por ejemplo, art. 143.1). -/
def comunidadAutonomaEnMinuscula : Hallazgo where
  nombre := "comunidad-autonoma-en-minuscula"
  clase := .errata
  prueba := .lean
  titulo := "El art. 144 a) escribe comunidad autónoma en minúscula, única vez en el texto"
  defecto := "El texto reserva la minúscula para la comunidad en sentido social (los servicios \
    esenciales de la comunidad, arts. 28.2 y 37.2) y la mayúscula para el ente territorial. \
    El art. 144 a) es la única excepción, de modo que por la propia convención del texto \
    sería otra palabra."
  objecion := "Es ortografía sin efecto jurídico: el contexto no deja duda de que se trata de \
    una Comunidad Autónoma."
  citas := [
    (art 144, "Autorizar la constitución de una comunidad autónoma"),
    (art 143 1, "constituirse en Comunidades Autónomas"),
    (art 37 2, "los servicios esenciales de la comunidad")]
  teoremas := [``comunidadAutonoma_minusculaSoloArt144]

/-- Art. 74.2. -/
def ambosCasosDeTres : Hallazgo where
  nombre := "ambos-casos-de-tres"
  clase := .errata
  prueba := .lectura
  titulo := "El art. 74.2 enumera tres casos y sigue con en ambos casos"
  defecto := "Se citan tres decisiones (arts. 94.1, 145.2 y 158.2), se dividen en el primer \
    caso y los otros dos, y la frase siguiente dice en ambos casos. Si ambos son los otros \
    dos, la Comisión Mixta no existiría para los tratados del art. 94.1."
  objecion := "Ambos se refiere a los dos grupos recién formados, según qué Cámara inicia. Es \
    la lectura natural; exige que caso signifique dos cosas en frases consecutivas."
  citas := [
    (art 74 2, "previstas en los artículos 94, 1, 145, 2 y 158, 2"),
    (art 74 2, "En el primer caso, el procedimiento se iniciará por el Congreso, y en los otros dos, por el Senado"),
    (art 74 2, "En ambos casos, si no hubiera acuerdo entre Senado y Congreso")]

/-- «Revisión» solo aparece en los arts. 95.1 y 168.1. -/
theorem revision_dondeAparece : quienesDicen "revisión" = [art 95 1, art 168 1] := by
  decide +kernel

/-- Art. 95.1 frente a los arts. 168.1, 167.1 y 168.3. -/
def revisionOReforma : Hallazgo where
  nombre := "revision-o-reforma"
  clase := .errata
  prueba := .lectura
  titulo := "El art. 95.1 exige revisión constitucional, palabra que solo usa el art. 168.1"
  defecto := "Los arts. 166, 167 y 169 dicen reforma; revisión solo aparece en el art. 168.1 y \
    en el art. 95.1. Si la palabra es un término, todo tratado contrario a la Constitución \
    exige el procedimiento agravado, toque el artículo que toque. Y el propio art. 168.3 \
    llama reforma al resultado de una revisión."
  objecion := "Las dos palabras significan lo mismo en todo el texto. Entonces una sola cosa \
    tiene dos nombres, uno de ellos en el artículo que distingue procedimientos."
  citas := [
    (art 95 1, "exigirá la previa revisión constitucional"),
    (art 168 1, "Cuando se propusiere la revisión total de la Constitución o una parcial"),
    (art 167 1, "Los proyectos de reforma constitucional"),
    (art 168 3, "Aprobada la reforma por las Cortes Generales")]
  teoremas := [``revision_dondeAparece]

/-- Arts. 25.2, 94.1 c) y 81.1 (con el art. 53.2). -/
def derechosFundamentalesTresAlcances : Hallazgo where
  nombre := "derechos-fundamentales-tres-alcances"
  clase := .errata
  prueba := .lectura
  titulo := "Derechos fundamentales designa un Capítulo en el art. 25.2 y un Título en el 94.1 c)"
  defecto := "El art. 25.2 sitúa los derechos fundamentales en todo el Capítulo segundo, el \
    art. 94.1 c) en todo el Título I, y las reglas de protección cortan por Sección (arts. \
    53.2 y 168.1). La reserva de ley orgánica del art. 81.1 depende de ese conjunto y no \
    lleva calificativo: según la extensión elegida, la propiedad del art. 33 la exige o no."
  objecion := "Cada uso es local y lo fija su contexto. Vale para los arts. 25.2 y 94.1 c), \
    que dicen de qué Capítulo o Título hablan; el art. 81.1 no lo dice."
  citas := [
    (art 25 2, "gozará de los derechos fundamentales de este Capítulo"),
    (art 94 1, "los derechos y deberes fundamentales establecidos en el Título I"),
    (art 81 1, "las relativas al desarrollo de los derechos fundamentales y de las libertades públicas"),
    (art 53 2, "reconocidos en el artículo 14 y la Sección primera del Capítulo segundo")]

/-- Los tres apartados que hablan de «mayoría simple»; el art. 79.2, que fija
la regla general, no está entre ellos. -/
theorem mayoriaSimple_dondeAparece :
    quienesDicen "mayoría simple" = [art 90 2, art 99 3, art 112] := by decide +kernel

/-- Art. 79.2 frente a los arts. 90.2, 99.3 y 112. -/
def mayoriaSimpleSinDefinir : Hallazgo where
  nombre := "mayoria-simple-sin-definir"
  clase := .errata
  prueba := .lectura
  titulo := "La regla general es mayoría de los presentes; mayoría simple se usa y no se define"
  defecto := "El art. 79.2 exige la mayoría de los miembros presentes, que cuenta las \
    abstenciones como no favorables. Mayoría simple es otra expresión, sin definición. Si \
    significa más síes que noes, no es la regla del art. 79.2: con 176 presentes, un sí y 175 \
    abstenciones la alcanzan. Si significa lo mismo, una regla tiene dos nombres."
  objecion := "El uso fija mayoría simple como más síes que noes y el art. 79.2 se lee igual. \
    Entonces la fórmula inexacta es la del art. 79.2; una de las dos no dice lo que se aplica."
  citas := [
    (art 79 2, "deberán ser aprobados por la mayoría de los miembros presentes"),
    (art 99 3, "la confianza se entenderá otorgada si obtuviere la mayoría simple"),
    (art 112, "cuando vote a favor de la misma la mayoría simple de los Diputados"),
    (art 90 2, "aceptándolas o no por mayoría simple")]
  teoremas := [``mayoriaSimple_dondeAparece]

/-- Art. 81.1 frente al art. 86.1. -/
def electoralGeneralDosNombres : Hallazgo where
  nombre := "electoral-general-dos-nombres"
  clase := .errata
  prueba := .lean
  titulo := "Régimen electoral general (art. 81.1) y Derecho electoral general (art. 86.1)"
  defecto := "La materia reservada a ley orgánica y la materia vedada al decreto-ley se nombran \
    con sustantivos distintos. Si son lo mismo, el texto usa dos nombres; si no, la \
    diferencia no está definida y dos límites a dos fuentes no pueden igualarse."
  objecion := "Son sinónimos y el redactor varió la expresión. Es lo probable; la igualdad \
    hay que añadirla como supuesto."
  citas := [
    (art 81 1, "las que aprueben los Estatutos de Autonomía y el régimen electoral general"),
    (art 86 1, "ni al Derecho electoral general")]

/-- Solo la D.A. 1.ª habla de un «régimen foral». -/
theorem regimenForal_soloAdicional1 : quienesDicen "régimen foral" = [adicional 1] := by
  decide +kernel

/-- D.A. 1.ª. -/
def regimenForalSinAntecedente : Hallazgo where
  nombre := "regimen-foral-sin-antecedente"
  clase := .errata
  prueba := .lectura
  titulo := "La D.A. 1.ª dice dicho régimen foral sin haber mencionado ninguno"
  defecto := "Dicho remite a un régimen foral que el primer párrafo no nombra: habla de \
    derechos históricos de los territorios forales. Ningún otro precepto usa esas palabras, \
    y ninguno dice cuáles son los territorios forales."
  objecion := "Régimen foral y derechos históricos son lo mismo. Entonces una cosa tiene dos \
    nombres en dos frases consecutivas, y la segunda se presenta como ya dicha."
  citas := [
    (adicional 1, "ampara y respeta los derechos históricos de los territorios forales"),
    (adicional 1, "La actualización general de dicho régimen foral se llevará a cabo")]
  teoremas := [``regimenForal_soloAdicional1]

/-- Art. 94.1 a) frente a las letras b) a e) y al art. 94.2. -/
def tratadosSinConvenios : Hallazgo where
  nombre := "tratados-sin-convenios"
  clase := .errata
  prueba := .lectura
  titulo := "El art. 94.1 a) dice Tratados; las letras b) a e) dicen Tratados o convenios"
  defecto := "El encabezamiento y cuatro de las cinco letras cubren tratados o convenios; la \
    letra a) solo tratados. A la letra, un convenio de carácter político no necesita \
    autorización y cae en los restantes del art. 94.2."
  objecion := "Tratado y convenio son sinónimos y la letra a) abrevia. Entonces el par sobra \
    en las otras cuatro letras, donde el texto lo escribe siempre."
  citas := [
    (art 94 1, "a) Tratados de carácter político."),
    (art 94 1, "b) Tratados o convenios de carácter militar."),
    (art 94 2, "de la conclusión de los restantes tratados o convenios")]

/-- Art. 86.2 frente a los arts. 62 a) y f) y 91. -/
def promulgacionDelDecretoLey : Hallazgo where
  nombre := "promulgacion-del-decreto-ley"
  clase := .errata
  prueba := .lectura
  titulo := "El art. 86.2 cuenta desde la promulgación del decreto-ley; solo las leyes se promulgan"
  defecto := "El Rey promulga las leyes y expide los decretos. Un decreto-ley lo dicta el \
    Gobierno y ningún artículo prevé su promulgación, así que los treinta días del art. 86.2 \
    empiezan en un acto que el texto no define para esa norma."
  objecion := "Promulgación significa aquí publicación. Plausible, pero el art. 91 distingue \
    promulgar de publicar en la misma frase."
  citas := [
    (art 86 2, "en el plazo de los treinta días siguientes a su promulgación"),
    (art 62, "Sancionar y promulgar las leyes"),
    (art 62, "Expedir los decretos acordados en el Consejo de Ministros"),
    (art 91, "y las promulgará y ordenará su inmediata publicación")]

/-- D.T. 1.ª, 2.ª y 7.ª y D.A. 3.ª. -/
def organoPreautonomicoCincoNombres : Hallazgo where
  nombre := "organo-preautonomico-cinco-nombres"
  clase := .errata
  prueba := .lean
  titulo := "El órgano preautonómico recibe cinco nombres en cuatro disposiciones"
  defecto := "La D.T. 7.ª c) disuelve al organismo que no ejerza el derecho que le reconoce la \
    D.T. 1.ª, pero la D.T. 1.ª lo reconoce a los órganos colegiados superiores de un \
    territorio, no a un organismo. Las D.T. 2.ª y la D.A. 3.ª añaden otros tres nombres. Que \
    todos designen al mismo sujeto no lo dice ninguna."
  objecion := "Los cinco designan con claridad al consejo preautonómico. Probablemente, pero \
    la D.T. 7.ª c) atribuye a un nombre un derecho que el texto dio a otro."
  citas := [
    (transitoria 1, "sus órganos colegiados superiores"),
    (transitoria 2, "sus órganos preautonómicos colegiados superiores"),
    (transitoria 2, "a convocatoria del órgano colegiado preautonómico"),
    (transitoria 7, "Los organismos provisionales autonómicos"),
    (transitoria 7, "Si el organismo no hubiera ejercido el derecho que le reconoce la disposición transitoria primera"),
    (adicional 3, "del órgano provisional autonómico")]

/-- Arts. 69.5 y 152.1; arts. 147.2 y 81.1. -/
def mayusculasDesiguales : Hallazgo where
  nombre := "mayusculas-desiguales"
  clase := .errata
  prueba := .lean
  titulo := "Asamblea legislativa y Asamblea Legislativa; Estatutos de autonomía y de Autonomía"
  defecto := "El parlamento autonómico es Asamblea legislativa en el art. 69.5 y Asamblea \
    Legislativa en el art. 152.1. La norma institucional básica es Estatutos de autonomía en \
    el art. 147.2 y Estatutos de Autonomía en el art. 81.1. Un mismo objeto, dos grafías."
  objecion := "Es ortografía sin efecto jurídico. Cierto; importa a quien busque el término \
    en el texto, que debe conocer las dos formas."
  citas := [
    (art 69 5, "a la Asamblea legislativa o, en su defecto"),
    (art 152 1, "se basará en una Asamblea Legislativa"),
    (art 147 2, "Los Estatutos de autonomía deberán contener"),
    (art 81 1, "las que aprueben los Estatutos de Autonomía")]

/-- Art. 111.1. -/
def preguntasQueSeLeFormulen : Hallazgo where
  nombre := "preguntas-que-se-le-formulen"
  clase := .errata
  prueba := .lean
  titulo := "El art. 111.1 pone sujeto plural y pronombre singular: están sometidos, se le formulen"
  defecto := "El sujeto es el Gobierno y cada uno de sus miembros, con verbo en plural, y el \
    pronombre que lo recoge es le, en singular."
  objecion := "Le concuerda con el Gobierno o con cada uno, por proximidad de sentido. No \
    altera la regla."
  citas := [
    (art 111 1, "El Gobierno y cada uno de sus miembros están sometidos a las interpelaciones y preguntas que se le formulen")]

/-- Las erratas, de la más firme a la más discutible. -/
def erratas : List Hallazgo := [
  apartadoNumeroYParrafo,
  gestionEconomicaDeEstado,
  leyQuePuedanEstablecer,
  declaracionNoModificaran,
  ambosCasosDeTres,
  dosTerciosDeAmbasCamaras,
  comunidadAutonomaEnMinuscula,
  algunosDeLosEstados,
  revisionOReforma,
  derechosFundamentalesTresAlcances,
  mayoriaSimpleSinDefinir,
  electoralGeneralDosNombres,
  regimenForalSinAntecedente,
  tratadosSinConvenios,
  promulgacionDelDecretoLey,
  organoPreautonomicoCincoNombres,
  mayusculasDesiguales,
  preguntasQueSeLeFormulen]

theorem erratas_citados : erratas.all (·.citado) = true := by decide +kernel

end CE78.Hallazgos
