/-!
# Economía, Hacienda, organización territorial y disposiciones de cierre

Los hechos jurídicos externos (por ejemplo, si una ley tributaria sustantiva
habilita una modificación) son entradas. El modelo no incorpora legislación
de desarrollo, datos presupuestarios ni los Estatutos de una Comunidad concreta.
-/

namespace CE78.Territorio

/-- Art. 135.4, 150.3, 151.1-2 y 155.1. La base es la indicada por cada
precepto (miembros, censo o votos válidos). -/
structure Recuento where
  base : Nat
  favor : Nat
  deriving Repr

/-- Art. 135.4. Un resultado imposible no acredita una mayoría. -/
def mayoria (v : Recuento) : Bool :=
  v.favor ≤ v.base && 2 * v.favor > v.base

/-- Art. 128.2 y 131.1-2. Medidas del sector público. -/
inductive Medida where
  | iniciativaPublica
  | reserva (esencial : Bool)
  | intervencion (exigidaPorInteresGeneral : Bool)
  | planificacion (proyectoGobierno previsionesAutonomicas colaboracionSocial consejoPorLey : Bool)

/-- Art. 129.1, 132.1-3, 133.3-4, 135.2, 135.5, 136.4, 140, 141.1,
144, 147.3, 150.1-2 y 157.3. Instrumento normativo. -/
inductive Norma where
  | sinLey | ley | organica
  deriving DecidableEq, BEq, Repr

/-- Art. 132.2. Bienes de dominio público estatal por mandato constitucional. -/
inductive Bien where
  | zonaMaritimoTerrestre | playa | marTerritorial | recursosZonaEconomica
  | recursosPlataformaContinental | otro
  deriving DecidableEq, BEq

/-- Art. 133.1-2 y 135.2-3. Niveles de Hacienda. -/
inductive Hacienda where
  | estado | comunidad | local
  deriving DecidableEq, BEq

/-- Art. 134.1-2. Atribuciones y contenido del presupuesto. -/
structure Presupuesto where
  elaboraGobierno : Bool
  examinanEnmiendanApruebanCortes : Bool
  anual : Bool
  todosLosGastos : Bool
  todosLosIngresos : Bool
  importeBeneficiosFiscales : Bool

/-- Art. 134.5-7. Iniciativas con incidencia presupuestaria. -/
inductive Iniciativa where
  | proyectoGobierno (presupuestosAprobados : Bool)
  | proposicionOEnmienda (conformidadGobierno : Bool)
  | creacionTributoEnPresupuestos
  | modificacionTributoEnPresupuestos (habilitacionSustantiva : Bool)

/-- Art. 135.4. Causas de superación excepcional de los límites. -/
inductive Causa where
  | catastrofeNatural | recesion
  | emergenciaExtraordinaria (fueraDeControl perjuicioConsiderable : Bool)
  | otra

/-- Art. 135.2-4. Déficit estructural y deuda agregada en una misma escala
relativa al PIB correspondiente. El límite europeo de déficit es opcional.

INTERPRETACIÓN: se reciben magnitudes exactas en una unidad común elegida por
el llamante. No se fija un porcentaje europeo en la Constitución. -/
structure Cuentas where
  hacienda : Hacienda
  equilibrioLocal : Bool
  deficit : Nat
  maximoOrganico : Nat
  margenUE : Option Nat
  deudaConjunta : Nat
  referenciaTFUE : Nat

/-- Art. 135.5.a-c. Materias mínimas del desarrollo orgánico. -/
inductive ContenidoFiscal where
  | principios | participacionOrganos | repartoLimites | excepciones | formaYPlazoCorreccion
  | calculoDeficit | responsabilidad
  deriving BEq

/-- Art. 136.1-3. Fiscalización, informe y estatuto de los miembros. -/
structure Fiscalizacion where
  supremoFiscalizadorPublico : Bool
  dependenciaCortes : Bool
  examinaCuentaPorDelegacion : Bool
  rendicionYCensura : Bool
  informeAnualCortes : Bool
  apreciaInfraccionesOResponsabilidades : Bool
  lasComunica : Bool
  independenciaInamovilidadEIncompatibilidadesJudiciales : Bool

