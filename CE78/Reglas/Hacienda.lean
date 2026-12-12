import CE78.Constitucion
import CE78.Texto

/-!
# Título VII. Economía y Hacienda (arts. 128 a 136)

La antelación presupuestaria y la mayoría para superar los límites fiscales
se consultan en la Constitución que se evalúa. Los márgenes europeos y los
máximos fijados por ley orgánica se reciben como datos externos.
-/

namespace CE78.Reglas.Hacienda

open CE78 CE78.Texto

/-! ## Intervención económica y reservas de ley -/

/-- Arts. 131.2, 134.1, 134.3 y 136.1 y 2. Órganos del procedimiento
presupuestario, la planificación y la fiscalización. -/
inductive Organo where
  | gobierno | cortesGenerales | congreso | tribunalDeCuentas
  deriving Repr, DecidableEq

/-- Arts. 129.1, 131.1 y 2, 132.1 y 3, 133.3, 135.2 y 5 y 136.4.
Materias cuya regulación se encomienda a la ley. -/
inductive Materia where
  | participacionSeguridadSocial | participacionOrganismosDeBienestar
  | planificacionEstatal | composicionYFuncionesConsejo
  | regimenYDesafectacion | patrimonioDelEstado | patrimonioNacional
  | beneficioFiscalEstatal
  | maximoDeficitEstructuralSobrePib
  | principiosEstabilidad | participacionOrganosCoordinacion
  | distribucionLimitesDeficitYDeuda | supuestosExcepcionales | formaYPlazoCorreccion
  | metodologiaYProcedimientoDeficit | responsabilidadPorIncumplimiento
  | composicionOrganizacionYFuncionesTribunal
  deriving Repr, DecidableEq

/-- Arts. 129.1, 131.1 y 2, 132.1 y 3, 133.3, 135.2 y 5 y 136.4.
La reserva de ley solo exige carácter orgánico donde se especifica. -/
inductive Reserva where
  | ley | leyOrganica
  deriving Repr, DecidableEq

/-- Arts. 129.1, 131.1 y 2, 132.1 y 3, 133.3, 135.2, 135.5.a a c y 136.4.
Rango exigido para cada materia, incluidos los contenidos mínimos del
desarrollo de la estabilidad presupuestaria. -/
def reservaDeLey : Materia → Reserva
  | .participacionSeguridadSocial | .participacionOrganismosDeBienestar
  | .planificacionEstatal | .composicionYFuncionesConsejo
  | .regimenYDesafectacion | .patrimonioDelEstado | .patrimonioNacional
  | .beneficioFiscalEstatal => .ley
  | .maximoDeficitEstructuralSobrePib
  | .principiosEstabilidad | .participacionOrganosCoordinacion
  | .distribucionLimitesDeficitYDeuda | .supuestosExcepcionales | .formaYPlazoCorreccion
  | .metodologiaYProcedimientoDeficit | .responsabilidadPorIncumplimiento
  | .composicionOrganizacionYFuncionesTribunal => .leyOrganica

/-- Art. 128.2. Formas de iniciativa e intervención pública en la economía. -/
inductive MedidaEconomica where
  | iniciativaPublica
  | reservaRecursoOServicio (esencial : Bool)
  | intervencionEmpresa (exigidaPorInteresGeneral : Bool)
  deriving Repr, DecidableEq

/-- Art. 128.2. Condiciones de la habilitación del sector público.

INTERPRETACIÓN: la mención especial del monopolio no lo convierte en
requisito de la reserva de recursos o servicios esenciales.

INTERPRETACIÓN: la exigencia de ley alcanza también a la intervención de
empresas. No basta por sí sola la exigencia del interés general. -/
def medidaHabilitada (porLey : Bool) : MedidaEconomica → Bool
  | .iniciativaPublica => true
  | .reservaRecursoOServicio esencial => porLey && esencial
  | .intervencionEmpresa interesGeneral => porLey && interesGeneral

/-- Art. 131.2. Elaboración del proyecto con las previsiones autonómicas y
el asesoramiento y colaboración de sindicatos y demás organizaciones
profesionales, empresariales y económicas, con un Consejo a tal fin. -/
abbrev proyectoPlanificacion (autor : Organo)
    (conPrevisionesAutonomicas conAsesoramientoYColaboracion consejoConstituido : Bool) : Prop :=
  autor = .gobierno ∧ conPrevisionesAutonomicas ∧ conAsesoramientoYColaboracion ∧
    consejoConstituido

