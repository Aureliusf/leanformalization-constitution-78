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
texto en vigor y una `Invariante` una propiedad estructural que el texto debe
satisfacer. Las enmiendas viven en `CE78/Enmiendas/`.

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
  derechos : Derechos.DatosDerechos
  disposiciones : Disposiciones.DatosDisposiciones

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
  derechos := Derechos.vigente
  disposiciones := Disposiciones.vigente

/-- Art. 168.1: protección de un artículo según el `Constitucion` dado. -/
def Constitucion.protegido (c : Constitucion) (art : Nat) : Bool :=
  Reforma.protegido c.reforma art

/-- Art. 167/168: procedimiento aplicable a una propuesta de reforma. -/
def Constitucion.procedimiento (c : Constitucion) (a : Alcance) : Procedimiento :=
  Reforma.procedimiento c.reforma a

/-- Una propiedad estructural que la Constitución puede satisfacer o no. -/
structure Invariante where
  nombre : String
  propiedad : Constitucion → Bool

/-- Una invariante se cumple en un texto si su predicado devuelve `true`. -/
def Invariante.cumple (i : Invariante) (c : Constitucion) : Bool := i.propiedad c

/-! ## Invariantes estructurales

No fijan cada campo a su valor actual: comprueban relaciones entre campos que
deben seguir valiendo tras una reforma. -/

/-- El mínimo del Congreso no supera su máximo. -/
def congresoRango : Invariante :=
  ⟨"Congreso: mínimo ≤ máximo",
    fun c => c.cortes.congreso.minimo ≤ c.cortes.congreso.maximo⟩

/-- Art. 68.1: el Congreso tiene al menos 300 Diputados. -/
def congresoMinimoConstitucional : Invariante :=
  ⟨"Congreso: al menos 300 Diputados",
    fun c => 300 ≤ c.cortes.congreso.minimo⟩

/-- Art. 68.1: el Congreso tiene como mucho 400 Diputados. -/
def congresoMaximoConstitucional : Invariante :=
  ⟨"Congreso: como mucho 400 Diputados",
    fun c => c.cortes.congreso.maximo ≤ 400⟩

/-- Hay al menos un Senador por provincia. -/
def senadoPositivo : Invariante :=
  ⟨"Senado: al menos un Senador por provincia",
    fun c => 1 ≤ c.cortes.senado.porProvincia⟩

/-- Congreso y Senado duran lo mismo. -/
def camarasMismoMandato : Invariante :=
  ⟨"Congreso y Senado: igual duración del mandato",
    fun c => c.cortes.congreso.duracion = c.cortes.senado.duracion⟩

/-- La composición del Tribunal Constitucional cuadra con su total. -/
def tcComposicionSuma : Invariante :=
  ⟨"Tribunal Constitucional: las propuestas suman el total",
    fun c => c.tribunalConstitucional.congreso + c.tribunalConstitucional.senado +
      c.tribunalConstitucional.gobierno + c.tribunalConstitucional.cgpj =
      c.tribunalConstitucional.total⟩

/-- La composición del CGPJ cuadra con sus vocales. -/
def cgpjComposicionSuma : Invariante :=
  ⟨"CGPJ: jueces + Congreso + Senado = vocales",
    fun c => c.justicia.jueces + c.justicia.congreso + c.justicia.senado =
      c.justicia.vocales⟩

/-- Los rangos protegidos por el art. 168 son válidos y caben en los 169
artículos. -/
def protegidosValidos : Invariante :=
  ⟨"art. 168: rangos protegidos válidos y dentro de 1..169",
    fun c => todosRangosValidos c.reforma.protegidos 169⟩

/-- La mayoría del art. 168 no es menor que la del art. 167. -/
def mayoria168NoMenor : Invariante :=
  ⟨"art. 168: mayoría no menor que la del art. 167",
    fun c => Mayoria.exigencia c.reforma.mayoria167 ≤
      Mayoria.exigencia c.reforma.mayoria168Principio ∧
      Mayoria.exigencia c.reforma.mayoria167 ≤
      Mayoria.exigencia c.reforma.mayoria168Texto⟩

/-- Todos los plazos constitucionales son positivos. -/
def plazosPositivos : Invariante :=
  ⟨"todos los plazos son positivos",
    fun c => 0 < c.reforma.plazoPeticionReferendum ∧
      0 < c.legislativo.plazoDecretoLey ∧
      0 < c.legislativo.plazoSancion ∧
      0 < c.gobierno.horasEntreVotaciones ∧
      0 < c.gobierno.plazoInvestidura ∧
      0 < c.gobierno.diasEsperaCensura ∧
      0 < c.gobierno.alarmaMaxima ∧
      0 < c.gobierno.excepcionMaxima ∧
      0 < c.cortes.congreso.plazoMinimoElecciones⟩

