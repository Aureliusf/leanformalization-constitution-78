import CE78.Disolucion

/-! # Contraejemplos a garantías más fuertes que las del texto

Los resultados separan incompatibilidad de lecturas, posibilidad de bloqueo
y ausencia de protección de segundo orden. Ninguno postula un axioma jurídico.
-/
namespace CE78.Tensiones

/-- Arts. 69.2 a 69.4. Sólo el componente insular, sin las ciudades
autónomas ni los senadores de designación autonómica. -/
def escanosInsulares (r : Cortes.Reglas) : Nat :=
  r.mayores.length * r.porIslaMayor + r.menores.length * r.porIslaMenor

/-- Art. 69.2 y 69.3.

INTERPRETACIÓN: se pone a prueba la lectura que exigiría que los escaños
insulares agotasen exactamente el cupo de cuatro por provincia insular.
La regla especial del modelo sustituye ese cupo. La prueba no presupone
cuántas provincias hay ni descarta por aritmética una asignación adicional. -/
theorem islas_no_reparten_cupo :
    escanosInsulares vigente.cortes = 17 ∧
    ¬ ∃ provincias : Nat, provincias * vigente.cortes.porProvincia = escanosInsulares vigente.cortes := by
  have h : escanosInsulares vigente.cortes = 17 := by decide
  refine ⟨h, ?_⟩
  rw [h]
  change ¬ ∃ p : Nat, p * 4 = 17
  omega

/-- Art. 69.2 a 69.5. La lectura especial sí produce un recuento
para cualquier número de provincias no insulares y padrón autonómico. -/
theorem total_senado (p : Nat) (habitantes : List Nat) :
    Cortes.senado vigente.cortes p habitantes =
      p * 4 + 21 + (habitantes.map (Cortes.senadoresAutonomicos vigente.cortes)).sum := by
  change p * 4 + 3 * 3 + 8 * 1 + 2 * 2 + _ = _
  omega

/-- Arts. 14 y 57.1. Comparamos dos aspirantes de la misma línea y grado,
sin exclusiones. El segundo es de más edad.

INTERPRETACIÓN: la neutralidad se prueba como invariancia del orden al
cambiar sólo el sexo de una persona. Aplicar esa exigencia a la Corona
sería una premisa adicional. No se presupone la prevalencia del art. 14
sobre la regla sucesoria especial. -/
def aspirante (varon : Bool) (edad : Nat) : Derechos.Sucesor :=
  { linea := 1, grado := 1, varon, edad }

theorem preferencia_por_sexo (menor mayor : Nat) (h : menor < mayor) :
    Derechos.precede vigente.derechos.corona (aspirante true menor) (aspirante false mayor) = true ∧
    Derechos.precede vigente.derechos.corona (aspirante false menor) (aspirante false mayor) = false ∧
    Derechos.precede vigente.derechos.corona (aspirante false mayor) (aspirante false menor) = true := by
  change true = true ∧ decide (menor > mayor) = false ∧ decide (mayor > menor) = true
  simp [h, Nat.not_lt.mpr (Nat.le_of_lt h)]

/-- Arts. 56.3, 64.1 y 65.1 a 65.2. La libertad de distribución no genera
la misma exención de refrendo que el nombramiento de personal de la Casa. -/
theorem dos_actos_libres :
    Derechos.actoValido vigente.derechos.corona .distribucionCasa none
      { conformeANormas := true } = false ∧
    Derechos.actoValido vigente.derechos.corona .distribucionCasa (some .presidenteGobierno)
      { conformeANormas := true } = true ∧
    Derechos.actoValido vigente.derechos.corona .personalCasa none
      { conformeANormas := true } = true := by decide

/-- Arts. 79.2 y 99.3. Hay quórum. Se mantiene el reparto de votos en
ambas votaciones y se abstienen tres diputados. -/
def conAbstenciones : Cortes.Votacion := ⟨300, 300, 149, 148, true, true⟩

/-- Arts. 79.2 y 99.3. Si el umbral general se aplicara sin la salvedad
de mayorías especiales, el resultado cambiaría. -/
theorem simple_sin_mayoria_presentes :
    Cortes.congresoValido vigente.cortes conAbstenciones.miembros = true ∧
    Cortes.quorum conAbstenciones = true ∧
    Cortes.acuerdo .presentes conAbstenciones = false ∧
    Cortes.investidura vigente.cortes 0 ⟨conAbstenciones, some (48, conAbstenciones)⟩ =
      .nombramientoReal := by decide

/-- Arts. 81.2 y 90.2. El texto inicial fue aprobado por mayoría absoluta.
Se comprueba qué ocurre al levantar el veto con una mayoría menor.