/-! ## Bienes y tributos -/

/-- Art. 132.2. Bienes estatales de dominio público.

INTERPRETACIÓN: «recursos naturales» se aplica tanto a la zona económica
como a la plataforma continental. No se incluye toda la plataforma como
categoría separada. -/
inductive BienDominioPublicoEstatal where
  | zonaMaritimoTerrestre | playa | marTerritorial
  | recursosZonaEconomica | recursosPlataformaContinental
  | determinadoPorLey
  deriving Repr, DecidableEq

/-- Art. 132.1 y 2. Bienes a cuyo régimen se aplican los tres principios. -/
inductive BienProtegido where
  | estatal (bien : BienDominioPublicoEstatal)
  | otroDominioPublico
  | comunal
  deriving Repr, DecidableEq

/-- Art. 132.1. Principios que inspiran la regulación legal de estos bienes. -/
inductive PrincipioPatrimonial where
  | inalienabilidad | imprescriptibilidad | inembargabilidad
  deriving Repr, DecidableEq

/-- Art. 132.1. La ley debe inspirarse en los mismos principios para los
bienes de dominio público y los comunales. -/
def principiosPatrimoniales (_ : BienProtegido) : List PrincipioPatrimonial :=
  [.inalienabilidad, .imprescriptibilidad, .inembargabilidad]

/-- Arts. 133.1 y 2 y 135.2 y 3. Ámbitos de la Hacienda pública. -/
inductive Administracion where
  | estado | comunidadAutonoma | local
  deriving Repr, DecidableEq

/-- Art. 133.1. Ejercicio de la potestad originaria para establecer tributos. -/
abbrev potestadOriginaria (titular : Administracion) (medianteLey : Bool) : Prop :=
  titular = .estado ∧ medianteLey

/-- Art. 133.2. Habilitación de las comunidades autónomas y corporaciones
locales para establecer y exigir tributos. -/
abbrev potestadTerritorial (titular : Administracion)
    (conformeConstitucion conformeLeyes : Bool) : Prop :=
  (titular = .comunidadAutonoma ∨ titular = .local) ∧ conformeConstitucion ∧ conformeLeyes

/-- Art. 133.4. Legalidad de las obligaciones financieras y del gasto de
una administración pública. -/
abbrev actividadFinancieraLegal (obligacionesConformes gastosConformes : Bool) : Prop :=
  obligacionesConformes ∧ gastosConformes

/-! ## Presupuestos Generales del Estado -/

/-- Art. 134.1 y 3. Actuaciones sobre los Presupuestos. -/
inductive TramitePresupuestario where
  | elaboracion | presentacion | examen | enmienda | aprobacion
  deriving Repr, DecidableEq

/-- Art. 134.1 y 3. Órgano competente en cada trámite. -/
def competente : TramitePresupuestario → Organo
  | .elaboracion | .presentacion => .gobierno
  | .examen | .enmienda | .aprobacion => .cortesGenerales

/-- Art. 134.2. Anualidad, totalidad de gastos e ingresos del sector público
estatal y consignación del importe de los beneficios fiscales estatales. -/
abbrev contenidoPresupuestos (duracionAnios : Nat)
    (todosLosGastos todosLosIngresos importeBeneficiosConsignado : Bool) : Prop :=
  duracionAnios = 1 ∧ todosLosGastos ∧ todosLosIngresos ∧ importeBeneficiosConsignado

/-- Art. 134.3. Plazo inclusivo de presentación, en meses desde un origen común.

INTERPRETACIÓN: la expiración del presupuesto anterior coincide con el
inicio del ejercicio siguiente. Se compara esa frontera en meses, sin
redondear las fechas a días ni descontar un mes por el cambio de ejercicio. -/
abbrev enPlazo (c : Constitucion) (presentacion inicio : Nat) : Prop :=
  presentacion + c.hacienda.presupuestosAntelacionMeses ≤ inicio

