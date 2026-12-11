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

end CE78.Coherencia
