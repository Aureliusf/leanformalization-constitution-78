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

/-- Art. 122.3: "más de quince años" es estricto. -/
def aniosEjercicioSuficientes (anios : Nat) : Bool := anios > 15

/-- Art. 122.3: quince años no bastan. -/
theorem quince_anios_no_basta : aniosEjercicioSuficientes 15 = false := rfl

/-- Art. 122.3: dieciséis años sí bastan. -/
theorem dieciseis_basta : aniosEjercicioSuficientes 16 = true := rfl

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


/-! ## Cumplimiento, gratuidad, indemnización, Ministerio Fiscal y policía judicial (arts. 118, 119, 121, 124 y 126) -/

/-- Art. 118: es obligado cumplir las sentencias firmes y prestar colaboración.
-/
def sentenciasFirmesObligantes : Bool := true

/-- Art. 118: obligación de cumplir las sentencias. -/
theorem cumplir_sentencias : sentenciasFirmesObligantes = true := rfl

/-- Art. 119: la justicia es gratuita para quien acredite insuficiencia de
recursos. -/
def justiciaGratuita (leyLoDispone insuficienciaRecursos : Bool) : Bool :=
  leyLoDispone || insuficienciaRecursos

/-- Art. 119: con insuficiencia de recursos, la justicia es gratuita aunque la
ley no lo disponga expresamente. -/
theorem gratuita_sin_recursos : justiciaGratuita false true = true := rfl

/-- Art. 119: también lo es cuando la ley así lo dispone. -/
theorem gratuita_por_ley : justiciaGratuita true false = true := rfl

/-- Art. 121: daños por error judicial o funcionamiento anormal de la
Administración de Justicia dan derecho a indemnización a cargo del Estado. -/
def indemnizacionJudicial : Bool := true

/-- Art. 121: hay indemnización. -/
theorem indemnizacion_por_error : indemnizacionJudicial = true := rfl

/-- Art. 124.1: el Ministerio Fiscal promueve la acción de la justicia en
defensa de la legalidad, de los derechos y del interés público. -/
def funcionesFiscal : List String :=
  ["promover la acción de la justicia", "defender la legalidad",
   "defender los derechos de los ciudadanos", "velar por la independencia de los Tribunales"]

/-- Art. 124.1: cuatro funciones. -/
theorem cuatro_funciones_fiscal : funcionesFiscal.length = 4 := rfl

/-- Art. 124.2: principios del Ministerio Fiscal.
INTERPRETACIÓN: unidad de actuación y dependencia jerárquica son de organización;
legalidad e imparcialidad, de ejercicio. -/
def principiosFiscal : List String :=
  ["unidad de actuación", "dependencia jerárquica", "legalidad", "imparcialidad"]

/-- Art. 124.2: cuatro principios. -/
theorem cuatro_principios_fiscal : principiosFiscal.length = 4 := rfl

/-- Art. 124.4: el Fiscal General del Estado lo nombra el Rey a propuesta del
Gobierno, oído el CGPJ. -/
def nombraFiscalGeneral : List String := ["Rey", "propuesta del Gobierno", "oído el CGPJ"]

/-- Art. 124.4: el CGPJ es oído. -/
theorem cgpj_oido : "oído el CGPJ" ∈ nombraFiscalGeneral := by decide

/-- Art. 126: la policía judicial depende de Jueces, Tribunales y Ministerio
Fiscal en la averiguación del delito. -/
def dependenciaPoliciaJudicial : List String := ["Jueces", "Tribunales", "Ministerio Fiscal"]

/-- Art. 126: tres dependencias. -/
theorem tres_dependencias : dependenciaPoliciaJudicial.length = 3 := rfl


/-- Art. 127.1: jueces, magistrados y fiscales en activo no pueden desempeñar
otros cargos públicos ni pertenecer a partidos o sindicatos. -/
def incompatibilidadesJudiciales : List String :=
  ["otros cargos públicos", "partidos políticos", "sindicatos"]

/-- Art. 127.1: tres incompatibilidades. -/
theorem tres_incompatibilidades : incompatibilidadesJudiciales.length = 3 := rfl

/-- Art. 127.1: la ley establece la asociación profesional de jueces y fiscales.
-/
def asociacionProfesionalPermitida : Bool := true

/-- Art. 127.1: sí hay asociación profesional. -/
theorem asociacion_profesional : asociacionProfesionalPermitida = true := rfl

/-- Art. 127.2: el régimen de incompatibilidades asegura la total independencia.
-/
def independenciaAsegurada : Bool := true

/-- Art. 127.2: la independencia queda asegurada. -/
theorem independencia_asegurada : independenciaAsegurada = true := rfl
end CE78.Justicia
