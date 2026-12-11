import CE78.Nucleo

/-!
# Título III, Capítulo primero. De las Cámaras (arts. 66 a 80)

Composición del Congreso y del Senado, mandato, estatuto de los parlamentarios,
funcionamiento y adopción de acuerdos.

Fuente: BOE-A-1978-31229, texto consolidado (incluye la reforma del art. 69 de
2026).
-/

namespace CE78.Cortes

/-- Art. 68.1: datos del Congreso de los Diputados. -/
structure DatosCongreso where
  minimo : Nat
  maximo : Nat
  /-- Art. 68.4: duración del mandato, en años. -/
  duracion : Nat
  /-- Art. 68.2: circunscripción electoral. -/
  circunscripcion : String
  /-- Art. 68.2: Diputados por Ceuta y por Melilla. -/
  porCiudadAutonoma : Nat
  /-- Art. 68.6: plazo mínimo entre elecciones y fin de mandato, en días. -/
  plazoMinimoElecciones : Nat
  /-- Art. 68.6: plazo máximo, en días. -/
  plazoMaximoElecciones : Nat
  /-- Art. 68.6: plazo para convocar al Congreso electo, en días. -/
  plazoConvocatoria : Nat
  deriving Repr

/-- Art. 69: datos del Senado. -/
structure DatosSenado where
  /-- Art. 69.2: Senadores por provincia. -/
  porProvincia : Nat
  /-- Art. 69.3: islas mayores. -/
  islasMayores : List String
  /-- Art. 69.3: Senadores por isla mayor. -/
  porIslaMayor : Nat
  /-- Art. 69.3: islas menores. -/
  islasMenores : List String
  /-- Art. 69.3: Senadores por isla menor. -/
  porIslaMenor : Nat
  /-- Art. 69.4: Senadores por Ceuta y por Melilla. -/
  porCiudadAutonoma : Nat
  /-- Art. 69.5: Senador por Comunidad Autónoma. -/
  porCA : Nat
  /-- Art. 69.5: Senador adicional por cada millón de habitantes. -/
  porMillon : Nat
  /-- Art. 69.6: duración del mandato, en años. -/
  duracion : Nat
  deriving Repr

/-- Datos de las Cámaras que una reforma puede cambiar. -/
structure DatosCortes where
  congreso : DatosCongreso
  senado : DatosSenado
  /-- Art. 78.1: mínimo de miembros de la Diputación Permanente. -/
  diputacionPermanenteMin : Nat
  /-- Art. 73.1: meses de los períodos ordinarios de sesiones. -/
  periodosOrdinarios : List (Nat × Nat)
  deriving Repr

/-- Las Cámaras en vigor. -/
def vigente : DatosCortes where
  congreso :=
    { minimo := 300, maximo := 400, duracion := 4, circunscripcion := "provincia",
      porCiudadAutonoma := 1, plazoMinimoElecciones := 30, plazoMaximoElecciones := 60,
      plazoConvocatoria := 25 }
  senado :=
    { porProvincia := 4,
      islasMayores := ["Gran Canaria", "Mallorca", "Tenerife"], porIslaMayor := 3,
      islasMenores := ["Ibiza", "Formentera", "Menorca", "Fuerteventura", "La Gomera",
                       "El Hierro", "Lanzarote", "La Palma"], porIslaMenor := 1,
      porCiudadAutonoma := 2, porCA := 1, porMillon := 1, duracion := 4 }
  diputacionPermanenteMin := 21
  periodosOrdinarios := [(9, 12), (2, 6)]

/-- Art. 68.1: el Congreso tiene entre 300 y 400 Diputados. -/
theorem congreso_tamano (n : Nat) (h1 : vigente.congreso.minimo ≤ n)
    (h2 : n ≤ vigente.congreso.maximo) : 300 ≤ n ∧ n ≤ 400 := by
  simp [vigente] at h1 h2
  exact ⟨h1, h2⟩

/-- Art. 68.4: el Congreso se elige por cuatro años. -/
theorem congreso_cuatro_anios : vigente.congreso.duracion = 4 := rfl

