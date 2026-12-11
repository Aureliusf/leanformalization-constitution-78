import CE78.Nucleo

/-!
# Título III, Capítulo segundo. De la elaboración de las leyes (arts. 81 a 92)

Tipos de normas, leyes orgánicas, delegación legislativa, decretos-leyes,
iniciativa legislativa, tramitación en el Senado, sanción y referéndum.

Fuente: BOE-A-1978-31229, texto consolidado.
-/

namespace CE78.Legislativo

/-- Materias que el texto distingue a efectos de ley orgánica (art. 81.1). -/
inductive Materia where
  | desarrolloDerechosFundamentales
  | estatutoDeAutonomia
  | regimenElectoralGeneral
  | presupuestos
  | tributaria
  | internacional
  | prerrogativaDeGracia
  /-- Materia no enumerada en la primera frase del art. 81.1. -/
  | otra
  /-- Materia que otra parte de la Constitución remite a ley orgánica. -/
  | previstaEnOtraParte
  deriving Repr, DecidableEq

/-- Art. 81.1: materias reservadas a ley orgánica. -/
def reservaLeyOrganica : Materia → Bool
  | .desarrolloDerechosFundamentales => true
  | .estatutoDeAutonomia => true
  | .regimenElectoralGeneral => true
  | .previstaEnOtraParte => true
  | _ => false

/-- Datos del procedimiento legislativo que una reforma puede cambiar. -/
structure DatosLegislativo where
  /-- Art. 81.2: mayoría de la ley orgánica. -/
  mayoriaOrganica : Mayoria
  /-- Art. 86.2: plazo del Congreso para convalidar o derogar un decreto-ley. -/
  plazoDecretoLey : Nat
  /-- Art. 87.3: firmas acreditadas para la iniciativa popular. -/
  firmasIniciativaPopular : Nat
  /-- Art. 90.2: plazo del Senado, en meses. -/
  plazoSenado : Nat
  /-- Art. 90.3: plazo del Senado si el proyecto es urgente, en días naturales. -/
  plazoSenadoUrgente : Nat
  /-- Art. 91: plazo de sanción del Rey, en días. -/
  plazoSancion : Nat
  deriving Repr

/-- El procedimiento legislativo en vigor. -/
def vigente : DatosLegislativo where
  mayoriaOrganica := .absoluta
  plazoDecretoLey := 30
  firmasIniciativaPopular := 500000
  plazoSenado := 2
  plazoSenadoUrgente := 20
  plazoSancion := 15

/-- Art. 81.2: la ley orgánica exige mayoría absoluta del Congreso en votación
final sobre el conjunto. -/
def mayoriaLeyOrganica (d : DatosLegislativo) : Mayoria := d.mayoriaOrganica

/-- Art. 81.1: el desarrollo de los derechos fundamentales exige ley orgánica. -/
theorem derechos_fundamentales_organica :
    reservaLeyOrganica .desarrolloDerechosFundamentales = true := rfl

/-- Art. 81.1: el Estatuto de Autonomía exige ley orgánica. -/
theorem estatuto_organica : reservaLeyOrganica .estatutoDeAutonomia = true := rfl

/-- Art. 81.1: el régimen electoral general exige ley orgánica. -/
theorem electoral_organica : reservaLeyOrganica .regimenElectoralGeneral = true := rfl

/-- Art. 81.1: una materia no enumerada no está reservada por la primera frase,
pero puede estarlo por la cláusula residual si la Constitución la remite a ley
orgánica en otra parte. -/
theorem otra_no_organica : reservaLeyOrganica .otra = false := rfl

/-- Art. 81.1: la cláusula residual ("las demás previstas en la Constitución")
sí reserva a ley orgánica. -/
theorem residual_organica : reservaLeyOrganica .previstaEnOtraParte = true := rfl

/-- Art. 81.2: la mayoría absoluta de la ley orgánica implica mayoría simple. -/
theorem organica_implica_simple {v : Votacion} (he : v.aFavor + v.enContra ≤ v.miembros)
    (h : v.cumple (mayoriaLeyOrganica vigente)) : v.mayoriaSimple := by
  simp only [mayoriaLeyOrganica, vigente, Votacion.cumple, Votacion.mayoriaAbsoluta,
    Votacion.mayoriaSimple] at h ⊢
  omega

