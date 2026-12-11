import CE78.Cobertura

/-!
# Título III, Capítulo segundo. De la elaboración de las leyes (arts. 81–92)

Qué materias son de ley orgánica y con qué mayoría se aprueban, cuándo es
válida una delegación legislativa, qué puede regular un decreto-ley y qué le
pasa a los treinta días, quién tiene la iniciativa, cómo resuelve el art. 90
el desacuerdo entre Congreso y Senado, y quién interviene en la sanción y en
el referéndum consultivo.

Sigue la forma de `CE78.TituloX`: `Reglas`, `vigente`, funciones sobre
`Reglas`, teoremas, `invariantes`, `cobertura`.
-/

namespace CE78.TituloIII.Leyes

/-! ## Tiempo transcurrido

Los arts. 86, 90 y 91 mezclan plazos en días y en meses. Un mes no tiene un
número fijo de días, así que el tiempo transcurrido se da con las dos
medidas. Son tipos auxiliares, sin cita. -/

/-- Tiempo transcurrido desde un hecho, contado de fecha a fecha: meses
completos, días que sobran tras el último mes completo y días naturales en
total. -/
structure Lapso where
  meses : Nat
  resto : Nat
  dias : Nat
  deriving DecidableEq, Repr

/-- El lapso es coherente con el calendario: un mes tiene entre 28 y 31 días
y el resto no llega a un mes. -/
abbrev Lapso.coherente (t : Lapso) : Prop :=
  t.resto ≤ 30 ∧ 28 * t.meses + t.resto ≤ t.dias ∧ t.dias ≤ 31 * t.meses + t.resto

/-- El lapso cae dentro del plazo, último día incluido. Los plazos en horas
se comparan con granularidad de un día. -/
def dentroDe (p : Plazo) (t : Lapso) : Bool :=
  match p.unidad with
  | .horas => decide (24 * t.dias ≤ p.cantidad)
  | .dias => decide (t.dias ≤ p.cantidad)
  | .meses => decide (t.meses < p.cantidad ∨ (t.meses = p.cantidad ∧ t.resto = 0))
  | .anios => decide (t.meses < 12 * p.cantidad ∨ (t.meses = 12 * p.cantidad ∧ t.resto = 0))

/-- Ha transcurrido el plazo entero. -/
def transcurrido (p : Plazo) (t : Lapso) : Bool :=
  match p.unidad with
  | .horas => decide (24 * t.dias ≥ p.cantidad)
  | .dias => decide (t.dias ≥ p.cantidad)
  | .meses => decide (t.meses ≥ p.cantidad)
  | .anios => decide (t.meses ≥ 12 * p.cantidad)

/-- Días naturales que como mínimo dura el plazo. -/
def diasMin (p : Plazo) : Nat :=
  match p.unidad with
  | .horas => p.cantidad / 24
  | .dias => p.cantidad
  | .meses => 28 * p.cantidad
  | .anios => 365 * p.cantidad

/-- Días naturales que como máximo dura el plazo. -/
def diasMax (p : Plazo) : Nat :=
  match p.unidad with
  | .horas => p.cantidad / 24 + 1
  | .dias => p.cantidad
  | .meses => 31 * p.cantidad
  | .anios => 366 * p.cantidad

/-- Un plazo de `k` meses se agota como muy tarde a los `31 k` días. -/
theorem dias_le_of_dentro_meses {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : dentroDe (meses k) t) : t.dias ≤ 31 * k := by
  simp [dentroDe] at h
  obtain ⟨h1, _, h3⟩ := hc
  omega

/-- `k` meses no transcurren antes de `28 k` días. -/
theorem dias_ge_of_transcurrido_meses {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : transcurrido (meses k) t) : t.dias ≥ 28 * k := by
  simp [transcurrido] at h
  obtain ⟨_, h2, _⟩ := hc
  omega

/-- A los `31 k` días han transcurrido `k` meses. -/
theorem transcurrido_meses_of_dias {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : t.dias ≥ 31 * k) : transcurrido (meses k) t = true := by
  simp [transcurrido]
  obtain ⟨h1, _, h3⟩ := hc
  omega

/-- Pasados `31 k` días ya no se está dentro de un plazo de `k` meses. -/
theorem fuera_meses_of_dias {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : t.dias > 31 * k) : dentroDe (meses k) t = false := by
  cases hd : dentroDe (meses k) t with
  | false => rfl
  | true => have := dias_le_of_dentro_meses hc hd; omega

/-- Mayoría que un órgano no vacío puede reunir votando todos a favor. Una
fracción mayor que la unidad no lo es. -/
def superable : Mayoria → Bool
  | .simple => true
  | .absoluta => true
  | .fraccion num den => decide (num ≤ den)

/-- Una mayoría superable se alcanza por unanimidad. -/
theorem alcanzada_unanime {m : Mayoria} {n : Nat} (hs : superable m) (hn : n > 0) :
    m.alcanzada ⟨n, n, n, 0⟩ = true := by
  cases m with
  | simple => simp; omega
  | absoluta => simp; omega
  | fraccion num den =>
    simp [superable] at hs ⊢
    exact Nat.mul_le_mul_right n hs

/-! ## Materias -/

/-- Materias que los arts. 81.1, 86.1 y 87.3 nombran para reservarlas o
excluirlas.

INTERPRETACIÓN (arts. 81.1 y 86.1): el "régimen electoral general" del
art. 81.1 y el "Derecho electoral general" del art. 86.1 son materias
distintas en el modelo, porque el texto usa palabras distintas. Se rechaza
identificarlas, que haría coincidir sin apoyo literal la reserva de ley
orgánica con el límite del decreto-ley. -/
inductive Materia where
  /-- Art. 81.1: desarrollo de los derechos fundamentales y de las libertades
  públicas. -/
  | desarrolloDerechosFundamentales
  /-- Art. 81.1: aprobación de los Estatutos de Autonomía. -/
  | estatutosAutonomia
  /-- Art. 81.1: régimen electoral general. -/
  | regimenElectoralGeneral
  /-- Art. 81.1, "las demás previstas en la Constitución": la materia que el
  apartado `r` reserva a ley orgánica. -/
  | reservada (r : Ref)
  /-- Art. 86.1: ordenamiento de las instituciones básicas del Estado. -/
  | institucionesBasicas
  /-- Art. 86.1: régimen de las Comunidades Autónomas. -/
  | regimenComunidadesAutonomas
  /-- Art. 86.1: Derecho electoral general. -/
  | derechoElectoralGeneral
  /-- Art. 87.3: materias tributarias. -/
  | tributaria
  /-- Art. 87.3: materias de carácter internacional. -/
  | internacional
  /-- Art. 87.3: prerrogativa de gracia. -/
  | prerrogativaGracia
  /-- Cualquier otra materia. -/
  | otra
  deriving DecidableEq, Repr

/-- Art. 81.2: operaciones sobre una ley orgánica. -/
inductive Operacion where
  | aprobacion | modificacion | derogacion
  deriving DecidableEq, Repr

/-- Art. 82.2: objeto de la delegación legislativa. -/
inductive ObjetoDelegacion where
  /-- Formación de textos articulados. -/
  | textoArticulado
  /-- Refundición de varios textos legales en uno solo. -/
  | refundicion
  deriving DecidableEq, Repr

/-- Art. 82.2: ley que otorga la delegación. -/
inductive FormaDelegacion where
  | leyDeBases | leyOrdinaria
  deriving DecidableEq, Repr

/-- Art. 82.3: requisitos de toda delegación. -/
inductive Requisito where
  /-- "de forma expresa", nunca "de modo implícito". -/
  | expresa
  /-- "para materia concreta". -/
  | materiaConcreta
  /-- "con fijación del plazo", nunca "por tiempo indeterminado". -/
  | plazoFijado
  /-- No permite subdelegar en autoridades distintas del Gobierno. -/
  | sinSubdelegacion
  deriving DecidableEq, Repr

/-- Art. 83: cláusulas que una ley de bases puede pretender incluir. -/
inductive ClausulaBases where
  /-- Art. 83 a): autorizar la modificación de la propia ley de bases. -/
  | modificarLaPropiaLey
  /-- Art. 83 b): facultar para dictar normas con carácter retroactivo. -/
  | retroactividad
  deriving DecidableEq, Repr

/-- Art. 82.5: alcance de la autorización para refundir. -/
inductive AlcanceRefundicion where
  /-- Mera formulación de un texto único. -/
  | textoUnico
  /-- Incluye regularizar, aclarar y armonizar los textos. -/
  | regularizarAclararArmonizar
  deriving DecidableEq, Repr

/-- Arts. 84 y 88: clases de iniciativa en tramitación. -/
inductive Iniciativa where
  | proyectoDeLey | proposicionDeLey | enmienda
  deriving DecidableEq, Repr

/-- Art. 87.2: vías abiertas a las Asambleas de las Comunidades Autónomas. -/
inductive ViaAsamblea where
  /-- Solicitar del Gobierno la adopción de un proyecto de ley. -/
  | solicitarProyectoAlGobierno
  /-- Remitir a la Mesa del Congreso una proposición de ley. -/
  | remitirProposicionAlCongreso
  deriving DecidableEq, Repr

/-- Art. 88: lo que acompaña a un proyecto de ley. -/
inductive Acompanamiento where
  | exposicionDeMotivos | antecedentes
  deriving DecidableEq, Repr

