import CE78.Nucleo

/-!
# Título IX. Del Tribunal Constitucional (arts. 159 a 165)

Composición, mandato, competencias, legitimación, cuestiones de
inconstitucionalidad y efectos de las sentencias.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.TribunalConstitucional

/-- Art. 159.1: composición del Tribunal Constitucional. -/
structure Composicion where
  total : Nat
  /-- A propuesta del Congreso. -/
  congreso : Nat
  /-- A propuesta del Senado. -/
  senado : Nat
  /-- A propuesta del Gobierno. -/
  gobierno : Nat
  /-- A propuesta del Consejo General del Poder Judicial. -/
  cgpj : Nat
  /-- Art. 159.3: duración del mandato, en años. -/
  mandato : Nat
  /-- Art. 159.3: renovación por terceras partes cada cuántos años. -/
  renovacionCada : Nat
  /-- Art. 159.2: años de ejercicio profesional exigidos. -/
  aniosEjercicio : Nat

/-- El Tribunal Constitucional en vigor. -/
def vigente : Composicion where
  total := 12
  congreso := 4
  senado := 4
  gobierno := 2
  cgpj := 2
  mandato := 9
  renovacionCada := 3
  aniosEjercicio := 15

/-- Art. 159.1: la suma de las propuestas es el total de miembros. -/
theorem composicion_suma :
    vigente.congreso + vigente.senado + vigente.gobierno + vigente.cgpj =
      vigente.total := rfl

/-- Art. 159.1: el Tribunal tiene doce miembros. -/
theorem doce_miembros : vigente.total = 12 := rfl

/-- Art. 159.3: el mandato es de nueve años, renovado por terceras partes cada
tres. -/
theorem mandato_nueve : vigente.mandato = 3 * vigente.renovacionCada := rfl

/-- Art. 159.1: Congreso y Senado eligen por mayoría de tres quintos. -/
def mayoriaEleccion : Mayoria := .tresQuintos

/-- Art. 159.1: con 350 Diputados, tres quintos son 210 votos. -/
theorem tres_quintos_350 : 5 * 210 ≥ 3 * 350 := by decide

/-- Art. 159.2: "más de quince años" es estricto. -/
def aniosEjercicioSuficientes (anios : Nat) : Bool := anios > 15

/-- Art. 159.2: quince años no bastan. -/
theorem quince_anios_no_basta : aniosEjercicioSuficientes 15 = false := rfl

/-- Art. 159.2: dieciséis años sí bastan. -/
theorem dieciseis_basta : aniosEjercicioSuficientes 16 = true := rfl

/-- Art. 160: el Presidente se nombra por tres años. -/
def mandatoPresidente : Nat := 3

/-- Art. 160: el mandato del Presidente es de tres años. -/
theorem presidente_tres_anios : mandatoPresidente = 3 := rfl

/-- Art. 161.1: competencias del Tribunal. -/
inductive Competencia where
  | recursoInconstitucionalidad
  | recursoAmparo
  | conflictoCompetencias
  | otras
  deriving Repr, DecidableEq

/-- Art. 161.1: el Tribunal conoce de las cuatro clases de asuntos. -/
def competencias : List Competencia :=
  [.recursoInconstitucionalidad, .recursoAmparo, .conflictoCompetencias, .otras]

/-- Art. 161.1: el Tribunal conoce del recurso de amparo. -/
theorem conoce_amparo : .recursoAmparo ∈ competencias := by decide

/-- Art. 161.2: la suspensión de disposiciones autonómicas impugnadas dura como
máximo cinco meses. -/
def plazoMaximoSuspension : Nat := 5

/-- Art. 161.2: el plazo máximo de suspensión es de cinco meses. -/
theorem suspension_cinco_meses : plazoMaximoSuspension = 5 := rfl

/-- Art. 162.1 a): legitimación para el recurso de inconstitucionalidad. -/
structure LegitimacionInconstitucionalidad where
  presidenteGobierno : Bool
  defensorPueblo : Bool
  diputados : Nat
  senadores : Nat
  organosCCAA : Bool

/-- Art. 162.1 a): hacen falta al menos 50 Diputados o 50 Senadores. -/
def LegitimacionInconstitucionalidad.valida (l : LegitimacionInconstitucionalidad) : Bool :=
  l.presidenteGobierno || l.defensorPueblo || l.diputados ≥ 50 ||
  l.senadores ≥ 50 || l.organosCCAA

/-- Art. 162.1 a): cincuenta Diputados están legitimados. -/
theorem cincuenta_diputados :
    (LegitimacionInconstitucionalidad.valida ⟨false, false, 50, 0, false⟩) = true := rfl

/-- Art. 162.1 a): cuarenta y nueve Diputados no bastan. -/
theorem cuarenta_y_nueve_insuficientes :
    (LegitimacionInconstitucionalidad.valida ⟨false, false, 49, 0, false⟩) = false := rfl

/-- Art. 164.1: las sentencias tienen valor de cosa juzgada y no cabe recurso
contra ellas. -/
def sentenciasFirmes : Bool := true

/-- Art. 164.1: no cabe recurso contra las sentencias del Tribunal. -/
theorem sin_recurso : sentenciasFirmes = true := rfl

/-- Art. 165: una ley orgánica regula el funcionamiento del Tribunal. -/
def regulacionOrganica : Bool := true

/-- Art. 165: el funcionamiento se regula por ley orgánica. -/
theorem ley_organica : regulacionOrganica = true := rfl


/-- Art. 163: la cuestión de inconstitucionalidad la plantea el órgano judicial
cuando una norma con rango de ley aplicable al caso y de cuya validez dependa el
fallo pueda ser contraria a la Constitución. -/
structure CuestionInconstitucionalidad where
  normaRangoLey : Bool
  aplicableAlCaso : Bool
  validezDeterminaFallo : Bool
  posibleContraria : Bool

/-- Art. 163: la cuestión procede si se cumplen los cuatro requisitos. -/
def CuestionInconstitucionalidad.procede (c : CuestionInconstitucionalidad) : Bool :=
  c.normaRangoLey && c.aplicableAlCaso && c.validezDeterminaFallo && c.posibleContraria

/-- Art. 163: sin duda de constitucionalidad no hay cuestión. -/
theorem cuestion_sin_duda :
    (CuestionInconstitucionalidad.procede ⟨true, true, true, false⟩) = false := rfl

/-- Art. 163: la cuestión completa procede. -/
theorem cuestion_completa :
    (CuestionInconstitucionalidad.procede ⟨true, true, true, true⟩) = true := rfl

/-- Art. 163: el planteamiento de la cuestión no suspende el proceso. -/
def cuestionSuspende : Bool := false

/-- Art. 163: la cuestión no es suspensiva. -/
theorem cuestion_no_suspensiva : cuestionSuspende = false := rfl

end CE78.TribunalConstitucional
