import CE78.Constitucion
import CE78.Texto

/-!
# Preámbulo

Las fórmulas de promulgación y la proclamación de valores y fines no
establecen por sí mismas reglas jurídicas que compruebe el modelo.
-/

namespace CE78.Reglas.Preambulo

open CE78 CE78.Texto

/-- Preámbulo, párrafos 1 a 12. Motivo de la clasificación de cada apartado. -/
def cubiertos : List (Nat × Estado) :=
  [ Preambulo.apreambulo_1.declarativo "saludo del Rey en la fórmula de promulgación"
  , Preambulo.apreambulo_2.declarativo "anuncio de la aprobación y ratificación ya realizadas"
  , Preambulo.apreambulo_3.declarativo "encabezamiento del preámbulo"
  , Preambulo.apreambulo_4.declarativo "proclamación de los valores de justicia, libertad y seguridad"
  , Preambulo.apreambulo_5.declarativo "aspiración a una convivencia democrática en un orden justo"
  , Preambulo.apreambulo_6.declarativo "propósito de consolidar el Estado de Derecho"
  , Preambulo.apreambulo_7.declarativo "fin de protección de derechos, culturas, lenguas e instituciones"
  , Preambulo.apreambulo_8.declarativo "objetivo de progreso cultural y económico"
  , Preambulo.apreambulo_9.declarativo "aspiración a una sociedad democrática avanzada"
  , Preambulo.apreambulo_10.declarativo "propósito de paz y cooperación entre los pueblos"
  , Preambulo.apreambulo_11.declarativo "constancia de la aprobación por las Cortes y ratificación popular"
  , Preambulo.apreambulo_12.declarativo "título del texto constitucional" ]

end CE78.Reglas.Preambulo
