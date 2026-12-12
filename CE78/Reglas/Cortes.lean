import CE78.Constitucion
import CE78.Texto

/-!
# Título III. De las Cortes Generales (arts. 66–96)

Composición de las Cámaras, estatuto de los parlamentarios, funcionamiento,
procedimiento legislativo y tratados. Los números salen de
`CE78.Constitucion.vigente.cortes`, de modo que una enmienda de los arts. 68,
69 o 90 los cambia y los invariantes lo detectan.
-/

namespace CE78.Reglas.Cortes

open CE78 CE78.Texto

/-- El texto en vigor, para abreviar. -/
def reglas : Constitucion := vigente

/-! ## Composición de las Cortes (arts. 66, 68, 69) -/

/-- Art. 66.1: las Cortes Generales se componen de dos Cámaras. -/
def camaras : List Camara := [.congreso, .senado]

theorem dos_camaras : camaras.length = 2 := by decide

/-- Art. 68.1: el Congreso se compone de entre 300 y 400 Diputados. -/
def diputadosValidos (n : Nat) : Bool :=
  reglas.cortes.diputadosMin ≤ n && n ≤ reglas.cortes.diputadosMax

theorem congreso_valido : diputadosValidos 350 = true := by decide
theorem congreso_minimo_valido : diputadosValidos 300 = true := by decide
theorem congreso_maximo_valido : diputadosValidos 400 = true := by decide
theorem congreso_por_debajo : diputadosValidos 299 = false := by decide
theorem congreso_por_encima : diputadosValidos 401 = false := by decide

/-- Art. 68.2: la circunscripción electoral es la provincia, más Ceuta y
Melilla. -/
inductive Circunscripcion where
  | provincia
  | ceuta
  | melilla
  deriving Repr, DecidableEq

def circunscripciones : List Circunscripcion := [.provincia, .ceuta, .melilla]

/-- Art. 68.2: Ceuta y Melilla eligen un Diputado cada una. -/
def diputadosEspeciales : Nat := 2 * reglas.cortes.diputadosCeutaMelilla

theorem ceuta_y_melilla_dos_diputados : diputadosEspeciales = 2 := by decide

/-- Art. 68.4: el Congreso se elige por cuatro años. -/
def mandatoCongreso : Nat := reglas.cortes.mandatoAnios

/-- Art. 68.6: las elecciones caen entre 30 y 60 días tras el fin del mandato
y el Congreso electo se convoca en 25 días. -/
def calendarioElectoral (diasHastaElecciones convocatoriaDias : Nat) : Bool :=
  reglas.cortes.eleccionesMinDias ≤ diasHastaElecciones &&
  diasHastaElecciones ≤ reglas.cortes.eleccionesMaxDias &&
  convocatoriaDias ≤ reglas.cortes.convocatoriaDias

theorem calendario_valido : calendarioElectoral 45 20 = true := by decide
theorem calendario_pronto : calendarioElectoral 29 20 = false := by decide
theorem calendario_tarde : calendarioElectoral 61 20 = false := by decide
theorem convocatoria_tarde : calendarioElectoral 45 26 = false := by decide

/-- Art. 69.2: cuatro Senadores por provincia. -/
def senadoresProvincias (provincias : Nat) : Nat :=
  provincias * reglas.cortes.senadoresPorProvincia

/-- Art. 69.3: tres Senadores por isla mayor y uno por isla menor. -/
def senadoresIslas (mayores menores : Nat) : Nat :=
  mayores * reglas.cortes.senadoresIslaMayor +
  menores * reglas.cortes.senadoresIslaMenor

/-- Art. 69.4: dos Senadores por Ceuta y dos por Melilla. -/
def senadoresCeutaMelilla : Nat := 2 * reglas.cortes.senadoresCeutaMelilla

theorem ceuta_melilla_cuatro : senadoresCeutaMelilla = 4 := by decide

/-- Art. 69.5: un Senador por Comunidad Autónoma y otro más por cada millón de
habitantes.