/-- Art. 91: actos del Rey sobre la ley aprobada. -/
inductive ActoRegio where
  | sancion | promulgacion | ordenDePublicacion
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Capítulo segundo del Título III como datos. Una enmienda
las cambia sustituyendo campos. -/
structure Reglas where
  /-- Art. 81.1: materias de ley orgánica que el apartado enumera. -/
  materiasOrganicas : List Materia
  /-- Art. 81.1: también lo son "las demás previstas en la Constitución". -/
  organicasDemasPrevistas : Bool
  /-- Art. 81.2: operaciones que exigen la mayoría reforzada. -/
  operacionesOrganicas : List Operacion
  /-- Art. 81.2: mayoría exigida. -/
  mayoriaOrganica : Mayoria
  /-- Art. 81.2: Cámara en la que se exige. -/
  camaraOrganica : Organo
  /-- Art. 81.2: la mayoría se mide en una votación final sobre el conjunto
  del proyecto. -/
  votacionFinalConjunto : Bool
  /-- Art. 82.1: quién delega. -/
  delegante : Organo
  /-- Art. 82.1: en quién se delega. -/
  delegado : Organo
  /-- Art. 82.1: la delegación no alcanza a las materias del art. 81. -/
  delegacionExcluyeOrganicas : Bool
  /-- Art. 82.2: forma de la delegación para formar textos articulados. -/
  formaTextoArticulado : FormaDelegacion
  /-- Art. 82.2: forma de la delegación para refundir textos legales. -/
  formaRefundicion : FormaDelegacion
  /-- Art. 82.3: requisitos de la delegación. -/
  requisitosDelegacion : List Requisito
  /-- Art. 82.3: la delegación se agota con la publicación de la norma. -/
  agotaPorUso : Bool
  /-- Art. 82.4: la ley de bases delimita objeto y alcance y fija principios
  y criterios. -/
  basesDelimitan : Bool
  /-- Art. 82.5: la autorización para refundir determina el ámbito normativo
  y especifica su alcance. -/
  refundicionDeterminaAmbito : Bool
  /-- Art. 82.6: el control de la legislación delegada corresponde a los
  Tribunales. -/
  controlDelegacion : Organo
  /-- Art. 82.6: las leyes de delegación pueden añadir fórmulas de control. -/
  controlAdicionalPermitido : Bool
  /-- Art. 83: lo que una ley de bases no puede hacer en ningún caso. -/
  prohibidoEnBases : List ClausulaBases
  /-- Art. 84: quién puede oponerse a la tramitación. -/
  organoOposicion : Organo
  /-- Art. 84: iniciativas a las que puede oponerse. -/
  oponibles : List Iniciativa
  /-- Art. 84: tras la oposición cabe una proposición de ley para derogar,
  total o parcialmente, la ley de delegación. -/
  derogacionTrasOposicion : Bool
  /-- Art. 85: título de las disposiciones con legislación delegada. -/
  tituloLegislacionDelegada : Norma
  /-- Art. 86.1: quién dicta decretos-leyes. -/
  organoDecretoLey : Organo
  /-- Art. 86.1: presupuesto habilitante, la "extraordinaria y urgente
  necesidad". -/
  exigeNecesidad : Bool
  /-- Art. 86.1: partes de la Constitución cuyos derechos, deberes y
  libertades no puede afectar un decreto-ley. -/
  partesVedadasDecretoLey : List Parte
  /-- Art. 86.1: materias que no puede afectar un decreto-ley. -/
  materiasVedadasDecretoLey : List Materia
  /-- Art. 86.2: Cámara que convalida o deroga. -/
  camaraConvalidacion : Organo
  /-- Art. 86.2: plazo desde la promulgación. -/
  plazoConvalidacion : Plazo
  /-- Art. 86.2: mayoría de la votación de totalidad. -/
  mayoriaConvalidacion : Mayoria
  /-- Art. 86.2: el Congreso se convoca al efecto si no está reunido. -/
  convocatoriaAlEfecto : Bool
  /-- Art. 86.2: norma que fija el procedimiento especial y sumario. -/
  normaProcedimientoDecretoLey : Norma
  /-- Art. 86.3: durante el plazo cabe tramitarlo como proyecto de ley por el
  procedimiento de urgencia. -/
  tramitableComoProyecto : Bool
  /-- Art. 87.1: titulares de la iniciativa legislativa. -/
  iniciativa : List Organo
  /-- Art. 87.2: vías de las Asambleas de las Comunidades Autónomas. -/
  viasAsambleas : List ViaAsamblea
  /-- Art. 87.2: máximo de miembros de la Asamblea delegados ante el
  Congreso. -/
  maxDelegados : Nat
  /-- Art. 87.3: clase de ley que regula la iniciativa popular. -/
  normaIniciativaPopular : Norma
  /-- Art. 87.3: mínimo de firmas acreditadas. -/
  minFirmas : Nat
  /-- Art. 87.3: la iniciativa popular no procede en materias propias de ley
  orgánica. -/
  popularExcluyeOrganicas : Bool
  /-- Art. 87.3: las demás materias excluidas de la iniciativa popular. -/
  materiasExcluidasPopular : List Materia
  /-- Art. 88: órgano que aprueba los proyectos de ley. -/
  organoProyectos : Organo
  /-- Art. 88: Cámara a la que se someten. -/
  camaraProyectos : Organo
  /-- Art. 88: lo que debe acompañarlos. -/
  acompanamiento : List Acompanamiento
  /-- Art. 89.1: norma que regula la tramitación de las proposiciones. -/
  normaProposiciones : Norma
  /-- Art. 89.1: los proyectos de ley tienen prioridad. -/
  prioridadProyectos : Bool
  /-- Art. 89.1: esa prioridad no impide el ejercicio de la iniciativa. -/
  prioridadImpideIniciativa : Bool
  /-- Art. 89.2: Cámara a la que se remiten las proposiciones que toma en
  consideración el Senado. -/
  camaraProposicionesSenado : Organo
  /-- Art. 87.2: Cámara a cuya Mesa remiten sus proposiciones las Asambleas. -/
  camaraProposicionesAsambleas : Organo
  /-- Art. 90.1: clases de proyecto a las que se aplica la tramitación. -/
  clasesBicamerales : List Norma
  /-- Art. 90.1: Cámara que aprueba primero. -/
  camaraPrimera : Organo
  /-- Art. 90.1: Cámara que delibera después. -/
  camaraSegunda : Organo
  /-- Art. 90.2: plazo del Senado desde la recepción del texto. -/
  plazoSenado : Plazo
  /-- Art. 90.2: veto y enmiendas van en mensaje motivado. -/
  mensajeMotivado : Bool
  /-- Art. 90.2: mayoría del Senado para aprobar el veto. -/
  mayoriaVeto : Mayoria
  /-- Art. 90.2: mayoría del Congreso para ratificar el texto inicial. -/
  mayoriaLevantamiento : Mayoria
  /-- Art. 90.2: tiempo desde la interposición del veto tras el cual basta
  la mayoría tardía. -/
  esperaLevantamiento : Plazo
  /-- Art. 90.2: mayoría del Congreso transcurrida la espera. -/
  mayoriaLevantamientoTardio : Mayoria
  /-- Art. 90.2: mayoría del Congreso para aceptar una enmienda. -/
  mayoriaEnmiendas : Mayoria
  /-- Art. 90.3: plazo del Senado en los proyectos urgentes, en días
  naturales. -/
  plazoSenadoUrgente : Plazo
  /-- Art. 90.3: quién puede declarar urgente un proyecto. -/
  declarantesUrgencia : List Organo
  /-- Art. 91: quién sanciona. -/
  organoSancion : Organo
  /-- Art. 91: plazo de la sanción. -/
  plazoSancion : Plazo
  /-- Art. 91: actos del Rey, en su orden. -/
  actosRegios : List ActoRegio
  /-- Art. 92.1: el referéndum es consultivo. -/
  referendumConsultivo : Bool
  /-- Art. 92.1: a quién se consulta ("todos los ciudadanos"). -/
  cuerpoReferendum : Organo
  /-- Art. 92.2: quién convoca. -/
  convocaReferendum : Organo
  /-- Art. 92.2: quién propone. -/
  proponeReferendum : Organo
  /-- Art. 92.2: quién autoriza la propuesta, antes de la convocatoria. -/
  autorizaReferendum : Organo
  /-- Art. 92.3: clase de ley que regula las modalidades de referéndum. -/
  normaReferendum : Norma
  deriving Repr

/-- El Capítulo segundo del Título III en vigor.

INTERPRETACIÓN (art. 86.2): el apartado no fija la mayoría de la votación de
totalidad; se aplica la regla general del art. 79.2 (mayoría simple). Se
rechaza exigir mayoría absoluta, que el texto pide cuando la quiere
(arts. 81.2 y 90.2).

INTERPRETACIÓN (art. 86.1): "los derechos, deberes y libertades de los
ciudadanos regulados en el Título I" se registra como el Título I entero. Se
rechaza limitarlo a su Capítulo segundo, cuya rúbrica es "Derechos y
libertades", porque el texto cita el Título y no el Capítulo.

INTERPRETACIÓN (art. 87.1): el apartado nombra al Gobierno, al Congreso y al
Senado. Las Asambleas autonómicas (art. 87.2) y los firmantes de una
iniciativa popular (art. 87.3) no están en la lista: el art. 87.2 les da la
facultad de "solicitar" o "remitir", no "la iniciativa legislativa". Se
rechaza incluirlos como titulares.

INTERPRETACIÓN (art. 90.2): la espera de dos meses para ratificar por
mayoría simple corre "desde la interposición" del veto. Se rechaza contarla
desde la recepción del texto por el Senado. -/
def vigente : Reglas where
  materiasOrganicas := [.desarrolloDerechosFundamentales, .estatutosAutonomia,
    .regimenElectoralGeneral]
  organicasDemasPrevistas := true
  operacionesOrganicas := [.aprobacion, .modificacion, .derogacion]
  mayoriaOrganica := .absoluta
  camaraOrganica := .congreso
  votacionFinalConjunto := true
  delegante := .cortesGenerales
  delegado := .gobierno
  delegacionExcluyeOrganicas := true
  formaTextoArticulado := .leyDeBases
  formaRefundicion := .leyOrdinaria
  requisitosDelegacion := [.expresa, .materiaConcreta, .plazoFijado, .sinSubdelegacion]
  agotaPorUso := true
  basesDelimitan := true
  refundicionDeterminaAmbito := true
  controlDelegacion := .juecesYTribunales
  controlAdicionalPermitido := true
  prohibidoEnBases := [.modificarLaPropiaLey, .retroactividad]
  organoOposicion := .gobierno
  oponibles := [.proposicionDeLey, .enmienda]
  derogacionTrasOposicion := true
  tituloLegislacionDelegada := .decretoLegislativo
  organoDecretoLey := .gobierno
  exigeNecesidad := true
  partesVedadasDecretoLey := [.titulo 1]
  materiasVedadasDecretoLey := [.institucionesBasicas, .regimenComunidadesAutonomas,
    .derechoElectoralGeneral]
  camaraConvalidacion := .congreso
  plazoConvalidacion := dias 30
  mayoriaConvalidacion := .simple
  convocatoriaAlEfecto := true
  normaProcedimientoDecretoLey := .reglamentoParlamentario
  tramitableComoProyecto := true
  iniciativa := [.gobierno, .congreso, .senado]
  viasAsambleas := [.solicitarProyectoAlGobierno, .remitirProposicionAlCongreso]
  maxDelegados := 3
  normaIniciativaPopular := .leyOrganica
  minFirmas := 500000
  popularExcluyeOrganicas := true
  materiasExcluidasPopular := [.tributaria, .internacional, .prerrogativaGracia]
  organoProyectos := .consejoMinistros
  camaraProyectos := .congreso
  acompanamiento := [.exposicionDeMotivos, .antecedentes]
  normaProposiciones := .reglamentoParlamentario
  prioridadProyectos := true
  prioridadImpideIniciativa := false
  camaraProposicionesSenado := .congreso
  camaraProposicionesAsambleas := .congreso
  clasesBicamerales := [.leyOrdinaria, .leyOrganica]
  camaraPrimera := .congreso
  camaraSegunda := .senado
  plazoSenado := meses 2
  mensajeMotivado := true
  mayoriaVeto := .absoluta
  mayoriaLevantamiento := .absoluta
  esperaLevantamiento := meses 2
  mayoriaLevantamientoTardio := .simple
  mayoriaEnmiendas := .simple
  plazoSenadoUrgente := dias 20
  declarantesUrgencia := [.gobierno, .congreso]
  organoSancion := .rey
  plazoSancion := dias 15
  actosRegios := [.sancion, .promulgacion, .ordenDePublicacion]
  referendumConsultivo := true
  cuerpoReferendum := .cuerpoElectoral
  convocaReferendum := .rey
  proponeReferendum := .presidenteGobierno
  autorizaReferendum := .congreso
  normaReferendum := .leyOrganica

