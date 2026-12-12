import CE78.Modelo

/-!
# Invariantes y campos observables

La suite mezcla propiedades del texto vigente con controles de coherencia que
deben poder fallar tras una enmienda. No todo invariante es válido para toda
constitución imaginable: precisamente el informe muestra cuándo se rompe.
-/

namespace CE78

/-- Una fracción de miembros es alcanzable si tiene denominador positivo y no
supera la totalidad. -/
def fraccionAlcanzable (f : Nat × Nat) : Bool := 0 < f.2 && f.1 ≤ f.2

/-- Registra una proyección con igualdad decidible para la detección de
contradicciones entre preceptos. -/
def campoDe {α : Type} [DecidableEq α] (nombre : String) (fuentes : List String)
    (obtener : Constitucion → α) : Campo where
  nombre := nombre
  fuentes := fuentes
  igual antes despues := obtener antes == obtener despues
  reflexiva _ := by simp

/-- Invariantes transversales del Título X (arts. 167-168). -/
def invariantesReforma : List Invariante := [
  ⟨"art14_ordinario", fun c =>
    Reforma.procedimiento c.reforma (.parcial [14]) == .ordinario⟩,
  ⟨"art1_agravado", fun c =>
    Reforma.procedimiento c.reforma (.parcial [1]) == .agravado⟩,
  ⟨"art168_ordinario", fun c =>
    Reforma.procedimiento c.reforma (.parcial [168]) == .ordinario⟩,
  ⟨"mayorias_reforma_alcanzables", fun c =>
    fraccionAlcanzable c.reforma.mayoriaComun &&
    fraccionAlcanzable c.reforma.mayoriaCongresoSinAcuerdo &&
    fraccionAlcanzable c.reforma.mayoriaAgravada⟩,
  ⟨"referendum_una_decima", fun c => c.reforma.solicitantesReferendum == (1, 10)⟩
]

