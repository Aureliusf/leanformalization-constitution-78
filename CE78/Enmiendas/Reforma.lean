import CE78.Enmienda

/-!
# Enmiendas de prueba sobre el Título X

Las tres enmiendas de referencia del comprobador: proteger el art. 14,
reformar el propio art. 168 y una revisión total.
-/

namespace CE78.Enmiendas

/-- Añade el art. 14 a las partes protegidas por el art. 168.1. Toca solo el
art. 168, que no se protege a sí mismo: procedimiento ordinario. Después de
ella, reformar el art. 14 deja de ser ordinario. -/
def art14Protegido : Enmienda where
  nombre := "art14-protegido"
  descripcion := "Añade el art. 14 a la lista de partes protegidas del art. 168.1."
  alcance := .parcial [.art 168]
  aplica c := { c with tituloX.protegidas := .articulo 14 :: c.tituloX.protegidas }

/-- Primera mitad de la "doble reforma": vacía la lista de partes protegidas
del art. 168.1 por el procedimiento ordinario, de modo que una segunda
reforma del Título preliminar ya no necesitaría el agravado. -/
def dobleReforma : Enmienda where
  nombre := "doble-reforma"
  descripcion := "Vacía la lista de partes protegidas del art. 168.1 (doble reforma)."
  alcance := .parcial [.art 168]
  aplica c := { c with tituloX.protegidas := [] }

/-- El art. 168 se protege a sí mismo y al art. 167: cierra la vía de la doble
reforma. -/
def blindaje168 : Enmienda where
  nombre := "blindaje-168"
  descripcion := "Añade el Título X a las partes protegidas del art. 168.1."
  alcance := .parcial [.art 168]
  aplica c := { c with tituloX.protegidas := .titulo 10 :: c.tituloX.protegidas }

/-- Rebaja a mayoría absoluta la aprobación del art. 167.1: el procedimiento
agravado sigue pidiendo más, pero la vía subsidiaria del 167.2 deja de tener
sentido para el Senado. -/
def reforma167Absoluta : Enmienda where
  nombre := "reforma-167-absoluta"
  descripcion := "Rebaja de tres quintos a mayoría absoluta la mayoría del art. 167.1."
  alcance := .parcial [.art 167]
  aplica c := { c with tituloX.mayoriaOrdinaria := .absoluta }

/-- Exige unanimidad reforzada imposible de comparar: sube la mayoría del
art. 167.1 a tres cuartos, por encima de los dos tercios del art. 168. -/
def reforma167TresCuartos : Enmienda where
  nombre := "reforma-167-tres-cuartos"
  descripcion := "Sube a tres cuartos la mayoría del art. 167.1, por encima de la del art. 168."
  alcance := .parcial [.art 167]
  aplica c := { c with tituloX.mayoriaOrdinaria := .fraccion 3 4 }

/-- Una revisión total que no cambia ninguna regla modelada: basta el alcance
para exigir el procedimiento agravado. -/
def revisionTotal : Enmienda where
  nombre := "revision-total"
  descripcion := "Revisión total de la Constitución."
  alcance := .total
  aplica := id

/-- Permite iniciar la reforma durante el estado de alarma. -/
def reformaEnAlarma : Enmienda where
  nombre := "reforma-en-alarma"
  descripcion := "Quita el estado de alarma de las situaciones vedadas por el art. 169."
  alcance := .parcial [.art 169]
  aplica c := { c with
    tituloX.vedadas := c.tituloX.vedadas.filter (· != .estado .alarma) }

end CE78.Enmiendas