/-- Arts. 128.2-136.4. Reglas económicas y presupuestarias. -/
structure Economia where
  /-- Art. 128.2 y 131.1-2.

  INTERPRETACIÓN: el monopolio es un supuesto destacado de reserva,
  no una condición adicional de esencialidad. -/
  medida : Norma → Medida → Bool := fun n m => match m with
    | .iniciativaPublica => true
    | .reserva esencial => n != .sinLey && esencial
    | .intervencion interes => n != .sinLey && interes
    | .planificacion gobierno autonomias organizaciones consejo =>
      n != .sinLey && gobierno && autonomias && organizaciones && consejo
  /-- Art. 129.1. Participación en la Seguridad Social y organismos que
  afecten directamente a la calidad de vida o al bienestar general. -/
  participacionPorLey : Bool → Bool → Bool := fun seguridadSocial afectaDirectamente =>
    seguridadSocial || afectaDirectamente
  /-- Art. 132.1. Régimen y desafectación de bienes demaniales y comunales. -/
  regimenBienes : Norma → Bool → Bool → Bool → Bool → Bool :=
    fun norma inalienables imprescriptibles inembargables desafectacion =>
      norma != .sinLey && inalienables && imprescriptibles && inembargables && desafectacion
  /-- Art. 132.2. -/
  dominioEstatal : Bien → Bool → Bool := fun bien porLey => bien != .otro || porLey
  /-- Art. 132.3. Administración, defensa y conservación de ambos patrimonios. -/
  patrimonios : Norma → Bool := fun n => n != .sinLey
  /-- Art. 133.1-2. La segunda vía es la potestad de las Comunidades y
  Corporaciones locales conforme a la Constitución y las leyes. -/
  tributo : Hacienda → Bool → Bool → Bool := fun hacienda originaria porLey =>
    porLey && (originaria == (hacienda == .estado))
  /-- Art. 133.3. -/
  beneficioFiscal : Bool → Norma → Bool := fun tributoEstatal n => !tributoEstatal || n != .sinLey
  /-- Art. 133.4. Gasto u obligación financiera de la Administración. -/
  gasto : Bool → Bool := fun conformeALeyes => conformeALeyes
  /-- Art. 134.1-2. -/
  presupuesto : Presupuesto → Bool := fun p =>
    p.elaboraGobierno && p.examinanEnmiendanApruebanCortes && p.anual &&
    p.todosLosGastos && p.todosLosIngresos && p.importeBeneficiosFiscales
  /-- Art. 134.3. Antelación mínima de la presentación al Congreso. -/
  mesesPresentacion : Nat := 3
  /-- Art. 134.4. Prórroga automática hasta la aprobación del nuevo presupuesto. -/
  prorroga : Bool → Bool → Bool := fun ejercicioIniciado nuevoAprobado =>
    ejercicioIniciado && !nuevoAprobado
  /-- Art. 134.5-7. Los dos primeros casos se refieren a aumentos de
  gasto o crédito y disminuciones de ingresos. -/
  iniciativa : Iniciativa → Bool := fun
    | .proyectoGobierno aprobados => aprobados
    | .proposicionOEnmienda conformidad => conformidad
    | .creacionTributoEnPresupuestos => false
    | .modificacionTributoEnPresupuestos habilitada => habilitada
  /-- Art. 135.3. Autorización para emisión o crédito.

  INTERPRETACIÓN: no se extiende la exigencia específica a las entidades
  locales. Esto no prejuzga las obligaciones impuestas por otras leyes. -/
  autorizacionDeudaExigida : Hacienda → Bool := fun h => h != .local
  /-- Art. 135.3. Intereses y capital de la deuda pública. -/
  servicioDeuda : Bool → Bool → Bool → Bool → Bool :=
    fun incluido prioritario conformeEmision modificado =>
      incluido && prioritario && (!conformeEmision || !modificado)
  /-- Art. 135.4.

  INTERPRETACIÓN: los requisitos de falta de control y perjuicio considerable
  califican la emergencia extraordinaria, no también las dos causas nominadas. -/
  excepcion : Causa → Recuento → Bool := fun causa congreso => mayoria congreso &&
    match causa with
    | .catastrofeNatural | .recesion => true
    | .emergenciaExtraordinaria externa grave => externa && grave
    | .otra => false
  /-- Art. 135.2-4.

  INTERPRETACIÓN: la excepción se refiere a los topes de déficit estructural y
  deuda, no al mandato independiente de equilibrio local. -/
  limites : Cuentas → Bool → Bool := fun c excepcionAprobada =>
    (c.hacienda != .local || c.equilibrioLocal) &&
    (excepcionAprobada || (c.deudaConjunta ≤ c.referenciaTFUE &&
      (c.hacienda == .local || (c.deficit ≤ c.maximoOrganico &&
        c.margenUE.all (fun margen => c.deficit ≤ margen)))))
  /-- Art. 135.5.a-c. -/
  desarrollo : Norma → List ContenidoFiscal → Bool := fun n contenido =>
    n == .organica && ([.principios, .participacionOrganos, .repartoLimites, .excepciones,
      .formaYPlazoCorreccion, .calculoDeficit, .responsabilidad] : List ContenidoFiscal).all
        contenido.contains
  /-- Art. 135.6. Aplicación autonómica a normas y decisiones presupuestarias. -/
  estabilidadAutonomica : Bool → Bool → Bool → Bool := fun estatuto limites disposiciones =>
    estatuto && limites && disposiciones
  /-- Art. 136.1-3. -/
  tribunalCuentas : Fiscalizacion → Bool := fun f =>
    f.supremoFiscalizadorPublico && f.dependenciaCortes && f.examinaCuentaPorDelegacion &&
    f.rendicionYCensura && f.informeAnualCortes &&
    (!f.apreciaInfraccionesOResponsabilidades || f.lasComunica) &&
    f.independenciaInamovilidadEIncompatibilidadesJudiciales
  /-- Art. 136.4. Composición, organización y funciones. -/
  leyTribunalCuentas : Norma := .organica

/-- Art. 134.3. Meses completos hasta la expiración del ejercicio anterior. -/
def presentacion (r : Economia) (meses : Nat) : Bool := r.mesesPresentacion ≤ meses

/-- Art. 135.2-4. Un incumplimiento necesita causa y aprobación del Congreso. -/
def estabilidad (r : Economia) (c : Cuentas) (causa : Causa) (congreso : Recuento) : Bool :=
  r.limites c (r.excepcion causa congreso)

/-- Art. 148.1.1ª-22ª y 149.1.1ª-32ª. Cada nombre identifica el supuesto
íntegro de su ordinal, incluidas las condiciones y límites de la materia.

INTERPRETACIÓN: se distingue el título competencial del sector económico.
Por ejemplo, gestión ambiental y legislación básica ambiental no son
una misma facultad. La subsunción de un hecho en un ordinal es una entrada. -/
inductive Materia where
  | autogobierno | terminosYFuncionesLocales | urbanismoYVivienda | obrasPropias
  | transporteInterior | puertosNoComerciales | agriculturaYGanaderia | montes
  | gestionAmbiental | aguasDeInteresAutonomico | pescaInteriorYCaza | feriasInteriores
  | fomentoEconomico | artesania | centrosCulturalesPropios | patrimonioMonumental
  | fomentoCultural | turismo | deporteYOcio | asistenciaSocial | sanidadEHigiene
  | vigilanciaYCoordinacionLocal
  | igualdadBasica | nacionalidadYExtranjeria | relacionesInternacionales | defensa
  | justicia | legislacionMercantilPenalPenitenciariaYProcesal | legislacionLaboral
  | legislacionCivil | propiedadIntelectualEIndustrial | aduanasYComercioExterior
  | monedaYBasesFinancieras | pesasMedidasYHora | basesPlanificacion | haciendaYDeuda
  | fomentoYCoordinacionCientifica | sanidadExteriorBasesYFarmacia | seguridadSocial
  | regimenAdministrativo | pescaMaritima | marinaPuertosAeropuertosYAire
  | transporteSupraautonomicoYComunicaciones | aguasYElectricidadSupraautonomicas
  | basesAmbientalesYForestales | obrasGeneralesOSupraautonomicas | basesMinerasYEnergeticas
  | regimenArmasYExplosivos | basesMedios | defensaPatrimonioYCentrosEstatales
  | seguridadPublica | titulosYBasesEducativas | estadisticaEstatal | autorizacionReferendum
  | residual
  deriving BEq, Repr

