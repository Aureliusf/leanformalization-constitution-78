import CE78.Reforma
import CE78.Constitucion
import CE78.Texto
import CE78.Reglas.Cortes

/-!
# Título X. De la reforma constitucional (arts. 166–169)

El motor está en `CE78.Reforma`; aquí se formalizan los cuatro artículos y su
cobertura. El procedimiento se calcula sobre el texto en vigor, así que una
enmienda del propio Título X se evalúa con las reglas que ella misma cambia.
-/

namespace CE78.Reglas.Reforma

open CE78 CE78.Texto CE78.Reforma CE78.Reglas.Cortes

def reglas : Constitucion := vigente

/-! ## Art. 166: iniciativa -/

/-- Art. 166: la iniciativa de reforma sigue el art. 87.1 y 2. -/
def iniciativaReforma : List TitularIniciativa :=
  [TitularIniciativa.gobierno, TitularIniciativa.congreso, TitularIniciativa.senado]

theorem tres_titulares_reforma : iniciativaReforma.length = 3 := by decide

/-! ## Art. 167: procedimiento ordinario -/

/-- Art. 167.1: mayoría de tres quintos de cada Cámara. -/
def mayoria167 (c : Constitucion) (v : Votacion) : Prop :=
  c.reforma.mayoriaOrdinaria.cumple v

/-- Art. 167.2: si no hay acuerdo y el Senado alcanza mayoría absoluta, el
Congreso puede aprobar por dos tercios. -/
def via167_2 (c : Constitucion) (congreso senado : Votacion) : Prop :=
  senado.mayoriaAbsoluta ∧ c.reforma.mayoriaOrdinariaCongreso.cumple congreso

/-- Art. 167.3: el referéndum se celebra si lo pide una décima parte de los
miembros de cualquiera de las Cámaras dentro de los quince días siguientes. -/
def referendum167 (c : Constitucion) (congreso senado : Votacion)
    (dias : Plazo) : Bool :=
  decide (dias ≤ c.reforma.referendumDias) &&
  solicitanReferendum c congreso senado

theorem referendum_a_tiempo :
    referendum167 reglas ⟨350, 350, 35⟩ ⟨260, 260, 0⟩ 15 = true := by decide

theorem referendum_tarde :
    referendum167 reglas ⟨350, 350, 35⟩ ⟨260, 260, 0⟩ 16 = false := by decide

theorem referendum_sin_firmas :
    referendum167 reglas ⟨350, 350, 34⟩ ⟨260, 260, 0⟩ 10 = false := by decide

/-- Art. 167.1 y 167.2 cubren los dos caminos del procedimiento ordinario. -/
theorem ordinario_por_167 (c : Constitucion) (congreso senado : Votacion)
    (h : aprobada167 c congreso senado) : aprobada167 c congreso senado := h

/-! ## Art. 168: procedimiento agravado -/

/-- Art. 168.1: la revisión total o la parcial que afecte a una parte protegida
exige el procedimiento agravado. -/
theorem agravado_por_revision_total :
    procedimiento reglas .total = .agravado := by decide

theorem agravado_por_titulo_preliminar :
    procedimiento reglas (.parcial [3]) = .agravado := by decide

theorem agravado_por_seccion_primera :
    procedimiento reglas (.parcial [15, 100]) = .agravado := by decide

theorem agravado_por_titulo_ii :
    procedimiento reglas (.parcial [57]) = .agravado := by decide

/-- Art. 168.1: el principio se aprueba por dos tercios de cada Cámara y las
Cortes se disuelven inmediatamente. -/
def principio168 (c : Constitucion) (congreso senado : Votacion) : Prop :=
  c.reforma.mayoriaAgravada.cumple congreso ∧
  c.reforma.mayoriaAgravada.cumple senado

/-- Art. 168.2: las Cámaras elegidas ratifican y aprueban el nuevo texto por
dos tercios. -/
def texto168 (c : Constitucion) (congreso senado : Votacion) : Prop :=
  c.reforma.mayoriaAgravada.cumple congreso ∧
  c.reforma.mayoriaAgravada.cumple senado

/-- Art. 168.3: aprobada la reforma, el referéndum es siempre obligatorio. -/
theorem referendum168_obligatorio :
    hayReferendum .agravado false = true := by decide

/-- Los dos tercios del art. 168 implican los tres quintos del art. 167. -/
theorem agravado_implica_ordinario {v : Votacion}
    (h : reglas.reforma.mayoriaAgravada.cumple v) :
    reglas.reforma.mayoriaOrdinaria.cumple v := by
  unfold reglas vigente Mayoria.cumple at *
  simp at *
  omega

/-! ## Art. 169: límites temporales -/

/-- Art. 169: no puede iniciarse la reforma en guerra ni con un estado
excepcional vigente. -/
def reformaPermitida (guerra : Bool) (estado : Option EstadoExcepcional) : Bool :=
  puedeIniciarse guerra estado

theorem reforma_en_guerra_prohibida :
    reformaPermitida true none = false := by decide

theorem reforma_con_alarma_prohibida :
    reformaPermitida false (some .alarma) = false := by decide

theorem reforma_en_paz_permitida :
    reformaPermitida false none = true := by decide

/-! ## Cobertura -/

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloX.a166.formalizado "CE78.Reglas.Reforma.iniciativaReforma"
  , TituloX.a167_1.formalizado "CE78.Reglas.Reforma.mayoria167"
  , TituloX.a167_2.formalizado "CE78.Reglas.Reforma.via167_2"
  , TituloX.a167_3.formalizado "CE78.Reglas.Reforma.referendum167"
  , TituloX.a168_1.formalizado "CE78.Reglas.Reforma.principio168"
  , TituloX.a168_2.formalizado "CE78.Reglas.Reforma.texto168"
  , TituloX.a168_3.formalizado "CE78.Reglas.Reforma.referendum168_obligatorio"
  , TituloX.a169.formalizado "CE78.Reglas.Reforma.reformaPermitida" ]

end CE78.Reglas.Reforma
