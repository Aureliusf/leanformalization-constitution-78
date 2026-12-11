import CE78.Hallazgo
import CE78.Hallazgos.Pruebas

/-!
# Hallazgos: contradicciones

Pares de reglas vigentes que, leídas como están escritas, no pueden cumplirse
a la vez en algún caso que el propio texto admite. Van de la más firme a la
más discutible; `objecion` recoge la mejor lectura que salva cada una.
-/

namespace CE78.Hallazgos

/-- Art. 99.5 y art. 168.1 frente al art. 116.5 (con los arts. 115.3 y 169). -/
def disolucionObligadaYProhibida : Hallazgo where
  nombre := "disolucion-obligada-y-prohibida"
  clase := .contradiccion
  prueba := .lean
  titulo := "El art. 116.5 prohíbe la disolución que los arts. 99.5 y 168.1 ordenan"
  defecto := "Si los dos meses del art. 99.5 vencen con un estado de alarma, excepción o sitio \
    declarado, el Rey debe disolver ambas Cámaras y no puede disolver el Congreso. Lo mismo \
    ocurre con la disolución inmediata del art. 168.1 cuando la reforma se inició antes de \
    declararse el estado, porque el art. 169 solo impide iniciarla. Ninguna de las reglas cede \
    ante la otra, y donde el texto quiso una prioridad la escribió (art. 115.3)."
  objecion := "El art. 116.5 es la regla especial y aplaza la disolución hasta que termine el \
    estado. Es una reparación razonable, pero ni el art. 99.5 ni el 168.1 prevén un \
    aplazamiento y el 168.1 dice inmediata."
  citas := [
    (art 99 5, "el Rey disolverá ambas Cámaras y convocará nuevas elecciones"),
    (art 168 1, "y a la disolución inmediata de las Cortes"),
    (art 116 5, "No podrá procederse a la disolución del Congreso mientras estén declarados"),
    (art 169, "No podrá iniciarse la reforma constitucional"),
    (art 115 3, "salvo lo dispuesto en el artículo 99, apartado 5")]
  teoremas := [``disolucion_995_mandada_y_vedada, ``disolucion_1681_mandada_y_vedada, ``choque_995_1165_alcanzable, ``art169_solo_veda_iniciar, ``disoluciones_sin_remision, ``salvedades_expresas]

/-- Art. 115.3 frente al art. 168.1. -/
def disolucionAgravadaAntesDelAno : Hallazgo where
  nombre := "disolucion-agravada-antes-del-ano"
  clase := .contradiccion
  prueba := .lean
  titulo := "El art. 115.3 solo exceptúa el art. 99.5; la disolución del art. 168.1 queda vedada"
  defecto := "El art. 115.3 prohíbe toda nueva disolución antes de un año desde la anterior y \
    nombra una sola excepción, la del art. 99.5. Unas Cortes que aprueben el principio de una \
    reforma agravada en su primer año deben disolverse de inmediato (art. 168.1) y no pueden \
    disolverse (art. 115.3)."
  objecion := "El art. 115.3 solo limita la disolución que propone el Presidente (art. 115.1). \
    Pero entonces la excepción del art. 99.5, que tampoco propone el Presidente, sobraría: su \
    presencia muestra que la prohibición alcanza a disoluciones ajenas al art. 115.1."
  citas := [
    (art 115 3, "No procederá nueva disolución antes de que transcurra un año desde la anterior"),
    (art 115 3, "salvo lo dispuesto en el artículo 99, apartado 5"),
    (art 168 1, "y a la disolución inmediata de las Cortes")]
  teoremas := [``disolucion_1681_antes_del_anio, ``salvedad_1153_resuelve_995, ``disoluciones_sin_remision]

/-- Art. 81.2 frente al art. 90.1 y 90.2. -/
def organicaEnmendadaPorMayoriaSimple : Hallazgo where
  nombre := "organica-enmendada-por-mayoria-simple"
  clase := .contradiccion
  prueba := .lean
  titulo := "Una ley orgánica puede quedar fijada por mayoría simple tras las enmiendas del Senado"
  defecto := "El art. 81.2 exige mayoría absoluta del Congreso en una votación final sobre el \
    conjunto. El art. 90, que se aplica expresamente a los proyectos de ley orgánica, deja que \
    el Congreso acepte las enmiendas del Senado por mayoría simple y pasa el proyecto a la \
    sanción. El texto que se convierte en ley no es entonces el que obtuvo la mayoría absoluta."
  objecion := "La votación final del art. 81.2 se celebra después del trámite del Senado. El \
    texto no lo dice, y el art. 90.2 enumera lo que el Congreso debe hacer antes de la sanción \
    sin mencionar otra votación."
  citas := [
    (art 81 2, "exigirá mayoría absoluta del Congreso, en una votación final sobre el conjunto"),
    (art 90 1, "Aprobado un proyecto de ley ordinaria u orgánica por el Congreso"),
    (art 90 2, "o se pronuncie sobre las enmiendas, aceptándolas o no por mayoría simple")]
  teoremas := [``enmienda_organica_sin_absoluta]

