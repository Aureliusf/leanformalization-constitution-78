import CE78.Constitucion

/-!
# Invariantes entre Títulos

Propiedades que comparan reglas de Títulos distintos: una fracción de un
Título ha de ser alcanzable con el tamaño de Cámara que fija otro, una
remisión ha de apuntar a lo que el otro Título dice, dos listas han de
coincidir. Son las que detectan que una enmienda a un artículo contradice a
otro.
-/

namespace CE78

/-- Provincias sin circunscripciones insulares. El texto no da el número de
provincias: es un dato del mapa provincial, anterior a la Constitución (art.
141.1).

INTERPRETACIÓN: se toman las 50 provincias existentes menos las tres
insulares (Baleares, Las Palmas y Santa Cruz de Tenerife), cuyas islas son
las del art. 69.3. Se rechaza dejar el número libre, porque sin él no puede
calcularse el tamaño del Senado. -/
def provinciasNoInsulares : Nat := 47

/-- Art. 69.2 a 69.4: Senadores elegidos. Es una cota inferior del tamaño del
Senado: los designados del art. 69.5 dependen de la población. -/
def Constitucion.senadoresElectos (c : Constitucion) : Nat :=
  c.camaras.senadoresElectos provinciasNoInsulares

/-- Mayorías que el texto pide al Congreso, con el apartado que las fija. -/
def Constitucion.mayoriasCongreso (c : Constitucion) : List (Ref × Mayoria) := [
  (art 72 1, c.camaras.mayoriaReglamento),
  (art 74 2, c.camaras.mayoriaCongresoFinal74),
  (art 81 2, c.leyes.mayoriaOrganica),
  (art 90 2, c.leyes.mayoriaLevantamiento),
  (art 99 3, c.tituloIV.mayoriaPrimera),
  (art 102 2, c.tituloIV.mayoriaAcusacion),
  (art 113 1, c.tituloV.mayoriaCensura),
  (art 116 4, c.tituloV.sitio.mayoria),
  (art 122 3, c.tituloVI.mayoriaVocales),
  (art 135 4, c.tituloVII.mayoriaExcepcion),
  (art 150 3, c.competencias.mayoriaArmonizacion),
  (art 159 1, c.tituloIX.mayoriaPropuesta),
  (art 167 1, c.tituloX.mayoriaOrdinaria),
  (art 167 2, c.tituloX.mayoriaCongresoSubsidiaria),
  (art 168 1, c.tituloX.mayoriaPrincipio),
  (art 168 2, c.tituloX.mayoriaTextoAgravado)]

/-- Mayorías que el texto pide al Senado. -/
def Constitucion.mayoriasSenado (c : Constitucion) : List (Ref × Mayoria) := [
  (art 72 1, c.camaras.mayoriaReglamento),
  (art 90 2, c.leyes.mayoriaVeto),
  (art 122 3, c.tituloVI.mayoriaVocales),
  (art 150 3, c.competencias.mayoriaArmonizacion),
  (art 155 1, c.competencias.mayoria155),
  (art 159 1, c.tituloIX.mayoriaPropuesta),
  (art 167 1, c.tituloX.mayoriaOrdinaria),
  (art 167 2, c.tituloX.mayoriaSenadoSubsidiaria),
  (art 168 1, c.tituloX.mayoriaPrincipio),
  (art 168 2, c.tituloX.mayoriaTextoAgravado)]

/-- Reservas de ley orgánica repartidas por los Títulos, con su apartado. -/
def Constitucion.reservasOrganicas (c : Constitucion) : List (Ref × Norma) := [
  (art 8 2, c.preliminar.normaOrganizacionMilitar),
  (art 55 2, c.tituloI.normaIndividual),
  (art 57 5, c.tituloII.normaSucesion),
  (art 87 3, c.leyes.normaIniciativaPopular),
  (art 92 3, c.leyes.normaReferendum),
  (art 93, c.tratados.normaCesion),
  (art 116 1, c.tituloV.normaEstados),
  (art 141 1, c.organizacion.normaLimites),
  (art 144, c.organizacion.norma144),
  (art 147 3, c.organizacion.normaReforma),
  (art 150 2, c.competencias.normaTransferencia),
  (art 157 3, c.competencias.normaFinanciacion),
  (transitoria 5, c.disposiciones.normaAutorizacionCiudades)]

