import CE78.Comun

/-!
# Títulos IV y V. El Gobierno y sus relaciones con las Cortes (arts. 97–116)

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`),
leído con `scripts/texto 97-116`.

- Título IV, «Del Gobierno y de la Administración» (arts. 97–107).
- Título V, «De las relaciones entre el Gobierno y las Cortes Generales»
  (arts. 108–116).

Las reglas viven como datos en `ReglasGobierno`, de modo que una `Enmienda`
pueda cambiarlas; `vigenteGobierno` es el texto en vigor. Los procedimientos
(investidura, acusación, confianza, censura, disolución, estados del art. 116)
son funciones ejecutables sobre esas reglas que reciben la composición de las
Cámaras (`ComposicionCamaras`) y comprueban que cada votación sea de la Cámara
u órgano competente, con sus miembros de derecho y quórum. Los teoremas se
enuncian para cualquier `ReglasGobierno` que cumpla las hipótesis indicadas,
de modo que siguen valiendo tras una enmienda que las conserve.

Las remisiones a la ley, a la ley orgánica y a los Reglamentos de las Cámaras
(arts. 98, 103–107, 111.1, 116.1) se guardan como datos (`remisiones`); las
cifras que fijen esas normas entran como parámetros y no se inventan aquí.

Resultados principales:

- `investidura_resuelta`, `investiduraEn_resuelta`: tras la primera votación
  de investidura, una vez vencido el plazo del art. 99.5 el procedimiento
  siempre está resuelto (investidura o disolución); no hay bloqueo indefinido.
- `primera_votacion_minima`: sobre entradas validadas, el plazo corre desde la
  votación cronológicamente primera.
- `investidura_sin_votacion_pendiente`: laguna literal; el art. 99.5 cuenta el
  plazo desde la primera votación, y sin ella el texto no fija plazo.
- `continuidad_gobierno`: con el art. 101.2 nunca falta Gobierno.
- `censura_con_candidato`, `censura_constructiva`: con candidato obligatorio,
  una censura aprobada deja siempre un Presidente.
- `alternativa_tardia`, `alternativas_admisibles_en_plazo`: el plazo de
  alternativas del art. 113.3 se aplica.
- `disoluciones_separadas`: dos disoluciones a propuesta del Presidente
  distan al menos un año.
- `conflicto_99_5_116_5`: la disolución automática del art. 99.5 puede quedar
  bloqueada por un estado del art. 116 (lectura literal del art. 116.5).
- `excepcion_vigente_acotada`, `alarma_prorroga_autorizada`, `sitio_vigente`:
  duraciones máximas, órganos y autorizaciones del art. 116.
- `responsabilidad_inalterada`: el art. 116.6.
-/

namespace CE78

/-! ## Tiempo

Los plazos de los arts. 99, 113, 115 y 116 se cuentan en horas, días, meses y
años. Se usa un calendario gregoriano explícito para poder contar meses «de
fecha a fecha». -/

/-- Año bisiesto del calendario gregoriano. -/
def esBisiesto (anio : Nat) : Bool :=
  (anio % 4 == 0 && anio % 100 != 0) || anio % 400 == 0

/-- Días del mes `mes` (1–12) del año `anio`. -/
def diasMes (anio mes : Nat) : Nat :=
  match mes with
  | 2 => if esBisiesto anio then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- Instante civil con resolución de una hora. -/
structure Instante where
  anio : Nat
  mes : Nat
  dia : Nat
  hora : Nat := 0
  deriving Repr, DecidableEq

namespace Instante

/-- Instante bien formado. -/
abbrev valido (t : Instante) : Prop :=
  1 ≤ t.mes ∧ t.mes ≤ 12 ∧ 1 ≤ t.dia ∧ t.dia ≤ diasMes t.anio t.mes ∧ t.hora < 24

/-- Orden estricto por fecha (año, mes, día), sin mirar la hora. -/
abbrev ltFecha (a b : Instante) : Prop :=
  a.anio < b.anio ∨ (a.anio = b.anio ∧ (a.mes < b.mes ∨ (a.mes = b.mes ∧ a.dia < b.dia)))

/-- Orden estricto entre instantes: lexicográfico en año, mes, día y hora. -/
abbrev lt (a b : Instante) : Prop :=
  a.ltFecha b ∨ (a.anio = b.anio ∧ a.mes = b.mes ∧ a.dia = b.dia ∧ a.hora < b.hora)

/-- `a` no es posterior a `b`. -/
abbrev le (a b : Instante) : Prop := ¬ b.lt a

/-- Despliega el orden entre instantes y cierra con `omega`. -/
macro "instante_omega" : tactic =>
  `(tactic| (try simp only [CE78.Instante.lt, CE78.Instante.ltFecha, CE78.Instante.le] at *) <;>
    (try dsimp only at *) <;>
    (try simp only [true_and, and_true, true_or, or_true, Nat.lt_irrefl, false_or, or_false,
      false_and, and_false, not_false_eq_true, not_true_eq_false] at *) <;> omega)

theorem lt_trans {a b c : Instante} (h₁ : a.lt b) (h₂ : b.lt c) : a.lt c := by
  instante_omega

theorem le_of_lt {a b : Instante} (h : a.lt b) : a.le b := by
  instante_omega

theorem lt_of_lt_of_le {a b c : Instante} (h₁ : a.lt b) (h₂ : b.le c) : a.lt c := by
  instante_omega

theorem lt_of_le_of_lt {a b c : Instante} (h₁ : a.le b) (h₂ : b.lt c) : a.lt c := by
  instante_omega

theorem le_trans {a b c : Instante} (h₁ : a.le b) (h₂ : b.le c) : a.le c := by
  instante_omega

theorem le_refl (a : Instante) : a.le a := by
  instante_omega

/-- Día siguiente, a la misma hora. -/
def siguienteDia (t : Instante) : Instante :=
  if t.dia < diasMes t.anio t.mes then { t with dia := t.dia + 1 }
  else if t.mes < 12 then { t with mes := t.mes + 1, dia := 1 }
  else { t with anio := t.anio + 1, mes := 1, dia := 1 }

/-- Avanza `n` días naturales, a la misma hora. -/
def avanzarDias : Nat → Instante → Instante
  | 0, t => t
  | n + 1, t => avanzarDias n t.siguienteDia

/-- Suma `n` horas. -/
def sumarHoras (t : Instante) (n : Nat) : Instante :=
  { avanzarDias ((t.hora + n) / 24) t with hora := (t.hora + n) % 24 }

/-- Suma `n` meses de fecha a fecha; si el mes de llegada no tiene el día de
partida, el plazo vence el último día de ese mes.

INTERPRETACIÓN: los plazos por meses y años se computan de fecha a fecha, con
la regla del último día del mes (art. 5.1 del Código Civil, fuera del texto
constitucional). Se rechaza contar el mes como treinta días, que haría
depender el art. 99.5 de una convención ajena a la letra «dos meses». -/
def sumarMeses (t : Instante) (n : Nat) : Instante :=
  let i := t.anio * 12 + (t.mes - 1) + n
  { t with anio := i / 12, mes := i % 12 + 1, dia := min t.dia (diasMes (i / 12) (i % 12 + 1)) }

theorem siguienteDia_hora (t : Instante) : t.siguienteDia.hora = t.hora := by
  unfold siguienteDia; split <;> (try split) <;> rfl

theorem siguienteDia_ltFecha (t : Instante) : t.ltFecha t.siguienteDia := by
  unfold siguienteDia
  split
  · instante_omega
  · split
    · instante_omega
    · instante_omega

theorem avanzarDias_hora (n : Nat) (t : Instante) : (avanzarDias n t).hora = t.hora := by
  induction n generalizing t with
  | zero => rfl
  | succ n ih => simp only [avanzarDias, ih, siguienteDia_hora]

theorem avanzarDias_add (a b : Nat) (t : Instante) :
    avanzarDias (a + b) t = avanzarDias a (avanzarDias b t) := by
  induction b generalizing t with
  | zero => rfl
  | succ b ih =>
    rw [← Nat.add_assoc]
    show avanzarDias (a + b) t.siguienteDia = avanzarDias a (avanzarDias b t.siguienteDia)
    exact ih _

theorem avanzarDias_ltFecha (n : Nat) (t : Instante) (hn : 0 < n) :
    t.ltFecha (avanzarDias n t) := by
  induction n generalizing t with
  | zero => omega
  | succ n ih =>
    simp only [avanzarDias]
    have h₁ := siguienteDia_ltFecha t
    cases n with
    | zero => exact h₁
    | succ m =>
      have h₂ := ih t.siguienteDia (by omega)
      instante_omega

theorem lt_sumarHoras (t : Instante) {n : Nat} (hn : 0 < n) : t.lt (t.sumarHoras n) := by
  unfold sumarHoras
  by_cases hk : (t.hora + n) / 24 = 0
  · rw [hk]
    simp only [avanzarDias]
    instante_omega
  · have h := avanzarDias_ltFecha ((t.hora + n) / 24) t (by omega)
    instante_omega

theorem sumarHoras_mono (t : Instante) {m n : Nat} (hmn : m ≤ n) :
    (t.sumarHoras m).le (t.sumarHoras n) := by
  unfold sumarHoras
  have hk : (t.hora + m) / 24 ≤ (t.hora + n) / 24 := Nat.div_le_div_right (by omega)
  by_cases he : (t.hora + m) / 24 = (t.hora + n) / 24
  · rw [he]
    instante_omega
  · have hd : (t.hora + n) / 24 = ((t.hora + n) / 24 - (t.hora + m) / 24) + (t.hora + m) / 24 := by
      omega
    rw [hd, avanzarDias_add]
    have h := avanzarDias_ltFecha ((t.hora + n) / 24 - (t.hora + m) / 24)
      (avanzarDias ((t.hora + m) / 24) t) (by omega)
    instante_omega

theorem lt_sumarMeses {t : Instante} (hv : 1 ≤ t.mes ∧ t.mes ≤ 12) {n : Nat} (hn : 0 < n) :
    t.lt (t.sumarMeses n) := by
  unfold sumarMeses
  instante_omega

end Instante

/-- Plazo constitucional. -/
inductive Plazo where
  | horas (n : Nat)
  | dias (n : Nat)
  | meses (n : Nat)
  | anios (n : Nat)
  deriving Repr, DecidableEq

namespace Plazo

/-- Instante en que vence el plazo contado desde `t`.

INTERPRETACIÓN: los días son naturales y se cuentan de hora a hora, como
bloques de veinticuatro horas (arts. 113.3, 116.2 y 116.3). Se rechaza contar
días hábiles: el texto no los menciona. -/
def vence : Plazo → Instante → Instante
  | .horas n, t => t.sumarHoras n
  | .dias n, t => t.sumarHoras (24 * n)
  | .meses n, t => t.sumarMeses n
  | .anios n, t => t.sumarMeses (12 * n)

/-- Plazo de duración no nula. -/
def positivo : Plazo → Bool
  | .horas n | .dias n | .meses n | .anios n => 0 < n

/-- Todo plazo positivo vence después de su inicio. -/
theorem lt_vence {t : Instante} (hv : t.valido) {p : Plazo} (hp : p.positivo = true) :
    t.lt (p.vence t) := by
  cases p with
  | horas n => exact Instante.lt_sumarHoras t (by simpa [positivo] using hp)
  | dias n => exact Instante.lt_sumarHoras t (by simp [positivo] at hp; omega)
  | meses n => exact Instante.lt_sumarMeses ⟨hv.1, hv.2.1⟩ (by simpa [positivo] using hp)
  | anios n => exact Instante.lt_sumarMeses ⟨hv.1, hv.2.1⟩ (by simp [positivo] at hp; omega)

end Plazo

private theorem isEmpty_append {α : Type} (a b : List α) :
    (a ++ b).isEmpty = (a.isEmpty && b.isEmpty) := by
  cases a <;> rfl

private theorem isEmpty_ite_nil {α : Type} {c : Prop} [Decidable c] {x : α} :
    (if c then [] else [x]).isEmpty = true ↔ c := by
  by_cases h : c <;> simp [h]

private theorem isEmpty_ite_cons {α : Type} {c : Prop} [Decidable c] {x : α} :
    (if c then [x] else []).isEmpty = true ↔ ¬ c := by
  by_cases h : c <;> simp [h]

/-! ## Mayorías y fracciones como datos -/

/-- Regla de mayoría de una votación, guardada como dato para que una enmienda
pueda cambiarla. -/
inductive Mayoria where
  /-- Más votos favorables que contrarios (arts. 99.3 y 112). -/
  | simple
  /-- Mayoría de los miembros presentes (art. 79.2). -/
  | presentes
  /-- Más de la mitad de los miembros de derecho (arts. 99.3, 102.2, 113.1,
  116.4). -/
  | absoluta
  /-- Al menos `numerador / denominador` de los miembros de derecho. -/
  | fraccion (numerador denominador : Nat)
  deriving Repr, DecidableEq

namespace Mayoria

/-- La votación alcanza la mayoría, sin mirar el quórum. -/
def cumple : Mayoria → Votacion → Bool
  | .simple, v => decide v.mayoriaSimple
  | .presentes, v => decide v.mayoriaPresentes
  | .absoluta, v => decide v.mayoriaAbsoluta
  | .fraccion n d, v => decide (v.alMenosFraccion n d)

/-- Art. 79.1–2 más la mayoría exigida: la votación es válida y la alcanza.

INTERPRETACIÓN: el quórum de asistencia del art. 79.1 rige también para las
votaciones de los Títulos IV y V (investidura, confianza, censura,
autorizaciones del art. 116). Se rechaza la lectura en que las mayorías
especiales desplazan el quórum: el art. 79.2 salva las mayorías, no la
asistencia. -/
def aprueba (m : Mayoria) (v : Votacion) : Bool := decide v.valida && m.cumple v

