import CE78.Preliminar
import CE78.Corona
import CE78.Cortes
import CE78.Legislativo
import CE78.Gobierno
import CE78.Justicia
import CE78.Economia
import CE78.Territorio
import CE78.TribunalConstitucional
import CE78.Reforma
import CE78.Derechos
import CE78.Disposiciones

/-!
# La Constitución como dato

`Constitucion` reúne los datos formalizados de cada Título. `vigente` es el
texto en vigor. Una `Enmienda` es una edición de ese dato y una `Invariante` una
propiedad que el texto en vigor satisface.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78

/-- La Constitución como estructura de datos. -/
structure Constitucion where
  preliminar : Preliminar.DatosPreliminar
  corona : Corona.DatosCorona
  cortes : Cortes.DatosCortes
  legislativo : Legislativo.DatosLegislativo
  gobierno : Gobierno.DatosGobierno
  justicia : Justicia.ConsejoPoderJudicial
  economia : Economia.DatosEconomia
  territorio : Territorio.DatosTerritorio
  tribunalConstitucional : TribunalConstitucional.Composicion
  reforma : Reforma.MarcoReforma

/-- El texto en vigor. -/
def vigente : Constitucion where
  preliminar := Preliminar.vigente
  corona := Corona.vigente
  cortes := Cortes.vigente
  legislativo := Legislativo.vigente
  gobierno := Gobierno.vigenteGobierno
  justicia := Justicia.vigente
  economia := Economia.vigente
  territorio := Territorio.vigenteTerritorio
  tribunalConstitucional := TribunalConstitucional.vigente
  reforma := Reforma.vigente

/-- Art. 168.1: protección de un artículo según el `Constitucion` dado. -/
def Constitucion.protegido (c : Constitucion) (art : Nat) : Bool :=
  Reforma.protegido c.reforma art

/-- Art. 167/168: procedimiento aplicable a una propuesta de reforma. -/
def Constitucion.procedimiento (c : Constitucion) (a : Alcance) : Procedimiento :=
  Reforma.procedimiento c.reforma a

/-- Una enmienda constitucional: un nombre, el alcance de la reforma y la
edición del dato. -/
structure Enmienda where
  nombre : String
  alcance : Alcance
  aplicar : Constitucion → Constitucion

/-- Una propiedad que la Constitución puede satisfacer o no. -/
structure Invariante where
  nombre : String
  propiedad : Constitucion → Bool

/-- Una invariante se cumple en un texto si su predicado devuelve `true`. -/
def Invariante.cumple (i : Invariante) (c : Constitucion) : Bool := i.propiedad c

/-! ## Invariantes del texto en vigor -/

def art14NoProtegido : Invariante :=
  ⟨"art. 14 fuera de las partes protegidas del art. 168",
    fun c => !(c.protegido 14)⟩

def congresoEntre300y400 : Invariante :=
  ⟨"Congreso entre 300 y 400 Diputados",
    fun c => c.cortes.congreso.minimo == 300 && c.cortes.congreso.maximo == 400⟩

def senadoCuatroPorProvincia : Invariante :=
  ⟨"cuatro Senadores por provincia",
    fun c => c.cortes.senado.porProvincia == 4⟩

def mandatoCamarasCuatro : Invariante :=
  ⟨"Congreso y Senado elegidos por cuatro años",
    fun c => c.cortes.congreso.duracion == 4 && c.cortes.senado.duracion == 4⟩

def tcDoceMiembros : Invariante :=
  ⟨"Tribunal Constitucional de doce miembros",
    fun c => c.tribunalConstitucional.total == 12⟩

def capitalMadrid : Invariante :=
  ⟨"capital del Estado en Madrid",
    fun c => c.preliminar.capital == "Madrid"⟩

def federacionProhibida : Invariante :=
  ⟨"no se admite la federación de Comunidades Autónomas",
    fun c => !c.territorio.federacionPermitida⟩

def mayoria168EsDosTercios : Invariante :=
  ⟨"el art. 168 exige dos tercios",
    fun c => c.reforma.mayoria168Texto == Mayoria.dosTercios⟩

def protegidosNoVacios : Invariante :=
  ⟨"el art. 168 protege alguna parte del texto",
    fun c => !c.reforma.protegidos.isEmpty⟩

def diputacionMinima21 : Invariante :=
  ⟨"Diputación Permanente de al menos 21 miembros",
    fun c => c.cortes.diputacionPermanenteMin >= 21⟩

/-- Votación testigo que satisface cualquier mayoría del texto. -/
def testigoMayoria : Votacion := ⟨100, 100, 0⟩

/-- ¿Es alcanzable una mayoría? Basta exhibir la votación testigo. -/
def alcanzable (m : Mayoria) : Bool := decide (testigoMayoria.cumple m)

/-- Toda mayoría del texto es alcanzable: la votación testigo la satisface. -/
theorem alcanzable_todas (m : Mayoria) : alcanzable m = true := by
  cases m <;> rfl

