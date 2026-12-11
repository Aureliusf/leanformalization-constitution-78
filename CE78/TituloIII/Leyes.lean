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

/-- Días que como mínimo suman `m` meses consecutivos del calendario, para
menos de un año: la racha más corta empieza en un febrero de 28 días. -/
def minMesesSueltos : Nat → Nat
  | 0 => 0 | 1 => 28 | 2 => 59 | 3 => 89 | 4 => 120 | 5 => 150 | 6 => 181
  | 7 => 212 | 8 => 242 | 9 => 273 | 10 => 303 | _ => 334

/-- Días que como máximo suman `m` meses consecutivos del calendario, para
menos de un año, contando el febrero bisiesto. -/
def maxMesesSueltos : Nat → Nat
  | 0 => 0 | 1 => 31 | 2 => 62 | 3 => 92 | 4 => 123 | 5 => 153 | 6 => 184
  | 7 => 215 | 8 => 245 | 9 => 276 | 10 => 306 | _ => 337

/-- Días naturales que como mínimo suman `m` meses consecutivos: 365 por año
entero y la racha más corta para los meses sueltos. -/
def diasMinMeses (m : Nat) : Nat := 365 * (m / 12) + minMesesSueltos (m % 12)

/-- Días naturales que como máximo suman `m` meses consecutivos: 366 por año
entero y la racha más larga para los meses sueltos. -/
def diasMaxMeses (m : Nat) : Nat := 366 * (m / 12) + maxMesesSueltos (m % 12)

/-- El lapso es posible en el calendario: los meses completos suman entre
`diasMinMeses` y `diasMaxMeses` días (dos meses seguidos nunca bajan de 59) y
el resto no llega a un mes. -/
abbrev Lapso.coherente (t : Lapso) : Prop :=
  t.resto ≤ 30 ∧ diasMinMeses t.meses + t.resto ≤ t.dias ∧
  t.dias ≤ diasMaxMeses t.meses + t.resto

/-- Ningún mes tiene menos de 28 días. -/
theorem diasMinMeses_ge (m : Nat) : 28 * m ≤ diasMinMeses m := by
  have h : ∀ k, k < 12 → 28 * k ≤ minMesesSueltos k := by decide
  have := h (m % 12) (Nat.mod_lt _ (by omega))
  unfold diasMinMeses; omega

/-- Ningún mes tiene más de 31 días. -/
theorem diasMaxMeses_le (m : Nat) : diasMaxMeses m ≤ 31 * m := by
  have h : ∀ k, k < 12 → maxMesesSueltos k ≤ 31 * k := by decide
  have := h (m % 12) (Nat.mod_lt _ (by omega))
  unfold diasMaxMeses; omega

/-- Dos meses consecutivos o más suman al menos 59 días. -/
theorem diasMinMeses_dos {m : Nat} (h : m ≥ 2) : diasMinMeses m ≥ 59 := by
  have := diasMinMeses_ge m
  by_cases h2 : m = 2
  · subst h2; decide
  · omega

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

/-- El lapso es posible y cae dentro del plazo. Un lapso imposible no
acredita nada. -/
def enPlazo (p : Plazo) (t : Lapso) : Bool := decide t.coherente && dentroDe p t

/-- El lapso es posible y el plazo ya ha vencido. -/
def vencido (p : Plazo) (t : Lapso) : Bool := decide t.coherente && !dentroDe p t

/-- Días naturales que como mínimo dura el plazo. -/
def diasMin (p : Plazo) : Nat :=
  match p.unidad with
  | .horas => p.cantidad / 24
  | .dias => p.cantidad
  | .meses => diasMinMeses p.cantidad
  | .anios => 365 * p.cantidad

/-- Días naturales que como máximo dura el plazo. -/
def diasMax (p : Plazo) : Nat :=
  match p.unidad with
  | .horas => p.cantidad / 24 + 1
  | .dias => p.cantidad
  | .meses => diasMaxMeses p.cantidad
  | .anios => 366 * p.cantidad

/-- Días de un plazo para los cómputos que solo llevan la cuenta de los días
corridos (arts. 86.2 y 91).

INTERPRETACIÓN: en esos cómputos un mes vale 30 días y un año 365. Es exacto
para los plazos en días, que son los del texto vigente, y una aproximación
si una enmienda los pasa a meses o años. Se rechaza comparar la cantidad sin
mirar la unidad, que leería "dos meses" como dos días. -/
def diasComputo (p : Plazo) : Nat :=
  match p.unidad with
  | .horas => p.cantidad / 24
  | .dias => p.cantidad
  | .meses => 30 * p.cantidad
  | .anios => 365 * p.cantidad

/-- Para un plazo en días el cómputo es exacto. -/
theorem diasComputo_dias (n : Nat) : diasComputo (dias n) = n := rfl

/-- Un plazo de `k` meses se agota como muy tarde a los `31 k` días. -/
theorem dias_le_of_dentro_meses {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : dentroDe (meses k) t) : t.dias ≤ 31 * k := by
  simp [dentroDe] at h
  obtain ⟨h1, _, h3⟩ := hc
  have := diasMaxMeses_le t.meses
  omega

/-- `k` meses no transcurren antes de `28 k` días. -/
theorem dias_ge_of_transcurrido_meses {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : transcurrido (meses k) t) : t.dias ≥ 28 * k := by
  simp [transcurrido] at h
  obtain ⟨_, h2, _⟩ := hc
  have := diasMinMeses_ge t.meses
  omega

/-- Dos meses no transcurren antes de 59 días: la cota de 28 días por mes
solo vale para un mes suelto. -/
theorem dias_ge_of_transcurrido_dos_meses {t : Lapso} (hc : t.coherente)
    (h : transcurrido (meses 2) t) : t.dias ≥ 59 := by
  simp [transcurrido] at h
  obtain ⟨_, h2, _⟩ := hc
  have := diasMinMeses_dos h
  omega

/-- A los `31 k` días han transcurrido `k` meses. -/
theorem transcurrido_meses_of_dias {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : t.dias ≥ 31 * k) : transcurrido (meses k) t = true := by
  simp [transcurrido]
  obtain ⟨h1, _, h3⟩ := hc
  have := diasMaxMeses_le t.meses
  omega

/-- Pasados `31 k` días ya no se está dentro de un plazo de `k` meses. -/
theorem fuera_meses_of_dias {k : Nat} {t : Lapso} (hc : t.coherente)
    (h : t.dias > 31 * k) : dentroDe (meses k) t = false := by
  cases hd : dentroDe (meses k) t with
  | false => rfl
  | true => have := dias_le_of_dentro_meses hc hd; omega

/-- Lapsos imposibles que la coherencia rechaza: dos meses en un día y dos
meses en 56 días (dos febreros seguidos). Dos meses en 59 días sí caben. -/
example : ¬ (⟨2, 0, 1⟩ : Lapso).coherente ∧ ¬ (⟨2, 0, 56⟩ : Lapso).coherente ∧
    (⟨2, 0, 59⟩ : Lapso).coherente ∧ (⟨2, 0, 62⟩ : Lapso).coherente ∧
    ¬ (⟨2, 0, 63⟩ : Lapso).coherente := by decide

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
art. 81.1 y el "Derecho electoral general" del art. 86.1 son la misma
materia, `regimenElectoralGeneral`: las dos expresiones designan las normas
generales de las elecciones. Se rechaza tratarlas como materias distintas
por la diferencia de palabras, que dejaría al decreto-ley regular el régimen
electoral general que el art. 86.1 le veda. -/
inductive Materia where
  /-- Art. 81.1: desarrollo de los derechos fundamentales y de las libertades
  públicas. -/
  | desarrolloDerechosFundamentales
  /-- Art. 81.1: aprobación de los Estatutos de Autonomía. -/
  | estatutosAutonomia
  /-- Art. 81.1: régimen electoral general. Art. 86.1: Derecho electoral
  general. -/
  | regimenElectoralGeneral
  /-- Art. 81.1, "las demás previstas en la Constitución": la materia que el
  apartado `r` reserva a ley orgánica. -/
  | reservada (r : Ref)
  /-- Art. 86.1: ordenamiento de las instituciones básicas del Estado. -/
  | institucionesBasicas
  /-- Art. 86.1: régimen de las Comunidades Autónomas. -/
  | regimenComunidadesAutonomas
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