/-- Art. 149.1.6ª-8ª, 17ª-19ª, 23ª y 27ª-29ª. Facultades excluidas del
alcance de la reserva en los términos de cada inciso. -/
inductive Salvedad where
  | especialidadProcesalNecesaria | ejecucionLaboral
  | derechoCivilPropio (existente materiaReservadaEnTodoCaso : Bool)
  | ejecucionSeguridadSocial | especialidadOrganizativa | ordenacionPesqueraAtribuida
  | proteccionAdicional | desarrolloYEjecucionMedios | gestionCentros
  | policiaAutonomica (estatuto leyOrganica : Bool)

/-- Art. 149.3. Titular constitucional o estatutario. -/
inductive Titular where
  | estado | comunidad
  deriving BEq, DecidableEq, Repr

/-- Art. 150.1-3. Los títulos de intervención son distintos de la
titularidad originaria de la materia. -/
inductive Habilitacion where
  | marco (leyEstatal principiosBasesDirectrices controlCortes paraSi : Bool)
  | transferenciaODelegacion (susceptible : Bool) (norma : Norma)
      (mediosFinancieros controlEstado : Bool)
  | armonizacion (ley interesGeneral : Bool) (congreso senado : Recuento)

/-- Arts. 148.1-150.3. Tablas por orden del BOE y reglas de atribución. -/
structure Competencias where
  /-- Art. 148.1.1ª-22ª. -/
  asumibles : List Materia := [
    .autogobierno, .terminosYFuncionesLocales, .urbanismoYVivienda, .obrasPropias,
    .transporteInterior, .puertosNoComerciales, .agriculturaYGanaderia, .montes,
    .gestionAmbiental, .aguasDeInteresAutonomico, .pescaInteriorYCaza, .feriasInteriores,
    .fomentoEconomico, .artesania, .centrosCulturalesPropios, .patrimonioMonumental,
    .fomentoCultural, .turismo, .deporteYOcio, .asistenciaSocial, .sanidadEHigiene,
    .vigilanciaYCoordinacionLocal]
  /-- Art. 148.2. -/
  aniosAmpliacion : Nat := 5
  /-- Art. 149.1.1ª-32ª. -/
  exclusivas : List Materia := [
    .igualdadBasica, .nacionalidadYExtranjeria, .relacionesInternacionales, .defensa,
    .justicia, .legislacionMercantilPenalPenitenciariaYProcesal, .legislacionLaboral,
    .legislacionCivil, .propiedadIntelectualEIndustrial, .aduanasYComercioExterior,
    .monedaYBasesFinancieras, .pesasMedidasYHora, .basesPlanificacion, .haciendaYDeuda,
    .fomentoYCoordinacionCientifica, .sanidadExteriorBasesYFarmacia, .seguridadSocial,
    .regimenAdministrativo, .pescaMaritima, .marinaPuertosAeropuertosYAire,
    .transporteSupraautonomicoYComunicaciones, .aguasYElectricidadSupraautonomicas,
    .basesAmbientalesYForestales, .obrasGeneralesOSupraautonomicas, .basesMinerasYEnergeticas,
    .regimenArmasYExplosivos, .basesMedios, .defensaPatrimonioYCentrosEstatales, .seguridadPublica,
    .titulosYBasesEducativas, .estadisticaEstatal, .autorizacionReferendum]
  /-- Art. 149.1.6ª-8ª, 17ª-19ª, 23ª y 27ª-29ª. La salvedad de un
  ordinal no permite sortear la reserva de otro. -/
  salvedad : Materia → Salvedad → Bool := fun
    | .legislacionMercantilPenalPenitenciariaYProcesal, .especialidadProcesalNecesaria
    | .legislacionLaboral, .ejecucionLaboral
    | .seguridadSocial, .ejecucionSeguridadSocial
    | .regimenAdministrativo, .especialidadOrganizativa
    | .pescaMaritima, .ordenacionPesqueraAtribuida
    | .basesAmbientalesYForestales, .proteccionAdicional
    | .basesMedios, .desarrolloYEjecucionMedios
    | .defensaPatrimonioYCentrosEstatales, .gestionCentros => true
    | .legislacionCivil, .derechoCivilPropio existe reservada => existe && !reservada
    | .seguridadPublica, .policiaAutonomica estatuto organica => estatuto && organica
    | _, _ => false
  /-- Art. 149.2. Deber estatal compatible con competencias autonómicas. -/
  cultura : Bool → Bool → Bool → Bool := fun servicio comunicacion acuerdoComunidades =>
    servicio && comunicacion && acuerdoComunidades
  /-- Art. 149.3. Prevalencia ante conflicto. -/
  prevalenciaEstatal : Bool → Bool → Bool := fun conflicto exclusivaAutonomica =>
    conflicto && !exclusivaAutonomica
  /-- Art. 149.3. -/
  supletoriedadEstatal : Bool := true
  /-- Art. 149.3. -/
  residual : Titular := .estado
  /-- Art. 150.1-3. La armonización puede incidir en materias autonómicas. -/
  habilitacion : Titular → Habilitacion → Bool := fun titular instrumento =>
    match instrumento with
    | .marco ley bases control propia => titular == .estado && ley && bases && control && propia
    | .transferenciaODelegacion apta norma medios control =>
      titular == .estado && apta && norma == .organica && medios && control
    | .armonizacion ley interes c s => ley && interes && mayoria c && mayoria s

/-- Art. 149.1. Relación de reserva estatal en una facultad concreta. -/
def reservada (r : Competencias) (m : Materia) (s : Option Salvedad := none) : Bool :=
  r.exclusivas.contains m && !s.any (r.salvedad m)

/-- Art. 148.1-2, 149.1 y 151.1, DT 2ª. Posibilidad de incluir una materia
en el Estatuto inicial o en su reforma.

INTERPRETACIÓN: la vía especial exime de esperar para acceder a las materias
ampliadas, no permite asumir títulos estatales reservados. -/
def puedeAsumir (r : Competencias) (m : Materia) (anios : Nat)
    (reforma viaEspecial : Bool) (s : Option Salvedad := none) : Bool :=
  !reservada r m s && (r.asumibles.contains m || viaEspecial || (reforma && anios ≥ r.aniosAmpliacion))

/-- Art. 149.1 y 149.3. La atribución estatutaria efectiva es una entrada
distinta de la mera posibilidad de asumir la materia. -/
def titular (r : Competencias) (m : Materia) (asumida : Bool)
    (s : Option Salvedad := none) : Titular :=
  if reservada r m s then .estado else if asumida then .comunidad else r.residual

