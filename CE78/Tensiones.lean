import CE78.Contrastes

/-! # Informe de tensiones y límites de las garantías
Las filas llevan una proposición demostrada. Las frases resumen sus hipótesis
y no pretenden decidir entre lecturas jurídicas alternativas.
-/
namespace CE78.Tensiones

/-- Arts. 115.3, 116.5 y 168.1. Un representante por situación y por
relación temporal con la última disolución. Cero significa menos de un
año completo, uno representa también todos los intervalos más largos. -/
def escenarios : List (Option Cortes.Estado × Option Nat × Lectura115) :=
  [none, some .alarma, some .excepcion, some .sitio].flatMap fun estado =>
    [none, some 0, some 1].flatMap fun anios =>
      [Lectura115.general, .soloPropuesta].map fun lectura => (estado, anios, lectura)

/-- Arts. 115.3, 116.5 y 168.1. Se conserva el estado y la lectura al
normalizar cualquier número de años completos. -/
theorem escenarios_exhaustivos (s : Option Cortes.Estado) (a : Option Nat) (l : Lectura115) :
    ∃ b, (s, b, l) ∈ escenarios ∧ permite168 vigente s a l = permite168 vigente s b l := by
  have incluye (b : Option Nat) (h : b ∈ [none, some 0, some 1]) :
      (s, b, l) ∈ escenarios := by
    apply List.mem_flatMap.mpr
    refine ⟨s, ?_, List.mem_flatMap.mpr ⟨b, h, List.mem_map.mpr ⟨l, ?_, rfl⟩⟩⟩
    · cases s with
      | none => decide
      | some e => cases e <;> decide
    · cases l <;> decide
  cases a with
  | none => exact ⟨none, incluye _ (by decide), rfl⟩
  | some n =>
    cases n with
    | zero => exact ⟨some 0, incluye _ (by decide), rfl⟩
    | succ n =>
      refine ⟨some 1, incluye _ (by decide), ?_⟩
      have intervalo : vigente.cortes.intervaloDisolucionAnios = 1 := rfl
      simp [permite168, intervalo]

/-- Arts. 115.3, 116.5 y 168.1. Recuento de combinaciones del modelo,
sin significado probabilístico. -/
def bloqueos168 := escenarios.filter fun (s, a, l) =>
  sinSalida (exige168 vigente principio) (permite168 vigente s a l)

theorem recuento168 :
    escenarios.length = 24 ∧ bloqueos168.length = 19 ∧
    (bloqueos168.filter (fun x => x.1.isNone)) = [(none, some 0, Lectura115.general)] := by
  decide

/-- Arts. 122.3 y 159.1. Frontera de bloqueo para una Cámara de 350 miembros. -/
theorem frontera350 :
    Cortes.congresoValido vigente.cortes 350 = true ∧
    Justicia.propuesta vigente.justicia.consejo 350 (350-140) = true ∧
    Justicia.propuesta vigente.justicia.tribunal 350 (350-140) = true ∧
    Justicia.propuesta vigente.justicia.consejo 350 (350-141) = false ∧
    Justicia.propuesta vigente.justicia.tribunal 350 (350-141) = false := by decide

/-- Art. 168.1. Número de artículos distintos expuestos en la segunda etapa. -/
theorem numero_protegidos :
    vigente.reforma.protegidos.eraseDups.length = 34 ∧
    vigente.reforma.protegidos.length = 34 := by decide

/-- Clasificación del resultado por el tipo de premisa examinada. -/
inductive Tipo where
  | conflicto | plazo | umbral | interpretacion | proteccion

/-- Cada fila conserva el enunciado exacto y su prueba verificada por Lean. -/
structure Hallazgo where
  tipo : Tipo
  citas : String
  resumen : String
  teorema : Lean.Name
  enunciado : Prop
  prueba : enunciado

