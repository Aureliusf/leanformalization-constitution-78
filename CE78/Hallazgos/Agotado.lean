import CE78.Hallazgo

/-!
# Hallazgos: disposiciones agotadas

Disposiciones que regulan algo ya ocurrido. `agotados` recoge solo la clase
estricta: los apartados que se agotan por su propia letra, porque llevan una
fecha fija o se atan a un acontecimiento que solo puede ocurrir una vez. Las
que solo están agotadas dado un hecho que el texto no afirma (que ya no quedan
regímenes provisionales de autonomía, que los arts. 68 y 69 ya tienen
desarrollo legal) figuran como hallazgos y quedan fuera de la lista.
-/

namespace CE78.Hallazgos

/-- D.T. 8.ª.1. -/
def dt8MandatoHasta1981 : Hallazgo where
  nombre := "dt8-mandato-hasta-1981"
  clase := .agotado
  prueba := .lectura
  titulo := "La D.T. 8.ª.1 habilita a las Cámaras constituyentes hasta el 15 de junio de 1981"
  defecto := "El sujeto lo fija un hecho único, haber aprobado la Constitución, y su mandato \
    tiene una fecha máxima expresa. Pasada esa fecha la disposición no puede habilitar a \
    ninguna Cámara."
  objecion := "El derecho transitorio nace para agotarse y conserva valor para juzgar actos de \
    aquel período. Es cierto, y es compatible con que su efecto esté agotado para toda fecha \
    posterior; ninguna reforma lo ha retirado del texto."
  citas := [
    (transitoria 8 1, "Las Cámaras que han aprobado la presente Constitución"),
    (transitoria 8 1, "sin que en ningún caso su mandato se extienda más allá del 15 de junio de 1981")]

/-- D.T. 8.ª.2. -/
def dt8ActualPresidente : Hallazgo where
  nombre := "dt8-actual-presidente"
  clase := .agotado
  prueba := .lectura
  titulo := "La D.T. 8.ª.2 da treinta días desde la promulgación al actual Presidente del Gobierno"
  defecto := "El plazo son treinta días contados desde la promulgación de la Constitución y el \
    destinatario es el Presidente del Gobierno en ejercicio ese día. Ni el plazo ni la persona \
    pueden volver a darse."
  objecion := "Como toda transitoria, cumplió su función. Sigue en el texto vigente con un \
    actual que ya no designa a nadie."
  citas := [
    (transitoria 8 2, "a partir de la citada promulgación se abrirá un período de treinta días"),
    (transitoria 8 2, "Durante este período, el actual Presidente del Gobierno")]

/-- D.T. 9.ª. -/
def dt9PrimeraRenovacionDelTribunal : Hallazgo where
  nombre := "dt9-primera-renovacion-del-tribunal"
  clase := .agotado
  prueba := .lectura
  titulo := "La D.T. 9.ª regula las dos primeras renovaciones del Tribunal y anuncia su propio fin"
  defecto := "Ordena un sorteo a los tres años de la primera elección de los miembros del \
    Tribunal Constitucional y otro tres años después. La propia disposición declara que a \
    partir de entonces rige el art. 159.3, de modo que no puede aplicarse una tercera vez."
  objecion := "Se agota porque así fue diseñada. El hallazgo es que el texto vigente conserva \
    una regla que se da a sí misma por terminada."
  citas := [
    (transitoria 9, "A los tres años de la elección por vez primera de los miembros del Tribunal Constitucional"),
    (transitoria 9, "Del mismo modo se procederá transcurridos otros tres años"),
    (transitoria 9, "A partir de entonces se estará a lo establecido en el número 3 del artículo 159")]

/-- D.T. 3.ª. -/
def dt3PrimerasEleccionesLocales : Hallazgo where
  nombre := "dt3-primeras-elecciones-locales"
  clase := .agotado
  prueba := .lectura
  titulo := "La D.T. 3.ª difiere la iniciativa autonómica hasta las primeras elecciones locales"
  defecto := "El aplazamiento dura hasta un acontecimiento único: las primeras elecciones \
    locales una vez vigente la Constitución. Celebradas estas, la disposición no difiere nada \
    y no puede volver a hacerlo."
  objecion := "Que esas elecciones se celebraron es un hecho que el texto no afirma. Es el \
    único dato externo necesario, y el acontecimiento no puede repetirse por definición."
  citas := [
    (transitoria 3, "se entiende diferida, con todos sus efectos"),
    (transitoria 3, "hasta la celebración de las primeras elecciones locales una vez vigente la Constitución")]