theorem reserva_impide_asuncion (r : Competencias) (m : Materia) (s : Option Salvedad)
    (h : reservada r m s = true) (anios : Nat) (reforma especial : Bool) :
    puedeAsumir r m anios reforma especial s = false := by
  simp [puedeAsumir, h]

theorem reserva_prevalece (r : Competencias) (m : Materia) (s : Option Salvedad)
    (h : reservada r m s = true) (asumida : Bool) :
    titular r m asumida s = .estado := by
  simp [titular, h]

/-- Art. 137 y 141.3. -/
inductive Entidad where
  | municipio | provincia | comunidadConstituida | otraAgrupacion
  deriving BEq

/-- Art. 140. Órgano o cuerpo electoral que elige al Alcalde. -/
inductive Elector where
  | vecinos | concejales | otro
  deriving BEq

/-- Art. 140. Organización municipal ordinaria. -/
structure Ayuntamiento where
  personalidadPlena : Bool
  alcaldeYConcejales : Bool
  eleccionConcejalesPorVecinos : Bool
  sufragioUniversalIgualLibreDirectoSecreto : Bool
  eleccionAlcalde : Elector

/-- Art. 141.2 y 141.4. -/
inductive Corporacion where
  | diputacion | otraRepresentativa | cabildo | consejo | otra
  deriving BEq

/-- Art. 143.1 y 144.a-b. -/
inductive Ambito where
  | provinciasLimitrofes (historiaCulturaEconomiaComunes : Bool)
  | insular | provinciaRegionalHistorica | sinOrganizacionProvincial | otro

/-- Art. 143.2 y 151.1. Un registro por provincia o isla. -/
structure Apoyo where
  municipios : Recuento
  censoRepresentado : Recuento
  votosSobreCenso : Nat

/-- Art. 143.2 y 151.1. Acuerdos desde la primera iniciativa local. -/
structure Acuerdos where
  diputacionesUOrganosInterinsulares : Bool
  meses : Nat
  territorios : List Apoyo

/-- Art. 144.a-c. -/
inductive Intervencion where
  | autorizarComunidad (noSuperaProvincia : Bool) (ambito : Ambito)
  | estatuto (ambito : Ambito)
  | sustituirIniciativa

/-- Art. 145.1-2. -/
inductive Vinculo where
  | federacion
  | convenioServiciosPropios (conformeEstatutos comunicacionConforme : Bool)
  | cooperacion (autorizacionCortes : Bool)

/-- Art. 147.2.a-d. -/
inductive ContenidoEstatuto where
  | denominacionHistorica | territorio | nombreOrganizacionYSede | competenciasYTraspasos
  deriving BEq

/-- Art. 151.2.4º-5º. Con acuerdo, el referéndum precede a la ratificación
por los plenos. Sin acuerdo, se vota el texto ya aprobado en las Cortes. -/
inductive Tramitacion where
  | acuerdo (referendum : List Recuento) (ratificacionCongreso ratificacionSenado : Bool)
  | desacuerdo (proyectoAprobadoPorCortes : Bool) (referendum : List Recuento)

/-- Art. 151.2.1º-5º y 151.3, DT 2ª y 6ª. -/
structure Proyecto where
  convocatoriaGobierno : Bool
  convocatoriaPreautonomica : Bool
  todosLosParlamentarios : Bool
  asamblea : Recuento
  examenComisionConDelegacion : Bool
  mesesDeExamen : Nat
  tramite : Tramitacion
  constitucionParcialConformeLeyOrganica : Bool
  sancionYPromulgacionRey : Bool

/-- Art. 152.1. -/
structure Instituciones where
  asambleaUniversalProporcionalYTerritorial : Bool
  consejoEjecutivoYAdministrativo : Bool
  presidenteMiembroElegidoPorAsamblea : Bool
  nombramientoRey : Bool
  direccionYRepresentacion : Bool
  responsabilidadAnteAsamblea : Bool
  tribunalSuperiorSinPerjuicioDelSupremo : Bool
  participacionEnDemarcaciones : Bool
  previstaEnEstatutoYConformeALOPJ : Bool
  instanciasEnTerritorioSalvoSupremo : Bool

/-- Art. 153.a-d. -/
inductive Actividad where
  | ley | funcionDelegada | administracionOReglamento | economiaOPresupuesto

/-- Art. 153.a-d. -/
inductive Control where
  | constitucional | gobierno | contenciosoAdministrativo | cuentas
  deriving BEq, DecidableEq

/-- Art. 155.1-2. -/
structure Requerimiento where
  incumplimiento : Bool
  atentadoGrave : Bool
  dirigidoAlPresidente : Bool
  atendido : Bool
  senado : Recuento
  medidasNecesarias : Bool

/-- Art. 157.1.a-e. -/
inductive Recurso where
  | impuestosCedidos | recargos | participacionEstatal | impuestosPropios | tasas
  | contribucionesEspeciales | fondo | asignaciones | patrimonio | derechoPrivado | credito
  | otro
  deriving BEq