/-! ## Leyes orgánicas (art. 81) -/

/-- Art. 81.1: reservas de ley orgánica que hace este mismo Capítulo
(arts. 87.3 y 92.3). -/
def Reglas.reservasPropias (r : Reglas) : List Ref :=
  (if r.normaIniciativaPopular = .leyOrganica then [art 87 3] else []) ++
  (if r.normaReferendum = .leyOrganica then [art 92 3] else [])

/-- Art. 81.1: ¿es la materia propia de ley orgánica? `otras` son los
apartados de los demás Títulos que reservan una materia a ley orgánica.

INTERPRETACIÓN: "las demás previstas en la Constitución" son solo las
materias que un apartado concreto remite a ley orgánica. Se rechaza una
reserva abierta que el legislador pueda ampliar. -/
def Reglas.esOrganica (r : Reglas) (otras : List Ref) : Materia → Bool
  | .reservada ref => r.organicasDemasPrevistas &&
      (r.reservasPropias.contains ref || otras.contains ref)
  | m => r.materiasOrganicas.contains m

/-- Art. 81.2: ¿exige la operación sobre esta clase de norma la mayoría
reforzada? -/
def Reglas.exigeMayoriaOrganica (r : Reglas) (n : Norma) (op : Operacion) : Bool :=
  n == .leyOrganica && r.operacionesOrganicas.contains op

/-- Art. 81.2: la votación del Congreso aprueba, modifica o deroga la ley
orgánica. `finalSobreConjunto` dice si es la votación final sobre el conjunto
del proyecto.

INTERPRETACIÓN: la mayoría absoluta se exige solo en el Congreso y solo en
esa votación. Se rechaza exigirla también en el Senado o en las votaciones
de cada artículo. -/
def Reglas.apruebaOrganica (r : Reglas) (v : Votacion) (finalSobreConjunto : Bool) : Bool :=
  r.mayoriaOrganica.alcanzada v && (!r.votacionFinalConjunto || finalSobreConjunto)

/-! ## Delegación legislativa (arts. 82–85) -/

/-- Una ley de delegación, con lo que los arts. 82 y 83 miran de ella. -/
structure Delegacion where
  /-- Art. 82.1: quién la otorga. -/
  delegante : Organo
  /-- Art. 82.1: a quién. -/
  delegado : Organo
  /-- Art. 82.1: "materias determinadas" sobre las que versa. -/
  materias : List Materia
  /-- Art. 82.2: para qué se delega. -/
  objeto : ObjetoDelegacion
  /-- Art. 82.2: ley que la otorga. -/
  forma : FormaDelegacion
  /-- Art. 82.3: otorgada de forma expresa. -/
  expresa : Bool
  /-- Art. 82.3: para materia concreta. -/
  materiaConcreta : Bool
  /-- Art. 82.3: plazo para su ejercicio, en días desde la entrada en vigor
  de la ley de delegación; `none` si es por tiempo indeterminado. -/
  plazoDias : Option Nat
  /-- Art. 82.3: permite subdelegar en autoridades distintas del Gobierno. -/
  permiteSubdelegar : Bool
  /-- Art. 82.4: delimita con precisión objeto y alcance. -/
  delimitaObjetoYAlcance : Bool
  /-- Art. 82.4: fija los principios y criterios. -/
  fijaPrincipiosYCriterios : Bool
  /-- Art. 82.5: determina el ámbito normativo. -/
  determinaAmbito : Bool
  /-- Art. 82.5: alcance de la refundición que especifica, si lo hace. -/
  alcanceRefundicion : Option AlcanceRefundicion
  /-- Art. 82.6: establece fórmulas adicionales de control. -/
  controlAdicional : Bool
  /-- Art. 83: cláusulas vedadas que contiene. -/
  clausulas : List ClausulaBases
  deriving Repr

/-- Art. 82.3: ¿cumple la delegación el requisito? -/
def Delegacion.cumple (d : Delegacion) : Requisito → Bool
  | .expresa => d.expresa
  | .materiaConcreta => d.materiaConcreta
  | .plazoFijado => d.plazoDias.isSome
  | .sinSubdelegacion => !d.permiteSubdelegar

/-- Art. 82.2: forma que corresponde a cada objeto. -/
def Reglas.formaPara (r : Reglas) : ObjetoDelegacion → FormaDelegacion
  | .textoArticulado => r.formaTextoArticulado
  | .refundicion => r.formaRefundicion

/-- Art. 82.1: la delegación la otorgan las Cortes al Gobierno, sobre
materias determinadas y ninguna de ley orgánica. -/
def Reglas.delegacionEnAmbito (r : Reglas) (otras : List Ref) (d : Delegacion) : Bool :=
  d.delegante == r.delegante && d.delegado == r.delegado && !d.materias.isEmpty &&
  d.materias.all fun m => !(r.delegacionExcluyeOrganicas && r.esOrganica otras m)

/-- Arts. 82.4, 82.5 y 83: contenido que la ley de delegación debe tener, o
no puede tener, según su forma.

INTERPRETACIÓN (art. 83): las prohibiciones se aplican a "las leyes de
bases", no a la ley ordinaria que autoriza una refundición. Se rechaza
extenderlas por analogía. -/
def Reglas.contenidoValido (r : Reglas) (d : Delegacion) : Bool :=
  match d.forma with
  | .leyDeBases =>
      (!r.basesDelimitan || (d.delimitaObjetoYAlcance && d.fijaPrincipiosYCriterios)) &&
      d.clausulas.all (!r.prohibidoEnBases.contains ·)
  | .leyOrdinaria =>
      !r.refundicionDeterminaAmbito || (d.determinaAmbito && d.alcanceRefundicion.isSome)

/-- Arts. 82 y 83: la delegación es válida. `otras` son las reservas de ley
orgánica de los demás Títulos (ver `Reglas.esOrganica`). -/
def Reglas.delegacionValida (r : Reglas) (otras : List Ref) (d : Delegacion) : Bool :=
  r.delegacionEnAmbito otras d &&
  d.forma == r.formaPara d.objeto &&
  r.requisitosDelegacion.all d.cumple &&
  (r.controlAdicionalPermitido || !d.controlAdicional) &&
  r.contenidoValido d

/-- Art. 82.3: la delegación sigue en vigor el día `dia` (contado desde la
entrada en vigor de la ley de delegación) si es válida, está en plazo y el
Gobierno no la ha usado ya. `publicaciones` cuenta las normas publicadas en
su ejercicio.

INTERPRETACIÓN: una sola publicación agota la delegación entera. Se rechaza
que el Gobierno pueda publicar después versiones corregidas al amparo de la
misma ley. -/
def Reglas.delegacionEnVigor (r : Reglas) (otras : List Ref) (d : Delegacion)
    (publicaciones dia : Nat) : Bool :=
  r.delegacionValida otras d &&
  (!r.agotaPorUso || publicaciones == 0) &&
  (match d.plazoDias with
    | some p => decide (dia ≤ p)
    | none => !r.requisitosDelegacion.contains .plazoFijado)

/-- Art. 84: ¿puede el Gobierno oponerse a la tramitación de la iniciativa?
Solo si es contraria a una delegación en vigor. -/
def Reglas.puedeOponerse (r : Reglas) (o : Organo) (i : Iniciativa)
    (contrariaADelegacion delegacionEnVigor : Bool) : Bool :=
  o == r.organoOposicion && r.oponibles.contains i && contrariaADelegacion &&
  delegacionEnVigor

/-- Art. 84: tras la oposición del Gobierno cabe una proposición de ley para
derogar la ley de delegación. -/
def Reglas.cabeProposicionDerogatoria (r : Reglas) (huboOposicion : Bool) : Bool :=
  r.derogacionTrasOposicion && huboOposicion

/-- Art. 85: título de una disposición del Gobierno, si contiene legislación
delegada. -/
def Reglas.tituloDe (r : Reglas) (contieneLegislacionDelegada : Bool) : Option Norma :=
  if contieneLegislacionDelegada then some r.tituloLegislacionDelegada else none

/-! ## Decretos-leyes (art. 86) -/

/-- Un decreto-ley, con lo que el art. 86.1 mira de él. -/
structure DecretoLey where
  dictadoPor : Organo
  /-- El Gobierno aprecia la extraordinaria y urgente necesidad. Es textura
  abierta: el modelo registra que se invoca, no la valora. -/
  invocaNecesidad : Bool
  /-- Artículos cuyos derechos, deberes o libertades afecta. -/
  articulosAfectados : List Nat
  /-- Materias que afecta. -/
  materias : List Materia
  deriving Repr

/-- Art. 86.1: ¿está el artículo `n` en una parte vedada al decreto-ley? -/
def Reglas.articuloVedado (r : Reglas) (n : Nat) : Bool :=
  match ubicacionDe n with
  | some u => r.partesVedadasDecretoLey.any (·.contiene n u)
  | none => r.partesVedadasDecretoLey.contains (.articulo n)

/-- Art. 86.1: el decreto-ley respeta el presupuesto habilitante y los
límites materiales. -/
def Reglas.decretoLeyValido (r : Reglas) (d : DecretoLey) : Bool :=
  d.dictadoPor == r.organoDecretoLey &&
  (!r.exigeNecesidad || d.invocaNecesidad) &&
  !d.articulosAfectados.any r.articuloVedado &&
  !d.materias.any r.materiasVedadasDecretoLey.contains

/-- Estado de un decreto-ley promulgado. -/
inductive EstadoDL where
  /-- Disposición provisional; `dia` son los días del plazo ya corridos. -/
  | provisional (dia : Nat)
  | convalidado
  | derogado
  deriving DecidableEq, Repr

/-- Lo que le puede pasar a un decreto-ley. -/
inductive EventoDL where
  /-- Corre un día del plazo. -/
  | dia
  /-- El Congreso celebra la votación de totalidad. -/
  | votacion (v : Votacion)
  deriving Repr

/-- El estado ya no cambia. -/
def EstadoDL.definitivo : EstadoDL → Bool
  | .provisional _ => false
  | _ => true

/-- Art. 86.2: transición del decreto-ley.

INTERPRETACIÓN: si el plazo corre entero sin pronunciamiento expreso, el
decreto-ley queda derogado: es una disposición "provisional" y la
convalidación ha de ser expresa y "dentro de dicho plazo". Se rechaza que el
silencio del Congreso lo mantenga en vigor.

INTERPRETACIÓN: la votación de totalidad que no reúne la mayoría deroga el
decreto-ley; el empate no convalida. Se rechaza que haga falta una mayoría
para derogar.

INTERPRETACIÓN: el texto dice "treinta días" sin calificarlos, a diferencia
de los "veinte días naturales" del art. 90.3. El modelo cuenta días del
plazo sin decidir si son hábiles o naturales: cada evento `dia` es un día
computable. -/
def Reglas.pasoDL (r : Reglas) : EstadoDL → EventoDL → EstadoDL
  | .provisional d, .dia =>
      if d < r.plazoConvalidacion.cantidad then .provisional (d + 1) else .derogado
  | .provisional _, .votacion v =>
      if r.mayoriaConvalidacion.alcanzada v then .convalidado else .derogado
  | e, _ => e