INTERPRETACIÓN: una cuestión es si basta el acuerdo para levantar el veto
y otra si esa votación constituye la final sobre el conjunto del proyecto
orgánico. El contraste no las identifica automáticamente. -/
theorem veto_y_ley_organica :
    Cortes.votacionFinal vigente.cortes true .congreso true ⟨300, 300, 151, 149, true, true⟩ = true ∧
    Cortes.paraSancion vigente.cortes true true true
      (.veto true ⟨240, 240, 121, 119, true, true⟩ 2 conAbstenciones) = some [] ∧
    Cortes.levantaVeto vigente.cortes 1 conAbstenciones = false ∧
    Cortes.votacionFinal vigente.cortes true .congreso true conAbstenciones = false := by decide

/-- Arts. 122.3 y 159.1. Si todos los que no bloquean votan a favor,
esta es la condición exacta para impedir simultáneamente las dos propuestas
parlamentarias en la Cámara considerada. -/
theorem bloqueo_judicial_iff (n bloque : Nat) (hn : 0 < n) (hb : bloque ≤ n) :
    (Justicia.propuesta vigente.justicia.consejo n (n - bloque) = false ∧
     Justicia.propuesta vigente.justicia.tribunal n (n - bloque) = false) ↔
      2 * n < 5 * bloque := by
  change ((decide (0 < n) && decide (n - bloque ≤ n) && true &&
          decide (3 * n ≤ 5 * (n - bloque))) = false ∧
          (decide (0 < n) && decide (n - bloque ≤ n) && true &&
          decide (3 * n ≤ 5 * (n - bloque))) = false) ↔ _
  simp [hn]
  omega

/-- Arts. 68.1, 122.3 y 159.1. Una minoría estricta puede impedir ambas
designaciones en cualquier Congreso permitido, con el mínimo exacto de votos
no favorables. La cifra no implica la existencia de tal bloque político. -/
theorem minoria_bloqueante (n : Nat) (h : Cortes.congresoValido vigente.cortes n = true) :
    ∃ b : Nat, 2 * b < n ∧
      Justicia.propuesta vigente.justicia.consejo n (n-b) = false ∧
      Justicia.propuesta vigente.justicia.tribunal n (n-b) = false ∧
      ∀ k < b, Justicia.propuesta vigente.justicia.consejo n (n-k) = true ∧
        Justicia.propuesta vigente.justicia.tribunal n (n-k) = true := by
  change (decide (300 ≤ n) && decide (n ≤ 400)) = true at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  let b := 2 * n / 5 + 1
  have hmin : 2 * b < n := by unfold b; omega
  have bloquea := (bloqueo_judicial_iff n b (by omega) (by omega)).mpr (by unfold b; omega)
  refine ⟨b, hmin, bloquea.1, bloquea.2, ?_⟩
  intro k hk
  have no := mt (bloqueo_judicial_iff n k (by omega) (by omega)).mp (by unfold b at hk; omega)
  have iguales : Justicia.propuesta vigente.justicia.consejo n (n-k) =
      Justicia.propuesta vigente.justicia.tribunal n (n-k) := rfl
  rw [iguales] at no ⊢
  simp_all

/-- Arts. 167 y 168.1. Enmienda que deja la vía agravada para la revisión
total, eliminando la protección de todas las revisiones parciales.

INTERPRETACIÓN: la primera propuesta afecta directamente al art. 168.
Si se computase la afección indirecta a cada artículo desprotegido,
esa primera propuesta iría por el agravado. -/
def retirarProteccion : Enmienda :=
  ⟨"retirarProteccion", .parcial [168], fun c =>
    { c with reforma := { c.reforma with protegidos := [] } }⟩

/-- Art. 167.1. Apoyo justo de tres quintos en ambas Cámaras. -/
def acuerdo167 : Reforma.Votos := ⟨⟨300, 180⟩, ⟨250, 150⟩⟩

/-- Arts. 166 y 167.1 a 167.3. La hipótesis es que no hubo solicitud
válida dentro del plazo. -/
def por167 (c : Constitucion) (e : Enmienda) : Reforma.Resultado :=
  tramitar c e .gobierno false none (.ordinario acuerdo167 none) { dias := 16 }

/-- Arts. 5 y 168.1. Ejemplo de segunda propuesta protegida originalmente. -/
def cambiarCapital : Enmienda :=
  ⟨"cambiarCapital", .parcial [5], fun c =>
    { c with derechos := { c.derechos with estado :=
      { c.derechos.estado with capital := "Otra villa" } } }⟩

/-- Arts. 5, 166, 167 y 168. Las dos etapas superan el procedimiento
ordinario completo bajo el texto que rige cada una, sin mayoría de dos
tercios ni referéndum. El intento de hacerlo de una vez fracasa. -/
theorem dos_etapas :
    Reforma.ambas vigente.reforma.principio acuerdo167 = false ∧
    por167 vigente cambiarCapital = .tramiteIncorrecto ∧
    por167 vigente retirarProteccion = .ratificada ∧
    por167 (retirarProteccion.aplicar vigente) cambiarCapital = .ratificada ∧
    Reforma.via vigente.reforma (.parcial [168, 5]) = .agravado ∧
    Reforma.via (retirarProteccion.aplicar vigente).reforma .total = .agravado := by decide

