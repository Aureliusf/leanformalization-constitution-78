import CE78.Hallazgo

/-!
# Hallazgos: remisiones

Remisiones cuyo destino existe pero no contiene lo que la frase que remite
necesita, o remisiones por descripción que no encuentran destino. Ninguna
remisión numérica del texto vigente apunta a un apartado inexistente.
-/

namespace CE78.Hallazgos

/-- Art. 45.3 frente al art. 45.2 y 45.1. -/
def sancionAmbientalApartadoAnterior : Hallazgo where
  nombre := "sancion-ambiental-apartado-anterior"
  clase := .remision
  prueba := .lectura
  titulo := "El art. 45.3 sanciona a quien viole el apartado que solo obliga a los poderes públicos"
  defecto := "El deber de todos de conservar el medio ambiente está en el art. 45.1. El apartado \
    anterior al 45.3 es el 45.2, cuyo único mandato se dirige a los poderes públicos. Leída a \
    la letra, la cláusula de sanciones y reparación recae sobre los poderes públicos que no \
    velen, y el deber general del 45.1 queda sin ella."
  objecion := "El art. 45.2 fija un objetivo, la utilización racional de los recursos, que \
    cualquiera puede violar. Pero el apartado no impone conducta alguna a los particulares."
  citas := [
    (art 45 3, "Para quienes violen lo dispuesto en el apartado anterior"),
    (art 45 2, "Los poderes públicos velarán por la utilización racional"),
    (art 45 1, "así como el deber de conservarlo")]

/-- D.T. 3.ª frente al art. 143.2. -/
def dt3MiembrosDeCorporaciones : Hallazgo where
  nombre := "dt3-miembros-de-corporaciones"
  clase := .remision
  prueba := .lectura
  titulo := "La D.T. 3.ª atribuye al art. 143.2 una iniciativa de miembros que este no contiene"
  defecto := "El art. 143.2 da la iniciativa autonómica a Diputaciones, órganos interinsulares \
    y municipios, todos ellos corporaciones. No da nada a sus miembros. La D.T. 3.ª difiere \
    una iniciativa que dice prevista en un apartado que no la prevé."
  objecion := "La expresión o de sus miembros alude sin rigor a los concejales y diputados que \
    votan los acuerdos. No cambia el efecto, pero la descripción no coincide con su destino."
  citas := [
    (transitoria 3, "por parte de las Corporaciones locales o de sus miembros"),
    (transitoria 3, "prevista en el apartado 2 del artículo 143"),
    (art 143 2, "corresponde a todas las Diputaciones interesadas o al órgano interinsular")]

/-- D.T. 2.ª frente al art. 148.2 (compárese el art. 151.1). -/
def dt2FormaDelArticulo148 : Hallazgo where
  nombre := "dt2-forma-del-articulo-148"
  clase := .remision
  prueba := .lectura
  titulo := "La D.T. 2.ª remite a territorios sin Estatuto a la forma del art. 148.2: reformarlo"
  defecto := "La única forma que prevé el art. 148.2 es esperar cinco años y reformar el \
    Estatuto. Los destinatarios de la D.T. 2.ª solo tienen regímenes provisionales, no un \
    Estatuto que reformar, y la misma frase ordena después elaborar el primero. Lo que se \
    quiso citar es el efecto del art. 151.1, no la forma del 148.2."
  objecion := "En la forma equivale a con el alcance: el techo competencial del art. 149 que \
    abre el 148.2. Funciona, pero lee forma como marco y prescinde de las dos condiciones que \
    el apartado citado sí enuncia."
  citas := [
    (transitoria 2, "podrán proceder inmediatamente en la forma que se prevé en el apartado 2"),
    (art 148 2, "Transcurridos cinco años, y mediante la reforma de sus Estatutos"),
    (transitoria 2, "El proyecto de Estatuto será elaborado"),
    (art 151 1, "No será preciso dejar transcurrir el plazo de cinco años")]

/-- Solo la D.T. 8.ª.3 habla de una edad para el voto. -/
theorem edadParaElVoto_soloTransitoria :
    quienesDicen "edad para el voto" = [transitoria 8 3] := by decide +kernel