/-- Controles de composición y mandatos en otros Títulos. -/
def invariantesInstitucionales : List Invariante := [
  ⟨"bandera_amarilla_doble", fun c => c.preliminar.bandera.map (·.anchura) == [1, 2, 1]⟩,
  ⟨"cgpj_coherente", fun c => c.judicatura.composicionCoherente⟩,
  ⟨"tc_doce_miembros", fun c => c.tribunalConstitucional.miembros == 12⟩,
  ⟨"tc_renovacion_tercios", fun c =>
    c.tribunalConstitucional.cuotas.length == 4 &&
    (c.tribunalConstitucional.cuotas.map (·.puestos)).sum == 12⟩,
  ⟨"tc_mandato_y_renovacion", fun c =>
    c.tribunalConstitucional.duracionMandato == 9 &&
    c.tribunalConstitucional.intervaloRenovacion == 3⟩,
  ⟨"autonomias_sin_deficit_estructural", fun c =>
    !c.economia.sujetosDeficitEstructural.contains .corporacionLocal⟩,
  ⟨"presupuesto_no_crea_tributos", fun c => !c.economia.presupuestoCreaTributos⟩,
  ⟨"dt8_fecha_limite", fun c => c.disposiciones.plazoMandatoConstituyente == ⟨1981, 6, 15⟩⟩,
  ⟨"cortes_coherentes", fun c => ReglasCortes.invariantes.all (fun i => i.2 c.cortes)⟩,
  ⟨"gobierno_coherente", fun c => c.gobierno.invariantesRotos.isEmpty⟩,
  ⟨"territorio_coherente", fun c => invariantesIncumplidos c.territorio |>.isEmpty⟩,
  ⟨"mayoria_edad_coherente", fun c => c.corona.edadMayoria == c.derechos.mayoriaEdad⟩,
  ⟨"derechos_81_55_coherentes", fun c => c.derechos.comprobaciones81y55.all (·.2)⟩,
  ⟨"amparo_coherente", fun c => (List.range' 14 16).all fun n =>
    c.tribunalConstitucional.articulosAmparo.contains n ==
      decide (c.derechos.tieneGarantia (.art n) .recursoAmparo)⟩
]

/-- Suite ejecutada antes y después de cada enmienda. -/
def invariantes : List Invariante := invariantesReforma ++ invariantesInstitucionales

/-- El texto vigente satisface toda la suite. -/
theorem invariantes_vigentes : invariantes.all (fun i => i.evaluar vigente) = true := by
  decide +kernel

/-- Campos del Título X. Mantenerlos separados evita atribuir a una enmienda
cambios en artículos distintos del que declara. -/
def camposReforma : List Campo := [
  campoDe "partes protegidas" ["a168"] (fun c => c.reforma.protegidos),
  campoDe "iniciativa de reforma" ["a166", "a87"]
    (fun c => c.reforma.iniciativaApartados87),
  campoDe "mayoría común" ["a167"] (fun c => c.reforma.mayoriaComun),
  campoDe "mayoría alternativa del Congreso" ["a167"]
    (fun c => c.reforma.mayoriaCongresoSinAcuerdo),
  campoDe "mayoría agravada" ["a168"] (fun c => c.reforma.mayoriaAgravada),
  campoDe "solicitantes de referéndum" ["a167"]
    (fun c => c.reforma.solicitantesReferendum),
  campoDe "plazo de solicitud de referéndum" ["a167"]
    (fun c => c.reforma.plazoSolicitudReferendumDias),
  campoDe "referéndum agravado" ["a168"]
    (fun c => c.reforma.referendumAgravadoObligatorio),
  campoDe "disolución inmediata agravada" ["a168"]
    (fun c => c.reforma.disolucionInmediataAgravada),
  campoDe "bloqueo por guerra" ["a169"] (fun c => c.reforma.bloqueadaPorGuerra),
  campoDe "bloqueo por estados excepcionales" ["a169"]
    (fun c => c.reforma.bloqueosPorEstado)
]

/-- Campos conectados con reglas de composición en otros Títulos. -/
def camposInstitucionales : List Campo := [
  campoDe "miembros del TC" ["a159"]
    (fun c => c.tribunalConstitucional.miembros),
  campoDe "cuotas de nombramiento del TC" ["a159"]
    (fun c => c.tribunalConstitucional.cuotas),
  campoDe "mandato de magistrados del TC" ["a159"]
    (fun c => c.tribunalConstitucional.duracionMandato),
  campoDe "renovación del TC" ["a159"]
    (fun c => (c.tribunalConstitucional.intervaloRenovacion,
      c.tribunalConstitucional.partesRenovacion)),
  campoDe "amparo del TC" ["a53", "a161"]
    (fun c => (c.tribunalConstitucional.articulosAmparo,
      c.tribunalConstitucional.amparoObjecionConciencia)),
  campoDe "mayoría de edad" ["a12"]
    (fun c => (c.corona.edadMayoria, c.derechos.mayoriaEdad)),
  campoDe "vocales del CGPJ" ["a122"] (fun c => c.judicatura.vocales),
  campoDe "cuotas del Congreso y Senado para el CGPJ" ["a122"]
    (fun c => (c.judicatura.vocalesDelCongreso, c.judicatura.vocalesDelSenado)),
  campoDe "capital del Estado" ["a5"] (fun c => c.preliminar.capital),
  campoDe "bandera de España" ["a4"] (fun c => c.preliminar.bandera),
  campoDe "límite del mandato constituyente" ["octava"]
    (fun c => c.disposiciones.plazoMandatoConstituyente),
  campoDe "presupuesto crea tributos" ["a134"]
    (fun c => c.economia.presupuestoCreaTributos),
  campoDe "límites del Congreso" ["a68"]
    (fun c => (c.cortes.diputadosMinimo, c.cortes.diputadosMaximo)),
  campoDe "Senadores por provincia" ["a69"] (fun c => c.cortes.senadoresPorProvincia),
  campoDe "circunscripciones insulares" ["a69"]
    (fun c => (c.cortes.islasMayores, c.cortes.islasMenores)),
  campoDe "Senadores por isla" ["a69"]
    (fun c => (c.cortes.senadoresIslaMayor, c.cortes.senadoresIslaMenor)),
  campoDe "Senadores de Ceuta y Melilla" ["a69"]
    (fun c => (c.cortes.senadoresCeuta, c.cortes.senadoresMelilla)),
  campoDe "designación autonómica de Senadores" ["a69"]
    (fun c => (c.cortes.senadoresDesignadosBase, c.cortes.senadoresDesignadosPorTramo,
      c.cortes.habitantesPorTramo)),
  campoDe "iniciativa popular" ["a87"]
    (fun c => c.cortes.firmasIniciativaPopular),
  campoDe "materias de ley orgánica" ["a81"] (fun c => c.cortes.materiasOrganicas),
  campoDe "desarrollo orgánico de derechos fundamentales" ["a53", "a81"]
    (fun c => c.derechos.desarrolloOrganico),
  campoDe "derechos suspendibles y excepciones" ["a55"]
    (fun c => (c.derechos.estadosSuspension, c.derechos.suspendiblesEstado,
      c.derechos.excepcionesSuspension)),
  campoDe "suspensión individual" ["a55"]
    (fun c => (c.derechos.suspendiblesIndividual, c.derechos.requisitosIndividual)),
  campoDe "plazos del Senado" ["a90"]
    (fun c => (c.cortes.plazoSenado, c.cortes.plazoSenadoUrgente)),
  campoDe "plazo de sanción" ["a91"] (fun c => c.cortes.plazoSancionDias),
  campoDe "decreto-ley" ["a86"]
    (fun c => (c.cortes.plazoConvalidacionDias, c.cortes.exclusionesDecretoLey)),
  campoDe "mayorías de investidura" ["a99"]
    (fun c => (c.gobierno.mayoriaInvestidura, c.gobierno.mayoriaInvestiduraSegunda,
      c.gobierno.horasSegundaVotacion, c.gobierno.plazoInvestidura)),
  campoDe "continuidad del Gobierno" ["a101"] (fun c => c.gobierno.continuaEnFunciones),
  campoDe "moción de censura" ["a113"]
    (fun c => (c.gobierno.mayoriaCensura, c.gobierno.firmantesCensura,
      c.gobierno.esperaCensura, c.gobierno.plazoAlternativas)),
  campoDe "distancia entre disoluciones" ["a115"]
    (fun c => c.gobierno.plazoEntreDisoluciones),
  campoDe "reglas de los estados excepcionales" ["a116"]
    (fun c => (c.gobierno.alarma, c.gobierno.excepcion, c.gobierno.sitio)),
  campoDe "excepciones de inelegibilidad" ["a70"]
    (fun c => c.cortes.excepcionesInelegibilidad),
  campoDe "precisión de la delegación y controles" ["a82"]
    (fun c => (c.cortes.basesDelimitanDelegacion, c.cortes.refundicionDeterminaAmbito,
      c.cortes.delegacionAdmiteControlesAdicionales,
      c.cortes.delegacionRespetaControlTribunales)),
  campoDe "oposición por delegación contraria" ["a84"]
    (fun c => (c.cortes.gobiernoSeOponeContrariasDelegacion,
      c.cortes.derogacionDelegacionPorProposicion)),
  campoDe "títulos de disposiciones legislativas" ["a85", "a86"]
    (fun c => (c.cortes.tituloLegislacionDelegada, c.cortes.tituloDecretoLey)),
  campoDe "reservas orgánicas y decreto-ley" ["a81", "a86"]
    (fun c => (c.cortes.decretoLeyExcluyeOrganicas, c.cortes.materiasOrganicas)),
  campoDe "prioridad de proyectos y proposiciones" ["a89"]
    (fun c => c.cortes.prioridadProyectosNoImpideProposiciones),
  campoDe "referéndum consultivo" ["a92"]
    (fun c => (c.cortes.referendumExigeEspecialTrascendencia,
      c.cortes.referendumDeTodosLosCiudadanos, c.cortes.referendumRegulaLeyOrganica)),
  campoDe "garantía de tratados de cesión" ["a93"]
    (fun c => c.cortes.garantesTratadosCesion),
  campoDe "legitimación para requerir al TC por tratados" ["a95"]
    (fun c => c.cortes.legitimadosRequerimientoTratado),
  campoDe "integración y alteración de tratados" ["a96"]
    (fun c => (c.cortes.tratadosPublicadosIntegranOrdenamiento,
      c.cortes.viasAlteracionTratado))
]

/-- Campos del art. 1 que determinan Estado, soberanía y forma política. -/
def campoFormaPolitica : Campo :=
  campoDe "Estado, soberanía y forma política" ["a1"]
    (fun c => (c.preliminar.rasgosEstado, c.preliminar.valoresSuperiores,
      c.preliminar.soberano, c.preliminar.formaPolitica))

/-- Campos protegidos del Título preliminar distintos de la bandera y capital
ya registrados. -/
def camposPreliminar : List Campo := [
  campoFormaPolitica,
  campoDe "unidad y autonomía" ["a2"]
    (fun c => (c.preliminar.unidadIndisoluble, c.preliminar.autonomiaGarantizada,
      c.preliminar.solidaridadGarantizada)),
  campoDe "lenguas oficiales" ["a3"]
    (fun c => (c.preliminar.lenguaDelEstado, c.preliminar.deberConocerLenguaDelEstado,
      c.preliminar.derechoUsarLenguaDelEstado, c.preliminar.cooficialidadSegunEstatutos,
      c.preliminar.protegeModalidadesLinguisticas)),
  campoDe "banderas autonómicas" ["a4"]
    (fun c => (c.preliminar.estatutosPuedenReconocerBanderas,
      c.preliminar.banderaEspanaJuntoAPropias)),
  campoDe "partidos políticos" ["a6"] (fun c => c.preliminar.partidos),
  campoDe "sindicatos y asociaciones empresariales" ["a7"]
    (fun c => c.preliminar.sindicatosYEmpresariales),
  campoDe "Fuerzas Armadas" ["a8"]
    (fun c => (c.preliminar.ejercitos, c.preliminar.misionesMilitares,
      c.preliminar.leyOrganizacionMilitar)),
  campoDe "principios constitucionales" ["a9"]
    (fun c => (c.preliminar.sujetosALaConstitucion, c.preliminar.mandatoIgualdadEfectiva,
      c.preliminar.principios))
]

/-- Campos materiales de un artículo protegido de la Sección 1.ª, en vez de
limitar el alcance de la enmienda a la etiqueta declarada. -/
def camposDerechoProtegido (n : Nat) : List Campo := [
  campoDe s!"catálogo del art. {n}" ["a" ++ toString n]
    (fun c => c.derechos.derechos.filter (·.ref.articulo == n)),
  campoDe s!"garantías del art. {n}" ["a" ++ toString n]
    (fun c => c.derechos.garantiasDe (.art n)),
  campoDe s!"desarrollo legal del art. {n}" ["a" ++ toString n]
    (fun c => c.derechos.leyDesarrollo (.art n))
]

/-- Todos los artículos 15-29 protegidos literalmente por el art. 168. -/
def camposDerechosProtegidos : List Campo :=
  (enumerarArticulos 15 15).flatMap camposDerechoProtegido

/-- Campos de la Corona, también protegidos por el art. 168. -/
def camposCorona : List Campo := [
  campoDe "jefatura e inviolabilidad del Rey" ["a56"]
    (fun c => (c.corona.reyEsJefeDelEstado, c.corona.tituloRey, c.corona.reyInviolable,
      c.corona.reySujetoAResponsabilidad)),
  campoDe "sucesión a la Corona" ["a57"]
    (fun c => (c.corona.causante, c.corona.preferencia, c.corona.tituloHeredero,
      c.corona.exclusionExigeAmbasProhibiciones,
      c.corona.exclusionAlcanzaDescendientes, c.corona.leyDudasSucesorias)),
  campoDe "consorte" ["a58"] (fun c => c.corona.consorteAsumeFunciones),
  campoDe "regencia" ["a59"]
    (fun c => (c.corona.regenciaExigeEspanol, c.corona.tamanosRegenciaCortes,
      c.corona.regenciaEnNombreDelRey)),
  campoDe "tutela" ["a60"]
    (fun c => (c.corona.tutorExigeEspanolDeNacimiento,
      c.corona.parentescosQueAcumulanRegenciaYTutela,
      c.corona.tutelaIncompatibleConCargoPolitico)),
  campoDe "juramentos" ["a61"] (fun c => (c.corona.juramentoRey, c.corona.juramentoAnadido)),
  campoDe "funciones del Rey" ["a62", "a63"]
    (fun c => (c.corona.funciones, c.corona.funcionesConAutorizacionDeCortes,
      c.corona.indultosGeneralesPermitidos)),
  campoDe "refrendo" ["a64"]
    (fun c => (c.corona.refrendoGeneral, c.corona.actosDelPresidenteDelCongreso,
      c.corona.actosSinRefrendo)),
  campoDe "Casa del Rey" ["a65"] (fun c => c.corona.distribucionLibreDelPresupuestoCasa)
]

/-- Registro usado por el ejecutable. -/
def campos : List Campo :=
  camposReforma ++ camposInstitucionales ++ camposPreliminar ++
    camposDerechosProtegidos ++ camposCorona

end CE78
