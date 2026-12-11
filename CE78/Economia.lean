import CE78.Nucleo

/-!
# Título VII. Economía y Hacienda (arts. 128 a 136)

Riqueza e iniciativa pública, planificación, dominio público, tributos,
Presupuestos Generales del Estado, estabilidad presupuestaria y Tribunal de
Cuentas.

Fuente: BOE-A-1978-31229, texto consolidado (incluye la reforma del art. 135 de
2011).
-/

namespace CE78.Economia

/-- Datos económicos que una reforma puede cambiar. -/
structure DatosEconomia where
  /-- Art. 134.2: los Presupuestos son anuales. -/
  presupuestosAnuales : Bool
  /-- Art. 134.3: meses de antelación con que el Gobierno presenta los
  Presupuestos. -/
  mesesAntelacion : Nat
  /-- Art. 134.4: prórroga automática si no se aprueban. -/
  prorrogaAutomatica : Bool
  /-- Art. 134.7: la Ley de Presupuestos no puede crear tributos. -/
  presupuestosCreanTributos : Bool
  /-- Art. 135.1: principio de estabilidad presupuestaria. -/
  estabilidadPresupuestaria : Bool
  /-- Art. 135.3: el Estado necesita autorización legal para emitir deuda. -/
  autorizacionLegalDeuda : Bool
  /-- Art. 135.4: mayoría para superar los límites de déficit y deuda. -/
  mayoriaSuperarLimites : Mayoria
  deriving Repr

/-- La Hacienda en vigor. -/
def vigente : DatosEconomia where
  presupuestosAnuales := true
  mesesAntelacion := 3
  prorrogaAutomatica := true
  presupuestosCreanTributos := false
  estabilidadPresupuestaria := true
  autorizacionLegalDeuda := true
  mayoriaSuperarLimites := .absoluta

/-- Art. 134.2: los Presupuestos Generales del Estado son anuales. -/
theorem presupuestos_anuales : vigente.presupuestosAnuales = true := rfl

/-- Art. 134.3: el Gobierno presenta los Presupuestos al menos tres meses antes
de la expiración de los del año anterior. -/
theorem tres_meses_antelacion : vigente.mesesAntelacion = 3 := rfl

/-- Art. 134.4: si no se aprueban, se prorrogan automáticamente los del
ejercicio anterior. -/
theorem prorroga : vigente.prorrogaAutomatica = true := rfl

/-- Art. 134.7: la Ley de Presupuestos no puede crear tributos. -/
theorem presupuestos_no_crean_tributos : vigente.presupuestosCreanTributos = false := rfl

/-- Art. 135.1: todas las Administraciones Públicas se someten a la estabilidad
presupuestaria. -/
theorem estabilidad : vigente.estabilidadPresupuestaria = true := rfl

/-- Art. 135.3: el Estado y las Comunidades Autónomas necesitan autorización
legal para emitir deuda o contraer crédito. -/
theorem autorizacion_deuda : vigente.autorizacionLegalDeuda = true := rfl

/-- Art. 135.4: superar los límites exige mayoría absoluta del Congreso. -/
theorem limites_mayoria_absoluta : vigente.mayoriaSuperarLimites = .absoluta := rfl

/-- Art. 133.1: la potestad originaria para establecer tributos corresponde
exclusivamente al Estado, mediante ley. -/
def potestadOriginariaTributaria : List String := ["Estado"]

/-- Art. 133.2: las Comunidades Autónomas y las Corporaciones locales pueden
establecer y exigir tributos de acuerdo con la Constitución y las leyes. -/
def puedenEstablecerTributos : List String := ["Comunidades Autónomas", "Corporaciones locales"]

/-- Art. 133.1: el Estado es el titular originario. -/
theorem estado_origen_tributario : "Estado" ∈ potestadOriginariaTributaria := by decide

/-- Art. 133.2: las Comunidades Autónomas pueden establecer tributos. -/
theorem ccaa_tributos : "Comunidades Autónomas" ∈ puedenEstablecerTributos := by decide

/-- Art. 134.1: el Gobierno elabora los Presupuestos y las Cortes los examinan,
enmiendan y aprueban. -/
def competenciasPresupuesto : List String :=
  ["Gobierno: elaboración", "Cortes Generales: examen, enmienda y aprobación"]