/-- Art. 168.1. El cambio alcanza a cada uno de los artículos protegidos
en origen. El segundo paso puede tener cualquier contenido declarado parcial. -/
theorem alcance_doble_reforma (n : Nat) (h : n ∈ vigente.reforma.protegidos)
    (editar : Constitucion → Constitucion) :
    Reforma.via vigente.reforma (.parcial [n]) = .agravado ∧
    por167 (retirarProteccion.aplicar vigente) ⟨"segunda", .parcial [n], editar⟩ = .ratificada := by
  constructor
  · simp [Reforma.via, h]
  · rfl

/-- Arts. 14, 30.2, 53.2 y 168.1. El amparo no implica rigidez agravada.
El art. 14 disfruta además de tutela preferente. -/
theorem amparo_sin_blindaje :
    amparo vigente (Derechos.articulo 14) .defensor true = true ∧
    amparo vigente Derechos.objecion .defensor true = true ∧
    Reforma.via vigente.reforma (.parcial [14, 30]) = .ordinario := by decide

/-- Arts. 99.1 a 99.5. Meses completos desde la renovación del Congreso.
La primera votación puede seguir pendiente.

INTERPRETACIÓN: el plazo del apartado 5 arranca al votar, no al renovarse
el Congreso. La ausencia de una cota en ese reloj no exime del deber de
proponer candidato ni afirma que toda demora esté justificada. -/
def vence99 (r : Cortes.Reglas) (hoy : Nat) (primera : Option Nat) : Bool :=
  primera.any fun inicio => inicio + r.plazoInvestiduraMeses ≤ hoy

/-- Art. 99.5. Cualquier cota propuesta desde la renovación falla incluso
si el primer voto ya se ha celebrado, pero sólo en el mes de la consulta. -/
theorem sin_cota_desde_renovacion (limite : Nat) :
    vence99 vigente.cortes limite none = false ∧
    vence99 vigente.cortes limite (some limite) = false ∧
    vence99 vigente.cortes (limite + 2) (some limite) = true := by
  change false = false ∧ decide (limite + 2 ≤ limite) = false ∧
    decide (limite + 2 ≤ limite + 2) = true
  simp

/-- Art. 99.3 a 99.5. Una propuesta sucesiva que pierde su primer voto
cuando quedan 47 horas no puede ganar el segundo dentro del plazo común,
aunque contase con unanimidad. -/
theorem ultimas_horas :
    Cortes.investidura vigente.cortes 1 ⟨fallida.primera, none⟩ = .repetirVotacion ∧
    ¬ ∃ (demora : Nat) (segunda : Cortes.Votacion), demora ≤ 47 ∧
      Cortes.investidura vigente.cortes 1 ⟨fallida.primera, some (demora, segunda)⟩ =
        .nombramientoReal := by
  exact ⟨by decide, segunda_fuera_de_plazo _ _ _ (by decide) _ (by decide) (by decide)⟩

/-- Art. 116.1 a 116.3. Mantiene ámbito, decreto, comunicación y autorización
congresual en todos los ejemplos de prórroga. -/
def prorrogaAlarma (dias : Nat) : Cortes.Declaracion :=
  { declaracion .alarma with dias, autorizacionCongreso := true }

/-- Art. 116.2. Se comprueba una sola prórroga. La ausencia de máximo
numérico se refiere exclusivamente a la lectura constitucional elegida,
sin prejuzgar límites de ley orgánica o proporcionalidad. -/
theorem alarma_sin_cota (limite : Nat) :
    ∃ dias > limite, Cortes.prorroga vigente.cortes (declaracion .alarma)
      (prorrogaAlarma dias) 0 = true ∧
      Cortes.declaracionValida vigente.cortes (prorrogaAlarma dias) = false := by
  refine ⟨limite + 16, by omega, ?_⟩
  change (true && true && (decide (limite + 16 > 0) && true)) = true ∧
    (decide (limite + 16 > 0) && true &&
      (true && decide (limite + 16 ≤ 15) && true)) = false
  simp

/-- Art. 116.3. Para el estado de excepción sí hay una cota uniforme
para la declaración y su única prórroga igual. -/
theorem excepcion_acotada (a b : Cortes.Declaracion) (n : Nat) (tipo : a.estado = .excepcion)
    (h : Cortes.prorroga vigente.cortes a b n = true) :
    n = 0 ∧ a.dias + b.dias ≤ 60 := by
  simp [Cortes.prorroga, tipo] at h
  have inicial := h.1.1
  have tope : a.dias ≤ 30 := by
    simp [Cortes.declaracionValida, tipo] at inicial
    exact inicial.2.2
  exact ⟨h.2.1.1, by rw [h.2.1.2]; omega⟩

end CE78.Tensiones