/-- Art. 134.3. El Gobierno presenta los Presupuestos ante el Congreso. -/
abbrev presentacionValida (c : Constitucion) (autor destinatario : Organo)
    (presentacion inicio : Nat) : Prop :=
  autor = competente .presentacion ∧ destinatario = .congreso ∧ enPlazo c presentacion inicio

/-- Art. 134.3. Antelación mínima vigente en meses. -/
theorem antelacion_vigente : vigente.hacienda.presupuestosAntelacionMeses = 3 := by decide

/-- Art. 134.3. El último mes admisible es el de inicio menos la antelación.
Si no caben esos meses desde el origen, ni siquiera el mes cero es admisible. -/
theorem fecha_limite (c : Constitucion) (presentacion inicio : Nat) :
    enPlazo c presentacion inicio ↔
      c.hacienda.presupuestosAntelacionMeses ≤ inicio ∧
      presentacion ≤ inicio - c.hacienda.presupuestosAntelacionMeses := by
  unfold enPlazo
  omega

/-- Art. 134.3. Una presentación en plazo deja al menos tres meses para la
tramitación y precede estrictamente al inicio del ejercicio. -/
theorem margen_antes_del_ejercicio {presentacion inicio : Nat}
    (h : enPlazo vigente presentacion inicio) :
    presentacion < inicio ∧ 3 ≤ inicio - presentacion := by
  unfold enPlazo at h
  rw [antelacion_vigente] at h
  omega

/-- Art. 134.4. Al comenzar cada día del ejercicio, el presupuesto anterior
sigue prorrogado si aún no se han aprobado los nuevos Presupuestos.

INTERPRETACIÓN: se consulta el comienzo del día, antes de las aprobaciones
de ese día. La aprobación durante el primer día no evita la prórroga
inicial, que termina en el momento de la aprobación. -/
def prorrogaAutomatica (inicio dia : Nat) (aprobacion : Option Nat) : Bool :=
  inicio ≤ dia && !aprobacion.any (· < dia)

/-- Art. 134.4. Sin aprobación, la prórroga cubre todo día del ejercicio. -/
theorem prorroga_sin_aprobacion {inicio dia : Nat} (h : inicio ≤ dia) :
    prorrogaAutomatica inicio dia none = true := by
  simp [prorrogaAutomatica, h]

/-- Art. 134.4. Una vez aprobados los nuevos Presupuestos, cesa la prórroga. -/
theorem fin_prorroga {inicio dia aprobacion : Nat} (h : aprobacion < dia) :
    prorrogaAutomatica inicio dia (some aprobacion) = false := by
  simp [prorrogaAutomatica, h]

/-- Art. 134.5. Habilitación del Gobierno para presentar proyectos de ley
con aumento de gasto o disminución de ingresos en el mismo ejercicio. -/
abbrev proyectoConImpacto (autor : Organo)
    (aprobados mismoEjercicio aumentaGasto disminuyeIngresos : Bool) : Prop :=
  autor = .gobierno ∧ aprobados ∧ mismoEjercicio ∧ (aumentaGasto ∨ disminuyeIngresos)

/-- Art. 134.6. Condición de tramitación común a proposiciones y enmiendas. -/
abbrev tramitable (aumentaCreditos disminuyeIngresos conformidadGobierno : Bool) : Prop :=
  (aumentaCreditos ∨ disminuyeIngresos) → conformidadGobierno = true

/-- Art. 134.6. El aumento de créditos por sí solo exige conformidad. -/
theorem aumento_sin_conformidad (disminuyeIngresos : Bool) :
    ¬ tramitable true disminuyeIngresos false := by
  simp [tramitable]

/-- Art. 134.7. La Ley de Presupuestos nunca crea tributos y solo puede
modificarlos con previsión de una ley tributaria sustantiva. -/
abbrev tributosEnPresupuestos (crea modifica previsionSustantiva : Bool) : Prop :=
  crea = false ∧ (modifica → previsionSustantiva = true)

/-! ## Estabilidad presupuestaria -/

/-- Art. 135.4. Causas de superación de los límites de déficit y deuda. -/
inductive CausaExcepcion where
  | catastrofeNatural
  | recesionEconomica
  | emergenciaExtraordinaria (fueraDelControlEstatal perjuicioConsiderable : Bool)
  deriving Repr, DecidableEq