/-- Art. 134.1: las Cortes aprueban los Presupuestos. -/
theorem cortes_aprueban : "Cortes Generales: examen, enmienda y aprobación" ∈
    competenciasPresupuesto := by decide

/-- Art. 136.1: el Tribunal de Cuentas depende directamente de las Cortes
Generales. -/
def tribunalCuentasDependeDeCortes : Bool := true

/-- Art. 136.1: el Tribunal de Cuentas depende de las Cortes Generales. -/
theorem tribunal_cuentas_cortes : tribunalCuentasDependeDeCortes = true := rfl


/-! ## Riqueza, participación, sectores, planificación y dominio público (arts. 128 a 132) -/

/-- Art. 128.1: toda la riqueza del país está subordinada al interés general. -/
def riquezaSubordinadaAlInteresGeneral : Bool := true

/-- Art. 128.1: la riqueza se subordina al interés general. -/
theorem riqueza_interes_general : riquezaSubordinadaAlInteresGeneral = true := rfl

/-- Art. 128.2: se reconoce la iniciativa pública en la actividad económica. -/
def iniciativaPublica : Bool := true

/-- Art. 128.2: hay iniciativa pública. -/
theorem iniciativa_publica : iniciativaPublica = true := rfl

/-- Art. 129.1: la ley establece formas de participación de los interesados en
la Seguridad Social y en organismos públicos. -/
def participacionInteresados : Bool := true

/-- Art. 129.1: hay participación. -/
theorem participacion : participacionInteresados = true := rfl

/-- Art. 129.2: los poderes públicos fomentan las sociedades cooperativas. -/
def fomentoCooperativas : Bool := true

/-- Art. 129.2: se fomentan las cooperativas. -/
theorem cooperativas : fomentoCooperativas = true := rfl

/-- Art. 130.1: los poderes públicos atienden a la modernización y desarrollo
de todos los sectores, en particular agricultura, ganadería, pesca y artesanía.
-/
def sectoresPrioritarios : List String := ["agricultura", "ganadería", "pesca", "artesanía"]

/-- Art. 130.1: cuatro sectores. -/
theorem cuatro_sectores : sectoresPrioritarios.length = 4 := rfl

/-- Art. 130.2: trato especial a las zonas de montaña. -/
def tratoEspecialMontana : Bool := true

/-- Art. 130.2: sí hay trato especial. -/
theorem montana : tratoEspecialMontana = true := rfl

/-- Art. 131.1: el Estado puede planificar mediante ley la actividad económica
general. -/
def planificacionPorLey : Bool := true

/-- Art. 131.1: la planificación es por ley. -/
theorem planificacion_legal : planificacionPorLey = true := rfl

/-- Art. 131.2: en la elaboración de la planificación colaboran las Comunidades
Autónomas, sindicatos y organizaciones profesionales y económicas. -/
def colaboradoresPlanificacion : List String :=
  ["Comunidades Autónomas", "sindicatos", "organizaciones profesionales, empresariales y económicas"]

/-- Art. 131.2: tres grupos de colaboradores. -/
theorem tres_colaboradores : colaboradoresPlanificacion.length = 3 := rfl

/-- Art. 132.1: los bienes de dominio público son inalienables,
imprescriptibles e inembargables. -/
def caracteresDominioPublico : List String := ["inalienabilidad", "imprescriptibilidad", "inembargabilidad"]

/-- Art. 132.1: tres caracteres. -/
theorem tres_caracteres : caracteresDominioPublico.length = 3 := rfl

/-- Art. 132.2: son de dominio público estatal la zona marítimo-terrestre, las
playas, el mar territorial y los recursos de la zona económica y plataforma
continental, además de los que determine la ley. -/
def bienesDominioPublico : List String :=
  ["zona marítimo-terrestre", "playas", "mar territorial", "recursos de la zona económica",
   "plataforma continental", "los que determine la ley"]

/-- Art. 132.2: seis grupos. -/
theorem seis_bienes : bienesDominioPublico.length = 6 := rfl

end CE78.Economia