/-- Los períodos de sesiones son meses válidos y ordenados. -/
def periodosValidos : Invariante :=
  ⟨"períodos de sesiones: meses válidos y ordenados",
    fun c => todosPeriodosValidos c.cortes.periodosOrdinarios⟩

/-- Los rangos del Título I son válidos. -/
def derechosRangosValidos : Invariante :=
  ⟨"Título I: rangos de amparo y principios válidos",
    fun c => todosRangosValidos c.derechos.amparoSeccion1 169 &&
      todosRangosValidos c.derechos.principios 169⟩

/-- El art. 15 accede al amparo (art. 53.2). -/
def amparoArt15 : Invariante :=
  ⟨"art. 15 con amparo", fun c => enRangos c.derechos.amparoSeccion1 15⟩

/-- El art. 18.1 no es suspendible (art. 55.1). -/
def art18_1NoSuspendible : Invariante :=
  ⟨"art. 18.1 no suspendible", fun c => !Derechos.suspendiblePorEstado c.derechos 18 1⟩

/-- La Diputación Permanente tiene al menos un miembro. -/
def diputacionPositiva : Invariante :=
  ⟨"Diputación Permanente no vacía",
    fun c => 1 ≤ c.cortes.diputacionPermanenteMin⟩

/-- Los Presupuestos se presentan con menos de un año de antelación. -/
def presupuestoAntelacion : Invariante :=
  ⟨"Presupuestos: antelación menor que un año",
    fun c => c.economia.mesesAntelacion < 12⟩

/-- El estado de alarma no dura más que el de excepción. -/
def alarmaMenorExcepcion : Invariante :=
  ⟨"estado de alarma ≤ estado de excepción en duración",
    fun c => c.gobierno.alarmaMaxima ≤ c.gobierno.excepcionMaxima⟩

/-- Prueba de cada invariante sobre el texto en vigor. -/
theorem congresoRango_vigente : congresoRango.propiedad vigente = true := rfl
theorem congresoMinimoConstitucional_vigente : congresoMinimoConstitucional.propiedad vigente = true := rfl
theorem congresoMaximoConstitucional_vigente : congresoMaximoConstitucional.propiedad vigente = true := rfl
theorem senadoPositivo_vigente : senadoPositivo.propiedad vigente = true := rfl
theorem camarasMismoMandato_vigente : camarasMismoMandato.propiedad vigente = true := rfl
theorem tcComposicionSuma_vigente : tcComposicionSuma.propiedad vigente = true := rfl
theorem cgpjComposicionSuma_vigente : cgpjComposicionSuma.propiedad vigente = true := rfl
theorem protegidosValidos_vigente : protegidosValidos.propiedad vigente = true := rfl
theorem mayoria168NoMenor_vigente : mayoria168NoMenor.propiedad vigente = true := rfl
theorem plazosPositivos_vigente : plazosPositivos.propiedad vigente = true := rfl
theorem periodosValidos_vigente : periodosValidos.propiedad vigente = true := rfl
theorem derechosRangosValidos_vigente : derechosRangosValidos.propiedad vigente = true := rfl
theorem amparoArt15_vigente : amparoArt15.propiedad vigente = true := rfl
theorem art18_1NoSuspendible_vigente : art18_1NoSuspendible.propiedad vigente = true := rfl
theorem diputacionPositiva_vigente : diputacionPositiva.propiedad vigente = true := rfl
theorem presupuestoAntelacion_vigente : presupuestoAntelacion.propiedad vigente = true := rfl
theorem alarmaMenorExcepcion_vigente : alarmaMenorExcepcion.propiedad vigente = true := rfl

/-- Catálogo de invariantes que el comprobador contrasta con cada enmienda. -/
def invariantes : List Invariante :=
  [congresoRango, congresoMinimoConstitucional, congresoMaximoConstitucional, senadoPositivo, camarasMismoMandato, tcComposicionSuma,
   cgpjComposicionSuma, protegidosValidos, mayoria168NoMenor, plazosPositivos,
   periodosValidos, derechosRangosValidos, amparoArt15, art18_1NoSuspendible,
   diputacionPositiva, presupuestoAntelacion, alarmaMenorExcepcion]

end CE78