/-- Art. 135.4. El perjuicio considerable puede afectar a la situación
financiera o a la sostenibilidad económica o social del Estado.

INTERPRETACIÓN: la relativa sobre la falta de control y el perjuicio
califica las situaciones de emergencia extraordinaria, sin extender estas
dos condiciones a la catástrofe natural ni a la recesión económica. -/
def causaAdmisible : CausaExcepcion → Bool
  | .catastrofeNatural | .recesionEconomica => true
  | .emergenciaExtraordinaria fueraDeControl perjuicio => fueraDeControl && perjuicio

/-- Art. 135.4. Apreciación parlamentaria de una causa de excepción. -/
structure Apreciacion where
  causa : CausaExcepcion
  camara : Camara
  votacion : Votacion
  deriving Repr

/-- Art. 135.4. La causa debe ser apreciada por el Congreso con la mayoría
prevista en el texto evaluado. -/
abbrev excepcionValida (c : Constitucion) (a : Apreciacion) : Prop :=
  causaAdmisible a.causa ∧ a.camara = .congreso ∧ a.votacion.Consistente ∧
    c.hacienda.mayoriaExcepcionDeficit.cumple a.votacion

/-- Art. 135.4. Mayoría exigida por el texto en vigor. -/
theorem mayoria_excepcion_vigente : vigente.hacienda.mayoriaExcepcionDeficit = .absoluta := by
  decide

/-- Art. 135.4. La mitad exacta de los miembros tampoco basta aunque haya
mayoría entre los presentes. -/
theorem excepcion_exige_mas_de_la_mitad {a : Apreciacion} (h : excepcionValida vigente a) :
    a.camara = .congreso ∧ 2 * a.votacion.aFavor > a.votacion.miembros := by
  obtain ⟨_, hc, _, hm⟩ := h
  rw [mayoria_excepcion_vigente] at hm
  exact ⟨hc, hm⟩

/-- Art. 135.2. Déficit estructural del Estado o de una comunidad autónoma
frente al máximo de la ley orgánica y al margen europeo, si existe.

INTERPRETACIÓN: las magnitudes son proporciones del PIB en una misma
escala entera. La ausencia de margen europeo no suprime el máximo nacional. -/
def dentroDelLimiteDeficit (deficit maximoOrganico : Nat) (margenUE : Option Nat) : Bool :=
  deficit ≤ maximoOrganico && margenUE.all (deficit ≤ ·)

/-- Art. 135.4. Sin una apreciación parlamentaria válida no cabe dispensar
ninguno de los dos límites. -/
def permiteExceso (c : Constitucion) (apreciacion : Option Apreciacion) : Bool :=
  apreciacion.any (fun a => decide (excepcionValida c a))

/-- Arts. 135.2 y 4. El Estado y las comunidades autónomas pueden superar
los límites en los supuestos del apartado 4.

INTERPRETACIÓN: la excepción al límite de déficit estructural no dispensa
a las entidades locales de presentar equilibrio presupuestario. Se recibe
el equilibrio como dato, sin fijar un método contable para calcularlo. -/
def cumplePresupuesto (c : Constitucion) (administracion : Administracion)
    (deficit maximoOrganico : Nat) (margenUE : Option Nat) (equilibrioLocal : Bool)
    (apreciacion : Option Apreciacion) : Bool :=
  match administracion with
  | .local => equilibrioLocal
  | .estado | .comunidadAutonoma =>
    dentroDelLimiteDeficit deficit maximoOrganico margenUE || permiteExceso c apreciacion

/-- Arts. 135.2 y 4. Rebasado cualquiera de los márgenes aplicables al
Estado o a una comunidad autónoma, se necesita la apreciación del Congreso. -/
theorem exceso_deficit_exige_excepcion (c : Constitucion) (apreciacion : Option Apreciacion)
    {administracion : Administracion} (h : administracion ≠ .local)
    {deficit maximo : Nat} {margen : Option Nat} (equilibrio : Bool)
    (exceso : dentroDelLimiteDeficit deficit maximo margen = false) :
    cumplePresupuesto c administracion deficit maximo margen equilibrio apreciacion = true ↔
      ∃ a, apreciacion = some a ∧ excepcionValida c a := by
  cases administracion <;> cases apreciacion <;>
    simp_all [cumplePresupuesto, permiteExceso]