/-- Art. 86.2: estado del decreto-ley tras una secuencia de eventos desde su
promulgación. -/
def Reglas.estadoDL (r : Reglas) (evs : List EventoDL) : EstadoDL :=
  evs.foldl r.pasoDL (.provisional 0)

/-- Días del plazo que corren en una secuencia de eventos. -/
def diasDe : List EventoDL → Nat
  | [] => 0
  | .dia :: es => diasDe es + 1
  | .votacion _ :: es => diasDe es

/-- Art. 86.3: el día `dia` desde la promulgación todavía cabe tramitar el
decreto-ley como proyecto de ley por el procedimiento de urgencia.

INTERPRETACIÓN: "durante el plazo establecido en el apartado anterior" se
lee por el calendario: la tramitación como proyecto ha de acordarse dentro
de los treinta días, haya o no votado ya el Congreso la convalidación. Se
rechaza abrirla después del plazo. -/
def Reglas.tramitableComoProyectoEl (r : Reglas) (dia : Nat) : Bool :=
  r.tramitableComoProyecto && dia ≤ r.plazoConvalidacion.cantidad

/-! ## Iniciativa (arts. 87–89) -/

/-- Art. 87.1: ¿tiene el órgano iniciativa legislativa? -/
def Reglas.tieneIniciativa (r : Reglas) (o : Organo) : Bool := r.iniciativa.contains o

/-- Una actuación de una Asamblea autonómica al amparo del art. 87.2. -/
structure IniciativaAutonomica where
  via : ViaAsamblea
  /-- Miembros de la Asamblea delegados ante el Congreso para la defensa. -/
  delegados : Nat
  deriving Repr

/-- Art. 87.2: la actuación usa una vía prevista y, si remite una
proposición, no delega más miembros que el máximo. -/
def Reglas.iniciativaAutonomicaValida (r : Reglas) (i : IniciativaAutonomica) : Bool :=
  r.viasAsambleas.contains i.via &&
  (i.via != .remitirProposicionAlCongreso || i.delegados ≤ r.maxDelegados)

/-- Una iniciativa popular. -/
structure IniciativaPopular where
  /-- Firmas acreditadas. -/
  firmas : Nat
  materias : List Materia
  deriving Repr

/-- Art. 87.3: ¿está la materia excluida de la iniciativa popular? -/
def Reglas.excluidaDePopular (r : Reglas) (otras : List Ref) (m : Materia) : Bool :=
  (r.popularExcluyeOrganicas && r.esOrganica otras m) ||
  r.materiasExcluidasPopular.contains m

/-- Art. 87.3: la iniciativa popular reúne las firmas y no toca materias
excluidas. Los demás requisitos son de la ley orgánica. -/
def Reglas.iniciativaPopularAdmisible (r : Reglas) (otras : List Ref)
    (i : IniciativaPopular) : Bool :=
  decide (i.firmas ≥ r.minFirmas) && !i.materias.any (r.excluidaDePopular otras)

/-- Un proyecto de ley tal como llega a las Cortes. -/
structure ProyectoDeLey where
  aprobadoPor : Organo
  sometidoA : Organo
  acompanadoDe : List Acompanamiento
  deriving Repr

/-- Art. 88: el proyecto lo aprobó el Consejo de Ministros, se somete al
Congreso y lleva exposición de motivos y antecedentes. -/
def Reglas.proyectoValido (r : Reglas) (p : ProyectoDeLey) : Bool :=
  p.aprobadoPor == r.organoProyectos && p.sometidoA == r.camaraProyectos &&
  r.acompanamiento.all p.acompanadoDe.contains

/-- Art. 89.1: ¿puede ejercerse la iniciativa mediante proposición de ley
habiendo proyectos de ley pendientes? -/
def Reglas.proposicionAdmisible (r : Reglas) (hayProyectosPendientes : Bool) : Bool :=
  !(r.prioridadImpideIniciativa && r.prioridadProyectos && hayProyectosPendientes)

/-- Arts. 87.2, 88 y 89.2: Cámara en la que entra a trámite el texto según
quién lo promueve. `none` si el Capítulo no lo dice. -/
def Reglas.camaraDeEntrada (r : Reglas) : Organo → Option Organo
  | .gobierno => some r.camaraProyectos
  | .consejoMinistros => some r.camaraProyectos
  | .congreso => some .congreso
  | .senado => some r.camaraProposicionesSenado
  | .asambleaAutonomica => some r.camaraProposicionesAsambleas
  | _ => none

/-! ## Congreso y Senado (art. 90) -/

/-- Lo que hace el Senado con el texto recibido del Congreso. Los lapsos se
cuentan desde el día de la recepción. -/
inductive ActoSenado where
  /-- Todavía no ha vetado ni enmendado. -/
  | deliberando (ahora : Lapso)
  /-- Ha terminado sin veto ni enmiendas. -/
  | sinVetoNiEnmiendas
  /-- Opone su veto. -/
  | veto (v : Votacion) (motivado : Bool) (cuando : Lapso)
  /-- Introduce `n` enmiendas. -/
  | enmiendas (n : Nat) (motivado : Bool) (cuando : Lapso)
  deriving Repr

/-- Lo que hace el Congreso tras el mensaje del Senado. -/
inductive RespuestaCongreso where
  | ninguna
  /-- Vota la ratificación del texto inicial; el lapso se cuenta desde la
  interposición del veto. -/
  | ratificacion (v : Votacion) (desdeVeto : Lapso)
  /-- Se pronuncia sobre las enmiendas, una votación por enmienda. -/
  | pronunciamiento (vs : List Votacion)
  deriving Repr

/-- La tramitación del art. 90 de un proyecto. -/
structure Tramite where
  /-- Clase del proyecto. -/
  clase : Norma
  /-- Art. 90.1: el Congreso lo ha aprobado (por el art. 79.2 o, si es
  orgánico, por `Reglas.apruebaOrganica`). -/
  aprobadoCongreso : Bool
  /-- Art. 90.3: quién lo ha declarado urgente, si alguien. -/
  urgencia : Option Organo := none
  senado : ActoSenado
  congreso : RespuestaCongreso := .ninguna
  deriving Repr

/-- Dónde queda el proyecto. -/
inductive Resultado where
  /-- No hay texto del Congreso que tramitar por el art. 90. -/
  | sinTramite
  /-- Todavía no puede someterse al Rey. -/
  | pendiente
  /-- Puede someterse al Rey para sanción, con las enmiendas del Senado que
  el Congreso haya aceptado (0 es el texto inicial). -/
  | sancionable (enmiendasAceptadas : Nat)
  deriving DecidableEq, Repr

/-- Art. 90.1: la tramitación se aplica a los proyectos de ley ordinaria u
orgánica que el Congreso ha aprobado. -/
def Reglas.aplica (r : Reglas) (t : Tramite) : Bool :=
  r.clasesBicamerales.contains t.clase && t.aprobadoCongreso

/-- Art. 90.3: el proyecto es urgente si lo declara quien puede. -/
def Reglas.esUrgente (r : Reglas) (t : Tramite) : Bool :=
  match t.urgencia with
  | some o => r.declarantesUrgencia.contains o
  | none => false

/-- Arts. 90.2 y 90.3: plazo del Senado para este proyecto. -/
def Reglas.plazoSenadoDe (r : Reglas) (t : Tramite) : Plazo :=
  if r.esUrgente t then r.plazoSenadoUrgente else r.plazoSenado

/-- Art. 90.2: el veto existe si llega en plazo, motivado y aprobado por la
mayoría exigida. -/
def Reglas.vetoValido (r : Reglas) (p : Plazo) (v : Votacion) (motivado : Bool)
    (cuando : Lapso) : Bool :=
  r.mayoriaVeto.alcanzada v && (!r.mensajeMotivado || motivado) && dentroDe p cuando

/-- Art. 90.2: las enmiendas existen si llegan en plazo y motivadas. -/
def Reglas.enmiendasValidas (r : Reglas) (p : Plazo) (n : Nat) (motivado : Bool)
    (cuando : Lapso) : Bool :=
  decide (n > 0) && (!r.mensajeMotivado || motivado) && dentroDe p cuando

/-- Art. 90.2: la votación del Congreso ratifica el texto inicial: por la
mayoría de levantamiento en cualquier momento, o por la tardía una vez
transcurrida la espera desde la interposición del veto.

INTERPRETACIÓN: la regla vale igual para los proyectos de ley orgánica; el
art. 90.1 abre la tramitación a los de "ley ordinaria u orgánica" y la
votación final sobre el conjunto del art. 81.2 ya se celebró. Se rechaza
exigir mayoría absoluta para levantar el veto a una ley orgánica pasados los
dos meses. -/
def Reglas.levantaVeto (r : Reglas) (v : Votacion) (desdeVeto : Lapso) : Bool :=
  r.mayoriaLevantamiento.alcanzada v ||
  (transcurrido r.esperaLevantamiento desdeVeto && r.mayoriaLevantamientoTardio.alcanzada v)

/-- Art. 90.2: resultado de la tramitación con plazo `p` para el Senado.

INTERPRETACIÓN: "oponer su veto o introducir enmiendas" son alternativas; un
mismo mensaje no hace las dos cosas.

INTERPRETACIÓN: un veto o unas enmiendas fuera de plazo, sin motivar o, el
veto, sin la mayoría exigida no existen, y el proyecto queda como si el
Senado no hubiera objetado. Se rechaza que retrasen la sanción.

INTERPRETACIÓN: si el plazo del Senado corre sin veto ni enmiendas, el
proyecto puede someterse al Rey: el art. 90.2 solo impide la sanción "en
caso de veto" o de enmiendas. Se rechaza que el silencio del Senado retenga
el proyecto.

INTERPRETACIÓN: una ratificación que no reúne la mayoría deja el proyecto
pendiente, no rechazado: el texto no pone término al Congreso y este puede
volver a votar. Se rechaza que el veto no levantado a la primera sea
definitivo.

INTERPRETACIÓN: rechazada una enmienda, el proyecto sigue con el texto del
Congreso en ese punto; el pronunciamiento ha de cubrir todas las enmiendas. -/
def Reglas.resultadoDe (r : Reglas) (p : Plazo) : ActoSenado → RespuestaCongreso → Resultado
  | .deliberando ahora, _ => if dentroDe p ahora then .pendiente else .sancionable 0
  | .sinVetoNiEnmiendas, _ => .sancionable 0
  | .veto v motivado cuando, c =>
      if r.vetoValido p v motivado cuando then
        match c with
        | .ratificacion w desdeVeto =>
            if r.levantaVeto w desdeVeto then .sancionable 0 else .pendiente
        | _ => .pendiente
      else .sancionable 0
  | .enmiendas n motivado cuando, c =>
      if r.enmiendasValidas p n motivado cuando then
        match c with
        | .pronunciamiento vs =>
            if vs.length = n then .sancionable (vs.countP r.mayoriaEnmiendas.alcanzada)
            else .pendiente
        | _ => .pendiente
      else .sancionable 0