INTERPRETACIÓN: los millones se cuentan por división entera de la población
(floor), que es la lectura literal de «por cada millón». -/
def senadoresCCAA (habitantes : Nat) : Nat :=
  1 + habitantes / 1_000_000

theorem senadores_ccaa_al_menos_uno (h : Nat) : 1 ≤ senadoresCCAA h := by
  unfold senadoresCCAA
  omega

theorem senadores_ccaa_monotono {a b : Nat} (h : a ≤ b) :
    senadoresCCAA a ≤ senadoresCCAA b := by
  unfold senadoresCCAA
  omega

/-- Art. 69.6: el Senado se elige por cuatro años. -/
def mandatoSenado : Nat := reglas.cortes.mandatoAnios

theorem mandatos_iguales : mandatoCongreso = mandatoSenado := by decide

/-! ## Estatuto de los parlamentarios (arts. 67, 70, 71) -/

/-- Art. 67.1: no se puede ser miembro de las dos Cámaras a la vez ni sumar el
acta autonómica a la de Diputado. -/
def compatible (enCongreso enSenado enAsamblea : Bool) : Bool :=
  !(enCongreso && enSenado) && !(enCongreso && enAsamblea)

theorem doble_mandato_incompatible : compatible true true false = false := by decide
theorem diputado_y_asamblea_incompatible : compatible true false true = false := by decide
theorem senador_y_asamblea_compatible : compatible false true true = true := by decide

/-- Art. 67.2: no hay mandato imperativo. -/
def mandatoImperativo : Bool := false

/-- Art. 70.1: causas de inelegibilidad e incompatibilidad. -/
inductive CausaInelegibilidad where
  | tribunalConstitucional
  | altosCargos
  | defensorDelPueblo
  | juecesYFiscales
  | militaresYPolicia
  | juntasElectorales
  deriving Repr, DecidableEq

def causasInelegibilidad : List CausaInelegibilidad :=
  [.tribunalConstitucional, .altosCargos, .defensorDelPueblo,
   .juecesYFiscales, .militaresYPolicia, .juntasElectorales]

theorem seis_causas : causasInelegibilidad.length = 6 := by decide

def esCausaInelegibilidad (m : CausaInelegibilidad) : Bool :=
  causasInelegibilidad.contains m

theorem todas_las_causas_valen :
    causasInelegibilidad.all esCausaInelegibilidad = true := by decide

/-- Art. 70.1.b: la causa de alto cargo no alcanza a los miembros del Gobierno. -/
def altoCargoInelegible (esMiembroDelGobierno : Bool) : Bool := !esMiembroDelGobierno

theorem ministro_no_inelegible_por_alto_cargo :
    altoCargoInelegible true = false := by decide

/-- Art. 70.2: la validez de las actas está sometida a control judicial. -/
def controlJudicialActas : Bool := true

/-- Art. 71.1: inviolabilidad por las opiniones emitidas en el ejercicio del
cargo. -/
def inviolable (opinionEnFunciones : Bool) : Bool := opinionEnFunciones

/-- Art. 71.2: inmunidad; solo hay detención en flagrante delito y hace falta
autorización de la Cámara para procesar. -/
def puedeDetenerse (flagrante : Bool) : Bool := flagrante

def puedeProcesarse (autorizacionCamara : Bool) : Bool := autorizacionCamara

theorem sin_flagrante_no_hay_detencion : puedeDetenerse false = false := by decide
theorem sin_autorizacion_no_hay_proceso : puedeProcesarse false = false := by decide

/-! ## Organización y funcionamiento (arts. 72–80) -/

/-- Art. 72.1: los Reglamentos se aprueban por mayoría absoluta. -/
def mayoriaReglamento (v : Votacion) : Prop :=
  reglas.cortes.mayoriaReglamentos.cumple v

/-- Art. 72.2: las sesiones conjuntas las preside el Presidente del Congreso y
se rigen por un Reglamento aprobado por mayoría absoluta de cada Cámara. -/
def reglamentoSesionesConjuntas (congreso senado : Votacion) : Prop :=
  reglas.cortes.mayoriaSesionConjunta.cumple congreso ∧
  reglas.cortes.mayoriaSesionConjunta.cumple senado

