import CE78.Constitucion

/-!
# Coherencia interna del texto

Comprobaciones con Lean de posibles contradicciones entre preceptos. Cada
teorema documenta una de estas situaciones:

- **compatible**: las normas pueden cumplirse a la vez (se exhibe escenario);
- **conflicto**: dos deberes incompatibles están activos en el mismo escenario;
- **ambigüedad**: dos lecturas literales dan resultados distintos;
- **cuadra**: la aritmética institucional cierra sin contradicción.

No se pretende probar que la Constitución sea consistente en sentido global:
se prueban las tensiones y los cuadres concretos que se enumeran.
-/

namespace CE78.Coherencia

/-! ## A. Aritmética institucional -/

/-- Art. 159.1 y 159.3: doce miembros, mandato de nueve años y renovación por
tercios cada tres cuadran: 12 = 3 cohortes de 4 y 9 = 3 × 3. -/
theorem tribunal_constitucional_cuadra :
    vigente.tribunalConstitucional.total = 3 * 4 ∧
    vigente.tribunalConstitucional.mandato =
      3 * vigente.tribunalConstitucional.renovacionCada :=
  ⟨rfl, rfl⟩

/-- Art. 122.3: veinte vocales, mandato de cinco años y reparto 12 + 4 + 4
cuadran: 20 = 4 × 5. -/
theorem cgpj_cuadra :
    vigente.justicia.vocales = 4 * vigente.justicia.mandato ∧
    vigente.justicia.jueces + vigente.justicia.congreso + vigente.justicia.senado =
      vigente.justicia.vocales :=
  ⟨rfl, rfl⟩

/-- Art. 69.3: con las islas enumeradas, el Senado insular suma 17 (3 × 3 +
8 × 1). -/
theorem senado_islas : Cortes.senadoresIslas vigente.cortes = 17 := by decide

/-- Art. 69.2–5: con 50 provincias y 17 Comunidades (datos externos al texto),
el mínimo fijo del Senado es 238 = 200 + 17 + 4 + 17. -/
theorem senado_minimo :
    50 * vigente.cortes.senado.porProvincia + Cortes.senadoresIslas vigente.cortes +
    2 * vigente.cortes.senado.porCiudadAutonoma +
    17 * Cortes.senadoresCA vigente.cortes 0 = 238 := by decide

/-- Art. 68.1 y 162.1 a): el grupo de 50 Diputados que legitima el recurso de
inconstitucionalidad cabe en el Congreso de 300 a 400. -/
theorem cincuenta_diputados_caben : 50 ≤ vigente.cortes.congreso.maximo := by decide

/-- Art. 68.6: el plazo mínimo electoral no supera el máximo. -/
theorem plazos_electorales_ordenados :
    vigente.cortes.congreso.plazoMinimoElecciones ≤
    vigente.cortes.congreso.plazoMaximoElecciones := by decide

/-- Art. 68.6: entre elecciones y constitución del Congreso pasan como mucho
85 días (60 + 25). -/
theorem ciclo_electoral :
    vigente.cortes.congreso.plazoMaximoElecciones +
    vigente.cortes.congreso.plazoConvocatoria = 85 := by decide

/-- Art. 113.3: los dos días para mociones alternativas caben en los cinco de
espera. -/
theorem censura_plazos :
    vigente.gobierno.diasMocionesAlternativas ≤
    vigente.gobierno.diasEsperaCensura := by decide

/-- Art. 99.3: las 48 horas de la segunda votación caben en los dos meses de
plazo (interpretados como 60 días de 24 horas). -/
theorem investidura_48h :
    vigente.gobierno.horasEntreVotaciones ≤
    2 * 30 * 24 := by decide

/-- Art. 116.2–3: el estado de alarma dura menos que el de excepción. -/
theorem alarma_menor_excepcion :
    vigente.gobierno.alarmaMaxima ≤ vigente.gobierno.excepcionMaxima := by decide

/-- Art. 167.1 y 168: tres quintos exige menos que dos tercios. -/
theorem tres_quintos_menos_dos_tercios : 3 * 3 < 2 * 5 := by decide

/-- Art. 167.3: una décima parte de un Congreso de 350 son 35 miembros. -/
theorem decima_parte : 10 * 35 ≥ 350 := by decide

/-! ## B. Mayorías: qué se sigue de qué -/

/-- Dos tercios implican tres quintos. -/
theorem dos_tercios_implica_tres_quintos {v : Votacion} (h : v.dosTercios) :
    v.tresQuintos := Votacion.tresQuintos_of_dosTercios h

/-- Hay votaciones que logran tres quintos y no dos tercios: la mayoría del
art. 167 no basta para el art. 168. -/
theorem existe_tres_quintos_no_dosTercios :
    ∃ v : Votacion, v.tresQuintos ∧ ¬ v.dosTercios :=
  ⟨⟨100, 60, 0⟩, by decide, by decide⟩

/-- Hay votaciones con mayoría simple y sin mayoría absoluta. -/
theorem existe_simple_no_absoluta :
    ∃ v : Votacion, v.mayoriaSimple ∧ ¬ v.mayoriaAbsoluta :=
  ⟨⟨100, 40, 39⟩, by decide, by decide⟩

/-- La mayoría absoluta implica la simple si los votos emitidos caben en la
Cámara. -/
theorem absoluta_implica_simple {v : Votacion}
    (he : v.aFavor + v.enContra ≤ v.miembros) (h : v.mayoriaAbsoluta) : v.mayoriaSimple := by
  simp only [Votacion.mayoriaAbsoluta, Votacion.mayoriaSimple] at h ⊢
  omega

/-! ## C. Ambigüedades del texto -/

/-- Art. 69.2 y 69.3: si las islas sustituyen o se suman a los cuatro Senadores
de la provincia insular. Las dos lecturas difieren en cuatro Senadores por
provincia insular. -/
theorem lecturas_senado_difieren (d : Cortes.DatosCortes) (provincias islas : Nat)
    (h : 0 < islas) (hi : islas ≤ provincias) :
    4 * provincias + Cortes.senadoresIslas d ≠
    4 * (provincias - islas) + Cortes.senadoresIslas d := by
  omega

/-- Art. 143.2: "la mayoría del censo" admite dos lecturas. La débil acepta la
mitad exacta; la estricta no. -/
theorem mitad_ambigua : (2 * 50 ≥ 100) ∧ ¬ (2 * 50 > 100) := by decide

/-! ## D. Conflictos de deberes -/

/-- Deber normativo: disolver o no disolver. -/
inductive Deber where
  | disolver
  | noDisolver
  deriving Repr, DecidableEq

/-- Dos deberes son incompatibles si exigen acciones distintas. -/
def Deber.incompatible : Deber → Deber → Bool
  | .disolver, .noDisolver => true
  | .noDisolver, .disolver => true
  | _, _ => false

/-- Art. 99.5: transcurridos dos meses desde la primera votación sin investidura,
el Rey disuelve ambas Cámaras. -/
def deber99 (meses : Nat) : Option Deber :=
  match Nat.ble 2 meses with
  | true => some .disolver
  | false => none

