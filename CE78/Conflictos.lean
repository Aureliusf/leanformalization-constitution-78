import CE78.Modelo

/-!
# Tensiones literales dentro del texto

Este módulo no corrige conflictos escogiendo una jerarquía. Registra los
extremos para que queden como teoremas revisables y no desaparezcan detrás de
un procedimiento ejecutable que dé prioridad a una regla sin justificación.
-/

namespace CE78

/-- Un estado de excepción posterior al inicio y anterior a la disolución del
art. 168 produce una exigencia y una prohibición simultáneas.

INTERPRETACIÓN: el art. 169 impide iniciar la reforma durante guerra o estados
del art. 116, pero no dice que suspenda una reforma ya iniciada. Por eso este
conflicto se plantea solo si el estado comienza después del inicio.

INTERPRETACIÓN: el art. 168.1 manda disolver inmediatamente las Cortes y el
art. 116.5 veda disolver el Congreso mientras dure el estado. Se rechaza
introducir en cualquiera de los dos una excepción tácita para resolverlo. -/
def conflictoReformaEstado (c : Constitucion) (a : Reforma.Alcance)
    (estadoSobreviniente : Bool) (estados : List EstadoExcepcional) : Bool :=
  estadoSobreviniente && Reforma.exigeDisolucionInmediata c.reforma a &&
    c.gobierno.disolucionCongresoVetadaEnEstado && !estados.isEmpty

/-- Condiciones abstractas del conflicto: reforma agravada que exige disolver,
veto del art. 116.5 y algún estado activo. -/
theorem conflictoReformaEstado_descripcion (c : Constitucion) (a : Reforma.Alcance)
    (estadoSobreviniente : Bool) (estados : List EstadoExcepcional) :
    conflictoReformaEstado c a estadoSobreviniente estados = true →
      estadoSobreviniente = true ∧ Reforma.exigeDisolucionInmediata c.reforma a = true ∧
      c.gobierno.disolucionCongresoVetadaEnEstado = true ∧ estados ≠ [] := by
  simp_all [conflictoReformaEstado]

/-- Instancia literal: una reforma del art. 1 que ya está en la fase del art.
168.1 y un estado de excepción sobreviniente. Las dos reglas vigentes entran
en tensión; el resultado certifica el conflicto, no su solución jurídica. -/
theorem tension_art168_1_art116_5 :
    conflictoReformaEstado vigente (.parcial [1]) true [.excepcion] = true := by
  decide +kernel

/-- El art. 167 no disuelve, así que el mismo estado no produce esta tensión
para una reforma ordinaria del art. 14. -/
example : conflictoReformaEstado vigente (.parcial [14]) true [.excepcion] = false := by
  decide +kernel

/-- Si el estado ya existía al iniciar, el art. 169 impide esa secuencia y no
la presentamos como tensión posterior. -/
example : conflictoReformaEstado vigente (.parcial [1]) false [.excepcion] = false := by
  decide +kernel

end CE78