/-- Art. 137-147 y 151-158. Organización, iniciativa, control y financiación. -/
structure Autonomia where
  /-- Art. 137. Autonomía para la gestión de intereses propios. -/
  entidades : List Entidad := [.municipio, .provincia, .comunidadConstituida]
  /-- Art. 138.2. -/
  diferenciaEstatutaria : Bool → Bool → Bool := fun privilegioEconomico privilegioSocial =>
    !privilegioEconomico && !privilegioSocial
  /-- Art. 139.1-2. Incluye impedimentos directos o indirectos. -/
  igualdadYCirculacion : Bool → Bool → Bool → Bool → Bool :=
    fun igualdad obstaculoPersonas obstaculoEstablecimiento obstaculoBienes =>
      igualdad && !obstaculoPersonas && !obstaculoEstablecimiento && !obstaculoBienes
  /-- Art. 140. -/
  ayuntamiento : Ayuntamiento → Bool := fun a =>
    a.personalidadPlena && a.alcaldeYConcejales && a.eleccionConcejalesPorVecinos &&
    a.sufragioUniversalIgualLibreDirectoSecreto &&
    (a.eleccionAlcalde == .vecinos || a.eleccionAlcalde == .concejales)
  /-- Art. 140. -/
  concejoAbierto : Norma → Bool := fun n => n != .sinLey
  /-- Art. 141.1. Personalidad jurídica propia y agrupación de municipios. -/
  provincia : Bool → Bool → Bool → Bool := fun personalidad agrupacion divisionEstatal =>
    personalidad && agrupacion && divisionEstatal
  /-- Art. 141.1. -/
  cambioLimites : Bool → Norma → Bool := fun cortes n => cortes && n == .organica
  /-- Art. 141.2. -/
  gobiernoProvincial : Corporacion → Bool := fun c => c == .diputacion || c == .otraRepresentativa
  /-- Art. 141.3. -/
  otrasAgrupaciones : Bool := true
  /-- Art. 141.4. -/
  administracionInsular : Corporacion → Bool := fun c => c == .cabildo || c == .consejo
  /-- Art. 142. Fuentes fundamentales, sin exclusividad. -/
  haciendaLocal : Bool → Bool → Bool → Bool → Bool :=
    fun suficiente tributosPropios participacionEstado participacionComunidad =>
      suficiente && tributosPropios && participacionEstado && participacionComunidad
  /-- Art. 143.1. -/
  ambito : Ambito → Bool := fun
    | .provinciasLimitrofes comunes => comunes
    | .insular | .provinciaRegionalHistorica => true
    | _ => false
  /-- Art. 143.2 y 151.1. -/
  mesesIniciativa : Nat := 6
  /-- Art. 143.2.

  INTERPRETACIÓN: se comprueban tanto la fracción municipal como la mayoría
  del censo en cada provincia o isla, sin compensación entre territorios. -/
  municipiosOrdinaria : Recuento → Bool := fun v =>
    v.base > 0 && v.favor ≤ v.base && 3 * v.favor ≥ 2 * v.base
  /-- Art. 143.3. -/
  aniosReiteracion : Nat := 5
  /-- Art. 144.a-c. Presupuesto común de la intervención de las Cortes. -/
  intervencion : Bool → Norma → Bool := fun interesNacional n => interesNacional && n == .organica
  /-- Art. 145.1-2 y 74.2. La autorización es el resultado del art. 74.2. -/
  vinculo : Vinculo → Bool := fun
    | .federacion => false
    | .convenioServiciosPropios previstos comunicacion => previstos && comunicacion
    | .cooperacion autorizacion => autorizacion
  /-- Art. 146. -/
  proyectoOrdinario : Bool → Bool → Bool → Bool → Bool :=
    fun miembrosDiputacionUOrgano diputados senadores elevadoACortes =>
      miembrosDiputacionUOrgano && diputados && senadores && elevadoACortes
  /-- Art. 147.1. -/
  estatutoBasico : Bool → Bool → Bool := fun normaBasica reconoceYAmparaEstado =>
    normaBasica && reconoceYAmparaEstado
  /-- Art. 147.2.a-d. -/
  contenido : List ContenidoEstatuto := [
    .denominacionHistorica, .territorio, .nombreOrganizacionYSede, .competenciasYTraspasos]
  /-- Art. 147.3 y 152.2.

  INTERPRETACIÓN: el referéndum se exige para los Estatutos del art. 151,
  no para todos los Estatutos con independencia de la vía de aprobación. -/
  reformaEstatuto : Bool → Bool → Norma → Bool → Bool → Bool :=
    fun procedimiento cortes n via151 referendumCensados =>
      procedimiento && cortes && n == .organica && (!via151 || referendumCensados)
  /-- Art. 151.1. -/
  municipiosEspecial : Recuento → Bool := fun v =>
    v.base > 0 && v.favor ≤ v.base && 4 * v.favor ≥ 3 * v.base
  /-- Art. 151.2.2º y DT 6ª. -/
  mesesComision : Nat := 2
  /-- Art. 151.2.4º-5º y 151.3.

  INTERPRETACIÓN: la mayoría es estrictamente superior a la mitad de los
  votos válidos, no de los electores inscritos como en el art. 151.1. -/
  provinciasAprueban : List Recuento → Bool → Bool := fun votos parcialConforme =>
    votos.all (fun v => v.favor ≤ v.base) && votos.any mayoria &&
    (votos.all mayoria || parcialConforme)
  /-- Art. 152.1. -/
  instituciones : Instituciones → Bool := fun i =>
    i.asambleaUniversalProporcionalYTerritorial && i.consejoEjecutivoYAdministrativo &&
    i.presidenteMiembroElegidoPorAsamblea && i.nombramientoRey && i.direccionYRepresentacion &&
    i.responsabilidadAnteAsamblea && i.tribunalSuperiorSinPerjuicioDelSupremo &&
    (!i.participacionEnDemarcaciones || i.previstaEnEstatutoYConformeALOPJ) &&
    i.instanciasEnTerritorioSalvoSupremo
  /-- Art. 152.3. -/
  circunscripcion : Bool → Bool → Bool → Bool := fun estatuto limitrofes personalidadPlena =>
    estatuto && limitrofes && personalidadPlena
  /-- Art. 153.a-d. El segundo componente indica si se exige dictamen previo
  del Consejo de Estado. -/
  control : Actividad → Control × Bool := fun
    | .ley => (.constitucional, false)
    | .funcionDelegada => (.gobierno, true)
    | .administracionOReglamento => (.contenciosoAdministrativo, false)
    | .economiaOPresupuesto => (.cuentas, false)
  /-- Art. 154. -/
  delegado : Bool → Bool → Bool → Bool → Bool := fun gobierno dirige procede coordina =>
    gobierno && dirige && (!procede || coordina)
  /-- Art. 155.1. Medidas del Gobierno. -/
  medidas : Requerimiento → Bool := fun q =>
    (q.incumplimiento || q.atentadoGrave) && q.dirigidoAlPresidente && !q.atendido &&
    mayoria q.senado && q.medidasNecesarias
  /-- Art. 155.2. Instrucciones del Gobierno a las autoridades autonómicas. -/
  instrucciones : Bool → Bool → Bool := fun medidasAdoptadas paraEjecutarlas =>
    medidasAdoptadas && paraEjecutarlas
  /-- Art. 156.1. -/
  autonomiaFinanciera : Bool → Bool → Bool → Bool := fun competencias coordinacion solidaridad =>
    competencias && coordinacion && solidaridad
  /-- Art. 156.2. Recaudación, gestión y liquidación de recursos estatales. -/
  colaboracion : Bool → Bool → Bool → Bool := fun delegadaOColaboradora leyes estatutos =>
    delegadaOColaboradora && leyes && estatutos
  /-- Art. 157.1.a-e. -/
  recursos : List Recurso := [.impuestosCedidos, .recargos, .participacionEstatal,
    .impuestosPropios, .tasas, .contribucionesEspeciales, .fondo, .asignaciones,
    .patrimonio, .derechoPrivado, .credito]
  /-- Art. 157.2. -/
  medidaTributaria : Bool → Bool → Bool → Bool := fun extraterritorial obstaculoBienes obstaculoServicios =>
    !extraterritorial && !obstaculoBienes && !obstaculoServicios
  /-- Art. 157.3. Ejercicio de competencias, conflictos y colaboración. -/
  regulacionFinanciera : Norma := .organica
  /-- Art. 158.1. -/
  asignacion : Bool → Bool → Bool → Bool := fun presupuestos volumenAsumido nivelMinimo =>
    presupuestos && volumenAsumido && nivelMinimo
  /-- Art. 158.2 y 74.2. -/
  fondo : Bool → Bool → Entidad → Bool := fun inversion acuerdoCortes destinatario =>
    inversion && acuerdoCortes && (destinatario == .comunidadConstituida || destinatario == .provincia)