/-- Art. 73.1: dos períodos ordinarios de sesiones. -/
inductive PeriodoOrdinario where
  | septiembreDiciembre
  | febreroJunio
  deriving Repr, DecidableEq

def periodosOrdinarios : List PeriodoOrdinario := [.septiembreDiciembre, .febreroJunio]

theorem dos_periodos : periodosOrdinarios.length = 2 := by decide

/-- Art. 73.2: quién puede pedir sesiones extraordinarias. -/
inductive ConvocanteExtraordinaria where
  | gobierno
  | diputacionPermanente
  | mayoriaAbsolutaDeUnaCamara
  deriving Repr, DecidableEq

def convocantesExtraordinarias : List ConvocanteExtraordinaria :=
  [.gobierno, .diputacionPermanente, .mayoriaAbsolutaDeUnaCamara]

theorem tres_convocantes : convocantesExtraordinarias.length = 3 := by decide

/-- Art. 74.2: mayoría de cada Cámara para las decisiones de los arts. 94.1,
145.2 y 158.2.

INTERPRETACIÓN: «mayoría de cada una de las Cámaras» es la mayoría simple del
art. 79.2, no la absoluta. -/
def mayoriaCadaCamara (congreso senado : Votacion) : Prop :=
  congreso.mayoriaSimple ∧ senado.mayoriaSimple

/-- Art. 74.2: si no hay acuerdo, decide el Congreso por mayoría absoluta. -/
def decideCongreso (v : Votacion) : Prop := v.mayoriaAbsoluta

/-- Art. 75.3: materias que no pueden delegarse en Comisiones Legislativas. -/
inductive MateriaNoDelegable where
  | reformaConstitucional
  | cuestionesInternacionales
  | leyesOrganicasYBases
  | presupuestosGenerales
  deriving Repr, DecidableEq

def materiasNoDelegables : List MateriaNoDelegable :=
  [.reformaConstitucional, .cuestionesInternacionales, .leyesOrganicasYBases,
   .presupuestosGenerales]

def puedeDelegarse (m : MateriaNoDelegable) : Bool :=
  !materiasNoDelegables.contains m

theorem reforma_no_delegable : puedeDelegarse .reformaConstitucional = false := by decide

/-- Art. 78.1: cada Diputación Permanente tiene un mínimo de 21 miembros. -/
def diputacionPermanenteValida (n : Nat) : Bool :=
  reglas.cortes.diputacionPermanenteMin ≤ n

theorem dp_minima : diputacionPermanenteValida 21 = true := by decide
theorem dp_corta : diputacionPermanenteValida 20 = false := by decide

/-- Art. 79.1: quórum de la mayoría de los miembros. -/
def quorum (v : Votacion) : Prop := 2 * v.presentes > v.miembros

/-- Art. 79.2: los acuerdos se adoptan por mayoría de los presentes, salvo
mayorías especiales. -/
def acuerdoValido (v : Votacion) : Prop := quorum v ∧ v.mayoriaSimple

theorem acuerdo_exige_quorum {v : Votacion} (h : acuerdoValido v) : quorum v := h.1

/-- Art. 79.3: el voto es personal e indelegable. -/
def votoDelegable : Bool := false

/-- Art. 80: las sesiones plenarias son públicas salvo acuerdo en contra
adoptado por la mayoría del art. 80 (absoluta en el texto en vigor).

INTERPRETACIÓN: el acuerdo en contra se modela como una votación; no basta
con que exista, tiene que alcanzar la mayoría exigida. Se rechaza leer el
art. 80 como «salvo que la Cámara acuerde lo contrario por cualquier
mayoría». -/
def sesionPublica (c : Constitucion) (acuerdoContrario : Votacion) : Bool :=
  !decide (c.cortes.mayoriaSesionPublica.cumple acuerdoContrario)

theorem sesion_publica_por_defecto :
    sesionPublica reglas ⟨350, 350, 0⟩ = true := by decide

theorem sesion_publica_con_absoluta :
    sesionPublica reglas ⟨350, 350, 176⟩ = false := by decide