/-- Art. 87.2: órgano de una Cámara que recibe un texto. -/
inductive OrganoDeCamara where
  | mesa | pleno | presidente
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
  /-- Art. 86.2: el decreto-ley ha de ser sometido al Congreso antes del
  debate y la votación de totalidad. -/
  sometimientoPrevio : Bool
  /-- Art. 86.2: el Congreso se convoca al efecto si no está reunido. -/
  convocatoriaAlEfecto : Bool
  /-- Art. 86.2: norma que fija el procedimiento especial y sumario. -/
  normaProcedimientoDecretoLey : Norma
  /-- Art. 86.3: durante el plazo cabe tramitarlo como proyecto de ley por el
  procedimiento de urgencia. -/
  tramitableComoProyecto : Bool
  /-- Art. 86.3: quién decide tramitarlo como proyecto de ley ("las
  Cortes"). -/
  organoTramitacionProyecto : Organo
  /-- Art. 86.3: esa tramitación es por el procedimiento de urgencia. -/
  tramitacionPorUrgencia : Bool
  /-- Art. 87.1: titulares de la iniciativa legislativa. -/
  iniciativa : List Organo
  /-- Art. 87.2: vías de las Asambleas de las Comunidades Autónomas. -/
  viasAsambleas : List ViaAsamblea
  /-- Art. 87.2: a quién solicitan las Asambleas la adopción de un proyecto
  de ley. -/
  destinatarioSolicitud : Organo
  /-- Art. 87.2: órgano de la Cámara al que remiten sus proposiciones ("la
  Mesa del Congreso"). -/
  receptorProposicionesAsambleas : OrganoDeCamara
  /-- Art. 87.2: máximo de miembros de la Asamblea delegados ante el
  Congreso. -/
  maxDelegados : Nat
  /-- Art. 87.2: los delegados han de ser "miembros de la Asamblea". -/
  delegadosMiembros : Bool
  /-- Art. 87.2: los delegados lo son como "encargados de su defensa". -/
  delegadosParaDefensa : Bool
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
  /-- Art. 89.2: solo se remiten las proposiciones que el Senado "tome en
  consideración". -/
  senadoTomaEnConsideracion : Bool
  /-- Art. 89.2: en el Congreso se tramitan "como tal proposición". -/
  tramiteProposicionSenado : Iniciativa
  /-- Art. 87.2: Cámara a cuya Mesa remiten sus proposiciones las Asambleas. -/
  camaraProposicionesAsambleas : Organo
  /-- Art. 90.1: clases de proyecto a las que se aplica la tramitación. -/
  clasesBicamerales : List Norma
  /-- Art. 90.1: Cámara que aprueba primero. -/
  camaraPrimera : Organo
  /-- Art. 90.1: Cámara que delibera después. -/
  camaraSegunda : Organo
  /-- Art. 90.1: el Presidente del Congreso da inmediata cuenta del proyecto
  aprobado al Presidente del Senado; sin esa remisión el Senado no delibera. -/
  cuentaAlSenado : Bool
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
  /-- Art. 91: la publicación que el Rey ordena es "inmediata". -/
  publicacionInmediata : Bool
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
    .regimenElectoralGeneral]
  camaraConvalidacion := .congreso
  plazoConvalidacion := dias 30
  mayoriaConvalidacion := .simple
  sometimientoPrevio := true
  convocatoriaAlEfecto := true
  normaProcedimientoDecretoLey := .reglamentoParlamentario
  tramitableComoProyecto := true
  organoTramitacionProyecto := .cortesGenerales
  tramitacionPorUrgencia := true
  iniciativa := [.gobierno, .congreso, .senado]
  viasAsambleas := [.solicitarProyectoAlGobierno, .remitirProposicionAlCongreso]
  destinatarioSolicitud := .gobierno
  receptorProposicionesAsambleas := .mesa
  maxDelegados := 3
  delegadosMiembros := true
  delegadosParaDefensa := true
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
  senadoTomaEnConsideracion := true
  tramiteProposicionSenado := .proposicionDeLey
  camaraProposicionesAsambleas := .congreso
  clasesBicamerales := [.leyOrdinaria, .leyOrganica]
  camaraPrimera := .congreso
  camaraSegunda := .senado
  cuentaAlSenado := true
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
  publicacionInmediata := true
  referendumConsultivo := true
  cuerpoReferendum := .cuerpoElectoral
  convocaReferendum := .rey
  proponeReferendum := .presidenteGobierno
  autorizaReferendum := .congreso
  normaReferendum := .leyOrganica

/-- Quórum con el que se evalúan los ejemplos y los invariantes: más de la
mitad de los miembros, el valor vigente del art. 79.1. La fracción en vigor
la fija `Camaras.Reglas.quorum`, y las funciones de este módulo la reciben
como parámetro. -/
abbrev quorumEjemplo : Nat × Nat := (1, 2)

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

/-- Art. 81.2: la votación de `camara` aprueba, modifica o deroga la ley
orgánica. `finalSobreConjunto` dice si es la votación final sobre el conjunto
del proyecto; `quorum` es la fracción del art. 79.1.

INTERPRETACIÓN: la mayoría absoluta se exige solo en el Congreso y solo en
esa votación. Se rechaza exigirla también en el Senado o en las votaciones
de cada artículo; por lo mismo, una votación del Senado no cumple el
art. 81.2 por amplia que sea. -/
def Reglas.apruebaOrganica (r : Reglas) (quorum : Nat × Nat) (camara : Organo)
    (v : Votacion) (finalSobreConjunto : Bool) : Bool :=
  camara == r.camaraOrganica && v.valida quorum && r.mayoriaOrganica.alcanzada v &&
  (!r.votacionFinalConjunto || finalSobreConjunto)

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
  /-- El Gobierno invoca la extraordinaria y urgente necesidad. -/
  invocaNecesidad : Bool
  /-- Concurre de hecho la extraordinaria y urgente necesidad. Es textura
  abierta: el modelo no la valora, la recibe como hecho del caso. -/
  concurreNecesidad : Bool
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
límites materiales.

INTERPRETACIÓN: "en caso de extraordinaria y urgente necesidad" es un
presupuesto de hecho, no una fórmula: el decreto-ley ha de invocarla y
además ha de concurrir. Se rechaza darlo por cumplido con la sola
invocación del Gobierno. -/
def Reglas.decretoLeyValido (r : Reglas) (d : DecretoLey) : Bool :=
  d.dictadoPor == r.organoDecretoLey &&
  (!r.exigeNecesidad || (d.invocaNecesidad && d.concurreNecesidad)) &&
  !d.articulosAfectados.any r.articuloVedado &&
  !d.materias.any r.materiasVedadasDecretoLey.contains

/-- Estado de un decreto-ley promulgado. -/
inductive EstadoDL where
  /-- Disposición provisional. `dia` son los días del plazo ya corridos;
  `sometido`, si ya se ha sometido al Congreso; `convocado`, si el Congreso
  ha sido convocado al efecto. -/
  | provisional (dia : Nat) (sometido convocado : Bool)
  | convalidado
  | derogado
  deriving DecidableEq, Repr

/-- Lo que le puede pasar a un decreto-ley. -/
inductive EventoDL where
  /-- Corre un día del plazo. -/
  | dia
  /-- El decreto-ley se somete al Congreso para debate y votación de
  totalidad. -/
  | sometimiento
  /-- El Congreso, que no está reunido, es convocado al efecto. -/
  | convocatoria
  /-- `camara` celebra la votación de totalidad. `reunida` dice si la Cámara
  estaba reunida en período de sesiones, sin necesidad de convocatoria. -/
  | votacion (camara : Organo) (reunida : Bool) (v : Votacion)
  deriving Repr

/-- El estado ya no cambia. -/
def EstadoDL.definitivo : EstadoDL → Bool
  | .provisional .. => false
  | _ => true

/-- Art. 86.2: días del plazo de convalidación (ver `diasComputo`). -/
def Reglas.diasConvalidacion (r : Reglas) : Nat := diasComputo r.plazoConvalidacion

/-- Art. 86.2: la votación de totalidad se celebra en sesión hábil: en la
Cámara que el texto nombra, sobre un decreto-ley que le ha sido sometido, y
estando reunida o convocada al efecto. -/
def Reglas.sesionHabil (r : Reglas) (sometido convocado : Bool) (camara : Organo)
    (reunida : Bool) : Bool :=
  camara == r.camaraConvalidacion && (!r.sometimientoPrevio || sometido) &&
  (reunida || convocado)

/-- Art. 86.2: transición del decreto-ley. `quorum` es la fracción del
art. 79.1.

INTERPRETACIÓN: si el plazo corre entero sin pronunciamiento expreso, el
decreto-ley queda derogado: es una disposición "provisional" y la
convalidación ha de ser expresa y "dentro de dicho plazo". Se rechaza que el
silencio del Congreso lo mantenga en vigor.

INTERPRETACIÓN: la votación de totalidad que no reúne la mayoría deroga el
decreto-ley; el empate no convalida. Se rechaza que haga falta una mayoría
para derogar.

INTERPRETACIÓN: una votación que no es un acuerdo del Congreso sobre el
decreto-ley (otra Cámara, sin sometimiento previo, sin estar reunido ni
convocado, sin quórum o incoherente) no es el pronunciamiento expreso: el
decreto-ley sigue provisional y el plazo sigue corriendo. Se rechaza que una
votación así lo convalide o lo derogue.

INTERPRETACIÓN: "inmediatamente sometidos" no fija un término propio; el
modelo exige que el sometimiento preceda a la votación y que todo ocurra
dentro del plazo. La convocatoria "al efecto" presupone un decreto-ley ya
sometido. Se rechaza poner una cifra a "inmediatamente".

INTERPRETACIÓN: el texto dice "treinta días" sin calificarlos, a diferencia
de los "veinte días naturales" del art. 90.3. El modelo cuenta días del
plazo sin decidir si son hábiles o naturales: cada evento `dia` es un día
computable. El último día hábil es el que agota la cuenta (`provisional`
con `dia` igual al plazo): ese día aún cabe votar, y el día siguiente el
decreto-ley está derogado. Un estado con más días que el plazo está vencido
y cualquier evento lo deroga. -/
def Reglas.pasoDL (r : Reglas) (quorum : Nat × Nat) : EstadoDL → EventoDL → EstadoDL
  | .provisional d s c, ev =>
      if d > r.diasConvalidacion then .derogado
      else match ev with
        | .dia => if d < r.diasConvalidacion then .provisional (d + 1) s c else .derogado
        | .sometimiento => .provisional d true c
        | .convocatoria => .provisional d s (c || (s && r.convocatoriaAlEfecto))
        | .votacion camara reunida v =>
            if r.sesionHabil s c camara reunida && v.valida quorum then
              if r.mayoriaConvalidacion.alcanzada v then .convalidado else .derogado
            else .provisional d s c
  | .convalidado, _ => .convalidado
  | .derogado, _ => .derogado

/-- Art. 86.2: estado del decreto-ley tras una secuencia de eventos desde su
promulgación. -/
def Reglas.estadoDL (r : Reglas) (quorum : Nat × Nat) (evs : List EventoDL) : EstadoDL :=
  evs.foldl (r.pasoDL quorum) (.provisional 0 false false)

/-- Días del plazo que corren en una secuencia de eventos. -/
def diasDe : List EventoDL → Nat
  | [] => 0
  | .dia :: es => diasDe es + 1
  | _ :: es => diasDe es

/-- Art. 86.3: la decisión de tramitar un decreto-ley como proyecto de ley. -/
structure TramitacionComoProyecto where
  /-- Quién lo acuerda. -/
  acordadaPor : Organo
  /-- Día en que se acuerda, contado desde la promulgación. -/
  dia : Nat
  /-- Se acuerda tramitarlo por el procedimiento de urgencia. -/
  porUrgencia : Bool
  deriving Repr

/-- Art. 86.3: la decisión de tramitar el decreto-ley como proyecto de ley
la toman las Cortes, dentro del plazo y por el procedimiento de urgencia.

INTERPRETACIÓN: "durante el plazo establecido en el apartado anterior" se
lee por el calendario: la tramitación como proyecto ha de acordarse dentro
de los treinta días, haya o no votado ya el Congreso la convalidación. Se
rechaza abrirla después del plazo. -/
def Reglas.tramitacionComoProyectoValida (r : Reglas) (t : TramitacionComoProyecto) : Bool :=
  r.tramitableComoProyecto && t.acordadaPor == r.organoTramitacionProyecto &&
  decide (t.dia ≤ r.diasConvalidacion) && (!r.tramitacionPorUrgencia || t.porUrgencia)

/-! ## Iniciativa (arts. 87–89) -/

/-- Art. 87.1: ¿tiene el órgano iniciativa legislativa? -/
def Reglas.tieneIniciativa (r : Reglas) (o : Organo) : Bool := r.iniciativa.contains o

/-- Art. 87.2: un delegado de la Asamblea ante el Congreso. -/
structure Delegado where
  /-- Es miembro de la Asamblea que lo delega. -/
  miembroDeLaAsamblea : Bool
  /-- Se le encarga la defensa de la proposición. -/
  encargadoDeLaDefensa : Bool
  deriving Repr

/-- A quién se dirige la actuación de una Asamblea. -/
inductive Destinatario where
  /-- Un órgano que no es una Cámara. -/
  | organo (o : Organo)
  /-- Un órgano interno de una Cámara. -/
  | deCamara (camara : Organo) (organo : OrganoDeCamara)
  deriving DecidableEq, Repr

/-- Una actuación de una Asamblea autonómica al amparo del art. 87.2. -/
structure IniciativaAutonomica where
  via : ViaAsamblea
  /-- A quién se dirige la solicitud o se remite la proposición. -/
  destinatario : Destinatario
  /-- Miembros delegados para la defensa de la proposición. -/
  delegados : List Delegado
  /-- Cámara ante la que se les delega. -/
  delegadosAnte : Organo
  deriving Repr

/-- Art. 87.2: los delegados no pasan del máximo, son miembros de la Asamblea
y van encargados de la defensa de la proposición. -/
def Reglas.delegacionDefensaValida (r : Reglas) (ds : List Delegado) : Bool :=
  decide (ds.length ≤ r.maxDelegados) &&
  ds.all fun d => (!r.delegadosMiembros || d.miembroDeLaAsamblea) &&
    (!r.delegadosParaDefensa || d.encargadoDeLaDefensa)

/-- Art. 87.2: la actuación usa una vía prevista y se dirige a quien el
texto dice: la solicitud al Gobierno, la proposición a la Mesa del Congreso
con delegados válidos ante esa Cámara.

INTERPRETACIÓN: la delegación de miembros acompaña solo a la remisión de una
proposición ("delegando ante dicha Cámara"); en la solicitud al Gobierno el
modelo no mira los delegados. Se rechaza exigir o limitar delegados ante el
Gobierno. -/
def Reglas.iniciativaAutonomicaValida (r : Reglas) (i : IniciativaAutonomica) : Bool :=
  r.viasAsambleas.contains i.via &&
  match i.via with
  | .solicitarProyectoAlGobierno => i.destinatario == .organo r.destinatarioSolicitud
  | .remitirProposicionAlCongreso =>
      i.destinatario ==
        .deCamara r.camaraProposicionesAsambleas r.receptorProposicionesAsambleas &&
      i.delegadosAnte == r.camaraProposicionesAsambleas &&
      r.delegacionDefensaValida i.delegados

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

/-- Art. 89.2: lo que el Senado hace con una proposición de ley nacida en
él. -/
structure ProposicionDelSenado where
  /-- El Senado la ha tomado en consideración. -/
  tomadaEnConsideracion : Bool
  /-- Cámara a la que se remite. -/
  remitidaA : Organo
  /-- Clase de iniciativa como la que se tramita allí. -/
  tramitadaComo : Iniciativa
  deriving Repr

/-- Art. 89.2: la proposición del Senado se remite al Congreso solo si el
Senado la ha tomado en consideración, y allí se tramita como proposición de
ley. La toma en consideración es un acuerdo del Senado que la función recibe
como hecho. -/
def Reglas.remisionDelSenadoValida (r : Reglas) (p : ProposicionDelSenado) : Bool :=
  (!r.senadoTomaEnConsideracion || p.tomadaEnConsideracion) &&
  p.remitidaA == r.camaraProposicionesSenado &&
  p.tramitadaComo == r.tramiteProposicionSenado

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

/-- Estado procesal del Senado ante el texto recibido del Congreso. No
depende de lo que valgan sus intentos de veto o enmienda. -/
inductive FaseSenado where
  /-- Sigue deliberando; `ahora` es el tiempo corrido desde la recepción. -/
  | deliberando (ahora : Lapso)
  /-- Ha dado por terminada su deliberación. -/
  | terminado
  deriving Repr

/-- El mensaje con el que el Senado objeta el texto. Los lapsos se cuentan
desde el día de la recepción. -/
inductive MensajeSenado where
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
  /-- Se pronuncia sobre las enmiendas, una votación por enmienda. `final`
  es la votación final sobre el conjunto del texto resultante, si se
  celebra. -/
  | pronunciamiento (vs : List Votacion) (final : Option Votacion)
  deriving Repr

/-- La tramitación del art. 90 de un proyecto. -/
structure Tramite where
  /-- Clase del proyecto. -/
  clase : Norma
  /-- Art. 90.1: el Congreso lo ha aprobado (por el art. 79.2 o, si es
  orgánico, por `Reglas.apruebaOrganica`). -/
  aprobadoCongreso : Bool
  /-- Art. 90.1: el Presidente del Congreso ha dado cuenta del proyecto al
  Presidente del Senado y este ha recibido el texto. Abre el plazo del
  Senado. -/
  recibidoPorSenado : Bool
  /-- Art. 90.3: quién lo ha declarado urgente, si alguien. -/
  urgencia : Option Organo := none
  /-- Estado procesal del Senado. -/
  fase : FaseSenado
  /-- El mensaje que el Senado sostiene, si ha enviado alguno. Si lo ha
  intentado más de una vez, el último. -/
  mensaje : Option MensajeSenado := none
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
mayoría exigida en una votación del Senado con quórum (art. 79.1). -/
def Reglas.vetoValido (r : Reglas) (quorum : Nat × Nat) (p : Plazo) (v : Votacion)
    (motivado : Bool) (cuando : Lapso) : Bool :=
  v.valida quorum && r.mayoriaVeto.alcanzada v && (!r.mensajeMotivado || motivado) &&
  enPlazo p cuando

/-- Art. 90.2: las enmiendas existen si llegan en plazo y motivadas. -/
def Reglas.enmiendasValidas (r : Reglas) (p : Plazo) (n : Nat) (motivado : Bool)
    (cuando : Lapso) : Bool :=
  decide (n > 0) && (!r.mensajeMotivado || motivado) && enPlazo p cuando

/-- Art. 90.2: la votación del Congreso ratifica el texto inicial: por la
mayoría de levantamiento en cualquier momento, o por la tardía una vez
transcurrida la espera desde la interposición del veto. La votación ha de
tener quórum (art. 79.1) y el lapso ha de ser posible en el calendario.

INTERPRETACIÓN: la regla vale igual para los proyectos de ley orgánica; el
art. 90.1 abre la tramitación a los de "ley ordinaria u orgánica" y la
votación final sobre el conjunto del art. 81.2 ya se celebró sobre ese mismo
texto inicial. Se rechaza exigir mayoría absoluta para levantar el veto a
una ley orgánica pasados los dos meses. -/
def Reglas.levantaVeto (r : Reglas) (quorum : Nat × Nat) (v : Votacion)
    (desdeVeto : Lapso) : Bool :=
  v.valida quorum && decide desdeVeto.coherente &&
  (r.mayoriaLevantamiento.alcanzada v ||
    (transcurrido r.esperaLevantamiento desdeVeto && r.mayoriaLevantamientoTardio.alcanzada v))

/-- Art. 90.2: dónde queda el proyecto cuando el Senado no sostiene ningún
veto ni enmienda válidos.

INTERPRETACIÓN: si el plazo del Senado corre sin veto ni enmiendas, o el
Senado termina antes sin oponerlos, el proyecto puede someterse al Rey: el
art. 90.2 solo impide la sanción "en caso de veto" o de enmiendas. Se
rechaza que el silencio del Senado retenga el proyecto. Mientras delibera y
el plazo no consta vencido, el proyecto espera. -/
def sinObjecion (p : Plazo) : FaseSenado → Resultado
  | .deliberando ahora => if vencido p ahora then .sancionable 0 else .pendiente
  | .terminado => .sancionable 0

/-- Arts. 81.2 y 90.2: la votación final sobre el conjunto del texto que
resulta de aceptar enmiendas del Senado a un proyecto orgánico. -/
def Reglas.finalOrganica (r : Reglas) (quorum : Nat × Nat) : Option Votacion → Bool
  | some w => r.apruebaOrganica quorum r.camaraPrimera w true
  | none => false

/-- Art. 90.2: resultado de la tramitación con plazo `p` para el Senado.
`organica` dice si el proyecto exige la mayoría del art. 81.2; `quorum` es
la fracción del art. 79.1.

INTERPRETACIÓN: "oponer su veto o introducir enmiendas" son alternativas; un
mismo mensaje no hace las dos cosas.

INTERPRETACIÓN: un veto o unas enmiendas fuera de plazo, sin motivar o, el
veto, sin la mayoría exigida o sin quórum no existen como tales. No agotan
el plazo del Senado: el proyecto queda como si no hubiera mensaje, pendiente
mientras el Senado delibera en plazo y sancionable cuando termina o el plazo
vence (`sinObjecion`). Se rechaza que un intento fallido retrase la sanción
más allá del plazo y se rechaza que la adelante.

INTERPRETACIÓN: una ratificación que no reúne la mayoría deja el proyecto
pendiente, no rechazado: el texto no pone término al Congreso y este puede
volver a votar. Se rechaza que el veto no levantado a la primera sea
definitivo.

INTERPRETACIÓN ("aceptándolas o no por mayoría simple"): la mayoría simple
se exige para aceptar. Toda votación con quórum que no la reúne, incluido el
empate, es un pronunciamiento válido que no acepta la enmienda, y el proyecto
sigue con el texto del Congreso en ese punto. Se rechaza exigir una mayoría
para rechazar, que dejaría el proyecto sin salida en caso de empate. El
pronunciamiento ha de cubrir todas las enmiendas con votaciones con quórum;
si no, el proyecto espera.

INTERPRETACIÓN (arts. 81.2 y 90.2): si el Congreso acepta alguna enmienda
del Senado a un proyecto orgánico, el texto ya no es el que reunió la
mayoría absoluta, y el proyecto solo puede someterse al Rey tras una
votación final sobre el conjunto del texto resultante con la mayoría del
art. 81.2. Se rechaza que la mayoría simple del art. 90.2 baste para fijar
el texto definitivo de una ley orgánica. Si no acepta ninguna, el texto es
el inicial y no hace falta votarlo otra vez. -/
def Reglas.resultadoDe (r : Reglas) (quorum : Nat × Nat) (p : Plazo) (organica : Bool)
    (fase : FaseSenado) : Option MensajeSenado → RespuestaCongreso → Resultado
  | none, _ => sinObjecion p fase
  | some (.veto v motivado cuando), c =>
      if r.vetoValido quorum p v motivado cuando then
        match c with
        | .ratificacion w desdeVeto =>
            if r.levantaVeto quorum w desdeVeto then .sancionable 0 else .pendiente
        | _ => .pendiente
      else sinObjecion p fase
  | some (.enmiendas n motivado cuando), c =>
      if r.enmiendasValidas p n motivado cuando then
        match c with
        | .pronunciamiento vs final =>
            if vs.length = n ∧ vs.all (·.valida quorum) = true then
              if vs.countP r.mayoriaEnmiendas.alcanzada = 0 ∨ organica = false ∨
                  r.finalOrganica quorum final = true then
                .sancionable (vs.countP r.mayoriaEnmiendas.alcanzada)
              else .pendiente
            else .pendiente
        | _ => .pendiente
      else sinObjecion p fase

/-- Art. 90: resultado de la tramitación de un proyecto. Mientras el Senado
no ha recibido el texto (art. 90.1) su plazo no ha empezado y el proyecto
espera. -/
def Reglas.resultado (r : Reglas) (quorum : Nat × Nat) (t : Tramite) : Resultado :=
  if r.aplica t then
    if r.cuentaAlSenado && !t.recibidoPorSenado then .pendiente
    else r.resultadoDe quorum (r.plazoSenadoDe t)
      (r.exigeMayoriaOrganica t.clase .aprobacion) t.fase t.mensaje t.congreso
  else .sinTramite

/-! ## Sanción y referéndum (arts. 91 y 92) -/

/-- Art. 91: la sanción llega en plazo; `dia` cuenta desde la aprobación por
las Cortes Generales (ver `diasComputo`).

INTERPRETACIÓN: el plazo obliga al Rey, pero el texto no dice qué ocurre si
se incumple; la función solo dice si se cumplió. -/
def Reglas.sancionEnPlazo (r : Reglas) (dia : Nat) : Bool :=
  dia ≤ diasComputo r.plazoSancion

/-- Art. 91: ¿corresponde este acto al Rey sobre la ley aprobada? -/
def Reglas.actoRegio (r : Reglas) (o : Organo) (a : ActoRegio) : Bool :=
  o == r.organoSancion && r.actosRegios.contains a

/-- Art. 91: lo actuado sobre una ley tras su paso por las Cortes. -/
structure ActuacionRegia where
  /-- Quién actúa. -/
  actor : Organo
  /-- La ley ha sido aprobada por las Cortes Generales. -/
  aprobadaPorCortes : Bool
  /-- Día de la sanción, contado desde esa aprobación. -/
  diaSancion : Nat
  /-- Actos realizados, en el orden en que se hicieron. -/
  actos : List ActoRegio
  /-- La publicación que se ordena es inmediata. -/
  ordenaPublicacionInmediata : Bool
  deriving Repr

/-- Art. 91: los actos realizados siguen el orden del texto, sin saltos:
sanción, promulgación y orden de publicación. Vale también para una
actuación a medias. -/
def Reglas.secuenciaRegia (r : Reglas) (actos : List ActoRegio) : Bool :=
  actos.isPrefixOf r.actosRegios

/-- Art. 91: la actuación está completa y en regla: el Rey sanciona en plazo
una ley aprobada por las Cortes, la promulga y ordena su inmediata
publicación, en ese orden. -/
def Reglas.actuacionRegiaValida (r : Reglas) (a : ActuacionRegia) : Bool :=
  a.actor == r.organoSancion && a.aprobadaPorCortes && r.sancionEnPlazo a.diaSancion &&
  a.actos == r.actosRegios && (!r.publicacionInmediata || a.ordenaPublicacionInmediata)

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
aunque ganen la votación. La unanimidad del Senado no cumple el art. 81.2. -/
example :
    vigente.apruebaOrganica quorumEjemplo .congreso ⟨350, 350, 176, 174⟩ true = true ∧
    vigente.apruebaOrganica quorumEjemplo .congreso ⟨350, 340, 175, 165⟩ true = false ∧
    Mayoria.simple.alcanzada ⟨350, 340, 175, 165⟩ = true ∧
    vigente.apruebaOrganica quorumEjemplo .senado ⟨266, 266, 266, 0⟩ true = false := by decide

/-- La mayoría absoluta en una votación que no es la final sobre el conjunto
no aprueba la ley orgánica. -/
theorem organica_exige_votacion_final (q : Nat × Nat) (o : Organo) (v : Votacion) :
    vigente.apruebaOrganica q o v false = false := by
  simp [Reglas.apruebaOrganica, vigente]

/-- Art. 79.1: sin quórum no hay acuerdo, con cualesquiera reglas y sea cual
sea la mayoría exigida. -/
theorem organica_exige_quorum (r : Reglas) (q : Nat × Nat) (o : Organo) (v : Votacion)
    (b : Bool) (h : v.valida q = false) : r.apruebaOrganica q o v b = false := by
  simp [Reglas.apruebaOrganica, h]

/-- Aunque una enmienda rebajara la mayoría a la simple, un solo Diputado
presente en un Congreso de 350 no aprueba nada: no hay quórum. -/
example :
    { vigente with mayoriaOrganica := .simple }.apruebaOrganica quorumEjemplo .congreso
      ⟨350, 1, 1, 0⟩ true = false ∧
    { vigente with mayoriaOrganica := .simple }.apruebaOrganica quorumEjemplo .congreso
      ⟨350, 176, 90, 86⟩ true = true := by decide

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
  concurreNecesidad := true
  articulosAfectados := []
  materias := [.otra, .tributaria]

/-- El ejemplo es válido, y cada límite del art. 86.1 lo invalida por
separado. -/
theorem decretos_ley_ejemplo :
    vigente.decretoLeyValido decretoLeyEjemplo = true ∧
    vigente.decretoLeyValido { decretoLeyEjemplo with invocaNecesidad := false } = false ∧
    vigente.decretoLeyValido { decretoLeyEjemplo with concurreNecesidad := false } = false ∧
    vigente.decretoLeyValido { decretoLeyEjemplo with dictadoPor := .congreso } = false ∧
    vigente.decretoLeyValido { decretoLeyEjemplo with articulosAfectados := [31] } = false ∧
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.regimenElectoralGeneral] } = false ∧
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.regimenComunidadesAutonomas] } = false ∧
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.institucionesBasicas] } = false := by decide