/-- Art. 115.2: no se propone la disolución con una moción de censura en
trámite. -/
def deber115 (censureEnTramite : Bool) : Option Deber :=
  match censureEnTramite with
  | true => some .noDisolver
  | false => none

/-- Art. 116.5: no se disuelve el Congreso con un estado de alarma, excepción o
sitio declarado. -/
def deber116 (estadoDeclarado : Bool) : Option Deber :=
  match estadoDeclarado with
  | true => some .noDisolver
  | false => none

/-- Art. 168.1: aprobado el principio de revisión, se disuelven de inmediato las
Cortes. -/
def deber168 (principioAprobado : Bool) : Option Deber :=
  match principioAprobado with
  | true => some .disolver
  | false => none

/-- No hay ninguna acción que cumpla a la vez "disolver" y "no disolver". -/
theorem no_se_obedece_a_los_dos :
    ¬ ∃ a : Deber, a = .disolver ∧ a = .noDisolver := by
  rintro ⟨a, h1, h2⟩
  rw [h1] at h2
  cases h2

/-- Arts. 99.5 y 116.5: a los dos meses con un estado declarado, uno manda
disolver y el otro no disolver. -/
theorem conflicto_99_116 :
    Deber.incompatible .disolver .noDisolver = true ∧
    deber99 2 = some .disolver ∧ deber116 true = some .noDisolver :=
  ⟨rfl, rfl, rfl⟩

/-- Arts. 99.5 y 115.2: a los dos meses con una censura en trámite, los deberes
se oponen. -/
theorem conflicto_99_115 :
    deber99 2 = some .disolver ∧ deber115 true = some .noDisolver := ⟨rfl, rfl⟩

/-- Arts. 168.1 y 116.5: aprobado el principio de revisión con un estado
declarado, los deberes se oponen. -/
theorem conflicto_168_116 :
    deber168 true = some .disolver ∧ deber116 true = some .noDisolver := ⟨rfl, rfl⟩

/-! ## E. Aparentes conflictos que el texto resuelve -/

/-- Art. 62 i) y 102.3: el Rey ejerce el derecho de gracia, pero no en los
supuestos del art. 102. -/
def puedeIndultar (caso102 : Bool) : Bool :=
  match caso102 with
  | true => false
  | false => true

/-- Art. 102.3: no hay indulto en los supuestos del art. 102. -/
theorem indulto_no_en_102 : puedeIndultar true = false := rfl

/-- Art. 62 i): fuera del art. 102, el indulto es posible. -/
theorem indulto_fuera_102 : puedeIndultar false = true := rfl

/-- Art. 56.3 y 64.2: el Rey no responde; responden los refrendantes. Sin
refrendo el acto no tiene responsable y carece de validez. -/
def responsable : Bool → Bool → Bool
  | true, hayRefrendo => hayRefrendo
  | false, _ => true

/-- Art. 56.3: el acto del Rey refrendado tiene responsable; sin refrendo no. -/
theorem refrendo_transfiere_responsabilidad :
    responsable true true = true ∧ responsable true false = false := ⟨rfl, rfl⟩

/-- Art. 70.1 b) y 98.3: los miembros del Gobierno no son inelegibles y pueden
tener mandato parlamentario. -/
theorem gobierno_puede_ser_parlamentario :
    Cortes.inelegible Cortes.Inelegible.miembrosGobierno = false := rfl

/- E. Igualdad y autonomía -/

/-- Art. 139.1: la igualdad de derechos se mantiene si no depende de la competencia prestada. -/
def mismoServicio (dependeDeCompetencia mismaCompetencia : Bool) : Bool :=
  !dependeDeCompetencia || mismaCompetencia

/-- Art. 148/149: con competencias asimétricas, si la prestación depende de ellas, los servicios difieren. -/
theorem asimetria_impide_igual_servicio : mismoServicio true false = false := rfl

/-- Art. 139.1: si el derecho constitucional no depende de la prestación, la asimetría no lo rompe. -/
theorem asimetria_no_impide_derecho : mismoServicio false false = true := rfl

/-! ## F. Tensiones de igualdad y temporalidad -/

/-- Art. 14 prohíbe la discriminación por sexo; el art. 57.1 prefiere al varón en
la sucesión. Si ambas normas se aplican al mismo supuesto, no hay valor que las
satisfaga a la vez. -/
theorem art14_57_incompatibles :
    ¬ ∃ discrimina : Bool, discrimina = false ∧ discrimina = true := by
  rintro ⟨d, h1, h2⟩
  rw [h1] at h2
  cases h2

/-- Art. 99.3 y 99.5: si la primera votación cae al final del plazo de dos
meses, la segunda (48 horas después) cae fuera de plazo; el texto no dice qué
ocurre entonces. -/
theorem segunda_votacion_puede_exceder_plazo :
    ∃ t : Nat, t ≤ 2 * 30 * 24 ∧ 2 * 30 * 24 < t + 48 :=
  ⟨2 * 30 * 24, by decide, by decide⟩

/-- Art. 53.2 y 55.1: el art. 17 tiene amparo y es suspendible. Son dimensiones
distintas: la suspensión limita el derecho, no dice si queda el amparo. -/
theorem amparo_y_suspension_concurrentes :
    Derechos.nivel Derechos.vigente 17 = .amparo ∧
    Derechos.suspendiblePorEstado Derechos.vigente 17 0 = true :=
  ⟨by decide, by decide⟩

/-- Si la suspensión bloqueara el amparo, el art. 17 suspendido quedaría sin él. -/
def amparoDuranteSuspension (suspensionBloqueaAmparo : Bool) : Bool :=
  !suspensionBloqueaAmparo

/-- La lectura que bloquea el amparo durante la suspensión da `false`. -/
theorem suspension_puede_bloquear_amparo : amparoDuranteSuspension true = false := rfl

/-! ## G. La "doble reforma"

Hay Cámaras que aprobarían una reforma por el art. 167 pero no por el art. 168.
Por eso reformar el art. 168 puede exigir menos que reformar un artículo
protegido por él. -/
theorem doble_reforma_paradoja :
    ∃ v : Votacion, v.tresQuintos ∧ ¬ v.dosTercios :=
  existe_tres_quintos_no_dosTercios


/-! ## H. Asimetrías institucionales -/

/-- Art. 69.5: el Senado no tiene techo. Con un Senador por Comunidad y otro
por millón, para cualquier `n ≥ 1` hay una población que da `n` Senadores. -/
theorem senado_sin_techo (n : Nat) (h : 1 ≤ n) :
    ∃ millones, Cortes.senadoresCA vigente.cortes millones = n :=
  ⟨n - 1, by
    dsimp [Cortes.senadoresCA, vigente, Cortes.vigente]
    omega⟩

/-- Art. 167.1–2: hay votaciones que aprueban la reforma por el apartado 2
(Senado mayoría absoluta, Congreso dos tercios) pero no por el apartado 1
(tres quintos de ambos). -/
theorem existe_167_2_sin_167_1 :
    ∃ c s : Votacion, Reforma.aprobada167 Reforma.vigente c s ∧
      ¬ (c.tresQuintos ∧ s.tresQuintos) :=
  ⟨⟨350, 234, 100⟩, ⟨300, 170, 100⟩, by decide, by decide⟩