/-- Art. 90: resultado de la tramitación de un proyecto. -/
def Reglas.resultado (r : Reglas) (t : Tramite) : Resultado :=
  if r.aplica t then r.resultadoDe (r.plazoSenadoDe t) t.senado t.congreso
  else .sinTramite

/-! ## Sanción y referéndum (arts. 91 y 92) -/

/-- Art. 91: la sanción llega en plazo; `dia` cuenta desde la aprobación por
las Cortes Generales.

INTERPRETACIÓN: el plazo obliga al Rey, pero el texto no dice qué ocurre si
se incumple; la función solo dice si se cumplió. -/
def Reglas.sancionEnPlazo (r : Reglas) (dia : Nat) : Bool :=
  dia ≤ r.plazoSancion.cantidad

/-- Art. 91: ¿corresponde este acto al Rey sobre la ley aprobada? -/
def Reglas.actoRegio (r : Reglas) (o : Organo) (a : ActoRegio) : Bool :=
  o == r.organoSancion && r.actosRegios.contains a

/-- Una convocatoria de referéndum consultivo. -/
structure Convocatoria where
  convoca : Organo
  propone : Organo
  /-- Quién ha autorizado la propuesta, si alguien. -/
  autoriza : Option Organo
  /-- La autorización es anterior a la convocatoria. -/
  autorizacionPrevia : Bool
  deriving Repr

/-- Art. 92.2: convoca el Rey, a propuesta del Presidente del Gobierno, con
autorización previa del Congreso. -/
def Reglas.convocatoriaValida (r : Reglas) (c : Convocatoria) : Bool :=
  c.convoca == r.convocaReferendum && c.propone == r.proponeReferendum &&
  c.autoriza == some r.autorizaReferendum && c.autorizacionPrevia

/-- Art. 92.1: ¿vincula jurídicamente el resultado del referéndum? -/
def Reglas.referendumVinculante (r : Reglas) : Bool := !r.referendumConsultivo

/-! ## Consecuencias: leyes orgánicas y delegación -/

/-- Derogar una ley orgánica exige la misma mayoría que aprobarla, y nada de
ello se exige a una ley ordinaria. -/
theorem organica_derogacion :
    vigente.exigeMayoriaOrganica .leyOrganica .derogacion = true ∧
    vigente.exigeMayoriaOrganica .leyOrdinaria .aprobacion = false := by decide

/-- 176 votos aprueban una ley orgánica en un Congreso de 350 y 175 no,
aunque ganen la votación. -/
example :
    vigente.apruebaOrganica ⟨350, 350, 176, 174⟩ true = true ∧
    vigente.apruebaOrganica ⟨350, 340, 175, 165⟩ true = false ∧
    Mayoria.simple.alcanzada ⟨350, 340, 175, 165⟩ = true := by decide

/-- La mayoría absoluta en una votación que no es la final sobre el conjunto
no aprueba la ley orgánica. -/
theorem organica_exige_votacion_final (v : Votacion) :
    vigente.apruebaOrganica v false = false := by
  simp [Reglas.apruebaOrganica, vigente]

/-- Las leyes de iniciativa popular y de referéndum son materia orgánica por
remisión de este Capítulo. -/
theorem reservas_propias_organicas :
    vigente.esOrganica [] (.reservada (art 87 3)) = true ∧
    vigente.esOrganica [] (.reservada (art 92 3)) = true ∧
    vigente.esOrganica [] .tributaria = false := by decide

/-- Una delegación válida nunca versa sobre materia orgánica, con
cualesquiera reglas que mantengan la exclusión del art. 82.1. -/
theorem delegacion_sin_organicas (r : Reglas) (otras : List Ref) (d : Delegacion)
    (hr : r.delegacionExcluyeOrganicas = true) (h : r.delegacionValida otras d = true)
    (m : Materia) (hm : m ∈ d.materias) : r.esOrganica otras m = false := by
  simp only [Reglas.delegacionValida, Reglas.delegacionEnAmbito, Bool.and_eq_true,
    List.all_eq_true] at h
  have := h.1.1.1.1.2 m hm
  simpa [hr] using this

/-- Sin plazo fijado no hay delegación válida, con cualesquiera reglas que
mantengan ese requisito. -/
theorem delegacion_con_plazo (r : Reglas) (otras : List Ref) (d : Delegacion)
    (hr : Requisito.plazoFijado ∈ r.requisitosDelegacion)
    (h : r.delegacionValida otras d = true) : ∃ p, d.plazoDias = some p := by
  simp only [Reglas.delegacionValida, Bool.and_eq_true, List.all_eq_true] at h
  have := h.1.1.2 _ hr
  simpa [Delegacion.cumple, Option.isSome_iff_exists] using this

/-- La delegación en vigor es una delegación válida. -/
theorem enVigor_valida (r : Reglas) (otras : List Ref) (d : Delegacion) (k dia : Nat)
    (h : r.delegacionEnVigor otras d k dia = true) : r.delegacionValida otras d = true := by
  simp only [Reglas.delegacionEnVigor, Bool.and_eq_true] at h
  exact h.1.1

/-- La delegación se agota por el uso: publicada la norma, deja de estar en
vigor para siempre. -/
theorem agotada_por_uso (r : Reglas) (otras : List Ref) (d : Delegacion) (k dia : Nat)
    (hr : r.agotaPorUso = true) : r.delegacionEnVigor otras d (k + 1) dia = false := by
  simp [Reglas.delegacionEnVigor, hr]

/-- Vencido el plazo, la delegación ya no está en vigor. -/
theorem vencida (r : Reglas) (otras : List Ref) (d : Delegacion) (k p dia : Nat)
    (hp : d.plazoDias = some p) (hd : dia > p) :
    r.delegacionEnVigor otras d k dia = false := by
  simp [Reglas.delegacionEnVigor, hp]
  intros; omega

/-- Una ley de bases en regla. -/
def basesEjemplo : Delegacion where
  delegante := .cortesGenerales
  delegado := .gobierno
  materias := [.otra]
  objeto := .textoArticulado
  forma := .leyDeBases
  expresa := true
  materiaConcreta := true
  plazoDias := some 365
  permiteSubdelegar := false
  delimitaObjetoYAlcance := true
  fijaPrincipiosYCriterios := true
  determinaAmbito := false
  alcanceRefundicion := none
  controlAdicional := true
  clausulas := []

/-- Una autorización para refundir en regla. -/
def refundicionEjemplo : Delegacion :=
  { basesEjemplo with
    objeto := .refundicion, forma := .leyOrdinaria, determinaAmbito := true
    alcanceRefundicion := some .textoUnico }

/-- Los dos ejemplos son válidos, y cada defecto de los arts. 82 y 83 los
invalida por separado. -/
theorem delegaciones_ejemplo :
    vigente.delegacionValida [] basesEjemplo = true ∧
    vigente.delegacionValida [] refundicionEjemplo = true ∧
    vigente.delegacionValida [] { basesEjemplo with forma := .leyOrdinaria } = false ∧
    vigente.delegacionValida [] { refundicionEjemplo with forma := .leyDeBases } = false ∧
    vigente.delegacionValida [] { basesEjemplo with expresa := false } = false ∧
    vigente.delegacionValida [] { basesEjemplo with plazoDias := none } = false ∧
    vigente.delegacionValida [] { basesEjemplo with permiteSubdelegar := true } = false ∧
    vigente.delegacionValida [] { basesEjemplo with delegado := .presidenteGobierno } = false ∧
    vigente.delegacionValida []
      { basesEjemplo with materias := [.otra, .regimenElectoralGeneral] } = false ∧
    vigente.delegacionValida [] { basesEjemplo with clausulas := [.retroactividad] } = false ∧
    vigente.delegacionValida []
      { basesEjemplo with clausulas := [.modificarLaPropiaLey] } = false ∧
    vigente.delegacionValida [] { refundicionEjemplo with alcanceRefundicion := none } = false := by
  decide

/-- La retroactividad vedada a la ley de bases no lo está, según el texto, a
la ley ordinaria que autoriza una refundición. -/
example :
    vigente.delegacionValida []
      { refundicionEjemplo with clausulas := [.retroactividad] } = true := by decide

/-- El Gobierno puede oponerse a una proposición o a una enmienda contraria a
una delegación en vigor; no a un proyecto, ni si la delegación ya no está en
vigor, ni puede hacerlo otro órgano. -/
theorem oposicion_art84 :
    vigente.puedeOponerse .gobierno .proposicionDeLey true true = true ∧
    vigente.puedeOponerse .gobierno .enmienda true true = true ∧
    vigente.puedeOponerse .gobierno .proyectoDeLey true true = false ∧
    vigente.puedeOponerse .gobierno .enmienda true false = false ∧
    vigente.puedeOponerse .senado .enmienda true true = false := by decide

/-- Agotada la delegación, el Gobierno ya no puede oponerse al amparo de
ella: el art. 84 pide una delegación "en vigor". -/
theorem sin_oposicion_tras_uso (r : Reglas) (otras : List Ref) (d : Delegacion)
    (k dia : Nat) (o : Organo) (i : Iniciativa) (hr : r.agotaPorUso = true) :
    r.puedeOponerse o i true (r.delegacionEnVigor otras d (k + 1) dia) = false := by
  simp [Reglas.puedeOponerse, agotada_por_uso r otras d k dia hr]

/-! ## Consecuencias: decretos-leyes -/

/-- Todos los artículos del Título I (arts. 10 a 55) están vedados al
decreto-ley, y los artículos vecinos de otros Títulos no lo están por esta
vía. -/
theorem titulo_I_vedado :
    ((List.range 46).all fun i => vigente.articuloVedado (i + 10)) = true ∧
    vigente.articuloVedado 9 = false ∧ vigente.articuloVedado 56 = false := by decide

/-- Un decreto-ley sobre materia ordinaria. -/
def decretoLeyEjemplo : DecretoLey where
  dictadoPor := .gobierno
  invocaNecesidad := true
  articulosAfectados := []
  materias := [.otra, .tributaria]

/-- El ejemplo es válido, y cada límite del art. 86.1 lo invalida por
separado. -/
theorem decretos_ley_ejemplo :
    vigente.decretoLeyValido decretoLeyEjemplo = true ∧
    vigente.decretoLeyValido { decretoLeyEjemplo with invocaNecesidad := false } = false ∧
    vigente.decretoLeyValido { decretoLeyEjemplo with dictadoPor := .congreso } = false ∧
    vigente.decretoLeyValido { decretoLeyEjemplo with articulosAfectados := [31] } = false ∧
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.derechoElectoralGeneral] } = false ∧
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.regimenComunidadesAutonomas] } = false ∧
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.institucionesBasicas] } = false := by decide

/-- Lectura literal: la materia orgánica del art. 81.1 no está, por serlo,
vedada al decreto-ley; el art. 86.1 tiene su propia lista. -/
example :
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.regimenElectoralGeneral] } = true := by decide

/-- Un decreto-ley válido no toca ninguna materia vedada, con cualesquiera
reglas. -/
theorem decretoLey_sin_vedadas (r : Reglas) (d : DecretoLey)
    (h : r.decretoLeyValido d = true) (m : Materia) (hm : m ∈ d.materias) :
    r.materiasVedadasDecretoLey.contains m = false := by
  simp only [Reglas.decretoLeyValido, Bool.and_eq_true, Bool.not_eq_true',
    List.any_eq_false] at h
  simpa using h.2 m hm