/-- Delegación legislativa (arts. 82 y 83). -/
structure Delegacion where
  /-- Art. 82.3: otorgada de forma expresa. -/
  expresa : Bool
  /-- Art. 82.3: para materia concreta. -/
  materiaConcreta : Bool
  /-- Art. 82.3: plazo fijado para su ejercicio (`none` = indeterminado). -/
  plazo : Option Nat
  /-- Art. 82.3: permite subdelegar a autoridades distintas del Gobierno. -/
  subdelega : Bool
  /-- Art. 83 a): autoriza modificar la propia ley de bases. -/
  modificaBases : Bool
  /-- Art. 83 b): faculta para normas retroactivas. -/
  retroactiva : Bool

/-- Arts. 82.3 y 83: una delegación es válida si es expresa, concreta, con
plazo, sin subdelegación, sin modificar su ley de bases y sin retroactividad. -/
def Delegacion.valida (d : Delegacion) : Bool :=
  d.expresa && d.materiaConcreta && d.plazo.isSome && !d.subdelega &&
  !d.modificaBases && !d.retroactiva

/-- Art. 82.3: una delegación implícita no es válida. -/
theorem delegacion_implicita_invalida :
    (Delegacion.valida ⟨false, true, some 1, false, false, false⟩) = false := rfl

/-- Art. 82.3: una delegación por tiempo indeterminado no es válida. -/
theorem delegacion_indeterminada_invalida :
    (Delegacion.valida ⟨true, true, none, false, false, false⟩) = false := rfl

/-- Arts. 82.3 y 83: la delegación completa es válida. -/
theorem delegacion_valida :
    (Delegacion.valida ⟨true, true, some 1, false, false, false⟩) = true := rfl

/-- Art. 86.1: materias excluidas del decreto-ley. -/
inductive MateriaDecretoLey where
  | institucionesBasicas
  | derechosTituloI
  | regimenCCAA
  | derechoElectoralGeneral
  | otra

/-- Art. 86.1: el decreto-ley no puede afectar a estas materias. -/
def afectablePorDecretoLey : MateriaDecretoLey → Bool
  | .institucionesBasicas => false
  | .derechosTituloI => false
  | .regimenCCAA => false
  | .derechoElectoralGeneral => false
  | .otra => true

/-- Art. 86.1: un decreto-ley no puede regular los derechos del Título I. -/
theorem decreto_ley_no_derechos :
    afectablePorDecretoLey .derechosTituloI = false := rfl

/-- Art. 86.2: el Congreso dispone de 30 días para convalidar o derogar. -/
theorem plazo_convalidacion : vigente.plazoDecretoLey = 30 := rfl

/-- Art. 87.3: la iniciativa popular exige al menos 500 000 firmas. -/
theorem firmas_iniciativa_popular (firmas : Nat)
    (h : vigente.firmasIniciativaPopular ≤ firmas) : 500000 ≤ firmas := by
  simpa [vigente] using h

/-- Art. 87.3: la iniciativa popular no procede en materias propias de ley
orgánica, tributarias o internacionales ni sobre la prerrogativa de gracia. -/
def procedeIniciativaPopular : Materia → Bool
  | .desarrolloDerechosFundamentales => false
  | .estatutoDeAutonomia => false
  | .regimenElectoralGeneral => false
  | .tributaria => false
  | .internacional => false
  | .prerrogativaDeGracia => false
  | .previstaEnOtraParte => false
  | _ => true

/-- Art. 87.3: en las materias reservadas a ley orgánica no procede la
iniciativa popular. -/
theorem iniciativa_popular_no_organica (m : Materia)
    (h : reservaLeyOrganica m = true) : procedeIniciativaPopular m = false := by
  cases m <;> simp [reservaLeyOrganica, procedeIniciativaPopular] at h ⊢

/-- Art. 90.2: el Senado dispone de dos meses. -/
theorem plazo_senado : vigente.plazoSenado = 2 := rfl