/-- Art. 66.2, 108 y 109–111: las Cámaras controlan al Gobierno, pero la
responsabilidad política sólo se exige ante el Congreso. -/
def controlParlamentario : Cortes.Camara → Bool
  | .congreso => true
  | .senado => true

/-- Art. 108: la responsabilidad política se exige ante el Congreso. -/
def responsabilidadPolitica : Cortes.Camara → Bool
  | .congreso => true
  | .senado => false

/-- Art. 108 frente a 66.2: el Senado controla pero no exige responsabilidad
política. -/
theorem senado_controla_sin_responsabilidad :
    controlParlamentario .senado = true ∧ responsabilidadPolitica .senado = false :=
  ⟨rfl, rfl⟩

/-- Art. 108: el Congreso sí puede exigir responsabilidad. -/
theorem congreso_controla_y_responde :
    controlParlamentario .congreso = true ∧ responsabilidadPolitica .congreso = true :=
  ⟨rfl, rfl⟩

/-- Art. 69.1 y 69.2: el Senado se define como representación territorial,
pero los Senadores provinciales e insulares se eligen por circunscripciones
provinciales e insulares, no por Comunidades Autónomas. -/
def senadoresRepresentanCCAA : Bool := false

/-- Art. 69: la representación territorial autonómica es sólo la parte
designada por las Comunidades. -/
theorem senado_no_representa_solo_ccaa : senadoresRepresentanCCAA = false := rfl


/-! ## I. Incongruencias mínimas entre preceptos -/

/-- Cargos que el art. 67.1 regula. -/
inductive Cargo where
  | diputado
  | senador
  | asambleaCCAA
  deriving Repr, DecidableEq

/-- Art. 67.1: acumulaciones prohibidas. Prohíbe Congreso + Senado y asamblea
de CCAA + Diputado, pero no menciona asamblea de CCAA + Senador. -/
def acumulacionProhibida : Cargo → Cargo → Bool
  | .diputado, .senador => true
  | .senador, .diputado => true
  | .asambleaCCAA, .diputado => true
  | .diputado, .asambleaCCAA => true
  | _, _ => false

/-- Art. 67.1: Diputado y Senador a la vez está prohibido. -/
theorem diputado_senador_prohibido :
    acumulacionProhibida .diputado .senador = true := rfl

/-- Art. 67.1: asamblea de CCAA y Diputado está prohibido. -/
theorem asamblea_diputado_prohibido :
    acumulacionProhibida .asambleaCCAA .diputado = true := rfl

/-- Art. 67.1: asamblea de CCAA y Senador no está prohibido por el texto. -/
theorem asamblea_senador_no_prohibido :
    acumulacionProhibida .asambleaCCAA .senador = false := rfl

/-- Art. 151.1: la iniciativa se ratifica por mayoría absoluta de los electores
de cada provincia. -/
def ratifica151_1 (electores afirmativos : Nat) : Bool := 2 * afirmativos > electores

/-- Art. 151.2, párrafos 4.º y 5.º: el proyecto se aprueba por mayoría de los
votos válidamente emitidos en cada provincia. -/
def aprueba151_2 (validos afirmativos : Nat) : Bool := 2 * afirmativos > validos

/-- Art. 151: los dos umbrales no coinciden. Con 100 electores y 80 votos
válidos, 41 afirmativos aprueban el proyecto (151.2) pero no ratifican la
iniciativa (151.1). -/
theorem umbrales_151_difieren :
    ∃ electores validos afirmativos : Nat,
      aprueba151_2 validos afirmativos = true ∧
      ratifica151_1 electores afirmativos = false :=
  ⟨100, 80, 41, by decide, by decide⟩

/-- Sujetos de un recurso de amparo. -/
structure Sujeto where
  esCiudadano : Bool
  esPersonaJuridica : Bool
  esDefensor : Bool
  esFiscal : Bool

/-- Art. 53.2: "cualquier ciudadano". -/
def legitima53 (s : Sujeto) : Bool := s.esCiudadano

/-- Art. 162.1 b): toda persona natural o jurídica con interés legítimo, el
Defensor del Pueblo y el Ministerio Fiscal. -/
def legitima162 (s : Sujeto) : Bool :=
  s.esCiudadano || s.esPersonaJuridica || s.esDefensor || s.esFiscal

/-- Arts. 53.2 y 162.1 b): una persona jurídica está legitimada por 162 pero no
es "ciudadano" en 53.2. -/
theorem legitimacion_53_162_difiere :
    ∃ s : Sujeto, legitima162 s = true ∧ legitima53 s = false :=
  ⟨⟨false, true, false, false⟩, rfl, rfl⟩

/-- Art. 168.1: lectura estricta, sólo la Sección 1.ª del Capítulo segundo
(arts. 15 a 29). -/
def seccionPrimera168 (art : Nat) : Bool := enRangos [(15, 29)] art

/-- Art. 168.1: lectura amplia, todo el Capítulo segundo (arts. 15 a 38). -/
def capituloSegundo168 (art : Nat) : Bool := enRangos [(15, 38)] art

/-- Art. 168.1: las dos lecturas difieren, por ejemplo en el art. 30. -/
theorem lecturas_168_difieren :
    ∃ art : Nat, seccionPrimera168 art = false ∧ capituloSegundo168 art = true :=
  ⟨30, by decide, by decide⟩

/-- Tratado internacional a efectos de los arts. 93 y 95. -/
structure Tratado where
  atribuyeCompetencias : Bool
  contrarioAConstitucion : Bool

/-- Art. 93: ley orgánica para tratados que atribuyan ejercicio de
competencias. -/
def exigeLeyOrganica (t : Tratado) : Bool := t.atribuyeCompetencias

/-- Art. 95.1: revisión constitucional previa para tratados contrarios a la
Constitución. -/
def exigeRevision (t : Tratado) : Bool := t.contrarioAConstitucion

/-- Arts. 93 y 95: un tratado puede caer en los dos supuestos y el texto no fija
prioridad. -/
theorem tratado_doble_cauce :
    ∃ t : Tratado, exigeLeyOrganica t = true ∧ exigeRevision t = true :=
  ⟨⟨true, true⟩, rfl, rfl⟩

/-- Mandatos del Tribunal Constitucional (arts. 159.3 y 160). -/
structure MandatoTC where
  miembro : Nat
  presidente : Nat
  restante : Nat

/-- Arts. 159.3 y 160: el mandato del Presidente (3 años) puede exceder lo que
resta del mandato como miembro del TC (9 años), y el texto no dice qué ocurre.
-/
theorem presidencia_puede_exceder_mandato :
    ∃ t : MandatoTC, t.presidente = 3 ∧ t.restante < t.presidente :=
  ⟨⟨9, 3, 1⟩, rfl, by decide⟩

/-- Enmienda presupuestaria (art. 134). -/
structure EnmiendaPresupuesto where
  aumentaGasto : Bool
  disminuyeIngresos : Bool
  afectaServicioDeuda : Bool