/-- Los estados definitivos son absorbentes. -/
theorem definitivo_absorbe (r : Reglas) (evs : List EventoDL) (e : EstadoDL)
    (h : e.definitivo = true) : evs.foldl r.pasoDL e = e := by
  induction evs with
  | nil => rfl
  | cons ev es ih => cases e <;> simp_all [EstadoDL.definitivo, Reglas.pasoDL]

/-- Mientras es provisional, el decreto-ley lleva la cuenta de los días y no
pasa del plazo. -/
theorem provisional_o_definitivo (r : Reglas) (evs : List EventoDL) (d : Nat)
    (hd : d ≤ r.plazoConvalidacion.cantidad) :
    (evs.foldl r.pasoDL (.provisional d)).definitivo = true ∨
    (evs.foldl r.pasoDL (.provisional d) = .provisional (d + diasDe evs) ∧
      d + diasDe evs ≤ r.plazoConvalidacion.cantidad) := by
  induction evs generalizing d with
  | nil => exact .inr ⟨rfl, hd⟩
  | cons ev es ih =>
    cases ev with
    | dia =>
      by_cases hlt : d < r.plazoConvalidacion.cantidad
      · have := ih (d + 1) hlt
        simp only [List.foldl_cons, Reglas.pasoDL, hlt, ite_true, diasDe] at this ⊢
        rcases this with h | ⟨h1, h2⟩
        · exact .inl h
        · exact .inr ⟨by rw [h1]; congr 1; omega, by omega⟩
      · simp only [List.foldl_cons, Reglas.pasoDL, hlt, ite_false]
        rw [definitivo_absorbe r es .derogado rfl]
        exact .inl rfl
    | votacion v =>
      simp only [List.foldl_cons, Reglas.pasoDL]
      split
      · rw [definitivo_absorbe r es .convalidado rfl]; exact .inl rfl
      · rw [definitivo_absorbe r es .derogado rfl]; exact .inl rfl

/-- Art. 86.2, sin limbo: corrido el plazo entero, el decreto-ley está
convalidado o derogado, pase lo que pase y con cualesquiera reglas. -/
theorem decretoLey_sin_limbo (r : Reglas) (evs : List EventoDL)
    (h : diasDe evs > r.plazoConvalidacion.cantidad) :
    r.estadoDL evs = .convalidado ∨ r.estadoDL evs = .derogado := by
  have := provisional_o_definitivo r evs 0 (Nat.zero_le _)
  simp only [Reglas.estadoDL]
  rcases this with h1 | ⟨_, h2⟩
  · cases hs : evs.foldl r.pasoDL (.provisional 0) with
    | provisional d => simp [hs, EstadoDL.definitivo] at h1
    | convalidado => exact .inl rfl
    | derogado => exact .inr rfl
  · omega

/-- La convalidación es siempre expresa: si el decreto-ley está convalidado,
el Congreso celebró una votación que reunió la mayoría. -/
theorem convalidado_exige_votacion (r : Reglas) (evs : List EventoDL) (d : Nat)
    (h : evs.foldl r.pasoDL (.provisional d) = .convalidado) :
    ∃ v, EventoDL.votacion v ∈ evs ∧ r.mayoriaConvalidacion.alcanzada v = true := by
  induction evs generalizing d with
  | nil => simp at h
  | cons ev es ih =>
    cases ev with
    | dia =>
      by_cases hlt : d < r.plazoConvalidacion.cantidad
      · simp only [List.foldl_cons, Reglas.pasoDL, hlt, ite_true] at h
        obtain ⟨v, hv, ha⟩ := ih (d + 1) h
        exact ⟨v, List.mem_cons_of_mem _ hv, ha⟩
      · simp only [List.foldl_cons, Reglas.pasoDL, hlt, ite_false] at h
        rw [definitivo_absorbe r es .derogado rfl] at h
        cases h
    | votacion v =>
      by_cases ha : r.mayoriaConvalidacion.alcanzada v = true
      · exact ⟨v, List.mem_cons_self, ha⟩
      · simp only [List.foldl_cons, Reglas.pasoDL, ha, Bool.false_eq_true, ite_false] at h
        rw [definitivo_absorbe r es .derogado rfl] at h
        cases h

/-- Sin votación, el decreto-ley nunca queda convalidado. -/
theorem silencio_no_convalida (r : Reglas) (n : Nat) :
    r.estadoDL (List.replicate n .dia) ≠ .convalidado := by
  intro h
  obtain ⟨v, hv, _⟩ := convalidado_exige_votacion r _ 0 h
  simp [List.mem_replicate] at hv

/-- Con el plazo vigente: una votación favorable el día 30 convalida, el día
31 ya está derogado sin votación, y una votación perdida deroga. -/
example :
    vigente.estadoDL (List.replicate 30 .dia ++ [.votacion ⟨350, 300, 160, 140⟩])
      = .convalidado ∧
    vigente.estadoDL (List.replicate 30 .dia) = .provisional 30 ∧
    vigente.estadoDL (List.replicate 31 .dia ++ [.votacion ⟨350, 300, 160, 140⟩])
      = .derogado ∧
    vigente.estadoDL [.dia, .votacion ⟨350, 300, 150, 150⟩] = .derogado := by decide

/-- La tramitación como proyecto de ley cabe hasta el día 30 y no después. -/
example : vigente.tramitableComoProyectoEl 30 = true ∧
    vigente.tramitableComoProyectoEl 31 = false := by decide

/-! ## Consecuencias: iniciativa -/

/-- 500.000 firmas bastan y 499.999 no. -/
example :
    vigente.iniciativaPopularAdmisible [] ⟨500000, [.otra]⟩ = true ∧
    vigente.iniciativaPopularAdmisible [] ⟨499999, [.otra]⟩ = false := by decide

/-- Ninguna cantidad de firmas abre la iniciativa popular a las materias
excluidas. -/
theorem popular_materias_excluidas (n : Nat) (m : Materia)
    (hm : m ∈ [Materia.tributaria, .internacional, .prerrogativaGracia,
      .desarrolloDerechosFundamentales, .estatutosAutonomia, .regimenElectoralGeneral,
      .reservada (art 87 3), .reservada (art 92 3)]) :
    vigente.iniciativaPopularAdmisible [] ⟨n, [m]⟩ = false := by
  have : vigente.excluidaDePopular [] m = true := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with h | h | h | h | h | h | h | h <;> subst h <;> decide
  simp [Reglas.iniciativaPopularAdmisible, this]

