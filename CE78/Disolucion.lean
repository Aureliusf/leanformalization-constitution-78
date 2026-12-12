import CE78.Comprobador

/-! # Cuándo se puede ejecutar una disolución exigida por la Constitución

Se comparan deber y permiso en un mismo instante. La cuantificación sobre
las dos decisiones (disolver o no hacerlo ahora) evita confundir una mera
denegación con la ausencia de toda actuación compatible. Las hipótesis
temporales se indican por separado para cada supuesto.
-/
namespace CE78.Tensiones

/-- Compatibilidad de una decisión con la obligación y el permiso de actuar ahora. -/
def compatible (exigida permitida ejecutar : Bool) : Bool :=
  (!exigida || ejecutar) && (!ejecutar || permitida)

/-- Se agotan las dos opciones en el instante considerado. -/
def sinSalida (exigida permitida : Bool) : Bool :=
  !compatible exigida permitida true && !compatible exigida permitida false

theorem sinSalida_iff (e p : Bool) :
    sinSalida e p = true ↔ ¬ ∃ actuar, compatible e p actuar = true := by
  cases e <;> cases p <;> decide

/-- Art. 116.2 a 116.4. Ejemplos de declaraciones válidas. Se supone que
cada una está vigente al tomar la decisión, sin exigir que dure los dos meses. -/
def declaracion : Cortes.Estado → Cortes.Declaracion
  | .alarma => {
      estado := .alarma, dias := 15, ambito := true, decretoConsejo := true,
      cuentaInmediataCongreso := true }
  | .excepcion => {
      estado := .excepcion, dias := 30, ambito := true, decretoConsejo := true,
      autorizacionCongreso := true, efectosYDuracionExpresos := true }
  | .sitio => {
      estado := .sitio, dias := 10, ambito := true, propuestaGobierno := true,
      condicionesCongreso := true, votacionCongreso := some ⟨300, 300, 151, 149, true, true⟩ }

theorem declaraciones_validas (s : Cortes.Estado) :
    (declaracion s).estado = s ∧ Cortes.declaracionValida vigente.cortes (declaracion s) = true := by
  cases s <;> decide

/-- Art. 99.3 a 99.5. Dos votaciones válidas sin confianza. El último
recuento de esta propuesta cae dentro del primer mes. -/
def fallida : Cortes.Propuesta :=
  ⟨⟨300, 300, 140, 160, true, true⟩, some (48, ⟨300, 300, 140, 160, true, true⟩)⟩

/-- Arts. 99.5, 115.3 y 116.5. Se dan por satisfechos decreto, fecha electoral
y refrendo. La disolución anterior no impide la del art. 99.5.

INTERPRETACIÓN: se exige ejecutar la disolución al vencimiento. El art. 99.5
no usa «inmediata». La alternativa de aplazar su ejecución hasta el cese
del estado se prueba separadamente. -/
def choque99 (c : Constitucion) (meses : Nat) (historial : List (Nat × Cortes.Propuesta))
    (estado : Option Cortes.Estado) : Bool :=
  sinSalida (Cortes.procesoInvestidura c.cortes meses historial == .disolucionYElecciones)
    (Cortes.puedeDisolver c.cortes estado (some 0) true true .investiduraFallida)

theorem conflicto99_general (c : Constitucion) (meses : Nat)
    (historial : List (Nat × Cortes.Propuesta)) (s : Cortes.Estado)
    (h : Cortes.procesoInvestidura c.cortes meses historial = .disolucionYElecciones) :
    choque99 c meses historial (some s) = true ∧ choque99 c meses historial none = false := by
  unfold choque99
  rw [h]
  exact ⟨rfl, rfl⟩

theorem conflicto99 (s : Cortes.Estado) :
    Cortes.congresoValido vigente.cortes fallida.primera.miembros = true ∧
    Cortes.investidura vigente.cortes 0 fallida = .nuevaPropuesta ∧
    choque99 vigente 1 [(0, fallida)] (some s) = false ∧
    choque99 vigente 2 [(0, fallida)] (some s) = true ∧
    choque99 vigente 2 [(0, fallida)] none = false := by
  cases s <;> decide

/-- Arts. 99.5 y 116.5. Si se difiere la ejecución, abstenerse ahora y
disolver al cesar el estado satisface los permisos en ambos momentos.
El resultado no atribuye al texto una regla expresa de aplazamiento. -/
theorem aplazamiento99 (s : Cortes.Estado) :
    compatible false (Cortes.puedeDisolver vigente.cortes (some s) (some 0)
      true true .investiduraFallida) false = true ∧
    compatible true (Cortes.puedeDisolver vigente.cortes none (some 0)
      true true .investiduraFallida) true = true := by
  exact ⟨rfl, rfl⟩