/-- Art. 134.1: las Cortes examinan, enmiendan y aprueban los Presupuestos. -/
def cortesPuedeEnmendar (_ : EnmiendaPresupuesto) : Bool := true

/-- Art. 134.6: las enmiendas que aumenten créditos o disminuyan ingresos
requieren conformidad del Gobierno. -/
def requiereConformidadGobierno (e : EnmiendaPresupuesto) : Bool :=
  e.aumentaGasto || e.disminuyeIngresos

/-- Art. 135.3: los créditos del servicio de la deuda no son enmendables. -/
def noEnmendable (e : EnmiendaPresupuesto) : Bool := e.afectaServicioDeuda

/-- Art. 134.1 frente a 134.6: hay enmiendas que las Cortes pueden tramitar y a
la vez exigen conformidad del Gobierno. -/
theorem enmienda_gasto_doble_cauce :
    ∃ e : EnmiendaPresupuesto,
      cortesPuedeEnmendar e = true ∧ requiereConformidadGobierno e = true :=
  ⟨⟨true, false, false⟩, rfl, rfl⟩

/-- Art. 134.1 frente a 135.3: hay enmiendas que las Cortes pueden tramitar y a
la vez son inenmendables. -/
theorem enmienda_deuda_excluida :
    ∃ e : EnmiendaPresupuesto,
      cortesPuedeEnmendar e = true ∧ noEnmendable e = true :=
  ⟨⟨false, false, true⟩, rfl, rfl⟩

/-- Representación del Estado en una Comunidad (arts. 152.1 y 154). -/
structure RepresentacionEstado where
  presidenteCCAA : Bool
  delegadoGobierno : Bool

/-- Art. 152.1: el Presidente de la Comunidad tiene la representación ordinaria
del Estado en ella. -/
def representacionOrdinaria (r : RepresentacionEstado) : Bool := r.presidenteCCAA

/-- Art. 154: el Delegado del Gobierno dirige la Administración del Estado en
el territorio de la Comunidad. -/
def direccionAdministracionEstado (r : RepresentacionEstado) : Bool := r.delegadoGobierno

/-- Arts. 152.1 y 154: dos autoridades representan al Estado en la misma
Comunidad, sin regla de prioridad en el texto. -/
theorem dos_representantes_del_estado :
    ∃ r : RepresentacionEstado,
      representacionOrdinaria r = true ∧ direccionAdministracionEstado r = true :=
  ⟨⟨true, true⟩, rfl, rfl⟩

/-- Art. 117.5: la jurisdicción militar se ejerce en el estado de sitio. -/
def jurisdiccionMilitarPermitida (estadoSitio : Bool) : Bool := estadoSitio

/-- Art. 117.6: se prohíben los Tribunales de excepción. -/
def tribunalesDeExcepcionProhibidos : Bool := true

/-- Art. 117.5–6: si el tribunal militar del estado de sitio se considera
tribunal de excepción, ambas reglas se refieren a él.
INTERPRETACIÓN: `esTribunalDeExcepcion` recoge esa lectura, que el texto no
resuelve. -/
def esTribunalDeExcepcion (tribunalMilitarEnSitio : Bool) : Bool := tribunalMilitarEnSitio

/-- Art. 117.5–6: el tribunal militar de sitio está permitido y a la vez
prohibido si se le llama tribunal de excepción. -/
theorem tension_sitio_militar :
    jurisdiccionMilitarPermitida true = true ∧
    tribunalesDeExcepcionProhibidos = true ∧
    esTribunalDeExcepcion (jurisdiccionMilitarPermitida true) = true :=
  ⟨rfl, rfl, rfl⟩

/-- Administraciones con potestad tributaria (arts. 133 y 157.1 b)). -/
inductive Administracion where
  | estado
  | ccaa
  | local
  deriving Repr, DecidableEq

/-- Art. 133.1: el Estado tiene la potestad originaria. Art. 133.2: las CCAA y
entes locales pueden establecer tributos.
INTERPRETACIÓN: la potestad originaria no excluye las derivadas. -/
def puedeEstablecerTributos : Administracion → Bool
  | .estado => true
  | .ccaa => true
  | .local => true

/-- Arts. 133.1 y 133.2: Estado y CCAA pueden gravar la misma materia si no se
coordina. -/
theorem doble_gravamen_posible :
    puedeEstablecerTributos .estado = true ∧
    puedeEstablecerTributos .ccaa = true := ⟨rfl, rfl⟩

/-- Versiones lingüísticas de la Constitución (disposición final y art. 3). -/
structure Versiones where
  castellano : Nat
  otraLengua : Nat

/-- Las versiones difieren si sus textos no coinciden. -/
def hayDivergencia (v : Versiones) : Bool := v.castellano != v.otraLengua

/-- Ninguna regla constitucional fija qué versión prevalece en caso de
divergencia. -/
def reglaPrecedencia : Option String := none

/-- Disposición final: hay versiones distintas y ninguna regla de precedencia.
-/
theorem versiones_pueden_divergir :
    hayDivergencia ⟨0, 1⟩ = true ∧ reglaPrecedencia = none := ⟨rfl, rfl⟩


/-! ## J. Revisión independiente reconciliada -/

/-- Art. 79.1–2: con 350 miembros, el quórum son 176 presentes y 89 votos
aprueban un acuerdo. -/
theorem minoria_puede_decidir :
    Cortes.quorum 350 176 ∧ Cortes.mayoriaPresentes 176 89 := by decide

/-- Art. 79.2: 89 votos son un poco más de la cuarta parte de la Cámara. -/
theorem minoria_es_cuarta_parte : 4 * 89 > 350 := by decide

/-- Art. 79.2: y no son mayoría absoluta de la Cámara. -/
theorem minoria_no_es_mayoria : 2 * 89 < 350 := by decide

/-- Art. 112: "mayoría simple de los Diputados" admite dos lecturas. -/
def simpleDePresentes (presentes aFavor : Nat) : Bool := 2 * aFavor > presentes

/-- Art. 112: lectura sobre la Cámara entera. -/
def simpleDeLaCamara (miembros aFavor : Nat) : Bool := 2 * aFavor > miembros

/-- Art. 112: 89 votos con 176 presentes pasan la primera lectura y no la
segunda. -/
theorem lecturas_112_difieren :
    ∃ p m a : Nat, simpleDePresentes p a = true ∧ simpleDeLaCamara m a = false :=
  ⟨176, 350, 89, by decide, by decide⟩

/-- Mayoría de dos tercios en una Cámara. -/
def dosTerciosEn (miembros aFavor : Nat) : Bool := 3 * aFavor ≥ 2 * miembros

/-- Art. 168.2: lectura "de cada Cámara". -/
def dosTerciosDeCada (m1 f1 m2 f2 : Nat) : Bool :=
  dosTerciosEn m1 f1 && dosTerciosEn m2 f2

/-- Art. 168.2: lectura "del conjunto de ambas Cámaras". -/
def dosTerciosDelConjunto (m1 f1 m2 f2 : Nat) : Bool :=
  dosTerciosEn (m1 + m2) (f1 + f2)