/-- Art. 143.2 y 151.1. El apoyo institucional incluye las sustituciones
constitucionalmente válidas. Los municipios se acreditan por separado. -/
def iniciativaAutonomica (r : Autonomia) (a : Acuerdos) (especial : Bool) : Bool :=
  a.diputacionesUOrganosInterinsulares && a.meses ≤ r.mesesIniciativa &&
  !a.territorios.isEmpty && a.territorios.all fun p =>
    mayoria p.censoRepresentado &&
    if especial then r.municipiosEspecial p.municipios &&
      mayoria ⟨p.censoRepresentado.base, p.votosSobreCenso⟩
    else r.municipiosOrdinaria p.municipios

/-- Art. 144.a-c. -/
def intervencionCortes (r : Autonomia) (interes : Bool) (n : Norma) (i : Intervencion) : Bool :=
  r.intervencion interes n &&
  match i with
  | .autorizarComunidad maximo a => maximo && !r.ambito a
  | .estatuto .sinOrganizacionProvincial | .sustituirIniciativa => true
  | _ => false

/-- Art. 147.2.a-d. -/
def contenidoSuficiente (r : Autonomia) (materias : List ContenidoEstatuto) : Bool :=
  r.contenido.all materias.contains

/-- Art. 151.2-3 y DT 2ª. Tras acreditarse la iniciativa, la convocatoria
especial preautonómica sustituye a la ordinaria del Gobierno. -/
def estatutoEspecial (r : Autonomia) (dt2 : Bool) (p : Proyecto) : Bool :=
  (if dt2 then p.convocatoriaPreautonomica else p.convocatoriaGobierno) &&
  p.todosLosParlamentarios && mayoria p.asamblea && p.examenComisionConDelegacion &&
  p.mesesDeExamen ≤ r.mesesComision && p.sancionYPromulgacionRey &&
  match p.tramite with
  | .acuerdo votos c s => r.provinciasAprueban votos p.constitucionParcialConformeLeyOrganica && c && s
  | .desacuerdo aprobado votos => aprobado &&
    r.provinciasAprueban votos p.constitucionParcialConformeLeyOrganica

/-- DT 5ª. -/
inductive Ciudad where
  | ceuta | melilla | otra
  deriving BEq

/-- DT 8ª.2, arts. 99, 101.2 y 115. -/
inductive OpcionInicial where
  | disolucionConforme115
  | dimision (investidura99 continuaEnFunciones : Bool)

/-- DT 8ª.3. Excepciones a la aplicación del régimen electoral anterior. -/
inductive ReglaElectoral where
  | excepcionGobierno70 | edadVoto | islas69 | otra
  deriving BEq

/-- DT 9ª y art. 159.1. -/
inductive Proponente where
  | congreso | senado | gobierno | consejoJudicial
  deriving BEq

/-- DT 9ª. Cada grupo concurre una vez como máximo a la renovación por sorteo. -/
inductive Grupo where
  | congreso | senado | mixto
  deriving BEq, DecidableEq

/-- Disposición derogatoria, apartados 1-3. El supuesto de la ley de 1839
delimita su alcance geográfico. -/
inductive DisposicionPrevia where
  | reformaPolitica1977 | principiosMovimiento | fueroEspanoles | fueroTrabajo
  | constitutivaCortes | sucesionJefatura | organicaEstado | referendumNacional
  | ley1839 (afectaAlavaGuipuzcoaVizcaya : Bool)
  | ley1876 | otra