theorem sesion_publica_sin_mayoria :
    sesionPublica reglas ⟨350, 350, 175⟩ = true := by decide

/-! ## Las leyes (arts. 81–91) -/

/-- Art. 81.1: materias reservadas a ley orgánica. -/
inductive MateriaLeyOrganica where
  | derechosFundamentales
  | estatutosDeAutonomia
  | regimenElectoralGeneral
  | otrasPrevistas
  deriving Repr, DecidableEq

def materiasLeyOrganica : List MateriaLeyOrganica :=
  [.derechosFundamentales, .estatutosDeAutonomia, .regimenElectoralGeneral,
   .otrasPrevistas]

def exigeLeyOrganica (m : MateriaLeyOrganica) : Bool :=
  materiasLeyOrganica.contains m

theorem toda_materia_exige_organica :
    materiasLeyOrganica.all exigeLeyOrganica = true := by decide

/-- Art. 81.2: la ley orgánica exige mayoría absoluta del Congreso en votación
final sobre el conjunto. -/
def aprobacionLeyOrganica (v : Votacion) : Prop :=
  reglas.cortes.mayoriaLeyOrganica.cumple v

theorem ley_organica_es_absoluta (v : Votacion) :
    aprobacionLeyOrganica v ↔ v.mayoriaAbsoluta := by
  unfold aprobacionLeyOrganica reglas vigente
  simp [Mayoria.cumple]

/-- Art. 82.3: requisitos de la delegación legislativa. -/
structure Delegacion where
  /-- Otorgada de forma expresa. -/
  expresa : Bool
  /-- Materia concreta. -/
  materiaConcreta : Bool
  /-- Plazo fijado. -/
  plazoFijado : Bool
  /-- Subdelegada a otra autoridad. -/
  subdelegada : Bool
  /-- Ya usada por el Gobierno. -/
  ejercida : Bool
  /-- Materia reservada a ley orgánica. -/
  materiaOrganica : Bool := false

def Delegacion.valida (d : Delegacion) : Bool :=
  d.expresa && d.materiaConcreta && d.plazoFijado && !d.subdelegada &&
  !d.ejercida && !d.materiaOrganica

theorem delegacion_implicita_invalida :
    (Delegacion.valida { expresa := false, materiaConcreta := true, plazoFijado := true, subdelegada := false, ejercida := false }) = false := by
  decide

theorem delegacion_organica_invalida :
    (Delegacion.valida { expresa := true, materiaConcreta := true, plazoFijado := true, subdelegada := false, ejercida := false, materiaOrganica := true }) = false := by
  decide

theorem delegacion_agotada :
    (Delegacion.valida { expresa := true, materiaConcreta := true, plazoFijado := true, subdelegada := false, ejercida := true }) = false := by
  decide

/-- Art. 83: límites de las leyes de bases. -/
inductive LimiteLeyBases where
  | modificarLaPropiaLey
  | normasRetroactivas
  deriving Repr, DecidableEq

def leyBasesPermite (m : LimiteLeyBases) : Bool :=
  match m with
  | .modificarLaPropiaLey => false
  | .normasRetroactivas => false

theorem ley_bases_no_se_modifica : leyBasesPermite .modificarLaPropiaLey = false := by
  decide

/-- Art. 86.1: materias que un Decreto-ley no puede afectar. -/
inductive MateriaProtegidaDecretoLey where
  | institucionesBasicas
  | derechosTituloI
  | regimenCCAA
  | derechoElectoral
  deriving Repr, DecidableEq

def decretoLeyPuedeAfectar (m : MateriaProtegidaDecretoLey) : Bool :=
  match m with
  | .institucionesBasicas => false
  | .derechosTituloI => false
  | .regimenCCAA => false
  | .derechoElectoral => false

/-- Art. 86.2: el Decreto-ley se convalida o deroga en el Congreso en 30 días. -/
structure DecretoLey where
  /-- Concurre extraordinaria y urgente necesidad. -/
  urgente : Bool
  /-- Materias protegidas que toca. -/
  materias : List MateriaProtegidaDecretoLey
  /-- Días hasta la votación del Congreso. -/
  diasHastaVotacion : Nat