/-- Art. 168.2: "dos tercios de ambas Cámaras" difiere según se cuente por Cámara
o sobre el total. Un Congreso de 100 con 80 votos y un Senado de 100 con 60
pasan la lectura conjunta (140/200) y no la de cada una (el Senado queda en
60/100). -/
theorem ambas_vs_cada :
    dosTerciosDelConjunto 100 80 100 60 = true ∧
    dosTerciosDeCada 100 80 100 60 = false := ⟨by decide, by decide⟩

/-- Art. 162.1 a): para cualquier tamaño del Senado distinto de 350, la
proporción de 50 Senadores difiere de la de 50 Diputados. -/
theorem cincuenta_proporciones_distintas (senadores : Nat) (h : senadores ≠ 350) :
    50 * senadores ≠ 50 * 350 := by omega

/-- Art. 162.1 a): si el Senado tiene menos de 350 miembros, 50 Senadores pesan
proporcionalmente más que 50 Diputados. -/
theorem senadores_proporcion_mayor (senadores : Nat) (h : senadores < 350) :
    50 * 350 > 50 * senadores := by omega

/-- Legitimación para el recurso de inconstitucionalidad (art. 162.1 a)). -/
structure Legitimado where
  esCiudadano : Bool
  esPresidenteGobierno : Bool
  esDefensor : Bool
  esCincuentaDiputados : Bool
  esCincuentaSenadores : Bool
  esCCAA : Bool

/-- Art. 162.1 a): legitimación. -/
def legitima162a (l : Legitimado) : Bool :=
  l.esPresidenteGobierno || l.esDefensor || l.esCincuentaDiputados ||
  l.esCincuentaSenadores || l.esCCAA

/-- Art. 53.1: la tutela de los derechos del Capítulo segundo se anuncia por el
161.1 a), pero un ciudadano individual no está legitimado por el 162.1 a). -/
theorem ciudadano_sin_legitimacion_162a :
    legitima162a ⟨true, false, false, false, false, false⟩ = false := rfl

/-- Colectivos a efectos de libertad sindical. -/
inductive Colectivo where
  | fuerzasArmadas
  | cuerposMilitares
  | funcionarios
  | juecesFiscales
  deriving Repr, DecidableEq

/-- Tratamiento de la libertad sindical. -/
inductive Tratamiento where
  | pleno
  | peculiaridades
  | limitado
  | prohibido
  deriving Repr, DecidableEq

/-- Art. 28.1: los militares pueden ser limitados o exceptuados y los
funcionarios públicos tienen peculiaridades.

INTERPRETACIÓN: los jueces y fiscales de carrera son funcionarios públicos.
-/
def tratamiento28 : Colectivo → Tratamiento
  | .fuerzasArmadas => .limitado
  | .cuerposMilitares => .limitado
  | .funcionarios => .peculiaridades
  | .juecesFiscales => .peculiaridades

/-- Art. 127.1: los jueces y fiscales en activo no pueden pertenecer a
sindicatos. -/
def tratamiento127 : Colectivo → Tratamiento
  | .juecesFiscales => .prohibido
  | _ => .pleno

/-- Arts. 28.1 y 127.1: para jueces y fiscales el primero prevé
peculiaridades y el segundo prohíbe. -/
theorem conflicto_sindicacion_jueces :
    tratamiento28 .juecesFiscales ≠ tratamiento127 .juecesFiscales := by decide

/-- Regente padre o madre del Rey menor (arts. 59.1 y 59.4). -/
structure Regente where
  esPadreMadre : Bool
  esEspanol : Bool
  esMayorEdad : Bool

/-- Art. 59.1: el padre o la madre entra inmediatamente. -/
def regenciaInmediata (r : Regente) : Bool := r.esPadreMadre

/-- Art. 59.4: para ejercer la Regencia hay que ser español y mayor de edad. -/
def requisitosRegencia (r : Regente) : Bool := r.esEspanol && r.esMayorEdad

/-- Arts. 59.1 y 59.4: si el padre o madre superviviente es extranjero o menor,
entra "inmediatamente" y a la vez no puede ejercer. -/
theorem regencia_padre_conflicto :
    ∃ r : Regente, regenciaInmediata r = true ∧ requisitosRegencia r = false :=
  ⟨⟨true, false, false⟩, rfl, rfl⟩

/-- Art. 59.4: para ser Regente basta ser español (incluye naturalizados) y
mayor de edad. -/
def puedeSerRegente (esEspanol esMayorEdad : Bool) : Bool :=
  esEspanol && esMayorEdad

/-- Art. 60.1: el tutor testamentario debe ser español de nacimiento y mayor de
edad. -/
def puedeSerTutor (esEspanolDeNacimiento esMayorEdad : Bool) : Bool :=
  esEspanolDeNacimiento && esMayorEdad

/-- Arts. 59.4 y 60.1: con mayoría de edad, un español naturalizado puede ser
Regente y no tutor. -/
theorem regente_no_tutor :
    puedeSerRegente true true = true ∧ puedeSerTutor false true = false :=
  ⟨rfl, rfl⟩

/-- Art. 74.2: materias con mayoría fijada para las sesiones conjuntas. -/
def materias74_2 : List Nat := [94, 145, 158]

/-- Art. 74.2: sólo fija mayoría para tres materias. -/
theorem tres_materias_74_2 : materias74_2.length = 3 := rfl

/-- Art. 72.2 y 74.1: la mayoría de las demás decisiones conjuntas (por ejemplo
la guerra y la paz del art. 63.3) no está fijada. -/
theorem guerra_sin_mayoria_conjunta : (63 : Nat) ∉ materias74_2 := by decide

/-- Mayoría de una sesión conjunta: el texto no la fija con carácter general.
Es un registro de la ausencia, no un teorema sobre el texto. -/
def mayoriaSesionConjunta : Option Mayoria := none

/-- Art. 74.1–2: se registra que no hay mayoría general declarada para las
sesiones conjuntas. -/
theorem sin_mayoria_conjunta : mayoriaSesionConjunta = none := rfl

/-- Un plazo constitucional: `none` significa que el texto no lo fija. -/
abbrev Plazo := Option Nat

/-- Un umbral de referéndum: `none` significa que el texto no lo fija. -/
abbrev Umbral := Option Nat

/-- Un momento procesal: `none` significa que el texto no lo fija. -/
abbrev Momento := Option String

/-- ¿Se ha cumplido un plazo? Si no está fijado, nunca se fuerza su término. -/
def plazoCumplido (plazo : Plazo) (dias : Nat) : Bool :=
  match plazo with
  | some p => dias ≥ p
  | none => false

/-- Sin plazo no hay instante que lo dé por cumplido. -/
theorem sin_plazo_no_hay_terminacion (plazo : Plazo) (h : plazo = none) (dias : Nat) :
    plazoCumplido plazo dias = false := by
  rw [h]
  rfl

