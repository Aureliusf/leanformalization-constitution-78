import CE78.Constitucion
import CE78.Texto

/-!
# Título V. De las relaciones entre el Gobierno y las Cortes Generales
(arts. 108–116)

Control parlamentario, cuestión de confianza (art. 112), moción de censura
(art. 113), disolución (art. 115) y estados excepcionales (art. 116). Los
umbrales salen de `vigente.gobierno` y `vigente.cortes`.
-/

namespace CE78.Reglas.Relaciones

open CE78 CE78.Texto

def reglas : Constitucion := vigente

/-! ## Control parlamentario (arts. 108–111) -/

/-- Art. 108: el Gobierno responde solidariamente ante el Congreso. -/
def respondeAnteElCongreso : Bool := true

/-- Art. 109: las Cámaras pueden recabar información del Gobierno y de las
autoridades del Estado y de las Comunidades Autónomas. -/
def puedeRecabarInformacion (camara : Camara) : Bool :=
  match camara with
  | .congreso => true
  | .senado => true

/-- Art. 111.1: el Gobierno se somete a interpelaciones y preguntas; los
Reglamentos fijan un tiempo mínimo semanal. -/
def tiempoMinimoSemanal : Bool := true

/-- Art. 111.2: toda interpelación puede dar lugar a una moción de posición. -/
def interpelacionPuedeDarMocion : Bool := true

/-! ## Cuestión de confianza (art. 112) -/

/-- Art. 112: la confianza se entiende otorgada con la mayoría simple de los
Diputados. -/
def cuestionDeConfianzaOtorgada (c : Constitucion) (v : Votacion) : Bool :=
  decide (c.cortes.mayoriaConfianza.cumple v)

theorem confianza_simple_basta :
    cuestionDeConfianzaOtorgada reglas ⟨350, 350, 176⟩ = true := by decide

theorem confianza_con_175_no_basta :
    cuestionDeConfianzaOtorgada reglas ⟨350, 350, 175⟩ = false := by decide

/-! ## Moción de censura (art. 113) -/

/-- Art. 113: moción de censura constructiva. -/
structure MocionCensura where
  /-- Diputados que la proponen. -/
  proponentes : Nat
  /-- Diputados de la Cámara. -/
  diputados : Nat
  /-- Incluye candidato a la Presidencia. -/
  incluyeCandidato : Bool
  /-- Días transcurridos desde su presentación. -/
  diasDesdePresentacion : Plazo
  /-- Días en que se presentaron mociones alternativas. -/
  diasAlternativas : Plazo
  /-- Votación de la moción. -/
  votacion : Votacion

/-- Art. 113.2: la moción exige al menos la décima parte de los Diputados y un
candidato. -/
def MocionCensura.proponentesSuficientes (c : Constitucion) (m : MocionCensura) : Bool :=
  decide (c.gobierno.censuraFraccion * m.proponentes ≥ m.diputados)

/-- Art. 113.3: no se vota hasta pasados cinco días; en los dos primeros se
admiten mociones alternativas. -/
def MocionCensura.tramitacionValida (c : Constitucion) (m : MocionCensura) : Bool :=
  decide (c.gobierno.censuraEsperaDias ≤ m.diasDesdePresentacion) &&
  decide (m.diasAlternativas ≤ c.gobierno.censuraAlternativasDias)

/-- Art. 113.1: se adopta por mayoría absoluta del Congreso. -/
def MocionCensura.aprobada (c : Constitucion) (m : MocionCensura) : Bool :=
  decide (c.cortes.mayoriaCensura.cumple m.votacion)

/-- Una moción válida cumple a la vez los requisitos de forma y de votación. -/
def MocionCensura.valida (c : Constitucion) (m : MocionCensura) : Bool :=
  m.proponentesSuficientes c && m.incluyeCandidato && m.tramitacionValida c