def DecretoLey.convalidable (c : Constitucion) (d : DecretoLey) : Bool :=
  d.urgente && d.materias.isEmpty &&
  d.diasHastaVotacion ≤ c.cortes.decretoLeyCongresoDias

theorem decreto_ley_sobre_tituloI_invalido :
    (DecretoLey.convalidable reglas { urgente := true, materias := [.derechosTituloI], diasHastaVotacion := 10 }) = false := by
  decide

theorem decreto_ley_urgente_valido :
    (DecretoLey.convalidable reglas { urgente := true, materias := [], diasHastaVotacion := 30 }) = true := by
  decide

theorem decreto_ley_tardio_invalido :
    (DecretoLey.convalidable reglas { urgente := true, materias := [], diasHastaVotacion := 31 }) = false := by
  decide

/-- Art. 87.1: titulares de la iniciativa legislativa. -/
inductive TitularIniciativa where
  | gobierno
  | congreso
  | senado
  deriving Repr, DecidableEq

def titularesIniciativa : List TitularIniciativa := [.gobierno, .congreso, .senado]

theorem tres_titulares : titularesIniciativa.length = 3 := by decide

/-- Art. 87.2: la Asamblea autonómica puede delegar como máximo tres miembros. -/
def delegacionAutonomicaValida (n : Nat) : Bool :=
  n ≤ reglas.cortes.delegacionCCSAMiembros

theorem tres_delegados_valido : delegacionAutonomicaValida 3 = true := by decide
theorem cuatro_delegados_invalido : delegacionAutonomicaValida 4 = false := by decide

/-- Art. 87.3: materias excluidas de la iniciativa popular. -/
inductive MateriaIniciativaPopular where
  | leyOrganica
  | tributaria
  | internacional
  | prerrogativaDeGracia
  | ordinaria
  deriving Repr, DecidableEq

def excluidaIniciativaPopular (m : MateriaIniciativaPopular) : Bool :=
  match m with
  | .leyOrganica => true
  | .tributaria => true
  | .internacional => true
  | .prerrogativaDeGracia => true
  | .ordinaria => false

structure IniciativaPopular where
  /-- Firmas acreditadas. -/
  firmas : Nat
  /-- Materia de la proposición. -/
  materia : MateriaIniciativaPopular

def IniciativaPopular.valida (c : Constitucion) (i : IniciativaPopular) : Bool :=
  decide (c.cortes.firmasIniciativaPopular ≤ i.firmas) &&
  !excluidaIniciativaPopular i.materia

theorem iniciativa_popular_500000 :
    (IniciativaPopular.valida reglas { firmas := 500000, materia := .ordinaria }) = true := by
  decide

theorem iniciativa_popular_499999 :
    (IniciativaPopular.valida reglas { firmas := 499999, materia := .ordinaria }) = false := by
  decide

theorem iniciativa_popular_tributaria :
    (IniciativaPopular.valida reglas { firmas := 600000, materia := .tributaria }) = false := by
  decide

/-- Art. 90.2–3: plazo del Senado para vetar o enmendar. -/
def plazoSenado (urgente : Bool) : Plazo :=
  if urgente then reglas.cortes.senadoPlazoUrgenteDias else reglas.cortes.senadoPlazoDias

theorem urgencia_acorta_plazo : plazoSenado true < plazoSenado false := by decide

/-- Art. 90.2: el veto del Senado exige mayoría absoluta. -/
def vetoSenadoValido (v : Votacion) : Prop :=
  reglas.cortes.mayoriaVetoSenado.cumple v

/-- Art. 90.2: el Congreso ratifica el texto inicial por mayoría absoluta, o
por mayoría simple una vez transcurridos dos meses. -/
def ratificacionCongreso (v : Votacion) (dosMeses : Bool) : Prop :=
  if dosMeses then v.mayoriaSimple else reglas.cortes.mayoriaRatificacionVeto.cumple v