/-- Art. 99.1: plazo para proponer candidato. -/
def plazoPropuestaCandidato : Plazo := none
/-- Art. 167.1: plazo de la Comisión paritaria. -/
def plazoComisionParitaria : Plazo := none
/-- Art. 168.2: plazo para ratificar y aprobar el nuevo texto. -/
def plazoRatificacion168 : Plazo := none
/-- Art. 155.1: plazo para atender el requerimiento. -/
def plazoRequerimiento155 : Plazo := none
/-- Art. 92.1: umbral del referéndum consultivo. -/
def umbralReferendumConsultivo : Umbral := none
/-- Art. 167.3 y 168.3: umbral de los referéndums de reforma. -/
def umbralReferendumReforma : Umbral := none
/-- Art. 152.2: umbral del referéndum de reforma de Estatutos. -/
def umbralReferendumEstatuto : Umbral := none
/-- Art. 159.3: momento en que empieza el mandato de los miembros del TC. -/
def inicioMandatoTC : Momento := none

/-- Los plazos que el texto deja sin fijar no fuerzan término. -/
theorem lagunas_sin_terminacion (dias : Nat) :
    plazoCumplido plazoPropuestaCandidato dias = false ∧
    plazoCumplido plazoComisionParitaria dias = false ∧
    plazoCumplido plazoRatificacion168 dias = false ∧
    plazoCumplido plazoRequerimiento155 dias = false :=
  ⟨sin_plazo_no_hay_terminacion _ rfl _, sin_plazo_no_hay_terminacion _ rfl _,
   sin_plazo_no_hay_terminacion _ rfl _, sin_plazo_no_hay_terminacion _ rfl _⟩

/-- Los umbrales de referéndum que el texto no fija. -/
theorem umbrales_sin_fijar :
    umbralReferendumConsultivo = none ∧ umbralReferendumReforma = none ∧
    umbralReferendumEstatuto = none := ⟨rfl, rfl, rfl⟩

/-- El momento de inicio del mandato del TC no está fijado. -/
theorem momento_sin_fijar : inicioMandatoTC = none := rfl

/-- Art. 78.2: la Diputación Permanente asume facultades sólo en los casos de
los arts. 86 y 116. -/
def asumeFacultadesDP (materia : Nat) : Bool := materia = 86 || materia = 116

/-- Art. 78.2 frente a 155.1: si el Senado está disuelto, la Diputación
Permanente no tiene atribuida la aprobación del art. 155. -/
theorem diputacion_no_aprueba_155 : asumeFacultadesDP 155 = false := by decide

/-- Profesiones a efectos de elegibilidad en TC y CGPJ (arts. 159.2 y 122.3). -/
inductive Profesion where
  | magistrado
  | fiscal
  | profesor
  | funcionario
  | abogado
  | notario
  deriving Repr, DecidableEq

/-- Art. 159.2: lista cerrada de profesiones del TC. -/
def admiteTC : Profesion → Bool
  | .magistrado => true
  | .fiscal => true
  | .profesor => true
  | .funcionario => true
  | .abogado => true
  | .notario => false

/-- ¿Es jurista? Art. 122.3 habla de "abogados y otros juristas".
INTERPRETACIÓN: el notario es jurista. -/
def esJurista : Profesion → Bool
  | .magistrado | .fiscal | .profesor | .funcionario | .abogado | .notario => true

/-- Art. 122.3: el CGPJ admite a los juristas en sentido abierto. -/
def admiteCGPJ : Profesion → Bool := esJurista

/-- Arts. 159.2 y 122.3: el notario no puede ser del TC y sí del CGPJ. -/
theorem tc_cgpj_profesiones_difieren :
    admiteTC .notario = false ∧ admiteCGPJ .notario = true := ⟨rfl, rfl⟩

/-- Art. 122.3: "todos ellos" puede referirse a los 20 vocales o sólo a los 8
propuestos por las Cámaras. El teorema comprueba que las dos lecturas tienen
alcances distintos; cuál sea el efecto jurídico depende de si los 12 jueces
ya cumplen los quince años, que el texto no dice. -/
theorem todos_ellos_alcance_ambiguo : (8 : Nat) ≠ 20 := by decide

/-- Supuestos de pena de muerte. -/
inductive CasoPena where
  | paz
  | guerra

/-- Art. 15: abolida salvo lo que dispongan las leyes penales militares en
tiempo de guerra. -/
def permite15 : CasoPena → Bool
  | .paz => false
  | .guerra => true

/-- Art. 10.2: un protocolo internacional absoluto no permite la pena en
ningún caso. -/
def permiteProtocoloAbsoluto (_ : CasoPena) : Bool := false

/-- Arts. 15 y 10.2: en tiempo de guerra el primero permite la pena y el
protocolo absoluto no. -/
theorem pena_muerte_conflicto :
    ∃ c : CasoPena, permite15 c = true ∧ permiteProtocoloAbsoluto c = false :=
  ⟨.guerra, rfl, rfl⟩

/-- Reforma de 2026 del art. 69: circunscripciones separadas de Ibiza y
Formentera. -/
def circunscripcionSeparada (nuevaAutorizada transitoriaPospone : Bool) : Bool :=
  nuevaAutorizada && !transitoriaPospone

/-- La reforma de 2026 sí creó las dos circunscripciones, pero su disposición
transitoria pospuso su eficacia: durante el interim no rigen. -/
theorem interim_sin_circunscripcion :
    circunscripcionSeparada true true = false := rfl

/-- El texto en vigor ya no autoriza la circunscripción conjunta de Ibiza y
Formentera. -/
def circunscripcionConjuntaAutorizada : Bool := false

/-- Durante el interim ni rige la separada (pospuesta) ni la conjunta
(derogada). -/
theorem interim_sin_regla :
    circunscripcionSeparada true true = false ∧
    circunscripcionConjuntaAutorizada = false := ⟨rfl, rfl⟩


/-! ## K. Hallazgos del informe que se pueden cerrar en Lean -/

/-- Arts. 14, 53.2 y 168.1: el art. 14 tiene amparo pero no la protección
agravada de la reforma, porque no está en la Sección 1.ª. -/
theorem catorce_amparo_sin_proteccion :
    Derechos.nivel Derechos.vigente 14 = .amparo ∧
    Reforma.protegido Reforma.vigente 14 = false :=
  ⟨by decide, by decide⟩

/-- Art. 115.3: no procede nueva disolución antes de un año, salvo el art.
99.5. -/
def deber115_3 (aniosDesdeAnterior : Nat) (por99 : Bool) : Option Deber :=
  match aniosDesdeAnterior, por99 with
  | 0, false => some .noDisolver
  | _, _ => none

/-- Arts. 168.1 y 115.3: aprobado el principio de revisión en el mismo año de
una disolución anterior (y fuera del supuesto del 99.5), un precepto manda
disolver y el otro no. -/
theorem conflicto_168_115_3 :
    deber168 true = some .disolver ∧ deber115_3 0 false = some .noDisolver :=
  ⟨rfl, rfl⟩

/-- Art. 135.3: el límite de deuda se fija por remisión al TFUE. -/
def limiteDeuda (valorTFUE : Nat) : Nat := valorTFUE

/-- ¿Activa la remisión del art. 135.3 el procedimiento de reforma? -/
def remisionActivaReforma : Bool := false