/-- La materia electoral general es una sola y queda cerrada por las cuatro
vías: es de ley orgánica (art. 81.1), no se delega (art. 82.1), no la toca un
decreto-ley (art. 86.1) ni la iniciativa popular (art. 87.3). -/
theorem materia_electoral_cerrada :
    vigente.esOrganica [] .regimenElectoralGeneral = true ∧
    vigente.delegacionValida []
      { basesEjemplo with materias := [.regimenElectoralGeneral] } = false ∧
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.regimenElectoralGeneral] } = false ∧
    vigente.iniciativaPopularAdmisible [] ⟨500000, [.regimenElectoralGeneral]⟩ = false := by
  decide

/-- Lectura literal: la materia orgánica del art. 81.1 no está, por serlo,
vedada al decreto-ley; el art. 86.1 tiene su propia lista, que solo coincide
con la del art. 81.1 en la materia electoral. -/
example :
    vigente.decretoLeyValido
      { decretoLeyEjemplo with materias := [.reservada (art 87 3)] } = true := by decide

/-- Un decreto-ley válido no toca ninguna materia vedada, con cualesquiera
reglas. -/
theorem decretoLey_sin_vedadas (r : Reglas) (d : DecretoLey)
    (h : r.decretoLeyValido d = true) (m : Materia) (hm : m ∈ d.materias) :
    r.materiasVedadasDecretoLey.contains m = false := by
  simp only [Reglas.decretoLeyValido, Bool.and_eq_true, Bool.not_eq_true',
    List.any_eq_false] at h
  simpa using h.2 m hm

