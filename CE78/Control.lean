import CE78.Comun

/-!
# Economía y Hacienda (arts. 128–136) y Tribunal Constitucional (arts. 159–165)

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`).

Las reglas son datos: `ReglasEconomia` y `ReglasTribunalConstitucional`. Todo
predicado recibe las reglas como primer argumento, de modo que una enmienda
(`{ vigenteEconomia with ... }`) cambia lo que el predicado evalúa.

Los hechos que la Constitución no fija (márgenes de la Unión Europea, límite de
la ley orgánica, valor de referencia del Tratado) entran como argumentos.
-/

namespace CE78

namespace Control

/-! ## Vocabulario común de los dos bloques -/

/-- Arts. 128–165: rango de una norma frente a las reservas de ley.

INTERPRETACIÓN: «ley» es la ley formal, ordinaria u orgánica (art. 81). Se
rechaza que cualquier norma con fuerza de ley (arts. 82 y 86) satisfaga sin más
la reserva; esa delegación pertenece al módulo del Título III. -/
inductive Norma where
  | ley (tipo : TipoLey)
  | sinRangoDeLey
  deriving Repr, DecidableEq

/-- Arts. 81, 135, 136.4 y 165: si una norma basta para una reserva del tipo
dado.

INTERPRETACIÓN: una ley orgánica satisface una reserva de ley ordinaria. Se
rechaza que la ley orgánica quede excluida de las materias no orgánicas. -/
def Norma.satisface : Norma → TipoLey → Bool
  | .sinRangoDeLey, _ => false
  | .ley _, .ordinaria => true
  | .ley t, .organica => t == .organica

/-- Arts. 135.4 y 159.1: umbral de una votación sobre los miembros de una
Cámara. -/
inductive Mayoria where
  /-- Más de la mitad de los miembros (art. 135.4). -/
  | absoluta
  /-- Al menos `numerador/denominador` de los miembros (art. 159.1). -/
  | fraccion (numerador denominador : Nat)
  deriving Repr, DecidableEq

/-- Arts. 135.4 y 159.1: la votación alcanza el umbral. -/
def Mayoria.cumple : Mayoria → Votacion → Bool
  | .absoluta, v => decide v.mayoriaAbsoluta
  | .fraccion n d, v => decide (v.alMenosFraccion n d)

/-- Arts. 79.1, 135.4 y 159.1: acuerdo adoptado por una Cámara, con quórum y el
umbral exigido. -/
def Mayoria.adoptada (m : Mayoria) (v : Votacion) : Bool :=
  decide v.valida && m.cumple v

/-- Arts. 97, 133–136 y 159–162: órganos que intervienen en estas reglas. -/
inductive Organo where
  | rey
  | gobierno
  | cortes
  | congreso
  | senado
  | consejoPoderJudicial
  | tribunalCuentas
  | tribunalConstitucionalPleno
  deriving Repr, DecidableEq

/-! ## Vocabulario de Economía y Hacienda -/

/-- Arts. 133 y 135: administraciones territoriales y el resto. -/
inductive Administracion where
  | estado
  | comunidadAutonoma
  | corporacionLocal
  | otra
  deriving Repr, DecidableEq

/-- Arts. 128–136: materias que el texto encomienda a la ley. -/
inductive MateriaEconomica where
  /-- Art. 128.2: reserva al sector público. -/
  | reservaSectorPublico
  /-- Art. 128.2: intervención de empresas. -/
  | intervencionEmpresas
  /-- Art. 129.1: participación en la Seguridad Social y organismos públicos. -/
  | participacionInteresados
  /-- Art. 129.2: fomento de las cooperativas. -/
  | cooperativas
  /-- Art. 131.1: planificación de la actividad económica. -/
  | planificacion
  /-- Art. 131.2: composición y funciones del Consejo. -/
  | consejoPlanificacion
  /-- Art. 132.1: régimen del dominio público y comunal, y desafectación. -/
  | dominioPublico
  /-- Art. 132.2: determinación de otros bienes de dominio público estatal. -/
  | determinacionDemanio
  /-- Art. 132.3: Patrimonio del Estado y Patrimonio Nacional. -/
  | patrimonio
  /-- Art. 133.1: tributos del Estado. -/
  | tributosEstado
  /-- Art. 133.3: beneficios fiscales en tributos del Estado. -/
  | beneficiosFiscales
  /-- Art. 135.2: déficit estructural máximo. -/
  | deficitMaximo
  /-- Art. 135.3: autorización de deuda y crédito. -/
  | autorizacionDeuda
  /-- Art. 135.5: desarrollo de la estabilidad presupuestaria. -/
  | estabilidad
  /-- Art. 136.4: Tribunal de Cuentas. -/
  | tribunalCuentas
  deriving Repr, DecidableEq

/-- Arts. 129.2 y 130: mandatos a los poderes públicos sin criterio de
cumplimiento; se registran, no se evalúan. -/
inductive Mandato where
  /-- Art. 129.2: participación en la empresa. -/
  | participacionEmpresa
  /-- Art. 129.2: fomento de las sociedades cooperativas. -/
  | cooperativas
  /-- Art. 129.2: acceso de los trabajadores a los medios de producción. -/
  | accesoMediosProduccion
  /-- Art. 130.1: modernización de todos los sectores económicos. -/
  | modernizacionSectores
  /-- Art. 130.2: tratamiento especial de las zonas de montaña. -/
  | zonasMontana
  deriving Repr, DecidableEq

/-- Art. 132.1: principios del dominio público y comunal. -/
inductive PrincipioDemanial where
  | inalienabilidad
  | imprescriptibilidad
  | inembargabilidad
  deriving Repr, DecidableEq

/-- Art. 132.2: bienes de dominio público estatal. -/
inductive BienDemanial where
  | zonaMaritimoTerrestre
  | playas
  | marTerritorial
  | recursosZonaEconomica
  | recursosPlataformaContinental
  | otro
  deriving Repr, DecidableEq

/-- Art. 134.2: contenido obligatorio de los Presupuestos. -/
inductive ContenidoPresupuesto where
  | totalidadGastos
  | totalidadIngresos
  | importeBeneficiosFiscales
  deriving Repr, DecidableEq

/-- Art. 134.4: qué presupuesto rige al abrirse el ejercicio. -/
inductive PresupuestoEnVigor where
  | nuevo
  | prorrogado
  | ninguno
  deriving Repr, DecidableEq

/-- Art. 134.7: lo que la Ley de Presupuestos pretende hacer con un tributo. -/
inductive AccionTributaria where
  | crear
  | modificar
  deriving Repr, DecidableEq

/-- Art. 135.4: supuestos que permiten superar los límites. -/
inductive SupuestoExcepcional where
  | catastrofeNatural
  | recesionEconomica
  | emergenciaExtraordinaria
  deriving Repr, DecidableEq

/-- Art. 135.4: apreciación parlamentaria de una circunstancia excepcional. -/
structure Apreciacion where
  supuesto : SupuestoExcepcional
  escapaControlEstado : Bool
  perjudicaConsiderablemente : Bool
  camara : Camara
  /-- Miembros de derecho de la Cámara en la fecha de la votación. Este dato
  externo vincula el recuento con la composición legal efectiva. -/
  miembrosLegales : Nat
  votacion : Votacion
  deriving Repr

/-- Art. 135.5: contenido de la ley orgánica de estabilidad. -/
inductive ContenidoEstabilidad where
  /-- Art. 135.5: participación de los órganos de coordinación. -/
  | organosCoordinacion
  /-- Art. 135.5.a: distribución de los límites de déficit y deuda. -/
  | distribucionLimites
  /-- Art. 135.5.a: supuestos excepcionales de superación. -/
  | supuestosExcepcionales
  /-- Art. 135.5.a: forma y plazo de corrección de desviaciones. -/
  | correccionDesviaciones
  /-- Art. 135.5.b: metodología del déficit estructural. -/
  | metodologiaDeficit
  /-- Art. 135.5.c: responsabilidad por incumplimiento. -/
  | responsabilidad
  deriving Repr, DecidableEq

/-- Art. 136.3: garantías de los miembros del Tribunal de Cuentas. -/
inductive GarantiaCuentas where
  | independencia
  | inamovilidad
  | incompatibilidadesJudiciales
  deriving Repr, DecidableEq

/-! ## Vocabulario del Tribunal Constitucional -/

/-- Art. 159.1: cupo de magistrados de un órgano proponente. `mayoria = none`
significa que el texto no exige ninguna. -/
structure Cuota where
  proponente : Organo
  puestos : Nat
  mayoria : Option Mayoria := none
  deriving Repr, DecidableEq

/-- Art. 159.2: profesiones de procedencia. -/
inductive Profesion where
  | magistrado
  | fiscal
  | profesorUniversidad
  | funcionarioPublico
  | abogado
  | otra
  deriving Repr, DecidableEq

/-- Art. 159.2: datos de un candidato a magistrado. -/
structure Candidato where
  profesion : Profesion
  mesesEjercicio : Nat
  juristaReconocido : Bool
  deriving Repr

/-- Art. 159.4: situaciones incompatibles enumeradas. -/
inductive Cargo where
  | mandatoRepresentativo
  | cargoPolitico
  | cargoAdministrativo
  | direccionPartidoOSindicato
  | empleoPartidoOSindicato
  | ejercicioCarreraJudicial
  | ejercicioCarreraFiscal
  | actividadProfesional
  | actividadMercantil
  /-- Mera afiliación; no figura en la enumeración. -/
  | afiliacionPartidoOSindicato
  deriving Repr, DecidableEq

/-- Art. 161.1: asuntos de que puede conocer el Tribunal. -/
inductive Competencia where
  /-- Art. 161.1.a. -/
  | recursoInconstitucionalidad
  /-- Art. 161.1.b. -/
  | recursoAmparo
  /-- Art. 161.1.c: entre el Estado y las Comunidades Autónomas. -/
  | conflictoEstadoAutonomia
  /-- Art. 161.1.c: de las Comunidades Autónomas entre sí. -/
  | conflictoEntreAutonomias
  /-- Art. 161.1.d. -/
  | atribuidaPorConstitucion
  /-- Art. 161.1.d. -/
  | atribuidaPorLeyOrganica
  /-- Atribución sin base en el art. 161.1. -/
  | atribuidaPorLeyOrdinaria
  deriving Repr, DecidableEq

/-- Art. 162.1: clases de solicitante. -/
inductive TipoSolicitante where
  | presidenteGobierno
  | defensorPueblo
  | diputados
  | senadores
  | ejecutivoAutonomico
  | asambleaAutonomica
  | persona
  | ministerioFiscal
  deriving Repr, DecidableEq

/-- Art. 162.1: quien interpone un recurso. -/
structure Solicitante where
  tipo : TipoSolicitante
  /-- Número de firmantes cuando son parlamentarios. -/
  firmantes : Nat := 1
  interesLegitimo : Bool := false
  deriving Repr

/-- Art. 163: situación de un órgano judicial ante una norma. -/
structure Cuestion where
  organoJudicial : Bool
  enProceso : Bool
  normaConRangoDeLey : Bool
  aplicableAlCaso : Bool
  falloDependeDeValidez : Bool
  posibleInconstitucionalidad : Bool
  deriving Repr

/-- Art. 164.1: rasgos de una sentencia que determinan sus efectos. -/
structure Sentencia where
  declaraInconstitucionalidadDeLey : Bool
  soloEstimacionSubjetiva : Bool
  deriving Repr

/-- Arts. 161.1.b, 162.2, 163 y 165: materias remitidas a la ley. -/
inductive MateriaTribunal where
  /-- Art. 161.1.b: casos y formas del amparo. -/
  | casosAmparo
  /-- Art. 162.2: otros legitimados. -/
  | otrosLegitimados
  /-- Art. 163: supuestos, forma y efectos de la cuestión. -/
  | cuestion
  /-- Art. 165: funcionamiento. -/
  | funcionamiento
  /-- Art. 165: estatuto de los miembros. -/
  | estatutoMiembros
  /-- Art. 165: procedimiento. -/
  | procedimiento
  /-- Art. 165: condiciones para el ejercicio de las acciones. -/
  | ejercicioAcciones
  deriving Repr, DecidableEq

end Control

open Control

/-! # Economía y Hacienda -/

/-- Arts. 128–136: reglas de Economía y Hacienda como datos. -/
structure ReglasEconomia where
  /-- Arts. 128–136: reservas de ley y su rango. -/
  reservas : List (MateriaEconomica × TipoLey)
  /-- Art. 128.1. -/
  riquezaSubordinadaInteresGeneral : Bool
  /-- Art. 128.2. -/
  iniciativaPublica : Bool
  /-- Arts. 129.2 y 130. -/
  mandatos : List Mandato
  /-- Art. 131.2: quién elabora los proyectos de planificación. -/
  elaboraPlanificacion : Organo
  /-- Art. 132.1. -/
  principiosDemaniales : List PrincipioDemanial
  /-- Art. 132.2: dominio público estatal «en todo caso». -/
  demanioNecesario : List BienDemanial
  /-- Art. 133.1. -/
  potestadOriginaria : List Administracion
  /-- Art. 133.2. -/
  potestadDerivada : List Administracion
  /-- Art. 133.4. -/
  gastoConformeLeyes : Bool
  /-- Art. 134.1: elaboración. -/
  elaboraPresupuestos : Organo
  /-- Art. 134.1: examen, enmienda y aprobación. -/
  apruebaPresupuestos : Organo
  /-- Art. 134.2: «carácter anual», en meses. -/
  mesesEjercicio : Nat
  /-- Art. 134.2. -/
  contenidoPresupuesto : List ContenidoPresupuesto
  /-- Art. 134.3. -/
  mesesAntelacion : Nat
  /-- Art. 134.4. -/
  prorrogaAutomatica : Bool
  /-- Art. 134.5. -/
  gobiernoPuedeModificarEjercicio : Bool
  /-- Art. 134.6. -/
  conformidadGobierno : Bool
  /-- Art. 134.7. -/
  presupuestoCreaTributos : Bool
  /-- Art. 134.7. -/
  modificacionExigeHabilitacion : Bool
  /-- Art. 135.1. -/
  sujetosEstabilidad : List Administracion
  /-- Art. 135.2, párrafo primero. -/
  sujetosDeficitEstructural : List Administracion
  /-- Art. 135.2: márgenes de la Unión Europea. -/
  deficitSujetoUE : Bool
  /-- Art. 135.2, párrafo segundo. -/
  sujetosEquilibrio : List Administracion
  /-- Art. 135.3, párrafo primero. -/
  sujetosAutorizacionDeuda : List Administracion
  /-- Art. 135.3, párrafo segundo: inclusión en el estado de gastos. -/
  creditosDeudaIncluidos : Bool
  /-- Art. 135.3, párrafo segundo. -/
  prioridadPagoDeuda : Bool
  /-- Art. 135.3, párrafo segundo. -/
  creditosDeudaIntangibles : Bool
  /-- Art. 135.3, párrafo tercero. -/
  deudaLimitadaPorTratado : Bool
  /-- Art. 135.4. -/
  supuestosExcepcionales : List SupuestoExcepcional
  /-- Art. 135.4: supuestos a los que se exigen las dos condiciones.

INTERPRETACIÓN: «que escapen al control del Estado y perjudiquen
considerablemente» califica a los tres supuestos, por ser una excepción a un
límite. Se rechaza que califique solo a las emergencias extraordinarias. -/
  supuestosCualificados : List SupuestoExcepcional
  /-- Art. 135.4. -/
  camaraApreciacion : Camara
  /-- Art. 135.4. -/
  mayoriaApreciacion : Mayoria
  /-- Art. 135.5. -/
  contenidoEstabilidad : List ContenidoEstabilidad
  /-- Art. 135.6. -/
  autonomiasAplicanEstabilidad : Bool
  /-- Art. 136.1: supremo órgano fiscalizador. -/
  fiscalizadorSupremo : Organo
  /-- Art. 136.1. -/
  dependenciaFiscalizador : Organo
  /-- Art. 136.2: periodicidad del informe, en meses. -/
  mesesInforme : Nat
  /-- Art. 136.3. -/
  garantiasCuentas : List GarantiaCuentas
  deriving Repr, DecidableEq

/-- Arts. 128–136: el texto en vigor. -/
def vigenteEconomia : ReglasEconomia where
  reservas :=
    [(.reservaSectorPublico, .ordinaria), (.intervencionEmpresas, .ordinaria),
     (.participacionInteresados, .ordinaria),
     (.planificacion, .ordinaria), (.consejoPlanificacion, .ordinaria),
     (.dominioPublico, .ordinaria), (.determinacionDemanio, .ordinaria),
     (.patrimonio, .ordinaria), (.tributosEstado, .ordinaria),
     (.beneficiosFiscales, .ordinaria), (.deficitMaximo, .organica),
     (.autorizacionDeuda, .ordinaria), (.estabilidad, .organica),
     (.tribunalCuentas, .organica)]
  riquezaSubordinadaInteresGeneral := true
  iniciativaPublica := true
  mandatos := [.participacionEmpresa, .cooperativas, .accesoMediosProduccion,
    .modernizacionSectores, .zonasMontana]
  elaboraPlanificacion := .gobierno
  principiosDemaniales := [.inalienabilidad, .imprescriptibilidad, .inembargabilidad]
  -- INTERPRETACIÓN (art. 132.2): «los recursos naturales de la zona económica y
  -- la plataforma continental» son los recursos de ambas. Se rechaza que la
  -- plataforma misma sea el bien demanial.
  demanioNecesario := [.zonaMaritimoTerrestre, .playas, .marTerritorial,
    .recursosZonaEconomica, .recursosPlataformaContinental]
  potestadOriginaria := [.estado]
  potestadDerivada := [.comunidadAutonoma, .corporacionLocal]
  gastoConformeLeyes := true
  elaboraPresupuestos := .gobierno
  apruebaPresupuestos := .cortes
  mesesEjercicio := 12
  contenidoPresupuesto := [.totalidadGastos, .totalidadIngresos, .importeBeneficiosFiscales]
  mesesAntelacion := 3
  prorrogaAutomatica := true
  gobiernoPuedeModificarEjercicio := true
  conformidadGobierno := true
  presupuestoCreaTributos := false
  modificacionExigeHabilitacion := true
  sujetosEstabilidad := [.estado, .comunidadAutonoma, .corporacionLocal, .otra]
  sujetosDeficitEstructural := [.estado, .comunidadAutonoma]
  deficitSujetoUE := true
  -- INTERPRETACIÓN (art. 135.2): las «Entidades Locales» son las Corporaciones
  -- locales del art. 133.2. Se rechaza tratarlas como categorías distintas.
  sujetosEquilibrio := [.corporacionLocal]
  -- INTERPRETACIÓN (art. 135.3): la autorización por ley se exige solo al Estado
  -- y a las Comunidades Autónomas. Se rechaza extenderla a las Entidades Locales.
  sujetosAutorizacionDeuda := [.estado, .comunidadAutonoma]
  creditosDeudaIncluidos := true
  prioridadPagoDeuda := true
  creditosDeudaIntangibles := true
  deudaLimitadaPorTratado := true
  supuestosExcepcionales := [.catastrofeNatural, .recesionEconomica, .emergenciaExtraordinaria]
  supuestosCualificados := [.catastrofeNatural, .recesionEconomica, .emergenciaExtraordinaria]
  camaraApreciacion := .congreso
  mayoriaApreciacion := .absoluta
  contenidoEstabilidad := [.organosCoordinacion, .distribucionLimites, .supuestosExcepcionales,
    .correccionDesviaciones, .metodologiaDeficit, .responsabilidad]
  autonomiasAplicanEstabilidad := true
  fiscalizadorSupremo := .tribunalCuentas
  dependenciaFiscalizador := .cortes
  mesesInforme := 12
  garantiasCuentas := [.independencia, .inamovilidad, .incompatibilidadesJudiciales]

namespace ReglasEconomia

/-! ## Reservas de ley (arts. 128–136) -/

/-- Arts. 128–136: rango que exige una materia, si la reserva a la ley. -/
def rangoExigido (R : ReglasEconomia) (m : MateriaEconomica) : Option TipoLey :=
  R.reservas.lookup m

/-- Arts. 128–136: la norma puede regular la materia. Sin reserva basta
cualquiera. -/
def normaSuficiente (R : ReglasEconomia) (m : MateriaEconomica) (n : Norma) : Bool :=
  (R.rangoExigido m).all n.satisface

/-- Art. 128.2: reserva al sector público de recursos o servicios.

INTERPRETACIÓN: «especialmente en caso de monopolio» es un ejemplo cualificado.
Se rechaza que el monopolio sea requisito. -/
def reservaValida (R : ReglasEconomia) (n : Norma) (esencial : Bool) : Bool :=
  R.iniciativaPublica && R.normaSuficiente .reservaSectorPublico n && esencial

/-- Art. 128.2: intervención de empresas.

INTERPRETACIÓN: «mediante ley» rige también la intervención. Se rechaza que
«asimismo acordar» permita intervenir sin ley. -/
def intervencionValida (R : ReglasEconomia) (n : Norma) (loExigeInteresGeneral : Bool) : Bool :=
  R.normaSuficiente .intervencionEmpresas n && loExigeInteresGeneral

/-! ## Dominio público (art. 132) -/

/-- Art. 132.1: la ley de dominio público y desafectación se inspira en los
principios demaniales.

INTERPRETACIÓN: «inspirándose» es una directiva para la ley reguladora, no una
regla de validez para cada acto administrativo. Se rechaza inventar una
excepción automática por desafectación que el apartado no formula. -/
def leyDemanialValida (R : ReglasEconomia) (n : Norma)
    (seInspiraEnPrincipios : Bool) : Bool :=
  R.normaSuficiente .dominioPublico n && seInspiraEnPrincipios

/-- Art. 132.2: el bien es de dominio público estatal, por la Constitución o
porque lo determina una ley. -/
def esDemanioEstatal (R : ReglasEconomia) (b : BienDemanial) (loDeterminaLaLey : Bool) : Bool :=
  R.demanioNecesario.contains b || loDeterminaLaLey

/-! ## Potestad tributaria y gasto (art. 133) -/

/-- Art. 133.1–2: una administración puede establecer un tributo, sea por
potestad originaria (mediante ley) o derivada (conforme a la Constitución y las
leyes). -/
def puedeEstablecerTributo (R : ReglasEconomia) (a : Administracion) (n : Norma)
    (conformeConstitucionYLeyes : Bool) : Bool :=
  (R.potestadOriginaria.contains a && R.normaSuficiente .tributosEstado n) ||
  (R.potestadDerivada.contains a && conformeConstitucionYLeyes)

/-- Art. 133.3: beneficio fiscal sobre un tributo del Estado. -/
def beneficioFiscalValido (R : ReglasEconomia) (n : Norma) : Bool :=
  R.normaSuficiente .beneficiosFiscales n

/-- Art. 133.4: contraer obligaciones financieras y gastar. -/
def gastoValido (R : ReglasEconomia) (conformeLeyes : Bool) : Bool :=
  !R.gastoConformeLeyes || conformeLeyes

/-! ## Presupuestos (art. 134) -/

/-- Art. 134.2: el presupuesto incluye todo el contenido obligatorio. -/
def presupuestoCompleto (R : ReglasEconomia) (incluido : List ContenidoPresupuesto) : Bool :=
  R.contenidoPresupuesto.all incluido.contains

/-- Art. 134.3: presentación ante el Congreso con la antelación exigida.

INTERPRETACIÓN: el plazo se cuenta en meses naturales completos antes de que
expiren los presupuestos anteriores. Se rechaza contarlo como noventa días. -/
def presentacionEnPlazo (R : ReglasEconomia) (mesesAntesDeExpirar : Nat) : Bool :=
  R.mesesAntelacion ≤ mesesAntesDeExpirar

/-- Art. 134.4: presupuesto que rige, según se haya aprobado o no el nuevo. -/
def presupuestoEnVigor (R : ReglasEconomia) (nuevoAprobado : Bool) : PresupuestoEnVigor :=
  if nuevoAprobado then .nuevo
  else if R.prorrogaAutomatica then .prorrogado
  else .ninguno

/-- Art. 134.5: proyecto del Gobierno que aumenta gasto o reduce ingresos del
ejercicio ya aprobado.

INTERPRETACIÓN: "Aprobada la Ley de Presupuestos" es un presupuesto del
supuesto. Se rechaza autorizar un proyecto con destino al ejercicio cuando
aún no existe ley presupuestaria aprobada. -/
def proyectoModificativoValido (R : ReglasEconomia) (presupuestoAprobado : Bool) : Bool :=
  R.gobiernoPuedeModificarEjercicio && presupuestoAprobado

/-- Art. 134.6: una proposición o enmienda puede tramitarse.

INTERPRETACIÓN: la conformidad solo se exige a proposiciones y enmiendas. Se
rechaza extenderla a los proyectos del Gobierno (art. 134.5). -/
def tramitable (R : ReglasEconomia) (aumentaCreditos disminuyeIngresos
    conformidad : Bool) : Bool :=
  !(R.conformidadGobierno && (aumentaCreditos || disminuyeIngresos)) || conformidad

/-- Art. 134.7: la Ley de Presupuestos puede hacer esto con un tributo. -/
def leyPresupuestosPuede (R : ReglasEconomia) (accion : AccionTributaria)
    (leySustantivaLoPreve : Bool) : Bool :=
  match accion with
  | .crear => R.presupuestoCreaTributos
  | .modificar => !R.modificacionExigeHabilitacion || leySustantivaLoPreve

/-! ## Estabilidad presupuestaria (art. 135) -/

/-- Art. 135.1: la administración está sujeta a la estabilidad. -/
def sujetaEstabilidad (R : ReglasEconomia) (a : Administracion) : Bool :=
  R.sujetosEstabilidad.contains a

/-- Art. 135.4: la apreciación permite superar los límites. -/
def superacionValida (R : ReglasEconomia) (a : Apreciacion) : Bool :=
  R.supuestosExcepcionales.contains a.supuesto &&
  (!R.supuestosCualificados.contains a.supuesto ||
    (a.escapaControlEstado && a.perjudicaConsiderablemente)) &&
  a.camara == R.camaraApreciacion &&
  a.votacion.miembros == a.miembrosLegales &&
  R.mayoriaApreciacion.adoptada a.votacion

/-- Art. 135.2 y 135.4: déficit admisible. Las cifras son centésimas de punto
del PIB; `limiteLeyOrganica` y `margenUE` no los fija la Constitución.

INTERPRETACIÓN: «equilibrio presupuestario» es déficit cero y admite superávit.
Se rechaza exigir saldo exactamente nulo.

INTERPRETACIÓN: el art. 135.4 permite superar los límites de déficit estructural,
no el equilibrio de las Entidades Locales. Se rechaza que la excepción relaje
también ese equilibrio. -/
def deficitValido (R : ReglasEconomia) (a : Administracion) (deficit limiteLeyOrganica : Nat)
    (margenUE : Option Nat) (apreciacion : Option Apreciacion) : Bool :=
  (!R.sujetosEquilibrio.contains a || deficit == 0) &&
  (!R.sujetosDeficitEstructural.contains a ||
    (decide (deficit ≤ limiteLeyOrganica) &&
      (!R.deficitSujetoUE || margenUE.all (fun m => decide (deficit ≤ m)))) ||
    apreciacion.any R.superacionValida)

/-- Art. 135.3–4: volumen de deuda del conjunto de las administraciones en
relación con el PIB, frente al valor de referencia del Tratado. -/
def deudaValida (R : ReglasEconomia) (ratioDeuda valorReferencia : Nat)
    (apreciacion : Option Apreciacion) : Bool :=
  !R.deudaLimitadaPorTratado || decide (ratioDeuda ≤ valorReferencia) ||
    apreciacion.any R.superacionValida

/-- Art. 135.3: emisión de deuda o contratación de crédito. -/
def emisionValida (R : ReglasEconomia) (a : Administracion) (autorizadaPorLey : Bool) : Bool :=
  !R.sujetosAutorizacionDeuda.contains a || autorizadaPorLey

/-- Art. 135.3: el estado de gastos sirve para el servicio de la deuda.

INTERPRETACIÓN: «se entenderán siempre incluidos» suple la omisión. Se rechaza
que un presupuesto que los omite deje de cubrirlos. -/
def creditoDeudaCubierto (R : ReglasEconomia) (consignado : Bool) : Bool :=
  R.creditosDeudaIncluidos || consignado

/-- Art. 135.3: puede pagarse un crédito dado el servicio de deuda pendiente. -/
def pagoValido (R : ReglasEconomia) (esServicioDeuda deudaExigiblePendiente : Bool) : Bool :=
  !R.prioridadPagoDeuda || esServicioDeuda || !deudaExigiblePendiente

/-- Art. 135.3: puede enmendarse o modificarse un crédito de deuda. -/
def creditoDeudaModificable (R : ReglasEconomia) (ajustadoLeyEmision : Bool) : Bool :=
  !(R.creditosDeudaIntangibles && ajustadoLeyEmision)

/-- Art. 135.5: la ley orgánica tiene el rango y el contenido exigidos. -/
def leyEstabilidadCompleta (R : ReglasEconomia) (n : Norma)
    (regula : List ContenidoEstabilidad) : Bool :=
  R.normaSuficiente .estabilidad n && R.contenidoEstabilidad.all regula.contains

/-- Art. 135.6: disposición autonómica de aplicación de la estabilidad. -/
def disposicionAutonomicaValida (R : ReglasEconomia)
    (conformeEstatuto dentroDeLimites : Bool) : Bool :=
  R.autonomiasAplicanEstabilidad && conformeEstatuto && dentroDeLimites

/-! ## Tribunal de Cuentas (art. 136) -/

/-- Art. 136.2: informe anual a las Cortes, que comunica las infracciones
apreciadas.

INTERPRETACIÓN: la periodicidad anual exige que no transcurran más de doce
meses entre informes. Se rechaza contar solo que se emita un informe en algún
momento de cada año natural sin límite entre fechas. -/
def informeValido (R : ReglasEconomia) (mesesDesdeAnterior : Nat)
    (apreciaInfracciones lasComunica : Bool) : Bool :=
  decide (mesesDesdeAnterior ≤ R.mesesInforme) && (!apreciaInfracciones || lasComunica)

/-- Arts. 135.1–2 y 136: invariante de coherencia interna. -/
def coherente (R : ReglasEconomia) : Bool :=
  R.sujetosDeficitEstructural.all R.sujetaEstabilidad &&
  R.sujetosEquilibrio.all R.sujetaEstabilidad &&
  R.supuestosCualificados.all R.supuestosExcepcionales.contains

end ReglasEconomia

/-! # Tribunal Constitucional -/

/-- Arts. 159–165: reglas del Tribunal Constitucional como datos. -/
structure ReglasTribunalConstitucional where
  /-- Art. 159.1: número de miembros. -/
  miembros : Nat
  /-- Art. 159.1. -/
  nombra : Organo
  /-- Art. 159.1. -/
  cuotas : List Cuota
  /-- Art. 159.1.

INTERPRETACIÓN: el texto no fija plazo para las propuestas; `none` lo refleja.
Se rechaza importar un plazo de la ley orgánica. -/
  diasPlazoPropuesta : Option Nat
  /-- Art. 159.2. -/
  profesiones : List Profesion
  /-- Art. 159.2: «más de» estos años de ejercicio. -/
  ejercicioMinimo : Nat
  /-- Art. 159.2. -/
  exigeCompetenciaReconocida : Bool
  /-- Art. 159.3: duración del mandato, en años. -/
  duracionMandato : Nat
  /-- Art. 159.3: años entre renovaciones. -/
  intervaloRenovacion : Nat
  /-- Art. 159.3: «por terceras partes». -/
  partesRenovacion : Nat
  /-- Art. 159.3: mandatos adicionales permitidos.

INTERPRETACIÓN: el art. 159.3 no prohíbe la reelección; `none` es ausencia de
límite constitucional. Se rechaza leer «un período de nueve años» como mandato
único. -/
  reeleccionesMiembro : Option Nat
  /-- Art. 159.4, párrafo primero. -/
  incompatibilidades : List Cargo
  /-- Art. 159.4, párrafo segundo. -/
  incompatibilidadesJudiciales : Bool
  /-- Art. 159.5. -/
  independientes : Bool
  /-- Art. 159.5. -/
  inamovibles : Bool
  /-- Art. 160. -/
  proponePresidente : Organo
  /-- Art. 160: en años. -/
  duracionPresidencia : Nat
  /-- Art. 160: reelecciones permitidas.

INTERPRETACIÓN: el art. 160 guarda silencio; `none` es ausencia de límite
constitucional. Se rechaza importar la reelección única de la ley orgánica. -/
  reeleccionesPresidente : Option Nat
  /-- Art. 160: mandato de un Vicepresidente, en años.

INTERPRETACIÓN: la Constitución no prevé Vicepresidente; `none` lo refleja. Se
rechaza tratar el cargo de la ley orgánica como regla constitucional. -/
  duracionVicepresidencia : Option Nat
  /-- Art. 161.1. -/
  competencias : List Competencia
  /-- Art. 161.1.a: la declaración afecta a la jurisprudencia interpretativa. -/
  inconstitucionalidadAfectaJurisprudencia : Bool
  /-- Art. 161.1.a. -/
  sentenciasPreviasConservanCosaJuzgada : Bool
  /-- Arts. 161.1.b y 53.2: artículos amparables. -/
  articulosAmparo : List Nat
  /-- Art. 53.2: objeción de conciencia del art. 30. -/
  amparoObjecionConciencia : Bool
  /-- Art. 161.2. -/
  impugnaDisposicionesAutonomicas : Organo
  /-- Art. 161.2. -/
  impugnacionSuspende : Bool
  /-- Art. 161.2. -/
  mesesResolverSuspension : Nat
  /-- Art. 162.1.a. -/
  legitimadosInconstitucionalidad : List TipoSolicitante
  /-- Art. 162.1.a. -/
  minimoDiputados : Nat
  /-- Art. 162.1.a. -/
  minimoSenadores : Nat
  /-- Art. 162.1.b. -/
  legitimadosAmparo : List TipoSolicitante
  /-- Art. 163. -/
  cuestionSuspensiva : Bool
  /-- Art. 164.1. -/
  publicaVotosParticulares : Bool
  /-- Art. 164.1: días desde la publicación hasta la cosa juzgada. -/
  diasHastaCosaJuzgada : Nat
  /-- Art. 164.1. -/
  cabeRecurso : Bool
  /-- Art. 164.2. -/
  subsisteParteNoAfectada : Bool
  /-- Arts. 161.1.b, 162.2, 163 y 165. -/
  reservas : List (MateriaTribunal × TipoLey)
  deriving Repr, DecidableEq

/-- Arts. 159–165: el texto en vigor. -/
def vigenteTribunalConstitucional : ReglasTribunalConstitucional where
  miembros := 12
  nombra := .rey
  cuotas :=
    [⟨.congreso, 4, some (.fraccion 3 5)⟩, ⟨.senado, 4, some (.fraccion 3 5)⟩,
     ⟨.gobierno, 2, none⟩, ⟨.consejoPoderJudicial, 2, none⟩]
  diasPlazoPropuesta := none
  -- INTERPRETACIÓN (art. 159.2): la competencia reconocida y los quince años se
  -- exigen a las cinco profesiones. Se rechaza que solo califiquen a Abogados.
  profesiones := [.magistrado, .fiscal, .profesorUniversidad, .funcionarioPublico, .abogado]
  ejercicioMinimo := 15
  exigeCompetenciaReconocida := true
  duracionMandato := 9
  intervaloRenovacion := 3
  partesRenovacion := 3
  reeleccionesMiembro := none
  -- INTERPRETACIÓN (art. 159.4): se incompatibiliza el ejercicio de la carrera
  -- judicial o fiscal, no la pertenencia a ella en excedencia.
  incompatibilidades :=
    [.mandatoRepresentativo, .cargoPolitico, .cargoAdministrativo,
     .direccionPartidoOSindicato, .empleoPartidoOSindicato, .ejercicioCarreraJudicial,
     .ejercicioCarreraFiscal, .actividadProfesional, .actividadMercantil]
  incompatibilidadesJudiciales := true
  independientes := true
  inamovibles := true
  proponePresidente := .tribunalConstitucionalPleno
  duracionPresidencia := 3
  reeleccionesPresidente := none
  duracionVicepresidencia := none
  competencias :=
    [.recursoInconstitucionalidad, .recursoAmparo, .conflictoEstadoAutonomia,
     .conflictoEntreAutonomias, .atribuidaPorConstitucion, .atribuidaPorLeyOrganica]
  inconstitucionalidadAfectaJurisprudencia := true
  sentenciasPreviasConservanCosaJuzgada := true
  articulosAmparo := [14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29]
  amparoObjecionConciencia := true
  impugnaDisposicionesAutonomicas := .gobierno
  impugnacionSuspende := true
  mesesResolverSuspension := 5
  -- INTERPRETACIÓN (art. 162.1.a): «en su caso, las Asambleas» significa cuando
  -- la Comunidad tenga Asamblea. Se rechaza que dependa de habilitación legal.
  legitimadosInconstitucionalidad :=
    [.presidenteGobierno, .defensorPueblo, .diputados, .senadores,
     .ejecutivoAutonomico, .asambleaAutonomica]
  minimoDiputados := 50
  minimoSenadores := 50
  legitimadosAmparo := [.persona, .defensorPueblo, .ministerioFiscal]
  cuestionSuspensiva := false
  publicaVotosParticulares := true
  diasHastaCosaJuzgada := 1
  cabeRecurso := false
  subsisteParteNoAfectada := true
  reservas :=
    [(.casosAmparo, .ordinaria), (.otrosLegitimados, .organica), (.cuestion, .ordinaria),
     (.funcionamiento, .organica), (.estatutoMiembros, .organica),
     (.procedimiento, .organica), (.ejercicioAcciones, .organica)]

namespace ReglasTribunalConstitucional

/-! ## Composición y estatuto (art. 159) -/

/-- Art. 159.1: cupo de un órgano proponente. -/
def cuota (R : ReglasTribunalConstitucional) (o : Organo) : Option Cuota :=
  R.cuotas.find? (·.proponente == o)

/-- Art. 159.1: puestos que propone un órgano. -/
def puestos (R : ReglasTribunalConstitucional) (o : Organo) : Nat :=
  (R.cuota o).elim 0 (·.puestos)

/-- Art. 159.1: un órgano adopta válidamente su propuesta. `miembrosCamara`
es la composición legal de esa Cámara en la fecha y liga el recuento con el
"de sus miembros" literal. La votación se ignora donde no hay mayoría exigida. -/
def propuestaValida (R : ReglasTribunalConstitucional) (o : Organo)
    (miembrosCamara : Nat) (votacion : Votacion) : Bool :=
  votacion.miembros == miembrosCamara &&
    (R.cuota o).any (fun c => c.mayoria.all (·.adoptada votacion))

/-- Art. 159.2: el candidato reúne las condiciones.

INTERPRETACIÓN: «más de quince años» es estricto y se mide en meses. Se rechaza
que basten quince años justos. -/
def candidatoValido (R : ReglasTribunalConstitucional) (c : Candidato) : Bool :=
  R.profesiones.contains c.profesion &&
  decide (12 * R.ejercicioMinimo < c.mesesEjercicio) &&
  (!R.exigeCompetenciaReconocida || c.juristaReconocido)

/-- Art. 159.3: puestos que se cubren en cada renovación. -/
def puestosPorRenovacion (R : ReglasTribunalConstitucional) : Nat :=
  R.miembros / R.partesRenovacion

/-- Art. 159.3: tercio que toca en la renovación número `k`. -/
def parteRenovada (R : ReglasTribunalConstitucional) (k : Nat) : Nat :=
  k % R.partesRenovacion

/-- Art. 159.3: año, desde la constitución, de la renovación número `k`. -/
def anoRenovacion (R : ReglasTribunalConstitucional) (k : Nat) : Nat :=
  k * R.intervaloRenovacion

/-- Art. 159.4: la situación es compatible con la condición de miembro.
`vetadaAJueces` recoge el régimen judicial del párrafo segundo.

INTERPRETACIÓN: ese régimen es el que fija la ley (art. 127.2). La mera
afiliación no está en la enumeración, y se rechaza importar por esta vía la
prohibición de afiliación del art. 127.1. -/
def compatible (R : ReglasTribunalConstitucional) (c : Cargo) (vetadaAJueces : Bool) : Bool :=
  !R.incompatibilidades.contains c && !(R.incompatibilidadesJudiciales && vetadaAJueces)

/-- Art. 159.5: cese durante el mandato.

INTERPRETACIÓN: la inamovilidad excluye el cese discrecional; las causas
tasadas del estatuto (art. 165) sí caben. Se rechaza que excluya todo cese. -/
def ceseValido (R : ReglasTribunalConstitucional) (causaLegal : Bool) : Bool :=
  !R.inamovibles || causaLegal

/-- Art. 159.5: un miembro puede recibir instrucciones. -/
def instruccionValida (R : ReglasTribunalConstitucional) : Bool :=
  !R.independientes

/-! ## Presidencia (art. 160) -/

/-- Art. 160: nombramiento del Presidente. -/
def presidenteValido (R : ReglasTribunalConstitucional) (esMiembro : Bool) (propone : Organo)
    (mandatosPrevios : Nat) : Bool :=
  esMiembro && propone == R.proponePresidente &&
  R.reeleccionesPresidente.all (fun n => decide (mandatosPrevios ≤ n))

/-! ## Competencia y legitimación (arts. 161 y 162) -/

/-- Art. 161.1: el Tribunal es competente. -/
def competente (R : ReglasTribunalConstitucional) (c : Competencia) : Bool :=
  R.competencias.contains c

/-- Arts. 161.1.b y 53.2: el derecho del artículo tiene amparo constitucional.

INTERPRETACIÓN: del art. 30 solo se ampara la objeción de conciencia. Se
rechaza amparar el artículo entero. -/
def amparable (R : ReglasTribunalConstitucional) (articulo : Nat)
    (objecionConciencia : Bool) : Bool :=
  R.articulosAmparo.contains articulo ||
  (R.amparoObjecionConciencia && articulo == 30 && objecionConciencia)

/-- Art. 161.2: suspensión producida por la impugnación del órgano competente.
`decision` es `some true` si se ratifica y `some false` si se levanta. Si no
hay decisión, exige estar todavía dentro del plazo para decidir.

INTERPRETACIÓN: el vencimiento sin resolución se marca como situación inválida,
no como levantamiento automático. Se rechaza tanto la suspensión por un tercero
como convertir el silencio del art. 161.2 en caducidad automática. -/
def suspendida (R : ReglasTribunalConstitucional) (impugnante : Organo)
    (meses : Nat) (decision : Option Bool) : Bool :=
  R.impugnacionSuspende && impugnante == R.impugnaDisposicionesAutonomicas &&
    meses ≤ R.mesesResolverSuspension && decision.getD true

/-- Art. 161.2: el Tribunal ratifica o levanta dentro de plazo. -/
def resueltaEnPlazo (R : ReglasTribunalConstitucional) (meses : Nat) : Bool :=
  meses ≤ R.mesesResolverSuspension

/-- Art. 162.1.a: legitimación para el recurso de inconstitucionalidad.

INTERPRETACIÓN: «50 Diputados, 50 Senadores» son al menos cincuenta de una misma
Cámara. Se rechaza sumar diputados y senadores, o exigir cincuenta exactos. -/
def legitimadoInconstitucionalidad (R : ReglasTribunalConstitucional) (s : Solicitante) : Bool :=
  R.legitimadosInconstitucionalidad.contains s.tipo &&
  (s.tipo != .diputados || decide (R.minimoDiputados ≤ s.firmantes)) &&
  (s.tipo != .senadores || decide (R.minimoSenadores ≤ s.firmantes))

/-- Art. 162.1.b: legitimación para el recurso de amparo.

INTERPRETACIÓN: el interés legítimo se exige a las personas, no al Defensor del
Pueblo ni al Ministerio Fiscal. -/
def legitimadoAmparo (R : ReglasTribunalConstitucional) (s : Solicitante) : Bool :=
  R.legitimadosAmparo.contains s.tipo && (s.tipo != .persona || s.interesLegitimo)

/-! ## Cuestión, sentencias y ley orgánica (arts. 163–165) -/

/-- Art. 163: el órgano judicial ha de plantear la cuestión. -/
def debePlantearCuestion (_R : ReglasTribunalConstitucional) (c : Cuestion) : Bool :=
  c.organoJudicial && c.enProceso && c.normaConRangoDeLey && c.aplicableAlCaso &&
  c.falloDependeDeValidez && c.posibleInconstitucionalidad

/-- Art. 163: plantear la cuestión suspende la norma.

INTERPRETACIÓN: «en ningún caso serán suspensivos» se refiere a la vigencia de
la norma cuestionada. Se rechaza que impida suspender el fallo del proceso
mientras resuelve el Tribunal. -/
def cuestionSuspendeNorma (R : ReglasTribunalConstitucional) : Bool :=
  R.cuestionSuspensiva

/-- Art. 164.1: en el día `dia` la sentencia ya tiene valor de cosa juzgada. -/
def esCosaJuzgada (R : ReglasTribunalConstitucional) (diaPublicacion dia : Nat) : Bool :=
  diaPublicacion + R.diasHastaCosaJuzgada ≤ dia

/-- Art. 164.1: plenos efectos frente a todos.

INTERPRETACIÓN: son dos grupos alternativos; una declaración de
inconstitucionalidad vale frente a todos aunque además estime un derecho. -/
def frenteATodos (_R : ReglasTribunalConstitucional) (s : Sentencia) : Bool :=
  s.declaraInconstitucionalidadDeLey || !s.soloEstimacionSubjetiva

/-- Art. 164.2: vigencia de un precepto tras la sentencia. `disposicionFallo`
es lo que el fallo ordene sobre la parte no afectada, si ordena algo. -/
def subsiste (R : ReglasTribunalConstitucional) (afectado : Bool)
    (disposicionFallo : Option Bool) : Bool :=
  !afectado && disposicionFallo.getD R.subsisteParteNoAfectada

/-- Arts. 161.1.b, 162.2, 163 y 165: la norma puede regular la materia. -/
def normaSuficiente (R : ReglasTribunalConstitucional) (m : MateriaTribunal) (n : Norma) : Bool :=
  (R.reservas.lookup m).all n.satisface

/-- Art. 159.1 y 159.3: invariante de coherencia. Los cupos suman el total, el
total se divide en partes iguales y el mandato cubre un ciclo de renovaciones. -/
def coherente (R : ReglasTribunalConstitucional) : Bool :=
  (R.cuotas.map (·.puestos)).sum == R.miembros &&
  R.partesRenovacion != 0 &&
  R.miembros % R.partesRenovacion == 0 &&
  R.duracionMandato == R.partesRenovacion * R.intervaloRenovacion

end ReglasTribunalConstitucional

/-! # Consecuencias: Economía y Hacienda -/

namespace Control

open ReglasEconomia

/-- Arts. 135.1–4: el texto en vigor es coherente. -/
theorem economia_coherente : vigenteEconomia.coherente = true := by decide

/-- Arts. 128–136: bajo cualquier regla, una norma sin rango de ley no satisface
una materia reservada. -/
theorem reserva_excluye_reglamento (R : ReglasEconomia) (m : MateriaEconomica) (t : TipoLey)
    (h : R.rangoExigido m = some t) : R.normaSuficiente m .sinRangoDeLey = false := by
  simp [normaSuficiente, h, Norma.satisface]

/-- Art. 135.2 y 135.5: la ley ordinaria no puede fijar el déficit máximo ni
desarrollar la estabilidad. -/
theorem estabilidad_exige_organica :
    vigenteEconomia.normaSuficiente .deficitMaximo (.ley .ordinaria) = false ∧
    vigenteEconomia.normaSuficiente .estabilidad (.ley .ordinaria) = false := by decide

/-- Art. 133.1: sin apoyarse en la potestad derivada, solo el Estado establece
tributos. -/
theorem potestad_originaria_estatal (a : Administracion) (n : Norma)
    (h : vigenteEconomia.puedeEstablecerTributo a n false = true) : a = .estado := by
  cases a <;> first | rfl | simp [puedeEstablecerTributo, vigenteEconomia] at h

/-- Art. 132.2: ninguna ley es necesaria para el demanio «en todo caso». -/
theorem demanio_necesario (b : BienDemanial) (h : b ≠ .otro) :
    vigenteEconomia.esDemanioEstatal b false = true := by
  cases b <;> first | decide | exact absurd rfl h

/-- Art. 134.4: con prórroga automática nunca falta presupuesto. -/
theorem siempre_hay_presupuesto (R : ReglasEconomia) (h : R.prorrogaAutomatica = true)
    (aprobado : Bool) : R.presupuestoEnVigor aprobado ≠ .ninguno := by
  cases aprobado <;> simp [presupuestoEnVigor, h]

/-- Art. 134.7: la Ley de Presupuestos no crea tributos, aunque otra ley lo
prevea. -/
theorem presupuesto_no_crea_tributos (preve : Bool) :
    vigenteEconomia.leyPresupuestosPuede .crear preve = false := rfl

/-- Art. 134.6. -/
theorem sin_conformidad_no_hay_mas_gasto (disminuye : Bool) :
    vigenteEconomia.tramitable true disminuye false = false := by
  cases disminuye <;> rfl

/-- Art. 135.2: sin apreciación excepcional, el exceso sobre el límite de la ley
orgánica no es admisible, bajo cualquier regla que sujete a la administración. -/
theorem exceso_sin_apreciacion (R : ReglasEconomia) (a : Administracion) (d limite : Nat)
    (margen : Option Nat) (ha : R.sujetosDeficitEstructural.contains a = true)
    (hd : limite < d) : R.deficitValido a d limite margen none = false := by
  have h : ¬ d ≤ limite := by omega
  unfold deficitValido
  rw [ha]
  simp [h]

/-- Art. 135.4: superar un límite exige mayoría absoluta del Congreso. -/
theorem superacion_exige_congreso (a : Apreciacion)
    (h : vigenteEconomia.superacionValida a = true) :
    a.camara = .congreso ∧ a.votacion.mayoriaAbsoluta := by
  simp only [superacionValida, Mayoria.adoptada, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨_, hc⟩, _⟩, _, hm⟩ := h
  exact ⟨hc, of_decide_eq_true hm⟩

/-- Art. 135.2 y 135.4: ninguna apreciación permite déficit a una Entidad
Local. -/
theorem local_sin_deficit (d limite : Nat) (margen : Option Nat) (ap : Option Apreciacion)
    (hd : d ≠ 0) :
    vigenteEconomia.deficitValido .corporacionLocal d limite margen ap = false := by
  simp [deficitValido, vigenteEconomia, hd]

/-- Art. 135.4: bastan 176 de 350; 175 no. -/
example :
    vigenteEconomia.superacionValida
      ⟨.recesionEconomica, true, true, .congreso, 350,
        { miembros := 350, aFavor := 176 }⟩ = true ∧
    vigenteEconomia.superacionValida
      ⟨.recesionEconomica, true, true, .congreso, 350,
        { miembros := 350, aFavor := 175 }⟩ = false := by
  decide

/-- Una enmienda que suprime la prórroga deja ejercicios sin presupuesto. -/
example :
    ({ vigenteEconomia with prorrogaAutomatica := false }).presupuestoEnVigor false =
      .ninguno := rfl

/-! # Consecuencias: Tribunal Constitucional -/

open ReglasTribunalConstitucional

/-- Art. 159.1 y 159.3: el texto en vigor es coherente. -/
theorem tribunal_coherente : vigenteTribunalConstitucional.coherente = true := by decide

/-- Art. 159.1 y disposición transitoria novena: cada procedencia electiva
(Congreso, Senado, y Gobierno con Consejo) llena exactamente un tercio. -/
theorem procedencias_en_tercios :
    let R := vigenteTribunalConstitucional
    R.puestos .congreso = R.puestosPorRenovacion ∧
    R.puestos .senado = R.puestosPorRenovacion ∧
    R.puestos .gobierno + R.puestos .consejoPoderJudicial = R.puestosPorRenovacion := by
  decide

/-- Art. 159.3: con un calendario coherente, el mismo tercio vuelve a renovarse
justo al acabar su mandato. -/
theorem renovacion_al_expirar (R : ReglasTribunalConstitucional)
    (h : R.duracionMandato = R.partesRenovacion * R.intervaloRenovacion) (k : Nat) :
    R.parteRenovada (k + R.partesRenovacion) = R.parteRenovada k ∧
    R.anoRenovacion (k + R.partesRenovacion) = R.anoRenovacion k + R.duracionMandato := by
  refine ⟨Nat.add_mod_right _ _, ?_⟩
  simp only [anoRenovacion, h, Nat.add_mul]

/-- Art. 159.1: las propuestas de las Cámaras exigen 210 de 350. -/
example :
    vigenteTribunalConstitucional.propuestaValida .congreso 350
      { miembros := 350, aFavor := 210 } = true ∧
    vigenteTribunalConstitucional.propuestaValida .congreso 350
      { miembros := 350, aFavor := 209 } = false := by decide

/-- Art. 159.2: quince años justos no bastan. -/
example :
    vigenteTribunalConstitucional.candidatoValido ⟨.abogado, 180, true⟩ = false ∧
    vigenteTribunalConstitucional.candidatoValido ⟨.abogado, 181, true⟩ = true := by decide

/-- Arts. 53.2 y 161.1.b: el art. 14 y la objeción de conciencia tienen amparo;
el art. 31 no. -/
example :
    vigenteTribunalConstitucional.amparable 14 false = true ∧
    vigenteTribunalConstitucional.amparable 30 true = true ∧
    vigenteTribunalConstitucional.amparable 30 false = false ∧
    vigenteTribunalConstitucional.amparable 31 false = false := by decide

/-- Art. 162.1.a: 49 diputados no están legitimados. -/
example :
    vigenteTribunalConstitucional.legitimadoInconstitucionalidad
      { tipo := .diputados, firmantes := 49 } = false ∧
    vigenteTribunalConstitucional.legitimadoInconstitucionalidad
      { tipo := .diputados, firmantes := 50 } = true := by decide

/-- Art. 164.1: toda declaración de inconstitucionalidad de una ley vale frente
a todos, con cualesquiera reglas. -/
theorem inconstitucionalidad_frente_a_todos (R : ReglasTribunalConstitucional) (s : Sentencia)
    (h : s.declaraInconstitucionalidadDeLey = true) : R.frenteATodos s = true := by
  simp [frenteATodos, h]

/-- Art. 164.1: la cosa juzgada empieza el día siguiente a la publicación. -/
theorem cosa_juzgada_dia_siguiente (d : Nat) :
    vigenteTribunalConstitucional.esCosaJuzgada d d = false ∧
    vigenteTribunalConstitucional.esCosaJuzgada d (d + 1) = true := by
  exact ⟨decide_eq_false (show ¬ d + 1 ≤ d by omega),
    decide_eq_true (show d + 1 ≤ d + 1 by omega)⟩

/-- Art. 164.2: si el fallo calla, subsiste la parte no afectada. -/
theorem parte_no_afectada_subsiste :
    vigenteTribunalConstitucional.subsiste false none = true := rfl

end Control

end CE78