/-- Art. 135.3: si el valor del TFUE cambia, cambia el límite constitucional y
la remisión no activa el procedimiento de reforma del Título X. -/
theorem limite_cambia_sin_reforma (a b : Nat) (h : a ≠ b) :
    limiteDeuda a ≠ limiteDeuda b ∧ remisionActivaReforma = false :=
  ⟨by simpa [limiteDeuda] using h, rfl⟩

/-- Lectura con prioridad de la DA1: el amparo de los derechos históricos prevalece
sobre la derogación de las leyes que los contenían. -/
def subsisteConPrioridadDA1 (_derogado _amparado : Bool) : Bool := true

/-- Lectura con prioridad de la DD2: la derogación es definitiva. -/
def subsisteConPrioridadDD2 (_derogado _amparado : Bool) : Bool := false

/-- DA1 frente a DD2: cuando ambas concurren, las dos lecturas dan resultados
opuestos y el texto no fija prioridad. -/
theorem fueros_dos_lecturas :
    subsisteConPrioridadDA1 true true ≠ subsisteConPrioridadDD2 true true := by decide

/-- Nombramientos reales (arts. 56.3, 64.1 y las reglas de cada órgano). -/
inductive ActoNombramiento where
  | presidenteGobierno
  | ministros
  | miembrosTC
  | presidenteTC
  | vocalesCGPJ
  | fiscalGeneral

/-- Art. 64.1: refrendante que el texto menciona expresamente para cada
nombramiento. -/
def refrendanteEspecifico : ActoNombramiento → Option String
  | .presidenteGobierno => some "Presidente del Congreso"
  | .ministros => some "Presidente del Gobierno"
  | _ => none

/-- Art. 64.1: regla general de refrendo. -/
def refrendanteGeneral : String := "Presidente del Gobierno o Ministros competentes"

/-- ¿Quién es el ministro competente cuando la propuesta viene del Senado o del
CGPJ? El texto no lo determina. -/
def ministroCompetente : ActoNombramiento → Option String
  | _ => none

/-- Art. 64.1: el nombramiento de los miembros del TC no tiene refrendante
específico. -/
theorem miembros_tc_sin_refrendo_especifico :
    refrendanteEspecifico .miembrosTC = none := rfl

/-- Art. 64.1: tampoco está determinado el ministro competente. -/
theorem ministro_competente_indeterminado :
    ministroCompetente .miembrosTC = none := rfl

/-- Art. 64.1: sí hay una regla general de refrendo, aunque no identifique al
ministro competente en estos nombramientos. -/
theorem regla_general_de_refrendo : refrendanteGeneral ≠ "" := by decide

/-- Art. 168.2: mayoría para "ratificar la decisión" de las Cámaras elegidas. -/
def mayoriaRatificacion168 : Option Mayoria := none

/-- Art. 168.2: el texto no fija esa mayoría. -/
theorem ratificacion_sin_mayoria : mayoriaRatificacion168 = none := rfl

/-- Pasos del art. 168. -/
def pasos168 : List String :=
  ["principio", "disolución", "ratificación", "estudio", "aprobación", "referéndum"]

/-- Pasos que el modelo `Reforma.aprobada168` formaliza. -/
def pasosFormalizados168 : List String := ["principio", "aprobación"]

/-- El modelo no formaliza la ratificación, cuya mayoría el texto no fija. -/
theorem ratificacion_no_formalizada : "ratificación" ∉ pasosFormalizados168 := by decide


/-! ## L. Segunda revisión: hallazgos nuevos -/

/-- Arts. 15, 53, 54, 55 y 168.1: las cláusulas de garantía (53-55) no están
protegidas por el 168, aunque los derechos que garantizan sí. -/
theorem garantias_fuera_de_168 :
    Reforma.protegido Reforma.vigente 15 = true ∧
    Reforma.protegido Reforma.vigente 53 = false ∧
    Reforma.protegido Reforma.vigente 54 = false ∧
    Reforma.protegido Reforma.vigente 55 = false :=
  ⟨by decide, by decide, by decide, by decide⟩

/-- Vía para cambiar la Corona. -/
inductive ViaCorona where
  /-- Art. 57.5: ley orgánica (mayoría absoluta del Congreso, art. 81.2). -/
  | leyOrganica
  /-- Art. 167. -/
  | art167
  /-- Art. 168. -/
  | art168
  deriving Repr, DecidableEq

/-- Art. 57.5: la sucesión se resuelve por ley orgánica. -/
def viaSucesion57_5 : ViaCorona := .leyOrganica

/-- Art. 168.1: el Título II se reforma por el procedimiento agravado. -/
def viaReformaTituloII : ViaCorona := .art168

/-- Arts. 57.5 y 168.1: dos vías distintas para cambiar la Corona. -/
theorem sucesion_vs_reforma : viaSucesion57_5 ≠ viaReformaTituloII := by decide

/-- Art. 167.2: se abre la vía del Congreso si el Senado da mayoría absoluta y
el Congreso dos tercios. -/
abbrev puede167_2 (senado congreso : Votacion) : Prop :=
  senado.cumple Mayoria.absoluta ∧ congreso.cumple Mayoria.dosTercios

/-- Art. 167.2: un Congreso con dos tercios no basta si el Senado no alcanza
mayoría absoluta. -/
theorem senado_bloquea_congreso_dos_tercios :
    ¬ puede167_2 ⟨100, 0, 100⟩ ⟨100, 100, 0⟩ := by decide

/-- El Congreso del ejemplo sí tiene dos tercios. -/
theorem congreso_dos_tercios : (⟨100, 100, 0⟩ : Votacion).dosTercios := by decide

/-- Votos necesarios para tres quintos sobre una base dada. -/
def tresQuintosSobre (base : Nat) : Nat := (3 * base + 4) / 5

/-- Art. 167.1: con 350 miembros y 176 presentes, según la base son 210 o 106
votos. -/
theorem base_de_mayoria_valores :
    tresQuintosSobre 350 = 210 ∧ tresQuintosSobre 176 = 106 := ⟨rfl, rfl⟩

/-- Art. 167.1: las dos bases no coinciden. -/
theorem base_de_mayoria_difiere : tresQuintosSobre 350 ≠ tresQuintosSobre 176 := by
  decide

/-- El preámbulo es anterior al Título preliminar (arts. 1-9): el art. 168.1 no
lo enumera. -/
theorem preambulo_fuera_de_168 : enRangos [(1, 9)] 0 = false := by decide

/-- Art. 59.1: la Regencia por minoría de edad se activa si el Rey es menor. -/
def procede59_1 (reyMenor : Bool) : Bool := reyMenor

/-- Art. 59.2: si el Príncipe heredero es menor, se procede "de la manera
prevista en el apartado anterior". -/
def requiere59_1_por59_2 : Bool := true

/-- Arts. 59.1 y 59.2: el 59.2 remite al 59.1 en un caso en que el Rey no es
menor, y el 59.1 no cubre al heredero menor. -/
theorem remision_59_2_incompleta :
    requiere59_1_por59_2 = true ∧ procede59_1 false = false := ⟨rfl, rfl⟩

/-- Arts. 71.2 y 102.1: un miembro del Gobierno que sea parlamentario está
sometido a la vez a la autorización de su Cámara y a la responsabilidad ante el
Tribunal Supremo. -/
def requiereAutorizacionCamara (esParlamentario : Bool) : Bool := esParlamentario