/-- Los estados definitivos son absorbentes. -/
theorem definitivo_absorbe (r : Reglas) (q : Nat × Nat) (evs : List EventoDL) (e : EstadoDL)
    (h : e.definitivo = true) : evs.foldl (r.pasoDL q) e = e := by
  induction evs with
  | nil => rfl
  | cons ev es ih => cases e <;> simp_all [EstadoDL.definitivo, Reglas.pasoDL]

/-- La transición está guardada: un estado provisional con más días que el
plazo está vencido y cualquier evento lo deroga, también una votación
favorable. -/
theorem vencido_deroga (r : Reglas) (q : Nat × Nat) (d : Nat) (s c : Bool) (ev : EventoDL)
    (h : d > r.diasConvalidacion) : r.pasoDL q (.provisional d s c) ev = .derogado := by
  simp [Reglas.pasoDL, h]

/-- Mientras es provisional, el decreto-ley lleva la cuenta de los días y no
pasa del plazo. -/
theorem provisional_o_definitivo (r : Reglas) (q : Nat × Nat) (evs : List EventoDL)
    (d : Nat) (s c : Bool) (hd : d ≤ r.diasConvalidacion) :
    (evs.foldl (r.pasoDL q) (.provisional d s c)).definitivo = true ∨
    ((∃ s' c', evs.foldl (r.pasoDL q) (.provisional d s c)
        = .provisional (d + diasDe evs) s' c') ∧
      d + diasDe evs ≤ r.diasConvalidacion) := by
  induction evs generalizing d s c with
  | nil => exact .inr ⟨⟨s, c, rfl⟩, hd⟩
  | cons ev es ih =>
    have hng : ¬ d > r.diasConvalidacion := by omega
    cases ev with
    | dia =>
      by_cases hlt : d < r.diasConvalidacion
      · have := ih (d + 1) s c hlt
        simp only [List.foldl_cons, Reglas.pasoDL, hng, hlt, ite_true, ite_false, diasDe]
          at this ⊢
        rcases this with h | ⟨⟨s', c', h1⟩, h2⟩
        · exact .inl h
        · exact .inr ⟨⟨s', c', by rw [h1]; congr 1; omega⟩, by omega⟩
      · simp only [List.foldl_cons, Reglas.pasoDL, hng, hlt, ite_false]
        rw [definitivo_absorbe r q es .derogado rfl]
        exact .inl rfl
    | sometimiento =>
      simpa only [List.foldl_cons, Reglas.pasoDL, hng, ite_false, diasDe] using ih d true c hd
    | convocatoria =>
      simpa only [List.foldl_cons, Reglas.pasoDL, hng, ite_false, diasDe] using
        ih d s (c || (s && r.convocatoriaAlEfecto)) hd
    | votacion camara reunida v =>
      simp only [List.foldl_cons, Reglas.pasoDL, hng, ite_false, diasDe]
      split
      · split
        · rw [definitivo_absorbe r q es .convalidado rfl]; exact .inl rfl
        · rw [definitivo_absorbe r q es .derogado rfl]; exact .inl rfl
      · exact ih d s c hd