theorem aprueba_valida {m : Mayoria} {v : Votacion} (h : m.aprueba v = true) : v.valida := by
  simp only [aprueba, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1

theorem aprueba_absoluta {v : Votacion} (h : Mayoria.absoluta.aprueba v = true) :
    v.mayoriaAbsoluta := by
  simp only [aprueba, cumple, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.2

theorem aprueba_simple {v : Votacion} (h : Mayoria.simple.aprueba v = true) :
    v.mayoriaSimple := by
  simp only [aprueba, cumple, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.2

theorem aprueba_presentes {v : Votacion} (h : Mayoria.presentes.aprueba v = true) :
    v.mayoriaPresentes := by
  simp only [aprueba, cumple, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.2


/-- Con votación válida, la mayoría absoluta implica la simple: la segunda
votación de investidura (art. 99.3) nunca es más exigente que la primera. -/
theorem simple_of_absoluta {v : Votacion} (h : Mayoria.absoluta.aprueba v = true) :
    Mayoria.simple.aprueba v = true := by
  simp only [aprueba, cumple, Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨h.1, ?_⟩
  have := h.1; have := h.2; omega

/-- Orden de exigencia entre mayorías: `a.implica b = true` garantiza que toda
votación válida que alcanza `a` alcanza también `b` (`aprueba_of_implica`).

Es una condición suficiente y decidible, no el orden completo: cubre la
igualdad y las cadenas absoluta → presentes → simple, y devuelve `false` para
las fracciones distintas entre sí, cuya comparación no se decide aquí. -/
def implica (a b : Mayoria) : Bool :=
  a == b ||
    match a, b with
    | .absoluta, .simple | .absoluta, .presentes | .presentes, .simple => true
    | _, _ => false

/-- Corrección de `implica`. -/
theorem aprueba_of_implica {a b : Mayoria} (h : a.implica b = true) {v : Votacion}
    (ha : a.aprueba v = true) : b.aprueba v = true := by
  by_cases hab : a = b
  · subst hab; exact ha
  · have hv := aprueba_valida ha
    unfold implica at h
    cases a <;> cases b <;> simp at h hab <;>
      simp only [aprueba, cumple, Bool.and_eq_true, decide_eq_true_eq] at ha ⊢ <;>
      exact ⟨hv, by have := ha.1; have := ha.2; omega⟩

/-- Arts. 79, 99, 102, 112, 113 y 116: la votación pertenece a la Cámara
`camara` de la legislatura `c` (miembros de derecho, quórum, recuento
coherente) y alcanza la mayoría. -/
def aprobadaEn (m : Mayoria) (c : ComposicionCamaras) (camara : Camara) (v : Votacion) : Bool :=
  c.votacionValida camara v && m.aprueba v

end Mayoria

/-- Fracción mínima de los miembros de una Cámara para una iniciativa
(arts. 102.2 y 113.2). -/
structure Fraccion where
  numerador : Nat
  denominador : Nat
  deriving Repr, DecidableEq

/-- `n` miembros alcanzan la fracción `f` de una Cámara de `miembros`.

INTERPRETACIÓN: «al menos la décima parte» y «la cuarta parte» se redondean
hacia arriba: con 350 Diputados hacen falta 35 y 88 firmantes. Se rechaza
redondear hacia abajo, que admitiría iniciativas por debajo de la fracción. -/
def Fraccion.alcanza (f : Fraccion) (n miembros : Nat) : Bool :=
  decide (f.denominador * n ≥ f.numerador * miembros)

/-- Arts. 102.2 y 113.2: los firmantes son Diputados de la legislatura y no se
repiten. Los Diputados se identifican por `0, …, diputados - 1`.

INTERPRETACIÓN: una firma repetida hace defectuosa la iniciativa, no se
descarta en silencio. Se rechaza depurar duplicados, que ocultaría un recuento
de firmantes inflado. -/
def firmantesValidos (diputados : Nat) (firmantes : List Nat) : Bool :=
  firmantes.all (· < diputados) && decide firmantes.Nodup

/-! ## Órganos, cese y estados -/

/-- Órganos que intervienen en los procedimientos de los Títulos IV y V. -/
inductive Organo where
  | gobierno
  | congreso
  | diputacionPermanente
  deriving Repr, DecidableEq

/-- Art. 101.1: causas de cese del Gobierno. -/
inductive CausaCese where
  | eleccionesGenerales
  | perdidaConfianza
  | dimision
  | fallecimiento
  deriving Repr, DecidableEq

/-- Determinaciones que la declaración de un estado o su prórroga deben
contener expresamente (art. 116.2–4). -/
inductive ContenidoEstado where
  | ambitoTerritorial
  | efectos
  | duracion
  | condiciones
  deriving Repr, DecidableEq

/-- Reglas de uno de los estados del art. 116.2–4. -/
structure ReglaEstado where
  /-- Quién propone o decreta la declaración. -/
  proponente : Organo
  /-- Decreto acordado en Consejo de Ministros. -/
  requiereConsejo : Bool
  /-- Votación del Congreso que autoriza (art. 116.3) o declara (art. 116.4);
  `none` si el Gobierno declara solo (art. 116.2). -/
  autorizacion : Option Mayoria
  /-- Duración máxima de la declaración; `none` si el texto no la fija. -/
  diasMaximos : Option Nat
  /-- Art. 116.2: se da cuenta al Congreso, reunido inmediatamente al efecto. -/
  daCuentaAlCongreso : Bool
  /-- Determinaciones expresas de la declaración. -/
  contenido : List ContenidoEstado
  /-- Mayoría para autorizar una prórroga; `none` si no es prorrogable. -/
  prorroga : Option Mayoria
  /-- Quién propone la prórroga. -/
  prorrogaProponente : Organo
  /-- La prórroga se acuerda en Consejo de Ministros. -/
  prorrogaRequiereConsejo : Bool
  /-- Determinaciones expresas de la prórroga. -/
  contenidoProrroga : List ContenidoEstado
  /-- Duración máxima de cada prórroga; `none` si el texto no la fija. -/
  diasMaximosProrroga : Option Nat
  /-- Número máximo de prórrogas; `none` si el texto no lo fija. -/
  prorrogasMaximas : Option Nat
  deriving Repr, DecidableEq

/-- Duración total máxima de un estado: declaración más todas sus prórrogas,
cuando el texto fija cada término. -/
def ReglaEstado.duracionMaxima (e : ReglaEstado) : Option Nat :=
  match e.diasMaximos, e.prorroga, e.diasMaximosProrroga, e.prorrogasMaximas with
  | some a, none, _, _ => some a
  | some a, some _, some b, some k => some (a + k * b)
  | _, _, _, _ => none

/-! ## Tipos auxiliares de los arts. 97, 98, 100 y 103–111 -/

namespace Gobierno

/-- Resultado de un procedimiento cuyas entradas se validan antes de
evaluarlo: o bien la entrada es defectuosa, o bien se obtiene el resultado. -/
inductive Dictamen (ε α : Type) where
  | improcedente (defectos : List ε)
  | admitido (resultado : α)
  deriving Repr, DecidableEq

/-- Art. 97: funciones del Gobierno. -/
inductive Funcion where
  | politicaInterior
  | politicaExterior
  | administracionCivil
  | administracionMilitar
  | defensaEstado
  | funcionEjecutiva
  | potestadReglamentaria
  deriving Repr, DecidableEq

/-- Art. 98.1: cargos del Gobierno. `otroMiembro` son «los demás miembros que
establezca la ley». -/
inductive Cargo where
  | presidente
  | vicepresidente
  | ministro
  | otroMiembro
  deriving Repr, DecidableEq

/-- Miembro del Gobierno. -/
structure Miembro where
  id : Nat
  cargo : Cargo
  deriving Repr, DecidableEq

/-- Art. 98.3: actividades de un miembro del Gobierno. -/
inductive Actividad where
  /-- Funciones representativas propias del mandato parlamentario. -/
  | mandatoParlamentario
  /-- Cualquier otra función representativa. -/
  | otraFuncionRepresentativa
  /-- Función pública que deriva de su cargo. -/
  | funcionPublicaDelCargo
  /-- Función pública que no deriva de su cargo. -/
  | otraFuncionPublica
  | actividadProfesional
  | actividadMercantil
  deriving Repr, DecidableEq

/-- Autoridades que intervienen en el nombramiento y separación (art. 100). -/
inductive Autoridad where
  | rey
  | presidenteGobierno
  | consejoMinistros
  | congreso
  deriving Repr, DecidableEq

/-- Art. 100: nombramiento o separación. -/
inductive Acto where
  | nombramiento
  | separacion
  deriving Repr, DecidableEq

/-- Art. 100: decisión sobre un miembro del Gobierno. -/
structure DecisionMiembro where
  acto : Acto
  cargo : Cargo
  /-- Quién nombra o separa. -/
  decreta : Autoridad
  /-- Quién propone; `none` si no hubo propuesta. -/
  propone : Option Autoridad
  deriving Repr, DecidableEq

/-- Art. 103.1: principios de actuación de la Administración. -/
inductive Principio where
  | eficacia
  | jerarquia
  | descentralizacion
  | desconcentracion
  | coordinacion
  deriving Repr, DecidableEq

/-- Art. 103.3: criterio de acceso a la función pública. `ajeno` es cualquier
criterio distinto del mérito y la capacidad. -/
inductive CriterioAcceso where
  | merito
  | capacidad
  | ajeno
  deriving Repr, DecidableEq

/-- Art. 104.1: misión de las Fuerzas y Cuerpos de seguridad. -/
inductive MisionSeguridad where
  | libreEjercicioDerechos
  | seguridadCiudadana
  deriving Repr, DecidableEq

/-- Art. 105 b): materias que limitan el acceso a archivos y registros. -/
inductive LimiteArchivos where
  | seguridadDefensa
  | averiguacionDelitos
  | intimidad
  deriving Repr, DecidableEq

/-- Art. 106.1: objeto del control de los Tribunales. -/
inductive ObjetoControl where
  | potestadReglamentaria
  | legalidadAdministrativa
  | sometimientoAFines
  deriving Repr, DecidableEq

/-- Art. 106.2: lesión sufrida por un particular. -/
structure Lesion where
  enBienesODerechos : Bool
  fuerzaMayor : Bool
  porFuncionamientoServicios : Bool
  deriving Repr, DecidableEq

/-- Materias que los arts. 98–116 remiten a otra norma. -/
inductive Materia where
  /-- Art. 98.1: los demás miembros del Gobierno. -/
  | otrosMiembrosGobierno
  /-- Art. 98.4: estatuto e incompatibilidades de los miembros del Gobierno. -/
  | estatutoMiembrosGobierno
  /-- Art. 103.2: órganos de la Administración del Estado. -/
  | organosAdministracion
  /-- Art. 103.3: estatuto de los funcionarios. -/
  | estatutoFuncionarios
  /-- Art. 103.3: acceso a la función pública. -/
  | accesoFuncionPublica
  /-- Art. 103.3: sindicación de los funcionarios. -/
  | sindicacionFuncionarios
  /-- Art. 103.3: incompatibilidades de los funcionarios. -/
  | incompatibilidadesFuncionarios
  /-- Art. 103.3: garantías de imparcialidad. -/
  | imparcialidadFuncionarios
  /-- Art. 104.2: funciones y estatutos de las Fuerzas y Cuerpos de seguridad. -/
  | fuerzasSeguridad
  /-- Art. 105 a): audiencia de los ciudadanos. -/
  | audienciaCiudadanos
  /-- Art. 105 b): acceso a archivos y registros. -/
  | accesoArchivos
  /-- Art. 105 c): procedimiento administrativo. -/
  | procedimientoAdministrativo
  /-- Art. 106.2: términos de la indemnización. -/
  | indemnizacionLesiones
  /-- Art. 107: composición y competencia del Consejo de Estado. -/
  | consejoEstado
  /-- Art. 111.1: tiempo mínimo semanal de interpelaciones y preguntas. -/
  | tiempoMinimoControl
  /-- Art. 116.1: estados de alarma, excepción y sitio. -/
  | estadosExcepcionales
  deriving Repr, DecidableEq

/-- Norma a la que se remite una materia. -/
inductive Fuente where
  | ley
  | leyOrganica
  | reglamentosCamaras
  deriving Repr, DecidableEq

/-- Art. 108: objeto de la responsabilidad política o del control. -/
inductive Objeto where
  | gobierno
  | miembro
  deriving Repr, DecidableEq

/-- Arts. 109–110: órgano parlamentario que actúa. -/
inductive OrganoParlamentario where
  | pleno (camara : Camara)
  | comision (camara : Camara)
  deriving Repr, DecidableEq

/-- Art. 109: destinatario de una solicitud de información. -/
inductive Destinatario where
  | gobierno
  | departamento
  | autoridadEstado
  | autoridadAutonomica
  /-- Cualquier otro sujeto, por ejemplo un particular. -/
  | otro
  deriving Repr, DecidableEq

/-- Art. 109: solicitud de información y ayuda. -/
structure SolicitudInformacion where
  solicitante : OrganoParlamentario
  destinatario : Destinatario
  atravesDelPresidente : Bool
  deriving Repr, DecidableEq

/-- Art. 111.1: instrumentos de control. -/
inductive Iniciativa where
  | interpelacion
  | pregunta
  deriving Repr, DecidableEq

end Gobierno

open Gobierno

/-! ## Las reglas como datos -/

/-- Arts. 97, 98 y 100: organización del Gobierno. -/
structure ReglasOrganizacion where
  /-- Art. 97: funciones que dirige o ejerce el Gobierno. -/
  funciones : List Funcion
  /-- Art. 97: la potestad reglamentaria se ejerce «de acuerdo con la
  Constitución y las leyes». -/
  reglamentoSometido : Bool
  /-- Art. 98.1: cargos que todo Gobierno tiene. -/
  cargosNecesarios : List Cargo
  /-- Art. 98.1: cargos «en su caso». -/
  cargosEventuales : List Cargo
  /-- Art. 98.1: cargos que existen solo si la ley los establece. -/
  cargosPorLey : List Cargo
  /-- Art. 98.2: el Presidente dirige y coordina. -/
  presidenteDirige : Bool
  /-- Art. 98.2: competencia y responsabilidad directa de los demás miembros en
  su gestión. -/
  responsabilidadDirecta : Bool
  /-- Art. 98.3: actividades compatibles con la condición de miembro. -/
  actividadesCompatibles : List Actividad
  /-- Art. 100: quién nombra y separa a los demás miembros. -/
  nombraMiembros : Autoridad
  /-- Art. 100: quién los propone. -/
  proponeMiembros : Autoridad
  deriving Repr, DecidableEq

/-- Arts. 103–107: Administración, seguridad, control y Consejo de Estado. -/
structure ReglasAdministracion where
  /-- Art. 103.1: sirve con objetividad los intereses generales. -/
  objetividad : Bool
  /-- Art. 103.1: principios de actuación. -/
  principios : List Principio
  /-- Art. 103.1: sometimiento pleno a la ley y al Derecho. -/
  sometimientoPleno : Bool
  /-- Art. 103.3: criterios admitidos de acceso a la función pública. -/
  criteriosAcceso : List CriterioAcceso
  /-- Art. 104.1: las Fuerzas y Cuerpos de seguridad dependen del Gobierno. -/
  fuerzasBajoGobierno : Bool
  /-- Art. 104.1: misiones de las Fuerzas y Cuerpos de seguridad. -/
  misionesSeguridad : List MisionSeguridad
  /-- Art. 105 b): materias exceptuadas del acceso a archivos. -/
  limitesArchivos : List LimiteArchivos
  /-- Art. 106.1: lo que controlan los Tribunales. -/
  controlJudicial : List ObjetoControl
  /-- Art. 106.2: la fuerza mayor excluye la indemnización. -/
  fuerzaMayorExcluye : Bool
  /-- Art. 107: el Consejo de Estado es el supremo órgano consultivo. -/
  consejoEstadoSupremo : Bool
  deriving Repr, DecidableEq

/-- Arts. 108–111: relaciones entre el Gobierno y las Cortes. -/
structure ReglasRelaciones where
  /-- Art. 108: Cámara ante la que responde el Gobierno. -/
  camaraResponsabilidad : Camara
  /-- Art. 108: la responsabilidad política es solidaria. -/
  responsabilidadSolidaria : Bool
  /-- Art. 109: destinatarios de las solicitudes de información y ayuda. -/
  destinatariosInformacion : List Destinatario
  /-- Art. 109: la solicitud se cursa a través del Presidente de la Cámara. -/
  informacionViaPresidente : Bool
  /-- Art. 110.1: las Cámaras y Comisiones pueden reclamar la presencia. -/
  presenciaReclamable : Bool
  /-- Art. 110.2: acceso a las sesiones y facultad de hacerse oír. -/
  accesoYVoz : Bool
  /-- Art. 110.2: pueden pedir que informen funcionarios de sus
  Departamentos. -/
  informeFuncionarios : Bool
  /-- Art. 111.1: instrumentos de control. -/
  iniciativasControl : List Iniciativa
  /-- Art. 111.1: cada miembro, y no solo el Gobierno, está sometido. -/
  controlIndividual : Bool
  /-- Art. 111.1: los Reglamentos establecen un tiempo mínimo semanal. -/
  tiempoMinimoSemanal : Bool
  /-- Art. 111.2: toda interpelación puede dar lugar a una moción. -/
  mocionTrasInterpelacion : Bool
  deriving Repr, DecidableEq

/-- Reglas del Gobierno y de sus relaciones con las Cortes (arts. 97–116),
como valor enmendable. -/
structure ReglasGobierno where
  /-- Arts. 97, 98 y 100. -/
  organizacion : ReglasOrganizacion
  /-- Arts. 103–107. -/
  administracion : ReglasAdministracion
  /-- Arts. 108–111. -/
  relaciones : ReglasRelaciones
  /-- Remisiones a la ley, a la ley orgánica o a los Reglamentos de las
  Cámaras (arts. 98.1, 98.4, 103.2, 103.3, 104.2, 105, 106.2, 107, 111.1,
  116.1). -/
  remisiones : List (Materia × Fuente)
  /-- Arts. 99, 112, 113 y 114: Cámara que otorga y retira la confianza. -/
  camaraConfianza : Camara
  /-- Art. 99.3: mayoría de la primera votación de investidura. -/
  mayoriaInvestidura : Mayoria
  /-- Art. 99.3: mayoría de la nueva votación. -/
  mayoriaInvestiduraSegunda : Mayoria
  /-- Art. 99.3: horas entre la primera y la segunda votación. -/
  horasSegundaVotacion : Nat
  /-- Art. 99.5: plazo desde la primera votación hasta la disolución. -/
  plazoInvestidura : Plazo
  /-- Art. 101.1: causas de cese del Gobierno. -/
  causasCese : List CausaCese
  /-- Art. 101.2: el Gobierno cesante continúa en funciones. -/
  continuaEnFunciones : Bool
  /-- Art. 102.2: Cámara que promueve y aprueba la acusación. -/
  camaraAcusacion : Camara
  /-- Art. 102.2: fracción de Diputados para la iniciativa de acusación. -/
  iniciativaAcusacion : Fraccion
  /-- Art. 102.2: mayoría del Congreso que aprueba la acusación. -/
  mayoriaAcusacion : Mayoria
  /-- Art. 102.3: la prerrogativa de gracia no se aplica. -/
  graciaExcluida : Bool
  /-- Art. 112: mayoría que otorga la confianza. -/
  mayoriaConfianza : Mayoria
  /-- Art. 112: previa deliberación del Consejo de Ministros. -/
  confianzaRequiereConsejo : Bool
  /-- Art. 113.1: mayoría que adopta la moción de censura. -/
  mayoriaCensura : Mayoria
  /-- Art. 113.2: fracción de Diputados que propone la moción. -/
  firmantesCensura : Fraccion
  /-- Art. 113.2: la moción incluye un candidato a la Presidencia. -/
  censuraRequiereCandidato : Bool
  /-- Art. 113.3: plazo desde la presentación hasta la votación. -/
  esperaCensura : Plazo
  /-- Art. 113.3: plazo para presentar mociones alternativas. -/
  plazoAlternativas : Plazo
  /-- Art. 113.4: los signatarios de una moción rechazada no presentan otra en
  el mismo período de sesiones. -/
  vetoSignatarios : Bool
  /-- Art. 115.1: previa deliberación del Consejo de Ministros. -/
  disolucionRequiereConsejo : Bool
  /-- Art. 115.2: no cabe proponer la disolución con una censura en trámite. -/
  disolucionVetadaPorCensura : Bool
  /-- Art. 115.3: plazo mínimo entre disoluciones. -/
  plazoEntreDisoluciones : Plazo
  /-- Art. 115.3: la disolución del art. 99.5 queda exenta de ese plazo. -/
  automaticaExentaDePlazo : Bool
  /-- Art. 116.2: estado de alarma. -/
  alarma : ReglaEstado
  /-- Art. 116.3: estado de excepción. -/
  excepcion : ReglaEstado
  /-- Art. 116.4: estado de sitio. -/
  sitio : ReglaEstado
  /-- Art. 116.5: no cabe disolver el Congreso con un estado declarado. -/
  disolucionCongresoVetadaEnEstado : Bool
  /-- Art. 116.5: las Cámaras quedan convocadas automáticamente. -/
  convocatoriaAutomatica : Bool
  /-- Art. 116.5: el funcionamiento de las Cámaras y de los demás poderes no se
  interrumpe. -/
  funcionamientoIninterrumpido : Bool
  /-- Art. 116.5, párrafo segundo: órgano que asume las competencias del
  Congreso disuelto o expirado. -/
  sustitutoCongreso : Option Organo
  /-- Art. 116.6: la declaración no modifica el principio de responsabilidad
  del Gobierno y de sus agentes. -/
  responsabilidadInalterada : Bool
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Regla del estado `e` del art. 116. -/
def reglaEstado (r : ReglasGobierno) : EstadoExcepcional → ReglaEstado
  | .alarma => r.alarma
  | .excepcion => r.excepcion
  | .sitio => r.sitio

end ReglasGobierno

/-- Texto en vigor de los arts. 97–116.

INTERPRETACIÓN: la autorización de la prórroga del estado de alarma (art.
116.2) y la del estado de excepción (art. 116.3) se adoptan por la mayoría de
los presentes del art. 79.2, porque el texto no fija mayoría especial. Se
rechaza exigir mayoría absoluta por analogía con el estado de sitio.

INTERPRETACIÓN: la prórroga del estado de alarma no tiene duración ni número
máximo; los quince días limitan solo el decreto del Gobierno. Se rechaza
aplicar los quince días a cada prórroga, que el texto no dice.

INTERPRETACIÓN: la prórroga del estado de alarma la solicita el Gobierno, que
es quien declaró y quien necesita la autorización («sin cuya autorización no
podrá ser prorrogado»). El art. 116.2 no exige para la prórroga acuerdo en
Consejo de Ministros ni determinaciones expresas; se rechaza trasladarle los
requisitos del decreto inicial.

INTERPRETACIÓN: el estado de excepción admite una sola prórroga («por otro
plazo igual»), de hasta treinta días y «con los mismos requisitos»: propuesta
del Gobierno por decreto en Consejo de Ministros, autorización previa y
determinación expresa de efectos, ámbito territorial y duración. Se rechaza la
lectura de prórrogas sucesivas sin límite.

INTERPRETACIÓN: el estado de sitio no tiene duración máxima; el Congreso la
fija (art. 116.4), y una prórroga es una nueva determinación con los mismos
requisitos: mayoría absoluta, propuesta exclusiva del Gobierno y fijación de
ámbito territorial, duración y condiciones. Se rechaza que el sitio sea
improrrogable.

INTERPRETACIÓN: el art. 116.4 no exige acuerdo del Consejo de Ministros para la
propuesta de sitio; se rechaza trasladarle el requisito de los apartados 2 y 3.

INTERPRETACIÓN: el art. 116.2 obliga al decreto de alarma a determinar el
ámbito territorial; la duración la limita el plazo máximo y no se exige como
determinación expresa. Se rechaza exigir al decreto de alarma los efectos y la
duración expresos del apartado 3.