/-- Art. 102.1: la responsabilidad criminal se exige ante la Sala de lo Penal
del Tribunal Supremo. -/
def exigibleAnteTS (esMiembroGobierno : Bool) : Bool := esMiembroGobierno

/-- Arts. 71.2 y 102.1: ambos procedimientos concurren para un miembro del
Gobierno que sea Senador. -/
theorem doble_procedimiento_71_102 :
    requiereAutorizacionCamara true = true ∧ exigibleAnteTS true = true := ⟨rfl, rfl⟩

/-- No hay regla de prioridad entre ambos. -/
def prioridad71_102 : Option String := none

/-- Arts. 71.2 y 102: el texto no fija prioridad. -/
theorem sin_regla_prioridad : prioridad71_102 = none := rfl

/-- Art. 157.1 c): el Fondo de Compensación es recurso de las Comunidades
Autónomas. -/
def destinatariosFondo157 : List String := ["Comunidades Autónomas"]

/-- Art. 158.2: el Fondo se distribuye entre Comunidades Autónomas y
provincias, en su caso. -/
def destinatariosFondo158 : List String := ["Comunidades Autónomas", "provincias"]

/-- Arts. 157.1 c) y 158.2: las provincias son destinatarias en el segundo y no
en el primero. -/
theorem fondo_destinatarios_difieren :
    "provincias" ∉ destinatariosFondo157 ∧ "provincias" ∈ destinatariosFondo158 := by
  decide

/-- Art. 116.2: número máximo de prórrogas del estado de alarma. -/
def prorrogasAlarmaMaximas : Option Nat := none

/-- Art. 116.3: el estado de excepción se prorroga una sola vez. -/
def prorrogasExcepcionMaximas : Nat := 1

/-- Art. 116.2–3: sin tope de prórrogas, el estado de alarma puede durar más
que el de excepción (15 + 15·n frente a 30 + 30). -/
theorem alarma_puede_superar_excepcion :
    ∃ n : Nat, 15 + 15 * n > 30 + 30 := ⟨4, by decide⟩

/-- Art. 161.2: consecuencia si el Tribunal no ratifica ni levanta la suspensión
en cinco meses. -/
def consecuencia161_2 : Option String := none

/-- Art. 161.2: el texto no fija consecuencia para el silencio del Tribunal. -/
theorem sin_consecuencia_161_2 : consecuencia161_2 = none := rfl

/-- Arts. 168.1 y 115.2: aprobado el principio de revisión con una moción de
censura en trámite, el primero manda disolver y el segundo prohíbe presentar la
propuesta de disolución. Es un solapamiento, no una incompatibilidad directa:
el 115.2 se dirige a la propuesta del Presidente, no a la disolución del 168.1.
-/
theorem solapamiento_168_115_2 :
    deber168 true = some .disolver ∧ deber115 true = some .noDisolver := ⟨rfl, rfl⟩

/-- Elementos que el texto no determina en el procedimiento de reforma. El
refrendo de la disolución del 168.1 tiene la regla general del 64.1 y la
convocatoria del referéndum se atribuye al Rey por el 62.c. -/
structure ElementosSinFijar where
  organoCalificaAlcance : Option String
  consecuenciaReferendumNegativo : Option String

/-- Ninguno de esos dos elementos está fijado. -/
def sinFijar : ElementosSinFijar := ⟨none, none⟩

/-- Arts. 166-169: faltan el órgano que califica el alcance y la consecuencia
del referéndum negativo. -/
theorem elementos_sin_fijar :
    sinFijar.organoCalificaAlcance = none ∧
    sinFijar.consecuenciaReferendumNegativo = none := ⟨rfl, rfl⟩


/-! ## M. Tercera revisión: hallazgos nuevos -/

/-- Art. 161.1 a) y 164.1: las Cortes que aprueban la reforma son las mismas
que se benefician de ella; el texto no atribuye a ningún órgano su control. -/
def organoControlReforma : Option String := none

/-- No hay órgano de control previsto para la reforma. -/
theorem sin_control_de_la_reforma : organoControlReforma = none := rfl

/-- Art. 169 (y 15, 63.3, 116.4): "tiempo de guerra" no está definido. -/
def definicionTiempoDeGuerra : Option String := none

/-- No hay definición de "tiempo de guerra". -/
theorem guerra_sin_definir : definicionTiempoDeGuerra = none := rfl

/-- Tratado internacional sobre derechos (arts. 10.2 y 95.1). -/
structure TratadoDerechos where
  ampliaDerecho : Bool
  contrarioAConstitucion : Bool

/-- Art. 10.2: canon interpretativo de los derechos. -/
def canon102 (t : TratadoDerechos) : Bool := t.ampliaDerecho

/-- Art. 95.1: revisión previa si el tratado es contrario a la Constitución. -/
def revision95 (t : TratadoDerechos) : Bool := t.contrarioAConstitucion

/-- Arts. 10.2 y 95.1: un tratado que amplía un derecho y a la vez se considera
contrario cae en los dos cauces. -/
theorem tratado_canon_vs_revision :
    ∃ t : TratadoDerechos, canon102 t = true ∧ revision95 t = true :=
  ⟨⟨true, true⟩, rfl, rfl⟩

/-- Art. 168.1: las disposiciones adicionales, transitorias, derogatoria y final
no forman parte de ningún Título protegido. -/
def disposicionesProtegidas : Bool := false

/-- Las disposiciones quedan fuera del art. 168. -/
theorem disposiciones_fuera_de_168 : disposicionesProtegidas = false := rfl

/-- Tipos de consorte de la Corona. -/
inductive Consorte where
  | reinaConsorte
  | consorteReina
  | consorteRey
  | reyConsorte
  deriving Repr, DecidableEq

/-- Art. 58: el texto nombra a la Reina consorte y al consorte de la Reina. -/
def nombrado58 : Consorte → Bool
  | .reinaConsorte => true
  | .consorteReina => true
  | _ => false

/-- Art. 58: un consorte varón del Rey no está nombrado. -/
theorem consorte_rey_no_nombrado : nombrado58 .consorteRey = false := rfl

/-- Art. 58: una consorte mujer de una Reina tampoco. -/
theorem rey_consorte_no_nombrado : nombrado58 .reyConsorte = false := rfl

/-- Arts. 59.1 y 60.1: supuestos para los que están escritos (muerte y minoría).
-/
def supuestos59_60 : List String := ["fallecimiento del Rey", "minoría de edad del Rey"]

/-- Art. 57.5: la abdicación es un supuesto distinto. -/
theorem abdicacion_no_prevista : "abdicación" ∉ supuestos59_60 := by decide

/-- Arts. 57.5, 59.1 y 60.1: la abdicación sigue remitida a ley orgánica y no
encaja en los supuestos de Regencia y tutela escritos para la muerte. -/
theorem abdicacion_fuera_de_59_60 :
    "abdicación" ∉ supuestos59_60 ∧ viaSucesion57_5 = .leyOrganica :=
  ⟨by decide, rfl⟩

end CE78.Coherencia