/-- Registro de resultados del texto vigente. -/
def hallazgos : List Hallazgo := [
  ⟨.conflicto, "99.5 y 116.5",
    "Si la disolución se exige al vencer los dos meses, cualquiera de los tres estados impide ejecutarla. El aplazamiento elimina el choque.",
    ``conflicto99, _, conflicto99⟩,
  ⟨.conflicto, "116.5, 168.1 y 169",
    "Si un estado sobreviene tras la iniciativa y se aprueba el principio durante su vigencia, no cabe cumplir a la vez la disolución inmediata y su prohibición.",
    ``conflicto168, _, conflicto168⟩,
  ⟨.conflicto, "115.3 y 168.1",
    "Sin estado excepcional, hay choque antes de un año sólo si el límite del art. 115.3 se extiende fuera de la disolución a propuesta presidencial.",
    ``conflicto_anual_iff, _, conflicto_anual_iff⟩,
  ⟨.plazo, "99.1 a 99.5",
    "El reloj de dos meses no da por sí solo una fecha límite contada desde la renovación del Congreso.",
    ``sin_cota_desde_renovacion, _, sin_cota_desde_renovacion⟩,
  ⟨.plazo, "99.3 a 99.5",
    "Si quedan 47 horas y falla el primer voto de una propuesta sucesiva, su segunda votación no cabe antes del vencimiento.",
    ``ultimas_horas, _, ultimas_horas⟩,
  ⟨.plazo, "116.2 y 116.3",
    "Sin trasladar el límite inicial a la prórroga de alarma autorizada, no se obtiene cota numérica. La excepción con prórroga igual suma como máximo 60 días.",
    ``alarma_sin_cota, _, alarma_sin_cota⟩,
  ⟨.umbral, "68.1, 122.3 y 159.1",
    "Más de dos quintos pueden bloquear ambas propuestas judiciales de una Cámara. En un Congreso de 350 bastan 141 y no bastan 140 si el resto vota a favor.",
    ``bloqueo_judicial_iff, _, bloqueo_judicial_iff⟩,
  ⟨.interpretacion, "69.2 y 69.3",
    "Los 17 escaños insulares no pueden agotar exactamente cuatro por provincia. La regla insular especial evita esa exigencia.",
    ``islas_no_reparten_cupo, _, islas_no_reparten_cupo⟩,
  ⟨.interpretacion, "79.2 y 99.3",
    "Con 149 votos a favor, 148 en contra y tres abstenciones se obtiene confianza en segunda votación sin mayoría de presentes.",
    ``simple_sin_mayoria_presentes, _, simple_sin_mayoria_presentes⟩,
  ⟨.interpretacion, "81.2 y 90.2",
    "Levantar un veto por mayoría simple tras dos meses puede no satisfacer la mayoría absoluta de la votación final orgánica si se identifican ambos actos.",
    ``veto_y_ley_organica, _, veto_y_ley_organica⟩,
  ⟨.interpretacion, "14 y 57.1",
    "En la misma línea y grado, cambiar sólo el sexo puede invertir el orden sucesorio. La prueba no decide la aplicación del principio de igualdad a la Corona.",
    ``preferencia_por_sexo, _, preferencia_por_sexo⟩,
  ⟨.interpretacion, "56.3, 64.1 y 65",
    "En la lectura literal del refrendo, la libre distribución de la dotación y el libre nombramiento del personal tienen distinto régimen de firma.",
    ``dos_actos_libres, _, dos_actos_libres⟩,
  ⟨.proteccion, "14, 30.2, 53.2 y 168.1",
    "La igualdad y la objeción de conciencia tienen amparo sin que su reforma aislada active el procedimiento agravado.",
    ``amparo_sin_blindaje, _, amparo_sin_blindaje⟩,
  ⟨.proteccion, "5, 167 y 168",
    "Si sólo cuenta la afección directa, dos reformas ordinarias sin peticiones de referéndum permiten cambiar la capital. La propuesta conjunta exige el agravado.",
    ``dos_etapas, _, dos_etapas⟩,
  ⟨.proteccion, "167 y 168.1",
    "Tras retirar la lista por el art. 167, la segunda etapa ordinaria alcanza a cualquiera de los 34 artículos protegidos en origen. La revisión total sigue agravada.",
    ``alcance_doble_reforma, _, alcance_doble_reforma⟩]

end CE78.Tensiones