/-- D.T. 8.ª.3 frente a los arts. 12 y 68.5. -/
def dt8EdadParaElVoto : Hallazgo where
  nombre := "dt8-edad-para-el-voto"
  clase := .remision
  prueba := .lectura
  titulo := "La D.T. 8.ª.3 aplica lo dispuesto sobre la edad para el voto, y nada lo dispone"
  defecto := "Ningún precepto fija una edad para votar. El art. 12 fija la mayoría de edad sin \
    mencionar el voto y el art. 68.5 condiciona el sufragio al pleno uso de los derechos \
    políticos sin mencionar la edad. La remisión por descripción no tiene destino: el enlace \
    entre mayoría de edad y voto lo pone el lector."
  objecion := "Los arts. 12 y 68.5 leídos juntos son lo que la transitoria quiere decir. Como \
    intención es plausible, pero una ley que fijara otra edad de voto no contradiría ninguna \
    de las frases citadas."
  citas := [
    (transitoria 8 3, "así como lo dispuesto en la misma respecto a la edad para el voto"),
    (art 12, "Los españoles son mayores de edad a los dieciocho años"),
    (art 68 5, "todos los españoles que estén en pleno uso de sus derechos políticos")]
  teoremas := [``edadParaElVoto_soloTransitoria]

/-- Art. 157.3 frente al art. 157.1. -/
def competenciasFinancierasEnumeradas : Hallazgo where
  nombre := "competencias-financieras-enumeradas"
  clase := .remision
  prueba := .lectura
  titulo := "El art. 157.3 remite a competencias enumeradas donde el 157.1 enumera recursos"
  defecto := "El apartado 1 es una lista de cinco clases de ingresos, de la a) a la e). No \
    enumera ninguna competencia. La ley orgánica del 157.3 recibe como objeto algo que su \
    destino no contiene."
  objecion := "Cada recurso lleva implícita la potestad de obtenerlo. Encaja con los impuestos \
    propios y el crédito, no con los impuestos cedidos, las transferencias del Fondo ni los \
    rendimientos patrimoniales, que se reciben y no se ejercen."
  citas := [
    (art 157 3, "las competencias financieras enumeradas en el precedente apartado 1"),
    (art 157 1, "Los recursos de las Comunidades Autónomas estarán constituidos por"),
    (art 157 1, "Transferencias de un Fondo de Compensación interterritorial")]

/-- Art. 59.2 frente al art. 59.1. -/
def regenciaPorInhabilitacionPadresDelRey : Hallazgo where
  nombre := "regencia-por-inhabilitacion-padres-del-rey"
  clase := .remision
  prueba := .lectura
  titulo := "El art. 59.2 remite al 59.1 y llama a los padres del Rey inhabilitado, no del heredero"
  defecto := "El art. 59.1 está escrito para un Rey menor. Trasladado por remisión al Rey \
    inhabilitado con heredero menor, el primer llamado es el padre o la madre del propio Rey \
    adulto, y el consorte del Rey, que es el otro progenitor del heredero, no es llamado."
  objecion := "De la manera prevista importa el esquema con el heredero en el lugar del Rey. \
    Es la lectura sensata, pero hace una sustitución que el texto no hace: las palabras \
    citadas dicen del Rey."
  citas := [
    (art 59 2, "se procederá de la manera prevista en el apartado anterior"),
    (art 59 2, "hasta que el Príncipe heredero alcance la mayoría de edad"),
    (art 59 1, "el padre o la madre del Rey y, en su defecto, el pariente mayor de edad")]

/-- Art. 153 b) frente al art. 150.2. -/
def funcionesDelegadasSinTransferidas : Hallazgo where
  nombre := "funciones-delegadas-sin-transferidas"
  clase := .remision
  prueba := .lectura
  titulo := "El art. 153 b) controla funciones delegadas; el art. 150.2 habla de transferir o delegar"
  defecto := "El destino nombra dos operaciones, transferir y delegar, sobre facultades. La \
    regla que remite nombra una sola, sobre funciones. Las facultades transferidas no tienen \
    órgano de control en la lista del art. 153, aunque el art. 150.2 anuncia formas de control \
    que se reserve el Estado."
  objecion := "Delegadas cubre sin rigor las dos operaciones. Entonces transferir o delegar \
    sería una redundancia en el art. 150.2."
  citas := [
    (art 153, "el del ejercicio de funciones delegadas a que se refiere el apartado 2 del artículo 150"),
    (art 150 2, "El Estado podrá transferir o delegar en las Comunidades Autónomas"),
    (art 150 2, "así como las formas de control que se reserve el Estado")]

/-- Las remisiones, de la más firme a la más discutible. -/
def remisiones : List Hallazgo := [
  sancionAmbientalApartadoAnterior,
  dt3MiembrosDeCorporaciones,
  dt2FormaDelArticulo148,
  dt8EdadParaElVoto,
  competenciasFinancierasEnumeradas,
  regenciaPorInhabilitacionPadresDelRey,
  funcionesDelegadasSinTransferidas]

theorem remisiones_citados : remisiones.all (·.citado) = true := by decide +kernel

end CE78.Hallazgos
