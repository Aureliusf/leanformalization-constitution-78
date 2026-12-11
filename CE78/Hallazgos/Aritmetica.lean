import CE78.Hallazgo
import CE78.Hallazgos.Pruebas

/-!
# Hallazgos: aritmética

Cuotas que no suman y fracciones que no caben. Las sumas de los arts. 122.3
(12 + 4 + 4 = 20) y 159.1 (4 + 4 + 2 + 2 = 12) sí salen, y las mayorías del
Congreso están estrictamente ordenadas para todo tamaño entre 300 y 400.
-/

namespace CE78.Hallazgos

/-- Los Senadores insulares del art. 69.3 (tres islas con tres, ocho con uno)
no se dejan repartir a cuatro por provincia, sea cual sea el número de
provincias insulares. -/
theorem senadoresInsulares_noMultiploDeCuatro : ∀ p : Nat, 4 * p ≠ 3 * 3 + 8 * 1 := by omega

/-- Art. 69.2 frente al art. 69.3 (redacción de 2026). -/
def senadoresInsularesYCuatroPorProvincia : Hallazgo where
  nombre := "senadores-insulares-y-cuatro-por-provincia"
  clase := .aritmetica
  prueba := .lean
  titulo := "Cuatro Senadores en cada provincia (art. 69.2) y diecisiete en las islas (art. 69.3)"
  defecto := "El art. 69.2 es universal: en cada provincia, cuatro. El art. 69.3 da a las islas \
    3 x 3 + 8 x 1 = 17 Senadores sin decir no obstante ni en lugar de. Si sustituye a la \
    regla general, 17 no es múltiplo de 4 y alguna provincia insular no elige cuatro; si se \
    suma a ella, cada provincia insular elige cuatro más. El texto no escoge."
  objecion := "El art. 69.3 es la regla especial de las provincias insulares y desplaza allí al \
    69.2. Es la lectura natural, pero la excepción no se anuncia, y el art. 69.4 muestra que \
    cuando el texto quiere un régimen aparte nombra un territorio que no es provincia."
  citas := [
    (art 69 2, "En cada provincia se elegirán cuatro Senadores"),
    (art 69 3, "correspondiendo tres a cada una de las islas mayores"),
    (art 69 3, "y uno a cada una de las siguientes islas: Ibiza, Formentera, Menorca, Fuerteventura, La Gomera, El Hierro, Lanzarote y La Palma")]
  teoremas := [``senadoresInsulares_noMultiploDeCuatro, ``islas_no_son_cuatro_por_provincia, ``art692_sin_excepcion]

/-- Art. 159.3 (con el art. 159.1). -/
def renovacionPorTerciosYNueveAnos : Hallazgo where
  nombre := "renovacion-por-tercios-y-nueve-anos"
  clase := .aritmetica
  prueba := .lectura
  titulo := "Nueve años por miembro y renovación por tercios cada tres solo casan sin vacantes"
  defecto := "El art. 159.3 fija dos cosas: cada miembro sirve nueve años y un tercio, cuatro \
    de doce, se renueva cada tres. Solo son compatibles si todo nombramiento ocurre en fecha \
    de renovación. Quien cubre una vacante o es nombrado con retraso sirve nueve años y sale \
    fuera de ciclo, o sale con su tercio y sirve menos de nueve. No hay regla para el sustituto."
  objecion := "Los nueve años son de la plaza y no de la persona, y el sustituto sirve el \
    resto. Conserva los tercios, pero el art. 159.3 predica el período de los miembros."
  citas := [
    (art 159 3, "serán designados por un período de nueve años y se renovarán por terceras partes cada tres"),
    (art 159 1, "El Tribunal Constitucional se compone de 12 miembros")]

/-- Art. 68.2 frente al art. 68.3; art. 69.5. -/
def proporcionalConUnEscano : Hallazgo where
  nombre := "proporcional-con-un-escano"
  clase := .aritmetica
  prueba := .lectura
  titulo := "Se pide representación proporcional donde solo hay un escaño que repartir"
  defecto := "Un escaño no se reparte en proporción. Ceuta y Melilla tienen un Diputado cada \
    una: o son circunscripciones, y el art. 68.3 no puede cumplirse en ellas, o no lo son, \
    porque la circunscripción es la provincia, y esos Diputados se eligen sin sistema \
    declarado. Una Comunidad con menos de un millón de habitantes designa un solo Senador y \
    debe asegurar en todo caso la representación proporcional."
  objecion := "Con un escaño el criterio proporcional degenera en mayoritario y sigue \
    atendido, y adecuada significa hasta donde el número permite. Vale para el art. 69.5; para \
    Ceuta y Melilla una de las dos frases del art. 68 no encaja."
  citas := [
    (art 68 2, "La circunscripción electoral es la provincia"),
    (art 68 2, "estarán representadas cada una de ellas por un Diputado"),
    (art 68 3, "en cada circunscripción atendiendo a criterios de representación proporcional"),
    (art 69 5, "un Senador y otro más por cada millón de habitantes"),
    (art 69 5, "que asegurarán, en todo caso, la adecuada representación proporcional")]

/-- Los hallazgos de aritmética, del más firme al más discutible. -/
def aritmetica : List Hallazgo := [
  senadoresInsularesYCuatroPorProvincia,
  renovacionPorTerciosYNueveAnos,
  proporcionalConUnEscano]

theorem aritmetica_citados : aritmetica.all (·.citado) = true := by decide +kernel

end CE78.Hallazgos