/-- Más firmas nunca hacen inadmisible una iniciativa popular. -/
theorem popular_mono (r : Reglas) (otras : List Ref) (i : IniciativaPopular) (k : Nat)
    (h : r.iniciativaPopularAdmisible otras i = true) :
    r.iniciativaPopularAdmisible otras { i with firmas := i.firmas + k } = true := by
  simp only [Reglas.iniciativaPopularAdmisible, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨by omega, h.2⟩

/-- Tres delegados caben y cuatro no; pedir un proyecto al Gobierno no tiene
ese límite. -/
example :
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso, 3⟩ = true ∧
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso, 4⟩ = false ∧
    vigente.iniciativaAutonomicaValida ⟨.solicitarProyectoAlGobierno, 0⟩ = true := by decide

/-- La iniciativa del art. 87.1 es del Gobierno y de las dos Cámaras; las
Asambleas autonómicas y el cuerpo electoral no están en esa lista. -/
theorem titulares_iniciativa :
    vigente.tieneIniciativa .gobierno = true ∧ vigente.tieneIniciativa .congreso = true ∧
    vigente.tieneIniciativa .senado = true ∧
    vigente.tieneIniciativa .asambleaAutonomica = false ∧
    vigente.tieneIniciativa .cuerpoElectoral = false := by decide

/-- Todo texto entra a trámite por el Congreso, lo promueva quien lo
promueva, y esa es la Cámara que el art. 90.1 pone primero. -/
theorem todo_entra_por_el_congreso (o : Organo)
    (ho : o ∈ [Organo.gobierno, .congreso, .senado, .asambleaAutonomica]) :
    vigente.camaraDeEntrada o = some vigente.camaraPrimera := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ho
  rcases ho with h | h | h | h <;> subst h <;> rfl

/-- Un proyecto de ley que no viene del Consejo de Ministros, que se somete
al Senado o que llega sin exposición de motivos no cumple el art. 88. -/
example :
    vigente.proyectoValido
      ⟨.consejoMinistros, .congreso, [.exposicionDeMotivos, .antecedentes]⟩ = true ∧
    vigente.proyectoValido
      ⟨.presidenteGobierno, .congreso, [.exposicionDeMotivos, .antecedentes]⟩ = false ∧
    vigente.proyectoValido
      ⟨.consejoMinistros, .senado, [.exposicionDeMotivos, .antecedentes]⟩ = false ∧
    vigente.proyectoValido ⟨.consejoMinistros, .congreso, [.antecedentes]⟩ = false := by
  decide

/-- La prioridad de los proyectos de ley no cierra el paso a las
proposiciones. -/
theorem prioridad_no_impide (b : Bool) : vigente.proposicionAdmisible b = true := by
  cases b <;> decide

/-! ## Consecuencias: el Senado no bloquea -/

/-- Un veto que no reúne la mayoría exigida no detiene el proyecto, con
cualesquiera reglas. -/
theorem veto_sin_mayoria (r : Reglas) (p : Plazo) (v : Votacion) (motivado : Bool)
    (cuando : Lapso) (c : RespuestaCongreso) (h : r.mayoriaVeto.alcanzada v = false) :
    r.resultadoDe p (.veto v motivado cuando) c = .sancionable 0 := by
  simp [Reglas.resultadoDe, Reglas.vetoValido, h]

/-- Ausencia de bloqueo, parte primera: todo veto se levanta. Con
cualesquiera reglas cuya mayoría de levantamiento sea superable, el voto
unánime de un Congreso no vacío ratifica el texto inicial en cualquier
momento. -/
theorem veto_levantable (r : Reglas) (hs : superable r.mayoriaLevantamiento = true)
    (p : Plazo) (v : Votacion) (motivado : Bool) (cuando desdeVeto : Lapso) (n : Nat)
    (hn : n > 0) :
    r.resultadoDe p (.veto v motivado cuando) (.ratificacion ⟨n, n, n, 0⟩ desdeVeto)
      = .sancionable 0 := by
  have := alcanzada_unanime hs hn
  simp [Reglas.resultadoDe, Reglas.levantaVeto, this]

/-- Ausencia de bloqueo, parte segunda: transcurrida la espera desde el veto,
basta la mayoría tardía, con cualesquiera reglas. -/
theorem veto_levantable_tardio (r : Reglas) (p : Plazo) (v w : Votacion) (motivado : Bool)
    (cuando desdeVeto : Lapso) (ht : transcurrido r.esperaLevantamiento desdeVeto = true)
    (hw : r.mayoriaLevantamientoTardio.alcanzada w = true) :
    r.resultadoDe p (.veto v motivado cuando) (.ratificacion w desdeVeto)
      = .sancionable 0 := by
  simp [Reglas.resultadoDe, Reglas.levantaVeto, ht, hw]

/-- Con el texto vigente, a los 62 días del veto basta que en el Congreso
haya más votos a favor que en contra. -/
theorem veto_cae_por_mayoria_simple (p : Plazo) (v w : Votacion) (motivado : Bool)
    (cuando desdeVeto : Lapso) (hc : desdeVeto.coherente) (hd : desdeVeto.dias ≥ 62)
    (hw : w.aFavor > w.enContra) :
    vigente.resultadoDe p (.veto v motivado cuando) (.ratificacion w desdeVeto)
      = .sancionable 0 :=
  veto_levantable_tardio vigente p v w motivado cuando desdeVeto
    (transcurrido_meses_of_dias (k := 2) hc hd) (by simpa [vigente] using hw)

/-- Antes de 56 días desde el veto la mayoría simple no basta: hace falta la
absoluta. -/
theorem veto_exige_absoluta_al_principio (p : Plazo) (v w : Votacion) (cuando desdeVeto : Lapso)
    (hv : vigente.vetoValido p v true cuando = true) (hc : desdeVeto.coherente)
    (hd : desdeVeto.dias < 56) (hw : Mayoria.absoluta.alcanzada w = false) :
    vigente.resultadoDe p (.veto v true cuando) (.ratificacion w desdeVeto) = .pendiente := by
  have ht : transcurrido (meses 2) desdeVeto = false := by
    cases h : transcurrido (meses 2) desdeVeto with
    | false => rfl
    | true => have := dias_ge_of_transcurrido_meses hc h; omega
  have hw' : vigente.mayoriaLevantamiento.alcanzada w = false := hw
  have ht' : transcurrido vigente.esperaLevantamiento desdeVeto = false := ht
  simp [Reglas.resultadoDe, Reglas.levantaVeto, hv, hw', ht']

/-- El Senado no bloquea, con cualesquiera reglas de mayoría de levantamiento
superable: haga lo que haga una vez que actúa, existe una respuesta del
Congreso que deja el proyecto listo para la sanción. -/
theorem senado_no_bloquea (r : Reglas) (hs : superable r.mayoriaLevantamiento = true)
    (p : Plazo) (s : ActoSenado) (hd : ∀ a, s ≠ .deliberando a) :
    ∃ c k, r.resultadoDe p s c = .sancionable k := by
  cases s with
  | deliberando a => exact absurd rfl (hd a)
  | sinVetoNiEnmiendas => exact ⟨.ninguna, 0, rfl⟩
  | veto v motivado cuando =>
    exact ⟨.ratificacion ⟨1, 1, 1, 0⟩ ⟨0, 0, 0⟩, 0,
      veto_levantable r hs p v motivado cuando _ 1 (by omega)⟩
  | enmiendas n motivado cuando =>
    by_cases h : r.enmiendasValidas p n motivado cuando = true
    · refine ⟨.pronunciamiento (List.replicate n ⟨1, 1, 1, 0⟩),
        (List.replicate n (⟨1, 1, 1, 0⟩ : Votacion)).countP r.mayoriaEnmiendas.alcanzada, ?_⟩
      simp [Reglas.resultadoDe, h]
    · exact ⟨.ninguna, 0, by simp [Reglas.resultadoDe, h]⟩

/-- Tampoco bloquea callando: corrido su plazo sin veto ni enmiendas, el
proyecto puede someterse al Rey, con cualesquiera reglas. -/
theorem silencio_del_senado (r : Reglas) (p : Plazo) (ahora : Lapso) (c : RespuestaCongreso)
    (h : dentroDe p ahora = false) :
    r.resultadoDe p (.deliberando ahora) c = .sancionable 0 := by
  simp [Reglas.resultadoDe, h]

/-- La tramitación del art. 90 nunca rechaza un proyecto aprobado por el
Congreso: queda pendiente o listo para la sanción. -/
theorem sin_rechazo (r : Reglas) (t : Tramite) (h : r.aplica t = true) :
    r.resultado t ≠ .sinTramite := by
  simp only [Reglas.resultado, h, ite_true, Reglas.resultadoDe]
  split <;> (repeat' split) <;> simp

/-! ## Consecuencias: cotas temporales del art. 90 -/

/-- El plazo vigente del Senado es de dos meses, o de veinte días si declara
la urgencia el Gobierno o el Congreso; la urgencia que declare el Senado no
lo acorta. -/
theorem plazos_senado (c : Norma) (s : ActoSenado) :
    vigente.plazoSenadoDe ⟨c, true, none, s, .ninguna⟩ = meses 2 ∧
    vigente.plazoSenadoDe ⟨c, true, some .gobierno, s, .ninguna⟩ = dias 20 ∧
    vigente.plazoSenadoDe ⟨c, true, some .congreso, s, .ninguna⟩ = dias 20 ∧
    vigente.plazoSenadoDe ⟨c, true, some .senado, s, .ninguna⟩ = meses 2 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> rfl

/-- Cota del Senado, proyecto ordinario: pasados 62 días desde la recepción
sin veto ni enmiendas, el proyecto puede someterse al Rey. -/
theorem cota_senado (t : Tramite) (ahora : Lapso) (ha : vigente.aplica t = true)
    (hu : vigente.esUrgente t = false) (hs : t.senado = .deliberando ahora)
    (hc : ahora.coherente) (hd : ahora.dias > 62) :
    vigente.resultado t = .sancionable 0 := by
  have hp : vigente.plazoSenadoDe t = meses 2 := by
    unfold Reglas.plazoSenadoDe; rw [hu]; rfl
  simp only [Reglas.resultado, ha, ite_true, hp, hs]
  exact silencio_del_senado vigente _ ahora _ (fuera_meses_of_dias (k := 2) hc hd)

/-- Cota del Senado, proyecto urgente: pasados 20 días naturales. -/
theorem cota_senado_urgente (t : Tramite) (ahora : Lapso) (ha : vigente.aplica t = true)
    (hu : vigente.esUrgente t = true) (hs : t.senado = .deliberando ahora)
    (hd : ahora.dias > 20) :
    vigente.resultado t = .sancionable 0 := by
  have hp : vigente.plazoSenadoDe t = dias 20 := by
    unfold Reglas.plazoSenadoDe; rw [hu]; rfl
  simp only [Reglas.resultado, ha, ite_true, hp, hs]
  exact silencio_del_senado vigente _ ahora _ (by simp [dentroDe]; omega)

/-- Un veto válido llega como muy tarde a los 62 días de la recepción, o a
los 20 si el proyecto es urgente. Sumado a `veto_cae_por_mayoria_simple`, el
Senado retrasa un proyecto que el Congreso sostiene por mayoría simple 124
días como máximo, y 82 si es urgente. -/
theorem cota_veto (v : Votacion) (motivado : Bool) (cuando : Lapso) (hc : cuando.coherente) :
    (vigente.vetoValido (meses 2) v motivado cuando = true → cuando.dias ≤ 62) ∧
    (vigente.vetoValido (dias 20) v motivado cuando = true → cuando.dias ≤ 20) := by
  constructor
  · intro h
    simp only [Reglas.vetoValido, Bool.and_eq_true] at h
    exact dias_le_of_dentro_meses (k := 2) hc h.2
  · intro h
    simp only [Reglas.vetoValido, Bool.and_eq_true] at h
    simpa [dentroDe] using h.2

/-- Un veto en un Senado de 266: 134 votos lo aprueban y 133 no. Vetado el
proyecto, 170 votos contra 160 en el Congreso no lo levantan de inmediato y
sí a los dos meses; 176 lo levantan el primer día. -/
example :
    let veto := ActoSenado.veto ⟨266, 266, 134, 132⟩ true ⟨1, 0, 30⟩
    vigente.resultadoDe (meses 2) (.veto ⟨266, 266, 133, 133⟩ true ⟨1, 0, 30⟩) .ninguna
      = .sancionable 0 ∧
    vigente.resultadoDe (meses 2) veto .ninguna = .pendiente ∧
    vigente.resultadoDe (meses 2) veto (.ratificacion ⟨350, 330, 170, 160⟩ ⟨0, 5, 5⟩)
      = .pendiente ∧
    vigente.resultadoDe (meses 2) veto (.ratificacion ⟨350, 330, 170, 160⟩ ⟨2, 0, 61⟩)
      = .sancionable 0 ∧
    vigente.resultadoDe (meses 2) veto (.ratificacion ⟨350, 350, 176, 174⟩ ⟨0, 0, 0⟩)
      = .sancionable 0 := by decide

/-- Tres enmiendas del Senado: el Congreso acepta dos y rechaza una, y el
proyecto sigue con dos; mientras no se pronuncie sobre las tres, espera. Un
veto el día 21 de un proyecto urgente no existe. -/
example :
    let enm := ActoSenado.enmiendas 3 true ⟨1, 10, 40⟩
    vigente.resultadoDe (meses 2) enm (.pronunciamiento
      [⟨350, 300, 200, 100⟩, ⟨350, 300, 100, 200⟩, ⟨350, 300, 151, 149⟩]) = .sancionable 2 ∧
    vigente.resultadoDe (meses 2) enm (.pronunciamiento [⟨350, 300, 200, 100⟩])
      = .pendiente ∧
    vigente.resultadoDe (dias 20) (.veto ⟨266, 266, 200, 66⟩ true ⟨0, 21, 21⟩) .ninguna
      = .sancionable 0 := by decide

/-! ## Consecuencias: sanción y referéndum -/

/-- La sanción cabe hasta el día 15; sancionar, promulgar y ordenar la
publicación son actos del Rey y de nadie más. -/
theorem sancion_art91 :
    vigente.sancionEnPlazo 15 = true ∧ vigente.sancionEnPlazo 16 = false ∧
    vigente.actoRegio .rey .sancion = true ∧ vigente.actoRegio .rey .promulgacion = true ∧
    vigente.actoRegio .rey .ordenDePublicacion = true ∧
    vigente.actoRegio .presidenteGobierno .sancion = false := by decide

/-- El referéndum del art. 92 lo convoca el Rey a propuesta del Presidente
del Gobierno con autorización previa del Congreso; falla si la autoriza el
Senado, si la autorización es posterior o si propone el Gobierno en pleno. -/
theorem convocatoria_art92 :
    vigente.convocatoriaValida ⟨.rey, .presidenteGobierno, some .congreso, true⟩ = true ∧
    vigente.convocatoriaValida ⟨.rey, .presidenteGobierno, some .senado, true⟩ = false ∧
    vigente.convocatoriaValida ⟨.rey, .presidenteGobierno, some .congreso, false⟩ = false ∧
    vigente.convocatoriaValida ⟨.rey, .presidenteGobierno, none, true⟩ = false ∧
    vigente.convocatoriaValida ⟨.rey, .gobierno, some .congreso, true⟩ = false ∧
    vigente.referendumVinculante = false := by decide

/-! ## Invariantes -/

/-- Propiedades del Capítulo que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "organica_mayoria_absoluta"
    descripcion := "Aprobar, modificar o derogar una ley orgánica exige al menos la \
      mayoría absoluta del Congreso."
    articulos := [art 81 2]
    vale := fun r => r.mayoriaOrganica.exigeAlMenos .absoluta &&
      r.camaraOrganica == .congreso &&
      [Operacion.aprobacion, .modificacion, .derogacion].all
        (r.exigeMayoriaOrganica .leyOrganica ·) },
  { nombre := "reservas_propias_organicas"
    descripcion := "Las leyes de iniciativa popular y de referéndum son materia de ley \
      orgánica."
    articulos := [art 81 1, art 87 3, art 92 3]
    vale := fun r => r.esOrganica [] (.reservada (art 87 3)) &&
      r.esOrganica [] (.reservada (art 92 3)) },
  { nombre := "delegacion_sin_organicas"
    descripcion := "No se delega en el Gobierno la materia de ley orgánica."
    articulos := [art 82 1, art 81 1]
    vale := fun r => r.delegacionValida [] basesEjemplo &&
      r.materiasOrganicas.all fun m =>
        !r.delegacionValida [] { basesEjemplo with materias := [m] } },
  { nombre := "delegacion_formas"
    descripcion := "Texto articulado por ley de bases y refundición por ley ordinaria, \
      sin intercambiarse."
    articulos := [art 82 2]
    vale := fun r => r.delegacionValida [] basesEjemplo &&
      r.delegacionValida [] refundicionEjemplo &&
      r.formaTextoArticulado != r.formaRefundicion },
  { nombre := "delegacion_limitada"
    descripcion := "La delegación es expresa, con plazo, sin subdelegación, y se agota \
      por el uso."
    articulos := [art 82 3]
    vale := fun r => !r.delegacionValida [] { basesEjemplo with expresa := false } &&
      !r.delegacionValida [] { basesEjemplo with plazoDias := none } &&
      !r.delegacionValida [] { basesEjemplo with permiteSubdelegar := true } &&
      r.delegacionEnVigor [] basesEjemplo 0 1 &&
      !r.delegacionEnVigor [] basesEjemplo 1 1 },
  { nombre := "bases_sin_retroactividad"
    descripcion := "Una ley de bases no autoriza su propia modificación ni normas \
      retroactivas."
    articulos := [art 83]
    vale := fun r =>
      !r.delegacionValida [] { basesEjemplo with clausulas := [.modificarLaPropiaLey] } &&
      !r.delegacionValida [] { basesEjemplo with clausulas := [.retroactividad] } },
  { nombre := "oposicion_solo_con_delegacion_en_vigor"
    descripcion := "El Gobierno solo se opone a una iniciativa contraria a una \
      delegación en vigor."
    articulos := [art 84, art 82 3]
    vale := fun r => r.puedeOponerse r.organoOposicion .proposicionDeLey true true &&
      !r.puedeOponerse r.organoOposicion .proposicionDeLey true false &&
      r.organoOposicion == r.delegado },
  { nombre := "decreto_ley_sin_titulo_I"
    descripcion := "El decreto-ley no afecta a los derechos, deberes y libertades del \
      Título I."
    articulos := [art 86 1]
    vale := fun r => [14, 15, 31, 53].all r.articuloVedado &&
      r.decretoLeyValido decretoLeyEjemplo },
  { nombre := "decreto_ley_provisional"
    descripcion := "El Congreso tiene un plazo positivo para convalidar y el silencio \
      deroga."
    articulos := [art 86 2]
    vale := fun r => r.plazoConvalidacion.cantidad > 0 &&
      r.plazoConvalidacion.unidad == .dias &&
      r.camaraConvalidacion == .congreso &&
      r.estadoDL [.votacion ⟨1, 1, 1, 0⟩] == .convalidado &&
      r.estadoDL (List.replicate (r.plazoConvalidacion.cantidad + 1) .dia) == .derogado },
  { nombre := "decreto_ley_no_delegado_en_si_mismo"
    descripcion := "Quien dicta el decreto-ley no es quien lo convalida."
    articulos := [art 86 1, art 86 2]
    vale := fun r => r.organoDecretoLey != r.camaraConvalidacion },
  { nombre := "iniciativa_popular_acotada"
    descripcion := "La iniciativa popular exige firmas y no alcanza a la materia \
      orgánica, tributaria, internacional ni de gracia."
    articulos := [art 87 3, art 81 1]
    vale := fun r => r.minFirmas > 0 &&
      [Materia.tributaria, .internacional, .prerrogativaGracia,
        .desarrolloDerechosFundamentales, .reservada (art 87 3)].all
        (r.excluidaDePopular []) },
  { nombre := "todo_entra_por_la_camara_primera"
    descripcion := "Proyectos y proposiciones entran por la Cámara que el art. 90.1 \
      pone primero."
    articulos := [art 87 2, art 88, art 89 2, art 90 1]
    vale := fun r => [Organo.gobierno, .congreso, .senado, .asambleaAutonomica].all
        (r.camaraDeEntrada · == some r.camaraPrimera) &&
      r.camaraPrimera != r.camaraSegunda },
  { nombre := "delegados_posibles"
    descripcion := "Una Asamblea puede delegar al menos un miembro ante el Congreso."
    articulos := [art 87 2]
    vale := fun r => r.maxDelegados > 0 &&
      r.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso, 1⟩ },
  { nombre := "veto_superable"
    descripcion := "El Congreso puede levantar todo veto del Senado."
    articulos := [art 90 2]
    vale := fun r => superable r.mayoriaLevantamiento &&
      superable r.mayoriaLevantamientoTardio },
  { nombre := "levantamiento_tardio_mas_facil"
    descripcion := "Pasada la espera, levantar el veto no exige más que antes."
    articulos := [art 90 2]
    vale := fun r => r.mayoriaLevantamientoTardio == .simple ||
      r.mayoriaLevantamiento.exigeAlMenos r.mayoriaLevantamientoTardio },
  { nombre := "veto_reforzado"
    descripcion := "El veto del Senado exige al menos mayoría absoluta."
    articulos := [art 90 2]
    vale := fun r => r.mayoriaVeto.exigeAlMenos .absoluta },
  { nombre := "urgencia_acorta"
    descripcion := "El plazo del Senado en los proyectos urgentes es más corto que el \
      ordinario."
    articulos := [art 90 2, art 90 3]
    vale := fun r => diasMax r.plazoSenadoUrgente < diasMin r.plazoSenado &&
      diasMin r.plazoSenadoUrgente > 0 },
  { nombre := "leyes_organicas_bicamerales"
    descripcion := "Las leyes orgánicas y las ordinarias pasan por el Senado."
    articulos := [art 90 1, art 81 2]
    vale := fun r => r.clasesBicamerales.contains .leyOrganica &&
      r.clasesBicamerales.contains .leyOrdinaria },
  { nombre := "sancion_regia"
    descripcion := "El Rey sanciona, promulga y ordena publicar, con plazo positivo \
      para la sanción."
    articulos := [art 91]
    vale := fun r => r.plazoSancion.cantidad > 0 &&
      [ActoRegio.sancion, .promulgacion, .ordenDePublicacion].all (r.actoRegio .rey ·) },
  { nombre := "referendum_tres_organos"
    descripcion := "Convocar, proponer y autorizar el referéndum corresponde a tres \
      órganos distintos, y es consultivo."
    articulos := [art 92 1, art 92 2]
    vale := fun r => r.convocaReferendum != r.proponeReferendum &&
      r.proponeReferendum != r.autorizaReferendum &&
      r.convocaReferendum != r.autorizaReferendum && !r.referendumVinculante }
]