/-- Art. 86.2, sin limbo: vencido el plazo, es decir, corrido el primer día
posterior al último hábil, el decreto-ley está convalidado o derogado, pase
lo que pase y con cualesquiera reglas. Con el plazo justo agotado todavía
puede estar provisional (`ultimo_dia_habil`). -/
theorem decretoLey_sin_limbo (r : Reglas) (q : Nat × Nat) (evs : List EventoDL)
    (h : diasDe evs > r.diasConvalidacion) :
    r.estadoDL q evs = .convalidado ∨ r.estadoDL q evs = .derogado := by
  have := provisional_o_definitivo r q evs 0 false false (Nat.zero_le _)
  simp only [Reglas.estadoDL]
  rcases this with h1 | ⟨_, h2⟩
  · cases hs : evs.foldl (r.pasoDL q) (.provisional 0 false false) with
    | provisional d s c => simp [hs, EstadoDL.definitivo] at h1
    | convalidado => exact .inl rfl
    | derogado => exact .inr rfl
  · omega

/-- Días que corren sin más: la cuenta avanza mientras no pase del plazo. -/
theorem dias_corren (r : Reglas) (q : Nat × Nat) (n d : Nat) (s c : Bool)
    (h : d + n ≤ r.diasConvalidacion) :
    (List.replicate n EventoDL.dia).foldl (r.pasoDL q) (.provisional d s c)
      = .provisional (d + n) s c := by
  induction n generalizing d with
  | zero => rfl
  | succ n ih =>
    have h1 : ¬ d > r.diasConvalidacion := by omega
    have h2 : d < r.diasConvalidacion := by omega
    simp only [List.replicate_succ, List.foldl_cons, Reglas.pasoDL, h1, h2, ite_true,
      ite_false]
    rw [ih (d + 1) (by omega)]
    congr 1; omega

/-- Último día hábil: agotada la cuenta de días sin votación, el decreto-ley
sigue provisional, con cualesquiera reglas. Ese día aún cabe convalidarlo. -/
theorem ultimo_dia_habil (r : Reglas) (q : Nat × Nat) :
    r.estadoDL q (List.replicate r.diasConvalidacion .dia)
      = .provisional r.diasConvalidacion false false := by
  have h := dias_corren r q r.diasConvalidacion 0 false false (by omega)
  simp only [Nat.zero_add] at h
  exact h

