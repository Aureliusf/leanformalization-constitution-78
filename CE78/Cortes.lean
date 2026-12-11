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
  /-- Art. 72.1: mayoría para aprobar los Reglamentos. -/
  mayoriaReglamento : Mayoria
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
  mayoriaReglamento := Mayoria.absoluta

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

/-- Art. 79.1: para adoptar acuerdos se exige la asistencia de la mayoría de
los miembros. -/
abbrev quorum (miembros presentes : Nat) : Prop := 2 * presentes > miembros

/-- Art. 79.2: los acuerdos válidos se aprueban por mayoría de los presentes. -/
abbrev mayoriaPresentes (presentes aFavor : Nat) : Prop := 2 * aFavor > presentes

/-- Art. 79.1: si hay quórum con `p` presentes, también lo hay con más. -/
theorem quorum_mono {m p q : Nat} (h : quorum m p) (hpq : p ≤ q) : quorum m q := by
  unfold quorum at h ⊢
  omega

/-- Art. 79.1: con 350 miembros, la mayoría son 176. -/
theorem quorum_350_176 : quorum 350 176 := by decide

/-- Art. 79.1: con 350 miembros, 175 presentes no bastan para el quórum. -/
theorem quorum_350_175_insuficiente : ¬ quorum 350 175 := by decide


/-! ## Composición, estatuto y funcionamiento (arts. 66, 70, 74 a 77) -/

/-- Art. 66.1: las Cortes Generales se componen de Congreso y Senado. -/
inductive Camara where
  | congreso
  | senado

/-- Art. 66.1: las Cortes son bicamerales. -/
def camaras : List Camara := [.congreso, .senado]

/-- Art. 66.1: dos Cámaras. -/
theorem dos_camaras : camaras.length = 2 := rfl

/-- Art. 66.2: funciones de las Cortes Generales. -/
def funcionesCortes : List String :=
  ["potestad legislativa", "aprobar los Presupuestos", "controlar la acción del Gobierno"]

/-- Art. 66.2: las Cortes ejercen la potestad legislativa. -/
theorem potestad_legislativa : "potestad legislativa" ∈ funcionesCortes := by decide

/-- Art. 66.3: las Cortes son inviolables. -/
def cortesInviolables : Bool := true

/-- Art. 66.3: inviolabilidad de las Cortes. -/
theorem inviolabilidad : cortesInviolables = true := rfl

/-- Art. 70.1: causas de inelegibilidad e incompatibilidad. -/
inductive Inelegible where
  | miembrosTribunalConstitucional
  | altosCargosAdministracion
  | defensorDelPueblo
  | magistradosJuecesFiscales
  | militaresPolicias
  | juntasElectorales
  | miembrosGobierno

/-- Art. 70.1: ¿es inelegible? Los miembros del Gobierno son la excepción
expresa del art. 70.1 b). -/
def inelegible : Inelegible → Bool
  | .miembrosGobierno => false
  | _ => true

/-- Art. 70.1 a): los miembros del Tribunal Constitucional son inelegibles. -/
theorem inelegible_tc : inelegible .miembrosTribunalConstitucional = true := rfl

/-- Art. 70.1 b): los miembros del Gobierno no lo son. -/
theorem gobierno_elegible : inelegible .miembrosGobierno = false := rfl

/-- Art. 72.1: la aprobación de los Reglamentos exige mayoría absoluta, que implica
mayoría simple si los votos emitidos caben en la Cámara. -/
theorem reglamento_aprobado {v : Votacion} (he : v.aFavor + v.enContra ≤ v.miembros)
    (h : v.cumple vigente.mayoriaReglamento) : v.mayoriaSimple := by
  simp only [vigente, Votacion.cumple, Votacion.mayoriaAbsoluta, Votacion.mayoriaSimple] at h ⊢
  omega

/-- Art. 72.2: las sesiones conjuntas las preside el Presidente del Congreso. -/
def presideSesionesConjuntas : String := "Presidente del Congreso"

/-- Art. 72.2: el Presidente del Congreso preside las sesiones conjuntas. -/
theorem presidencia_conjunta : presideSesionesConjuntas = "Presidente del Congreso" := rfl

/-- Art. 72.2: el Reglamento de las Cortes Generales se aprueba por mayoría
absoluta de cada Cámara. -/
def mayoriaReglamentoCortes : Mayoria := Mayoria.absoluta