INTERPRETACIÓN: el art. 98.1 compone el Gobierno del Presidente y de los
Ministros; «en su caso» califica solo a los Vicepresidentes. Se rechaza un
Gobierno sin Ministros. -/
def vigenteGobierno : ReglasGobierno where
  organizacion :=
    { funciones := [.politicaInterior, .politicaExterior, .administracionCivil,
        .administracionMilitar, .defensaEstado, .funcionEjecutiva, .potestadReglamentaria]
      reglamentoSometido := true
      cargosNecesarios := [.presidente, .ministro]
      cargosEventuales := [.vicepresidente]
      cargosPorLey := [.otroMiembro]
      presidenteDirige := true
      responsabilidadDirecta := true
      actividadesCompatibles := [.mandatoParlamentario, .funcionPublicaDelCargo]
      nombraMiembros := .rey
      proponeMiembros := .presidenteGobierno }
  administracion :=
    { objetividad := true
      principios := [.eficacia, .jerarquia, .descentralizacion, .desconcentracion, .coordinacion]
      sometimientoPleno := true
      criteriosAcceso := [.merito, .capacidad]
      fuerzasBajoGobierno := true
      misionesSeguridad := [.libreEjercicioDerechos, .seguridadCiudadana]
      limitesArchivos := [.seguridadDefensa, .averiguacionDelitos, .intimidad]
      controlJudicial := [.potestadReglamentaria, .legalidadAdministrativa, .sometimientoAFines]
      fuerzaMayorExcluye := true
      consejoEstadoSupremo := true }
  relaciones :=
    { camaraResponsabilidad := .congreso
      responsabilidadSolidaria := true
      destinatariosInformacion := [.gobierno, .departamento, .autoridadEstado, .autoridadAutonomica]
      informacionViaPresidente := true
      presenciaReclamable := true
      accesoYVoz := true
      informeFuncionarios := true
      iniciativasControl := [.interpelacion, .pregunta]
      controlIndividual := true
      tiempoMinimoSemanal := true
      mocionTrasInterpelacion := true }
  remisiones :=
    [(.otrosMiembrosGobierno, .ley), (.estatutoMiembrosGobierno, .ley),
     (.organosAdministracion, .ley), (.estatutoFuncionarios, .ley),
     (.accesoFuncionPublica, .ley), (.sindicacionFuncionarios, .ley),
     (.incompatibilidadesFuncionarios, .ley), (.imparcialidadFuncionarios, .ley),
     (.fuerzasSeguridad, .leyOrganica), (.audienciaCiudadanos, .ley),
     (.accesoArchivos, .ley), (.procedimientoAdministrativo, .ley),
     (.indemnizacionLesiones, .ley), (.consejoEstado, .leyOrganica),
     (.tiempoMinimoControl, .reglamentosCamaras), (.estadosExcepcionales, .leyOrganica)]
  camaraConfianza := .congreso
  mayoriaInvestidura := .absoluta
  mayoriaInvestiduraSegunda := .simple
  horasSegundaVotacion := 48
  plazoInvestidura := .meses 2
  causasCese := [.eleccionesGenerales, .perdidaConfianza, .dimision, .fallecimiento]
  continuaEnFunciones := true
  camaraAcusacion := .congreso
  iniciativaAcusacion := ⟨1, 4⟩
  mayoriaAcusacion := .absoluta
  graciaExcluida := true
  mayoriaConfianza := .simple
  confianzaRequiereConsejo := true
  mayoriaCensura := .absoluta
  firmantesCensura := ⟨1, 10⟩
  censuraRequiereCandidato := true
  esperaCensura := .dias 5
  plazoAlternativas := .dias 2
  vetoSignatarios := true
  disolucionRequiereConsejo := true
  disolucionVetadaPorCensura := true
  plazoEntreDisoluciones := .anios 1
  automaticaExentaDePlazo := true
  alarma :=
    { proponente := .gobierno, requiereConsejo := true, autorizacion := none,
      diasMaximos := some 15, daCuentaAlCongreso := true, contenido := [.ambitoTerritorial],
      prorroga := some .presentes, prorrogaProponente := .gobierno,
      prorrogaRequiereConsejo := false, contenidoProrroga := [],
      diasMaximosProrroga := none, prorrogasMaximas := none }
  excepcion :=
    { proponente := .gobierno, requiereConsejo := true, autorizacion := some .presentes,
      diasMaximos := some 30, daCuentaAlCongreso := false,
      contenido := [.efectos, .ambitoTerritorial, .duracion],
      prorroga := some .presentes, prorrogaProponente := .gobierno,
      prorrogaRequiereConsejo := true, contenidoProrroga := [.efectos, .ambitoTerritorial, .duracion],
      diasMaximosProrroga := some 30, prorrogasMaximas := some 1 }
  sitio :=
    { proponente := .gobierno, requiereConsejo := false, autorizacion := some .absoluta,
      diasMaximos := none, daCuentaAlCongreso := false,
      contenido := [.ambitoTerritorial, .duracion, .condiciones],
      prorroga := some .absoluta, prorrogaProponente := .gobierno,
      prorrogaRequiereConsejo := false, contenidoProrroga := [.ambitoTerritorial, .duracion, .condiciones],
      diasMaximosProrroga := none, prorrogasMaximas := none }
  disolucionCongresoVetadaEnEstado := true
  convocatoriaAutomatica := true
  funcionamientoIninterrumpido := true
  sustitutoCongreso := some .diputacionPermanente
  responsabilidadInalterada := true

/-! ## Remisiones normativas (arts. 98, 103–107, 111.1, 116.1) -/

namespace ReglasGobierno

/-- Norma a la que la Constitución remite la materia `m`; `none` si no hay
remisión. -/
def fuenteExigida (r : ReglasGobierno) (m : Materia) : Option Fuente :=
  (r.remisiones.find? (·.1 == m)).map (·.2)

/-- La norma `f` puede regular la materia `m`.

INTERPRETACIÓN: una remisión a «la ley» la satisface también una ley orgánica,
que es ley; una remisión a la ley orgánica solo la satisface una ley orgánica;
la remisión a los Reglamentos de las Cámaras solo la satisfacen éstos. Se
rechaza que la remisión a «la ley» excluya la ley orgánica. Sin remisión, el
texto de los arts. 97–116 no reserva la materia. -/
def fuenteSuficiente (r : ReglasGobierno) (m : Materia) (f : Fuente) : Bool :=
  match r.fuenteExigida m, f with
  | none, _ => true
  | some .ley, .ley | some .ley, .leyOrganica => true
  | some .leyOrganica, .leyOrganica => true
  | some .reglamentosCamaras, .reglamentosCamaras => true
  | some _, _ => false

end ReglasGobierno

/-! ## Arts. 97, 98 y 100. Funciones, composición y nombramiento -/

namespace ReglasGobierno

/-- Art. 97: el Gobierno dirige o ejerce la función `f`. -/
def ejerce (r : ReglasGobierno) (f : Funcion) : Bool := r.organizacion.funciones.contains f

/-- Art. 97: un reglamento es válido si se ajusta a la Constitución y a las
leyes. -/
def reglamentoValido (r : ReglasGobierno) (conformeConstitucion conformeLeyes : Bool) : Bool :=
  !r.organizacion.reglamentoSometido || (conformeConstitucion && conformeLeyes)

/-- Art. 98.1: composición válida del Gobierno. `leyEstableceOtros` indica si
la ley ha establecido «demás miembros».

INTERPRETACIÓN: «el Presidente» es uno solo: el Gobierno tiene exactamente un
Presidente (arts. 98.1, 98.2 y 99). Se rechaza una presidencia colegiada.

INTERPRETACIÓN: cada persona ocupa un único puesto en la lista; los
identificadores no se repiten. -/
def composicionValida (r : ReglasGobierno) (miembros : List Miembro)
    (leyEstableceOtros : Bool) : Bool :=
  let o := r.organizacion
  let admitidos := o.cargosNecesarios ++ o.cargosEventuales ++
    (if leyEstableceOtros then o.cargosPorLey else [])
  decide (miembros.map (·.id)).Nodup &&
    (miembros.filter (·.cargo == .presidente)).length == 1 &&
    o.cargosNecesarios.all (fun c => miembros.any (·.cargo == c)) &&
    miembros.all (fun m => admitidos.contains m.cargo)

/-- Art. 98.3: actividades incompatibles de entre las que ejerce un miembro.

INTERPRETACIÓN: el art. 98.3 se aplica a todos los miembros, también al
Presidente; el mandato parlamentario y las funciones públicas derivadas del
cargo son las únicas compatibles. El estatuto detallado es materia de ley (art.
98.4) y queda fuera. -/
def incompatibles (r : ReglasGobierno) (actividades : List Actividad) : List Actividad :=
  actividades.filter (fun a => !r.organizacion.actividadesCompatibles.contains a)

/-- Art. 98.3: el miembro no ejerce actividades incompatibles. -/
def compatible (r : ReglasGobierno) (actividades : List Actividad) : Bool :=
  (r.incompatibles actividades).isEmpty

/-- Art. 100: nombramiento o separación de un miembro distinto del Presidente.

INTERPRETACIÓN: el art. 100 regula «los demás miembros»; el Presidente se
nombra por los arts. 99.3 y 114.2 y no puede nombrarse ni separarse por esta
vía. Se rechaza aplicarlo al Presidente. -/
def decisionMiembroValida (r : ReglasGobierno) (d : DecisionMiembro) : Bool :=
  d.cargo != .presidente && d.decreta == r.organizacion.nombraMiembros &&
    d.propone == some r.organizacion.proponeMiembros

end ReglasGobierno

/-! ## Art. 99. Investidura -/

/-- Una propuesta de candidato sometida a votación (art. 99.2–3).

`segunda` es `none` mientras no se ha celebrado la nueva votación. -/
structure Intento where
  candidato : Nat
  primeraVotacion : Instante
  primera : Votacion
  segunda : Option Votacion := none
  deriving Repr

/-- Estado del procedimiento de investidura. -/
inductive ResultadoInvestidura where
  /-- Art. 99.3: el candidato obtiene la confianza en el instante indicado. -/
  | investido (candidato : Nat) (cuando : Instante)
  /-- Art. 99.5: el Rey disuelve ambas Cámaras en el instante indicado. -/
  | disolucion (cuando : Instante)
  /-- En curso; `vence` es el instante de la disolución del art. 99.5, o
  `none` si aún no hubo primera votación. -/
  | pendiente (vence : Option Instante)
  deriving Repr, DecidableEq

/-- El procedimiento terminó: hay investidura o disolución. -/
def ResultadoInvestidura.resuelto : ResultadoInvestidura → Bool
  | .pendiente _ => false
  | _ => true

/-- Instante de la segunda votación de un intento (art. 99.3).

INTERPRETACIÓN: «cuarenta y ocho horas después de la anterior» fija el
instante de la nueva votación, no un mínimo. Se rechaza la lectura «al menos
cuarenta y ocho horas después». -/
def ReglasGobierno.segundaVotacion (r : ReglasGobierno) (i : Intento) : Instante :=
  i.primeraVotacion.sumarHoras r.horasSegundaVotacion

/-- Art. 99.3–5: resuelve los intentos, en orden, frente al instante límite.

INTERPRETACIÓN: una votación celebrada en el instante límite o después no
cuenta: el plazo ya ha «transcurrido». Se rechaza que el plazo se agote al
final del día de vencimiento.

INTERPRETACIÓN: tras una primera votación fallida, la siguiente propuesta solo
cabe «efectuadas las citadas votaciones» (art. 99.4). Si la segunda votación
caería en el límite o después, ya no cabe investidura; la disolución se
produce al llegar el límite y, hasta entonces, el procedimiento sigue
pendiente. Se rechaza anotar la disolución antes de que el plazo transcurra, y
se rechaza que otra propuesta pueda adelantarse a la segunda votación. -/
def ReglasGobierno.resolverInvestidura (r : ReglasGobierno) (limite ahora : Instante) :
    List Intento → ResultadoInvestidura
  | [] => if limite.le ahora then .disolucion limite else .pendiente (some limite)
  | i :: is =>
    if limite.le i.primeraVotacion then .disolucion limite
    else if r.mayoriaInvestidura.aprueba i.primera then .investido i.candidato i.primeraVotacion
    else if limite.le (r.segundaVotacion i) then
      (if limite.le ahora then .disolucion limite else .pendiente (some limite))
    else match i.segunda with
      | none => if limite.le ahora then .disolucion limite else .pendiente (some limite)
      | some v =>
        if r.mayoriaInvestiduraSegunda.aprueba v then .investido i.candidato (r.segundaVotacion i)
        else r.resolverInvestidura limite ahora is

/-- Art. 99: estado de la investidura en el instante `ahora`, dados los
intentos en orden cronológico. Supone la entrada ya validada; el punto de
entrada con validación es `investiduraEn`.

INTERPRETACIÓN: el plazo de dos meses se cuenta «a partir de la primera
votación de investidura» de la legislatura, no de cada candidato. Se rechaza
reiniciarlo con cada propuesta, que permitiría prolongar el procedimiento sin
límite. -/
def ReglasGobierno.investidura (r : ReglasGobierno) (ahora : Instante) :
    List Intento → ResultadoInvestidura
  | [] => .pendiente none
  | i :: is => r.resolverInvestidura (r.plazoInvestidura.vence i.primeraVotacion) ahora (i :: is)

/-- Art. 99.4: cada propuesta se vota después de concluir la anterior. -/
def ReglasGobierno.cronologicos (r : ReglasGobierno) : List Intento → Bool
  | [] | [_] => true
  | i :: j :: is => decide ((r.segundaVotacion i).lt j.primeraVotacion) && r.cronologicos (j :: is)

/-- Art. 99: defectos de la lista de intentos que impiden evaluarla. -/
inductive DefectoInvestidura where
  /-- Una votación no es del Congreso de la legislatura (miembros de derecho),
  carece de quórum o tiene un recuento incoherente (arts. 79 y 99.3). -/
  | votacionIndebida
  /-- Un instante no es una fecha y hora del calendario. -/
  | instanteInvalido
  /-- Los intentos no están en orden cronológico (art. 99.4). -/
  | desordenados
  /-- Una votación es posterior al instante de evaluación. -/
  | votacionFutura
  /-- Un intento seguido de otro carece de su segunda votación (art. 99.4). -/
  | segundaVotacionOmitida
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Las votaciones de un intento pertenecen a la Cámara de la confianza. -/
def votacionesValidas (r : ReglasGobierno) (c : ComposicionCamaras) (i : Intento) : Bool :=
  c.votacionValida r.camaraConfianza i.primera &&
    match i.segunda with
    | some v => c.votacionValida r.camaraConfianza v
    | none => true

/-- Alguna votación del intento es posterior a `ahora`. -/
def intentoFuturo (r : ReglasGobierno) (ahora : Instante) (i : Intento) : Bool :=
  decide (ahora.lt i.primeraVotacion) || (i.segunda.isSome && decide (ahora.lt (r.segundaVotacion i)))

/-- Art. 99: defectos de la entrada del procedimiento de investidura. -/
def defectosInvestidura (r : ReglasGobierno) (c : ComposicionCamaras) (ahora : Instante)
    (is : List Intento) : List DefectoInvestidura :=
  (if is.all (r.votacionesValidas c) then [] else [.votacionIndebida]) ++
  (if is.all (fun i => decide i.primeraVotacion.valido) then [] else [.instanteInvalido]) ++
  (if r.cronologicos is then [] else [.desordenados]) ++
  (if is.any (r.intentoFuturo ahora) then [.votacionFutura] else []) ++
  (if is.dropLast.any (·.segunda.isNone) then [.segundaVotacionOmitida] else [])

/-- Art. 99: investidura en la legislatura `c`, en el instante `ahora`. Rechaza
votaciones ajenas al Congreso de la legislatura, intentos desordenados o
futuros e intentos intermedios incompletos; sobre una entrada válida, el
plazo del art. 99.5 se cuenta desde la primera votación cronológica
(`primera_votacion_minima`). -/
def investiduraEn (r : ReglasGobierno) (c : ComposicionCamaras) (ahora : Instante)
    (is : List Intento) : Dictamen DefectoInvestidura ResultadoInvestidura :=
  let ds := r.defectosInvestidura c ahora is
  if ds.isEmpty then .admitido (r.investidura ahora is) else .improcedente ds

/-- Una vez alcanzado el límite, el procedimiento está resuelto. -/
theorem resolver_resuelto (r : ReglasGobierno) {limite ahora : Instante}
    (h : limite.le ahora) (is : List Intento) :
    (r.resolverInvestidura limite ahora is).resuelto = true := by
  induction is with
  | nil =>
    unfold resolverInvestidura
    split
    · rfl
    · exact absurd h ‹_›
  | cons i is ih =>
    unfold resolverInvestidura
    repeat' split
    all_goals first | rfl | exact ih | exact absurd h ‹_›

/-- **Sin bloqueo indefinido (art. 99.5).** Celebrada la primera votación, al
vencer el plazo el procedimiento siempre ha terminado en investidura o en
disolución, sean cuales sean las votaciones. -/
theorem investidura_resuelta (r : ReglasGobierno) (i : Intento) (is : List Intento)
    {ahora : Instante} (h : (r.plazoInvestidura.vence i.primeraVotacion).le ahora) :
    (r.investidura ahora (i :: is)).resuelto = true :=
  r.resolver_resuelto h (i :: is)

/-- **Laguna literal.** El art. 99.5 cuenta el plazo desde la primera votación:
sin votación no hay plazo, y el procedimiento sigue pendiente sin límite. -/
theorem investidura_sin_votacion_pendiente (r : ReglasGobierno) (ahora : Instante) :
    r.investidura ahora [] = .pendiente none := rfl

/-- La disolución del art. 99.5 se produce exactamente en el límite, y solo
cuando el límite ha llegado. -/
theorem resolver_disolucion_limite (r : ReglasGobierno) {limite ahora t : Instante}
    (is : List Intento) (h : r.resolverInvestidura limite ahora is = .disolucion t) :
    t = limite := by
  induction is with
  | nil =>
    simp only [resolverInvestidura] at h
    split at h
    · cases h; rfl
    · cases h
  | cons i is ih =>
    unfold resolverInvestidura at h
    repeat' split at h
    all_goals first | (cases h; done) | (cases h; rfl) | exact ih h

/-- Toda investidura se produce antes del límite del art. 99.5. -/
theorem resolver_investido_antes (r : ReglasGobierno) {limite ahora t : Instante} {c : Nat}
    (is : List Intento) (h : r.resolverInvestidura limite ahora is = .investido c t) :
    t.lt limite := by
  induction is with
  | nil =>
    simp only [resolverInvestidura] at h
    split at h <;> cases h
  | cons i is ih =>
    unfold resolverInvestidura at h
    split at h
    · cases h
    · rename_i h₁
      split at h
      · cases h; instante_omega
      · split at h
        · split at h <;> cases h
        · rename_i h₃
          split at h
          · split at h <;> cases h
          · split at h
            · cases h; instante_omega
            · exact ih h

/-- Quien resulta investido obtuvo la mayoría exigida en una de las dos
votaciones de su propuesta (art. 99.3). -/
theorem resolver_investido_mayoria (r : ReglasGobierno) {limite ahora t : Instante} {c : Nat}
    (is : List Intento) (h : r.resolverInvestidura limite ahora is = .investido c t) :
    ∃ i ∈ is, i.candidato = c ∧
      (r.mayoriaInvestidura.aprueba i.primera = true ∨
        ∃ v, i.segunda = some v ∧ r.mayoriaInvestiduraSegunda.aprueba v = true) := by
  induction is with
  | nil =>
    simp only [resolverInvestidura] at h
    split at h <;> cases h
  | cons i is ih =>
    unfold resolverInvestidura at h
    split at h
    · cases h
    · split at h
      · rename_i ha; cases h
        exact ⟨i, List.mem_cons_self, rfl, Or.inl ha⟩
      · split at h
        · split at h <;> cases h
        · split at h
          · split at h <;> cases h
          · rename_i v hv
            split at h
            · rename_i ha; cases h
              exact ⟨i, List.mem_cons_self, rfl, Or.inr ⟨v, hv, ha⟩⟩
            · obtain ⟨j, hj, hc, hm⟩ := ih h
              exact ⟨j, List.mem_cons_of_mem _ hj, hc, hm⟩

