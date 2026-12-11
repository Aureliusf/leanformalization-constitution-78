import CE78.Comprobador
import CE78.Enmiendas.Reforma
import CE78.Enmiendas.Instituciones

/-!
# Registro de enmiendas

`todas` es la lista que conoce `ce78 comprobar`. Para añadir una enmienda:
definirla en un módulo de `CE78/Enmiendas/` y añadirla aquí.
-/

namespace CE78.Enmiendas

def todas : List Enmienda := [
  art14Protegido, dobleReforma, blindaje168, reforma167Absoluta,
  reforma167TresCuartos, revisionTotal, reformaEnAlarma,
  congreso500, congreso40, senadoUnoPorProvincia, sucesionSinPreferencia,
  republica, censuraDestructiva, censuraTresQuintos, tribunalTrece,
  tribunalQuince, alarmaSuspende, organicaSimple, estadosPorLeyOrdinaria,
  iniciativaPopularDeReforma]

/-! ## Resultados esperados

Pruebas de regresión del comprobador sobre las enmiendas de referencia. -/

private def rotos (e : Enmienda) : List String :=
  (comprobar vigente e).rotos.map (·.nombre)

/-- Proteger el art. 14 es una reforma ordinaria: el art. 168 no se protege a
sí mismo. -/
theorem art14Protegido_ordinario :
    (comprobar vigente art14Protegido).procedimiento = .ordinario := by decide

/-- Tras proteger el art. 14, reformarlo exige el procedimiento agravado. -/
theorem art14Protegido_efecto :
    (art14Protegido.aplica vigente).tituloX.procedimiento (.parcial [.art 14]) = .agravado := by
  decide

/-- La doble reforma: vaciar el art. 168.1 es ordinario y deja el Título
preliminar reformable por el art. 167. -/
theorem dobleReforma_abre_la_via :
    (comprobar vigente dobleReforma).procedimiento = .ordinario ∧
    (dobleReforma.aplica vigente).tituloX.procedimiento (.parcial [.art 1]) = .ordinario := by
  decide

/-- Tras el blindaje, la doble reforma ya no es ordinaria. -/
theorem blindaje168_cierra_la_via :
    (comprobar (blindaje168.aplica vigente) dobleReforma).procedimiento = .agravado := by
  decide

/-- Tocar la sucesión o la forma política exige el procedimiento agravado. -/
theorem corona_agravada :
    (comprobar vigente sucesionSinPreferencia).procedimiento = .agravado ∧
    (comprobar vigente republica).procedimiento = .agravado := by decide

#guard rotos art14Protegido == ["tituloX.art14_ordinario", "art14_amparo_sin_agravado"]
#guard rotos dobleReforma == ["tituloX.titulo_preliminar_agravado"]
#guard rotos revisionTotal == []
#guard rotos congreso500 == []
#guard rotos congreso40 == ["recurso_de_minoria"]
#guard rotos republica == ["monarquia_con_rey"]
#guard rotos sucesionSinPreferencia == []
#guard rotos tribunalTrece ==
  ["tituloIX.cuotas_tribunal_cuadran", "tituloIX.renovacion_por_partes_exactas",
   "sorteo_del_tribunal"]
#guard rotos tribunalQuince == ["sorteo_del_tribunal"]
#guard rotos senadoUnoPorProvincia == ["recurso_de_minoria"]
#guard rotos censuraDestructiva ==
  ["tituloV.censura_constructiva", "censura_equivale_a_investidura"]
#guard rotos estadosPorLeyOrdinaria ==
  ["tituloV.estados_por_ley_organica", "reserva_organica[Art. 116.1]"]
#guard rotos iniciativaPopularDeReforma ==
  ["tituloX.sin_iniciativa_popular_de_reforma", "iniciativa_de_reforma_remite_al_87"]
#guard (todas.map (·.nombre)).eraseDups.length == todas.length

end CE78.Enmiendas