/-- D.T. 8.ª.3 (con el art. 69.3, reformado en 2026). -/
def dt8NormasElectoralesAnteriores : Hallazgo where
  nombre := "dt8-normas-electorales-anteriores"
  clase := .agotado
  prueba := .lectura
  titulo := "La D.T. 8.ª.3 no lleva fecha y cita un art. 69.3 que la reforma de 2026 reescribió"
  defecto := "El apartado revive las normas electorales anteriores si los arts. 68 y 69 no \
    tienen desarrollo legal, y no pone fecha propia. O está agotado, y es texto muerto, o \
    sigue vivo, y su remisión numérica al art. 69.3 incorpora ahora la lista de islas de 2026, \
    que no existía cuando se dictaron aquellas normas."
  objecion := "El apartado se rige por los treinta días del apartado 2 y por el límite de 1981 \
    del apartado 1, así que está agotado. Es la lectura natural; se apoya en el contexto y no \
    en la letra del apartado, por eso queda fuera de la lista estricta."
  citas := [
    (transitoria 8 3, "si no se hubiera desarrollado legalmente lo previsto en los artículos 68 y 69"),
    (transitoria 8 3, "serán de aplicación en las elecciones las normas vigentes con anterioridad"),
    (transitoria 8 3, "y lo establecido en el artículo 69,3"),
    (art 69 3, "y uno a cada una de las siguientes islas: Ibiza, Formentera")]

/-- D.T. 1.ª, 2.ª y 7.ª y D.A. 3.ª. -/
def organosProvisionalesDeAutonomia : Hallazgo where
  nombre := "organos-provisionales-de-autonomia"
  clase := .agotado
  prueba := .lectura
  titulo := "Tres transitorias y la D.A. 3.ª regulan órganos provisionales que la D.T. 7.ª disuelve"
  defecto := "Las D.T. 1.ª y 2.ª dan facultades a los órganos de los regímenes provisionales de \
    autonomía, y la D.T. 2.ª fija a sus destinatarios en el momento de promulgarse la \
    Constitución. La D.T. 7.ª disuelve esos organismos al constituirse los órganos \
    estatutarios, al fracasar la iniciativa o a los tres años sin ejercerla. La D.A. 3.ª \
    todavía prevé su informe."
  objecion := "Que ya no queda ningún régimen provisional es un hecho que el texto no afirma: \
    una iniciativa ejercida y nunca resuelta no cae en ningún caso de la D.T. 7.ª. Por eso \
    estas disposiciones no están en la lista estricta."
  citas := [
    (transitoria 1, "En los territorios dotados de un régimen provisional de autonomía"),
    (transitoria 2, "cuenten, al tiempo de promulgarse esta Constitución, con regímenes provisionales de autonomía"),
    (transitoria 7, "Los organismos provisionales autonómicos se considerarán disueltos en los siguientes casos"),
    (adicional 3, "o, en su caso, del órgano provisional autonómico")]

/-- Los hallazgos de disposiciones agotadas, del más firme al más discutible. -/
def agotado : List Hallazgo := [
  dt8MandatoHasta1981,
  dt8ActualPresidente,
  dt9PrimeraRenovacionDelTribunal,
  dt3PrimerasEleccionesLocales,
  dt8NormasElectoralesAnteriores,
  organosProvisionalesDeAutonomia]

theorem agotado_citados : agotado.all (·.citado) = true := by decide +kernel

/-- Los apartados agotados por su propia letra: fecha fija (D.T. 8.ª.1),
plazo contado desde la promulgación y persona en ejercicio ese día (D.T.
8.ª.2), o acontecimiento que solo ocurre una vez (D.T. 3.ª, D.T. 9.ª).

INTERPRETACIÓN: clase estricta. Quedan fuera la D.T. 8.ª.3, que no lleva
fecha propia, y las D.T. 1.ª, 2.ª y 7.ª y el inciso de la D.A. 3.ª, agotadas
solo si ya no existe ningún régimen provisional de autonomía, cosa que el
texto no afirma. Se rechaza la lectura amplia, que las cuenta, y la más
amplia aún, que añade la D.D. y la D.F. por haber producido ya su efecto. -/
def agotados : List Ref := [transitoria 3, transitoria 8 1, transitoria 8 2, transitoria 9]

/-- Todos los apartados de `agotados` existen en el texto vigente. -/
theorem agotados_existen : agotados.all existe = true := by decide +kernel

/-- Palabras de los apartados agotados por su propia letra. -/
theorem palabras_agotados : palabrasDe (agotados.contains ·) = 321 := by decide +kernel

/-- Palabras del texto vigente. -/
theorem palabras_totales : palabrasTotales = 16889 := by decide +kernel

/-- Las disposiciones agotadas son algo menos del 2 % del texto: entre 19 y
20 palabras de cada mil. -/
theorem proporcion_agotados :
    19 * palabrasTotales < 1000 * palabrasDe (agotados.contains ·) ∧
    1000 * palabrasDe (agotados.contains ·) < 20 * palabrasTotales := by decide +kernel

end CE78.Hallazgos