theorem mocion_diez_por_ciento :
    (MocionCensura.proponentesSuficientes reglas
      { proponentes := 35, diputados := 350, incluyeCandidato := true,
        diasDesdePresentacion := 5, diasAlternativas := 2,
        votacion := ⟨350, 350, 176⟩ }) = true := by
  decide

theorem mocion_con_34_no_basta :
    (MocionCensura.proponentesSuficientes reglas
      { proponentes := 34, diputados := 350, incluyeCandidato := true,
        diasDesdePresentacion := 5, diasAlternativas := 2,
        votacion := ⟨350, 350, 176⟩ }) = false := by
  decide

theorem mocion_antes_de_cinco_dias :
    (MocionCensura.tramitacionValida reglas
      { proponentes := 35, diputados := 350, incluyeCandidato := true,
        diasDesdePresentacion := 4, diasAlternativas := 2,
        votacion := ⟨350, 350, 176⟩ }) = false := by
  decide

/-- Art. 114.2: aprobada la moción, el candidato se entiende investido. -/
theorem candidato_investido (c : Constitucion) (m : MocionCensura)
    (h : m.aprobada c = true) : c.cortes.mayoriaCensura.cumple m.votacion := by
  unfold MocionCensura.aprobada at h
  exact of_decide_eq_true h

/-! ## Disolución (art. 115) -/

/-- Art. 115: la disolución la propone el Presidente y la decreta el Rey. -/
structure Disolucion where
  /-- Hay propuesta del Presidente. -/
  propuestaPresidente : Bool
  /-- Está en trámite una moción de censura. -/
  enTramiteCensura : Bool
  /-- Años desde la disolución anterior. -/
  aniosDesdeAnterior : Nat
  /-- La disolución se acuerda por el art. 99.5. -/
  porArt99_5 : Bool

/-- Art. 115.2–3: no cabe disolución con una moción de censura en trámite ni
antes de un año, salvo el art. 99.5. -/
def Disolucion.procede (c : Constitucion) (d : Disolucion) : Bool :=
  d.propuestaPresidente && !d.enTramiteCensura &&
  (d.porArt99_5 || decide (c.gobierno.disolucionEsperaAnios ≤ d.aniosDesdeAnterior))

theorem disolucion_con_censura_no_procede :
    (Disolucion.procede reglas
      { propuestaPresidente := true, enTramiteCensura := true,
        aniosDesdeAnterior := 2, porArt99_5 := false }) = false := by
  decide

theorem disolucion_antes_de_un_anio_no_procede :
    (Disolucion.procede reglas
      { propuestaPresidente := true, enTramiteCensura := false,
        aniosDesdeAnterior := 0, porArt99_5 := false }) = false := by
  decide

theorem disolucion_art99_5_procede :
    (Disolucion.procede reglas
      { propuestaPresidente := true, enTramiteCensura := false,
        aniosDesdeAnterior := 0, porArt99_5 := true }) = true := by
  decide

/-! ## Estados excepcionales (art. 116) -/

/-- Art. 116.2: el estado de alarma dura como máximo quince días y solo se
prorroga con autorización del Congreso.

INTERPRETACIÓN: el texto no fija la duración de la prórroga, solo exige la
autorización del Congreso. Se modela cualquier duración autorizada, sin
imponer un segundo plazo de quince días. Se rechaza leer la prórroga como
necesariamente igual al plazo inicial. -/
def alarmaValida (c : Constitucion) (dias : Plazo) (prorrogaAutorizada : Bool) : Bool :=
  decide (dias ≤ c.gobierno.alarmaDias) || prorrogaAutorizada

/-- Art. 116.3: el estado de excepción dura como máximo treinta días,
prorrogables por otro plazo igual con los mismos requisitos. -/
def excepcionValida (c : Constitucion) (dias : Plazo) (prorrogaAutorizada : Bool) : Bool :=
  decide (dias ≤ c.gobierno.excepcionDias) ||
  (prorrogaAutorizada &&
    decide (dias ≤ c.gobierno.excepcionDias + c.gobierno.excepcionProrrogaDias))

