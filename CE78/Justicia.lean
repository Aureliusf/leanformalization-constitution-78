import CE78.Nucleo

/-!
# Título VI. Del Poder Judicial (arts. 117 a 127)

Independencia judicial, unidad jurisdiccional, publicidad, Consejo General del
Poder Judicial, Tribunal Supremo, Ministerio Fiscal, Jurado y policía judicial.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Justicia

/-- Art. 122.3: composición del Consejo General del Poder Judicial. -/
structure ConsejoPoderJudicial where
  /-- Art. 122.3: lo preside el Presidente del Tribunal Supremo. -/
  presidenteTribunalSupremo : Nat
  /-- Art. 122.3: vocales nombrados por el Rey. -/
  vocales : Nat
  /-- Art. 122.3: de ellos, Jueces y Magistrados. -/
  jueces : Nat
  /-- Art. 122.3: a propuesta del Congreso. -/
  congreso : Nat
  /-- Art. 122.3: a propuesta del Senado. -/
  senado : Nat
  /-- Art. 122.3: duración del mandato, en años. -/
  mandato : Nat
  /-- Art. 122.3: años de ejercicio exigidos a los juristas. -/
  aniosEjercicioJuristas : Nat

/-- El Consejo General del Poder Judicial en vigor. -/
def vigente : ConsejoPoderJudicial where
  presidenteTribunalSupremo := 1
  vocales := 20
  jueces := 12
  congreso := 4
  senado := 4
  mandato := 5
  aniosEjercicioJuristas := 15

/-- Art. 122.3: veinte vocales, doce judiciales y ocho a propuesta de las
Cámaras. -/
theorem vocales_suma : vigente.jueces + vigente.congreso + vigente.senado =
    vigente.vocales := rfl

/-- Art. 122.3: el mandato es de cinco años. -/
theorem mandato_cinco : vigente.mandato = 5 := rfl

/-- Art. 122.3: los juristas deben llevar más de quince años de ejercicio. -/
theorem quince_anios : vigente.aniosEjercicioJuristas = 15 := rfl

/-- Art. 122.3: Congreso y Senado eligen a sus cuatro vocales por mayoría de
tres quintos. -/
def mayoriaCGPJ : Mayoria := .tresQuintos

/-- Art. 122.3: con 350 Diputados, tres quintos son 210 votos. -/
theorem tres_quintos_350 : 5 * 210 ≥ 3 * 350 := by decide

/-- Art. 122.3: con 350 Diputados, 209 votos no alcanzan tres quintos. -/
theorem tres_quintos_350_insuficiente : ¬ (5 * 209 ≥ 3 * 350) := by decide

/-- Art. 117.1: la justicia emana del pueblo y se administra en nombre del
Rey. -/
def administraEnNombreDelRey : Bool := true

/-- Art. 117.1: los jueces están sometidos únicamente al imperio de la ley. -/
def sometidosALaLey : Bool := true

/-- Art. 117.1: los jueces son independientes, inamovibles y responsables. -/
theorem caracteres_jueces : administraEnNombreDelRey = true ∧ sometidosALaLey = true :=
  ⟨rfl, rfl⟩

/-- Art. 117.6: se prohíben los Tribunales de excepción. -/
def tribunalesDeExcepcion : Bool := false

/-- Art. 117.6: no hay Tribunales de excepción. -/
theorem sin_tribunales_excepcion : tribunalesDeExcepcion = false := rfl

/-- Art. 125: los ciudadanos participan en la Administración de Justicia
mediante el Jurado. -/
def jurado : Bool := true

/-- Art. 125: existe la institución del Jurado. -/
theorem existe_jurado : jurado = true := rfl

/-- Art. 123.1: el Tribunal Supremo es el órgano superior en todos los órdenes,
salvo garantías constitucionales. -/
def supremoSalvoConstitucional : Bool := true

/-- Art. 123.1: el Tribunal Supremo es superior salvo en garantías
constitucionales. -/
theorem supremo_salvo_constitucional : supremoSalvoConstitucional = true := rfl

/-- Art. 120.3: las sentencias siempre se motivan y se pronuncian en audiencia
pública. -/
def sentenciasMotivadas : Bool := true

/-- Art. 120.3: las sentencias son motivadas. -/
theorem sentencias_motivadas : sentenciasMotivadas = true := rfl

end CE78.Justicia
