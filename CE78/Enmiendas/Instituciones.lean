import CE78.Enmienda

/-!
# Enmiendas de prueba sobre las instituciones

Cada una cambia un dato de un Título. Sirven para comprobar que el
comprobador detecta las contradicciones con otros artículos.
-/

namespace CE78.Enmiendas

/-- Sube el máximo de Diputados a 500. Ninguna otra regla depende del máximo
de forma que se rompa. -/
def congreso500 : Enmienda where
  nombre := "congreso-500"
  descripcion := "Sube a 500 el máximo de Diputados del art. 68.1."
  alcance := .parcial [.art 68]
  aplica c := { c with camaras.maxDiputados := 500 }

/-- Reduce el Congreso a entre 40 y 60 Diputados sin tocar el art. 162: los
50 Diputados del recurso de inconstitucionalidad dejan de ser una minoría. -/
def congreso40 : Enmienda where
  nombre := "congreso-40"
  descripcion := "Reduce el Congreso a entre 40 y 60 Diputados (art. 68.1)."
  alcance := .parcial [.art 68]
  aplica c := { c with camaras.minDiputados := 40, camaras.maxDiputados := 60 }

/-- Un Senador por provincia en lugar de cuatro. -/
def senadoUnoPorProvincia : Enmienda where
  nombre := "senado-uno-por-provincia"
  descripcion := "Reduce de cuatro a uno los Senadores por provincia (art. 69.2)."
  alcance := .parcial [.art 69]
  aplica c := { c with camaras.senadoresPorProvincia := 1 }

/-- Suprime la preferencia del varón en la sucesión. Toca el Título II:
procedimiento agravado. -/
def sucesionSinPreferencia : Enmienda where
  nombre := "sucesion-sin-preferencia"
  descripcion := "Suprime la preferencia del varón sobre la mujer del art. 57.1."
  alcance := .parcial [.art 57]
  aplica c := { c with tituloII.sexoPreferido := none }

/-- Cambia la jefatura del Estado en el art. 1.3 sin tocar el Título II. -/
def republica : Enmienda where
  nombre := "republica"
  descripcion := "Cambia la Monarquía parlamentaria del art. 1.3 por una República parlamentaria."
  alcance := .parcial [.art 1]
  aplica c := { c with preliminar.formaPolitica.jefatura := .republica }

/-- Moción de censura sin candidato alternativo. -/
def censuraDestructiva : Enmienda where
  nombre := "censura-destructiva"
  descripcion := "Quita de la moción de censura la exigencia de candidato (art. 113.2)."
  alcance := .parcial [.art 113]
  aplica c := { c with tituloV.censuraExigeCandidato := false }

/-- Censura por tres quintos, más que la investidura. -/
def censuraTresQuintos : Enmienda where
  nombre := "censura-tres-quintos"
  descripcion := "Sube a tres quintos la mayoría de la moción de censura (art. 113.1)."
  alcance := .parcial [.art 113]
  aplica c := { c with tituloV.mayoriaCensura := .tresQuintos }

/-- Un Tribunal Constitucional de 13 miembros sin retocar las cuotas. -/
def tribunalTrece : Enmienda where
  nombre := "tribunal-13"
  descripcion := "Sube a 13 los miembros del Tribunal Constitucional (art. 159.1) sin tocar las cuotas."
  alcance := .parcial [.art 159]
  aplica c := { c with tituloIX.miembros := 13 }

/-- Un Tribunal Constitucional de 15 miembros con cuotas 5, 5, 3 y 2. -/
def tribunalQuince : Enmienda where
  nombre := "tribunal-15"
  descripcion := "Tribunal Constitucional de 15 miembros: 5 del Congreso, 5 del Senado, 3 del Gobierno y 2 del Consejo."
  alcance := .parcial [.art 159]
  aplica c := { c with
    tituloIX.miembros := 15, tituloIX.cuotaCongreso := 5, tituloIX.cuotaSenado := 5,
    tituloIX.cuotaGobierno := 3 }

/-- Permite suspender derechos en el estado de alarma. Toca el art. 55, que
está en el Capítulo quinto del Título I: procedimiento ordinario. -/
def alarmaSuspende : Enmienda where
  nombre := "alarma-suspende"
  descripcion := "Añade el estado de alarma a los que permiten suspender derechos (art. 55.1)."
  alcance := .parcial [.art 55]
  aplica c := { c with
    tituloI.estadosSuspension := .alarma :: c.tituloI.estadosSuspension }

/-- Ley orgánica por mayoría simple. -/
def organicaSimple : Enmienda where
  nombre := "organica-simple"
  descripcion := "Rebaja a mayoría simple la aprobación de las leyes orgánicas (art. 81.2)."
  alcance := .parcial [.art 81]
  aplica c := { c with leyes.mayoriaOrganica := .simple }

/-- Los estados del art. 116 pasan a regularse por ley ordinaria. -/
def estadosPorLeyOrdinaria : Enmienda where
  nombre := "estados-por-ley-ordinaria"
  descripcion := "Los estados de alarma, excepción y sitio se regulan por ley ordinaria (art. 116.1)."
  alcance := .parcial [.art 116]
  aplica c := { c with tituloV.normaEstados := .leyOrdinaria }

/-- Iniciativa popular de reforma constitucional. -/
def iniciativaPopularDeReforma : Enmienda where
  nombre := "iniciativa-popular-de-reforma"
  descripcion := "Extiende la remisión del art. 166 al art. 87.3: iniciativa popular de reforma."
  alcance := .parcial [.art 166]
  aplica c := { c with tituloX.iniciativaPopular := true }

end CE78.Enmiendas