/-- Art. 53.2 frente al art. 162.1 b) (enlazados por el art. 161.1 b). -/
def amparoCiudadanoOPersona : Hallazgo where
  nombre := "amparo-ciudadano-o-persona"
  clase := .contradiccion
  prueba := .lectura
  titulo := "El amparo es de cualquier ciudadano (art. 53.2) y de toda persona (art. 162.1 b)"
  defecto := "El artículo que crea el recurso lo da a cualquier ciudadano; el que fija la \
    legitimación, a toda persona natural o jurídica con interés legítimo. Un extranjero o una \
    sociedad quedan fuera de una lista y dentro de la otra, y el art. 161.1 b) define el amparo \
    por remisión al artículo más estrecho. Para el procedimiento preferente ante los Tribunales \
    ordinarios solo habla el art. 53.2."
  objecion := "El art. 53.2 fija un mínimo y el 162.1 b) lo amplía; nada en el 53.2 dice solo. \
    Vale como lógica, pero deja un mismo recurso con dos listas de titulares."
  citas := [
    (art 53 2, "Cualquier ciudadano podrá recabar la tutela de las libertades y derechos"),
    (art 162 1, "toda persona natural o jurídica que invoque un interés legítimo"),
    (art 161 1, "derechos y libertades referidos en el artículo 53, 2")]

/-- Art. 153 a) y c) frente al art. 161.2. -/
def controlAutonomicoDosForos : Hallazgo where
  nombre := "control-autonomico-dos-foros"
  clase := .contradiccion
  prueba := .lectura
  titulo := "Un reglamento autonómico tiene dos controladores: arts. 153 c) y 161.2"
  defecto := "El art. 153 reparte el control por órganos: al Tribunal Constitucional las normas \
    con fuerza de ley, a la jurisdicción contencioso-administrativa la administración y los \
    reglamentos. El art. 161.2 lleva al Tribunal Constitucional cualquier disposición o \
    resolución autonómica que impugne el Gobierno. El mismo acto cae bajo dos foros y la lista \
    del art. 153 no anuncia la excepción."
  objecion := "El art. 153 no es una lista cerrada y el art. 161.2 añade una vía. Es sostenible, \
    pero el art. 153 está redactado como distribución por órganos, sin un entre otros."
  citas := [
    (art 153, "el relativo a la constitucionalidad de sus disposiciones normativas con fuerza de ley"),
    (art 153, "Por la jurisdicción contencioso-administrativa, el de la administración autónoma"),
    (art 161 2, "las disposiciones y resoluciones adoptadas por los órganos de las Comunidades")]

/-- Art. 94.1 e) y art. 74.2 frente al art. 81.2. -/
def tratadoModificaLeyOrganica : Hallazgo where
  nombre := "tratado-modifica-ley-organica"
  clase := .contradiccion
  prueba := .lectura
  titulo := "Un tratado autorizado por mayoría simple puede modificar una ley orgánica"
  defecto := "El art. 94.1 e) somete a autorización los tratados que modifiquen o deroguen \
    alguna ley, sin excluir las orgánicas, y el art. 74.2 la da por mayoría de cada Cámara. El \
    art. 81.2 exige mayoría absoluta del Congreso para modificar o derogar una ley orgánica. \
    El mismo efecto se alcanza con dos mayorías distintas."
  objecion := "El tratado no modifica formalmente la ley orgánica, solo se aplica con \
    preferencia. Pero el art. 94.1 e) describe el efecto con las mismas palabras del art. 81.2: \
    modificación o derogación."
  citas := [
    (art 94 1, "Tratados o convenios que supongan modificación o derogación de alguna ley"),
    (art 74 2, "se adoptarán por mayoría de cada una de las Cámaras"),
    (art 81 2, "La aprobación, modificación o derogación de las leyes orgánicas exigirá mayoría absoluta")]

/-- Art. 19 y art. 55.1 frente al art. 139.2. -/
def circulacionSuspendibleYProtegida : Hallazgo where
  nombre := "circulacion-suspendible-y-protegida"
  clase := .contradiccion
  prueba := .lectura
  titulo := "La libre circulación se suspende por el art. 55.1 y el art. 139.2 no admite obstáculos"
  defecto := "El art. 55.1 permite suspender el art. 19 en los estados de excepción y de sitio. \
    El art. 139.2 prohíbe a toda autoridad obstaculizar la libertad de circulación en todo el \
    territorio y no figura en la lista del art. 55.1. Además los titulares difieren: los \
    españoles en el art. 19, las personas en el art. 139.2."
  objecion := "El art. 139.2 solo veda las barreras territoriales entre Comunidades, por su \
    lugar en el Título VIII. Es la lectura sistemática, pero el apartado dice ninguna autoridad \
    y todo el territorio español, sin ese límite."
  citas := [
    (art 19, "Los españoles tienen derecho a elegir libremente su residencia y a circular"),
    (art 55 1, "artículos 19, 20, apartados 1, a) y d), y 5"),
    (art 139 2, "Ninguna autoridad podrá adoptar medidas que directa o indirectamente obstaculicen"),
    (art 139 2, "la libertad de circulación y establecimiento de las personas")]

/-- Las contradicciones, de la más firme a la más discutible. -/
def contradicciones : List Hallazgo := [
  disolucionObligadaYProhibida,
  disolucionAgravadaAntesDelAno,
  organicaEnmendadaPorMayoriaSimple,
  amparoCiudadanoOPersona,
  controlAutonomicoDosForos,
  tratadoModificaLeyOrganica,
  circulacionSuspendibleYProtegida]

theorem contradicciones_citados : contradicciones.all (·.citado) = true := by decide +kernel

end CE78.Hallazgos