/-- El texto vigente cumple todos los invariantes del Capítulo. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 81 1, .formalizado [``Reglas.materiasOrganicas, ``Reglas.esOrganica]⟩,
  ⟨art 81 2, .formalizado [``Reglas.exigeMayoriaOrganica, ``Reglas.apruebaOrganica]⟩,
  ⟨art 82 1, .formalizado [``Reglas.delegacionEnAmbito, ``Reglas.delegacionValida]⟩,
  ⟨art 82 2, .formalizado [``Reglas.formaPara, ``Reglas.delegacionValida]⟩,
  ⟨art 82 3, .formalizado [``Delegacion.cumple, ``Reglas.delegacionValida,
    ``Reglas.delegacionEnVigor]⟩,
  ⟨art 82 4, .formalizado [``Reglas.contenidoValido]⟩,
  ⟨art 82 5, .formalizado [``Reglas.contenidoValido]⟩,
  ⟨art 82 6, .formalizado [``Reglas.controlDelegacion, ``Reglas.delegacionValida]⟩,
  ⟨art 83, .formalizado [``Reglas.prohibidoEnBases, ``Reglas.contenidoValido]⟩,
  ⟨art 84, .formalizado [``Reglas.puedeOponerse, ``Reglas.cabeProposicionDerogatoria]⟩,
  ⟨art 85, .formalizado [``Reglas.tituloDe]⟩,
  ⟨art 86 1, .formalizado [``Reglas.articuloVedado, ``Reglas.decretoLeyValido]⟩,
  ⟨art 86 2, .formalizado [``Reglas.pasoDL, ``Reglas.estadoDL]⟩,
  ⟨art 86 3, .formalizado [``Reglas.tramitableComoProyectoEl]⟩,
  ⟨art 87 1, .formalizado [``Reglas.tieneIniciativa]⟩,
  ⟨art 87 2, .formalizado [``Reglas.iniciativaAutonomicaValida, ``Reglas.camaraDeEntrada]⟩,
  ⟨art 87 3, .formalizado [``Reglas.iniciativaPopularAdmisible,
    ``Reglas.excluidaDePopular]⟩,
  ⟨art 88, .formalizado [``Reglas.proyectoValido]⟩,
  ⟨art 89 1, .formalizado [``Reglas.normaProposiciones, ``Reglas.proposicionAdmisible]⟩,
  ⟨art 89 2, .formalizado [``Reglas.camaraDeEntrada]⟩,
  ⟨art 90 1, .formalizado [``Reglas.aplica, ``Reglas.resultado]⟩,
  ⟨art 90 2, .formalizado [``Reglas.vetoValido, ``Reglas.enmiendasValidas,
    ``Reglas.levantaVeto, ``Reglas.resultadoDe]⟩,
  ⟨art 90 3, .formalizado [``Reglas.esUrgente, ``Reglas.plazoSenadoDe]⟩,
  ⟨art 91, .formalizado [``Reglas.sancionEnPlazo, ``Reglas.actoRegio]⟩,
  ⟨art 92 1, .declarativo "Qué es una decisión política de especial trascendencia es \
    textura abierta; se registran el carácter consultivo y el cuerpo consultado."
    [``Reglas.referendumConsultivo, ``Reglas.cuerpoReferendum,
      ``Reglas.referendumVinculante]⟩,
  ⟨art 92 2, .formalizado [``Reglas.convocatoriaValida]⟩,
  ⟨art 92 3, .declarativo "Mandato al legislador orgánico; se registra la reserva de \
    ley orgánica." [``Reglas.normaReferendum, ``Reglas.reservasPropias]⟩
]

#guard coberturaCompleta (articulos 81 92) cobertura

end CE78.TituloIII.Leyes