def mayoriasAlcanzables : Invariante :=
  ⟨"las mayorías del art. 168 son alcanzables",
    fun c => alcanzable c.reforma.mayoria168Principio &&
      alcanzable c.reforma.mayoria168Texto⟩

def senadoPositivo : Invariante :=
  ⟨"el Senado tiene al menos un Senador por provincia",
    fun c => c.cortes.senado.porProvincia >= 1⟩

/-- Invariantes que el texto en vigor satisface, demostrado uno a uno. -/
theorem art14NoProtegido_vigente : art14NoProtegido.propiedad vigente = true := rfl
theorem congresoEntre300y400_vigente : congresoEntre300y400.propiedad vigente = true := rfl
theorem senadoCuatroPorProvincia_vigente : senadoCuatroPorProvincia.propiedad vigente = true := rfl
theorem mandatoCamarasCuatro_vigente : mandatoCamarasCuatro.propiedad vigente = true := rfl
theorem tcDoceMiembros_vigente : tcDoceMiembros.propiedad vigente = true := rfl
theorem capitalMadrid_vigente : capitalMadrid.propiedad vigente = true := rfl
theorem federacionProhibida_vigente : federacionProhibida.propiedad vigente = true := rfl
theorem mayoria168EsDosTercios_vigente : mayoria168EsDosTercios.propiedad vigente = true := rfl
theorem protegidosNoVacios_vigente : protegidosNoVacios.propiedad vigente = true := rfl
theorem diputacionMinima21_vigente : diputacionMinima21.propiedad vigente = true := rfl
theorem mayoriasAlcanzables_vigente : mayoriasAlcanzables.propiedad vigente = true := rfl
theorem senadoPositivo_vigente : senadoPositivo.propiedad vigente = true := rfl

/-- Catálogo de invariantes que el comprobador contrasta con cada enmienda. -/
def invariantes : List Invariante :=
  [art14NoProtegido, congresoEntre300y400, senadoCuatroPorProvincia,
   mandatoCamarasCuatro, tcDoceMiembros, capitalMadrid, federacionProhibida,
   mayoria168EsDosTercios, protegidosNoVacios, diputacionMinima21,
   mayoriasAlcanzables, senadoPositivo]

/-! ## Enmiendas de prueba -/

/-- Art. 168.1: añade el art. 14 a las partes protegidas. -/
def enmienda14 : Enmienda where
  nombre := "Añadir el art. 14 a las partes protegidas del art. 168"
  alcance := .parcial [14]
  aplicar := fun c => { c with reforma :=
    { c.reforma with protegidos := (14, 14) :: c.reforma.protegidos } }

/-- Revisión total de la Constitución. -/
def revisionTotal : Enmienda where
  nombre := "Revisión total"
  alcance := .total
  aplicar := id

/-- Reforma del propio art. 168: el texto final exigiría tres quintos. -/
def enmienda168 : Enmienda where
  nombre := "Reformar el art. 168 (doble reforma)"
  alcance := .parcial [168]
  aplicar := fun c => { c with reforma :=
    { c.reforma with mayoria168Texto := .tresQuintos } }

/-- Art. 69: eleva a cinco los Senadores por provincia. -/
def enmiendaSenado : Enmienda where
  nombre := "Elevar a cinco los Senadores por provincia"
  alcance := .parcial [69]
  aplicar := fun c => { c with cortes :=
    { c.cortes with senado := { c.cortes.senado with porProvincia := 5 } } }

/-- Enmiendas de prueba que acompañan al comprobador. -/
def enmiendas : List Enmienda := [enmienda14, revisionTotal, enmienda168, enmiendaSenado]

/-! ## Comprobaciones sobre las enmiendas -/

/-- Bajo el texto actual, reformar el art. 14 va por el procedimiento
ordinario. -/
theorem enmienda14_actual : vigente.procedimiento enmienda14.alcance = .ordinario := rfl

/-- Tras añadir el art. 14 a las partes protegidas, reformarlo iría por el
agravado. -/
theorem enmienda14_tras :
    (enmienda14.aplicar vigente).procedimiento (.parcial [14]) = .agravado := by
  simp [Constitucion.procedimiento, Reforma.procedimiento, Reforma.algunProtegido,
    Reforma.protegido, Reforma.enRangos, enmienda14, vigente, Reforma.vigente]

/-- La enmienda del art. 14 rompe el invariante `art14NoProtegido`. -/
theorem enmienda14_rompe : art14NoProtegido.propiedad (enmienda14.aplicar vigente) = false := by
  simp [art14NoProtegido, Constitucion.protegido, Reforma.protegido, Reforma.enRangos,
    enmienda14, vigente, Reforma.vigente]

/-- La enmienda del Senado rompe el invariante `senadoCuatroPorProvincia`. -/
theorem enmiendaSenado_rompe :
    senadoCuatroPorProvincia.propiedad (enmiendaSenado.aplicar vigente) = false := rfl

/-- La enmienda del art. 168 rompe el invariante `mayoria168EsDosTercios`. -/
theorem enmienda168_rompe :
    mayoria168EsDosTercios.propiedad (enmienda168.aplicar vigente) = false := rfl

end CE78
