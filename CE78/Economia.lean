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

end CE78.Economia