/-- Arts. 166, 168.1 y 169. Revisión total iniciada en paz, antes de
declararse el estado. Se examina el instante de aprobación del principio.
No se presupone la elección ni la votación de las futuras Cámaras. -/
def exige168 (c : Constitucion) (v : Reforma.Votos) : Bool :=
  iniciativaReforma c .gobierno && Reforma.permiteInicio c.reforma false false &&
  Reforma.via c.reforma .total == .agravado && camarasPosibles c.cortes v &&
  Reforma.ambas c.reforma.principio v

/-- Art. 168.1. Recuento hipotético del principio de revisión. -/
def principio : Reforma.Votos := ⟨⟨300, 200⟩, ⟨240, 160⟩⟩

/-- Arts. 115.3 y 168.1.

INTERPRETACIÓN: se contrastan la prohibición general de nueva disolución,
con la única excepción expresa del art. 99.5, y su aplicación limitada a
la propuesta del Presidente del art. 115.1. En la segunda lectura el año
de espera no se exige a la revisión constitucional. -/
inductive Lectura115 where
  | general | soloPropuesta
  deriving DecidableEq

/-- Arts. 115.3, 116.5 y 168.1. La prohibición durante el estado se aplica
con cualquiera de las dos lecturas del intervalo anual. -/
def permite168 (c : Constitucion) (estado : Option Cortes.Estado)
    (anios : Option Nat) (lectura : Lectura115) : Bool :=
  estado.isNone && (lectura == .soloPropuesta ||
    !anios.any (· < c.cortes.intervaloDisolucionAnios))

/-- Arts. 116.5, 168.1 y 169.

INTERPRETACIÓN: la declaración posterior al inicio permite votar el principio
durante el estado. No se supone una suspensión tácita de la tramitación.
Una vez aprobado, la disolución sí es expresamente inmediata. -/
theorem conflicto168 (s : Cortes.Estado) (l : Lectura115) :
    Reforma.permiteInicio vigente.reforma false true = false ∧
    exige168 vigente principio = true ∧
    ¬ ∃ actuar, compatible (exige168 vigente principio)
      (permite168 vigente (some s) none l) actuar = true := by
  refine ⟨by decide, by decide, (sinSalida_iff ..).mp ?_⟩
  rfl

/-- Arts. 116.5 y 168.1 a 168.2. Ningún expediente posterior subsana
una disolución durante la vigencia del estado en la vía agravada. -/
theorem expediente168_bloqueado (r : Reforma.Reglas) (a : Reforma.Revision)
    (h : a.estado116AlDisolver = true) : Reforma.viaAgravada r a = false := by
  simp [Reforma.viaAgravada, h]

theorem conflicto_anual_iff (anios : Nat) (l : Lectura115) :
    sinSalida (exige168 vigente principio) (permite168 vigente none (some anios) l) = true ↔
      l = .general ∧ anios < vigente.cortes.intervaloDisolucionAnios := by
  have h : exige168 vigente principio = true := by decide
  rw [h]
  cases l <;> simp [sinSalida, compatible, permite168]

/-- Arts. 99.3 y 99.5. Horas que quedan desde la primera votación de
una propuesta sucesiva hasta el vencimiento común del proceso.

INTERPRETACIÓN: el segundo voto debe poder celebrarse antes del vencimiento.
Incluso admitiéndolo en el instante exacto, la incompatibilidad subsiste
si quedan estrictamente menos horas que la separación exigida. No se
convierte la duración de dos meses a un número fijo de días. -/
theorem segunda_fuera_de_plazo (r : Cortes.Reglas) (meses restan : Nat)
    (h : restan < r.segundaHoras) (v : Cortes.Votacion)
    (primeraFallida : r.votar r.primera v = false)
    (antes : meses < r.plazoInvestiduraMeses) :
    ¬ ∃ (demora : Nat) (segunda : Cortes.Votacion), demora ≤ restan ∧
      Cortes.investidura r meses ⟨v, some (demora, segunda)⟩ = .nombramientoReal := by
  rintro ⟨demora, segunda, plazo, gana⟩
  have distinta : demora ≠ r.segundaHoras := by omega
  simp [Cortes.investidura, Nat.not_le.mpr antes, primeraFallida, distinta] at gana

end CE78.Tensiones