/-- Con un plazo positivo, una investidura en la primera votación del primer
candidato siempre llega a tiempo: el plazo nunca impide la primera votación. -/
theorem investidura_primera_a_tiempo (r : ReglasGobierno) (hp : r.plazoInvestidura.positivo = true)
    (i : Intento) (is : List Intento) (hv : i.primeraVotacion.valido)
    (ha : r.mayoriaInvestidura.aprueba i.primera = true) (ahora : Instante) :
    r.investidura ahora (i :: is) = .investido i.candidato i.primeraVotacion := by
  have hlt := Plazo.lt_vence hv hp
  have hn : ¬ (r.plazoInvestidura.vence i.primeraVotacion).le i.primeraVotacion := by
    instante_omega
  simp [investidura, resolverInvestidura, hn, ha]

theorem sumarHoras_cero (t : Instante) (h : t.hora < 24) : t.sumarHoras 0 = t := by
  simp only [Instante.sumarHoras, Nat.add_zero, Nat.div_eq_of_lt h, Nat.mod_eq_of_lt h,
    Instante.avanzarDias]

/-- La segunda votación no precede a la primera. -/
theorem primera_le_segunda (r : ReglasGobierno) (i : Intento) (h : i.primeraVotacion.hora < 24) :
    i.primeraVotacion.le (r.segundaVotacion i) := by
  have := Instante.sumarHoras_mono i.primeraVotacion (Nat.zero_le r.horasSegundaVotacion)
  rwa [sumarHoras_cero _ h] at this

/-- **Primera votación cronológica.** En una lista ordenada (art. 99.4) de
instantes válidos, la cabeza contiene la primera votación de investidura: el
plazo del art. 99.5 que calcula `investidura` corre desde la votación más
temprana. -/
theorem primera_votacion_minima (r : ReglasGobierno) :
    ∀ (i : Intento) (is : List Intento), (i :: is).all (fun j => decide j.primeraVotacion.valido) = true →
      r.cronologicos (i :: is) = true → ∀ j ∈ i :: is, i.primeraVotacion.le j.primeraVotacion := by
  intro i is
  induction is generalizing i with
  | nil =>
    intro _ _ j hj
    simp only [List.mem_singleton] at hj
    subst hj; exact Instante.le_refl _
  | cons k ks ih =>
    intro hv hc j hj
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hv
    simp only [cronologicos, Bool.and_eq_true, decide_eq_true_eq] at hc
    have hk := ih k (by simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq]; exact hv.2) hc.2
    have hik : i.primeraVotacion.le k.primeraVotacion :=
      Instante.le_of_lt (Instante.lt_of_le_of_lt (r.primera_le_segunda i hv.1.2.2.2.2) hc.1)
    cases hj with
    | head => exact Instante.le_refl _
    | tail _ hj => exact Instante.le_trans hik (hk j hj)

/-- **Terminación sobre entradas válidas.** Con entrada válida, vencido el plazo
desde la primera votación, `investiduraEn` admite la entrada y el
procedimiento está resuelto. -/
theorem investiduraEn_resuelta (r : ReglasGobierno) (c : ComposicionCamaras) (i : Intento)
    (is : List Intento) {ahora : Instante}
    (hd : (r.defectosInvestidura c ahora (i :: is)).isEmpty = true)
    (h : (r.plazoInvestidura.vence i.primeraVotacion).le ahora) :
    ∃ res, r.investiduraEn c ahora (i :: is) = .admitido res ∧ res.resuelto = true :=
  ⟨_, by simp only [investiduraEn, hd, ite_true], r.investidura_resuelta i is h⟩

/-- **Regresión: orden.** Intentos desordenados no se evalúan. -/
theorem investiduraEn_desordenados (r : ReglasGobierno) (c : ComposicionCamaras)
    (ahora : Instante) {is : List Intento} (h : r.cronologicos is = false) :
    ∃ ds, r.investiduraEn c ahora is = .improcedente ds ∧ DefectoInvestidura.desordenados ∈ ds := by
  refine ⟨r.defectosInvestidura c ahora is, ?_, ?_⟩
  · have : (r.defectosInvestidura c ahora is).isEmpty = false := by
      simp [defectosInvestidura, h, isEmpty_append]
    simp [investiduraEn, this]
  · simp [defectosInvestidura, h]

/-- **Regresión: Cámara.** Una votación que no es del Congreso de la
legislatura impide evaluar la investidura. -/
theorem investiduraEn_votacion_indebida (r : ReglasGobierno) (c : ComposicionCamaras)
    (ahora : Instante) {is : List Intento} {i : Intento} (hi : i ∈ is)
    (h : c.votacionValida r.camaraConfianza i.primera = false) :
    ∃ ds, r.investiduraEn c ahora is = .improcedente ds ∧
      DefectoInvestidura.votacionIndebida ∈ ds := by
  have hall : is.all (r.votacionesValidas c) = false := by
    rw [Bool.eq_false_iff]
    intro ha
    rw [List.all_eq_true] at ha
    have := ha i hi
    simp [votacionesValidas, h] at this
  refine ⟨r.defectosInvestidura c ahora is, ?_, ?_⟩
  · have : (r.defectosInvestidura c ahora is).isEmpty = false := by
      simp [defectosInvestidura, hall]
    simp [investiduraEn, this]
  · simp [defectosInvestidura, hall]

end ReglasGobierno

/-! ## Arts. 101, 114. Cese y continuidad del Gobierno -/

/-- Situación del Gobierno. -/
inductive SituacionGobierno where
  /-- Gobierno en plenitud presidido por `presidente`. -/
  | pleno (presidente : Nat)
  /-- Art. 101.2: Gobierno cesante en funciones. -/
  | enFunciones (presidente : Nat)
  /-- Sin Gobierno. -/
  | vacante
  deriving Repr, DecidableEq

/-- Hechos que cambian la situación del Gobierno. -/
inductive EventoGobierno where
  | cese (causa : CausaCese)
  /-- Toma de posesión del Gobierno de un nuevo Presidente (arts. 99.3,
  100, 114.2). -/
  | tomaPosesion (presidente : Nat)
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Art. 101: efecto de un hecho sobre la situación del Gobierno.

INTERPRETACIÓN: un nuevo cese de un Gobierno ya en funciones (por ejemplo, el
fallecimiento de su Presidente) no lo deja vacante: sigue en funciones «hasta
la toma de posesión del nuevo Gobierno» (art. 101.2). Quién lo preside es
materia de ley y queda fuera. Se rechaza que el Gobierno en funciones
desaparezca. -/
def transicion (r : ReglasGobierno) : SituacionGobierno → EventoGobierno → SituacionGobierno
  | _, .tomaPosesion p => .pleno p
  | .pleno p, .cese c =>
    if c ∈ r.causasCese then (if r.continuaEnFunciones then .enFunciones p else .vacante)
    else .pleno p
  | s, .cese _ => s

/-- Situación tras una sucesión de hechos. -/
def tras (r : ReglasGobierno) (s : SituacionGobierno) (es : List EventoGobierno) :
    SituacionGobierno :=
  es.foldl r.transicion s

/-- **Continuidad (art. 101.2).** Si el Gobierno cesante continúa en funciones,
ninguna sucesión de hechos deja al Estado sin Gobierno. -/
theorem continuidad_gobierno (r : ReglasGobierno) (hr : r.continuaEnFunciones = true)
    (s : SituacionGobierno) (hs : s ≠ .vacante) (es : List EventoGobierno) :
    r.tras s es ≠ .vacante := by
  induction es generalizing s with
  | nil => exact hs
  | cons e es ih =>
    apply ih
    cases e with
    | tomaPosesion p => simp [transicion]
    | cese c =>
      cases s with
      | pleno p =>
        simp only [transicion, hr]
        split <;> simp
      | enFunciones p => simp [transicion]
      | vacante => exact absurd rfl hs

end ReglasGobierno

/-! ## Art. 102. Responsabilidad criminal -/

/-- Delitos a efectos del art. 102.2. -/
inductive TipoDelito where
  | traicion
  | contraSeguridadEstado
  | otro
  deriving Repr, DecidableEq

/-- Acusación contra el Presidente o un miembro del Gobierno (art. 102.1). -/
structure Acusacion where
  delito : TipoDelito
  enEjercicioDeFunciones : Bool
  deriving Repr, DecidableEq

/-- Art. 102.2: la acusación exige iniciativa y aprobación del Congreso.

INTERPRETACIÓN: «en el ejercicio de sus funciones» califica tanto la traición
como los delitos contra la seguridad del Estado. Se rechaza la lectura que lo
aplica solo a los segundos. -/
def Acusacion.cualificada (a : Acusacion) : Bool :=
  a.enEjercicioDeFunciones && (a.delito == .traicion || a.delito == .contraSeguridadEstado)

/-- Art. 102.2: defectos de una acusación cualificada. -/
inductive DefectoAcusacion where
  /-- Promotores que no son Diputados de la legislatura o repetidos. -/
  | promotoresIndebidos
  /-- No alcanzan la cuarta parte de los miembros del Congreso. -/
  | iniciativaInsuficiente
  /-- Falta la votación de aprobación. -/
  | sinAprobacion
  /-- La votación no es del Congreso de la legislatura o carece de quórum. -/
  | votacionIndebida
  /-- La votación no alcanza la mayoría absoluta. -/
  | mayoriaInsuficiente
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Art. 102.1–2: defectos de una acusación. `promotores` identifica a los
Diputados que la promueven y `aprobacion` es la votación del Congreso. -/
def defectosAcusacion (r : ReglasGobierno) (c : ComposicionCamaras) (a : Acusacion)
    (promotores : List Nat) (aprobacion : Option Votacion) : List DefectoAcusacion :=
  if a.cualificada then
    let n := c.miembros r.camaraAcusacion
    (if firmantesValidos n promotores then [] else [.promotoresIndebidos]) ++
    (if r.iniciativaAcusacion.alcanza promotores.length n then [] else [.iniciativaInsuficiente]) ++
    (match aprobacion with
      | none => [.sinAprobacion]
      | some v =>
        (if c.votacionValida r.camaraAcusacion v then [] else [.votacionIndebida]) ++
        (if r.mayoriaAcusacion.aprueba v then [] else [.mayoriaInsuficiente]))
  else []

/-- Art. 102.1–2: la acusación puede plantearse ante la Sala de lo Penal del
Tribunal Supremo. -/
def acusacionProcede (r : ReglasGobierno) (c : ComposicionCamaras) (a : Acusacion)
    (promotores : List Nat) (aprobacion : Option Votacion) : Bool :=
  (r.defectosAcusacion c a promotores aprobacion).isEmpty

/-- Art. 102.3: ¿cabe la prerrogativa de gracia? -/
def graciaAplicable (r : ReglasGobierno) : Bool := !r.graciaExcluida

end ReglasGobierno

theorem acusacion_cualificada_vigente {c : ComposicionCamaras} {a : Acusacion} {ps : List Nat}
    {v : Votacion} (hq : a.cualificada = true)
    (h : vigenteGobierno.acusacionProcede c a ps (some v) = true) :
    4 * ps.length ≥ c.diputados ∧ ps.Nodup ∧ (∀ p ∈ ps, p < c.diputados) ∧
      v.miembros = c.diputados ∧ v.mayoriaAbsoluta := by
  simp only [ReglasGobierno.acusacionProcede, ReglasGobierno.defectosAcusacion, hq, ite_true,
    isEmpty_append, Bool.and_eq_true, isEmpty_ite_nil] at h
  obtain ⟨⟨h₁, h₂⟩, h₃, h₄⟩ := h
  simp only [firmantesValidos, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h₁
  simp only [vigenteGobierno, ComposicionCamaras.miembros] at h₁
  simp [vigenteGobierno, ComposicionCamaras.miembros, Fraccion.alcanza] at h₂
  simp only [ComposicionCamaras.votacionValida, vigenteGobierno, ComposicionCamaras.miembros,
    Bool.and_eq_true, beq_iff_eq] at h₃
  refine ⟨by omega, h₁.2, h₁.1, h₃.1.1.2, Mayoria.aprueba_absoluta h₄⟩

theorem gracia_excluida_vigente : vigenteGobierno.graciaAplicable = false := rfl

/-! ## Arts. 103–107. Administración, seguridad, control judicial y Consejo de Estado -/

namespace ReglasGobierno

/-- Art. 103.1: una actuación administrativa es conforme si es objetiva, se
somete a la ley y al Derecho y respeta todos los principios. -/
def actuacionConforme (r : ReglasGobierno) (principiosRespetados : List Principio)
    (objetiva sometida : Bool) : Bool :=
  let a := r.administracion
  a.principios.all (principiosRespetados.contains ·) &&
    (!a.objetividad || objetiva) && (!a.sometimientoPleno || sometida)

/-- Art. 103.3: un sistema de acceso a la función pública es conforme si solo
usa criterios admitidos.

INTERPRETACIÓN: «de acuerdo con los principios de mérito y capacidad» excluye
cualquier otro criterio de selección; la ley regula el resto (art. 103.3). Se
rechaza que mérito y capacidad sean solo dos criterios entre otros. -/
def accesoConforme (r : ReglasGobierno) (criterios : List CriterioAcceso) : Bool :=
  criterios.all (r.administracion.criteriosAcceso.contains ·)

/-- Art. 104.1: misión propia de las Fuerzas y Cuerpos de seguridad. -/
def misionSeguridad (r : ReglasGobierno) (m : MisionSeguridad) : Bool :=
  r.administracion.misionesSeguridad.contains m

/-- Art. 105 b): el acceso a archivos y registros queda garantizado si el
documento no afecta a ninguna materia exceptuada.

INTERPRETACIÓN: las salvedades excluyen la garantía constitucional del acceso,
no prohíben que la ley lo conceda. Se rechaza leerlas como prohibición. -/
def accesoArchivosGarantizado (r : ReglasGobierno) (afecta : List LimiteArchivos) : Bool :=
  !afecta.any (r.administracion.limitesArchivos.contains ·)

/-- Art. 106.1: los Tribunales controlan el objeto `o`. -/
def controlJudicial (r : ReglasGobierno) (o : ObjetoControl) : Bool :=
  r.administracion.controlJudicial.contains o

/-- Art. 106.2: la lesión da derecho a indemnización. Sus términos los fija la
ley (`Materia.indemnizacionLesiones`).

INTERPRETACIÓN: «funcionamiento de los servicios públicos» abarca el normal y
el anormal; no se exige culpa. Se rechaza limitarlo al funcionamiento
anormal. -/
def indemnizable (r : ReglasGobierno) (l : Lesion) : Bool :=
  l.enBienesODerechos && l.porFuncionamientoServicios &&
    !(r.administracion.fuerzaMayorExcluye && l.fuerzaMayor)

end ReglasGobierno

/-! ## Arts. 108–111. Responsabilidad, información, presencia y control -/

namespace ReglasGobierno

/-- Art. 108: la responsabilidad política del objeto `o` es exigible ante
`camara`.

INTERPRETACIÓN: «solidariamente» hace que la responsabilidad política ante el
Congreso recaiga en el Gobierno como órgano; no cabe exigirla a un miembro por
separado. La responsabilidad directa en su gestión del art. 98.2 es otra cosa.
Se rechaza la censura individual de un Ministro. -/
def responsabilidadExigible (r : ReglasGobierno) (camara : Camara) (o : Objeto) : Bool :=
  camara == r.relaciones.camaraResponsabilidad &&
    (o == .gobierno || !r.relaciones.responsabilidadSolidaria)

/-- Art. 109: solicitud de información y ayuda válida. -/
def solicitudInformacionValida (r : ReglasGobierno) (s : SolicitudInformacion) : Bool :=
  (!r.relaciones.informacionViaPresidente || s.atravesDelPresidente) &&
    r.relaciones.destinatariosInformacion.contains s.destinatario

/-- Art. 110.1: el órgano puede reclamar la presencia de un miembro. -/
def presenciaExigible (r : ReglasGobierno) (_o : OrganoParlamentario) (_m : Miembro) : Bool :=
  r.relaciones.presenciaReclamable

/-- Art. 110.2: el miembro tiene acceso a las sesiones del órgano y la facultad
de hacerse oír.

INTERPRETACIÓN: el acceso no depende de que el miembro sea parlamentario ni de
la Cámara a la que pertenezca. Se rechaza limitarlo a los miembros que tengan
escaño en la Cámara. -/
def accesoSesion (r : ReglasGobierno) (_o : OrganoParlamentario) (_m : Miembro) : Bool :=
  r.relaciones.accesoYVoz

/-- Art. 110.2: el miembro puede pedir que informe un funcionario de su
Departamento. -/
def informeFuncionarioSolicitable (r : ReglasGobierno) (_m : Miembro) : Bool :=
  r.relaciones.informeFuncionarios

/-- Art. 111.1: el objeto `o` está sometido al instrumento `k`. -/
def sometidoAControl (r : ReglasGobierno) (k : Iniciativa) (o : Objeto) : Bool :=
  r.relaciones.iniciativasControl.contains k && (o == .gobierno || r.relaciones.controlIndividual)

/-- Art. 111.1: una semana cumple el tiempo mínimo. El mínimo lo fijan los
Reglamentos de las Cámaras (`Materia.tiempoMinimoControl`) y entra como dato
`minimoReglamento`, en la unidad que el Reglamento use; `none` si el
Reglamento no lo ha fijado.

INTERPRETACIÓN: el Reglamento debe fijar un mínimo positivo; un mínimo nulo
vaciaría el mandato. Se rechaza dar por cumplido el art. 111.1 sin mínimo o con
mínimo cero. -/
def semanaConforme (r : ReglasGobierno) (minimoReglamento : Option Nat) (dedicado : Nat) : Bool :=
  !r.relaciones.tiempoMinimoSemanal ||
    match minimoReglamento with
    | some k => 0 < k && k ≤ dedicado
    | none => false

/-- Art. 111.2: el instrumento `k` puede dar lugar a una moción en la que la
Cámara manifieste su posición. -/
def admiteMocion (r : ReglasGobierno) (k : Iniciativa) : Bool :=
  k == .interpelacion && r.relaciones.mocionTrasInterpelacion

/-- Art. 111.2: efectos de la moción consecutiva a una interpelación sobre el
Gobierno.

INTERPRETACIÓN: la moción manifiesta la posición de la Cámara y no es una
moción de censura: no produce el cese del Gobierno. Se rechaza asimilarla al
art. 113. -/
def efectosMocionInterpelacion (_r : ReglasGobierno) : List EventoGobierno := []

end ReglasGobierno

/-! ## Arts. 112 y 114.1. Cuestión de confianza -/