/-- Art. 90.3: el plazo se reduce a veinte días naturales si el proyecto es
urgente. -/
theorem plazo_senado_urgente : vigente.plazoSenadoUrgente = 20 := rfl

/-- Art. 90.3: el plazo urgente es menor que el ordinario. -/
theorem urgente_menor : vigente.plazoSenadoUrgente < 31 * vigente.plazoSenado := by
  decide

/-- Art. 91: el Rey sanciona en el plazo de quince días. -/
theorem plazo_sancion : vigente.plazoSancion = 15 := rfl

/-- Art. 92.2: el referéndum consultivo lo convoca el Rey a propuesta del
Presidente del Gobierno, autorizada por el Congreso. -/
structure ReferendumConsultivo where
  propuestaPresidente : Bool
  autorizaCongreso : Bool
  convocaRey : Bool

/-- Art. 92.2: el referéndum consultivo exige los tres actos. -/
def ReferendumConsultivo.valido (r : ReferendumConsultivo) : Bool :=
  r.propuestaPresidente && r.autorizaCongreso && r.convocaRey

/-- Art. 92.2: sin autorización del Congreso no hay referéndum. -/
theorem referendum_sin_congreso :
    (ReferendumConsultivo.valido ⟨true, false, true⟩) = false := rfl


/-! ## Tramitación (arts. 84, 85, 88 y 89) -/

/-- Art. 84: el Gobierno puede oponerse a una proposición o enmienda contraria a
una delegación legislativa en vigor. -/
def gobiernoPuedeOponerse (contrariaADelegacion : Bool) : Bool := contrariaADelegacion

/-- Art. 84: el Gobierno puede oponerse si la proposición contradice la
delegación. -/
theorem oposicion_84 : gobiernoPuedeOponerse true = true := rfl

/-- Art. 84: también puede presentarse una proposición para derogar total o
parcialmente la ley de delegación. -/
def puedePedirDerogacionDelegacion : Bool := true

/-- Art. 84: cabe pedir la derogación de la delegación. -/
theorem derogacion_delegacion : puedePedirDerogacionDelegacion = true := rfl

/-- Art. 85: las disposiciones del Gobierno con legislación delegada se llaman
Decretos Legislativos. -/
def nombreLegislacionDelegada : String := "Decreto Legislativo"

/-- Art. 85: el nombre es Decreto Legislativo. -/
theorem nombre_decreto_legislativo : nombreLegislacionDelegada = "Decreto Legislativo" := rfl

/-- Art. 88: los proyectos de ley los aprueba el Consejo de Ministros y los
somete al Congreso con exposición de motivos y antecedentes. -/
structure ProyectoLey where
  aprobadoConsejoMinistros : Bool
  dirigidoAlCongreso : Bool
  exposicionDeMotivos : Bool
  antecedentes : Bool

/-- Art. 88: el proyecto es válido si cumple los cuatro requisitos. -/
def ProyectoLey.valido (p : ProyectoLey) : Bool :=
  p.aprobadoConsejoMinistros && p.dirigidoAlCongreso && p.exposicionDeMotivos &&
  p.antecedentes

/-- Art. 88: un proyecto sin exposición de motivos no es válido. -/
theorem proyecto_sin_exposicion :
    (ProyectoLey.valido ⟨true, true, false, true⟩) = false := rfl

/-- Art. 88: el proyecto completo es válido. -/
theorem proyecto_completo :
    (ProyectoLey.valido ⟨true, true, true, true⟩) = true := rfl

/-- Art. 89.1: la prioridad de los proyectos de ley no impide la iniciativa de
las proposiciones. -/
def prioridadNoImpideIniciativa : Bool := true

/-- Art. 89.1: la prioridad no impide la iniciativa. -/
theorem prioridad_iniciativa : prioridadNoImpideIniciativa = true := rfl

/-- Art. 89.2: las proposiciones tomadas en consideración por el Senado se
remiten al Congreso. -/
def destinoProposicionSenado : String := "Congreso"

/-- Art. 89.2: el destino es el Congreso. -/
theorem proposicion_senado_congreso : destinoProposicionSenado = "Congreso" := rfl

end CE78.Legislativo