/-- Art. 135.3. El Estado y las comunidades autónomas precisan autorización
legal tanto para emitir deuda como para contraer crédito.

INTERPRETACIÓN: el silencio sobre las entidades locales se registra como
ausencia de exigencia en este inciso, sin atribuirles libertad de endeudamiento. -/
def requiereAutorizacionEndeudamiento : Administracion → Bool
  | .estado | .comunidadAutonoma => true
  | .local => false

/-- Art. 135.3. Inclusión y prioridad absoluta de los créditos para pagar
intereses y capital. La prohibición de enmienda o modificación opera mientras
se respeten las condiciones de la ley de emisión. -/
abbrev servicioDeuda (incluidoEnGastos prioridadAbsoluta conformeLeyEmision
    enmendadoOModificado : Bool) : Prop :=
  incluidoEnGastos ∧ prioridadAbsoluta ∧ (conformeLeyEmision → enmendadoOModificado = false)

/-- Arts. 135.3 y 4. La deuda agregada de todas las administraciones en
relación con el PIB estatal se compara con la referencia del Tratado de
Funcionamiento de la Unión Europea, expresada en la misma escala. -/
def cumpleDeuda (c : Constitucion) (deudaSobrePib referenciaTFUE : Nat)
    (apreciacion : Option Apreciacion) : Bool :=
  deudaSobrePib ≤ referenciaTFUE || permiteExceso c apreciacion

/-- Arts. 135.3 y 4. Si se supera la referencia, solo una apreciación válida
del Congreso permite el exceso. -/
theorem exceso_deuda_exige_excepcion (c : Constitucion) (apreciacion : Option Apreciacion)
    {deuda referencia : Nat} (h : referencia < deuda) :
    cumpleDeuda c deuda referencia apreciacion = true ↔
      ∃ a, apreciacion = some a ∧ excepcionValida c a := by
  cases apreciacion <;> simp [cumpleDeuda, Nat.not_le.mpr h, permiteExceso]

/-- Art. 135.6. Condiciones de las disposiciones autonómicas de aplicación
del principio de estabilidad a normas y decisiones presupuestarias. -/
abbrev aplicacionAutonomica (conformeEstatuto dentroDeLimites
    aplicadaEnNormas aplicadaEnDecisiones : Bool) : Prop :=
  conformeEstatuto ∧ dentroDeLimites ∧ aplicadaEnNormas ∧ aplicadaEnDecisiones

/-! ## Tribunal de Cuentas -/

/-- Art. 136.1 y 2. Funciones y relaciones del Tribunal de Cuentas. -/
inductive FuncionContable where
  | fiscalizacionSupremaCuentasYGestionEstado
  | fiscalizacionSupremaCuentasYGestionSectorPublico
  | superiorDirecto | deleganteExamenYComprobacionCuentaGeneral
  | receptorCuentasEstadoYSectorPublicoEstatal | censuraCuentas
  | emisorInformeAnual | destinatarioInformeAnual
  deriving Repr, DecidableEq

/-- Art. 136.1 y 2. El Tribunal fiscaliza y recibe las cuentas. Depende
directamente de las Cortes, que le delegan el examen y comprobación de la
Cuenta General y reciben su informe anual. -/
def organoContable : FuncionContable → Organo
  | .fiscalizacionSupremaCuentasYGestionEstado
  | .fiscalizacionSupremaCuentasYGestionSectorPublico
  | .receptorCuentasEstadoYSectorPublicoEstatal | .censuraCuentas
  | .emisorInformeAnual => .tribunalDeCuentas
  | .superiorDirecto | .deleganteExamenYComprobacionCuentaGeneral
  | .destinatarioInformeAnual => .cortesGenerales

/-- Art. 136.2. El envío es anual incluso si el Tribunal no aprecia
infracciones ni responsabilidades que comunicar. -/
abbrev informeAnual (emisor destinatario : Organo) (periodoAnios : Nat)
    (procedeComunicar infraccionesYResponsabilidadesComunicadas : Bool) : Prop :=
  emisor = organoContable .emisorInformeAnual ∧
    destinatario = organoContable .destinatarioInformeAnual ∧ periodoAnios = 1 ∧
    (procedeComunicar → infraccionesYResponsabilidadesComunicadas = true)