/-- Arts. 112 y 114.1: resultado de la cuestión de confianza. -/
inductive ResultadoConfianza where
  /-- Falta la deliberación previa del Consejo de Ministros. -/
  | improcedente
  /-- La votación no es del Congreso de la legislatura o carece de quórum. -/
  | votacionIndebida
  | otorgada
  /-- Art. 114.1: el Gobierno dimite y se abre el procedimiento del art. 99. -/
  | denegada
  deriving Repr, DecidableEq

/-- Art. 112.

INTERPRETACIÓN: «la mayoría simple de los Diputados» es mayoría de votos
favorables sobre contrarios entre los Diputados que votan. Se rechaza leerla
como mayoría de los Diputados de derecho, que la convertiría en absoluta. -/
def ReglasGobierno.cuestionConfianza (r : ReglasGobierno) (c : ComposicionCamaras)
    (deliberacionConsejo : Bool) (v : Votacion) : ResultadoConfianza :=
  if r.confianzaRequiereConsejo && !deliberacionConsejo then .improcedente
  else if !c.votacionValida r.camaraConfianza v then .votacionIndebida
  else if r.mayoriaConfianza.aprueba v then .otorgada
  else .denegada

/-- Art. 114.1: efectos de la cuestión de confianza sobre el Gobierno. -/
def efectosConfianza : ResultadoConfianza → List EventoGobierno
  | .denegada => [.cese .perdidaConfianza]
  | _ => []

/-- Art. 114.1: la confianza denegada abre la designación del art. 99. -/
def ResultadoConfianza.abreInvestidura : ResultadoConfianza → Bool
  | .denegada => true
  | _ => false

/-- Las abstenciones no impiden la confianza: basta superar los votos en
contra con quórum, en el Congreso de la legislatura. -/
theorem confianza_vigente {c : ComposicionCamaras} {v : Votacion} (hl : c.legal = true)
    (hv : v.valida) (hq : c.tieneQuorum v = true)
    (hm : v.miembros = c.diputados) (hs : v.aFavor > v.enContra) :
    vigenteGobierno.cuestionConfianza c true v = .otorgada := by
  have : Mayoria.simple.aprueba v = true := by
    simp only [Mayoria.aprueba, Mayoria.cumple, Bool.and_eq_true, decide_eq_true_eq]
    exact ⟨hv, hs⟩
  have hc : c.votacionValida .congreso v = true := by
    simp only [ComposicionCamaras.votacionValida, ComposicionCamaras.miembros, Bool.and_eq_true,
      beq_iff_eq, decide_eq_true_eq]
    simp_all
    exact hv
  simp [ReglasGobierno.cuestionConfianza, vigenteGobierno, this, hc]

/-- Con confianza denegada y art. 101.2, el Gobierno queda en funciones, no
vacante. -/
theorem confianza_denegada_en_funciones {p : Nat} :
    vigenteGobierno.tras (.pleno p) (efectosConfianza .denegada) = .enFunciones p := by
  simp [ReglasGobierno.tras, efectosConfianza, ReglasGobierno.transicion, vigenteGobierno]

/-! ## Arts. 113 y 114.2. Moción de censura -/

/-- Moción de censura (art. 113.2). `firmantes` identifica a los Diputados.
`principal` es el instante de presentación de la moción principal cuando ésta
es una moción alternativa (art. 113.3), y `none` cuando es la principal. -/
structure MocionCensura where
  firmantes : List Nat
  candidato : Option Nat
  presentacion : Instante
  periodoSesiones : Nat
  principal : Option Instante := none
  deriving Repr, DecidableEq

/-- Moción votada y no aprobada (art. 113.4). -/
structure CensuraRechazada where
  firmantes : List Nat
  periodoSesiones : Nat
  deriving Repr, DecidableEq

/-- Arts. 113.1–4: motivos de inadmisión de una moción de censura o de su
votación. -/
inductive DefectoCensura where
  /-- Firmantes que no son Diputados de la legislatura o repetidos. -/
  | firmantesIndebidos
  | firmantesInsuficientes
  | sinCandidato
  | signatarioVetado
  /-- Alternativa presentada fuera de los dos primeros días (art. 113.3). -/
  | alternativaFueraDePlazo
  | votacionPrematura
  /-- La votación no es del Congreso de la legislatura o carece de quórum. -/
  | votacionIndebida
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Art. 113.4: algún firmante suscribió una moción rechazada en el mismo
período de sesiones.

INTERPRETACIÓN: el veto alcanza a cada signatario por separado: no puede
firmar otra moción, ni sola ni con otros. Se rechaza que solo se vete al mismo
grupo de firmantes.

INTERPRETACIÓN: solo veta la moción votada y no aprobada; una alternativa que
no llega a votarse no está «no aprobada». -/
def vetado (r : ReglasGobierno) (historial : List CensuraRechazada) (m : MocionCensura) : Bool :=
  r.vetoSignatarios &&
    m.firmantes.any (fun d =>
      historial.any (fun h => h.periodoSesiones == m.periodoSesiones && h.firmantes.contains d))

/-- Art. 113.3: una alternativa presentada en `alternativa` lo está «en los dos
primeros días» del plazo abierto por la principal presentada en `principal`.

INTERPRETACIÓN: los dos primeros días son las cuarenta y ocho horas siguientes
a la presentación de la moción principal. Se rechaza contar días de
calendario completos. -/
def alternativaEnPlazo (r : ReglasGobierno) (principal alternativa : Instante) : Bool :=
  decide (principal.le alternativa) &&
    decide (alternativa.lt (r.plazoAlternativas.vence principal))

/-- Art. 113.2–4: defectos de admisión de una moción en la legislatura `c`.

INTERPRETACIÓN: las mociones alternativas del art. 113.3 son mociones de
censura y cumplen los mismos requisitos del art. 113.2 y 113.4. -/
def defectosMocion (r : ReglasGobierno) (c : ComposicionCamaras)
    (historial : List CensuraRechazada) (m : MocionCensura) : List DefectoCensura :=
  let n := c.miembros r.camaraConfianza
  (if firmantesValidos n m.firmantes then [] else [.firmantesIndebidos]) ++
  (if r.firmantesCensura.alcanza m.firmantes.length n then [] else [.firmantesInsuficientes]) ++
  (if r.censuraRequiereCandidato && m.candidato.isNone then [.sinCandidato] else []) ++
  (if r.vetado historial m then [.signatarioVetado] else []) ++
  (match m.principal with
    | some p => if r.alternativaEnPlazo p m.presentacion then [] else [.alternativaFueraDePlazo]
    | none => [])

/-- Art. 113.3: primer instante en que la moción puede votarse, contado desde
su propia presentación. -/
def votacionCensuraDesde (r : ReglasGobierno) (m : MocionCensura) : Instante :=
  r.esperaCensura.vence m.presentacion

/-- Art. 113.3: la votación en `cuando` es prematura.

INTERPRETACIÓN: una alternativa es una moción de censura y espera sus propios
cinco días desde su presentación, y tampoco se vota antes de que pueda votarse
la principal. Se rechaza contar la espera de la alternativa solo desde la
presentación de la principal. -/
def prematura (r : ReglasGobierno) (m : MocionCensura) (cuando : Instante) : Bool :=
  decide (cuando.lt (r.votacionCensuraDesde m)) ||
    m.principal.any (fun p => decide (cuando.lt (r.esperaCensura.vence p)))

end ReglasGobierno

/-- Arts. 113.1 y 114.2: resultado de la votación de una moción.

`aprobada none` solo puede darse si una enmienda suprime el candidato
obligatorio del art. 113.2 (`censura_aprobada`). -/
inductive ResultadoCensura where
  | inadmisible (defectos : List DefectoCensura)
  /-- Art. 114.2: con candidato, éste queda investido. -/
  | aprobada (candidato : Option Nat)
  | rechazada
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Art. 113: defectos de una votación en el instante `cuando`. -/
def defectosVotacion (r : ReglasGobierno) (c : ComposicionCamaras)
    (historial : List CensuraRechazada) (m : MocionCensura) (cuando : Instante)
    (v : Votacion) : List DefectoCensura :=
  r.defectosMocion c historial m ++
    (if r.prematura m cuando then [.votacionPrematura] else []) ++
    (if c.votacionValida r.camaraConfianza v then [] else [.votacionIndebida])

/-- Arts. 113 y 114.2: votación de una moción en el instante `cuando`, en la
legislatura `c`. -/
def votarCensura (r : ReglasGobierno) (c : ComposicionCamaras)
    (historial : List CensuraRechazada) (m : MocionCensura) (cuando : Instante)
    (v : Votacion) : ResultadoCensura :=
  let ds := r.defectosVotacion c historial m cuando v
  if ds.isEmpty then (if r.mayoriaCensura.aprueba v then .aprobada m.candidato else .rechazada)
  else .inadmisible ds

/-- Art. 113.4: historial tras la votación. -/
def historialTras (historial : List CensuraRechazada) (m : MocionCensura) :
    ResultadoCensura → List CensuraRechazada
  | .rechazada => ⟨m.firmantes, m.periodoSesiones⟩ :: historial
  | _ => historial

/-- Art. 114.2: efectos de la censura sobre el Gobierno.

INTERPRETACIÓN: si una enmienda suprimiese el candidato obligatorio, la
censura aprobada sin candidato produce el cese por pérdida de la confianza
(art. 101.1) y abre el art. 99, como la confianza denegada del art. 114.1. Se
rechaza que deje al Gobierno en plenitud. -/
def efectosCensura : ResultadoCensura → List EventoGobierno
  | .aprobada (some c) => [.cese .perdidaConfianza, .tomaPosesion c]
  | .aprobada none => [.cese .perdidaConfianza]
  | _ => []

/-- Art. 114: la censura aprobada sin candidato abre la designación del
art. 99. -/
def ResultadoCensura.abreInvestidura : ResultadoCensura → Bool
  | .aprobada none => true
  | _ => false

/-- Con algún defecto, la votación es inadmisible. -/
theorem inadmisible_of_defectos (r : ReglasGobierno) {c : ComposicionCamaras}
    {h : List CensuraRechazada} {m : MocionCensura} {t : Instante} {v : Votacion}
    (hd : (r.defectosVotacion c h m t v).isEmpty = false) :
    r.votarCensura c h m t v = .inadmisible (r.defectosVotacion c h m t v) := by
  simp [votarCensura, hd]

/-- Una moción aprobada reunió firmantes válidos y suficientes, candidato si
la regla lo exige, plazo, votación válida del Congreso y mayoría. -/
theorem censura_aprobada (r : ReglasGobierno) {c : ComposicionCamaras}
    {h : List CensuraRechazada} {m : MocionCensura} {t : Instante} {v : Votacion}
    {x : Option Nat} (ha : r.votarCensura c h m t v = .aprobada x) :
    r.mayoriaCensura.aprueba v = true ∧ c.votacionValida r.camaraConfianza v = true ∧
      m.candidato = x ∧ (r.censuraRequiereCandidato = true → x.isSome = true) ∧
      firmantesValidos (c.miembros r.camaraConfianza) m.firmantes = true ∧
      r.firmantesCensura.alcanza m.firmantes.length (c.miembros r.camaraConfianza) = true ∧
      r.vetado h m = false ∧ (r.votacionCensuraDesde m).le t := by
  simp only [votarCensura] at ha
  split at ha
  · rename_i hd
    split at ha
    · rename_i hm
      cases ha
      simp only [defectosVotacion, defectosMocion, isEmpty_append, Bool.and_eq_true,
        isEmpty_ite_nil, isEmpty_ite_cons] at hd
      obtain ⟨⟨⟨⟨⟨⟨h₁, h₂⟩, h₃⟩, h₄⟩, -⟩, h₆⟩, h₇⟩ := hd
      refine ⟨hm, h₇, rfl, ?_, h₁, h₂, by simpa using h₄, ?_⟩
      · intro hr
        cases hx : m.candidato with
        | none => simp [hr, hx] at h₃
        | some _ => rfl
      · simp only [prematura, Bool.or_eq_true, decide_eq_true_eq, not_or] at h₆
        have h₈ := h₆.1; clear h₆ h₁ h₂ h₃ h₄ h₇ hm; instante_omega
    · cases ha
  · cases ha

/-- **Censura constructiva (art. 113.2).** Si la regla exige candidato, toda
censura aprobada tiene candidato. -/
theorem censura_con_candidato (r : ReglasGobierno) (hr : r.censuraRequiereCandidato = true)
    {c : ComposicionCamaras} {h : List CensuraRechazada} {m : MocionCensura} {t : Instante}
    {v : Votacion} {x : Option Nat} (ha : r.votarCensura c h m t v = .aprobada x) :
    ∃ k, x = some k := by
  have := (r.censura_aprobada ha).2.2.2.1 hr
  cases x with
  | none => cases this
  | some k => exact ⟨k, rfl⟩