/-- Art. 116.4: el estado de sitio lo declara el Congreso por mayoría absoluta
a propuesta del Gobierno; el Congreso fija su duración. -/
def sitioValido (c : Constitucion) (v : Votacion) (propuestaGobierno : Bool) : Bool :=
  propuestaGobierno && decide (c.cortes.mayoriaEstadoSitio.cumple v)

theorem alarma_quince_dias : alarmaValida reglas 15 false = true := by decide
theorem alarma_sin_prorroga_dieci6 : alarmaValida reglas 16 false = false := by decide
theorem alarma_prorrogada_treinta : alarmaValida reglas 30 true = true := by decide
theorem alarma_prorrogada_larga : alarmaValida reglas 90 true = true := by decide
theorem excepcion_treinta : excepcionValida reglas 30 false = true := by decide
theorem excepcion_prorrogada_sesenta : excepcionValida reglas 60 true = true := by decide
theorem excepcion_sesenta_sin_prorroga : excepcionValida reglas 60 false = false := by decide

theorem sitio_absoluta :
    sitioValido reglas ⟨350, 350, 176⟩ true = true := by decide

theorem sitio_sin_propuesta :
    sitioValido reglas ⟨350, 350, 176⟩ false = false := by decide

/-- Art. 116.5: mientras esté declarado un estado excepcional no puede
disolverse el Congreso. -/
def disolucionPermitida (estado : Option EstadoExcepcional) : Bool :=
  estado.isNone

theorem con_estado_no_hay_disolucion :
    disolucionPermitida (some .excepcion) = false := by decide

theorem sin_estado_hay_disolucion : disolucionPermitida none = true := by decide

/-! ## Cobertura -/

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloV.a108.declarativo "responsabilidad política solidaria: regla institucional"
  , TituloV.a109.declarativo "deber de información: regla institucional"
  , TituloV.a110_1.declarativo "presencia de miembros del Gobierno: remite al Reglamento"
  , TituloV.a110_2.declarativo "acceso a las sesiones: remite al Reglamento"
  , TituloV.a111_1.declarativo "tiempo mínimo semanal: remite a los Reglamentos"
  , TituloV.a111_2.declarativo "moción de posición: potestad de la Cámara"
  , TituloV.a112.formalizado "CE78.Reglas.Relaciones.cuestionDeConfianzaOtorgada"
  , TituloV.a113_1.formalizado "CE78.Reglas.Relaciones.MocionCensura.aprobada"
  , TituloV.a113_2.formalizado "CE78.Reglas.Relaciones.MocionCensura.proponentesSuficientes"
  , TituloV.a113_3.formalizado "CE78.Reglas.Relaciones.MocionCensura.tramitacionValida"
  , TituloV.a113_4.declarativo "mociones alternativas: remite al Reglamento"
  , TituloV.a114_1.declarativo "dimisión y nuevo art. 99: remite al procedimiento"
  , TituloV.a114_2.formalizado "CE78.Reglas.Relaciones.candidato_investido"
  , TituloV.a115_1.formalizado "CE78.Reglas.Relaciones.Disolucion.procede"
  , TituloV.a115_2.formalizado "CE78.Reglas.Relaciones.Disolucion.procede"
  , TituloV.a115_3.formalizado "CE78.Reglas.Relaciones.Disolucion.procede"
  , TituloV.a116_1.declarativo "ley orgánica de los estados: remite a la ley"
  , TituloV.a116_2.formalizado "CE78.Reglas.Relaciones.alarmaValida"
  , TituloV.a116_3.formalizado "CE78.Reglas.Relaciones.excepcionValida"
  , TituloV.a116_4.formalizado "CE78.Reglas.Relaciones.sitioValido"
  , TituloV.a116_5.formalizado "CE78.Reglas.Relaciones.disolucionPermitida"
  , TituloV.a116_5_2.declarativo "Diputación Permanente durante el mandato: art. 78"
  , TituloV.a116_6.declarativo "comparecencia del Gobierno: remite al Reglamento" ]

end CE78.Reglas.Relaciones