/-- Disposiciones adicionales 1ª-4ª, transitorias 1ª-9ª, derogatoria y final. -/
structure Disposiciones where
  /-- DA 1ª. Marco de actualización de los derechos históricos amparados. -/
  actualizacionForal : Bool → Bool → Bool := fun constitucion estatutos => constitucion && estatutos
  /-- DA 2ª y art. 12. Situaciones que la mayoría de edad deja a salvo. -/
  proteccionForal : Bool → Bool → Bool := fun derechoPrivado amparoForal =>
    derechoPrivado && amparoForal
  /-- DA 3ª. Requisito previo a la modificación del régimen económico y fiscal.

  INTERPRETACIÓN: se exige informe, no que sea favorable. -/
  informeCanarias : Bool → Bool → Bool → Bool := fun provisional informeOrgano informeComunidad =>
    if provisional then informeOrgano else informeComunidad
  /-- DA 4ª. Mantenimiento de las Audiencias Territoriales por los Estatutos. -/
  audiencias : Nat → Bool → Bool → Bool → Bool := fun existentes reparto lopj unidadEIndependencia =>
    existentes > 1 && reparto && lopj && unidadEIndependencia
  /-- DT 1ª. Sustitución de las Diputaciones u órganos interinsulares. -/
  sustitucion : Bool → Recuento → Bool := fun provisional organoSuperior =>
    provisional && mayoria organoSuperior
  /-- DT 2ª. No requiere transcurso del plazo del art. 148.2. -/
  accesoInmediato : Bool → Bool → Recuento → Bool → Bool :=
    fun plebiscitoPositivo provisionalAlPromulgar organo comunicadoGobierno =>
      plebiscitoPositivo && provisionalAlPromulgar && mayoria organo && comunicadoGobierno
  /-- DT 3ª. -/
  iniciativaLocal : Bool → Bool := fun primerasEleccionesLocales => primerasEleccionesLocales
  /-- DT 4ª.1. Incorporación de Navarra al régimen autonómico vasco. -/
  navarra : Recuento → Bool → Recuento → Bool := fun organoForal convocatoriaExpresa votosValidos =>
    mayoria organoForal && convocatoriaExpresa && mayoria votosValidos
  /-- DT 5ª. -/
  ciudades : List Ciudad := [.ceuta, .melilla]
  /-- DT 7ª.c. -/
  aniosOpcion : Nat := 3
  /-- DT 8ª.1. Fecha civil en formato AAAAMMDD. -/
  finMandato : Nat := 19810615
  /-- DT 8ª.2. -/
  diasOpcion : Nat := 30
  /-- DT 8ª.3. Devuelve si rige la normativa electoral anterior. -/
  eleccionesIniciales : Bool → Bool → ReglaElectoral → Bool :=
    fun disolucion115 desarrollo68y69 regla =>
      disolucion115 && !desarrollo68y69 && regla == .otra
  /-- DT 9ª. -/
  periodoSorteo : Nat := 3
  /-- DT 9ª y art. 159.1. -/
  grupoCamara : Nat := 4
  /-- DT 9ª y art. 159.1. Por cada proponente del grupo mixto. -/
  grupoOrgano : Nat := 2
  /-- Disposición derogatoria 1-3. Identifica la pérdida de vigencia
  atribuible a la Constitución, sin volver a derogar lo ya derogado. -/
  derogacion : DisposicionPrevia → Bool → Bool → Bool := fun d conservaVigencia seOpone =>
    conservaVigencia && (seOpone || match d with
    | .otra => false
    | .ley1839 afecta => afecta
    | _ => true)
  /-- Disposición final. Efectos desde el día de publicación oficial. -/
  entradaEnVigor : Nat → Nat → Bool := fun publicacionBOE fecha => fecha ≥ publicacionBOE
  /-- Disposición final. La obligación lingüística no condiciona la vigencia. -/
  publicacion : Bool → Bool → Bool := fun boe demasLenguas => boe && demasLenguas

/-- Arts. 128-158 y disposiciones adicionales, transitorias, derogatoria y final. -/
structure Reglas where
  economia : Economia := {}
  autonomia : Autonomia := {}
  competencias : Competencias := {}
  disposiciones : Disposiciones := {}

/-- Arts. 128-158 y disposiciones de cierre. -/
def vigente : Reglas := {}

/-- DT 4ª.2 y art. 143.3. Reiteración tras un intento fallido. -/
def reiteracionNavarra (r : Reglas) (otroPeriodo : Bool) (anios : Nat) : Bool :=
  otroPeriodo && anios ≥ r.autonomia.aniosReiteracion

/-- DT 5ª y art. 144. Decisión municipal y autorización de las Cortes. -/
def ciudadAutonoma (r : Reglas) (ciudad : Ciudad) (ayuntamiento : Recuento)
    (interesNacional autorizacionCortes : Bool) (norma : Norma) : Bool :=
  r.disposiciones.ciudades.contains ciudad && mayoria ayuntamiento && autorizacionCortes &&
    r.autonomia.intervencion interesNacional norma

/-- DT 6ª y art. 151.2.2º. El mes inicial es el más tardío entre recepción
y terminación del proyecto anterior en orden de llegada. -/
def examenEnOrden (r : Reglas) (ordenEntrada : Bool)
    (recepcion finAnterior dictamen : Nat) : Bool :=
  let inicio := max recepcion finAnterior
  ordenEntrada && inicio ≤ dictamen && dictamen ≤ inicio + r.autonomia.mesesComision

/-- DT 7ª.a-c. La tercera causa sólo opera al agotarse el plazo sin ejercicio. -/
def disolucionProvisional (r : Disposiciones) (organosConstituidos fracaso143 ejercio : Bool)
    (anios : Nat) : Bool :=
  organosConstituidos || fracaso143 || (!ejercio && anios ≥ r.aniosOpcion)

/-- DT 8ª.1. Ventana máxima de ejercicio de funciones de Congreso y Senado
por las Cámaras constituyentes. -/
def mandatoInicial (r : Disposiciones) (enVigor : Bool) (fecha : Nat) : Bool :=
  enVigor && fecha ≤ r.finMandato

/-- DT 8ª.2. Días ordinales del período abierto con la promulgación. -/
def opcionInicial (r : Disposiciones) (dia : Nat) (opcion : OpcionInicial) : Bool :=
  dia > 0 && dia ≤ r.diasOpcion &&
  match opcion with
  | .disolucionConforme115 => true
  | .dimision investidura funciones => investidura && funciones

/-- DT 9ª. Grupo de sorteo y número de miembros por procedencia. -/
def grupoInicial (r : Disposiciones) : Proponente → Grupo × Nat
  | .congreso => (.congreso, r.grupoCamara)
  | .senado => (.senado, r.grupoCamara)
  | .gobierno | .consejoJudicial => (.mixto, r.grupoOrgano)

/-- DT 9ª. Sólo los dos primeros sorteos. El resto se rige por el art. 159.3. -/
def renovacionInicial (r : Disposiciones) (anios : Nat)
    (anterior : Option Grupo) (sorteado : Grupo) : Bool :=
  match anterior with
  | none => anios == r.periodoSorteo
  | some primero => anios == 2 * r.periodoSorteo && primero != sorteado

/-- Art. 148.1 y 149.1. No debe aparecer el mismo título, con idéntico
alcance, en las dos tablas. -/
def repartoCoherente (r : Reglas) : Bool :=
  r.competencias.asumibles.all fun m => !reservada r.competencias m

/-- Art. 143.2 y 151.1. Una iniciativa especial con mayor apoyo cumple
también los requisitos comunes, si la fracción especial implica la ordinaria. -/
theorem especial_implica_ordinaria (r : Autonomia) (a : Acuerdos)
    (fracciones : ∀ v, r.municipiosEspecial v = true → r.municipiosOrdinaria v = true)
    (h : iniciativaAutonomica r a true = true) : iniciativaAutonomica r a false = true := by
  simp only [iniciativaAutonomica, Bool.and_eq_true, List.all_eq_true, ite_true,
    Bool.false_eq_true, ite_false] at h ⊢
  refine ⟨h.1, ?_⟩
  intro p hp
  obtain ⟨censo, municipios, _⟩ := h.2 p hp
  exact ⟨censo, fracciones _ municipios⟩