/-- Art. 72.2: la mayoría es absoluta. -/
theorem reglamento_cortes : mayoriaReglamentoCortes = Mayoria.absoluta := rfl

/-- Art. 72.3: los Presidentes de las Cámaras ejercen los poderes
administrativos y las facultades de policía en sus sedes. -/
def presidentesPoderSedes : Bool := true

/-- Art. 72.3: sí ejercen esos poderes. -/
theorem poderes_sedes : presidentesPoderSedes = true := rfl

/-- Art. 74.1: las Cámaras se reúnen en sesión conjunta para las competencias no
legislativas del Título II. -/
def sesionConjuntaTituloII : Bool := true

/-- Art. 74.1: hay sesión conjunta para el Título II. -/
theorem sesion_conjunta : sesionConjuntaTituloII = true := rfl

/-- Art. 74.2: en caso de desacuerdo entre Senado y Congreso decide el Congreso
por mayoría absoluta. -/
def mayoriaDecideCongreso : Mayoria := .absoluta

/-- Art. 74.2: la mayoría que decide es absoluta. -/
theorem decide_absoluta : mayoriaDecideCongreso = .absoluta := rfl

/-- Art. 75.3: materias no delegables en Comisiones Legislativas. -/
inductive MateriaNoDelegable where
  | reformaConstitucional
  | cuestionesInternacionales
  | leyesOrganicasYBases
  | presupuestosGenerales

/-- Art. 75.3: ¿puede delegarse la aprobación de esta materia?
INTERPRETACIÓN: se excluyen las cuatro materias enumeradas; el resto sí puede. -/
def delegable : MateriaNoDelegable → Bool
  | _ => false

/-- Art. 75.3: la reforma constitucional no se delega. -/
theorem reforma_no_delegable : delegable .reformaConstitucional = false := rfl

/-- Art. 76.1: las conclusiones de las Comisiones de investigación no son
vinculantes para los Tribunales. -/
def conclusionesVinculantes : Bool := false

/-- Art. 76.1: no vinculan a los Tribunales. -/
theorem conclusiones_no_vinculantes : conclusionesVinculantes = false := rfl

/-- Art. 76.2: es obligatorio comparecer a requerimiento de las Cámaras. -/
def comparecenciaObligatoria : Bool := true

/-- Art. 76.2: comparecencia obligatoria. -/
theorem comparecencia_obligatoria : comparecenciaObligatoria = true := rfl

/-- Art. 77.1: las peticiones se presentan siempre por escrito. -/
def peticionPorEscrito : Bool := true

/-- Art. 77.1: las manifestaciones ciudadanas directas están prohibidas. -/
def manifestacionDirectaPermitida : Bool := false

/-- Art. 77.1: peticiones por escrito y manifestaciones directas prohibidas. -/
theorem peticiones : peticionPorEscrito = true ∧ manifestacionDirectaPermitida = false :=
  ⟨rfl, rfl⟩

/-- Art. 77.2: el Gobierno debe explicarse sobre las peticiones cuando las
Cámaras lo exijan. -/
def gobiernoDebeExplicarse (loExigenLasCámaras : Bool) : Bool := loExigenLasCámaras

/-- Art. 77.2: si las Cámaras lo exigen, el Gobierno se explica. -/
theorem gobierno_explica : gobiernoDebeExplicarse true = true := rfl


/-- Art. 80: las sesiones plenarias son públicas salvo acuerdo en contrario de
la Cámara, adoptado por mayoría absoluta o con arreglo al Reglamento. -/
def sesionPublica (acuerdoContrario mayoriaAbsoluta reglamento : Bool) : Bool :=
  !(acuerdoContrario && (mayoriaAbsoluta || reglamento))

/-- Art. 80: por defecto, sesión pública. -/
theorem sesion_publica_por_defecto : sesionPublica false false false = true := rfl

/-- Art. 80: el acuerdo en contrario por mayoría absoluta hace la sesión
secreta. -/
theorem sesion_secreta_con_absoluta : sesionPublica true true false = false := rfl

/-- Art. 80: el acuerdo en contrario con arreglo al Reglamento también. -/
theorem sesion_secreta_por_reglamento : sesionPublica true false true = false := rfl

/-- Art. 80: sin acuerdo en contrario, la sesión es pública aunque haya mayoría
absoluta o Reglamento. -/
theorem sesion_publica_sin_acuerdo : sesionPublica false true true = true := rfl
end CE78.Cortes