/-- **Veto de signatarios (art. 113.4).** Tras rechazarse una moción, toda
moción del mismo período que firme alguno de sus signatarios es inadmisible. -/
theorem signatario_vetado (r : ReglasGobierno) (hr : r.vetoSignatarios = true)
    {c : ComposicionCamaras} {h : List CensuraRechazada} {m m' : MocionCensura}
    {t t' : Instante} {v v' : Votacion}
    (hrech : r.votarCensura c h m t v = .rechazada) (hp : m'.periodoSesiones = m.periodoSesiones)
    {d : Nat} (hd : d ∈ m.firmantes) (hd' : d ∈ m'.firmantes) :
    ∃ ds, r.votarCensura c (historialTras h m (r.votarCensura c h m t v)) m' t' v' =
      .inadmisible ds := by
  rw [hrech]
  have hv : r.vetado (historialTras h m .rechazada) m' = true := by
    simp only [vetado, hr, Bool.true_and, List.any_eq_true]
    refine ⟨d, hd', ⟨m.firmantes, m.periodoSesiones⟩, List.mem_cons_self, ?_⟩
    simp [hp, hd]
  exact ⟨_, r.inadmisible_of_defectos (by simp [defectosVotacion, defectosMocion, hv, isEmpty_append])⟩

/-- **Regresión: alternativa tardía (art. 113.3).** Una alternativa
presentada fuera de los dos primeros días es inadmisible en cualquier
votación. -/
theorem alternativa_tardia (r : ReglasGobierno) {c : ComposicionCamaras}
    {h : List CensuraRechazada} {m : MocionCensura} {t : Instante} {v : Votacion} {p : Instante}
    (hp : m.principal = some p) (hl : r.alternativaEnPlazo p m.presentacion = false) :
    ∃ ds, r.votarCensura c h m t v = .inadmisible ds ∧ DefectoCensura.alternativaFueraDePlazo ∈ ds :=
  ⟨_, r.inadmisible_of_defectos (by simp [defectosVotacion, defectosMocion, hp, hl, isEmpty_append]),
    by simp [defectosVotacion, defectosMocion, hp, hl]⟩

/-- **Regresión: Cámara.** Una votación ajena al Congreso de la legislatura,
o sin quórum, hace inadmisible la censura. -/
theorem censura_votacion_indebida (r : ReglasGobierno) {c : ComposicionCamaras}
    {h : List CensuraRechazada} {m : MocionCensura} {t : Instante} {v : Votacion}
    (hv : c.votacionValida r.camaraConfianza v = false) :
    ∃ ds, r.votarCensura c h m t v = .inadmisible ds ∧ DefectoCensura.votacionIndebida ∈ ds :=
  ⟨_, r.inadmisible_of_defectos (by simp [defectosVotacion, hv, isEmpty_append]),
    by simp [defectosVotacion, hv]⟩

/-- **Censura constructiva (art. 114.2).** Una censura aprobada con candidato
deja siempre un Gobierno en plenitud presidido por el candidato, cualquiera
que fuese la situación previa. -/
theorem censura_constructiva (r : ReglasGobierno) (s : SituacionGobierno) (c : Nat) :
    r.tras s (efectosCensura (.aprobada (some c))) = .pleno c := by
  simp [tras, efectosCensura, transicion]

/-- Invariante: las alternativas se presentan antes de que la principal pueda
votarse (plazos en días y plazo de alternativas no mayor que la espera). -/
def alternativasPrevias (r : ReglasGobierno) : Bool :=
  match r.plazoAlternativas, r.esperaCensura with
  | .dias a, .dias b => 0 < a && a ≤ b
  | _, _ => false

/-- **Art. 113.3.** Si el plazo de alternativas no excede la espera, toda
alternativa presentada en plazo precede a la primera votación posible de la
moción principal. -/
theorem alternativa_antes_de_votar (r : ReglasGobierno) (hr : r.alternativasPrevias = true)
    {p a : Instante} (ha : r.alternativaEnPlazo p a = true) :
    a.lt (r.esperaCensura.vence p) := by
  unfold alternativasPrevias at hr
  unfold alternativaEnPlazo at ha
  simp only [Bool.and_eq_true, decide_eq_true_eq] at ha
  split at hr
  · rename_i x y hx hy
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hr
    rw [hx] at ha; rw [hy]
    simp only [Plazo.vence] at *
    exact Instante.lt_of_lt_of_le ha.2
      (Instante.sumarHoras_mono _ (Nat.mul_le_mul_left 24 hr.2))
  · simp at hr

end ReglasGobierno

/-- Art. 113.3: una moción principal con sus alternativas. -/
structure TramiteCensura where
  principal : MocionCensura
  alternativas : List MocionCensura
  deriving Repr, DecidableEq

/-- Art. 113.3: cada alternativa remite a la principal del trámite y es del
mismo período de sesiones; la principal no es alternativa de otra. -/
def TramiteCensura.vinculado (t : TramiteCensura) : Bool :=
  t.principal.principal.isNone &&
    t.alternativas.all (fun a =>
      a.principal == some t.principal.presentacion &&
        a.periodoSesiones == t.principal.periodoSesiones)

namespace ReglasGobierno

/-- Art. 113.3: alternativas admisibles del trámite. -/
def alternativasAdmisibles (r : ReglasGobierno) (c : ComposicionCamaras)
    (historial : List CensuraRechazada) (t : TramiteCensura) : List MocionCensura :=
  t.alternativas.filter (fun a => (r.defectosMocion c historial a).isEmpty)

/-- **Art. 113.3.** En un trámite vinculado, toda alternativa admisible se
presentó en los dos primeros días desde la principal. -/
theorem alternativas_admisibles_en_plazo (r : ReglasGobierno) {c : ComposicionCamaras}
    {h : List CensuraRechazada} {t : TramiteCensura} (hv : t.vinculado = true)
    {a : MocionCensura} (ha : a ∈ r.alternativasAdmisibles c h t) :
    r.alternativaEnPlazo t.principal.presentacion a.presentacion = true := by
  simp only [alternativasAdmisibles, List.mem_filter] at ha
  obtain ⟨hm, hd⟩ := ha
  simp only [TramiteCensura.vinculado, Bool.and_eq_true, List.all_eq_true, beq_iff_eq] at hv
  have hp := (hv.2 a hm).1
  simp only [defectosMocion, hp, isEmpty_append, Bool.and_eq_true] at hd
  simpa [isEmpty_ite_nil] using hd.2

end ReglasGobierno

/-! ## Art. 115. Disolución -/

/-- Cámaras que se disuelven (art. 115.1). -/
inductive ObjetoDisolucion where
  | congreso
  | senado
  | cortes
  deriving Repr, DecidableEq

/-- Art. 116.5: la disolución alcanza al Congreso. -/
def ObjetoDisolucion.incluyeCongreso : ObjetoDisolucion → Bool
  | .senado => false
  | _ => true

/-- Origen de la disolución. -/
inductive OrigenDisolucion where
  /-- Art. 115.1: propuesta del Presidente, decretada por el Rey. -/
  | propuestaPresidente
  /-- Art. 99.5: disolución automática por falta de investidura. -/
  | automatica
  deriving Repr, DecidableEq

/-- Circunstancias en las que se pretende disolver. -/
structure ContextoDisolucion where
  ahora : Instante
  deliberacionConsejo : Bool
  censuraEnTramite : Bool
  ultimaDisolucion : Option Instante
  estadoDeclarado : Option EstadoExcepcional
  deriving Repr, DecidableEq

/-- Arts. 99.5, 115 y 116.5: impedimentos para disolver. -/
inductive ImpedimentoDisolucion where
  | sinDeliberacion
  | censuraEnTramite
  | antesDeUnAnio
  | estadoDeclarado
  /-- Art. 99.5: la disolución automática alcanza a ambas Cámaras. -/
  | objetoIndebido
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Arts. 99.5, 115 y 116.5: impedimentos para disolver.

INTERPRETACIÓN: el art. 115.2 veda la «propuesta» del Presidente; no alcanza a
la disolución automática del art. 99.5. Se rechaza extender el veto a esta.

INTERPRETACIÓN: «desde la anterior» cuenta desde cualquier disolución previa,
también la del art. 99.5; la salvedad del art. 99.5 exime solo a la nueva
disolución automática. Se rechaza que una disolución automática previa no
cuente.

INTERPRETACIÓN: el art. 116.5 veda toda disolución del Congreso, incluida la
automática del art. 99.5, porque no hace salvedad alguna. Se rechaza que el
art. 99.5 prevalezca como norma especial. El art. 116.5 no menciona el Senado,
y disolver solo el Senado no queda vedado.

INTERPRETACIÓN: el texto no impide proponer la disolución a un Gobierno en
funciones; la restricción de la Ley del Gobierno queda fuera. -/
def impedimentosDisolucion (r : ReglasGobierno) (origen : OrigenDisolucion)
    (objeto : ObjetoDisolucion) (c : ContextoDisolucion) : List ImpedimentoDisolucion :=
  let propuesta := origen == .propuestaPresidente
  (if propuesta && r.disolucionRequiereConsejo && !c.deliberacionConsejo then
    [.sinDeliberacion] else []) ++
  (if propuesta && r.disolucionVetadaPorCensura && c.censuraEnTramite then
    [.censuraEnTramite] else []) ++
  (match c.ultimaDisolucion with
    | some d =>
      if (propuesta || !r.automaticaExentaDePlazo) &&
          decide (c.ahora.lt (r.plazoEntreDisoluciones.vence d)) then [.antesDeUnAnio]
      else []
    | none => []) ++
  (if r.disolucionCongresoVetadaEnEstado && objeto.incluyeCongreso && c.estadoDeclarado.isSome then
    [.estadoDeclarado] else []) ++
  (if origen == .automatica && objeto != .cortes then [.objetoIndebido] else [])

/-- La disolución procede si no hay impedimentos. -/
def disolucionProcede (r : ReglasGobierno) (origen : OrigenDisolucion)
    (objeto : ObjetoDisolucion) (c : ContextoDisolucion) : Bool :=
  (r.impedimentosDisolucion origen objeto c).isEmpty

/-- **Art. 115.2.** Con una censura en trámite no procede la propuesta de
disolución. -/
theorem no_disolucion_con_censura (r : ReglasGobierno) (hr : r.disolucionVetadaPorCensura = true)
    (o : ObjetoDisolucion) {c : ContextoDisolucion} (hc : c.censuraEnTramite = true) :
    r.disolucionProcede .propuestaPresidente o c = false := by
  simp [disolucionProcede, impedimentosDisolucion, hr, hc]

/-- **Art. 116.5.** Con un estado declarado no procede ninguna disolución que
incluya el Congreso, sea cual sea su origen. -/
theorem no_disolucion_en_estado (r : ReglasGobierno)
    (hr : r.disolucionCongresoVetadaEnEstado = true) (origen : OrigenDisolucion)
    {o : ObjetoDisolucion} (ho : o.incluyeCongreso = true) {c : ContextoDisolucion}
    {e : EstadoExcepcional} (he : c.estadoDeclarado = some e) :
    r.disolucionProcede origen o c = false := by
  simp [disolucionProcede, impedimentosDisolucion, hr, ho, he]

/-- **Art. 115.3.** Dos disoluciones a propuesta del Presidente distan al menos
el plazo; con un plazo positivo, la nueva es estrictamente posterior. -/
theorem disoluciones_separadas (r : ReglasGobierno) (hp : r.plazoEntreDisoluciones.positivo = true)
    (o : ObjetoDisolucion) {c : ContextoDisolucion} {d : Instante}
    (hd : c.ultimaDisolucion = some d) (hv : d.valido)
    (h : r.disolucionProcede .propuestaPresidente o c = true) :
    (r.plazoEntreDisoluciones.vence d).le c.ahora ∧ d.lt c.ahora := by
  have hle : (r.plazoEntreDisoluciones.vence d).le c.ahora := by
    simp only [disolucionProcede, impedimentosDisolucion, hd, isEmpty_append,
      Bool.and_eq_true] at h
    obtain ⟨⟨⟨⟨-, -⟩, h₃⟩, -⟩, -⟩ := h
    simp only [beq_self_eq_true, Bool.true_or] at h₃
    split at h₃
    · simp at h₃
    · rename_i hn
      simpa using hn
  exact ⟨hle, Instante.lt_of_lt_of_le (Plazo.lt_vence hv hp) hle⟩

/-- **Art. 115.3, salvedad.** La disolución automática del art. 99.5 de ambas
Cámaras no la impiden ni el plazo de un año ni la censura; solo el art.
116.5. -/
theorem automatica_procede (r : ReglasGobierno) (hr : r.automaticaExentaDePlazo = true)
    {c : ContextoDisolucion} (he : c.estadoDeclarado = none) :
    r.disolucionProcede .automatica .cortes c = true := by
  cases hu : c.ultimaDisolucion <;>
    simp [disolucionProcede, impedimentosDisolucion, hr, he, hu]

end ReglasGobierno


/-! ## Art. 116. Estados de alarma, excepción y sitio -/

/-- Art. 116.5: situación del Congreso cuando se produce el acto. -/
inductive SituacionCongreso where
  | enMandato
  | disuelto
  | expirado
  deriving Repr, DecidableEq

/-- Circunstancias de un acto del art. 116. `miembrosDiputacion` es el número
de miembros de la Diputación Permanente (art. 78.1); lo fija el Reglamento del
Congreso y entra como dato, `none` si no consta. -/
structure ContextoEstado where
  camaras : ComposicionCamaras
  situacion : SituacionCongreso := .enMandato
  miembrosDiputacion : Option Nat := none
  deriving Repr, DecidableEq

/-- Votación de autorización o declaración, con el órgano que la adopta. -/
structure Autorizacion where
  organo : Organo
  votacion : Votacion
  deriving Repr

/-- Declaración de un estado (art. 116.2–4).

`contenido` lista las determinaciones expresas del acto; `cuentaA` es el órgano
al que se dio cuenta y `reunionInmediata` si éste se reunió inmediatamente al
efecto (art. 116.2); `votacion` es la autorización o declaración parlamentaria
(arts. 116.3–5). -/
structure Declaracion where
  tipo : EstadoExcepcional
  proponente : Organo
  acordadoEnConsejo : Bool
  dias : Nat
  contenido : List ContenidoEstado := []
  cuentaA : Option Organo := none
  reunionInmediata : Bool := false
  votacion : Option Autorizacion := none
  deriving Repr

/-- Prórroga de un estado. -/
structure Prorroga where
  proponente : Organo
  acordadoEnConsejo : Bool
  dias : Nat
  contenido : List ContenidoEstado := []
  votacion : Option Autorizacion
  deriving Repr

/-- Art. 116.2–5: defectos de una declaración o prórroga. -/
inductive DefectoEstado where
  | proponenteIndebido
  | sinConsejo
  | sinAutorizacion
  /-- Disuelto o expirado el Congreso, no hay órgano que asuma sus
  competencias. -/
  | sinOrganoCompetente
  /-- Vota un órgano distinto del competente según el art. 116.5. -/
  | organoIndebido
  /-- La votación no cuadra con los miembros del órgano, carece de quórum o
  tiene un recuento incoherente. -/
  | votacionIndebida
  | mayoriaInsuficiente
  /-- Falta alguna determinación expresa. -/
  | contenidoIncompleto
  | sinDarCuenta
  | sinReunionInmediata
  | duracionExcesiva
  | improrrogable
  | prorrogasAgotadas
  deriving Repr, DecidableEq

namespace ReglasGobierno

/-- Art. 116.5: órgano que autoriza, declara o recibe la cuenta. Con el
Congreso en mandato es el Congreso; «disuelto el Congreso o expirado su
mandato», su sustituto. -/
def organoCompetente (r : ReglasGobierno) : SituacionCongreso → Option Organo
  | .enMandato => some .congreso
  | .disuelto | .expirado => r.sustitutoCongreso

end ReglasGobierno

/-- Arts. 78, 79 y 116.5: la votación es del órgano `o`: tiene sus miembros de
derecho, quórum y recuento coherente.

INTERPRETACIÓN: cuando la Diputación Permanente asume las competencias del
Congreso, las mayorías se cuentan sobre sus miembros. Se rechaza contarlas
sobre los miembros del Congreso disuelto. -/
def ContextoEstado.votacionDe (ctx : ContextoEstado) : Organo → Votacion → Bool
  | .congreso, v => ctx.camaras.votacionValida .congreso v
  | .diputacionPermanente, v =>
    match ctx.miembrosDiputacion with
    | some n => n == ctx.camaras.diputacion && ctx.camaras.votacionDiputacionValida v
    | none => false
  | .gobierno, _ => false

namespace ReglasGobierno

/-- Art. 116.2–5: defectos de una autorización con la mayoría `m`. -/
def defectosAutorizacion (r : ReglasGobierno) (ctx : ContextoEstado) (m : Mayoria) :
    Option Autorizacion → List DefectoEstado
  | none => [.sinAutorizacion]
  | some a =>
    match r.organoCompetente ctx.situacion with
    | none => [.sinOrganoCompetente]
    | some o =>
      (if a.organo == o then [] else [.organoIndebido]) ++
      (if ctx.votacionDe a.organo a.votacion then [] else [.votacionIndebida]) ++
      (if m.aprueba a.votacion then [] else [.mayoriaInsuficiente])

/-- La autorización existe, la adopta el órgano competente, es una votación
válida de ese órgano y alcanza la mayoría. -/
def autorizacionValida (r : ReglasGobierno) (ctx : ContextoEstado) (m : Mayoria)
    (a : Option Autorizacion) : Bool :=
  (r.defectosAutorizacion ctx m a).isEmpty

theorem autorizacionValida_spec (r : ReglasGobierno) {ctx : ContextoEstado} {m : Mayoria}
    {x : Option Autorizacion} (h : r.autorizacionValida ctx m x = true) :
    ∃ a, x = some a ∧ r.organoCompetente ctx.situacion = some a.organo ∧
      ctx.votacionDe a.organo a.votacion = true ∧ m.aprueba a.votacion = true := by
  cases x with
  | none => simp [autorizacionValida, defectosAutorizacion] at h
  | some a =>
    simp only [autorizacionValida, defectosAutorizacion] at h
    split at h
    · simp at h
    · rename_i o ho
      simp only [isEmpty_append, Bool.and_eq_true, isEmpty_ite_nil, beq_iff_eq] at h
      obtain ⟨⟨h₁, h₂⟩, h₃⟩ := h
      exact ⟨a, rfl, h₁ ▸ ho, h₂, h₃⟩

/-- **Regresión: órgano.** Si vota un órgano distinto del competente (por
ejemplo el Congreso disuelto en lugar de su Diputación Permanente), la
autorización es defectuosa. -/
theorem autorizacion_organo_indebido (r : ReglasGobierno) {ctx : ContextoEstado} {m : Mayoria}
    {a : Autorizacion} {o : Organo} (ho : r.organoCompetente ctx.situacion = some o)
    (hne : a.organo ≠ o) :
    DefectoEstado.organoIndebido ∈ r.defectosAutorizacion ctx m (some a) := by
  simp [defectosAutorizacion, ho, hne]

/-- **Regresión: miembros.** Una votación que no cuadra con los miembros del
órgano, o sin quórum, hace defectuosa la autorización. -/
theorem autorizacion_votacion_indebida (r : ReglasGobierno) {ctx : ContextoEstado} {m : Mayoria}
    {a : Autorizacion} {o : Organo} (ho : r.organoCompetente ctx.situacion = some o)
    (hv : ctx.votacionDe a.organo a.votacion = false) :
    DefectoEstado.votacionIndebida ∈ r.defectosAutorizacion ctx m (some a) := by
  simp [defectosAutorizacion, ho, hv]

/-- Art. 116.2–4: defectos de una declaración. -/
def defectosDeclaracion (r : ReglasGobierno) (ctx : ContextoEstado) (d : Declaracion) :
    List DefectoEstado :=
  let e := r.reglaEstado d.tipo
  (if d.proponente == e.proponente then [] else [.proponenteIndebido]) ++
  (if e.requiereConsejo && !d.acordadoEnConsejo then [.sinConsejo] else []) ++
  (match e.autorizacion with
    | some m => r.defectosAutorizacion ctx m d.votacion
    | none => []) ++
  (match e.diasMaximos with
    | some k => if d.dias ≤ k then [] else [.duracionExcesiva]
    | none => []) ++
  (if e.contenido.all (d.contenido.contains ·) then [] else [.contenidoIncompleto]) ++
  (if e.daCuentaAlCongreso then
    match r.organoCompetente ctx.situacion with
    | none => [.sinOrganoCompetente]
    | some o =>
      (if d.cuentaA == some o then [] else [.sinDarCuenta]) ++
      (if d.reunionInmediata then [] else [.sinReunionInmediata])
   else [])

/-- Una declaración sin defectos cumple cada requisito de su regla. -/
theorem declaracion_sin_defectos (r : ReglasGobierno) {ctx : ContextoEstado} {d : Declaracion}
    (h : (r.defectosDeclaracion ctx d).isEmpty = true) :
    d.proponente = (r.reglaEstado d.tipo).proponente ∧
      ((r.reglaEstado d.tipo).requiereConsejo = true → d.acordadoEnConsejo = true) ∧
      (∀ m, (r.reglaEstado d.tipo).autorizacion = some m →
        r.autorizacionValida ctx m d.votacion = true) ∧
      (∀ k, (r.reglaEstado d.tipo).diasMaximos = some k → d.dias ≤ k) ∧
      (r.reglaEstado d.tipo).contenido.all (d.contenido.contains ·) = true := by
  simp only [defectosDeclaracion, isEmpty_append, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨h₁, h₂⟩, h₃⟩, h₄⟩, h₅⟩, -⟩ := h
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · simpa [isEmpty_ite_nil] using h₁
  · intro hc; simpa [isEmpty_ite_cons, hc] using h₂
  · intro m hm; simp only [hm] at h₃; exact h₃
  · intro k hk; simp only [hk] at h₄; simpa [isEmpty_ite_nil] using h₄
  · simp only [isEmpty_ite_nil] at h₅; exact h₅

/-- Art. 116.2–4: defectos de la prórroga número `previas` (contando desde
cero) de un estado de tipo `t`. -/
def defectosProrroga (r : ReglasGobierno) (ctx : ContextoEstado) (t : EstadoExcepcional)
    (previas : Nat) (p : Prorroga) : List DefectoEstado :=
  let e := r.reglaEstado t
  match e.prorroga with
  | none => [.improrrogable]
  | some m =>
    (if p.proponente == e.prorrogaProponente then [] else [.proponenteIndebido]) ++
    (if e.prorrogaRequiereConsejo && !p.acordadoEnConsejo then [.sinConsejo] else []) ++
    r.defectosAutorizacion ctx m p.votacion ++
    (match e.diasMaximosProrroga with
      | some k => if p.dias ≤ k then [] else [.duracionExcesiva]
      | none => []) ++
    (match e.prorrogasMaximas with
      | some k => if previas < k then [] else [.prorrogasAgotadas]
      | none => []) ++
    (if e.contenidoProrroga.all (p.contenido.contains ·) then [] else [.contenidoIncompleto])

/-- Una prórroga sin defectos cumple cada requisito de su regla. -/
theorem prorroga_sin_defectos (r : ReglasGobierno) {ctx : ContextoEstado} {t : EstadoExcepcional}
    {i : Nat} {p : Prorroga} (h : (r.defectosProrroga ctx t i p).isEmpty = true) :
    ∃ m, (r.reglaEstado t).prorroga = some m ∧
      p.proponente = (r.reglaEstado t).prorrogaProponente ∧
      ((r.reglaEstado t).prorrogaRequiereConsejo = true → p.acordadoEnConsejo = true) ∧
      r.autorizacionValida ctx m p.votacion = true ∧
      (∀ k, (r.reglaEstado t).diasMaximosProrroga = some k → p.dias ≤ k) ∧
      (∀ k, (r.reglaEstado t).prorrogasMaximas = some k → i < k) ∧
      (r.reglaEstado t).contenidoProrroga.all (p.contenido.contains ·) = true := by
  simp only [defectosProrroga] at h
  split at h
  · simp at h
  · rename_i m hm
    simp only [isEmpty_append, Bool.and_eq_true] at h
    obtain ⟨⟨⟨⟨⟨h₁, h₂⟩, h₃⟩, h₄⟩, h₅⟩, h₆⟩ := h
    refine ⟨m, hm, ?_, ?_, h₃, ?_, ?_, ?_⟩
    · simpa [isEmpty_ite_nil] using h₁
    · intro hc; simpa [isEmpty_ite_cons, hc] using h₂
    · intro k hk; simp only [hk] at h₄; simpa [isEmpty_ite_nil] using h₄
    · intro k hk; simp only [hk] at h₅; simpa [isEmpty_ite_nil] using h₅
    · simp only [isEmpty_ite_nil] at h₆; exact h₆

/-- Prórrogas válidas a partir de la número `previas`. -/
def prorrogasValidas (r : ReglasGobierno) (ctx : ContextoEstado) (t : EstadoExcepcional) :
    Nat → List Prorroga → Bool
  | _, [] => true
  | i, p :: ps => (r.defectosProrroga ctx t i p).isEmpty && r.prorrogasValidas ctx t (i + 1) ps

end ReglasGobierno

/-- Un estado con sus prórrogas. -/
structure Vigencia where
  declaracion : Declaracion
  prorrogas : List Prorroga
  deriving Repr

/-- Días totales de vigencia. -/
def Vigencia.duracion (v : Vigencia) : Nat :=
  v.declaracion.dias + (v.prorrogas.map (·.dias)).sum

namespace ReglasGobierno

/-- La declaración y cada prórroga cumplen el art. 116 en el contexto `ctx`. -/
def vigenciaValida (r : ReglasGobierno) (ctx : ContextoEstado) (v : Vigencia) : Bool :=
  (r.defectosDeclaracion ctx v.declaracion).isEmpty &&
    r.prorrogasValidas ctx v.declaracion.tipo 0 v.prorrogas

theorem prorrogas_suma (r : ReglasGobierno) (ctx : ContextoEstado) (t : EstadoExcepcional)
    {b k : Nat} (hm : (r.reglaEstado t).diasMaximosProrroga = some b)
    (hk : (r.reglaEstado t).prorrogasMaximas = some k) :
    ∀ (ps : List Prorroga) (i : Nat), r.prorrogasValidas ctx t i ps = true →
      (ps.map (·.dias)).sum ≤ (k - i) * b := by
  intro ps
  induction ps with
  | nil => intro i _; simp
  | cons p ps ih =>
    intro i h
    simp only [prorrogasValidas, Bool.and_eq_true] at h
    have hrest := ih (i + 1) h.2
    obtain ⟨_, _, _, _, _, hd, hi, _⟩ := r.prorroga_sin_defectos h.1
    have hd := hd b hm
    have hi := hi k hk
    have he : k - i = (k - (i + 1)) + 1 := by omega
    simp only [List.map_cons, List.sum_cons]
    rw [he, Nat.succ_mul]
    generalize (k - (i + 1)) * b = s at hrest ⊢
    omega

/-- **Duración máxima (art. 116).** Cuando la regla fija declaración,
prórrogas y su número, toda vigencia válida respeta la duración máxima. -/
theorem duracion_acotada (r : ReglasGobierno) {ctx : ContextoEstado} {v : Vigencia} {a b k : Nat}
    (ha : (r.reglaEstado v.declaracion.tipo).diasMaximos = some a)
    (hb : (r.reglaEstado v.declaracion.tipo).diasMaximosProrroga = some b)
    (hk : (r.reglaEstado v.declaracion.tipo).prorrogasMaximas = some k)
    (h : r.vigenciaValida ctx v = true) :
    v.duracion ≤ a + k * b := by
  simp only [vigenciaValida, Bool.and_eq_true] at h
  have hs := r.prorrogas_suma ctx _ hb hk v.prorrogas 0 h.2
  have hd := (r.declaracion_sin_defectos h.1).2.2.2.1 a ha
  simp only [Vigencia.duracion, Nat.sub_zero] at *
  omega

/-- **Art. 116.2.** Superar la duración del decreto exige prórroga, y cada
prórroga exige la autorización válida del órgano competente. -/
theorem prorroga_autorizada (r : ReglasGobierno) {ctx : ContextoEstado} {v : Vigencia} {a : Nat}
    (ha : (r.reglaEstado v.declaracion.tipo).diasMaximos = some a)
    (h : r.vigenciaValida ctx v = true) (hd : v.duracion > a) :
    v.prorrogas ≠ [] ∧ ∀ p ∈ v.prorrogas, ∃ m, (r.reglaEstado v.declaracion.tipo).prorroga = some m ∧
      r.autorizacionValida ctx m p.votacion = true := by
  simp only [vigenciaValida, Bool.and_eq_true] at h
  obtain ⟨h₁, h₂⟩ := h
  constructor
  · intro hn
    have := (r.declaracion_sin_defectos h₁).2.2.2.1 a ha
    simp only [Vigencia.duracion, hn, List.map_nil, List.sum_nil] at hd
    omega
  · suffices ∀ (ps : List Prorroga) (i : Nat), r.prorrogasValidas ctx v.declaracion.tipo i ps = true →
        ∀ p ∈ ps, ∃ m, (r.reglaEstado v.declaracion.tipo).prorroga = some m ∧
          r.autorizacionValida ctx m p.votacion = true from this _ 0 h₂
    intro ps
    induction ps with
    | nil => intro _ _ p hp; cases hp
    | cons q ps ih =>
      intro i hv p hp
      simp only [prorrogasValidas, Bool.and_eq_true] at hv
      cases hp with
      | head =>
        obtain ⟨m, hm, -, -, ha, -⟩ := r.prorroga_sin_defectos hv.1
        exact ⟨m, hm, ha⟩
      | tail _ hp => exact ih (i + 1) hv.2 p hp

/-- Art. 116.5: las Cámaras están reunidas.

INTERPRETACIÓN: la convocatoria automática rige mientras un estado esté
declarado, aunque las Cámaras no estén en período de sesiones. -/
def camarasReunidas (r : ReglasGobierno) (enPeriodoSesiones estadoDeclarado : Bool) : Bool :=
  enPeriodoSesiones || (estadoDeclarado && r.convocatoriaAutomatica)

/-- Art. 116.5: el funcionamiento de las Cámaras y de los demás poderes
constitucionales está garantizado durante el estado `estado`. -/
def funcionamientoGarantizado (r : ReglasGobierno) (estado : Option EstadoExcepcional) : Bool :=
  estado.isNone || r.funcionamientoIninterrumpido

/-- Arts. 108 y 116.6: la responsabilidad política es exigible ante `camara`
mientras rige `estado`. -/
def responsabilidadExigibleEn (r : ReglasGobierno) (estado : Option EstadoExcepcional)
    (camara : Camara) (o : Objeto) : Bool :=
  r.responsabilidadExigible camara o && (estado.isNone || r.responsabilidadInalterada)

/-- **Art. 116.6.** Si la declaración no modifica el principio de
responsabilidad, ningún estado cambia a quién y ante quién se exige. -/
theorem responsabilidad_inalterada (r : ReglasGobierno) (hr : r.responsabilidadInalterada = true)
    (e : EstadoExcepcional) (camara : Camara) (o : Objeto) :
    r.responsabilidadExigibleEn (some e) camara o = r.responsabilidadExigibleEn none camara o := by
  simp [responsabilidadExigibleEn, hr]

end ReglasGobierno

/-! ## Invariantes -/

namespace ReglasGobierno

/-- **Art. 99.3.** Si la mayoría de la primera votación implica la de la
segunda, quien obtiene la primera obtendría también la segunda. -/
theorem segunda_no_mas_exigente (r : ReglasGobierno)
    (h : r.mayoriaInvestidura.implica r.mayoriaInvestiduraSegunda = true) {v : Votacion}
    (ha : r.mayoriaInvestidura.aprueba v = true) : r.mayoriaInvestiduraSegunda.aprueba v = true :=
  Mayoria.aprueba_of_implica h ha

/-- **Art. 108.** Si la Cámara de la confianza es la Cámara ante la que
responde el Gobierno, toda censura aprobada se votó en ésta. -/
theorem censura_ante_camara_responsable (r : ReglasGobierno)
    (h : r.camaraConfianza = r.relaciones.camaraResponsabilidad) {c : ComposicionCamaras}
    {hs : List CensuraRechazada} {m : MocionCensura} {t : Instante} {v : Votacion}
    {x : Option Nat} (ha : r.votarCensura c hs m t v = .aprobada x) :
    c.votacionValida r.relaciones.camaraResponsabilidad v = true :=
  h ▸ (r.censura_aprobada ha).2.1

/-- Invariantes de los arts. 97–116 que una enmienda podría romper. Cada uno
es la hipótesis de un teorema general de este módulo:

- `art99_5_plazo_positivo`: `investidura_primera_a_tiempo`;
- `art99_3_segunda_no_mas_exigente`: `segunda_no_mas_exigente`;
- `art101_2_continuidad`: `continuidad_gobierno`;
- `art108_confianza_ante_camara_responsable`: `censura_ante_camara_responsable`;
- `art113_2_constructiva`: `censura_con_candidato`;
- `art113_3_alternativas_previas`: `alternativa_antes_de_votar`;
- `art113_4_veto`: `signatario_vetado`;
- `art115_2_censura_veta_disolucion`: `no_disolucion_con_censura`;
- `art115_3_plazo_positivo`: `disoluciones_separadas`;
- `art115_3_salvedad_99_5`: `automatica_procede`;
- `art116_3_excepcion_acotada`: `duracion_acotada`;
- `art116_5_sin_disolucion`: `no_disolucion_en_estado`;
- `art116_5_sustituto`: `organoCompetente_vigente`;
- `art116_6_responsabilidad_inalterada`: `responsabilidad_inalterada`. -/
def invariantes : List (String × (ReglasGobierno → Bool)) :=
  [("art99_5_plazo_positivo", fun r => r.plazoInvestidura.positivo),
   ("art99_3_segunda_no_mas_exigente", fun r =>
      r.mayoriaInvestidura.implica r.mayoriaInvestiduraSegunda),
   ("art101_2_continuidad", fun r => r.continuaEnFunciones),
   ("art108_confianza_ante_camara_responsable", fun r =>
      r.camaraConfianza == r.relaciones.camaraResponsabilidad),
   ("art113_2_constructiva", fun r => r.censuraRequiereCandidato),
   ("art113_3_alternativas_previas", fun r => r.alternativasPrevias),
   ("art113_4_veto", fun r => r.vetoSignatarios),
   ("art115_2_censura_veta_disolucion", fun r => r.disolucionVetadaPorCensura),
   ("art115_3_plazo_positivo", fun r => r.plazoEntreDisoluciones.positivo),
   ("art115_3_salvedad_99_5", fun r => r.automaticaExentaDePlazo),
   ("art116_3_excepcion_acotada", fun r => r.excepcion.duracionMaxima.isSome),
   ("art116_5_sin_disolucion", fun r => r.disolucionCongresoVetadaEnEstado),
   ("art116_5_sustituto", fun r => r.sustitutoCongreso.isSome),
   ("art116_6_responsabilidad_inalterada", fun r => r.responsabilidadInalterada)]

/-- Invariantes que fallan en `r`. -/
def invariantesRotos (r : ReglasGobierno) : List String :=
  (invariantes.filter (fun p => !p.2 r)).map (·.1)

end ReglasGobierno

/-! ## El texto en vigor: consecuencias -/

theorem invariantes_vigente : vigenteGobierno.invariantesRotos = [] := by decide

/-- Invertir las mayorías del art. 99.3 rompe el invariante de orden. -/
theorem investidura_invertida_rota :
    ({ vigenteGobierno with
        mayoriaInvestidura := .simple
        mayoriaInvestiduraSegunda := .absoluta }).invariantesRotos =
      ["art99_3_segunda_no_mas_exigente"] := by decide

/-- El invariante de orden no exige las mayorías vigentes: una segunda
votación por mayoría de presentes también es menos exigente que la absoluta. -/
theorem investidura_presentes_coherente :
    ({ vigenteGobierno with mayoriaInvestiduraSegunda := .presentes }).invariantesRotos = [] := by
  decide

/-- Llevar la confianza al Senado sin tocar el art. 108 rompe la coherencia. -/
theorem confianza_en_senado_rota :
    ({ vigenteGobierno with camaraConfianza := .senado }).invariantesRotos =
      ["art108_confianza_ante_camara_responsable"] := by decide

theorem excepcion_maximo_sesenta_dias : vigenteGobierno.excepcion.duracionMaxima = some 60 := by
  decide

theorem alarma_sin_maximo : vigenteGobierno.alarma.duracionMaxima = none := by decide

theorem sitio_sin_maximo : vigenteGobierno.sitio.duracionMaxima = none := by decide

/-- El estado de excepción vigente no supera sesenta días. -/
theorem excepcion_vigente_acotada {ctx : ContextoEstado} {v : Vigencia}
    (ht : v.declaracion.tipo = .excepcion)
    (h : vigenteGobierno.vigenciaValida ctx v = true) : v.duracion ≤ 60 := by
  have := vigenteGobierno.duracion_acotada (a := 30) (b := 30) (k := 1)
    (by rw [ht]; rfl) (by rw [ht]; rfl) (by rw [ht]; rfl) h
  omega

/-- **Art. 116.2.** Un estado de alarma de más de quince días tiene prórrogas,
todas autorizadas por la mayoría de los presentes del órgano competente. -/
theorem alarma_prorroga_autorizada {ctx : ContextoEstado} {v : Vigencia}
    (ht : v.declaracion.tipo = .alarma)
    (h : vigenteGobierno.vigenciaValida ctx v = true) (hd : v.duracion > 15) :
    v.prorrogas ≠ [] ∧ ∀ p ∈ v.prorrogas,
      vigenteGobierno.autorizacionValida ctx .presentes p.votacion = true := by
  obtain ⟨hne, hp⟩ := vigenteGobierno.prorroga_autorizada (a := 15) (by rw [ht]; rfl) h hd
  refine ⟨hne, fun p hm => ?_⟩
  obtain ⟨m, hm', ha⟩ := hp p hm
  rw [ht] at hm'
  simp only [ReglasGobierno.reglaEstado, vigenteGobierno, Option.some.injEq] at hm'
  rw [← hm'] at ha
  exact ha

/-- **Art. 116.4.** El estado de sitio lo declara la mayoría absoluta del
órgano competente a propuesta del Gobierno; con el Congreso en mandato, la
votación es del Congreso de la legislatura. -/
theorem sitio_vigente {ctx : ContextoEstado} {d : Declaracion} (ht : d.tipo = .sitio)
    (h : (vigenteGobierno.defectosDeclaracion ctx d).isEmpty = true) :
    d.proponente = .gobierno ∧ ∃ a, d.votacion = some a ∧ a.votacion.mayoriaAbsoluta ∧
      vigenteGobierno.organoCompetente ctx.situacion = some a.organo ∧
      ctx.votacionDe a.organo a.votacion = true := by
  obtain ⟨h₁, -, h₃, -⟩ := vigenteGobierno.declaracion_sin_defectos h
  rw [ht] at h₁ h₃
  refine ⟨h₁, ?_⟩
  obtain ⟨a, ha, ho, hv, hm⟩ := vigenteGobierno.autorizacionValida_spec (h₃ .absoluta rfl)
  exact ⟨a, ha, Mayoria.aprueba_absoluta hm, ho, hv⟩

/-- **Art. 116.5.** En toda situación del Congreso hay un órgano competente:
el Congreso o su Diputación Permanente. -/
theorem organoCompetente_vigente (s : SituacionCongreso) :
    (vigenteGobierno.organoCompetente s).isSome = true := by
  cases s <;> rfl

theorem camaras_reunidas_vigente (p : Bool) : vigenteGobierno.camarasReunidas p true = true := by
  cases p <;> rfl

/-- **Art. 116.6.** Con el texto vigente, la responsabilidad política del
Gobierno ante el Congreso sigue exigible en cualquier estado. -/
theorem responsabilidad_en_estado_vigente (e : EstadoExcepcional) :
    vigenteGobierno.responsabilidadExigibleEn (some e) .congreso .gobierno = true := by
  cases e <;> rfl

/-- Sin bloqueo de la investidura con el texto vigente. -/
theorem investidura_resuelta_vigente (i : Intento) (is : List Intento) {ahora : Instante}
    (h : (i.primeraVotacion.sumarMeses 2).le ahora) :
    (vigenteGobierno.investidura ahora (i :: is)).resuelto = true :=
  vigenteGobierno.investidura_resuelta i is h

/-- Continuidad con el texto vigente. -/
theorem continuidad_vigente (s : SituacionGobierno) (hs : s ≠ .vacante)
    (es : List EventoGobierno) : vigenteGobierno.tras s es ≠ .vacante :=
  vigenteGobierno.continuidad_gobierno rfl s hs es

/-- Una enmienda que suprima el art. 101.2 rompe la continuidad: basta una
dimisión para dejar vacante el Gobierno. -/
theorem sin_101_2_vacante :
    ({ vigenteGobierno with continuaEnFunciones := false }).tras (.pleno 1)
      [.cese .dimision] = .vacante := by
  decide

/-! ## Ejemplos ejecutables y regresiones -/

namespace Ejemplos

/-- Composición de ejemplo: Congreso de 350 Diputados. Los Senadores no
intervienen en estos ejemplos; la cifra es solo un dato de entrada. -/
def camaras : ComposicionCamaras := { diputados := 350, senadores := 265 }

/-- Votación en un Congreso de 350 Diputados. -/
def votos (aFavor enContra : Nat) (presentes : Nat := 350) : Votacion :=
  { miembros := 350, aFavor, presentes, enContra }

def t₀ : Instante := { anio := 2023, mes := 11, dia := 15, hora := 12 }

def intento₁ : Intento := { candidato := 1, primeraVotacion := t₀, primera := votos 179 171 }

def intento₂ : Intento :=
  { candidato := 2, primeraVotacion := t₀, primera := votos 170 165,
    segunda := some (votos 170 165) }

def intento₃ : Intento :=
  { candidato := 3, primeraVotacion := t₀, primera := votos 172 178,
    segunda := some (votos 172 178) }

/-- Investido en primera votación con 179 votos. -/
example : vigenteGobierno.investiduraEn camaras t₀ [intento₁] = .admitido (.investido 1 t₀) := by
  decide

/-- 170 a favor, 165 en contra: falla la primera y triunfa la segunda,
cuarenta y ocho horas después. -/
example : vigenteGobierno.investiduraEn camaras { anio := 2023, mes := 11, dia := 17, hora := 12 }
    [intento₂] = .admitido (.investido 2 { anio := 2023, mes := 11, dia := 17, hora := 12 }) := by
  decide

/-- Sin investidura, el plazo vence a los dos meses de la primera votación. -/
example : vigenteGobierno.investiduraEn camaras { anio := 2023, mes := 12, dia := 1 } [intento₃] =
    .admitido (.pendiente (some { anio := 2024, mes := 1, dia := 15, hora := 12 })) := by decide

example : vigenteGobierno.investiduraEn camaras { anio := 2024, mes := 1, dia := 15, hora := 12 }
    [intento₃] = .admitido (.disolucion { anio := 2024, mes := 1, dia := 15, hora := 12 }) := by
  decide

/-- **Regresión: miembros.** Una votación de 349 miembros no es del Congreso
de 350, aunque tenga quórum y 179 votos. -/
example : vigenteGobierno.investiduraEn camaras t₀
    [{ intento₁ with primera := { miembros := 349, aFavor := 179, enContra := 170 } }] =
    .improcedente [.votacionIndebida] := by decide

/-- **Regresión: Cámara.** Una votación con los miembros del Senado no vale
como votación del Congreso. -/
example : vigenteGobierno.investiduraEn camaras t₀
    [{ intento₁ with primera := { miembros := 265, aFavor := 179, enContra := 86 } }] =
    .improcedente [.votacionIndebida] := by decide

/-- **Regresión: quórum.** Sin la mitad de los Diputados presentes la
votación no vale. -/
example : vigenteGobierno.investiduraEn camaras t₀
    [{ intento₁ with primera := votos 170 0 (presentes := 170) }] =
    .improcedente [.votacionIndebida] := by decide

def intentoTardio : Intento :=
  { candidato := 4, primeraVotacion := { anio := 2023, mes := 11, dia := 22, hora := 12 },
    primera := votos 172 178, segunda := some (votos 172 178) }

/-- Intentos en orden: el plazo corre desde la primera votación, el 15 de
noviembre. -/
example : vigenteGobierno.investiduraEn camaras { anio := 2023, mes := 12, dia := 1 }
    [intento₃, intentoTardio] =
    .admitido (.pendiente (some { anio := 2024, mes := 1, dia := 15, hora := 12 })) := by decide

/-- **Regresión: orden.** La misma lista invertida no se evalúa: con la cabeza
posterior, el plazo correría desde el 22 de noviembre. -/
example : vigenteGobierno.investiduraEn camaras { anio := 2023, mes := 12, dia := 1 }
    [intentoTardio, intento₃] = .improcedente [.desordenados] := by decide

/-- **Regresión: futuro.** Una votación posterior al instante de evaluación
no se evalúa. -/
example : vigenteGobierno.investiduraEn camaras { anio := 2023, mes := 11, dia := 10 } [intento₁] =
    .improcedente [.votacionFutura] := by decide

/-- **Regresión: intento incompleto.** Un intento seguido de otro sin su
segunda votación no se evalúa (art. 99.4). -/
example : vigenteGobierno.investiduraEn camaras { anio := 2023, mes := 12, dia := 1 }
    [{ intento₃ with segunda := none }, intentoTardio] =
    .improcedente [.segundaVotacionOmitida] := by decide

/-- **Regresión: disolución no anticipada.** Si la segunda votación del último
candidato caería después del límite, la disolución llega al vencer el plazo, no
antes. -/
example : vigenteGobierno.investiduraEn camaras { anio := 2024, mes := 1, dia := 14, hora := 13 }
    [intento₃,
      { candidato := 5, primeraVotacion := { anio := 2024, mes := 1, dia := 14, hora := 12 }
        primera := votos 172 178 }] =
    .admitido (.pendiente (some { anio := 2024, mes := 1, dia := 15, hora := 12 })) := by decide

/-- De fecha a fecha: un plazo de dos meses desde el 31 de diciembre de 2023
vence el 29 de febrero de 2024 (bisiesto). -/
example : (Plazo.meses 2).vence { anio := 2023, mes := 12, dia := 31, hora := 9 } =
    { anio := 2024, mes := 2, dia := 29, hora := 9 } := by decide

/-- Art. 113.2: con 350 Diputados bastan 35 firmantes y no 34. -/
example : vigenteGobierno.firmantesCensura.alcanza 35 350 = true := by decide
example : vigenteGobierno.firmantesCensura.alcanza 34 350 = false := by decide

/-- Art. 102.2: la iniciativa exige 88 Diputados de 350. -/
example : vigenteGobierno.acusacionProcede camaras ⟨.traicion, true⟩ (List.range 88)
    (some (votos 176 174)) = true := by decide
example : vigenteGobierno.defectosAcusacion camaras ⟨.traicion, true⟩ (List.range 87)
    (some (votos 176 174)) = [.iniciativaInsuficiente] := by decide

/-- **Regresión: firmantes.** Un promotor repetido no cuenta dos veces. -/
example : vigenteGobierno.defectosAcusacion camaras ⟨.traicion, true⟩ (0 :: List.range 87)
    (some (votos 176 174)) = [.promotoresIndebidos] := by decide

/-- **Regresión: firmantes.** El identificador 350 no es un Diputado de un
Congreso de 350. -/
example : vigenteGobierno.defectosAcusacion camaras ⟨.traicion, true⟩ (350 :: List.range 87)
    (some (votos 176 174)) = [.promotoresIndebidos] := by decide

/-- **Regresión: miembros.** La aprobación ha de votarla el Congreso de la
legislatura. -/
example : vigenteGobierno.defectosAcusacion camaras ⟨.traicion, true⟩ (List.range 88)
    (some { miembros := 400, aFavor := 201, enContra := 199 }) = [.votacionIndebida] := by decide

/-- Fuera del art. 102.2 no hace falta la intervención del Congreso. -/
example : vigenteGobierno.acusacionProcede camaras ⟨.otro, true⟩ [] none = true := by decide

def mocion : MocionCensura :=
  { firmantes := List.range 35, candidato := some 7, presentacion := t₀, periodoSesiones := 1 }

/-- Votada al cuarto día, la moción es prematura. -/
example : vigenteGobierno.votarCensura camaras [] mocion
    { anio := 2023, mes := 11, dia := 19, hora := 12 } (votos 178 172) =
    .inadmisible [.votacionPrematura] := by decide

/-- Votada al quinto día con 178 votos, el candidato queda investido. -/
example : vigenteGobierno.votarCensura camaras [] mocion
    { anio := 2023, mes := 11, dia := 20, hora := 12 } (votos 178 172) = .aprobada (some 7) := by
  decide

/-- Rechazada la moción, sus firmantes no presentan otra en el mismo período. -/
example : vigenteGobierno.votarCensura camaras [⟨List.range 35, 1⟩]
    { mocion with candidato := some 8 }
    { anio := 2023, mes := 11, dia := 20, hora := 12 } (votos 178 172) =
    .inadmisible [.signatarioVetado] := by decide

/-- **Regresión: miembros.** Una votación de 349 miembros no vale en un
Congreso de 350. -/
example : vigenteGobierno.votarCensura camaras [] mocion
    { anio := 2023, mes := 11, dia := 20, hora := 12 }
    { miembros := 349, aFavor := 178, enContra := 171 } = .inadmisible [.votacionIndebida] := by
  decide

/-- **Regresión: firmantes.** Treinta y cinco firmas con una repetida no son
treinta y cinco firmantes. -/
example : vigenteGobierno.votarCensura camaras [] { mocion with firmantes := 0 :: List.range 34 }
    { anio := 2023, mes := 11, dia := 20, hora := 12 } (votos 178 172) =
    .inadmisible [.firmantesIndebidos] := by decide

/-- Alternativa presentada el primer día. -/
def alternativa : MocionCensura :=
  { firmantes := List.range' 100 35, candidato := some 9, periodoSesiones := 1,
    presentacion := { anio := 2023, mes := 11, dia := 16, hora := 12 }, principal := some t₀ }

/-- La alternativa en plazo espera sus propios cinco días. -/
example : vigenteGobierno.votarCensura camaras [] alternativa
    { anio := 2023, mes := 11, dia := 20, hora := 12 } (votos 178 172) =
    .inadmisible [.votacionPrematura] := by decide

example : vigenteGobierno.votarCensura camaras [] alternativa
    { anio := 2023, mes := 11, dia := 21, hora := 12 } (votos 178 172) = .aprobada (some 9) := by
  decide

/-- **Regresión: alternativa tardía.** Presentada al tercer día, la
alternativa es inadmisible. -/
example : vigenteGobierno.votarCensura camaras []
    { alternativa with presentacion := { anio := 2023, mes := 11, dia := 17, hora := 12 } }
    { anio := 2023, mes := 11, dia := 23, hora := 12 } (votos 178 172) =
    .inadmisible [.alternativaFueraDePlazo] := by decide

/-- **Regresión: trámite vinculado.** Del trámite solo queda la alternativa
presentada en plazo. -/
example : vigenteGobierno.alternativasAdmisibles camaras []
    { principal := mocion,
      alternativas := [alternativa,
        { alternativa with presentacion := { anio := 2023, mes := 11, dia := 17, hora := 12 } }] } =
    [alternativa] := by decide

/-- **Regla enmendada.** Si una enmienda suprime el candidato obligatorio, la
censura sin candidato se aprueba, el Gobierno cesa y queda en funciones. -/
example : ({ vigenteGobierno with censuraRequiereCandidato := false }).votarCensura camaras []
    { mocion with candidato := none }
    { anio := 2023, mes := 11, dia := 20, hora := 12 } (votos 178 172) = .aprobada none := by
  decide

example : vigenteGobierno.tras (.pleno 1) (ReglasGobierno.efectosCensura (.aprobada none)) =
    .enFunciones 1 := by decide

/-- Con el texto vigente, la misma moción sin candidato es inadmisible. -/
example : vigenteGobierno.votarCensura camaras [] { mocion with candidato := none }
    { anio := 2023, mes := 11, dia := 20, hora := 12 } (votos 178 172) =
    .inadmisible [.sinCandidato] := by decide

/-- Art. 112: la confianza ha de votarla el Congreso de la legislatura. -/
example : vigenteGobierno.cuestionConfianza camaras true (votos 170 160) = .otorgada := by decide
example : vigenteGobierno.cuestionConfianza camaras true
    { miembros := 349, aFavor := 170, enContra := 160 } = .votacionIndebida := by decide

/-- **Conflicto entre los arts. 99.5 y 116.5.** Vence el plazo de investidura
con un estado de alarma declarado: el art. 99.5 exige disolver y el art.
116.5 lo impide. -/
theorem conflicto_99_5_116_5 :
    vigenteGobierno.investiduraEn camaras { anio := 2024, mes := 1, dia := 15, hora := 12 }
        [intento₃] =
      .admitido (.disolucion { anio := 2024, mes := 1, dia := 15, hora := 12 }) ∧
    vigenteGobierno.impedimentosDisolucion .automatica .cortes
      { ahora := { anio := 2024, mes := 1, dia := 15, hora := 12 }, deliberacionConsejo := false,
        censuraEnTramite := false, ultimaDisolucion := some { anio := 2023, mes := 5, dia := 30 },
        estadoDeclarado := some .alarma } = [.estadoDeclarado] := by
  decide

/-- Art. 116.5: disolver solo el Senado no queda vedado por un estado
declarado. -/
example : vigenteGobierno.disolucionProcede .propuestaPresidente .senado
    { ahora := t₀, deliberacionConsejo := true, censuraEnTramite := false,
      ultimaDisolucion := none, estadoDeclarado := some .alarma } = true := by decide

/-- Art. 115.3: once meses después de la anterior, la propuesta no procede. -/
example : vigenteGobierno.impedimentosDisolucion .propuestaPresidente .congreso
    { ahora := t₀, deliberacionConsejo := true, censuraEnTramite := false,
      ultimaDisolucion := some { anio := 2022, mes := 12, dia := 15 },
      estadoDeclarado := none } = [.antesDeUnAnio] := by decide

/-- Congreso en mandato. -/
def ctx₀ : ContextoEstado := { camaras }

/-- Congreso disuelto; la Diputación Permanente tiene el mínimo de veintiún
miembros del art. 78.1. -/
def ctxDisuelto : ContextoEstado :=
  { camaras, situacion := .disuelto, miembrosDiputacion := some 21 }

def autCongreso (aFavor enContra : Nat) : Option Autorizacion :=
  some { organo := .congreso, votacion := votos aFavor enContra }

def declExcepcion : Declaracion :=
  { tipo := .excepcion, proponente := .gobierno, acordadoEnConsejo := true, dias := 30,
    contenido := [.efectos, .ambitoTerritorial, .duracion], votacion := autCongreso 200 150 }

def prorrogaExcepcion : Prorroga :=
  { proponente := .gobierno, acordadoEnConsejo := true, dias := 30,
    contenido := [.efectos, .ambitoTerritorial, .duracion], votacion := autCongreso 200 150 }

/-- Estado de excepción de 30 días más una prórroga de 30: válido; una
segunda prórroga se rechaza. -/
example : vigenteGobierno.vigenciaValida ctx₀
    { declaracion := declExcepcion, prorrogas := [prorrogaExcepcion] } = true := by decide

example : vigenteGobierno.vigenciaValida ctx₀
    { declaracion := declExcepcion,
      prorrogas := [prorrogaExcepcion, { prorrogaExcepcion with dias := 10 }] } = false := by
  decide

/-- **Regresión: prórroga sin Consejo.** La prórroga del estado de excepción
exige «los mismos requisitos», también el acuerdo en Consejo de Ministros. -/
example : vigenteGobierno.defectosProrroga ctx₀ .excepcion 0
    { prorrogaExcepcion with acordadoEnConsejo := false } = [.sinConsejo] := by decide

/-- **Regresión: prórroga propuesta por otro órgano.** -/
example : vigenteGobierno.defectosProrroga ctx₀ .excepcion 0
    { prorrogaExcepcion with proponente := .congreso } = [.proponenteIndebido] := by decide

/-- **Regresión: prórroga sin determinaciones.** -/
example : vigenteGobierno.defectosProrroga ctx₀ .excepcion 0
    { prorrogaExcepcion with contenido := [.duracion] } = [.contenidoIncompleto] := by decide

/-- **Regresión: órgano.** Disuelto el Congreso, autorizar con una votación
del Congreso es defectuoso; la competente es la Diputación Permanente, cuyas
mayorías se cuentan sobre sus miembros. -/
example : vigenteGobierno.defectosProrroga ctxDisuelto .excepcion 0 prorrogaExcepcion =
    [.organoIndebido] := by decide

example : vigenteGobierno.defectosProrroga ctxDisuelto .excepcion 0
    { prorrogaExcepcion with
      votacion := some { organo := .diputacionPermanente,
                         votacion := { miembros := 21, aFavor := 12, enContra := 9 } } } = [] := by
  decide

/-- **Regresión: miembros de la Diputación.** Una votación de 350 miembros
no es de una Diputación Permanente de 21. -/
example : vigenteGobierno.defectosProrroga ctxDisuelto .excepcion 0
    { prorrogaExcepcion with
      votacion := some { organo := .diputacionPermanente, votacion := votos 200 150 } } =
    [.votacionIndebida] := by decide

/-- **Regresión: prórroga de alarma.** La autorizan los presentes del
Congreso a solicitud del Gobierno; sin autorización no hay prórroga. -/
example : vigenteGobierno.defectosProrroga ctx₀ .alarma 0
    { proponente := .gobierno, acordadoEnConsejo := false, dias := 15,
      votacion := autCongreso 176 160 } = [] := by decide

example : vigenteGobierno.defectosProrroga ctx₀ .alarma 0
    { proponente := .gobierno, acordadoEnConsejo := true, dias := 15, votacion := none } =
    [.sinAutorizacion] := by decide

def declAlarma : Declaracion :=
  { tipo := .alarma, proponente := .gobierno, acordadoEnConsejo := true, dias := 15,
    contenido := [.ambitoTerritorial], cuentaA := some .congreso, reunionInmediata := true }

example : vigenteGobierno.defectosDeclaracion ctx₀ declAlarma = [] := by decide

/-- **Regresión: ámbito territorial.** El decreto de alarma ha de
determinarlo. -/
example : vigenteGobierno.defectosDeclaracion ctx₀ { declAlarma with contenido := [] } =
    [.contenidoIncompleto] := by decide

/-- **Regresión: dar cuenta.** Sin dar cuenta al Congreso reunido
inmediatamente, el decreto es defectuoso. -/
example : vigenteGobierno.defectosDeclaracion ctx₀
    { declAlarma with cuentaA := none, reunionInmediata := false } =
    [.sinDarCuenta, .sinReunionInmediata] := by decide

/-- Disuelto el Congreso, la cuenta se da a la Diputación Permanente. -/
example : vigenteGobierno.defectosDeclaracion ctxDisuelto declAlarma = [.sinDarCuenta] := by decide
example : vigenteGobierno.defectosDeclaracion ctxDisuelto
    { declAlarma with cuentaA := some .diputacionPermanente } = [] := by decide

/-- **Regresión: miembros en el sitio.** Una declaración de sitio votada con
349 miembros no vale en un Congreso de 350. -/
example : vigenteGobierno.defectosDeclaracion ctx₀
    { tipo := .sitio, proponente := .gobierno, acordadoEnConsejo := false, dias := 10,
      contenido := [.ambitoTerritorial, .duracion, .condiciones],
      votacion := some { organo := .congreso,
                         votacion := { miembros := 349, aFavor := 200, enContra := 149 } } } =
    [.votacionIndebida] := by decide

/-! ### Arts. 97, 98, 100 y 103–111 -/

/-- Art. 98.1: Presidente y un Ministro bastan; sin Ministros no hay
Gobierno; los «demás miembros» exigen previsión legal. -/
example : vigenteGobierno.composicionValida [⟨0, .presidente⟩, ⟨1, .ministro⟩] false = true := by
  decide
example : vigenteGobierno.composicionValida [⟨0, .presidente⟩, ⟨1, .vicepresidente⟩] false = false := by
  decide
example : vigenteGobierno.composicionValida
    [⟨0, .presidente⟩, ⟨1, .ministro⟩, ⟨2, .otroMiembro⟩] false = false := by decide
example : vigenteGobierno.composicionValida
    [⟨0, .presidente⟩, ⟨1, .ministro⟩, ⟨2, .otroMiembro⟩] true = true := by decide
example : vigenteGobierno.composicionValida
    [⟨0, .presidente⟩, ⟨1, .presidente⟩, ⟨2, .ministro⟩] false = false := by decide

/-- Art. 98.3: el escaño es compatible; la actividad mercantil no. -/
example : vigenteGobierno.compatible [.mandatoParlamentario, .funcionPublicaDelCargo] = true := by
  decide
example : vigenteGobierno.incompatibles [.mandatoParlamentario, .actividadMercantil] =
    [.actividadMercantil] := by decide

/-- Art. 100: nombra el Rey a propuesta del Presidente; no cabe para el
propio Presidente ni sin propuesta. -/
example : vigenteGobierno.decisionMiembroValida
    ⟨.nombramiento, .ministro, .rey, some .presidenteGobierno⟩ = true := by decide
example : vigenteGobierno.decisionMiembroValida ⟨.separacion, .ministro, .rey, none⟩ = false := by
  decide
example : vigenteGobierno.decisionMiembroValida
    ⟨.nombramiento, .presidente, .rey, some .presidenteGobierno⟩ = false := by decide

/-- Art. 103.3: un criterio ajeno al mérito y la capacidad no es conforme. -/
example : vigenteGobierno.accesoConforme [.merito, .capacidad] = true := by decide
example : vigenteGobierno.accesoConforme [.merito, .ajeno] = false := by decide

/-- Art. 106.2: la fuerza mayor excluye la indemnización. -/
example : vigenteGobierno.indemnizable ⟨true, false, true⟩ = true := by decide
example : vigenteGobierno.indemnizable ⟨true, true, true⟩ = false := by decide

/-- Remisiones: el art. 104.2 exige ley orgánica; el art. 111.1, los
Reglamentos de las Cámaras. -/
example : vigenteGobierno.fuenteSuficiente .fuerzasSeguridad .ley = false := by decide
example : vigenteGobierno.fuenteSuficiente .estadosExcepcionales .leyOrganica = true := by decide
example : vigenteGobierno.fuenteSuficiente .tiempoMinimoControl .ley = false := by decide

/-- Art. 108: responsabilidad solidaria solo ante el Congreso. -/
example : vigenteGobierno.responsabilidadExigible .congreso .gobierno = true := by decide
example : vigenteGobierno.responsabilidadExigible .senado .gobierno = false := by decide
example : vigenteGobierno.responsabilidadExigible .congreso .miembro = false := by decide

/-- Art. 109: la información se pide a través del Presidente de la Cámara. -/
example : vigenteGobierno.solicitudInformacionValida
    ⟨.comision .senado, .autoridadAutonomica, true⟩ = true := by decide
example : vigenteGobierno.solicitudInformacionValida
    ⟨.comision .senado, .autoridadAutonomica, false⟩ = false := by decide

/-- Art. 111: cada miembro está sometido a preguntas; solo la interpelación
da lugar a moción; el mínimo semanal lo fija el Reglamento y ha de ser
positivo. -/
example : vigenteGobierno.sometidoAControl .pregunta .miembro = true := by decide
example : vigenteGobierno.admiteMocion .pregunta = false := by decide
example : vigenteGobierno.semanaConforme none 10 = false := by decide
example : vigenteGobierno.semanaConforme (some 0) 10 = false := by decide

end Ejemplos

end CE78