/-- Art. 91: el Rey sanciona en el plazo de quince días. -/
def sancionEnPlazo (dias : Nat) : Bool := dias ≤ reglas.cortes.sancionReyDias

theorem sancion_a_tiempo : sancionEnPlazo 15 = true := by decide
theorem sancion_tarde : sancionEnPlazo 16 = false := by decide

/-- Art. 92.2: el referéndum consultivo lo convoca el Rey a propuesta del
Presidente, previamente autorizada por el Congreso. -/
structure ReferendumConsultivo where
  propuestaPresidente : Bool
  autorizacionCongreso : Bool

def ReferendumConsultivo.convocable (r : ReferendumConsultivo) : Bool :=
  r.propuestaPresidente && r.autorizacionCongreso

theorem referendum_sin_autorizacion :
    (ReferendumConsultivo.convocable { propuestaPresidente := true, autorizacionCongreso := false }) = false := by
  decide

/-! ## Tratados internacionales (arts. 93–96) -/

/-- Art. 94.1: tratados que exigen autorización previa de las Cortes. -/
inductive TipoTratado where
  | politico
  | militar
  | integridadODerechos
  | financiero
  | legislativo
  | otro
  deriving Repr, DecidableEq

def requiereAutorizacionPrevia : TipoTratado → Bool
  | .politico => true
  | .militar => true
  | .integridadODerechos => true
  | .financiero => true
  | .legislativo => true
  | .otro => false

theorem tratado_politico_requiere : requiereAutorizacionPrevia .politico = true := by
  decide

theorem tratado_ordinario_solo_informa : requiereAutorizacionPrevia .otro = false := by
  decide

/-- Art. 94.2: los demás tratados se comunican inmediatamente a las Cámaras. -/
def debeInformar : TipoTratado → Bool := fun _ => true

theorem tratado_ordinario_informa : debeInformar .otro = true := by decide

/-- Art. 95.1: un tratado contrario a la Constitución exige revisión previa. -/
def exigeRevisionPrevia (contrario : Bool) : Bool := contrario

/-- Art. 96.1: los tratados publicados forman parte del ordenamiento interno. -/
def parteDelOrdenamiento (publicado : Bool) : Bool := publicado

theorem tratado_publicado_es_derecho : parteDelOrdenamiento true = true := by decide

/-- Art. 96.2: la denuncia sigue el procedimiento del art. 94. -/
def procedimientoDenuncia : TipoTratado → Bool := requiereAutorizacionPrevia