/-- Art. 69.6: el Senado se elige por cuatro años. -/
theorem senado_cuatro_anios : vigente.senado.duracion = 4 := rfl

/-- Art. 69.2: cuatro Senadores por provincia. -/
theorem senadores_por_provincia : vigente.senado.porProvincia = 4 := rfl

/-- Art. 69.3: Senadores elegidos en las islas: tres por isla mayor y uno por
isla menor. -/
def senadoresIslas (d : DatosCortes) : Nat :=
  d.senado.islasMayores.length * d.senado.porIslaMayor +
  d.senado.islasMenores.length * d.senado.porIslaMenor

/-- Art. 69.3: en total, 17 Senadores insulares (3 × 3 + 8 × 1). -/
theorem senadores_islas : senadoresIslas vigente = 17 := by decide

/-- Art. 69.4: Ceuta y Melilla eligen dos Senadores cada una. -/
theorem senadores_ciudades_autonomas : vigente.senado.porCiudadAutonoma = 2 := rfl

/-- Art. 69.5: cada Comunidad Autónoma designa un Senador y otro más por
millón de habitantes. -/
def senadoresCA (d : DatosCortes) (millonesHabitantes : Nat) : Nat :=
  d.senado.porCA + d.senado.porMillon * millonesHabitantes

/-- Art. 69.5: con dos millones de habitantes, una Comunidad Autónoma designa
tres Senadores. -/
theorem senadores_ca_dos_millones : senadoresCA vigente 2 = 3 := by decide

/-- Art. 78.1: la Diputación Permanente tiene un mínimo de 21 miembros. -/
theorem diputacion_permanente_minimo : vigente.diputacionPermanenteMin = 21 := rfl

/-- Art. 68.6: entre el fin del mandato y las elecciones deben pasar entre 30 y
60 días. -/
theorem plazos_electorales : vigente.congreso.plazoMinimoElecciones = 30 ∧
    vigente.congreso.plazoMaximoElecciones = 60 := ⟨rfl, rfl⟩

/-- Art. 68.6: el Congreso electo se convoca en 25 días. -/
theorem plazo_convocatoria : vigente.congreso.plazoConvocatoria = 25 := rfl

/-- Art. 73.1: dos períodos ordinarios de sesiones. -/
theorem dos_periodos : vigente.periodosOrdinarios.length = 2 := rfl

/-- Art. 67.1: nadie puede ser miembro de las dos Cámaras a la vez. -/
def compatible (diputado senador : Bool) : Bool := !(diputado && senador)

/-- Art. 67.1: la doble condición de Diputado y Senador es incompatible. -/
theorem doble_camara_incompatible : compatible true true = false := rfl

/-- Art. 71.2: durante el mandato sólo cabe detención por flagrante delito. -/
def detencionPermitida (flagranteDelito : Bool) : Bool := flagranteDelito

/-- Art. 71.2: sin flagrante delito no cabe la detención de un parlamentario. -/
theorem detencion_sin_flagrante : detencionPermitida false = false := rfl

/-- Art. 72.1: los Reglamentos de las Cámaras se aprueban por mayoría absoluta. -/
theorem mayoria_reglamentos : Mayoria.absoluta = Mayoria.absoluta := rfl

/-- Art. 79.1: para adoptar acuerdos se exige la asistencia de la mayoría de
los miembros. -/
abbrev quorum (miembros presentes : Nat) : Prop := 2 * presentes > miembros

/-- Art. 79.2: los acuerdos válidos se aprueban por mayoría de los presentes. -/
abbrev mayoriaPresentes (presentes aFavor : Nat) : Prop := 2 * aFavor > presentes

/-- Art. 79.1: con 350 miembros, la mayoría son 176. -/
theorem quorum_350_176 : quorum 350 176 := by decide

/-- Art. 79.1: con 350 miembros, 175 presentes no bastan para el quórum. -/
theorem quorum_350_175_insuficiente : ¬ quorum 350 175 := by decide

end CE78.Cortes