/-- Art. 143.2 y 151.1. Tres cuartas partes superan dos terceras partes. -/
theorem especial_vigente (a : Acuerdos) (h : iniciativaAutonomica vigente.autonomia a true = true) :
    iniciativaAutonomica vigente.autonomia a false = true := by
  apply especial_implica_ordinaria _ _ _ h
  intro v
  change (v.base > 0 && v.favor ≤ v.base && 4 * v.favor ≥ 3 * v.base) = true →
    (v.base > 0 && v.favor ≤ v.base && 3 * v.favor ≥ 2 * v.base) = true
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Art. 155.1. La aprobación por el Senado no permite omitir el requerimiento. -/
theorem medidas_exigen_requerimiento (q : Requerimiento)
    (h : vigente.autonomia.medidas q = true) :
    q.dirigidoAlPresidente = true ∧ q.atendido = false ∧ 2 * q.senado.favor > q.senado.base := by
  change ((q.incumplimiento || q.atentadoGrave) && q.dirigidoAlPresidente && !q.atendido &&
    mayoria q.senado && q.medidasNecesarias) = true at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', mayoria, decide_eq_true_eq] at h
  exact ⟨h.1.1.1.2, h.1.1.2, h.1.2.2⟩

/-- Art. 135.4. Incluso una catástrofe requiere mayoría absoluta. -/
theorem excepcion_exige_mayoria (causa : Causa) (v : Recuento)
    (h : vigente.economia.excepcion causa v = true) : mayoria v = true := by
  cases causa <;> simp [vigente] at h <;> simp_all

/-- DT 9ª. Ningún grupo puede salir dos veces por sorteo. -/
theorem segundo_sorteo_distinto (r : Disposiciones) (anios : Nat) (g : Grupo) :
    renovacionInicial r anios (some g) g = false := by
  simp [renovacionInicial, show (g != g) = false by cases g <;> rfl]

/-- Arts. 134-135, 143-145, 148-151, 153, 155, 157-158, DT 4ª y 9ª.
Consecuencias contrastables también tras cambiar tablas o plazos. -/
def controles : List (String × String × (Reglas → Bool)) := [
  ("presentacion_presupuestos", "Art. 134.3", fun r =>
    presentacion r.economia 3 && !presentacion r.economia 2),
  ("presupuestos_sin_nuevos_tributos", "Art. 134.7", fun r =>
    !r.economia.iniciativa .creacionTributoEnPresupuestos &&
    !r.economia.iniciativa (.modificacionTributoEnPresupuestos false)),
  ("deuda_prioritaria", "Art. 135.3", fun r =>
    !r.economia.servicioDeuda true false true false &&
    !r.economia.servicioDeuda true true true true),
  ("recesion_sin_empate", "Art. 135.4", fun r =>
    !r.economia.excepcion .recesion ⟨2, 1⟩ && r.economia.excepcion .recesion ⟨3, 2⟩),
  ("reiteracion_navarra", "Art. 143.3, DT 4ª.2", fun r =>
    reiteracionNavarra r true 5 && !reiteracionNavarra r true 4),
  ("sin_federacion", "Art. 145.1", fun r => !r.autonomia.vinculo .federacion),
  ("reparto_compatible", "Arts. 148.1 y 149.1", repartoCoherente),
  ("ampliacion_estatutaria", "Arts. 148.2 y 149.3", fun r =>
    !puedeAsumir r.competencias .residual 4 true false &&
    puedeAsumir r.competencias .residual 5 true false &&
    titular r.competencias .residual false == .estado),
  ("reserva_referendum", "Art. 149.1.32ª", fun r =>
    reservada r.competencias .autorizacionReferendum),
  ("armonizacion_bicameral", "Art. 150.3", fun r =>
    !r.competencias.habilitacion .comunidad (.armonizacion true true ⟨2, 1⟩ ⟨2, 2⟩) &&
    !r.competencias.habilitacion .comunidad (.armonizacion true true ⟨2, 2⟩ ⟨2, 1⟩)),
  ("control_delegacion", "Arts. 150.2 y 153.b", fun r =>
    r.autonomia.control .funcionDelegada == (.gobierno, true)),
  ("iniciativa_reforzada", "Arts. 143.2 y 151.1", fun r =>
    r.autonomia.municipiosOrdinaria ⟨3, 2⟩ && !r.autonomia.municipiosEspecial ⟨3, 2⟩ &&
    r.autonomia.municipiosEspecial ⟨4, 3⟩),
  ("senado_sin_empate", "Art. 155.1", fun r =>
    !r.autonomia.medidas ⟨true, false, true, false, ⟨2, 1⟩, true⟩),
  ("fondo_es_recurso", "Arts. 157.1.c y 158.2", fun r =>
    !r.autonomia.fondo true true .comunidadConstituida || r.autonomia.recursos.contains .fondo),
  ("grupos_iguales", "Art. 159.1 y DT 9ª", fun r =>
    r.disposiciones.grupoCamara > 0 &&
    r.disposiciones.grupoCamara == 2 * r.disposiciones.grupoOrgano)]

theorem controles_vigentes : controles.all (fun t => t.2.2 vigente) = true := by decide

example : vigente.competencias.asumibles.length = 22 ∧
    vigente.competencias.exclusivas.length = 32 := by decide

example : titular vigente.competencias .legislacionLaboral true = .estado ∧
    titular vigente.competencias .legislacionLaboral true (some .ejecucionLaboral) = .comunidad ∧
    titular vigente.competencias .defensa true (some .ejecucionLaboral) = .estado := by decide

example : repartoCoherente { vigente with competencias :=
    { vigente.competencias with asumibles := [.justicia] } } = false := by decide

example : iniciativaAutonomica vigente.autonomia
    ⟨true, 6, [⟨⟨4, 3⟩, ⟨10, 6⟩, 6⟩, ⟨⟨4, 3⟩, ⟨10, 6⟩, 5⟩]⟩ true = false := by decide

example : vigente.autonomia.provinciasAprueban [⟨10, 6⟩, ⟨10, 5⟩] true = true ∧
    vigente.autonomia.provinciasAprueban [⟨10, 6⟩, ⟨10, 5⟩] false = false := by decide

example : examenEnOrden vigente true 1 5 7 = true ∧ examenEnOrden vigente true 1 5 8 = false := by
  decide

end CE78.Territorio