/-- Art. 136.3. Equiparación de los miembros del Tribunal de Cuentas a
los jueces en los tres aspectos de su estatuto personal. -/
abbrev estatutoMiembros (mismaIndependencia mismaInamovilidad
    mismasIncompatibilidades : Bool) : Prop :=
  mismaIndependencia ∧ mismaInamovilidad ∧ mismasIncompatibilidades

/-! ## Cobertura -/

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloVII.a128_1.declarativo "subordinación de la riqueza al interés general sin criterio cuantificable"
  , TituloVII.a128_2.formalizado "CE78.Reglas.Hacienda.medidaHabilitada"
  , TituloVII.a129_1.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a129_2.declarativo "fomento de la participación, las cooperativas y la propiedad de los trabajadores"
  , TituloVII.a130_1.declarativo "objetivo de modernización sectorial y equiparación del nivel de vida"
  , TituloVII.a130_2.declarativo "tratamiento especial de las zonas de montaña sin medidas concretas"
  , TituloVII.a131_1.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a131_2.formalizado "CE78.Reglas.Hacienda.proyectoPlanificacion"
  , TituloVII.a132_1.formalizado "CE78.Reglas.Hacienda.principiosPatrimoniales"
  , TituloVII.a132_2.formalizado "CE78.Reglas.Hacienda.BienDominioPublicoEstatal"
  , TituloVII.a132_3.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a133_1.formalizado "CE78.Reglas.Hacienda.potestadOriginaria"
  , TituloVII.a133_2.formalizado "CE78.Reglas.Hacienda.potestadTerritorial"
  , TituloVII.a133_3.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a133_4.formalizado "CE78.Reglas.Hacienda.actividadFinancieraLegal"
  , TituloVII.a134_1.formalizado "CE78.Reglas.Hacienda.competente"
  , TituloVII.a134_2.formalizado "CE78.Reglas.Hacienda.contenidoPresupuestos"
  , TituloVII.a134_3.formalizado "CE78.Reglas.Hacienda.presentacionValida"
  , TituloVII.a134_4.formalizado "CE78.Reglas.Hacienda.prorrogaAutomatica"
  , TituloVII.a134_5.formalizado "CE78.Reglas.Hacienda.proyectoConImpacto"
  , TituloVII.a134_6.formalizado "CE78.Reglas.Hacienda.tramitable"
  , TituloVII.a134_7.formalizado "CE78.Reglas.Hacienda.tributosEnPresupuestos"
  , TituloVII.a135_1.declarativo "principio general de estabilidad para todas las administraciones sin umbral propio"
  , TituloVII.a135_2.formalizado "CE78.Reglas.Hacienda.dentroDelLimiteDeficit"
  , TituloVII.a135_2_2.formalizado "CE78.Reglas.Hacienda.cumplePresupuesto"
  , TituloVII.a135_3.formalizado "CE78.Reglas.Hacienda.requiereAutorizacionEndeudamiento"
  , TituloVII.a135_3_2.formalizado "CE78.Reglas.Hacienda.servicioDeuda"
  , TituloVII.a135_3_3.formalizado "CE78.Reglas.Hacienda.cumpleDeuda"
  , TituloVII.a135_4.formalizado "CE78.Reglas.Hacienda.excepcionValida"
  , TituloVII.a135_5.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a135_5_a.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a135_5_b.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a135_5_c.formalizado "CE78.Reglas.Hacienda.reservaDeLey"
  , TituloVII.a135_6.formalizado "CE78.Reglas.Hacienda.aplicacionAutonomica"
  , TituloVII.a136_1.formalizado "CE78.Reglas.Hacienda.organoContable"
  , TituloVII.a136_1_2.formalizado "CE78.Reglas.Hacienda.organoContable"
  , TituloVII.a136_2.formalizado "CE78.Reglas.Hacienda.organoContable"
  , TituloVII.a136_2_2.formalizado "CE78.Reglas.Hacienda.informeAnual"
  , TituloVII.a136_3.formalizado "CE78.Reglas.Hacienda.estatutoMiembros"
  , TituloVII.a136_4.formalizado "CE78.Reglas.Hacienda.reservaDeLey" ]

end CE78.Reglas.Hacienda