/-- Vencimiento: al día siguiente del último hábil, sin votación, el
decreto-ley está derogado, con cualesquiera reglas. -/
theorem vencimiento_deroga (r : Reglas) (q : Nat × Nat) :
    r.estadoDL q (List.replicate (r.diasConvalidacion + 1) .dia) = .derogado := by
  have h := dias_corren r q r.diasConvalidacion 0 false false (by omega)
  simp only [Nat.zero_add] at h
  simp [Reglas.estadoDL, List.replicate_succ', List.foldl_append, h, Reglas.pasoDL]

/-- La convalidación es siempre expresa: si el decreto-ley está convalidado,
la Cámara competente celebró, con quórum, una votación que reunió la
mayoría. -/
theorem convalidado_exige_votacion (r : Reglas) (q : Nat × Nat) (evs : List EventoDL)
    (d : Nat) (s c : Bool)
    (h : evs.foldl (r.pasoDL q) (.provisional d s c) = .convalidado) :
    ∃ camara reunida v, EventoDL.votacion camara reunida v ∈ evs ∧
      camara = r.camaraConvalidacion ∧ v.valida q = true ∧
      r.mayoriaConvalidacion.alcanzada v = true := by
  induction evs generalizing d s c with
  | nil => simp at h
  | cons ev es ih =>
    by_cases hgt : d > r.diasConvalidacion
    · rw [List.foldl_cons, vencido_deroga r q d s c ev hgt,
        definitivo_absorbe r q es .derogado rfl] at h
      cases h
    · cases ev with
      | dia =>
        by_cases hlt : d < r.diasConvalidacion
        · simp only [List.foldl_cons, Reglas.pasoDL, hgt, hlt, ite_true, ite_false] at h
          obtain ⟨k, b, v, hv, ha⟩ := ih (d + 1) s c h
          exact ⟨k, b, v, List.mem_cons_of_mem _ hv, ha⟩
        · simp only [List.foldl_cons, Reglas.pasoDL, hgt, hlt, ite_false] at h
          rw [definitivo_absorbe r q es .derogado rfl] at h
          cases h
      | sometimiento =>
        simp only [List.foldl_cons, Reglas.pasoDL, hgt, ite_false] at h
        obtain ⟨k, b, v, hv, ha⟩ := ih d true c h
        exact ⟨k, b, v, List.mem_cons_of_mem _ hv, ha⟩
      | convocatoria =>
        simp only [List.foldl_cons, Reglas.pasoDL, hgt, ite_false] at h
        obtain ⟨k, b, v, hv, ha⟩ := ih d s _ h
        exact ⟨k, b, v, List.mem_cons_of_mem _ hv, ha⟩
      | votacion camara reunida v =>
        by_cases hs : (r.sesionHabil s c camara reunida && v.valida q) = true
        · by_cases ha : r.mayoriaConvalidacion.alcanzada v = true
          · simp only [Bool.and_eq_true, Reglas.sesionHabil, beq_iff_eq] at hs
            exact ⟨camara, reunida, v, List.mem_cons_self, hs.1.1.1, hs.2, ha⟩
          · simp only [List.foldl_cons, Reglas.pasoDL, hgt, hs, ha, ite_true, ite_false,
              Bool.false_eq_true] at h
            rw [definitivo_absorbe r q es .derogado rfl] at h
            cases h
        · simp only [List.foldl_cons, Reglas.pasoDL, hgt, hs, ite_false,
            Bool.false_eq_true] at h
          obtain ⟨k, b, w, hw, ha⟩ := ih d s c h
          exact ⟨k, b, w, List.mem_cons_of_mem _ hw, ha⟩

/-- Sin votación, el decreto-ley nunca queda convalidado. -/
theorem silencio_no_convalida (r : Reglas) (q : Nat × Nat) (n : Nat) :
    r.estadoDL q (List.replicate n .dia) ≠ .convalidado := by
  intro h
  obtain ⟨k, b, v, hv, _⟩ := convalidado_exige_votacion r q _ 0 false false h
  simp [List.mem_replicate] at hv

/-- Votación de totalidad favorable del Congreso reunido: 160 a 140 con 300
presentes de 350. -/
def votoFavorable : EventoDL := .votacion .congreso true ⟨350, 300, 160, 140⟩

/-- Con el plazo vigente: sometido el decreto-ley, una votación favorable el
día 30 convalida; el día 30 sin votación sigue provisional; el día 31 ya está
derogado aunque después se vote a favor; y una votación empatada deroga. -/
example :
    vigente.estadoDL quorumEjemplo (.sometimiento :: List.replicate 30 .dia ++ [votoFavorable])
      = .convalidado ∧
    vigente.estadoDL quorumEjemplo (List.replicate 30 .dia) = .provisional 30 false false ∧
    vigente.estadoDL quorumEjemplo (.sometimiento :: List.replicate 31 .dia ++ [votoFavorable])
      = .derogado ∧
    vigente.estadoDL quorumEjemplo
      [.sometimiento, .dia, .votacion .congreso true ⟨350, 300, 150, 150⟩] = .derogado := by
  decide

/-- La transición guarda el plazo por sí misma: una votación favorable sobre
un estado provisional con 31 días corridos no convalida. -/
example :
    vigente.pasoDL quorumEjemplo (.provisional 31 true false) votoFavorable = .derogado ∧
    vigente.pasoDL quorumEjemplo (.provisional 30 true false) votoFavorable
      = .convalidado := by decide

/-- Sometimiento, convocatoria y sesión son presupuestos de la votación: no
convalida la votación de un decreto-ley no sometido, ni la del Senado, ni la
del Congreso que no está reunido ni ha sido convocado; convocado al efecto,
sí. Sin quórum (un Diputado presente de 350) tampoco hay pronunciamiento. -/
example :
    vigente.estadoDL quorumEjemplo [.dia, votoFavorable] = .provisional 1 false false ∧
    vigente.estadoDL quorumEjemplo
      [.sometimiento, .votacion .senado true ⟨266, 266, 266, 0⟩]
      = .provisional 0 true false ∧
    vigente.estadoDL quorumEjemplo
      [.sometimiento, .votacion .congreso false ⟨350, 300, 160, 140⟩]
      = .provisional 0 true false ∧
    vigente.estadoDL quorumEjemplo
      [.sometimiento, .convocatoria, .votacion .congreso false ⟨350, 300, 160, 140⟩]
      = .convalidado ∧
    vigente.estadoDL quorumEjemplo
      [.convocatoria, .sometimiento, .votacion .congreso false ⟨350, 300, 160, 140⟩]
      = .provisional 0 true false ∧
    vigente.estadoDL quorumEjemplo
      [.sometimiento, .votacion .congreso true ⟨350, 1, 1, 0⟩]
      = .provisional 0 true false := by decide

/-- Los campos del art. 86.2 gobiernan el resultado: si una enmienda
suprimiera la convocatoria al efecto, el Congreso no reunido no podría
convalidar; si llevara la convalidación al Senado, la votación del Congreso
dejaría de contar. -/
example :
    { vigente with convocatoriaAlEfecto := false }.estadoDL quorumEjemplo
      [.sometimiento, .convocatoria, .votacion .congreso false ⟨350, 300, 160, 140⟩]
      = .provisional 0 true false ∧
    { vigente with camaraConvalidacion := .senado }.estadoDL quorumEjemplo
      [.sometimiento, votoFavorable] = .provisional 0 true false ∧
    { vigente with camaraConvalidacion := .senado }.estadoDL quorumEjemplo
      [.sometimiento, .votacion .senado true ⟨266, 200, 120, 80⟩] = .convalidado := by
  decide

/-- La tramitación como proyecto de ley la acuerdan las Cortes, hasta el día
30 y no después, y por el procedimiento de urgencia; no la acuerda el
Gobierno. -/
example :
    vigente.tramitacionComoProyectoValida ⟨.cortesGenerales, 30, true⟩ = true ∧
    vigente.tramitacionComoProyectoValida ⟨.cortesGenerales, 31, true⟩ = false ∧
    vigente.tramitacionComoProyectoValida ⟨.gobierno, 10, true⟩ = false ∧
    vigente.tramitacionComoProyectoValida ⟨.cortesGenerales, 10, false⟩ = false := by
  decide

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

/-- Tres delegados caben y cuatro no; la proposición va a la Mesa del
Congreso y no a su Pleno; los delegados son miembros de la Asamblea,
encargados de la defensa y delegados ante el Congreso. Pedir un proyecto es
cosa que se dirige al Gobierno. -/
example :
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
      .deCamara .congreso .mesa, List.replicate 3 ⟨true, true⟩, .congreso⟩ = true ∧
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
      .deCamara .congreso .mesa, List.replicate 4 ⟨true, true⟩, .congreso⟩ = false ∧
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
      .deCamara .congreso .pleno, [⟨true, true⟩], .congreso⟩ = false ∧
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
      .deCamara .senado .mesa, [⟨true, true⟩], .congreso⟩ = false ∧
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
      .deCamara .congreso .mesa, [⟨false, true⟩], .congreso⟩ = false ∧
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
      .deCamara .congreso .mesa, [⟨true, false⟩], .congreso⟩ = false ∧
    vigente.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
      .deCamara .congreso .mesa, [⟨true, true⟩], .senado⟩ = false ∧
    vigente.iniciativaAutonomicaValida ⟨.solicitarProyectoAlGobierno,
      .organo .gobierno, [], .congreso⟩ = true ∧
    vigente.iniciativaAutonomicaValida ⟨.solicitarProyectoAlGobierno,
      .deCamara .congreso .mesa, [], .congreso⟩ = false := by decide

/-- Una proposición del Senado solo llega al Congreso si el Senado la toma en
consideración, y allí se tramita como proposición de ley, no como proyecto. -/
example :
    vigente.remisionDelSenadoValida ⟨true, .congreso, .proposicionDeLey⟩ = true ∧
    vigente.remisionDelSenadoValida ⟨false, .congreso, .proposicionDeLey⟩ = false ∧
    vigente.remisionDelSenadoValida ⟨true, .congreso, .proyectoDeLey⟩ = false ∧
    vigente.remisionDelSenadoValida ⟨true, .senado, .proposicionDeLey⟩ = false := by decide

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

/-- El voto unánime de un órgano no vacío es una votación válida con
cualquier quórum menor que la unidad. -/
theorem valida_unanime {q : Nat × Nat} {n : Nat} (hq : q.1 < q.2) (hn : n > 0) :
    (⟨n, n, n, 0⟩ : Votacion).valida q = true := by
  simp only [Votacion.valida, Votacion.hayQuorum, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨⟨Nat.le_refl _, Nat.le_refl _⟩, Nat.mul_lt_mul_of_pos_right hq hn⟩

/-- Un veto que no existe (sin mayoría, sin quórum, sin motivar o fuera de
plazo) no decide nada: el proyecto queda donde lo deje el estado procesal del
Senado, con cualesquiera reglas. -/
theorem veto_invalido (r : Reglas) (q : Nat × Nat) (p : Plazo) (organica : Bool)
    (fase : FaseSenado) (v : Votacion) (motivado : Bool) (cuando : Lapso)
    (c : RespuestaCongreso) (h : r.vetoValido q p v motivado cuando = false) :
    r.resultadoDe q p organica fase (some (.veto v motivado cuando)) c
      = sinObjecion p fase := by
  simp [Reglas.resultadoDe, h]

/-- Un veto que no reúne la mayoría exigida no existe, con cualesquiera
reglas. -/
theorem veto_sin_mayoria (r : Reglas) (q : Nat × Nat) (p : Plazo) (v : Votacion)
    (motivado : Bool) (cuando : Lapso) (h : r.mayoriaVeto.alcanzada v = false) :
    r.vetoValido q p v motivado cuando = false := by
  simp [Reglas.vetoValido, h]

/-- Un intento fallido no agota el plazo del Senado: mientras delibera en
plazo, el proyecto sigue pendiente y no puede someterse al Rey. -/
theorem intento_fallido_no_agota (r : Reglas) (q : Nat × Nat) (p : Plazo) (organica : Bool)
    (ahora : Lapso) (v : Votacion) (motivado : Bool) (cuando : Lapso)
    (c : RespuestaCongreso) (h : r.vetoValido q p v motivado cuando = false)
    (ha : enPlazo p ahora = true) :
    r.resultadoDe q p organica (.deliberando ahora) (some (.veto v motivado cuando)) c
      = .pendiente := by
  rw [veto_invalido r q p organica _ v motivado cuando c h]
  simp only [enPlazo, Bool.and_eq_true] at ha
  simp [sinObjecion, vencido, ha.2]

/-- El contraejemplo del revisor: un veto que no reúne la mayoría, el día 1
de un proyecto urgente, no deja el proyecto listo para la sanción. Lo está
cuando el Senado termina o cuando vencen los veinte días. -/
example :
    let fallido := some (MensajeSenado.veto ⟨266, 266, 100, 166⟩ true ⟨0, 1, 1⟩)
    vigente.resultado quorumEjemplo
      ⟨.leyOrdinaria, true, true, some .gobierno, .deliberando ⟨0, 1, 1⟩, fallido, .ninguna⟩
      = .pendiente ∧
    vigente.resultado quorumEjemplo
      ⟨.leyOrdinaria, true, true, some .gobierno, .terminado, fallido, .ninguna⟩
      = .sancionable 0 ∧
    vigente.resultado quorumEjemplo
      ⟨.leyOrdinaria, true, true, some .gobierno, .deliberando ⟨0, 21, 21⟩, fallido, .ninguna⟩
      = .sancionable 0 := by decide

/-- Art. 90.1: sin la remisión al Senado su plazo no corre y el proyecto no
puede someterse al Rey, por mucho tiempo que pase. -/
theorem sin_remision_pendiente (r : Reglas) (q : Nat × Nat) (t : Tramite)
    (hr : r.cuentaAlSenado = true) (ha : r.aplica t = true)
    (ht : t.recibidoPorSenado = false) : r.resultado q t = .pendiente := by
  simp [Reglas.resultado, hr, ha, ht]

/-- Ausencia de bloqueo, parte primera: todo veto se levanta. Con
cualesquiera reglas cuya mayoría de levantamiento sea superable y cualquier
quórum menor que la unidad, el voto unánime de un Congreso no vacío ratifica
el texto inicial en cualquier momento. -/
theorem veto_levantable (r : Reglas) (hs : superable r.mayoriaLevantamiento = true)
    (q : Nat × Nat) (hq : q.1 < q.2) (p : Plazo) (organica : Bool) (fase : FaseSenado)
    (v : Votacion) (motivado : Bool) (cuando desdeVeto : Lapso) (hc : desdeVeto.coherente)
    (n : Nat) (hn : n > 0) (hv : r.vetoValido q p v motivado cuando = true) :
    r.resultadoDe q p organica fase (some (.veto v motivado cuando))
      (.ratificacion ⟨n, n, n, 0⟩ desdeVeto) = .sancionable 0 := by
  have h1 := alcanzada_unanime hs hn
  have h2 := valida_unanime hq hn
  simp [Reglas.resultadoDe, Reglas.levantaVeto, hv, h1, h2, hc]

/-- Ausencia de bloqueo, parte segunda: transcurrida la espera desde el veto,
basta la mayoría tardía en una votación con quórum, con cualesquiera
reglas. -/
theorem veto_levantable_tardio (r : Reglas) (q : Nat × Nat) (p : Plazo) (organica : Bool)
    (fase : FaseSenado) (v w : Votacion) (motivado : Bool) (cuando desdeVeto : Lapso)
    (hv : r.vetoValido q p v motivado cuando = true) (hq : w.valida q = true)
    (hc : desdeVeto.coherente)
    (ht : transcurrido r.esperaLevantamiento desdeVeto = true)
    (hw : r.mayoriaLevantamientoTardio.alcanzada w = true) :
    r.resultadoDe q p organica fase (some (.veto v motivado cuando))
      (.ratificacion w desdeVeto) = .sancionable 0 := by
  simp [Reglas.resultadoDe, Reglas.levantaVeto, hv, hq, hc, ht, hw]

/-- Con el texto vigente, a los 62 días del veto basta que en el Congreso
haya más votos a favor que en contra, con quórum. La cifra de 62 días es la
duración máxima de dos meses consecutivos del calendario (`Lapso.coherente`). -/
theorem veto_cae_por_mayoria_simple (q : Nat × Nat) (p : Plazo) (organica : Bool)
    (fase : FaseSenado) (v w : Votacion) (motivado : Bool) (cuando desdeVeto : Lapso)
    (hv : vigente.vetoValido q p v motivado cuando = true) (hq : w.valida q = true)
    (hc : desdeVeto.coherente) (hd : desdeVeto.dias ≥ 62) (hw : w.aFavor > w.enContra) :
    vigente.resultadoDe q p organica fase (some (.veto v motivado cuando))
      (.ratificacion w desdeVeto) = .sancionable 0 :=
  veto_levantable_tardio vigente q p organica fase v w motivado cuando desdeVeto hv hq hc
    (transcurrido_meses_of_dias (k := 2) hc hd) (by simpa [vigente] using hw)

/-- Antes de 59 días desde el veto la mayoría simple no basta: hace falta la
absoluta. La cifra de 59 días es la duración mínima de dos meses consecutivos
del calendario (`Lapso.coherente`). -/
theorem veto_exige_absoluta_al_principio (q : Nat × Nat) (p : Plazo) (organica : Bool)
    (fase : FaseSenado) (v w : Votacion) (motivado : Bool) (cuando desdeVeto : Lapso)
    (hv : vigente.vetoValido q p v motivado cuando = true) (hc : desdeVeto.coherente)
    (hd : desdeVeto.dias < 59) (hw : Mayoria.absoluta.alcanzada w = false) :
    vigente.resultadoDe q p organica fase (some (.veto v motivado cuando))
      (.ratificacion w desdeVeto) = .pendiente := by
  have ht : transcurrido (meses 2) desdeVeto = false := by
    cases h : transcurrido (meses 2) desdeVeto with
    | false => rfl
    | true => have := dias_ge_of_transcurrido_dos_meses hc h; omega
  have hw' : vigente.mayoriaLevantamiento.alcanzada w = false := hw
  have ht' : transcurrido vigente.esperaLevantamiento desdeVeto = false := ht
  simp [Reglas.resultadoDe, Reglas.levantaVeto, hv, hw', ht']

/-- Un lapso imposible no levanta el veto por la vía tardía: el contraejemplo
del revisor (`⟨2, 0, 1⟩`, dos meses tras un día) y dos meses en 56 días. -/
example :
    vigente.levantaVeto quorumEjemplo ⟨350, 330, 170, 160⟩ ⟨2, 0, 1⟩ = false ∧
    vigente.levantaVeto quorumEjemplo ⟨350, 330, 170, 160⟩ ⟨2, 0, 56⟩ = false ∧
    vigente.levantaVeto quorumEjemplo ⟨350, 330, 170, 160⟩ ⟨2, 0, 59⟩ = true := by decide

/-- El Senado no bloquea, con cualesquiera reglas de mayoría de levantamiento
superable en las que una enmienda sin votos a favor no queda aceptada, y con
cualquier quórum menor que la unidad: una vez que el Senado ha terminado o su
plazo ha vencido, haya enviado el mensaje que haya enviado, existe una
respuesta del Congreso que deja el proyecto listo para la sanción. -/
theorem senado_no_bloquea (r : Reglas) (hs : superable r.mayoriaLevantamiento = true)
    (hm : r.mayoriaEnmiendas.alcanzada ⟨1, 1, 0, 1⟩ = false)
    (q : Nat × Nat) (hq : q.1 < q.2) (p : Plazo) (organica : Bool) (fase : FaseSenado)
    (hf : sinObjecion p fase = .sancionable 0) (m : Option MensajeSenado) :
    ∃ c k, r.resultadoDe q p organica fase m c = .sancionable k := by
  match m with
  | none => exact ⟨.ninguna, 0, by simp [Reglas.resultadoDe, hf]⟩
  | some (.veto v motivado cuando) =>
    by_cases h : r.vetoValido q p v motivado cuando = true
    · exact ⟨.ratificacion ⟨1, 1, 1, 0⟩ ⟨0, 0, 0⟩, 0,
        veto_levantable r hs q hq p organica fase v motivado cuando _ (by decide) 1
          (by omega) h⟩
    · exact ⟨.ninguna, 0, by simp [Reglas.resultadoDe, h, hf]⟩
  | some (.enmiendas n motivado cuando) =>
    by_cases h : r.enmiendasValidas p n motivado cuando = true
    · have hval : (⟨1, 1, 0, 1⟩ : Votacion).valida q = true := by
        simp only [Votacion.valida, Votacion.hayQuorum, Bool.and_eq_true, decide_eq_true_eq]
        exact ⟨⟨Nat.le_refl _, Nat.le_refl _⟩, by show q.1 * 1 < q.2 * 1; omega⟩
      refine ⟨.pronunciamiento (List.replicate n ⟨1, 1, 0, 1⟩) none, 0, ?_⟩
      simp [Reglas.resultadoDe, h, hval, hm, List.countP_replicate]
    · exact ⟨.ninguna, 0, by simp [Reglas.resultadoDe, h, hf]⟩

/-- Tampoco bloquea callando: vencido su plazo sin veto ni enmiendas, el
proyecto puede someterse al Rey, con cualesquiera reglas. -/
theorem silencio_del_senado (r : Reglas) (q : Nat × Nat) (p : Plazo) (organica : Bool)
    (ahora : Lapso) (c : RespuestaCongreso) (h : vencido p ahora = true) :
    r.resultadoDe q p organica (.deliberando ahora) none c = .sancionable 0 := by
  simp [Reglas.resultadoDe, sinObjecion, h]

/-- La tramitación del art. 90.2 nunca devuelve `sinTramite`. -/
theorem resultadoDe_tramita (r : Reglas) (q : Nat × Nat) (p : Plazo) (organica : Bool)
    (fase : FaseSenado) (m : Option MensajeSenado) (c : RespuestaCongreso) :
    r.resultadoDe q p organica fase m c ≠ .sinTramite := by
  have hso : sinObjecion p fase ≠ .sinTramite := by
    cases fase <;> simp only [sinObjecion] <;> (try split) <;> simp
  unfold Reglas.resultadoDe
  split
  · exact hso
  · split
    · split
      · split <;> simp
      · simp
    · exact hso
  · split
    · split
      · split
        · split <;> simp
        · simp
      · simp
    · exact hso

/-- La tramitación del art. 90 nunca rechaza un proyecto aprobado por el
Congreso: queda pendiente o listo para la sanción. -/
theorem sin_rechazo (r : Reglas) (q : Nat × Nat) (t : Tramite) (h : r.aplica t = true) :
    r.resultado q t ≠ .sinTramite := by
  simp only [Reglas.resultado, h, ite_true]
  split
  · simp
  · exact resultadoDe_tramita r q _ _ _ _ _

/-! ## Consecuencias: cotas temporales del art. 90 -/

/-- El plazo vigente del Senado es de dos meses, o de veinte días si declara
la urgencia el Gobierno o el Congreso; la urgencia que declare el Senado no
lo acorta. -/
theorem plazos_senado (c : Norma) (f : FaseSenado) :
    vigente.plazoSenadoDe ⟨c, true, true, none, f, none, .ninguna⟩ = meses 2 ∧
    vigente.plazoSenadoDe ⟨c, true, true, some .gobierno, f, none, .ninguna⟩ = dias 20 ∧
    vigente.plazoSenadoDe ⟨c, true, true, some .congreso, f, none, .ninguna⟩ = dias 20 ∧
    vigente.plazoSenadoDe ⟨c, true, true, some .senado, f, none, .ninguna⟩ = meses 2 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> rfl

/-- Cota del Senado, proyecto ordinario: pasados 62 días desde la recepción
sin veto ni enmiendas, el proyecto puede someterse al Rey. La cifra de 62
días es la duración máxima de dos meses consecutivos del calendario
(`Lapso.coherente`). -/
theorem cota_senado (q : Nat × Nat) (t : Tramite) (ahora : Lapso)
    (ha : vigente.aplica t = true) (hr : t.recibidoPorSenado = true)
    (hu : vigente.esUrgente t = false) (hs : t.fase = .deliberando ahora)
    (hm : t.mensaje = none) (hc : ahora.coherente) (hd : ahora.dias > 62) :
    vigente.resultado q t = .sancionable 0 := by
  have hp : vigente.plazoSenadoDe t = meses 2 := by
    unfold Reglas.plazoSenadoDe; rw [hu]; rfl
  have hv : vencido (meses 2) ahora = true := by
    simp [vencido, hc, fuera_meses_of_dias (k := 2) hc hd]
  simp only [Reglas.resultado, ha, ite_true, hp, hs, hm, hr, Bool.not_true, Bool.and_false,
    Bool.false_eq_true, ite_false]
  exact silencio_del_senado vigente q _ _ ahora _ hv

/-- Cota del Senado, proyecto urgente: pasados 20 días naturales. -/
theorem cota_senado_urgente (q : Nat × Nat) (t : Tramite) (ahora : Lapso)
    (ha : vigente.aplica t = true) (hr : t.recibidoPorSenado = true)
    (hu : vigente.esUrgente t = true) (hs : t.fase = .deliberando ahora)
    (hm : t.mensaje = none) (hc : ahora.coherente) (hd : ahora.dias > 20) :
    vigente.resultado q t = .sancionable 0 := by
  have hp : vigente.plazoSenadoDe t = dias 20 := by
    unfold Reglas.plazoSenadoDe; rw [hu]; rfl
  have hv : vencido (dias 20) ahora = true := by
    simp [vencido, hc, dentroDe]; omega
  simp only [Reglas.resultado, ha, ite_true, hp, hs, hm, hr, Bool.not_true, Bool.and_false,
    Bool.false_eq_true, ite_false]
  exact silencio_del_senado vigente q _ _ ahora _ hv

/-- Un veto válido llega como muy tarde a los 62 días de la recepción, o a
los 20 si el proyecto es urgente. Sumado a `veto_cae_por_mayoria_simple`, el
Senado retrasa un proyecto que el Congreso sostiene por mayoría simple 124
días como máximo, y 82 si es urgente. Las cifras de 62 y 124 días toman dos
meses consecutivos por su duración máxima en el calendario
(`Lapso.coherente`). -/
theorem cota_veto (q : Nat × Nat) (v : Votacion) (motivado : Bool) (cuando : Lapso) :
    (vigente.vetoValido q (meses 2) v motivado cuando = true → cuando.dias ≤ 62) ∧
    (vigente.vetoValido q (dias 20) v motivado cuando = true → cuando.dias ≤ 20) := by
  constructor
  · intro h
    simp only [Reglas.vetoValido, enPlazo, Bool.and_eq_true, decide_eq_true_eq] at h
    exact dias_le_of_dentro_meses (k := 2) h.2.1 h.2.2
  · intro h
    simp only [Reglas.vetoValido, enPlazo, Bool.and_eq_true, decide_eq_true_eq] at h
    simpa [dentroDe] using h.2.2

/-- Un veto en un Senado de 266: 134 votos lo aprueban y 133 no, y tampoco
134 votos de 134 presentes de 267, que no hacen quórum. Vetado el proyecto,
170 votos contra 160 en el Congreso no lo levantan de inmediato y sí a los
dos meses; 176 lo levantan el primer día; un Diputado solo, sin quórum, no lo
levanta ni pasados los dos meses. -/
example :
    let veto := some (MensajeSenado.veto ⟨266, 266, 134, 132⟩ true ⟨1, 0, 30⟩)
    let res := vigente.resultadoDe quorumEjemplo (meses 2) false .terminado
    vigente.vetoValido quorumEjemplo (meses 2) ⟨266, 266, 133, 133⟩ true ⟨1, 0, 30⟩ = false ∧
    vigente.vetoValido quorumEjemplo (meses 2) ⟨268, 134, 134, 0⟩ true ⟨1, 0, 30⟩ = false ∧
    res veto .ninguna = .pendiente ∧
    res veto (.ratificacion ⟨350, 330, 170, 160⟩ ⟨0, 5, 5⟩) = .pendiente ∧
    res veto (.ratificacion ⟨350, 330, 170, 160⟩ ⟨2, 0, 61⟩) = .sancionable 0 ∧
    res veto (.ratificacion ⟨350, 350, 176, 174⟩ ⟨0, 0, 0⟩) = .sancionable 0 ∧
    res veto (.ratificacion ⟨350, 1, 1, 0⟩ ⟨2, 0, 61⟩) = .pendiente := by decide

/-- Tres enmiendas del Senado a un proyecto ordinario: el Congreso acepta
dos y rechaza una, y el proyecto sigue con dos; mientras no se pronuncie
sobre las tres, o si alguna votación no tiene quórum, espera. El empate es un
pronunciamiento válido que no acepta la enmienda. Un veto el día 21 de un
proyecto urgente no existe. -/
example :
    let enm := some (MensajeSenado.enmiendas 3 true ⟨1, 10, 40⟩)
    let res := vigente.resultadoDe quorumEjemplo (meses 2) false .terminado
    res enm (.pronunciamiento
      [⟨350, 300, 200, 100⟩, ⟨350, 300, 100, 200⟩, ⟨350, 300, 151, 149⟩] none)
      = .sancionable 2 ∧
    res enm (.pronunciamiento [⟨350, 300, 200, 100⟩] none) = .pendiente ∧
    res enm (.pronunciamiento
      [⟨350, 300, 200, 100⟩, ⟨350, 300, 100, 200⟩, ⟨350, 100, 90, 10⟩] none) = .pendiente ∧
    res enm (.pronunciamiento
      [⟨350, 300, 150, 150⟩, ⟨350, 300, 150, 150⟩, ⟨350, 300, 150, 150⟩] none)
      = .sancionable 0 ∧
    vigente.vetoValido quorumEjemplo (dias 20) ⟨266, 266, 200, 66⟩ true ⟨0, 21, 21⟩
      = false := by decide

/-- Arts. 81.2 y 90.2: en un proyecto orgánico, aceptar por mayoría simple
una enmienda del Senado no basta; hace falta la votación final sobre el
conjunto del texto resultante por mayoría absoluta. Rechazada la enmienda, el
texto es el inicial y no hay que votarlo de nuevo. En un proyecto ordinario
la mayoría simple basta. -/
example :
    let enm := some (MensajeSenado.enmiendas 1 true ⟨1, 10, 40⟩)
    let organica := vigente.resultadoDe quorumEjemplo (meses 2) true .terminado enm
    let ordinaria := vigente.resultadoDe quorumEjemplo (meses 2) false .terminado enm
    organica (.pronunciamiento [⟨350, 300, 160, 140⟩] none) = .pendiente ∧
    organica (.pronunciamiento [⟨350, 300, 160, 140⟩] (some ⟨350, 300, 160, 140⟩))
      = .pendiente ∧
    organica (.pronunciamiento [⟨350, 300, 160, 140⟩] (some ⟨350, 300, 176, 124⟩))
      = .sancionable 1 ∧
    organica (.pronunciamiento [⟨350, 300, 140, 160⟩] none) = .sancionable 0 ∧
    ordinaria (.pronunciamiento [⟨350, 300, 160, 140⟩] none) = .sancionable 1 := by decide

/-- Un proyecto orgánico no queda sancionable con enmiendas aceptadas sin la
votación final del art. 81.2, con cualesquiera reglas. -/
theorem organica_enmendada_exige_final (r : Reglas) (q : Nat × Nat) (p : Plazo)
    (fase : FaseSenado) (n : Nat) (motivado : Bool) (cuando : Lapso) (vs : List Votacion)
    (final : Option Votacion) (k : Nat) (hk : k > 0)
    (hv : r.enmiendasValidas p n motivado cuando = true)
    (h : r.resultadoDe q p true fase (some (.enmiendas n motivado cuando))
      (.pronunciamiento vs final) = .sancionable k) :
    r.finalOrganica q final = true := by
  simp only [Reglas.resultadoDe, hv, ite_true] at h
  split at h
  · split at h
    · rename_i h1
      simp only [Resultado.sancionable.injEq] at h
      rcases h1 with h1 | h1 | h1
      · omega
      · cases h1
      · exact h1
    · cases h
  · cases h

/-! ## Consecuencias: sanción y referéndum -/

/-- La sanción cabe hasta el día 15; sancionar, promulgar y ordenar la
publicación son actos del Rey y de nadie más. -/
theorem sancion_art91 :
    vigente.sancionEnPlazo 15 = true ∧ vigente.sancionEnPlazo 16 = false ∧
    vigente.actoRegio .rey .sancion = true ∧ vigente.actoRegio .rey .promulgacion = true ∧
    vigente.actoRegio .rey .ordenDePublicacion = true ∧
    vigente.actoRegio .presidenteGobierno .sancion = false := by decide

/-- La actuación del Rey sigue la secuencia del art. 91: sanción en plazo de
una ley aprobada por las Cortes, promulgación y orden de publicación
inmediata. No vale promulgar antes de sancionar, omitir la orden, ordenar
una publicación diferida ni sancionar lo que las Cortes no han aprobado. -/
theorem secuencia_art91 :
    vigente.actuacionRegiaValida
      ⟨.rey, true, 15, [.sancion, .promulgacion, .ordenDePublicacion], true⟩ = true ∧
    vigente.actuacionRegiaValida
      ⟨.rey, true, 15, [.promulgacion, .sancion, .ordenDePublicacion], true⟩ = false ∧
    vigente.actuacionRegiaValida ⟨.rey, true, 15, [.sancion, .promulgacion], true⟩ = false ∧
    vigente.actuacionRegiaValida
      ⟨.rey, true, 15, [.sancion, .promulgacion, .ordenDePublicacion], false⟩ = false ∧
    vigente.actuacionRegiaValida
      ⟨.rey, false, 15, [.sancion, .promulgacion, .ordenDePublicacion], true⟩ = false ∧
    vigente.actuacionRegiaValida
      ⟨.rey, true, 16, [.sancion, .promulgacion, .ordenDePublicacion], true⟩ = false ∧
    vigente.secuenciaRegia [.sancion, .promulgacion] = true ∧
    vigente.secuenciaRegia [.promulgacion] = false ∧
    vigente.secuenciaRegia [.sancion, .ordenDePublicacion] = false := by decide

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
  { nombre := "decreto_ley_limites_materiales"
    descripcion := "El decreto-ley exige que concurra la necesidad y no toca las \
      instituciones básicas, el régimen autonómico ni el Derecho electoral general."
    articulos := [art 86 1]
    vale := fun r =>
      !r.decretoLeyValido { decretoLeyEjemplo with concurreNecesidad := false } &&
      [Materia.institucionesBasicas, .regimenComunidadesAutonomas,
        .regimenElectoralGeneral].all fun m =>
          !r.decretoLeyValido { decretoLeyEjemplo with materias := [m] } },
  { nombre := "decreto_ley_provisional"
    descripcion := "El Congreso tiene un plazo positivo para convalidar y el silencio \
      deroga."
    articulos := [art 86 2]
    vale := fun r => r.diasConvalidacion > 0 &&
      r.plazoConvalidacion.unidad == .dias &&
      r.camaraConvalidacion == .congreso &&
      r.estadoDL quorumEjemplo
        [.sometimiento, .convocatoria, .votacion r.camaraConvalidacion false ⟨1, 1, 1, 0⟩]
        == .convalidado &&
      r.estadoDL quorumEjemplo [.votacion r.camaraConvalidacion true ⟨1, 1, 1, 0⟩]
        != .convalidado &&
      r.estadoDL quorumEjemplo (List.replicate (r.diasConvalidacion + 1) .dia)
        == .derogado },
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
      r.iniciativaAutonomicaValida ⟨.remitirProposicionAlCongreso,
        .deCamara r.camaraProposicionesAsambleas r.receptorProposicionesAsambleas,
        [⟨true, true⟩], r.camaraProposicionesAsambleas⟩ },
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
  { nombre := "senado_recibe_y_no_retiene"
    descripcion := "Sin remisión al Senado el proyecto espera; recibido, un intento \
      fallido de veto ni adelanta la sanción ni la retrasa más allá del plazo."
    articulos := [art 90 1, art 90 2]
    vale := fun r =>
      let fallido := some (MensajeSenado.veto ⟨1, 1, 1, 0⟩ false ⟨0, 0, 0⟩)
      let t : Tramite := ⟨.leyOrdinaria, true, true, none, .deliberando ⟨0, 0, 0⟩,
        fallido, .ninguna⟩
      r.mensajeMotivado &&
      r.resultado quorumEjemplo { t with recibidoPorSenado := false } == .pendiente &&
      r.resultado quorumEjemplo t == .pendiente &&
      r.resultado quorumEjemplo { t with fase := .terminado } == .sancionable 0 },
  { nombre := "sancion_regia"
    descripcion := "El Rey sanciona, promulga y ordena publicar, con plazo positivo \
      para la sanción."
    articulos := [art 91]
    vale := fun r => diasComputo r.plazoSancion > 0 &&
      [ActoRegio.sancion, .promulgacion, .ordenDePublicacion].all (r.actoRegio .rey ·) &&
      r.actuacionRegiaValida
        ⟨.rey, true, 0, [.sancion, .promulgacion, .ordenDePublicacion], true⟩ &&
      !r.actuacionRegiaValida
        ⟨.rey, true, 0, [.sancion, .promulgacion, .ordenDePublicacion], false⟩ },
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
  ⟨art 81 2, .formalizado [``Reglas.exigeMayoriaOrganica, ``Reglas.apruebaOrganica,
    ``Reglas.finalOrganica]⟩,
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
  ⟨art 86 2, .formalizado [``Reglas.sesionHabil, ``Reglas.pasoDL, ``Reglas.estadoDL]⟩,
  ⟨art 86 3, .formalizado [``Reglas.tramitacionComoProyectoValida]⟩,
  ⟨art 87 1, .formalizado [``Reglas.tieneIniciativa]⟩,
  ⟨art 87 2, .formalizado [``Reglas.delegacionDefensaValida,
    ``Reglas.iniciativaAutonomicaValida, ``Reglas.camaraDeEntrada]⟩,
  ⟨art 87 3, .formalizado [``Reglas.iniciativaPopularAdmisible,
    ``Reglas.excluidaDePopular]⟩,
  ⟨art 88, .formalizado [``Reglas.proyectoValido]⟩,
  ⟨art 89 1, .formalizado [``Reglas.normaProposiciones, ``Reglas.proposicionAdmisible]⟩,
  ⟨art 89 2, .formalizado [``Reglas.remisionDelSenadoValida, ``Reglas.camaraDeEntrada]⟩,
  ⟨art 90 1, .formalizado [``Reglas.aplica, ``Reglas.cuentaAlSenado, ``Reglas.resultado]⟩,
  ⟨art 90 2, .formalizado [``Reglas.vetoValido, ``Reglas.enmiendasValidas,
    ``Reglas.levantaVeto, ``sinObjecion, ``Reglas.finalOrganica, ``Reglas.resultadoDe]⟩,
  ⟨art 90 3, .formalizado [``Reglas.esUrgente, ``Reglas.plazoSenadoDe]⟩,
  ⟨art 91, .formalizado [``Reglas.sancionEnPlazo, ``Reglas.actoRegio,
    ``Reglas.secuenciaRegia, ``Reglas.actuacionRegiaValida]⟩,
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