private def esParteTituloI : Parte → Bool
  | .titulo t | .capitulo t _ | .seccion t _ _ => t == 1
  | .articulo n => 10 ≤ n && n ≤ 55

/-- Los invariantes que cruzan Títulos. -/
def invariantesCruzados : List (Invariante Constitucion) := [
  { nombre := "mayorias_congreso_alcanzables"
    descripcion := "Toda mayoría pedida al Congreso es alcanzable con el mínimo y el máximo de Diputados."
    articulos := [art 68 1, art 81 2, art 99 3, art 113 1, art 167 1, art 168 1]
    vale := fun c => c.camaras.minDiputados > 0 &&
      c.mayoriasCongreso.all fun (_, m) =>
        m.alcanzable c.camaras.minDiputados && m.alcanzable c.camaras.maxDiputados },
  { nombre := "mayorias_senado_alcanzables"
    descripcion := "Toda mayoría pedida al Senado es alcanzable con los Senadores elegidos."
    articulos := [art 69 2, art 69 3, art 69 4, art 90 2, art 155 1, art 167 1, art 168 1]
    vale := fun c => c.senadoresElectos > 0 &&
      c.mayoriasSenado.all fun (_, m) => m.alcanzable c.senadoresElectos },
  { nombre := "censura_firmas_alcanzables"
    descripcion := "La fracción de firmantes de la moción de censura cabe en el Congreso y es menor que la mayoría que la aprueba."
    articulos := [art 113 2, art 113 1, art 68 1]
    vale := fun c => [c.camaras.minDiputados, c.camaras.maxDiputados].all fun n =>
      1 ≤ c.tituloV.firmasMinimas n && c.tituloV.firmasMinimas n ≤ n &&
      c.tituloV.firmasMinimas n ≤ c.tituloV.mayoriaCensura.minimo n },
  { nombre := "censura_equivale_a_investidura"
    descripcion := "La censura inviste a su candidato con la misma mayoría que la primera votación de investidura."
    articulos := [art 113 1, art 114 2, art 99 3]
    vale := fun c => c.tituloV.mayoriaCensura == c.tituloIV.mayoriaPrimera &&
      c.tituloV.censuraExigeCandidato && c.tituloV.censuraInvisteCandidato },
  { nombre := "confianza_como_segunda_investidura"
    descripcion := "La cuestión de confianza pide la misma mayoría que la segunda votación de investidura."
    articulos := [art 112, art 99 3]
    vale := fun c => c.tituloV.mayoriaConfianza == c.tituloIV.mayoriaSegunda },
  { nombre := "control_ante_el_congreso"
    descripcion := "Investidura, confianza, censura y responsabilidad política residen en la misma Cámara."
    articulos := [art 99 2, art 108, art 112, art 113 1]
    vale := fun c => c.tituloIV.camaraInvestidura == c.tituloV.responsableAnte &&
      c.tituloV.confianzaAnte == c.tituloV.responsableAnte &&
      c.tituloV.censuraAnte == c.tituloV.responsableAnte },
  { nombre := "nombramiento_presidente_coherente"
    descripcion := "Quien nombra al Presidente del Gobierno es el Jefe del Estado en los arts. 62, 99 y 114."
    articulos := [art 56 1, art 62, art 99 3, art 114 2]
    vale := fun c => c.tituloIV.nombraPresidente == c.tituloII.jefeDelEstado &&
      c.tituloV.nombraPresidente == c.tituloII.jefeDelEstado &&
      c.tituloIV.proponeCandidato == c.tituloII.jefeDelEstado },
  { nombre := "monarquia_con_rey"
    descripcion := "La forma política es monárquica si y solo si el Jefe del Estado es el Rey."
    articulos := [art 1 3, art 56 1]
    vale := fun c => (c.preliminar.formaPolitica.jefatura == .monarquia) ==
      (c.tituloII.jefeDelEstado == .rey) },
  { nombre := "regimen_parlamentario"
    descripcion := "El régimen parlamentario del art. 1.3 va con un Gobierno que responde ante el Congreso."
    articulos := [art 1 3, art 108, art 113 1]
    vale := fun c => (c.preliminar.formaPolitica.regimen == .parlamentario) ==
      (c.tituloV.responsableAnte == .congreso) },
  { nombre := "disolucion_995_exenta_del_limite_anual"
    descripcion := "La disolución automática del art. 99.5 no queda sujeta al año del art. 115.3."
    articulos := [art 99 5, art 115 3]
    vale := fun c => c.tituloV.salvedad995Nueva && c.tituloIV.disolucion.convocaElecciones },
  { nombre := "estados_116_coherentes"
    descripcion := "Los estados que vedan la disolución vedan también la reforma; solo excepción y sitio suspenden derechos; la jurisdicción militar solo se extiende en el de sitio."
    articulos := [art 116 5, art 169, art 55 1, art 117 5]
    vale := fun c =>
      c.tituloV.vedaDisolucionEnEstados.all (fun e => c.tituloX.vedadas.contains (.estado e)) &&
      c.tituloI.estadosSuspension.all (fun e => c.tituloV.vedaDisolucionEnEstados.contains e) &&
      !c.tituloI.estadosSuspension.contains .alarma &&
      c.tituloVI.militarEnEstados.all (· == .sitio) },
  { nombre := "diputacion_permanente"
    descripcion := "La Diputación Permanente asume las competencias del Congreso disuelto y cabe en el Congreso mínimo."
    articulos := [art 78 1, art 116 5, art 68 1]
    vale := fun c => c.tituloV.asumeCompetenciasCongreso == .diputacionPermanente &&
      c.camaras.minDiputacionPermanente ≤ c.camaras.minDiputados },
  { nombre := "recurso_de_minoria"
    descripcion := "Los Diputados y Senadores que pueden recurrir ante el Tribunal Constitucional son una minoría alcanzable de su Cámara."
    articulos := [art 162 1, art 68 1, art 69 2]
    vale := fun c => 1 ≤ c.tituloIX.diputadosRecurso &&
      2 * c.tituloIX.diputadosRecurso < c.camaras.minDiputados &&
      1 ≤ c.tituloIX.senadoresRecurso &&
      2 * c.tituloIX.senadoresRecurso < c.senadoresElectos },
  { nombre := "defensor_legitimado"
    descripcion := "El Defensor del Pueblo del art. 54 está legitimado para la inconstitucionalidad y el amparo."
    articulos := [art 54, art 162 1]
    vale := fun c => c.tituloIX.organosInconstitucionalidad.contains .defensorDelPueblo &&
      c.tituloIX.organosAmparo.contains .defensorDelPueblo },
  { nombre := "amparo_remisiones"
    descripcion := "Las remisiones entre el art. 53 y el art. 161 se corresponden y el amparo es del Tribunal Constitucional."
    articulos := [art 53 1, art 53 2, art 161 1]
    vale := fun c => c.tituloIX.remisionAmparo == art 53 2 &&
      c.tituloI.remisionTutela == art 161 1 &&
      c.tituloI.organoAmparo == .tribunalConstitucional },
  { nombre := "reforma_agravada_tiene_tutela"
    descripcion := "Toda parte del Título I protegida por el art. 168 goza de la tutela reforzada del art. 53.2."
    articulos := [art 168 1, art 53 2]
    vale := fun c => (c.tituloX.protegidas.filter esParteTituloI).all fun p =>
      c.tituloI.tutelaReforzada.any (TituloI.dentroDe p ·) },
  { nombre := "art14_amparo_sin_agravado"
    descripcion := "El art. 14 tiene amparo y, sin embargo, su reforma no es agravada."
    articulos := [art 14, art 53 2, art 168 1]
    vale := fun c => (c.tituloI.garantia (art 14)).amparo &&
      c.tituloX.procedimiento (.parcial [.art 14]) == .ordinario },
  { nombre := "decreto_ley_no_alcanza_derechos"
    descripcion := "Todo lo que el art. 53.1 declara vinculante queda vedado al decreto-ley."
    articulos := [art 86 1, art 53 1]
    vale := fun c => c.tituloI.vinculantes.all fun p =>
      c.leyes.partesVedadasDecretoLey.any (TituloI.dentroDe p ·) },
  { nombre := "reservas_de_ley_organica"
    descripcion := "Las reservas de ley orgánica de los demás Títulos lo siguen siendo y la ley orgánica exige al menos mayoría absoluta."
    articulos := [art 81 1, art 81 2, art 8 2, art 55 2, art 57 5, art 93, art 116 1, art 147 3]
    vale := fun c => c.reservasOrganicas.all (·.2 == .leyOrganica) &&
      c.leyes.mayoriaOrganica.exigeAlMenos .absoluta },
  { nombre := "iniciativa_de_reforma_remite_al_87"
    descripcion := "Quien tiene la iniciativa legislativa del art. 87.1 tiene la de reforma; la popular no."
    articulos := [art 166, art 87 1, art 87 3]
    vale := fun c => c.leyes.iniciativa.all (c.tituloX.iniciativa.contains ·) &&
      !c.tituloX.iniciativaPopular },
  { nombre := "tres_quintos_de_los_organos"
    descripcion := "Las Cámaras proponen vocales del Consejo y Magistrados del Tribunal Constitucional por la misma mayoría."
    articulos := [art 122 3, art 159 1]
    vale := fun c => c.tituloVI.mayoriaVocales == c.tituloIX.mayoriaPropuesta },
  { nombre := "sorteo_del_tribunal"
    descripcion := "Los grupos del sorteo de la D.T. 9.ª son tantos como partes de renovación del art. 159.3, del mismo tamaño y con el mismo período."
    articulos := [transitoria 9, art 159 1, art 159 3]
    vale := fun c =>
      let grupos := c.disposiciones.gruposSorteo
        [(.congreso, c.tituloIX.cuotaCongreso), (.senado, c.tituloIX.cuotaSenado),
         (.gobierno, c.tituloIX.cuotaGobierno),
         (.consejoGeneralPoderJudicial, c.tituloIX.cuotaConsejo)]
      grupos.length == c.tituloIX.partesRenovacion &&
      grupos.all (·.miembros == c.disposiciones.tamanoGrupoSorteo) &&
      c.disposiciones.tamanoGrupoSorteo * c.tituloIX.partesRenovacion == c.tituloIX.miembros &&
      c.disposiciones.plazoPrimerSorteo == c.tituloIX.periodoRenovacion },
  { nombre := "via_151_mas_exigente"
    descripcion := "La iniciativa del art. 151.1 pide a los municipios al menos lo que la del art. 143.2."
    articulos := [art 151 1, art 143 2]
    vale := fun c =>
      (Mayoria.fraccion c.competencias.fraccionMunicipios151.1
        c.competencias.fraccionMunicipios151.2).exigeAlMenos c.organizacion.mayoriaMunicipios },
  { nombre := "plazo_comision_estatuto"
    descripcion := "La D.T. 6.ª cuenta el mismo plazo que el art. 151.2 da a la Comisión Constitucional."
    articulos := [transitoria 6, art 151 2]
    vale := fun c => c.disposiciones.plazoComision == c.competencias.plazoComision151 },
  { nombre := "presupuestos_de_las_cortes"
    descripcion := "Las Cortes aprueban los Presupuestos que elabora el Gobierno."
    articulos := [art 66 2, art 134 1]
    vale := fun c => c.camaras.funcionesCortes.contains .aprobarPresupuestos &&
      c.tituloVII.apruebaPresupuestos == .cortesGenerales &&
      c.tituloVII.elaboraPresupuestos == .gobierno },
  { nombre := "referendum_de_reforma_solicitable"
    descripcion := "La fracción que pide el referéndum del art. 167.3 cabe en ambas Cámaras y no llega a la mayoría que aprueba la reforma."
    articulos := [art 167 3, art 167 1, art 68 1]
    vale := fun c => [c.camaras.minDiputados, c.camaras.maxDiputados, c.senadoresElectos].all
      fun n => c.tituloX.bastanParaReferendum n n &&
        !c.tituloX.bastanParaReferendum 0 n &&
        c.tituloX.bastanParaReferendum (c.tituloX.mayoriaOrdinaria.minimo n) n }
]

/-- El texto vigente cumple los invariantes entre Títulos. -/
theorem invariantesCruzados_vigente :
    invariantesCruzados.all (·.vale vigente) = true := by decide

/-- Todos los invariantes del proyecto: los de cada Título y los cruzados. -/
def invariantes : List (Invariante Constitucion) :=
  invariantesDeTitulos ++ invariantesCruzados

/-- El texto vigente cumple todos los invariantes. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by
  simp only [invariantes, List.all_append, invariantesDeTitulos_vigente,
    invariantesCruzados_vigente, Bool.and_self]

end CE78