/-! ## Cobertura -/

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloIII.a66_1.formalizado "CE78.Reglas.Cortes.camaras"
  , TituloIII.a66_2.formalizado "CE78.Reglas.Cortes.camaras"
  , TituloIII.a66_3.declarativo "inviolabilidad: calificación institucional"
  , TituloIII.a67_1.formalizado "CE78.Reglas.Cortes.compatible"
  , TituloIII.a67_2.formalizado "CE78.Reglas.Cortes.mandatoImperativo"
  , TituloIII.a67_3.declarativo "efectos de las reuniones irregulares: remite al Reglamento"
  , TituloIII.a68_1.formalizado "CE78.Reglas.Cortes.diputadosValidos"
  , TituloIII.a68_2.formalizado "CE78.Reglas.Cortes.circunscripciones"
  , TituloIII.a68_3.declarativo "criterio de representación proporcional: remite a la ley"
  , TituloIII.a68_4.formalizado "CE78.Reglas.Cortes.mandatoCongreso"
  , TituloIII.a68_5.declarativo "cuerpo electoral: remite a la ley"
  , TituloIII.a68_5_2.declarativo "voto exterior: remite a la ley"
  , TituloIII.a68_6.formalizado "CE78.Reglas.Cortes.calendarioElectoral"
  , TituloIII.a69_1.declarativo "carácter territorial del Senado: definición"
  , TituloIII.a69_2.formalizado "CE78.Reglas.Cortes.senadoresProvincias"
  , TituloIII.a69_3.formalizado "CE78.Reglas.Cortes.senadoresIslas"
  , TituloIII.a69_4.formalizado "CE78.Reglas.Cortes.senadoresCeutaMelilla"
  , TituloIII.a69_5.formalizado "CE78.Reglas.Cortes.senadoresCCAA"
  , TituloIII.a69_6.formalizado "CE78.Reglas.Cortes.mandatoSenado"
  , TituloIII.a70_1.formalizado "CE78.Reglas.Cortes.causasInelegibilidad"
  , TituloIII.a70_1_a.formalizado "CE78.Reglas.Cortes.esCausaInelegibilidad"
  , TituloIII.a70_1_b.formalizado "CE78.Reglas.Cortes.altoCargoInelegible"
  , TituloIII.a70_1_c.formalizado "CE78.Reglas.Cortes.esCausaInelegibilidad"
  , TituloIII.a70_1_d.formalizado "CE78.Reglas.Cortes.esCausaInelegibilidad"
  , TituloIII.a70_1_e.formalizado "CE78.Reglas.Cortes.esCausaInelegibilidad"
  , TituloIII.a70_1_f.formalizado "CE78.Reglas.Cortes.esCausaInelegibilidad"
  , TituloIII.a70_2.declarativo "control judicial de actas: remite a la ley electoral"
  , TituloIII.a71_1.formalizado "CE78.Reglas.Cortes.inviolable"
  , TituloIII.a71_2.formalizado "CE78.Reglas.Cortes.puedeDetenerse"
  , TituloIII.a71_3.declarativo "competencia del Tribunal Supremo: organización judicial"
  , TituloIII.a71_4.declarativo "asignación económica: remite a las Cámaras"
  , TituloIII.a72_1.formalizado "CE78.Reglas.Cortes.mayoriaReglamento"
  , TituloIII.a72_2.formalizado "CE78.Reglas.Cortes.reglamentoSesionesConjuntas"
  , TituloIII.a72_3.declarativo "poderes administrativos de los Presidentes: organización interna"
  , TituloIII.a73_1.formalizado "CE78.Reglas.Cortes.periodosOrdinarios"
  , TituloIII.a73_2.formalizado "CE78.Reglas.Cortes.convocantesExtraordinarias"
  , TituloIII.a74_1.declarativo "competencias no legislativas del Título II: enumeración"
  , TituloIII.a74_2.formalizado "CE78.Reglas.Cortes.mayoriaCadaCamara"
  , TituloIII.a75_1.declarativo "Pleno y Comisiones: organización interna"
  , TituloIII.a75_2.declarativo "delegación en Comisiones: remite a los Reglamentos"
  , TituloIII.a75_3.formalizado "CE78.Reglas.Cortes.puedeDelegarse"
  , TituloIII.a76_1.declarativo "comisiones de investigación: conclusiones no vinculantes"
  , TituloIII.a76_2.declarativo "comparecencia obligatoria: remite a la ley"
  , TituloIII.a77_1.declarativo "peticiones: remite a los Reglamentos"
  , TituloIII.a77_2.declarativo "traslado al Gobierno: obligación de explicarse"
  , TituloIII.a78_1.formalizado "CE78.Reglas.Cortes.diputacionPermanenteValida"
  , TituloIII.a78_2.declarativo "funciones de la Diputación Permanente: enumeración"
  , TituloIII.a78_3.declarativo "continuidad hasta la constitución de las nuevas Cortes"
  , TituloIII.a78_4.declarativo "deber de dar cuenta: organización interna"
  , TituloIII.a79_1.formalizado "CE78.Reglas.Cortes.quorum"
  , TituloIII.a79_2.formalizado "CE78.Reglas.Cortes.acuerdoValido"
  , TituloIII.a79_3.formalizado "CE78.Reglas.Cortes.votoDelegable"
  , TituloIII.a80.formalizado "CE78.Reglas.Cortes.sesionPublica"
  , TituloIII.a81_1.formalizado "CE78.Reglas.Cortes.exigeLeyOrganica"
  , TituloIII.a81_2.formalizado "CE78.Reglas.Cortes.aprobacionLeyOrganica"
  , TituloIII.a82_1.declarativo "delegación legislativa: remite a la ley de bases"
  , TituloIII.a82_2.declarativo "ley de bases o texto refundido: remite a la ley"
  , TituloIII.a82_3.formalizado "CE78.Reglas.Cortes.Delegacion.valida"
  , TituloIII.a82_4.declarativo "contenido de las leyes de bases: remite a la ley"
  , TituloIII.a82_5.declarativo "autorización para refundir: remite a la ley"
  , TituloIII.a82_6.declarativo "fórmulas adicionales de control: remite a la ley"
  , TituloIII.a83.formalizado "CE78.Reglas.Cortes.leyBasesPermite"
  , TituloIII.a83_a.formalizado "CE78.Reglas.Cortes.leyBasesPermite"
  , TituloIII.a83_b.formalizado "CE78.Reglas.Cortes.leyBasesPermite"
  , TituloIII.a84.declarativo "oposición del Gobierno: potestad de tramitación"
  , TituloIII.a85.declarativo "denominación Decretos Legislativos: nomenclatura"
  , TituloIII.a86_1.formalizado "CE78.Reglas.Cortes.decretoLeyPuedeAfectar"
  , TituloIII.a86_2.formalizado "CE78.Reglas.Cortes.DecretoLey.convalidable"
  , TituloIII.a86_3.declarativo "tramitación como proyecto de ley: remite al Reglamento"
  , TituloIII.a87_1.formalizado "CE78.Reglas.Cortes.titularesIniciativa"
  , TituloIII.a87_2.formalizado "CE78.Reglas.Cortes.delegacionAutonomicaValida"
  , TituloIII.a87_3.formalizado "CE78.Reglas.Cortes.IniciativaPopular.valida"
  , TituloIII.a88.declarativo "aprobación en Consejo de Ministros: procedimiento interno"
  , TituloIII.a89_1.declarativo "tramitación de proposiciones: remite a los Reglamentos"
  , TituloIII.a89_2.declarativo "proposiciones tomadas en consideración por el Senado"
  , TituloIII.a90_1.declarativo "remisión del texto al Senado: trámite"
  , TituloIII.a90_2.formalizado "CE78.Reglas.Cortes.ratificacionCongreso"
  , TituloIII.a90_3.formalizado "CE78.Reglas.Cortes.plazoSenado"
  , TituloIII.a91.formalizado "CE78.Reglas.Cortes.sancionEnPlazo"
  , TituloIII.a92_1.declarativo "referéndum consultivo: decisión política"
  , TituloIII.a92_2.formalizado "CE78.Reglas.Cortes.ReferendumConsultivo.convocable"
  , TituloIII.a92_3.declarativo "modalidades de referéndum: remite a ley orgánica"
  , TituloIII.a93.declarativo "cesión de competencias: remite a ley orgánica"
  , TituloIII.a94_1.formalizado "CE78.Reglas.Cortes.requiereAutorizacionPrevia"
  , TituloIII.a94_1_a.formalizado "CE78.Reglas.Cortes.requiereAutorizacionPrevia"
  , TituloIII.a94_1_b.formalizado "CE78.Reglas.Cortes.requiereAutorizacionPrevia"
  , TituloIII.a94_1_c.formalizado "CE78.Reglas.Cortes.requiereAutorizacionPrevia"
  , TituloIII.a94_1_d.formalizado "CE78.Reglas.Cortes.requiereAutorizacionPrevia"
  , TituloIII.a94_1_e.formalizado "CE78.Reglas.Cortes.requiereAutorizacionPrevia"
  , TituloIII.a94_2.formalizado "CE78.Reglas.Cortes.debeInformar"
  , TituloIII.a95_1.formalizado "CE78.Reglas.Cortes.exigeRevisionPrevia"
  , TituloIII.a95_2.declarativo "requerimiento al Tribunal Constitucional: legitimación"
  , TituloIII.a96_1.formalizado "CE78.Reglas.Cortes.parteDelOrdenamiento"
  , TituloIII.a96_2.formalizado "CE78.Reglas.Cortes.procedimientoDenuncia" ]

end CE78.Reglas.Cortes
