import CE78.Comun

/-!
# Título III, Capítulos primero a tercero. De las Cortes Generales (arts. 66-96)

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`),
leído con `scripts/texto 66-96`. El art. 69 está en la redacción de la Reforma
de 19 de mayo de 2026 (BOE-A-2026-10881).

Las reglas viven como datos en `CE78.ReglasCortes`; `CE78.vigenteCortes` es el
texto en vigor. Las funciones del checker reciben las reglas como parámetro, de
modo que una enmienda que cambie una cifra (escaños, mayorías, plazos, firmas)
cambia el resultado sin tocar el código.

Contenido:

* composición y mandato de las Cámaras (arts. 67-70);
* mayorías, quórum, sesiones y Diputación Permanente (arts. 72-75, 78-80);
* ley orgánica, delegación legislativa y Decretos-leyes (arts. 81-86);
* iniciativa legislativa y procedimiento legislativo hasta la sanción
  (arts. 87-91), como máquina de estados con teorema de terminación;
* referéndum consultivo y tratados internacionales (arts. 92-96).

Toda votación se comprueba contra la composición de la legislatura
(`ComposicionCamaras`): el recuento debe pertenecer a la Cámara indicada, que a
su vez debe tener un tamaño constitucional (art. 68.1 para el Congreso, mínimo
del art. 69.3-4 para el Senado). Las funciones sobre `Umbral` solo comparan
cifras y presuponen esa comprobación.

Las decisiones de lectura están marcadas `INTERPRETACIÓN`, una por párrafo.
-/

namespace CE78

namespace Cortes

/-! ## Calendario

Auxiliares sin cita: los plazos de los arts. 68, 86, 90 y 91 se cuentan en días
naturales o en meses, y los meses no tienen longitud fija. -/

/-- Fecha del calendario gregoriano. Auxiliar. -/
structure Fecha where
  anio : Nat
  mes : Nat
  dia : Nat
  deriving Repr, DecidableEq

namespace Fecha

/-- Año bisiesto del calendario gregoriano. Auxiliar. -/
def esBisiesto (a : Nat) : Bool :=
  (a % 4 == 0 && a % 100 != 0) || a % 400 == 0

/-- Días del mes `m` del año `a`. Auxiliar. -/
def diasDelMes (a m : Nat) : Nat :=
  match m with
  | 2 => if esBisiesto a then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- La fecha existe en el calendario. Auxiliar. -/
def valida (f : Fecha) : Bool :=
  1 ≤ f.mes && f.mes ≤ 12 && 1 ≤ f.dia && f.dia ≤ diasDelMes f.anio f.mes

/-- Días de los años completos anteriores a `a`. Auxiliar. -/
def diasAntesDelAnio (a : Nat) : Nat :=
  let y := a - 1
  365 * y + y / 4 - y / 100 + y / 400

/-- Días de los meses completos anteriores a `m` en el año `a`. Auxiliar. -/
def diasAntesDelMes (a m : Nat) : Nat :=
  ((List.range (m - 1)).map (fun i => diasDelMes a (i + 1))).sum

/-- Número de día absoluto: dos fechas válidas se comparan por su ordinal y
`f.ordinal + n` es el día `n` posterior a `f`. Auxiliar. -/
def ordinal (f : Fecha) : Nat :=
  diasAntesDelAnio f.anio + diasAntesDelMes f.anio f.mes + f.dia

/-- Suma de `n` meses de fecha a fecha.

INTERPRETACIÓN: si el mes de llegada no tiene el día de partida (31 de enero
más un mes), el plazo vence el último día de ese mes. Se rechaza desbordar al
mes siguiente (3 de marzo), que alargaría el plazo más allá de los meses
fijados por la Constitución. -/
def sumarMeses (f : Fecha) (n : Nat) : Fecha :=
  let m := f.mes - 1 + n
  let anio := f.anio + m / 12
  let mes := m % 12 + 1
  { anio, mes, dia := min f.dia (diasDelMes anio mes) }

end Fecha

/-- Plazo constitucional, en días naturales o en meses. Auxiliar. -/
inductive Plazo where
  | dias (n : Nat)
  | meses (n : Nat)
  deriving Repr, DecidableEq

/-- Último día (ordinal) de un plazo que empieza a contar en `inicio`.

INTERPRETACIÓN: un plazo de `n` días "siguientes" a un hecho vence el día `n`
posterior a ese hecho (arts. 68.6, 86.2, 91). Se rechaza contar el día del hecho
como primer día del plazo, que lo acortaría en uno. -/
def Plazo.vencimiento : Plazo → Fecha → Nat
  | .dias n, f => f.ordinal + n
  | .meses n, f => (f.sumarMeses n).ordinal

/-- El acto de fecha `acto` cae dentro del plazo que empieza en `inicio`: no
antes del hecho que abre el plazo ni después de su vencimiento. Un acto con
fecha anterior al inicio no está "dentro" del plazo, aunque su ordinal no
supere el vencimiento. Auxiliar. -/
def Plazo.dentro (p : Plazo) (inicio acto : Fecha) : Bool :=
  inicio.valida && acto.valida &&
    inicio.ordinal ≤ acto.ordinal && acto.ordinal ≤ p.vencimiento inicio

/-! ## Mayorías como datos -/

/-- Fracción con la que se compara un recuento: `parte / total` debe superar
(`estricto`) o alcanzar `numerador / denominador`. Auxiliar. -/
structure Fraccion where
  numerador : Nat
  denominador : Nat
  estricto : Bool
  deriving Repr, DecidableEq

/-- Comparación sin división: `parte / total > n / d` o `≥`. Auxiliar. -/
def Fraccion.supera (f : Fraccion) (parte total : Nat) : Bool :=
  if f.estricto then f.denominador * parte > f.numerador * total
  else f.denominador * parte ≥ f.numerador * total

/-- Sobre qué se cuenta una mayoría. Auxiliar. -/
inductive BaseComputo where
  /-- Miembros de derecho de la Cámara (mayoría absoluta, arts. 72, 80, 81.2). -/
  | miembros
  /-- Miembros presentes (art. 79.2). -/
  | presentes
  /-- Votos emitidos, favorables más contrarios (mayoría simple, art. 90.2). -/
  | emitidos
  deriving Repr, DecidableEq

/-- Mayoría exigida para un acuerdo: una fracción sobre una base. Guardar las
mayorías como `Umbral` permite que una enmienda las cambie. Auxiliar. -/
structure Umbral where
  base : BaseComputo
  fraccion : Fraccion
  deriving Repr, DecidableEq

namespace Umbral

/-- Total sobre el que se cuenta la mayoría. Auxiliar. -/
def total (u : Umbral) (v : Votacion) : Nat :=
  match u.base with
  | .miembros => v.miembros
  | .presentes => v.presentes
  | .emitidos => v.aFavor + v.enContra

/-- La votación alcanza la mayoría. Auxiliar. -/
def cumple (u : Umbral) (v : Votacion) : Bool :=
  u.fraccion.supera v.aFavor (u.total v)

/-- Mayoría absoluta: más de la mitad de los miembros de derecho (arts. 72.1,
73.2, 74.2, 80, 81.2, 90.2). -/
def mayoriaAbsoluta : Umbral := ⟨.miembros, ⟨1, 2, true⟩⟩

/-- Art. 79.2: "la mayoría de los miembros presentes". -/
def mayoriaPresentes : Umbral := ⟨.presentes, ⟨1, 2, true⟩⟩

/-- Art. 90.2: mayoría simple, más votos a favor que en contra.

INTERPRETACIÓN: "mayoría simple" del art. 90.2 compara votos favorables con
contrarios y no computa las abstenciones. Se rechaza identificarla con la
mayoría de presentes del art. 79.2, porque el art. 90.2 la contrapone a la
mayoría absoluta como requisito menor y el art. 79.2 queda como regla
general. -/
def mayoriaSimple : Umbral := ⟨.emitidos, ⟨1, 2, true⟩⟩

/-- Con una votación unánime y asistencia completa el umbral se alcanza.
Auxiliar para el invariante de mayorías alcanzables. -/
def alcanzable (u : Umbral) : Bool :=
  if u.fraccion.estricto then u.fraccion.numerador < u.fraccion.denominador
  else u.fraccion.numerador ≤ u.fraccion.denominador

theorem cumple_mayoriaAbsoluta (v : Votacion) :
    mayoriaAbsoluta.cumple v = true ↔ v.mayoriaAbsoluta := by
  simp [cumple, mayoriaAbsoluta, total, Fraccion.supera]

theorem cumple_mayoriaPresentes (v : Votacion) :
    mayoriaPresentes.cumple v = true ↔ v.mayoriaPresentes := by
  simp [cumple, mayoriaPresentes, total, Fraccion.supera]

theorem cumple_mayoriaSimple (v : Votacion) :
    mayoriaSimple.cumple v = true ↔ v.mayoriaSimple := by
  simp [cumple, mayoriaSimple, total, Fraccion.supera]; omega

/-- Un umbral alcanzable se alcanza por unanimidad en cualquier Cámara no
vacía, sea cual sea su base de cómputo. -/
theorem cumple_unanime (u : Umbral) (h : u.alcanzable = true) (m : Nat) (hm : 0 < m) :
    u.cumple { miembros := m, aFavor := m } = true := by
  obtain ⟨base, n, d, e⟩ := u
  cases e <;> cases base <;>
    simp_all [alcanzable, cumple, total, Fraccion.supera, Nat.mul_le_mul_right]

end Umbral

/-! ## Vocabulario de materias, cargos y tratados -/

/-- Materia de una norma o proyecto. El checker no decide de qué trata un
texto: quien lo consulta etiqueta sus materias.

INTERPRETACIÓN: las etiquetas son independientes y un proyecto puede llevar
varias. Las listas de exclusión que se refieren a una categoría amplia incluyen
también las etiquetas que esa categoría contiene (por ejemplo, el art. 86.1
excluye los derechos del Título I, que incluyen los derechos fundamentales). Se
rechaza deducir inclusiones entre etiquetas fuera de los datos, porque una
enmienda debe poder cambiarlas. -/
inductive Materia where
  /-- Art. 81.1: desarrollo de los derechos fundamentales y libertades públicas. -/
  | derechosFundamentales
  /-- Art. 86.1: otros derechos, deberes y libertades regulados en el Título I. -/
  | derechosTituloI
  /-- Art. 81.1: aprobación de Estatutos de Autonomía. -/
  | estatutoAutonomia
  /-- Arts. 81.1 y 86.1: régimen electoral general.

  INTERPRETACIÓN: "régimen electoral general" (art. 81.1) y "Derecho electoral
  general" (art. 86.1) son la misma materia. Se rechaza leer el art. 86.1 como
  más amplio, que dejaría sin etiqueta propia una parte del derecho
  electoral. -/
  | regimenElectoral
  /-- Art. 81.1: "las demás previstas en la Constitución". -/
  | otraReservaOrganica
  /-- Art. 86.1: ordenamiento de las instituciones básicas del Estado. -/
  | institucionesBasicas
  /-- Art. 86.1: régimen de las Comunidades Autónomas. -/
  | regimenComunidadesAutonomas
  /-- Art. 87.3: materia tributaria. -/
  | tributaria
  /-- Arts. 75.3 y 87.3: cuestiones o materias de carácter internacional. -/
  | internacional
  /-- Art. 87.3: prerrogativa de gracia. -/
  | prerrogativaGracia
  /-- Art. 75.3: Presupuestos Generales del Estado. -/
  | presupuestos
  /-- Art. 75.3: reforma constitucional. -/
  | reformaConstitucional
  /-- Cualquier otra materia. Auxiliar. -/
  | general
  deriving Repr, DecidableEq

/-- Acta o cargo representativo (art. 67.1). -/
inductive Cargo where
  | diputado
  | senador
  | asambleaComunidadAutonoma
  deriving Repr, DecidableEq

/-- Causa de inelegibilidad e incompatibilidad que la ley electoral debe
comprender "en todo caso" (art. 70.1, letras a-f). -/
inductive CausaInelegibilidad where
  /-- Art. 70.1.a. -/
  | tribunalConstitucional
  /-- Art. 70.1.b: altos cargos de la Administración del Estado. -/
  | altoCargo
  /-- Art. 70.1.b: miembro del Gobierno, la excepción de la letra b. -/
  | miembroGobierno
  /-- Art. 70.1.c. -/
  | defensorPueblo
  /-- Art. 70.1.d: Magistrados, Jueces y Fiscales en activo. -/
  | judicaturaActiva
  /-- Art. 70.1.e: militares profesionales y Fuerzas y Cuerpos de Seguridad en
  activo. -/
  | militarOPoliciaActivo
  /-- Art. 70.1.f. -/
  | juntaElectoral
  deriving Repr, DecidableEq

/-- Clase de tratado según los arts. 93 y 94.1. -/
inductive ClaseTratado where
  /-- Art. 93: atribuye a una organización internacional el ejercicio de
  competencias derivadas de la Constitución. -/
  | cesionCompetencias
  /-- Art. 94.1.a. -/
  | politico
  /-- Art. 94.1.b. -/
  | militar
  /-- Art. 94.1.c: integridad territorial. -/
  | integridadTerritorial
  /-- Art. 94.1.c: derechos y deberes fundamentales del Título I. -/
  | derechosTituloI
  /-- Art. 94.1.d. -/
  | obligacionesFinancieras
  /-- Art. 94.1.e: modifica o deroga una ley o exige medidas legislativas. -/
  | afectaLey
  /-- Art. 94.2: los restantes. -/
  | otro
  deriving Repr, DecidableEq


/-- Art. 82.5: alcance de una autorización para refundir textos legales. -/
inductive AlcanceRefundicion where
  /-- "la mera formulación de un texto único". -/
  | textoUnico
  /-- "regularizar, aclarar y armonizar los textos legales". -/
  | regularizarAclararArmonizar
  deriving Repr, DecidableEq

/-- Art. 84: texto parlamentario que puede ser contrario a una delegación. -/
inductive ClaseTextoParlamentario where
  /-- Art. 84: "proposición de ley". -/
  | proposicion
  /-- Art. 84: "enmienda". -/
  | enmienda
  deriving Repr, DecidableEq

/-- Art. 84: proposición de ley o enmienda tramitada mientras hay una
delegación legislativa en vigor. -/
structure TextoFrenteDelegacion where
  clase : ClaseTextoParlamentario
  /-- Art. 84: "contraria a una delegación legislativa en vigor". -/
  contraria : Bool
  /-- Art. 84: proposición "para la derogación total o parcial de la ley de
  delegación". -/
  derogaLeyDelegacion : Bool := false
  deriving Repr, DecidableEq

/-- Art. 93: órgano que garantiza el cumplimiento de los tratados de cesión y
de las resoluciones de los organismos titulares de la cesión. -/
inductive GaranteTratado where
  | cortesGenerales
  | gobierno
  deriving Repr, DecidableEq

/-- Art. 95.2: quién puede requerir al Tribunal Constitucional sobre un
tratado. -/
inductive LegitimadoTratado where
  | gobierno
  | camara (c : Camara)
  deriving Repr, DecidableEq

/-- Art. 96.1: vía por la que se pretende derogar, modificar o suspender las
disposiciones de un tratado. -/
inductive ViaAlteracionTratado where
  /-- Art. 96.1: "en la forma prevista en los propios tratados". -/
  | previstaEnTratado
  /-- Art. 96.1: "de acuerdo con las normas generales del Derecho
  internacional". -/
  | derechoInternacionalGeneral
  /-- Una norma interna, sea cual sea su rango. Auxiliar. -/
  | normaInterna
  deriving Repr, DecidableEq

/-- Arts. 85 y 86.1: disposiciones del Gobierno con rango de ley. -/
inductive DisposicionGobierno where
  /-- Art. 85: legislación delegada. -/
  | legislacionDelegada
  /-- Art. 86.1: disposición legislativa provisional por extraordinaria y
  urgente necesidad. -/
  | urgenteNecesidad
  deriving Repr, DecidableEq

end Cortes

open Cortes

/-! ## Reglas de las Cortes como datos -/

/-- Formas del sufragio de los arts. 68.1 y 69.2. -/
inductive FormaSufragio where
  | universal | libre | igual | directo | secreto
  deriving Repr, DecidableEq

/-- Reglas parlamentarias declarativas e institucionales de los arts. 66-80.
Los procedimientos numéricos de esos mismos artículos permanecen separados. -/
structure ReglasParlamentarias where
  /-- Art. 66.1. -/
  representanPueblo : Bool
  /-- Art. 66.2: potestad legislativa, presupuestaria y de control. -/
  funcionesCortes : List String
  /-- Art. 66.3. -/
  cortesInviolables : Bool
  /-- Art. 67.2. -/
  mandatoImperativo : Bool
  /-- Art. 67.3. -/
  reunionSinConvocatoriaVincula : Bool
  /-- Art. 67.3. -/
  reunionSinConvocatoriaPrivilegios : Bool
  /-- Arts. 68.1 y 69.2. -/
  sufragioCongreso : List FormaSufragio
  /-- Arts. 68.1 y 69.2. -/
  sufragioSenado : List FormaSufragio
  /-- Art. 68.3. -/
  representacionProporcional : Bool
  /-- Art. 68.5: electores y elegibles en pleno uso de derechos políticos. -/
  exigePlenosDerechosPoliticos : Bool
  /-- Art. 68.5: voto de españoles en el extranjero. -/
  facilitaVotoExterior : Bool
  /-- Art. 69.1. -/
  senadoRepresentacionTerritorial : Bool
  /-- Art. 69.2. -/
  sufragioSenadoPorLeyOrganica : Bool
  /-- Art. 69.5: adecuada representación proporcional en la designación. -/
  designacionAutonomicaProporcional : Bool
  /-- Art. 70.2. -/
  controlJudicialCredenciales : Bool
  /-- Art. 71.1. -/
  inviolabilidadOpiniones : Bool
  /-- Art. 71.2: detención solo por delito flagrante durante el mandato. -/
  detencionSoloFlagrante : Bool
  /-- Art. 71.2: autorización previa de la Cámara para inculpar o procesar. -/
  procesamientoExigeAutorizacion : Bool
  /-- Art. 71.3: Sala de lo Penal del Tribunal Supremo. -/
  salaPenalSupremoCompetente : Bool
  /-- Art. 71.4. -/
  asignacionFijadaPorCamaras : Bool
  /-- Art. 72.1. -/
  presupuestosAutonomos : Bool
  /-- Art. 72.2: el Presidente del Congreso preside las sesiones conjuntas. -/
  congresoPresideConjuntas : Bool
  /-- Art. 72.3. -/
  presidentesPoliciaSedes : Bool
  /-- Art. 73.2. -/
  extraordinariaOrdenDeterminadoYClausura : Bool
  /-- Art. 74.1: sesiones conjuntas para competencias no legislativas del
  Título II. -/
  conjuntasCompetenciasCorona : Bool
  /-- Art. 75.1. -/
  plenoYComisiones : Bool
  /-- Art. 75.2: el Pleno puede recabar una delegación en cualquier momento. -/
  plenoPuedeRecabarDelegacion : Bool
  /-- Art. 76.1: conclusiones no vinculantes ni efectos sobre resoluciones
  judiciales; resultado comunicable al Ministerio Fiscal. -/
  investigacionNoVinculaTribunales : Bool
  /-- Art. 76.2. -/
  comparecenciaObligatoriaYSancionesLegales : Bool
  /-- Art. 77.1. -/
  peticionesEscritasSinManifestacionDirecta : Bool
  /-- Art. 77.2. -/
  gobiernoExplicaPeticionesExigidas : Bool
  /-- Art. 78.1: presidencia y proporcionalidad de grupos. -/
  diputacionPresididaYProporcional : Bool
  /-- Art. 78.2: funciones de los arts. 73, 86 y 116 y custodia de poderes. -/
  diputacionFuncionesSuplencia : Bool
  /-- Art. 78.3. -/
  diputacionPersisteHastaNuevasCortes : Bool
  /-- Art. 78.4. -/
  diputacionRindeCuenta : Bool
  /-- Art. 79.3. -/
  votoPersonalEIndelegable : Bool
  deriving Repr, DecidableEq

/-- Reglas de los arts. 66-96 que una enmienda puede cambiar. Cada campo cita
el apartado del que sale su valor en `vigenteCortes`. -/
structure ReglasCortes where
  /-- Arts. 66-80: reglas institucionales complementarias. -/
  parlamentarias : ReglasParlamentarias
  /-- Art. 67.1: pares de actas que nadie puede acumular. -/
  incompatibilidades : List (Cargo × Cargo)
  /-- Art. 68.1: mínimo de Diputados. -/
  diputadosMinimo : Nat
  /-- Art. 68.1: máximo de Diputados. -/
  diputadosMaximo : Nat
  /-- Art. 68.2: Diputados de Ceuta. -/
  diputadosCeuta : Nat
  /-- Art. 68.2: Diputados de Melilla. -/
  diputadosMelilla : Nat
  /-- Art. 68.4: duración del mandato del Congreso, en meses. -/
  mandatoCongresoMeses : Nat
  /-- Art. 68.6: primer día posible de las elecciones tras el mandato. -/
  eleccionesDesdeDias : Nat
  /-- Art. 68.6: último día posible de las elecciones tras el mandato. -/
  eleccionesHastaDias : Nat
  /-- Art. 68.6: plazo para convocar el Congreso electo. -/
  convocatoriaCongresoDias : Nat
  /-- Art. 69.2: Senadores por provincia. -/
  senadoresPorProvincia : Nat
  /-- Art. 69.3: islas mayores. -/
  islasMayores : List String
  /-- Art. 69.3: Senadores de cada isla mayor. -/
  senadoresIslaMayor : Nat
  /-- Art. 69.3: islas restantes con circunscripción propia. -/
  islasMenores : List String
  /-- Art. 69.3: Senadores de cada isla restante. -/
  senadoresIslaMenor : Nat
  /-- Art. 69.4: Senadores de Ceuta. -/
  senadoresCeuta : Nat
  /-- Art. 69.4: Senadores de Melilla. -/
  senadoresMelilla : Nat
  /-- Art. 69.5: Senadores que designa cada Comunidad Autónoma de base. -/
  senadoresDesignadosBase : Nat
  /-- Art. 69.5: Senadores adicionales por tramo de población. -/
  senadoresDesignadosPorTramo : Nat
  /-- Art. 69.5: habitantes por tramo. -/
  habitantesPorTramo : Nat
  /-- Art. 69.6: duración del mandato del Senado, en meses. -/
  mandatoSenadoMeses : Nat
  /-- Art. 70.1: causas que la ley electoral comprende en todo caso. -/
  causasInelegibilidad : List CausaInelegibilidad
  /-- Art. 70.1.b: pares (causa, excepción). La causa no opera sobre quien
  reúne además la excepción. -/
  excepcionesInelegibilidad : List (CausaInelegibilidad × CausaInelegibilidad)
  /-- Art. 72.1: votación final de los Reglamentos y su reforma. -/
  mayoriaReglamentos : Umbral
  /-- Art. 72.2: Reglamento de las Cortes Generales, en cada Cámara. -/
  mayoriaReglamentoCortes : Umbral
  /-- Art. 73.1: períodos ordinarios como pares (mes inicial, mes final). -/
  periodosOrdinarios : List (Nat × Nat)
  /-- Art. 73.2: miembros que pueden pedir sesión extraordinaria. -/
  mayoriaSesionExtraordinaria : Umbral
  /-- Art. 74.2: artículo y Cámara que inicia la decisión conjunta. -/
  inicioDecisionConjunta : List (Nat × Camara)
  /-- Art. 74.2: mayoría de cada Cámara en la decisión conjunta. -/
  mayoriaDecisionConjunta : Umbral
  /-- Art. 74.2: mayoría con la que decide el Congreso si no hay acuerdo. -/
  mayoriaDecisionFinalCongreso : Umbral
  /-- Art. 75.3: materias no delegables en Comisión. -/
  exclusionesComision : List Materia
  /-- Art. 75.3: las leyes orgánicas no son delegables en Comisión. -/
  comisionExcluyeOrganicas : Bool
  /-- Art. 75.3: las leyes de bases no son delegables en Comisión. -/
  comisionExcluyeBases : Bool
  /-- Art. 78.1: mínimo de miembros de cada Diputación Permanente. -/
  diputacionPermanenteMinimo : Nat
  /-- Art. 79.1: asistencia mínima, presentes sobre miembros. -/
  quorum : Fraccion
  /-- Art. 79.2: mayoría ordinaria de los acuerdos. -/
  mayoriaOrdinaria : Umbral
  /-- Art. 80: mayoría para acordar que una sesión plenaria no sea pública. -/
  mayoriaSesionReservada : Umbral
  /-- Art. 81.1: materias reservadas a ley orgánica. -/
  materiasOrganicas : List Materia
  /-- Art. 81.2: votación final de las leyes orgánicas en el Congreso. -/
  mayoriaLeyOrganica : Umbral
  /-- Art. 82.1: las materias del art. 81 no son delegables en el Gobierno. -/
  delegacionExcluyeOrganicas : Bool
  /-- Art. 82.4: las leyes de bases delimitan objeto y alcance de la delegación
  y los principios y criterios de su ejercicio. -/
  basesDelimitanDelegacion : Bool
  /-- Art. 82.5: la autorización para refundir determina el ámbito normativo y
  especifica el alcance de la refundición. -/
  refundicionDeterminaAmbito : Bool
  /-- Art. 82.6: las leyes de delegación pueden establecer fórmulas adicionales
  de control. -/
  delegacionAdmiteControlesAdicionales : Bool
  /-- Art. 82.6: "sin perjuicio de la competencia propia de los Tribunales". -/
  delegacionRespetaControlTribunales : Bool
  /-- Art. 84: el Gobierno puede oponerse a la tramitación de proposiciones y
  enmiendas contrarias a una delegación en vigor. -/
  gobiernoSeOponeContrariasDelegacion : Bool
  /-- Art. 84: vía de la proposición de ley derogatoria de la delegación. -/
  derogacionDelegacionPorProposicion : Bool
  /-- Art. 85: título de las disposiciones con legislación delegada. -/
  tituloLegislacionDelegada : String
  /-- Art. 86.1: forma de las disposiciones legislativas provisionales. -/
  tituloDecretoLey : String
  /-- Art. 86.1: materias que un Decreto-ley no puede afectar. -/
  exclusionesDecretoLey : List Materia
  /-- Art. 81.2 frente al art. 86.1: el Decreto-ley no regula materias de ley
  orgánica, porque no es la votación final del art. 81.2. -/
  decretoLeyExcluyeOrganicas : Bool
  /-- Art. 86.2: plazo de convalidación o derogación. -/
  plazoConvalidacionDias : Nat
  /-- Art. 87.2: máximo de miembros que una Asamblea delega ante el Congreso. -/
  maxDelegadosAsamblea : Nat
  /-- Art. 87.3: firmas acreditadas mínimas de la iniciativa popular. -/
  firmasIniciativaPopular : Nat
  /-- Art. 87.3: materias vedadas a la iniciativa popular. -/
  exclusionesIniciativaPopular : List Materia
  /-- Art. 87.3: la iniciativa popular no procede en materias de ley orgánica. -/
  iniciativaPopularExcluyeOrganicas : Bool
  /-- Arts. 87.2, 88 y 89.2: Cámara donde empieza la tramitación. -/
  camaraInicial : Camara
  /-- Art. 89.1: la prioridad de los proyectos no impide ejercer la iniciativa
  del art. 87. -/
  prioridadProyectosNoImpideProposiciones : Bool
  /-- Art. 90.2: plazo del Senado para vetar o enmendar. -/
  plazoSenado : Plazo
  /-- Art. 90.3: plazo del Senado en proyectos urgentes. -/
  plazoSenadoUrgente : Plazo
  /-- Art. 90.2: mayoría del veto en el Senado. -/
  mayoriaVeto : Umbral
  /-- Art. 90.2: ratificación inmediata del texto inicial tras el veto. -/
  mayoriaRatificacionInmediata : Umbral
  /-- Art. 90.2: tiempo desde el veto tras el que basta la mayoría diferida. -/
  esperaRatificacionDiferida : Plazo
  /-- Art. 90.2: ratificación pasado ese tiempo. -/
  mayoriaRatificacionDiferida : Umbral
  /-- Art. 90.2: pronunciamiento del Congreso sobre las enmiendas. -/
  mayoriaEnmiendasCongreso : Umbral
  /-- Art. 91: plazo de la sanción regia. -/
  plazoSancionDias : Nat
  /-- Art. 92.1: solo las decisiones políticas de especial trascendencia se
  someten a referéndum consultivo. -/
  referendumExigeEspecialTrascendencia : Bool
  /-- Art. 92.1: el referéndum consultivo es "de todos los ciudadanos". -/
  referendumDeTodosLosCiudadanos : Bool
  /-- Art. 92.2: autorización del Congreso para el referéndum consultivo. -/
  mayoriaAutorizacionReferendum : Umbral
  /-- Art. 92.3: una ley orgánica regula las modalidades de referéndum. -/
  referendumRegulaLeyOrganica : Bool
  /-- Art. 93: tratados que se autorizan por ley orgánica. -/
  tratadosLeyOrganica : List ClaseTratado
  /-- Art. 93: garantes del cumplimiento de los tratados de cesión. -/
  garantesTratadosCesion : List GaranteTratado
  /-- Art. 94.1: tratados que requieren autorización previa de las Cortes. -/
  tratadosAutorizacion : List ClaseTratado
  /-- Art. 95.2: legitimados para requerir al Tribunal Constitucional. -/
  legitimadosRequerimientoTratado : List LegitimadoTratado
  /-- Art. 96.1: los tratados válidos y publicados forman parte del
  ordenamiento interno. -/
  tratadosPublicadosIntegranOrdenamiento : Bool
  /-- Art. 96.1: vías por las que se derogan, modifican o suspenden sus
  disposiciones. -/
  viasAlteracionTratado : List ViaAlteracionTratado
  deriving Repr

/-- Texto vigente de las reglas institucionales de los arts. 66-80. -/
def vigenteParlamentarias : ReglasParlamentarias where
  representanPueblo := true
  funcionesCortes := ["legislativa", "presupuestos", "control del Gobierno"]
  cortesInviolables := true
  mandatoImperativo := false
  reunionSinConvocatoriaVincula := false
  reunionSinConvocatoriaPrivilegios := false
  sufragioCongreso := [.universal, .libre, .igual, .directo, .secreto]
  sufragioSenado := [.universal, .libre, .igual, .directo, .secreto]
  representacionProporcional := true
  exigePlenosDerechosPoliticos := true
  facilitaVotoExterior := true
  senadoRepresentacionTerritorial := true
  sufragioSenadoPorLeyOrganica := true
  designacionAutonomicaProporcional := true
  controlJudicialCredenciales := true
  inviolabilidadOpiniones := true
  detencionSoloFlagrante := true
  procesamientoExigeAutorizacion := true
  salaPenalSupremoCompetente := true
  asignacionFijadaPorCamaras := true
  presupuestosAutonomos := true
  congresoPresideConjuntas := true
  presidentesPoliciaSedes := true
  extraordinariaOrdenDeterminadoYClausura := true
  conjuntasCompetenciasCorona := true
  plenoYComisiones := true
  plenoPuedeRecabarDelegacion := true
  investigacionNoVinculaTribunales := true
  comparecenciaObligatoriaYSancionesLegales := true
  peticionesEscritasSinManifestacionDirecta := true
  gobiernoExplicaPeticionesExigidas := true
  diputacionPresididaYProporcional := true
  diputacionFuncionesSuplencia := true
  diputacionPersisteHastaNuevasCortes := true
  diputacionRindeCuenta := true
  votoPersonalEIndelegable := true

/-- Texto en vigor de los arts. 66-96 (BOE consolidado, con el art. 69 según la
Reforma de 2026). -/
def vigenteCortes : ReglasCortes where
  parlamentarias := vigenteParlamentarias
  -- Art. 67.1: "Nadie podrá ser miembro de las dos Cámaras simultáneamente, ni
  -- acumular el acta de una Asamblea de Comunidad Autónoma con la de Diputado".
  incompatibilidades := [(.diputado, .senador), (.asambleaComunidadAutonoma, .diputado)]
  -- Art. 68.1: "un mínimo de 300 y un máximo de 400 Diputados".
  diputadosMinimo := 300
  diputadosMaximo := 400
  -- Art. 68.2: "Ceuta y Melilla estarán representadas cada una de ellas por un
  -- Diputado".
  diputadosCeuta := 1
  diputadosMelilla := 1
  -- Art. 68.4: "El Congreso es elegido por cuatro años".
  mandatoCongresoMeses := 48
  -- Art. 68.6: "entre los treinta días y sesenta días desde la terminación del
  -- mandato"; "dentro de los veinticinco días siguientes".
  eleccionesDesdeDias := 30
  eleccionesHastaDias := 60
  convocatoriaCongresoDias := 25
  -- Art. 69.2: "En cada provincia se elegirán cuatro Senadores".
  senadoresPorProvincia := 4
  -- Art. 69.3: "tres a cada una de las islas mayores" y "uno a cada una de las
  -- siguientes islas".
  islasMayores := ["Gran Canaria", "Mallorca", "Tenerife"]
  senadoresIslaMayor := 3
  islasMenores := ["Ibiza", "Formentera", "Menorca", "Fuerteventura", "La Gomera",
    "El Hierro", "Lanzarote", "La Palma"]
  senadoresIslaMenor := 1
  -- Art. 69.4: "Ceuta y Melilla elegirán cada una de ellas dos Senadores".
  senadoresCeuta := 2
  senadoresMelilla := 2
  -- Art. 69.5: "un Senador y otro más por cada millón de habitantes".
  senadoresDesignadosBase := 1
  senadoresDesignadosPorTramo := 1
  habitantesPorTramo := 1000000
  -- Art. 69.6: "El Senado es elegido por cuatro años".
  mandatoSenadoMeses := 48
  -- Art. 70.1, letras a-f. Los miembros del Gobierno no son causa propia.
  causasInelegibilidad := [.tribunalConstitucional, .altoCargo, .defensorPueblo,
    .judicaturaActiva, .militarOPoliciaActivo, .juntaElectoral]
  -- Art. 70.1.b: "con la excepción de los miembros del Gobierno".
  excepcionesInelegibilidad := [(.altoCargo, .miembroGobierno)]
  -- Art. 72.1: "votación final sobre su totalidad, que requerirá la mayoría
  -- absoluta"; art. 72.2: "aprobado por mayoría absoluta de cada Cámara".
  mayoriaReglamentos := .mayoriaAbsoluta
  mayoriaReglamentoCortes := .mayoriaAbsoluta
  -- Art. 73.1: "de septiembre a diciembre, y el segundo, de febrero a junio".
  periodosOrdinarios := [(9, 12), (2, 6)]
  -- Art. 73.2: "de la mayoría absoluta de los miembros de cualquiera de las
  -- Cámaras".
  mayoriaSesionExtraordinaria := .mayoriaAbsoluta
  -- Art. 74.2: "En el primer caso, el procedimiento se iniciará por el
  -- Congreso, y en los otros dos, por el Senado".
  inicioDecisionConjunta := [(94, .congreso), (145, .senado), (158, .senado)]
  mayoriaDecisionConjunta := .mayoriaPresentes
  -- Art. 74.2: "decidirá el Congreso por mayoría absoluta".
  mayoriaDecisionFinalCongreso := .mayoriaAbsoluta
  -- Art. 75.3: "la reforma constitucional, las cuestiones internacionales, las
  -- leyes orgánicas y de bases y los Presupuestos Generales del Estado".
  exclusionesComision := [.reformaConstitucional, .internacional, .presupuestos]
  comisionExcluyeOrganicas := true
  comisionExcluyeBases := true
  -- Art. 78.1: "un mínimo de veintiún miembros".
  diputacionPermanenteMinimo := 21
  -- Art. 79.1: "con asistencia de la mayoría de sus miembros".
  quorum := ⟨1, 2, true⟩
  -- Art. 79.2: "aprobados por la mayoría de los miembros presentes".
  mayoriaOrdinaria := .mayoriaPresentes
  -- Art. 80: "adoptado por mayoría absoluta".
  mayoriaSesionReservada := .mayoriaAbsoluta
  -- Art. 81.1.
  materiasOrganicas := [.derechosFundamentales, .estatutoAutonomia, .regimenElectoral,
    .otraReservaOrganica]
  -- Art. 81.2: "mayoría absoluta del Congreso, en una votación final sobre el
  -- conjunto del proyecto".
  mayoriaLeyOrganica := .mayoriaAbsoluta
  -- Art. 82.1: "materias determinadas no incluidas en el artículo anterior".
  delegacionExcluyeOrganicas := true
  -- Art. 82.4: "delimitarán con precisión el objeto y alcance ... y los
  -- principios y criterios".
  basesDelimitanDelegacion := true
  -- Art. 82.5: "determinará el ámbito normativo ... especificando si se
  -- circunscribe a la mera formulación de un texto único".
  refundicionDeterminaAmbito := true
  -- Art. 82.6: "Sin perjuicio de la competencia propia de los Tribunales, las
  -- leyes de delegación podrán establecer ... fórmulas adicionales de control".
  delegacionAdmiteControlesAdicionales := true
  delegacionRespetaControlTribunales := true
  -- Art. 84: "el Gobierno está facultado para oponerse a su tramitación";
  -- "podrá presentarse una proposición de ley para la derogación".
  gobiernoSeOponeContrariasDelegacion := true
  derogacionDelegacionPorProposicion := true
  -- Art. 85: "recibirán el título de Decretos Legislativos".
  tituloLegislacionDelegada := "Decretos Legislativos"
  -- Art. 86.1: "tomarán la forma de Decretos-leyes".
  tituloDecretoLey := "Decretos-leyes"
  -- Art. 86.1.
  exclusionesDecretoLey := [.institucionesBasicas, .derechosFundamentales, .derechosTituloI,
    .regimenComunidadesAutonomas, .estatutoAutonomia, .regimenElectoral]
  -- Art. 81.2: "La aprobación, modificación o derogación de las leyes orgánicas
  -- exigirá mayoría absoluta del Congreso".
  decretoLeyExcluyeOrganicas := true
  -- Art. 86.2: "en el plazo de los treinta días siguientes a su promulgación".
  plazoConvalidacionDias := 30
  -- Art. 87.2: "un máximo de tres miembros de la Asamblea".
  maxDelegadosAsamblea := 3
  -- Art. 87.3: "no menos de 500.000 firmas acreditadas".
  firmasIniciativaPopular := 500000
  -- Art. 87.3: "materias propias de ley orgánica, tributarias o de carácter
  -- internacional, ni en lo relativo a la prerrogativa de gracia".
  exclusionesIniciativaPopular := [.tributaria, .internacional, .prerrogativaGracia]
  iniciativaPopularExcluyeOrganicas := true
  camaraInicial := .congreso
  -- Art. 89.1: "sin que la prioridad debida a los proyectos de ley impida el
  -- ejercicio de la iniciativa legislativa".
  prioridadProyectosNoImpideProposiciones := true
  -- Art. 90.2: "en el plazo de dos meses"; art. 90.3: "veinte días naturales".
  plazoSenado := .meses 2
  plazoSenadoUrgente := .dias 20
  -- Art. 90.2: "El veto deberá ser aprobado por mayoría absoluta"; "ratifique
  -- por mayoría absoluta ... o por mayoría simple, una vez transcurridos dos
  -- meses"; "aceptándolas o no por mayoría simple".
  mayoriaVeto := .mayoriaAbsoluta
  mayoriaRatificacionInmediata := .mayoriaAbsoluta
  esperaRatificacionDiferida := .meses 2
  mayoriaRatificacionDiferida := .mayoriaSimple
  mayoriaEnmiendasCongreso := .mayoriaSimple
  -- Art. 91: "en el plazo de quince días".
  plazoSancionDias := 15
  -- Art. 92.1: "Las decisiones políticas de especial trascendencia podrán ser
  -- sometidas a referéndum consultivo de todos los ciudadanos".
  referendumExigeEspecialTrascendencia := true
  referendumDeTodosLosCiudadanos := true
  -- Art. 92.2: "previamente autorizada por el Congreso de los Diputados".
  mayoriaAutorizacionReferendum := .mayoriaPresentes
  -- Art. 92.3: "Una ley orgánica regulará las condiciones y el procedimiento".
  referendumRegulaLeyOrganica := true
  -- Art. 93: "Mediante ley orgánica se podrá autorizar".
  tratadosLeyOrganica := [.cesionCompetencias]
  -- Art. 93: "Corresponde a las Cortes Generales o al Gobierno, según los
  -- casos, la garantía del cumplimiento".
  garantesTratadosCesion := [.cortesGenerales, .gobierno]
  -- Art. 94.1, letras a-e.
  tratadosAutorizacion := [.politico, .militar, .integridadTerritorial, .derechosTituloI,
    .obligacionesFinancieras, .afectaLey]
  -- Art. 95.2: "El Gobierno o cualquiera de las Cámaras puede requerir".
  legitimadosRequerimientoTratado := [.gobierno, .camara .congreso, .camara .senado]
  -- Art. 96.1: "formarán parte del ordenamiento interno"; "sólo podrán ser
  -- derogadas, modificadas o suspendidas en la forma prevista en los propios
  -- tratados o de acuerdo con las normas generales del Derecho internacional".
  tratadosPublicadosIntegranOrdenamiento := true
  viasAlteracionTratado := [.previstaEnTratado, .derechoInternacionalGeneral]

namespace ReglasCortes

variable (r : ReglasCortes)

/-- Art. 67.3: una reunión parlamentaria sin convocatoria reglamentaria no
vincula a las Cámaras. -/
def reunionVinculante (convocadaReglamentariamente : Bool) : Bool :=
  convocadaReglamentariamente || r.parlamentarias.reunionSinConvocatoriaVincula

/-- Art. 71.2: durante el mandato solo cabe detención por delito flagrante. -/
def detencionAdmisible (enMandato delitoFlagrante : Bool) : Bool :=
  !enMandato || !r.parlamentarias.detencionSoloFlagrante || delitoFlagrante

/-- Art. 71.2: inculpar o procesar durante el mandato exige autorización de la
Cámara respectiva. -/
def procesamientoAdmisible (enMandato autorizacionCamara : Bool) : Bool :=
  !enMandato || !r.parlamentarias.procesamientoExigeAutorizacion || autorizacionCamara

/-- Art. 76.2: la comparecencia requerida por las Cámaras es obligatoria. -/
def debeComparecer (requeridaPorCamaras : Bool) : Bool :=
  requeridaPorCamaras && r.parlamentarias.comparecenciaObligatoriaYSancionesLegales

/-- Art. 77.1: petición admisible, escrita y no presentada directamente por una
manifestación ciudadana. -/
def peticionAdmisible (escrita manifestacionCiudadana : Bool) : Bool :=
  !r.parlamentarias.peticionesEscritasSinManifestacionDirecta ||
    (escrita && !manifestacionCiudadana)

/-- Art. 79.3: validez del voto personal e indelegable. -/
def votoValido (personal delegado : Bool) : Bool :=
  !r.parlamentarias.votoPersonalEIndelegable || (personal && !delegado)

/-- Art. 78.2-3: la Diputación Permanente asume las funciones tras disolución o
expiración y hasta constituirse las nuevas Cortes. -/
def diputacionSuplenteEjerce (disueltaOExpirada nuevasCortesConstituidas : Bool) : Bool :=
  disueltaOExpirada && r.parlamentarias.diputacionFuncionesSuplencia &&
    (!r.parlamentarias.diputacionPersisteHastaNuevasCortes || !nuevasCortesConstituidas)

/-! ## Composición y mandato (arts. 67-70) -/

/-- Art. 67.1: un conjunto de actas es compatible si no contiene ningún par
incompatible.

INTERPRETACIÓN: el art. 67.1 solo prohíbe acumular el acta autonómica con la de
Diputado, así que un Senador puede ser miembro de una Asamblea autonómica (lo
que permite la designación del art. 69.5). Se rechaza extender la prohibición
al Senado por analogía. -/
def actasCompatibles (actas : List Cargo) : Bool :=
  !r.incompatibilidades.any fun (a, b) => actas.contains a && actas.contains b

/-- Art. 68.1: número de Diputados dentro del intervalo constitucional. -/
def congresoValido (diputados : Nat) : Bool :=
  r.diputadosMinimo ≤ diputados && diputados ≤ r.diputadosMaximo

/-- Art. 68.1-2: reparto del Congreso entre provincias, Ceuta y Melilla. El
reparto proporcional a la población es cosa de la ley y queda fuera.

INTERPRETACIÓN: la "representación mínima inicial" es de al menos un Diputado.
Se rechaza admitir un mínimo de cero, que dejaría sin escaño a una
circunscripción que el art. 68.2 manda representar. -/
def repartoCongresoValido (provincias : List Nat) (minimoInicial ceuta melilla : Nat) : Bool :=
  1 ≤ minimoInicial && provincias.all (minimoInicial ≤ ·) &&
    ceuta == r.diputadosCeuta && melilla == r.diputadosMelilla &&
    r.congresoValido (provincias.sum + ceuta + melilla)

/-- Art. 69.2-4: Senadores elegidos por sufragio directo.

INTERPRETACIÓN: en las provincias insulares la circunscripción es la isla
(art. 69.3) y no la provincia, así que `provinciasNoInsulares` cuenta solo las
provincias que eligen cuatro Senadores. Se rechaza sumar además cuatro por cada
provincia insular. El número de provincias no lo fija la Constitución y es un
dato de entrada. -/
def senadoresElectos (provinciasNoInsulares : Nat) : Nat :=
  r.senadoresPorProvincia * provinciasNoInsulares +
    r.senadoresIslaMayor * r.islasMayores.length +
    r.senadoresIslaMenor * r.islasMenores.length +
    r.senadoresCeuta + r.senadoresMelilla

/-- Art. 69.5: Senadores que designa una Comunidad Autónoma.

INTERPRETACIÓN: "otro más por cada millón de habitantes" cuenta millones
completos (división entera). Se rechaza redondear al millón más próximo, que
daría un Senador por fracciones que la letra no menciona. -/
def senadoresDesignados (habitantes : Nat) : Nat :=
  r.senadoresDesignadosBase + r.senadoresDesignadosPorTramo * (habitantes / r.habitantesPorTramo)

/-- Art. 69: composición total del Senado. -/
def senadoTotal (provinciasNoInsulares : Nat) (poblacionesCA : List Nat) : Nat :=
  r.senadoresElectos provinciasNoInsulares + (poblacionesCA.map r.senadoresDesignados).sum

/-- Arts. 68.4 y 69.6: duración del mandato de cada Cámara, en meses. -/
def mandatoMeses : Camara → Nat
  | .congreso => r.mandatoCongresoMeses
  | .senado => r.mandatoSenadoMeses

/-- Arts. 68.4 y 69.6: día (ordinal) en que termina el mandato.

INTERPRETACIÓN: el mandato termina en la primera de las dos fechas, el
aniversario de la elección o la disolución. Se rechaza que una disolución
posterior a los cuatro años pueda prolongarlo. -/
def finMandato (c : Camara) (eleccion : Fecha) (disolucion : Option Fecha) : Nat :=
  let natural := (eleccion.sumarMeses (r.mandatoMeses c)).ordinal
  match disolucion with
  | some d => min d.ordinal natural
  | none => natural

/-- Art. 68.6: las elecciones caen entre los días 30 y 60 desde el fin del
mandato.

INTERPRETACIÓN: "entre los treinta días y sesenta días" incluye ambos extremos.
Se rechaza excluirlos, lectura que la letra no impone. -/
def eleccionesEnPlazo (finMandato : Nat) (elecciones : Fecha) : Bool :=
  elecciones.valida && finMandato + r.eleccionesDesdeDias ≤ elecciones.ordinal &&
    elecciones.ordinal ≤ finMandato + r.eleccionesHastaDias

/-- Art. 68.6: el Congreso electo se convoca "dentro de los veinticinco días
siguientes a la celebración de las elecciones". -/
def convocatoriaEnPlazo (elecciones convocatoria : Fecha) : Bool :=
  elecciones.valida && convocatoria.valida && elecciones.ordinal < convocatoria.ordinal &&
    convocatoria.ordinal ≤ elecciones.ordinal + r.convocatoriaCongresoDias

/-- Art. 70.1: la causa `k` opera sobre una persona que reúne `causas`.

INTERPRETACIÓN: la excepción de la letra b prevalece. Quien es miembro del
Gobierno y además alto cargo de la Administración del Estado no incurre en la
causa de la letra b por ser alto cargo. Se rechaza aplicar la causa de alto
cargo a los miembros del Gobierno, que vaciaría la excepción, porque todo
miembro del Gobierno ocupa a la vez un alto cargo. -/
def causaOpera (causas : List CausaInelegibilidad) (k : CausaInelegibilidad) : Bool :=
  r.causasInelegibilidad.contains k &&
    !r.excepcionesInelegibilidad.any fun (a, e) => a == k && causas.contains e

/-- Art. 70.1: la persona no incurre en ninguna de las causas que la ley
electoral debe comprender en todo caso. Las demás causas son de la ley. -/
def elegibleSegunConstitucion (causas : List CausaInelegibilidad) : Bool :=
  !causas.any (r.causaOpera causas)

/-! ## Composición de la legislatura y acuerdos (arts. 68-69, 72-80) -/

/-- Arts. 69.3-4: Senadores de las circunscripciones que nombra la propia
Constitución (islas, Ceuta y Melilla). Es un mínimo del Senado: las provincias
y los Senadores designados se suman según la ley y la población. -/
def senadoMinimo : Nat := r.senadoresElectos 0

/-- Arts. 68.1 y 69: la composición de la legislatura es admisible. El
Congreso está en el intervalo del art. 68.1 (comprobado con `congresoValido`) y
el Senado es no vacío y tiene al menos los Senadores de las circunscripciones
que la Constitución nombra.

INTERPRETACIÓN: el número exacto de Senadores no lo fija la Constitución (el
número de provincias y las poblaciones son datos de la ley), así que la
composición efectiva es un dato de entrada y solo se exige el mínimo de los
arts. 69.3-4. Se rechaza admitir cualquier Senado no vacío, que daría por
válido un Senado de un solo miembro. -/
def composicionValida (c : ComposicionCamaras) : Bool :=
  r.congresoValido c.diputados && 0 < c.senadores && r.senadoMinimo ≤ c.senadores

/-- Arts. 68.1, 69 y 79.1: la votación pertenece a la Cámara `camara` de una
legislatura de composición admisible `c`, su recuento es coherente
(`Votacion.valida`) y alcanza el quórum de las reglas. Es la precondición de
todo acuerdo; `Umbral.cumple` solo compara cifras.

INTERPRETACIÓN: el quórum del art. 79.1 se exige siempre, también con mayorías
especiales. Se rechaza que una mayoría especial dispense del quórum, porque el
art. 79.2 dice "sin perjuicio" de ellas solo respecto de la mayoría y el
art. 79.1 vale "para adoptar acuerdos". -/
def votacionEnCamara (c : ComposicionCamaras) (camara : Camara) (v : Votacion) : Bool :=
  r.composicionValida c && c.votacionValida camara v

/-- Arts. 79.1-2: acuerdo válido de la Cámara `camara` con la mayoría `u`.

INTERPRETACIÓN: cuando la Constitución fija una mayoría especial, esa mayoría
sustituye a la de presentes del art. 79.2. Se rechaza exigir ambas
acumuladamente, que convertiría la "mayoría simple" del art. 90.2 en mayoría de
presentes. -/
def acuerdo (c : ComposicionCamaras) (camara : Camara) (v : Votacion) (u : Umbral) : Bool :=
  r.votacionEnCamara c camara v && u.cumple v

/-- Art. 79.1-2: acuerdo válido que exige además reunión reglamentaria. La
función `acuerdo` evalúa el recuento bajo el supuesto de que esa reunión existe;
esta versión recibe también el extremo institucional. -/
def acuerdoEnSesion (reunidaReglamentariamente : Bool) (c : ComposicionCamaras)
    (camara : Camara) (v : Votacion) (u : Umbral) : Bool :=
  reunidaReglamentariamente && r.acuerdo c camara v u

/-- Art. 79.2: acuerdo con la mayoría ordinaria. -/
def acuerdoOrdinario (c : ComposicionCamaras) (camara : Camara) (v : Votacion) : Bool :=
  r.acuerdo c camara v r.mayoriaOrdinaria

/-- Art. 72.1: aprobación o reforma del Reglamento de una Cámara. -/
def reglamentoAprobado (c : ComposicionCamaras) (camara : Camara) (v : Votacion) : Bool :=
  r.acuerdo c camara v r.mayoriaReglamentos

/-- Art. 72.2: Reglamento de las Cortes Generales, mayoría en cada Cámara. -/
def reglamentoCortesAprobado (c : ComposicionCamaras) (congreso senado : Votacion) : Bool :=
  r.acuerdo c .congreso congreso r.mayoriaReglamentoCortes &&
    r.acuerdo c .senado senado r.mayoriaReglamentoCortes

/-- Art. 73.1: el mes cae en un período ordinario de sesiones.

INTERPRETACIÓN: los períodos "de septiembre a diciembre" y "de febrero a junio"
incluyen los meses extremos completos. Se rechaza leerlos como intervalos
abiertos. -/
def enPeriodoOrdinario (mes : Nat) : Bool :=
  r.periodosOrdinarios.any fun (a, b) => a ≤ mes && mes ≤ b

/-- Art. 73.2: quién puede pedir una sesión extraordinaria. -/
inductive SolicitudExtraordinaria where
  | gobierno
  | diputacionPermanente
  /-- Miembros de una Cámara: `aFavor` cuenta a los solicitantes y `miembros`
  debe ser el tamaño de esa Cámara en la legislatura. -/
  | miembros (camara : Camara) (firmas : Votacion)

/-- Art. 73.2: la solicitud basta para reunir a la Cámara en sesión
extraordinaria.

INTERPRETACIÓN: la petición de "la mayoría absoluta de los miembros" no es un
acuerdo de la Cámara, así que no exige quórum de asistencia; sí exige que los
firmantes se cuenten sobre los miembros de esa Cámara en la legislatura. Se
rechaza exigir una sesión con quórum para pedir la sesión. -/
def sesionExtraordinariaProcede (c : ComposicionCamaras) : SolicitudExtraordinaria → Bool
  | .gobierno | .diputacionPermanente => true
  | .miembros camara firmas =>
    r.composicionValida c && firmas.miembros == c.miembros camara &&
      firmas.aFavor ≤ firmas.miembros && r.mayoriaSesionExtraordinaria.cumple firmas

/-- Art. 80: la sesión plenaria de la Cámara es pública salvo acuerdo en
contrario de esa Cámara por la mayoría del art. 80. La vía "con arreglo al
Reglamento" está en `sesionPlenariaPublica`. -/
def sesionPublica (c : ComposicionCamaras) (camara : Camara)
    (acuerdoReserva : Option Votacion) : Bool :=
  match acuerdoReserva with
  | none => true
  | some v => !r.acuerdo c camara v r.mayoriaSesionReservada

/-- Art. 80: vía reglamentaria alternativa para declarar una sesión reservada.
No se presupone el contenido del Reglamento: su acuerdo válido es un dato. -/
def sesionPlenariaPublica (reservadaPorReglamento : Bool) (c : ComposicionCamaras)
    (camara : Camara) (acuerdoReserva : Option Votacion) : Bool :=
  !reservadaPorReglamento && r.sesionPublica c camara acuerdoReserva

/-- Art. 74.2: Cámara que inicia la decisión conjunta sobre el artículo dado. -/
def camaraInicioDecisionConjunta (articulo : Nat) : Option Camara :=
  (r.inicioDecisionConjunta.find? (·.1 == articulo)).map (·.2)

/-- Art. 74.2: decisión conjunta de las Cortes en los casos de los arts. 94.1,
145.2 y 158.2. Cada votación se comprueba contra su Cámara; `none` significa
que falta un trámite o que una votación no es válida.

INTERPRETACIÓN: "por mayoría de cada una de las Cámaras", sin más, es la mayoría
de presentes del art. 79.2. Se rechaza leer mayoría absoluta, que el mismo
apartado reserva expresamente para la decisión final del Congreso.

INTERPRETACIÓN: hay "acuerdo entre Senado y Congreso" cuando ambas Cámaras
votan en el mismo sentido, también si ambas rechazan. Se rechaza abrir la
Comisión Mixta tras un doble rechazo. -/
def decisionConjunta (c : ComposicionCamaras) (congreso senado : Votacion)
    (mixta : Option (Votacion × Votacion)) (finalCongreso : Option Votacion) : Option Bool :=
  if r.votacionEnCamara c .congreso congreso && r.votacionEnCamara c .senado senado then
    let aC := r.mayoriaDecisionConjunta.cumple congreso
    let aS := r.mayoriaDecisionConjunta.cumple senado
    if aC == aS then some aC
    else match mixta with
      | none => none
      | some (mc, ms) =>
        if r.votacionEnCamara c .congreso mc && r.votacionEnCamara c .senado ms then
          if r.mayoriaDecisionConjunta.cumple mc && r.mayoriaDecisionConjunta.cumple ms then
            some true
          else match finalCongreso with
            | none => none
            | some v =>
              if r.votacionEnCamara c .congreso v then
                some (r.mayoriaDecisionFinalCongreso.cumple v)
              else none
        else none
  else none

/-! ## Ley orgánica, Comisiones y delegación (arts. 75, 81-85) -/

/-- Proyecto o proposición de ley. -/
structure Proyecto where
  materias : List Materia
  /-- Ley de bases (arts. 75.3, 82.2, 83). -/
  deBases : Bool := false
  /-- Declarado urgente por el Gobierno o el Congreso (art. 90.3). -/
  urgente : Bool := false
  deriving Repr

/-- Art. 81.1: una ley es orgánica si trata alguna materia reservada.

INTERPRETACIÓN: basta una materia reservada para que todo el proyecto sea ley
orgánica. Se rechaza dividir el proyecto en partes orgánicas y ordinarias, que
la Constitución no prevé. -/
def tipoLey (p : Proyecto) : TipoLey :=
  if p.materias.any r.materiasOrganicas.contains then .organica else .ordinaria

/-- Arts. 79.2 y 81.2: mayoría de la votación en el Congreso que aprueba el
proyecto. -/
def mayoriaAprobacionCongreso (p : Proyecto) : Umbral :=
  match r.tipoLey p with
  | .organica => r.mayoriaLeyOrganica
  | .ordinaria => r.mayoriaOrdinaria

/-- Art. 75.2-3: el Pleno puede delegar la aprobación en una Comisión
Legislativa Permanente. -/
def delegableEnComision (p : Proyecto) : Bool :=
  !p.materias.any r.exclusionesComision.contains &&
    !(r.comisionExcluyeOrganicas && r.tipoLey p == .organica) &&
    !(r.comisionExcluyeBases && p.deBases)

/-- Art. 82.2: finalidad de la delegación. -/
inductive FormaDelegacion where
  | textoArticulado
  | refundicion
  deriving Repr, DecidableEq

/-- Art. 82.2: ley que otorga la delegación. -/
inductive LeyDelegante where
  | leyBases
  | leyOrdinaria
  deriving Repr, DecidableEq

/-- Arts. 82-83: delegación legislativa en el Gobierno. -/
structure Delegacion where
  materias : List Materia
  forma : FormaDelegacion
  ley : LeyDelegante
  /-- Art. 82.3: otorgada "de forma expresa para materia concreta". -/
  expresa : Bool
  /-- Art. 82.3: "con fijación del plazo para su ejercicio". -/
  plazo : Option Plazo
  /-- Art. 82.1: el destinatario es el Gobierno. -/
  alGobierno : Bool
  /-- Art. 82.3: permite subdelegar en autoridades distintas del Gobierno. -/
  permiteSubdelegacion : Bool
  /-- Art. 83.a. -/
  autorizaModificarBases : Bool := false
  /-- Art. 83.b. -/
  autorizaRetroactividad : Bool := false
  /-- Art. 82.4: la ley de bases delimita con precisión objeto y alcance. -/
  delimitaObjetoYAlcance : Bool := false
  /-- Art. 82.4: la ley de bases fija principios y criterios de ejercicio. -/
  fijaPrincipiosYCriterios : Bool := false
  /-- Art. 82.5: la autorización determina el ámbito normativo. -/
  determinaAmbitoNormativo : Bool := false
  /-- Art. 82.5: especifica el alcance de la refundición. -/
  alcanceRefundicion : Option AlcanceRefundicion := none
  /-- Art. 82.6: fórmulas adicionales de control que establece la ley. -/
  controlesAdicionales : List String := []
  /-- Art. 82.6: la ley pretende excluir el control de los Tribunales. -/
  excluyeControlTribunales : Bool := false
  deriving Repr

/-- Arts. 82.2-6 y 83: requisitos de forma y contenido de la delegación,
aparte de la exclusión de materias del art. 82.1. Auxiliar de
`delegacionValida`.

INTERPRETACIÓN: el art. 83 limita solo a las leyes de bases, de modo que una
ley ordinaria de refundición no queda sujeta a sus letras a y b. Se rechaza
extenderlas a la refundición por analogía.

INTERPRETACIÓN: las fórmulas adicionales de control del art. 82.6 son
facultativas y no condicionan la validez; sí la condiciona pretender excluir la
competencia de los Tribunales, que el art. 82.6 deja "sin perjuicio". Se
rechaza que una ley de delegación pueda sustituir el control judicial por el
control adicional. -/
def delegacionFormalValida (d : Delegacion) : Bool :=
  (match d.forma, d.ley with
    | .textoArticulado, .leyBases => true
    | .refundicion, .leyOrdinaria => true
    | _, _ => false) &&
    d.expresa && d.plazo.isSome && d.alGobierno && !d.permiteSubdelegacion &&
    !(d.ley == .leyBases && (d.autorizaModificarBases || d.autorizaRetroactividad)) &&
    (!(r.basesDelimitanDelegacion && d.ley == .leyBases) ||
      (d.delimitaObjetoYAlcance && d.fijaPrincipiosYCriterios)) &&
    (!(r.refundicionDeterminaAmbito && d.forma == .refundicion) ||
      (d.determinaAmbitoNormativo && d.alcanceRefundicion.isSome)) &&
    (r.delegacionAdmiteControlesAdicionales || d.controlesAdicionales.isEmpty) &&
    !(r.delegacionRespetaControlTribunales && d.excluyeControlTribunales)

/-- Arts. 82.1-6 y 83: la delegación es válida. -/
def delegacionValida (d : Delegacion) : Bool :=
  !(r.delegacionExcluyeOrganicas && d.materias.any r.materiasOrganicas.contains) &&
    r.delegacionFormalValida d

/-- Art. 82.3: el Gobierno puede ejercer la delegación en la fecha `hoy`.

INTERPRETACIÓN: la delegación "se agota por el uso", de modo que tras publicar
la norma el Gobierno no puede volver a dictarla aunque quede plazo. Se rechaza
un uso fraccionado en varias normas. -/
def puedeEjercerDelegacion (d : Delegacion) (otorgamiento hoy : Fecha) (agotada : Bool) :
    Bool :=
  r.delegacionValida d && !agotada &&
    match d.plazo with
    | some p => p.dentro otorgamiento hoy
    | none => false

/-- Art. 84: el Gobierno puede oponerse a la tramitación del texto `t` en la
fecha `hoy`, frente a la delegación `d`.

INTERPRETACIÓN: "delegación legislativa en vigor" es la que el Gobierno aún
puede ejercer (`puedeEjercerDelegacion`): válida, dentro de plazo y no agotada.
Se rechaza extender la oposición a delegaciones vencidas o agotadas, que ya no
protegen nada.

INTERPRETACIÓN: la proposición "para la derogación total o parcial de la ley
de delegación" es la vía que el art. 84 abre frente a la oposición, y el
Gobierno no puede oponerse a ella. Se rechaza extender la oposición a esa
proposición, que dejaría sin efecto la segunda frase del art. 84. La vía es de
una "proposición de ley": una enmienda derogatoria no goza de ella. -/
def gobiernoPuedeOponerse (d : Delegacion) (otorgamiento hoy : Fecha) (agotada : Bool)
    (t : TextoFrenteDelegacion) : Bool :=
  r.gobiernoSeOponeContrariasDelegacion && r.puedeEjercerDelegacion d otorgamiento hoy agotada &&
    t.contraria &&
    !(r.derogacionDelegacionPorProposicion && t.clase == .proposicion && t.derogaLeyDelegacion)

/-- Art. 84: la tramitación del texto sigue adelante, dada la oposición del
Gobierno si la hubo. -/
def tramitacionProsigue (d : Delegacion) (otorgamiento hoy : Fecha) (agotada : Bool)
    (t : TextoFrenteDelegacion) (oposicionGobierno : Bool) : Bool :=
  !(oposicionGobierno && r.gobiernoPuedeOponerse d otorgamiento hoy agotada t)

/-- Arts. 85 y 86.1: título que reciben las disposiciones del Gobierno con
rango de ley. -/
def tituloDisposicion : DisposicionGobierno → String
  | .legislacionDelegada => r.tituloLegislacionDelegada
  | .urgenteNecesidad => r.tituloDecretoLey

/-! ## Decretos-leyes (art. 86) -/

/-- Arts. 81.2 y 86.1: el Decreto-ley no afecta a ninguna materia excluida.

INTERPRETACIÓN: además de la lista del art. 86.1, el Decreto-ley no puede
regular ninguna materia reservada a ley orgánica, incluidas "las demás
previstas en la Constitución" del art. 81.1, porque el art. 81.2 exige para
aprobar, modificar o derogar una ley orgánica la mayoría absoluta del Congreso
en una votación final sobre el conjunto del proyecto, y el Decreto-ley es una
disposición del Gobierno que el Congreso convalida en votación de totalidad por
mayoría ordinaria (art. 86.2). Se rechaza que solo la lista del art. 86.1
limite al Decreto-ley, lectura que permitiría regular por Decreto-ley una
reserva orgánica no listada sin la mayoría del art. 81.2. -/
def decretoLeyAdmisible (materias : List Materia) : Bool :=
  !materias.any r.exclusionesDecretoLey.contains &&
    !(r.decretoLeyExcluyeOrganicas && materias.any r.materiasOrganicas.contains)

/-- Órgano que puede convalidar según la situación del Congreso (arts. 78.2
y 86.2). -/
inductive AutoridadCongreso where
  | congreso
  | diputacionPermanente
  deriving Repr, DecidableEq

/-- Art. 86.2: situación de un Decreto-ley. -/
inductive EstadoDecretoLey where
  | provisional
  | convalidado
  | derogado
  deriving Repr, DecidableEq

/-- Art. 86.2: situación del Decreto-ley en la fecha `hoy`, dado el
pronunciamiento del órgano competente si lo hubo. Con Congreso disuelto o
mandato expirado, la `autoridad` es la Diputación Permanente (art. 78.2) y la
votación se valida sobre sus propios miembros. Un pronunciamiento anterior a
la promulgación, posterior a `hoy` o inválido no cuenta.

INTERPRETACIÓN: si el Congreso no convalida dentro de los treinta días, el
Decreto-ley queda derogado. Se rechaza que siga en vigor sin convalidar, porque
el art. 86.1 lo califica de disposición "provisional" y el art. 86.2 obliga a
pronunciarse "dentro de dicho plazo".

INTERPRETACIÓN: la votación de totalidad convalida si alcanza la mayoría
ordinaria del art. 79.2 y, si no, deroga. Se rechaza una tercera salida, porque
el Congreso "habrá de pronunciarse expresamente" por una de las dos. -/
def estadoDecretoLey (c : ComposicionCamaras)
    (autoridad : AutoridadCongreso := .congreso) (promulgacion : Fecha)
    (pronunciamiento : Option (Fecha × Votacion)) (hoy : Fecha) : EstadoDecretoLey :=
  let vence := promulgacion.ordinal + r.plazoConvalidacionDias
  match pronunciamiento with
  | some (f, v) =>
    if promulgacion.ordinal ≤ f.ordinal && f.ordinal ≤ vence && f.ordinal ≤ hoy.ordinal &&
        (match autoridad with
          | .congreso => r.votacionEnCamara c .congreso v
          | .diputacionPermanente => c.votacionDiputacionValida v) then
      if r.mayoriaOrdinaria.cumple v then .convalidado else .derogado
    else if hoy.ordinal > vence then .derogado else .provisional
  | none => if hoy.ordinal > vence then .derogado else .provisional

/-- Art. 86.3: dentro del plazo de convalidación las Cortes pueden tramitar el
Decreto-ley como proyecto de ley por urgencia. -/
def tramitableComoProyecto (promulgacion hoy : Fecha) : Bool :=
  (Plazo.dias r.plazoConvalidacionDias).dentro promulgacion hoy

/-! ## Iniciativa legislativa (arts. 87-89) -/

/-- Art. 87: titulares de la iniciativa. -/
inductive Iniciativa where
  /-- Art. 88: proyecto aprobado en Consejo de Ministros, con exposición de
  motivos y antecedentes. -/
  | gobierno (aprobadoEnConsejo conExposicionYAntecedentes : Bool)
  | congreso
  /-- Art. 89.2: proposición tomada en consideración por el Senado. -/
  | senado
  /-- Art. 87.2: la Asamblea pide al Gobierno que adopte un proyecto. -/
  | asambleaSolicitud
  /-- Art. 87.2: proposición remitida a la Mesa del Congreso. -/
  | asambleaProposicion (delegados : Nat)
  /-- Art. 87.3. -/
  | popular (firmas : Nat)

/-- Art. 87: la iniciativa abre la tramitación del proyecto en la Cámara
inicial.

INTERPRETACIÓN: la solicitud de una Asamblea al Gobierno (art. 87.2, primera
vía) no abre por sí la tramitación: solo la abre el proyecto que el Gobierno
adopte. Se rechaza tratarla como una proposición.

INTERPRETACIÓN: la Asamblea delega al menos un miembro y como máximo tres. Se
rechaza una remisión sin delegados, porque el art. 87.2 describe la remisión
"delegando" miembros "encargados de su defensa". -/
def iniciativaAdmisible : Iniciativa → Proyecto → Bool
  | .gobierno consejo exposicion, _ => consejo && exposicion
  | .congreso, _ | .senado, _ => true
  | .asambleaSolicitud, _ => false
  | .asambleaProposicion d, _ => 1 ≤ d && d ≤ r.maxDelegadosAsamblea
  | .popular firmas, p =>
    r.firmasIniciativaPopular ≤ firmas && !p.materias.any r.exclusionesIniciativaPopular.contains &&
      !(r.iniciativaPopularExcluyeOrganicas && r.tipoLey p == .organica)

/-- Art. 89.1: la proposición admisible puede ejercerse aunque haya proyectos
de ley pendientes con prioridad. La tramitación concreta es del Reglamento. -/
def iniciativaEjercitable (i : Iniciativa) (p : Proyecto) (proyectosPrioritarios : Bool) :
    Bool :=
  r.iniciativaAdmisible i p &&
    match i with
    | .gobierno _ _ => true
    | _ => r.prioridadProyectosNoImpideProposiciones || !proyectosPrioritarios

/-- Arts. 87.2, 88 y 89.2: Cámara donde empieza la tramitación de una
iniciativa admisible. La proposición tomada en consideración por el Senado "se
remitirá al Congreso".

INTERPRETACIÓN: la iniciativa popular, cuyo destino el art. 87.3 remite a una
ley orgánica, entra también por el Congreso. Se rechaza dejarla sin Cámara,
porque el art. 90.1 presupone que todo proyecto lo aprueba antes el
Congreso. -/
def camaraDeEntrada (i : Iniciativa) (p : Proyecto) : Option Camara :=
  if r.iniciativaAdmisible i p then some r.camaraInicial else none

/-! ## Procedimiento legislativo (arts. 88-91) -/

/-- Art. 90.2-3: plazo del Senado según la urgencia. -/
def plazoSenadoPara (p : Proyecto) : Plazo :=
  if p.urgente then r.plazoSenadoUrgente else r.plazoSenado

/-- Art. 90.2: actos del Senado dentro de su plazo. Las votaciones son del
Pleno del Senado. -/
inductive ActoSenado where
  | veto (v : Votacion)
  /-- `numero` enmiendas aprobadas en una votación `v`. -/
  | enmiendas (numero : Nat) (v : Votacion)

/-- Hechos que hacen avanzar el procedimiento. El constructor fija la Cámara
contra la que se comprueba cada votación. -/
inductive Evento where
  /-- Votación del Pleno del Congreso: aprobación (arts. 79.2 y 81.2) o
  ratificación del texto inicial tras el veto (art. 90.2). -/
  | votacionCongreso (fecha : Fecha) (v : Votacion)
  | actoSenado (fecha : Fecha) (acto : ActoSenado)
  /-- Art. 90.2: pronunciamiento del Congreso sobre las enmiendas del Senado,
  una votación por enmienda y, en ley orgánica, la votación final sobre el
  conjunto del art. 81.2. -/
  | pronunciamientoEnmiendas (fecha : Fecha) (votos : List Votacion) (final : Option Votacion)
  /-- Paso del tiempo sin actuación. -/
  | transcurso (fecha : Fecha)
  | sancionRegia (fecha : Fecha)

/-- Fase del procedimiento legislativo. Las fechas y los ordinales guardan
cuándo empezó cada plazo. -/
inductive Fase where
  /-- Arts. 88 y 89: tramitación en el Congreso. -/
  | congreso
  /-- Art. 90.1-2: el Senado recibió el texto en `recepcion`. -/
  | senado (recepcion : Fecha)
  /-- Art. 90.2: el Senado vetó en `interposicion`. -/
  | vetado (interposicion : Fecha)
  /-- Art. 90.2: el Senado introdujo `numero` enmiendas en `fecha`. -/
  | enmendado (fecha : Fecha) (numero : Nat)
  /-- Art. 91: ley aprobada por las Cortes el día `aprobacion` (ordinal).
  `aceptadas` dice, por orden, qué enmiendas del Senado aceptó el Congreso. -/
  | sancion (aprobacion : Nat) (aceptadas : List Bool)
  /-- Art. 91: ley sancionada el día `fecha` (ordinal). -/
  | ley (fecha : Nat) (aceptadas : List Bool)
  /-- El proyecto no prospera. -/
  | decaido
  deriving Repr, DecidableEq

/-- Art. 90.2: el Congreso ratifica el texto inicial tras el veto en la fecha
`f`, que no puede ser anterior al veto.

INTERPRETACIÓN: en una ley orgánica la ratificación es la "votación final sobre
el conjunto del proyecto" del art. 81.2 y exige siempre su mayoría, sin la vía
de mayoría simple a los dos meses. Se rechaza que el transcurso del tiempo
rebaje la mayoría del art. 81.2.

INTERPRETACIÓN: "una vez transcurridos dos meses" exige que haya pasado el
último día del plazo de dos meses contado de fecha a fecha. Se rechaza admitir
la mayoría simple el mismo día del vencimiento. -/
def ratificaVeto (c : ComposicionCamaras) (p : Proyecto) (interposicion f : Fecha)
    (v : Votacion) : Bool :=
  interposicion.ordinal ≤ f.ordinal &&
    (match r.tipoLey p with
      | .organica =>
        r.acuerdo c .congreso v r.mayoriaRatificacionInmediata &&
          r.acuerdo c .congreso v r.mayoriaLeyOrganica
      | .ordinaria =>
        r.acuerdo c .congreso v r.mayoriaRatificacionInmediata ||
          (r.esperaRatificacionDiferida.vencimiento interposicion < f.ordinal &&
            r.acuerdo c .congreso v r.mayoriaRatificacionDiferida))

/-- Art. 90.2: el Congreso acepta una enmienda del Senado "por mayoría
simple". -/
def enmiendaAceptada (c : ComposicionCamaras) (v : Votacion) : Bool :=
  r.acuerdo c .congreso v r.mayoriaEnmiendasCongreso

/-- Resultado del pronunciamiento del Congreso sobre las enmiendas. Auxiliar. -/
inductive ResultadoEnmiendas where
  /-- El evento no es un pronunciamiento válido y no cambia la fase. -/
  | invalido
  /-- Ley orgánica sin la mayoría del art. 81.2 en la votación final. -/
  | decae
  /-- El texto pasa a sanción con las enmiendas aceptadas indicadas. -/
  | aSancion (aceptadas : List Bool)
  deriving Repr, DecidableEq

/-- Arts. 81.2 y 90.2: pronunciamiento del Congreso, en `f`, sobre las
`numero` enmiendas que el Senado introdujo en `enmiendas`. Cada votación debe
ser del Congreso de la legislatura, una por enmienda, y no anterior a las
enmiendas; cada enmienda se acepta con `mayoriaEnmiendasCongreso`.

INTERPRETACIÓN: en una ley ordinaria el Congreso acepta o rechaza cada enmienda
y, en ambos casos, el texto resultante pasa a sanción ("aceptándolas o no"). En
una ley orgánica hace falta además la votación final sobre el conjunto del
art. 81.2: sin ella el pronunciamiento está incompleto y, sin su mayoría, el
proyecto decae. Se rechaza que una ley orgánica llegue a sanción sin esa
votación. En una ley ordinaria una votación final, si la hay, no cuenta. -/
def cierraEnmiendas (c : ComposicionCamaras) (p : Proyecto) (enmiendas : Fecha)
    (numero : Nat) (f : Fecha) (votos : List Votacion) (final : Option Votacion) :
    ResultadoEnmiendas :=
  if enmiendas.ordinal ≤ f.ordinal && votos.length == numero &&
      votos.all (r.votacionEnCamara c .congreso) then
    let aceptadas := votos.map (r.enmiendaAceptada c)
    match r.tipoLey p with
    | .ordinaria => .aSancion aceptadas
    | .organica =>
      match final with
      | some v =>
        if r.votacionEnCamara c .congreso v then
          if r.mayoriaLeyOrganica.cumple v then .aSancion aceptadas else .decae
        else .invalido
      | none => .invalido
  else .invalido

/-- Art. 91: la sanción regia en `f` respeta el plazo de quince días y no es
anterior a la aprobación.

INTERPRETACIÓN: el plazo se cuenta desde la aprobación definitiva por las
Cortes. Se rechaza contarlo desde la recepción por la Casa del Rey, hecho que
la Constitución no menciona. -/
def sancionEnPlazo (aprobacion : Nat) (f : Fecha) : Bool :=
  f.valida && aprobacion ≤ f.ordinal && f.ordinal ≤ aprobacion + r.plazoSancionDias

/-- Un paso del procedimiento en una legislatura de composición `c`. `none`
significa que el evento no cambia la fase: no corresponde a ella, llega fuera
de plazo o con fecha anterior al hecho que abre el plazo, su votación no es de
la Cámara indicada o no alcanza la mayoría.

INTERPRETACIÓN: el Congreso "dará inmediata cuenta" al Senado, y el plazo del
Senado empieza el mismo día de la votación del Congreso. Se rechaza un intervalo
indeterminado entre ambos.

INTERPRETACIÓN: una votación válida del Congreso que no alcanza la mayoría de
aprobación hace decaer el proyecto; una votación que no es del Congreso de la
legislatura o no forma quórum no es votación y no cambia la fase. Se rechaza
que un recuento inválido haga decaer el proyecto.

INTERPRETACIÓN: si el Senado no veta ni enmienda en plazo, el texto queda
aprobado por las Cortes el último día del plazo. Se rechaza exigir un acto
expreso del Senado, que el art. 90.2 no pide.

INTERPRETACIÓN: un veto sin mayoría absoluta no es veto y el Senado conserva el
resto de su plazo. Se rechaza tratarlo como enmienda o como aprobación.

INTERPRETACIÓN: una ratificación fallida no hace decaer el proyecto vetado; el
Congreso puede volver a votar, en particular con mayoría simple pasados dos
meses. Se rechaza el decaimiento automático, que el art. 90.2 no establece.

INTERPRETACIÓN: el Rey "sancionará", sin facultad de negarse; no hay evento que
lleve de la sanción al decaimiento. Se rechaza un veto regio.

INTERPRETACIÓN: una sanción fuera del plazo del art. 91, o con fecha anterior a
la aprobación, no es la sanción que el art. 91 describe y el checker no la
acepta como paso a ley. Se rechaza darla por buena, que dejaría el plazo del
art. 91 sin consecuencia en el modelo. -/
def paso (c : ComposicionCamaras) (p : Proyecto) : Fase → Evento → Option Fase
  | .congreso, .votacionCongreso f v =>
    if r.votacionEnCamara c .congreso v then
      if (r.mayoriaAprobacionCongreso p).cumple v then some (.senado f) else some .decaido
    else none
  | .senado rec, .actoSenado f (.veto v) =>
    if (r.plazoSenadoPara p).dentro rec f && r.acuerdo c .senado v r.mayoriaVeto then
      some (.vetado f)
    else none
  | .senado rec, .actoSenado f (.enmiendas n v) =>
    if (r.plazoSenadoPara p).dentro rec f && 0 < n && r.acuerdoOrdinario c .senado v then
      some (.enmendado f n)
    else none
  | .senado rec, .transcurso f =>
    let vence := (r.plazoSenadoPara p).vencimiento rec
    if vence < f.ordinal then some (.sancion vence []) else none
  | .vetado i, .votacionCongreso f v =>
    if r.ratificaVeto c p i f v then some (.sancion f.ordinal []) else none
  | .enmendado e n, .pronunciamientoEnmiendas f votos final =>
    match r.cierraEnmiendas c p e n f votos final with
    | .aSancion aceptadas => some (.sancion f.ordinal aceptadas)
    | .decae => some .decaido
    | .invalido => none
  | .sancion a aceptadas, .sancionRegia f =>
    if r.sancionEnPlazo a f then some (.ley f.ordinal aceptadas) else none
  | _, _ => none

/-- Medida de avance: cada paso efectivo la reduce. Auxiliar. -/
def rango : Fase → Nat
  | .congreso => 4
  | .senado _ => 3
  | .vetado _ | .enmendado _ _ => 2
  | .sancion _ _ => 1
  | .ley _ _ | .decaido => 0

/-- Aplica una lista de eventos y devuelve la fase final. -/
def ejecutar (c : ComposicionCamaras) (p : Proyecto) : Fase → List Evento → Fase
  | s, [] => s
  | s, e :: es =>
    match r.paso c p s e with
    | some s' => ejecutar c p s' es
    | none => ejecutar c p s es

/-- Número de eventos que cambian la fase. -/
def pasosEfectivos (c : ComposicionCamaras) (p : Proyecto) : Fase → List Evento → Nat
  | _, [] => 0
  | s, e :: es =>
    match r.paso c p s e with
    | some s' => pasosEfectivos c p s' es + 1
    | none => pasosEfectivos c p s es

/-! ## Referéndum y tratados (arts. 92-96) -/

/-- Art. 92.1-2: el Rey puede convocar el referéndum consultivo.

INTERPRETACIÓN: la autorización del Congreso no tiene mayoría especial y se
adopta por la mayoría del art. 79.2. Se rechaza exigir mayoría absoluta.

INTERPRETACIÓN: que la decisión sea "de especial trascendencia" lo declara
quien consulta el checker; el modelo no la mide. Se rechaza deducirla de la
materia, que el art. 92.1 no enumera. -/
def referendumConvocable (c : ComposicionCamaras) (especialTrascendencia propuestaPresidente : Bool)
    (autorizacion : Votacion) : Bool :=
  (!r.referendumExigeEspecialTrascendencia || especialTrascendencia) && propuestaPresidente &&
    r.acuerdo c .congreso autorizacion r.mayoriaAutorizacionReferendum

/-- Arts. 93 y 94: forma de intervención de las Cortes en un tratado. -/
inductive AutorizacionTratado where
  /-- Art. 93. -/
  | leyOrganica
  /-- Art. 94.1, por el procedimiento del art. 74.2. -/
  | autorizacionCortes
  /-- Art. 94.2. -/
  | informacion
  deriving Repr, DecidableEq

/-- Arts. 93 y 94: qué exige la prestación del consentimiento.

INTERPRETACIÓN: un tratado que cede competencias necesita ley orgánica aunque
además encaje en el art. 94.1. Se rechaza bastar con la autorización del
art. 94.1, porque el art. 93 es la regla especial. -/
def autorizacionTratado (clases : List ClaseTratado) : AutorizacionTratado :=
  if clases.any r.tratadosLeyOrganica.contains then .leyOrganica
  else if clases.any r.tratadosAutorizacion.contains then .autorizacionCortes
  else .informacion

/-- Art. 93, segunda frase: el órgano puede ser garante del cumplimiento de un
tratado de cesión.

INTERPRETACIÓN: "según los casos" reparte la garantía entre Cortes y Gobierno
por razón de la competencia, que el texto no detalla; el modelo solo registra
quiénes pueden serlo. Se rechaza asignar la garantía en exclusiva a uno de los
dos. -/
def garanteTratadoCesion (g : GaranteTratado) : Bool :=
  r.garantesTratadosCesion.contains g

/-- Art. 96.2: la denuncia usa "el mismo procedimiento previsto para su
aprobación en el artículo 94".

INTERPRETACIÓN: la remisión es al art. 94 y no al art. 93, así que la denuncia
de un tratado de cesión no exige ley orgánica salvo que el texto lo diga. Se
rechaza extender la remisión al art. 93, que el art. 96.2 no menciona. -/
def autorizacionDenuncia (clases : List ClaseTratado) : AutorizacionTratado :=
  if clases.any r.tratadosAutorizacion.contains then .autorizacionCortes else .informacion

/-- Art. 95.1: un tratado con estipulaciones contrarias a la Constitución solo
se celebra tras la revisión constitucional. -/
def tratadoCelebrable (contrarioConstitucion revisionPrevia : Bool) : Bool :=
  !contrarioConstitucion || revisionPrevia

/-- Art. 95.2: requerimiento al Tribunal Constitucional sobre un tratado. -/
inductive RequerimientoTratado where
  | gobierno
  /-- Acuerdo de la Cámara `camara`. -/
  | camara (camara : Camara) (acuerdo : Votacion)

/-- Art. 95.2: el requerimiento procede.

INTERPRETACIÓN: "cualquiera de las Cámaras" requiere mediante un acuerdo del
Pleno adoptado por la mayoría del art. 79.2 y comprobado contra esa Cámara. Se
rechaza que un grupo de miembros requiera por sí, porque el art. 95.2 legitima
a la Cámara y no a una fracción de ella. -/
def requerimientoTratadoProcede (c : ComposicionCamaras) : RequerimientoTratado → Bool
  | .gobierno => r.legitimadosRequerimientoTratado.contains .gobierno
  | .camara k v =>
    r.legitimadosRequerimientoTratado.contains (.camara k) && r.acuerdoOrdinario c k v

/-- Art. 96.1: el tratado forma parte del ordenamiento interno. -/
def tratadoEnOrdenamiento (validamenteCelebrado publicadoOficialmente : Bool) : Bool :=
  r.tratadosPublicadosIntegranOrdenamiento && validamenteCelebrado && publicadoOficialmente

/-- Art. 96.1: la vía elegida puede derogar, modificar o suspender las
disposiciones de un tratado.

INTERPRETACIÓN: una norma interna, aun con rango de ley, no es una de las dos
vías del art. 96.1. Se rechaza que una ley posterior derogue el tratado, lo que
el adverbio "sólo" excluye. -/
def alteracionTratadoAdmisible (via : ViaAlteracionTratado) : Bool :=
  r.viasAlteracionTratado.contains via

/-! ## Invariantes -/

/-- Todas las mayorías de las reglas, para el invariante de mayorías
alcanzables. Auxiliar. -/
def mayorias : List Umbral :=
  [r.mayoriaReglamentos, r.mayoriaReglamentoCortes, r.mayoriaSesionExtraordinaria,
    r.mayoriaDecisionConjunta, r.mayoriaDecisionFinalCongreso, r.mayoriaOrdinaria,
    r.mayoriaSesionReservada, r.mayoriaLeyOrganica, r.mayoriaVeto,
    r.mayoriaRatificacionInmediata, r.mayoriaRatificacionDiferida,
    r.mayoriaEnmiendasCongreso, r.mayoriaAutorizacionReferendum]

/-- Invariantes de coherencia de las reglas de las Cortes. Una enmienda que
rompa alguno deja el modelo sin solución o sin sentido. -/
def invariantes : List (String × (ReglasCortes → Bool)) :=
  [ ("art68_1_intervalo_no_vacio", fun r => r.diputadosMinimo ≤ r.diputadosMaximo),
    ("art68_1_congreso_no_vacio", fun r => 0 < r.diputadosMinimo),
    ("art68_6_ventana_electoral_no_vacia",
      fun r => r.eleccionesDesdeDias ≤ r.eleccionesHastaDias),
    ("art69_senado_minimo_positivo", fun r => 0 < r.senadoMinimo),
    ("art78_1_diputacion_cabe_en_el_congreso",
      fun r => r.diputacionPermanenteMinimo ≤ r.diputadosMinimo),
    ("art79_1_quorum_alcanzable",
      fun r => (Umbral.alcanzable ⟨.miembros, r.quorum⟩)),
    ("mayorias_alcanzables", fun r => r.mayorias.all Umbral.alcanzable),
    ("art81_2_reservas_organicas_fuera_del_decreto_ley", fun r =>
      r.decretoLeyExcluyeOrganicas ||
        r.materiasOrganicas.all r.exclusionesDecretoLey.contains),
    ("art69_5_tramo_positivo", fun r => 0 < r.habitantesPorTramo),
    ("art69_3_islas_sin_solapamiento", fun r =>
      r.islasMayores.all (fun isla => !r.islasMenores.contains isla)),
    ("art91_plazo_sancion_positivo", fun r => 0 < r.plazoSancionDias) ]

end ReglasCortes

/-! ## Teoremas -/

namespace Cortes

open ReglasCortes

/-- Composición de ejemplo: 350 Diputados y 265 Senadores. Las cifras son de la
ley electoral y de la población, no de la Constitución. Auxiliar. -/
def composicionEjemplo : ComposicionCamaras := { diputados := 350, senadores := 265 }

/-! ### Datos del texto en vigor -/

/-- El texto vigente cumple todos los invariantes. -/
theorem vigente_invariantes :
    ReglasCortes.invariantes.all (fun i => i.2 vigenteCortes) = true := by decide

/-- Art. 68.1: 350 Diputados es una composición válida; 299 y 401 no. -/
theorem congreso_350 :
    vigenteCortes.congresoValido 350 = true ∧ vigenteCortes.congresoValido 299 = false ∧
      vigenteCortes.congresoValido 401 = false := by decide

/-- Art. 69.3: las islas eligen 3 × 3 + 8 × 1 = 17 Senadores. -/
theorem senadores_insulares :
    vigenteCortes.senadoresIslaMayor * vigenteCortes.islasMayores.length +
      vigenteCortes.senadoresIslaMenor * vigenteCortes.islasMenores.length = 17 := by decide

/-- Arts. 69.3-4: el Senado tiene al menos 17 + 4 = 21 miembros. -/
theorem senado_minimo_21 : vigenteCortes.senadoMinimo = 21 := by decide

/-- Art. 69.2-4 con 47 provincias no insulares (dato de la ley, no de la
Constitución): 188 + 17 + 4 = 209 Senadores electos, uno más que antes de la
Reforma de 2026 por la circunscripción de Formentera. -/
theorem senadores_electos_47 : vigenteCortes.senadoresElectos 47 = 209 := by decide

/-- Art. 69.5: 999.999 habitantes dan un Senador; un millón, dos. -/
theorem designados_umbral :
    vigenteCortes.senadoresDesignados 999999 = 1 ∧
      vigenteCortes.senadoresDesignados 1000000 = 2 := by decide

/-- Art. 69.5: más población nunca da menos Senadores designados. -/
theorem designados_monotono (r : ReglasCortes) {a b : Nat} (h : a ≤ b) :
    r.senadoresDesignados a ≤ r.senadoresDesignados b := by
  unfold senadoresDesignados
  have := Nat.div_le_div_right (c := r.habitantesPorTramo) h
  have := Nat.mul_le_mul_left r.senadoresDesignadosPorTramo this
  omega

/-- Art. 67.1: un Senador puede ser a la vez miembro de una Asamblea
autonómica; un Diputado no. Nadie es Diputado y Senador. -/
theorem actas_compatibles :
    vigenteCortes.actasCompatibles [.senador, .asambleaComunidadAutonoma] = true ∧
      vigenteCortes.actasCompatibles [.diputado, .asambleaComunidadAutonoma] = false ∧
      vigenteCortes.actasCompatibles [.diputado, .senador] = false := by decide

/-- Art. 70.1.b: ser miembro del Gobierno no es causa constitucional de
inelegibilidad, ni siquiera si además es alto cargo: la excepción prevalece.
Un alto cargo que no es miembro del Gobierno, o un miembro del Gobierno que es
además Defensor del Pueblo, incurre en causa. -/
theorem gobierno_elegible :
    vigenteCortes.elegibleSegunConstitucion [.miembroGobierno] = true ∧
      vigenteCortes.elegibleSegunConstitucion [.altoCargo, .miembroGobierno] = true ∧
      vigenteCortes.elegibleSegunConstitucion [.altoCargo] = false ∧
      vigenteCortes.elegibleSegunConstitucion [.miembroGobierno, .defensorPueblo] = false ∧
      vigenteCortes.elegibleSegunConstitucion [.defensorPueblo] = false := by decide

/-- Art. 73.1: enero, julio y agosto quedan fuera de los períodos ordinarios. -/
theorem meses_sin_periodo_ordinario :
    (List.range 12).map (fun i => vigenteCortes.enPeriodoOrdinario (i + 1)) =
      [false, true, true, true, true, true, false, false, true, true, true, true] := by decide

/-! ### Calendario y mandatos -/

/-- Dos meses desde el 31 de diciembre vencen el 28 de febrero. -/
theorem sumarMeses_fin_de_mes :
    Fecha.sumarMeses ⟨2026, 12, 31⟩ 2 = ⟨2027, 2, 28⟩ := by decide

/-- Un acto dentro de plazo nunca es anterior al hecho que abre el plazo. -/
theorem dentro_no_anterior (p : Plazo) (i a : Fecha) (h : p.dentro i a = true) :
    i.ordinal ≤ a.ordinal := by
  simp only [Plazo.dentro, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.2

/-- Regresión: un acto de fecha anterior al inicio del plazo queda fuera de él,
aunque su ordinal no supere el vencimiento. -/
theorem dentro_fechas_invertidas :
    (Plazo.meses 2).dentro ⟨2027, 2, 10⟩ ⟨2027, 2, 9⟩ = false ∧
      (Plazo.meses 2).dentro ⟨2027, 2, 10⟩ ⟨2027, 2, 10⟩ = true := by decide

/-- Las fechas inexistentes no habilitan plazos ni sanciones. -/
theorem fecha_imposible_rechazada :
    (Plazo.dias 15).dentro ⟨2027, 4, 12⟩ ⟨2027, 13, 1⟩ = false ∧
      vigenteCortes.sancionEnPlazo 0 ⟨2027, 13, 1⟩ = false := by decide

/-- Arts. 68.4 y 68.6: un Congreso elegido el 23 de julio de 2023 agota su
mandato el 23 de julio de 2027; las elecciones caben el 22 de agosto (día 30)
y no el 21 de agosto. -/
theorem elecciones_2027 :
    let fin := vigenteCortes.finMandato .congreso ⟨2023, 7, 23⟩ none
    fin = Fecha.ordinal ⟨2027, 7, 23⟩ ∧
      vigenteCortes.eleccionesEnPlazo fin ⟨2027, 8, 22⟩ = true ∧
      vigenteCortes.eleccionesEnPlazo fin ⟨2027, 8, 21⟩ = false := by decide

/-- Art. 68.6: desde el fin del mandato hasta la sesión constitutiva del nuevo
Congreso pasan como mucho los días de la ventana electoral más los de la
convocatoria, para cualesquiera reglas. -/
theorem constitucion_congreso_acotada (r : ReglasCortes) (fin : Nat) (e c : Fecha)
    (he : r.eleccionesEnPlazo fin e = true) (hc : r.convocatoriaEnPlazo e c = true) :
    c.ordinal ≤ fin + r.eleccionesHastaDias + r.convocatoriaCongresoDias := by
  simp [eleccionesEnPlazo, convocatoriaEnPlazo] at he hc
  omega

/-- Art. 68.6 con el texto vigente: como mucho 85 días. -/
theorem constitucion_congreso_85 (fin : Nat) (e c : Fecha)
    (he : vigenteCortes.eleccionesEnPlazo fin e = true)
    (hc : vigenteCortes.convocatoriaEnPlazo e c = true) : c.ordinal ≤ fin + 85 :=
  constitucion_congreso_acotada vigenteCortes fin e c he hc

/-- Arts. 68.4 y 69.6: la disolución nunca alarga el mandato. -/
theorem disolucion_no_alarga (r : ReglasCortes) (c : Camara) (e : Fecha) (d : Option Fecha) :
    r.finMandato c e d ≤ r.finMandato c e none := by
  cases d <;> simp [finMandato]; omega

/-! ### Composición, mayorías y quórum -/

/-- Arts. 68.1 y 79: todo acuerdo del Congreso se adopta sobre un número de
miembros que el art. 68.1 admite, para cualesquiera reglas y composición. -/
theorem acuerdo_congreso_tamano (r : ReglasCortes) (c : ComposicionCamaras) (v : Votacion)
    (u : Umbral) (h : r.acuerdo c .congreso v u = true) : r.congresoValido v.miembros = true := by
  simp only [acuerdo, votacionEnCamara, composicionValida, ComposicionCamaras.votacionValida,
    ComposicionCamaras.miembros, Bool.and_eq_true, beq_iff_eq] at h
  simp_all

/-- Arts. 69 y 79: todo acuerdo del Senado se adopta sobre un Senado no vacío
con al menos los Senadores de los arts. 69.3-4. -/
theorem acuerdo_senado_tamano (r : ReglasCortes) (c : ComposicionCamaras) (v : Votacion)
    (u : Umbral) (h : r.acuerdo c .senado v u = true) :
    0 < v.miembros ∧ r.senadoMinimo ≤ v.miembros := by
  simp only [acuerdo, votacionEnCamara, composicionValida, ComposicionCamaras.votacionValida,
    ComposicionCamaras.miembros, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  simp_all

/-- Regresión: una composición con 299 Diputados no es admisible y ninguna
votación, ni unánime, forma acuerdo en ella. -/
theorem composicion_invalida :
    vigenteCortes.composicionValida { diputados := 299, senadores := 265 } = false ∧
      vigenteCortes.acuerdo { diputados := 299, senadores := 265 } .congreso
        { miembros := 299, aFavor := 299 }
        .mayoriaAbsoluta = false ∧
      vigenteCortes.composicionValida { diputados := 350, senadores := 1 } = false := by decide

/-- Regresión: una votación con el tamaño de la otra Cámara no es votación del
Congreso. -/
theorem votacion_camara_equivocada :
    vigenteCortes.acuerdo composicionEjemplo .congreso { miembros := 265, aFavor := 265 }
        .mayoriaAbsoluta = false ∧
      vigenteCortes.acuerdo composicionEjemplo .senado { miembros := 265, aFavor := 265 }
        .mayoriaAbsoluta = true := by decide

/-- Art. 79.1: con recuento coherente, una mayoría absoluta asegura el quórum
del texto vigente. -/
theorem quorum_de_mayoriaAbsoluta (v : Votacion) (hc : v.aFavor + v.enContra ≤ v.presentes)
    (h : Umbral.mayoriaAbsoluta.cumple v = true) :
    vigenteCortes.quorum.supera v.presentes v.miembros = true := by
  simp [Umbral.cumple, Umbral.mayoriaAbsoluta, Umbral.total, Fraccion.supera,
    vigenteCortes] at *
  omega

/-- Art. 79: 176 de 350 presentes aprueban un acuerdo ordinario; 175
presentes no forman quórum aunque todos voten a favor. -/
theorem quorum_350 :
    vigenteCortes.acuerdoOrdinario composicionEjemplo .congreso
        { miembros := 350, aFavor := 176 } = true ∧
      vigenteCortes.acuerdoOrdinario composicionEjemplo .congreso
        { miembros := 350, aFavor := 175, presentes := 175 } = false := by decide

/-- Art. 90.2: la mayoría simple no computa abstenciones; 100 a favor, 90 en
contra y 160 abstenciones bastan para la mayoría simple pero no para la de
presentes del art. 79.2. -/
theorem simple_vs_presentes :
    let v : Votacion := { miembros := 350, aFavor := 100, presentes := 350, enContra := 90 }
    Umbral.mayoriaSimple.cumple v = true ∧ Umbral.mayoriaPresentes.cumple v = false := by
  decide

/-- Con recuento coherente, la mayoría absoluta implica la simple. -/
theorem simple_de_absoluta (v : Votacion) (hc : v.valida)
    (h : Umbral.mayoriaAbsoluta.cumple v = true) : Umbral.mayoriaSimple.cumple v = true := by
  simp [Umbral.cumple, Umbral.mayoriaAbsoluta, Umbral.mayoriaSimple,
    Umbral.total, Fraccion.supera] at *
  omega

/-- Art. 74.2: si las Cámaras discrepan y la Comisión Mixta no logra la
aprobación, decide el Congreso por mayoría absoluta, diga lo que diga el
Senado. -/
theorem decisionConjunta_congreso_decide (r : ReglasCortes) (c : ComposicionCamaras)
    (vc vs mc ms f : Votacion)
    (hv : (r.votacionEnCamara c .congreso vc && r.votacionEnCamara c .senado vs) = true)
    (hm : (r.votacionEnCamara c .congreso mc && r.votacionEnCamara c .senado ms) = true)
    (hf : r.votacionEnCamara c .congreso f = true)
    (hdis : (r.mayoriaDecisionConjunta.cumple vc == r.mayoriaDecisionConjunta.cumple vs) = false)
    (hmixta : (r.mayoriaDecisionConjunta.cumple mc && r.mayoriaDecisionConjunta.cumple ms) =
      false) :
    r.decisionConjunta c vc vs (some (mc, ms)) (some f) =
      some (r.mayoriaDecisionFinalCongreso.cumple f) := by
  simp only [decisionConjunta, hv, hm, hf, hdis, hmixta]
  rfl

/-! ### Ley orgánica, delegación y Decreto-ley -/

/-- Art. 82.1: ninguna delegación válida recae sobre una materia orgánica
mientras rija la exclusión. -/
theorem delegacion_no_organica (r : ReglasCortes) (d : Delegacion)
    (hex : r.delegacionExcluyeOrganicas = true) (h : r.delegacionValida d = true) :
    d.materias.any r.materiasOrganicas.contains = false := by
  simp only [delegacionValida, hex, Bool.true_and, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact h.1

/-- Arts. 82.3 y 83: una delegación con subdelegación, sin plazo o, si es de
bases, retroactiva, no es válida. -/
theorem delegacion_invalida (r : ReglasCortes) (d : Delegacion) :
    (d.permiteSubdelegacion = true ∨ d.plazo = none ∨
      (d.ley = .leyBases ∧ d.autorizaRetroactividad = true)) →
    r.delegacionValida d = false := by
  intro h
  rcases h with h | h | ⟨h1, h2⟩
  · simp [delegacionValida, delegacionFormalValida, h]
  · simp [delegacionValida, delegacionFormalValida, h]
  · simp [delegacionValida, delegacionFormalValida, h1, h2]

/-- Ley de bases de ejemplo para un texto articulado. Auxiliar. -/
def basesEjemplo : Delegacion :=
  { materias := [.general], forma := .textoArticulado, ley := .leyBases, expresa := true,
    plazo := some (.meses 6), alGobierno := true, permiteSubdelegacion := false,
    delimitaObjetoYAlcance := true, fijaPrincipiosYCriterios := true }

/-- Art. 82.4-6: la ley de bases del ejemplo es válida; sin delimitar objeto y
criterios, o excluyendo el control de los Tribunales, no lo es. Una refundición
sin especificar su alcance tampoco. -/
theorem delegacion_82_4_6 :
    vigenteCortes.delegacionValida basesEjemplo = true ∧
      vigenteCortes.delegacionValida { basesEjemplo with fijaPrincipiosYCriterios := false } =
        false ∧
      vigenteCortes.delegacionValida { basesEjemplo with excluyeControlTribunales := true } =
        false ∧
      vigenteCortes.delegacionValida
        { basesEjemplo with controlesAdicionales := ["dictamen previo"] } = true ∧
      vigenteCortes.delegacionValida
        { basesEjemplo with
          forma := .refundicion, ley := .leyOrdinaria, determinaAmbitoNormativo := true } =
        false ∧
      vigenteCortes.delegacionValida
        { basesEjemplo with
          forma := .refundicion, ley := .leyOrdinaria, determinaAmbitoNormativo := true,
          alcanceRefundicion := some .textoUnico } = true := by decide

/-- Art. 82.3: agotada por el uso, vencido el plazo o antes del otorgamiento,
la delegación no se puede ejercer. -/
theorem delegacion_agotada_o_vencida (r : ReglasCortes) (d : Delegacion) (o hoy : Fecha)
    (agotada : Bool) (p : Plazo) (hp : d.plazo = some p)
    (h : agotada = true ∨ p.vencimiento o < hoy.ordinal ∨ hoy.ordinal < o.ordinal) :
    r.puedeEjercerDelegacion d o hoy agotada = false := by
  rcases h with h | h | h
  · simp [puedeEjercerDelegacion, h]
  · simp [puedeEjercerDelegacion, hp, Plazo.dentro]
    omega
  · simp [puedeEjercerDelegacion, hp, Plazo.dentro]
    omega

/-- Art. 84: con una delegación en vigor, el Gobierno detiene una proposición o
una enmienda contraria, pero no la proposición que deroga la ley de
delegación; tampoco detiene nada cuando la delegación ya se agotó. -/
theorem art84_oposicion :
    let o : Fecha := ⟨2027, 1, 1⟩
    let hoy : Fecha := ⟨2027, 3, 1⟩
    vigenteCortes.tramitacionProsigue basesEjemplo o hoy false
        { clase := .proposicion, contraria := true } true = false ∧
      vigenteCortes.tramitacionProsigue basesEjemplo o hoy false
        { clase := .enmienda, contraria := true } true = false ∧
      vigenteCortes.tramitacionProsigue basesEjemplo o hoy false
        { clase := .proposicion, contraria := true, derogaLeyDelegacion := true } true = true ∧
      vigenteCortes.tramitacionProsigue basesEjemplo o hoy false
        { clase := .enmienda, contraria := true, derogaLeyDelegacion := true } true = false ∧
      vigenteCortes.tramitacionProsigue basesEjemplo o hoy true
        { clase := .proposicion, contraria := true } true = true ∧
      vigenteCortes.tramitacionProsigue basesEjemplo o hoy false
        { clase := .proposicion, contraria := false } true = true := by decide

/-- Arts. 85 y 86.1: títulos de las disposiciones del Gobierno con rango de
ley. -/
theorem titulos_85_86 :
    vigenteCortes.tituloDisposicion .legislacionDelegada = "Decretos Legislativos" ∧
      vigenteCortes.tituloDisposicion .urgenteNecesidad = "Decretos-leyes" := by decide

/-- Arts. 81.2 y 86.1: con el texto vigente, ninguna materia de ley orgánica,
incluidas las demás reservas del art. 81.1, puede regularse por Decreto-ley. -/
theorem decretoLey_excluye_organicas :
    vigenteCortes.materiasOrganicas.all
      (fun m => vigenteCortes.decretoLeyAdmisible [m] == false) = true ∧
      vigenteCortes.decretoLeyAdmisible [.otraReservaOrganica] = false ∧
      vigenteCortes.decretoLeyAdmisible [.tributaria] = true := by decide

/-- Arts. 81.2 y 86.1: mientras rija la exclusión, un Decreto-ley admisible no
toca ninguna materia orgánica, para cualesquiera reglas. -/
theorem decretoLey_no_organico (r : ReglasCortes) (ms : List Materia)
    (hex : r.decretoLeyExcluyeOrganicas = true) (h : r.decretoLeyAdmisible ms = true) :
    ms.any r.materiasOrganicas.contains = false := by
  simp only [decretoLeyAdmisible, hex, Bool.true_and, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact h.2

/-- Art. 86.2: pasado el plazo de convalidación, un Decreto-ley nunca sigue
siendo provisional, sean cuales sean las reglas, la composición y el
pronunciamiento. -/
theorem decretoLey_termina (r : ReglasCortes) (c : ComposicionCamaras) (prom hoy : Fecha)
    (pr : Option (Fecha × Votacion))
    (h : prom.ordinal + r.plazoConvalidacionDias < hoy.ordinal) :
    r.estadoDecretoLey c .congreso prom pr hoy ≠ .provisional := by
  unfold estadoDecretoLey
  rcases pr with _ | ⟨f, v⟩
  · simp [h]
  · simp only
    split
    · split <;> simp
    · simp

/-- Art. 86.2-3: el último día del plazo el Decreto-ley sin pronunciamiento
sigue siendo provisional y tramitable como proyecto; al día siguiente queda
derogado. Un pronunciamiento fechado antes de la promulgación no cuenta. -/
theorem decretoLey_dia_30 :
    let prom : Fecha := ⟨2026, 12, 1⟩
    vigenteCortes.estadoDecretoLey composicionEjemplo .congreso prom none ⟨2026, 12, 31⟩ = .provisional ∧
      vigenteCortes.tramitableComoProyecto prom ⟨2026, 12, 31⟩ = true ∧
      vigenteCortes.tramitableComoProyecto prom ⟨2026, 11, 30⟩ = false ∧
      vigenteCortes.estadoDecretoLey composicionEjemplo .congreso prom none ⟨2027, 1, 1⟩ = .derogado ∧
      vigenteCortes.estadoDecretoLey composicionEjemplo .congreso prom
        (some (⟨2026, 11, 30⟩, { miembros := 350, aFavor := 300 })) ⟨2026, 12, 2⟩ =
        .provisional ∧
      vigenteCortes.estadoDecretoLey composicionEjemplo .congreso prom
        (some (⟨2026, 12, 10⟩, { miembros := 350, aFavor := 300 })) ⟨2026, 12, 12⟩ =
        .convalidado := by decide

/-- Arts. 78.2 y 86.2: durante la disolución, la Diputación Permanente puede
convalidar por mayoría de sus propios miembros. -/
theorem decretoLey_convalidacion_diputacion :
    vigenteCortes.estadoDecretoLey composicionEjemplo .diputacionPermanente
      ⟨2026, 12, 1⟩
      (some (⟨2026, 12, 20⟩, { miembros := 21, aFavor := 11 })) ⟨2026, 12, 31⟩ =
        .convalidado := by decide

/-- Una Diputación con menos de veintiún miembros no puede producir ese mismo
effecto. -/
example :
    vigenteCortes.estadoDecretoLey { composicionEjemplo with diputacion := 3 }
      .diputacionPermanente ⟨2026, 12, 1⟩
      (some (⟨2026, 12, 20⟩, { miembros := 3, aFavor := 2 })) ⟨2026, 12, 31⟩ =
        .provisional := by decide

/-! ### Iniciativa -/

/-- Proyecto de materia general, para los ejemplos. Auxiliar. -/
def proyectoGeneral : Proyecto := { materias := [.general] }

/-- Proyecto de ley orgánica, para los ejemplos. Auxiliar. -/
def proyectoOrganico : Proyecto := { materias := [.regimenElectoral] }

/-- Art. 87.3: 500.000 firmas bastan; 499.999 no. -/
theorem iniciativa_popular_500000 :
    vigenteCortes.iniciativaAdmisible (.popular 500000) proyectoGeneral = true ∧
      vigenteCortes.iniciativaAdmisible (.popular 499999) proyectoGeneral = false := by
  decide

/-- Art. 87.3: ninguna cantidad de firmas abre una iniciativa popular en
materia tributaria ni en una ley orgánica. -/
theorem iniciativa_popular_excluida (n : Nat) :
    vigenteCortes.iniciativaAdmisible (.popular n) { materias := [.tributaria] } = false ∧
      vigenteCortes.iniciativaAdmisible (.popular n)
        { materias := [.derechosFundamentales] } = false := by
  simp [iniciativaAdmisible, vigenteCortes, tipoLey]

/-- Art. 87.3: más firmas nunca vuelven inadmisible una iniciativa popular. -/
theorem iniciativa_popular_monotona (r : ReglasCortes) (p : Proyecto) {a b : Nat}
    (hab : a ≤ b) (h : r.iniciativaAdmisible (.popular a) p = true) :
    r.iniciativaAdmisible (.popular b) p = true := by
  simp only [iniciativaAdmisible, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨⟨by omega, h.1.2⟩, h.2⟩

/-- Art. 87.2: una Asamblea delega de uno a tres miembros. -/
theorem delegados_asamblea :
    ((List.range 5).map fun d =>
        vigenteCortes.iniciativaAdmisible (.asambleaProposicion d) proyectoGeneral) =
      [false, true, true, true, false] := by decide

/-- Art. 89.1: la prioridad de los proyectos no impide una proposición; una
enmienda que suprima esa garantía sí lo haría. -/
theorem prioridad_proyectos :
    vigenteCortes.iniciativaEjercitable .congreso proyectoGeneral true = true ∧
      ({ vigenteCortes with prioridadProyectosNoImpideProposiciones := false }
        ).iniciativaEjercitable .congreso proyectoGeneral true = false := by decide

/-- Art. 75.3: las leyes orgánicas, las de bases y los Presupuestos no se
delegan en Comisión; una ley ordinaria general sí. -/
theorem comision :
    vigenteCortes.delegableEnComision proyectoGeneral = true ∧
      vigenteCortes.delegableEnComision { materias := [.estatutoAutonomia] } = false ∧
      vigenteCortes.delegableEnComision { materias := [.general], deBases := true } = false ∧
      vigenteCortes.delegableEnComision { materias := [.presupuestos] } = false := by decide

/-! ### Procedimiento legislativo -/

/-- Cada paso efectivo hace bajar el rango de la fase. -/
theorem paso_decrece (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto) {s s' : Fase}
    {e : Evento} (h : r.paso c p s e = some s') : rango s' < rango s := by
  unfold paso at h
  split at h <;> (repeat' split at h) <;> simp_all [rango]
  all_goals (try obtain ⟨_, h⟩ := h)
  all_goals (subst_vars; simp)

/-- Terminación: sea cual sea la sucesión de eventos, el procedimiento cambia
de fase como mucho tantas veces como su rango. -/
theorem pasosEfectivos_le_rango (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (s : Fase) (es : List Evento) : r.pasosEfectivos c p s es ≤ rango s := by
  induction es generalizing s with
  | nil => simp [pasosEfectivos]
  | cons e es ih =>
    simp only [pasosEfectivos]
    split
    · next s' h =>
      have := paso_decrece r c p h
      have := ih s'
      omega
    · exact ih s

/-- Desde la presentación en el Congreso hay como mucho cuatro cambios de fase
hasta la ley o el decaimiento. -/
theorem procedimiento_cuatro_pasos (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (es : List Evento) : r.pasosEfectivos c p .congreso es ≤ 4 :=
  pasosEfectivos_le_rango r c p .congreso es

/-- Las fases finales no admiten más pasos. -/
theorem fases_finales (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto) (e : Evento)
    (n : Nat) (l : List Bool) : r.paso c p (.ley n l) e = none ∧ r.paso c p .decaido e = none := by
  cases e <;> simp [paso]

/-- Arts. 68.1 y 81.2: en el Congreso, ninguna votación de tamaño
inconstitucional cambia la fase, sea cual sea la composición declarada. -/
theorem congreso_tamano_invalido (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (f : Fecha) (v : Votacion) (hv : r.congresoValido v.miembros = false) :
    r.paso c p .congreso (.votacionCongreso f v) = none := by
  have : r.votacionEnCamara c .congreso v = false := by
    cases hc : r.votacionEnCamara c .congreso v
    · rfl
    · have := acuerdo_congreso_tamano r c v ⟨.miembros, ⟨0, 1, false⟩⟩
        (by simp [acuerdo, hc, Umbral.cumple, Fraccion.supera])
      rw [hv] at this
      exact absurd this (by decide)
  simp [paso, this]

/-- Regresión: dos votos favorables sobre tres miembros no aprueban una ley
orgánica (ni ninguna otra), sea cual sea la composición declarada. -/
theorem organica_dos_de_tres (c : ComposicionCamaras) (f : Fecha) :
    vigenteCortes.paso c proyectoOrganico .congreso
      (.votacionCongreso f { miembros := 3, aFavor := 2 }) = none :=
  congreso_tamano_invalido vigenteCortes c proyectoOrganico f _ (by decide)

/-- Regresión: un voto favorable de un Senado de un miembro no es veto, sea cual
sea la composición declarada. -/
theorem veto_uno_de_uno (c : ComposicionCamaras) (p : Proyecto) (rec f : Fecha) :
    vigenteCortes.paso c p (.senado rec) (.actoSenado f (.veto { miembros := 1, aFavor := 1 })) =
      none := by
  have : vigenteCortes.acuerdo c .senado { miembros := 1, aFavor := 1 }
      vigenteCortes.mayoriaVeto = false := by
    cases hc : vigenteCortes.acuerdo c .senado { miembros := 1, aFavor := 1 }
        vigenteCortes.mayoriaVeto
    · rfl
    · have := (acuerdo_senado_tamano vigenteCortes c _ _ hc).2
      rw [senado_minimo_21] at this
      exact absurd this (by decide)
  simp [paso, this]

/-- Art. 90.2: el Senado no puede bloquear. Pasado su plazo sin veto ni
enmiendas, el texto inicial queda aprobado el último día del plazo. -/
theorem senado_no_bloquea (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (rec f : Fecha) (h : (r.plazoSenadoPara p).vencimiento rec < f.ordinal) :
    r.paso c p (.senado rec) (.transcurso f) =
      some (.sancion ((r.plazoSenadoPara p).vencimiento rec) []) := by
  simp [paso, h]

/-- Art. 90.2: un veto presentado fuera de plazo no tiene efecto. -/
theorem veto_extemporaneo (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (rec f : Fecha) (v : Votacion) (h : (r.plazoSenadoPara p).vencimiento rec < f.ordinal) :
    r.paso c p (.senado rec) (.actoSenado f (.veto v)) = none := by
  have : ¬ f.ordinal ≤ (r.plazoSenadoPara p).vencimiento rec := by omega
  simp [paso, Plazo.dentro, this]

/-- Art. 90.2: un veto con fecha anterior a la recepción del texto no tiene
efecto. -/
theorem veto_anterior_a_recepcion (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (rec f : Fecha) (v : Votacion) (h : f.ordinal < rec.ordinal) :
    r.paso c p (.senado rec) (.actoSenado f (.veto v)) = none := by
  have : ¬ rec.ordinal ≤ f.ordinal := by omega
  simp [paso, Plazo.dentro, this]

/-- Art. 91: no hay veto regio. Desde la fase de sanción solo se llega a la
ley, con el mismo texto. -/
theorem sin_veto_regio (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto) (a : Nat)
    (l : List Bool) (e : Evento) (s : Fase) (h : r.paso c p (.sancion a l) e = some s) :
    ∃ n, s = .ley n l := by
  cases e <;> simp [paso] at h
  exact ⟨_, h.2.symm⟩

/-- Art. 91: una sanción posterior al plazo o anterior a la aprobación no
convierte el texto en ley. -/
theorem sancion_fuera_de_plazo (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (a : Nat) (l : List Bool) (f : Fecha)
    (h : a + r.plazoSancionDias < f.ordinal ∨ f.ordinal < a) :
    r.paso c p (.sancion a l) (.sancionRegia f) = none := by
  have : r.sancionEnPlazo a f = false := by
    simp only [sancionEnPlazo, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    omega
  simp [paso, this]

/-- Regresión con el texto vigente: aprobada la ley el 1 de marzo de 2027, la
sanción del 16 de marzo cabe y la del 17 de marzo, o la del 28 de febrero, no. -/
theorem sancion_tardia :
    let a := Fecha.ordinal ⟨2027, 3, 1⟩
    vigenteCortes.paso composicionEjemplo proyectoGeneral (.sancion a [])
        (.sancionRegia ⟨2027, 3, 16⟩) = some (.ley (Fecha.ordinal ⟨2027, 3, 16⟩) []) ∧
      vigenteCortes.paso composicionEjemplo proyectoGeneral (.sancion a [])
        (.sancionRegia ⟨2027, 3, 17⟩) = none ∧
      vigenteCortes.paso composicionEjemplo proyectoGeneral (.sancion a [])
        (.sancionRegia ⟨2027, 2, 28⟩) = none := by decide

/-- Arts. 90.3 y 91 con el texto vigente: en un proyecto urgente que el Senado
deja pasar, la sanción vence a los 35 días de la recepción en el Senado
(20 + 15). -/
theorem urgente_sancion_35 (p : Proyecto) (hu : p.urgente = true) (rec : Fecha) :
    (vigenteCortes.plazoSenadoPara p).vencimiento rec + vigenteCortes.plazoSancionDias =
      rec.ordinal + 35 := by
  simp [plazoSenadoPara, hu, vigenteCortes, Plazo.vencimiento]

/-- Art. 90.2: la ratificación tras el veto es monótona en el tiempo: lo que
basta un día basta cualquier día posterior. -/
theorem ratificaVeto_monotona (r : ReglasCortes) (c : ComposicionCamaras) (p : Proyecto)
    (i f g : Fecha) (v : Votacion) (hfg : f.ordinal ≤ g.ordinal)
    (h : r.ratificaVeto c p i f v = true) : r.ratificaVeto c p i g v = true := by
  unfold ratificaVeto at *
  cases hT : r.tipoLey p <;> simp only [hT] at *
  · simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at *
    rcases h with ⟨hi, h | ⟨h1, h2⟩⟩
    · exact ⟨by omega, Or.inl h⟩
    · exact ⟨by omega, Or.inr ⟨by omega, h2⟩⟩
  · simp only [Bool.and_eq_true, decide_eq_true_eq] at *
    exact ⟨by omega, h.2⟩

/-- Art. 81.2 frente al art. 90.2: con el texto vigente, una ley orgánica
vetada solo se ratifica con mayoría absoluta del Congreso, por mucho tiempo que
pase. -/
theorem organica_ratifica_absoluta (c : ComposicionCamaras) (p : Proyecto) (i f : Fecha)
    (v : Votacion) (ho : vigenteCortes.tipoLey p = .organica)
    (h : vigenteCortes.ratificaVeto c p i f v = true) : v.mayoriaAbsoluta := by
  rw [ratificaVeto, ho] at h
  simp [acuerdo, vigenteCortes, Umbral.cumple, Umbral.mayoriaAbsoluta,
    Umbral.total, Fraccion.supera] at h
  omega

/-- Art. 90.2: ejemplo completo. Ley ordinaria, veto del Senado por mayoría
absoluta, intento de ratificación con mayoría simple antes de los dos meses
(sin efecto) y después (eficaz), sanción el día 20. -/
theorem ejemplo_veto :
    let veto : Votacion := { miembros := 265, aFavor := 140 }
    let simple : Votacion := { miembros := 350, aFavor := 170, enContra := 160 }
    let eventos :=
      [ Evento.votacionCongreso ⟨2027, 1, 12⟩ { miembros := 350, aFavor := 180 },
        .actoSenado ⟨2027, 2, 10⟩ (.veto veto),
        .votacionCongreso ⟨2027, 3, 1⟩ simple,
        .votacionCongreso ⟨2027, 4, 12⟩ simple,
        .sancionRegia ⟨2027, 4, 20⟩ ]
    vigenteCortes.ejecutar composicionEjemplo proyectoGeneral .congreso eventos =
        .ley (Fecha.ordinal ⟨2027, 4, 20⟩) [] ∧
      vigenteCortes.pasosEfectivos composicionEjemplo proyectoGeneral .congreso eventos = 4 := by
  decide

/-- Arts. 81.2 y 90.2: ejemplo de enmiendas en una ley orgánica. El Senado
introduce dos enmiendas; el Congreso acepta la primera por mayoría simple y
rechaza la segunda. Sin votación final no hay cierre; con votación final por
mayoría absoluta pasa a sanción con la primera enmienda; sin esa mayoría
decae. -/
theorem ejemplo_enmiendas_organica :
    let acepta : Votacion := { miembros := 350, aFavor := 150, enContra := 140 }
    let rechaza : Votacion := { miembros := 350, aFavor := 140, enContra := 150 }
    let s := Fase.enmendado ⟨2027, 2, 10⟩ 2
    vigenteCortes.paso composicionEjemplo proyectoOrganico s
        (.pronunciamientoEnmiendas ⟨2027, 2, 20⟩ [acepta, rechaza] none) = none ∧
      vigenteCortes.paso composicionEjemplo proyectoOrganico s
        (.pronunciamientoEnmiendas ⟨2027, 2, 20⟩ [acepta, rechaza]
          (some { miembros := 350, aFavor := 176 })) =
        some (.sancion (Fecha.ordinal ⟨2027, 2, 20⟩) [true, false]) ∧
      vigenteCortes.paso composicionEjemplo proyectoOrganico s
        (.pronunciamientoEnmiendas ⟨2027, 2, 20⟩ [acepta, rechaza]
          (some { miembros := 350, aFavor := 175 })) = some .decaido ∧
      vigenteCortes.paso composicionEjemplo proyectoOrganico s
        (.pronunciamientoEnmiendas ⟨2027, 2, 9⟩ [acepta, rechaza]
          (some { miembros := 350, aFavor := 176 })) = none ∧
      vigenteCortes.paso composicionEjemplo proyectoOrganico s
        (.pronunciamientoEnmiendas ⟨2027, 2, 20⟩ [acepta]
          (some { miembros := 350, aFavor := 176 })) = none := by decide

/-- Art. 90.2: `mayoriaEnmiendasCongreso` decide qué enmiendas se aceptan. Con
una enmienda (no vigente) que exigiera mayoría absoluta, la misma votación de
150 contra 140 rechazaría la enmienda. -/
theorem mayoriaEnmiendas_decide :
    let acepta : Votacion := { miembros := 350, aFavor := 150, enContra := 140 }
    let s := Fase.enmendado ⟨2027, 2, 10⟩ 1
    let e := Evento.pronunciamientoEnmiendas ⟨2027, 2, 20⟩ [acepta] none
    vigenteCortes.paso composicionEjemplo proyectoGeneral s e =
        some (.sancion (Fecha.ordinal ⟨2027, 2, 20⟩) [true]) ∧
      ({ vigenteCortes with mayoriaEnmiendasCongreso := .mayoriaAbsoluta }).paso
        composicionEjemplo proyectoGeneral s e =
        some (.sancion (Fecha.ordinal ⟨2027, 2, 20⟩) [false]) := by decide

/-! ### Referéndum y tratados -/

/-- Arts. 89.2 y 90.1: con el texto vigente, también la proposición del
Senado empieza en el Congreso. -/
theorem senado_remite_al_congreso :
    vigenteCortes.camaraDeEntrada .senado proyectoGeneral = some .congreso := by decide

/-- Art. 92.2: sin propuesta del Presidente del Gobierno no hay referéndum
consultivo, sea cual sea la votación del Congreso. -/
theorem referendum_requiere_propuesta (r : ReglasCortes) (c : ComposicionCamaras) (t : Bool)
    (v : Votacion) : r.referendumConvocable c t false v = false := by
  simp [referendumConvocable]

/-- Art. 92.1-2: con el texto vigente, una decisión de especial trascendencia
propuesta por el Presidente y autorizada por el Congreso puede someterse a
referéndum; una sin esa trascendencia no. -/
theorem referendum_92 :
    vigenteCortes.referendumConvocable composicionEjemplo true true
        { miembros := 350, aFavor := 200 } = true ∧
      vigenteCortes.referendumConvocable composicionEjemplo false true
        { miembros := 350, aFavor := 200 } = false := by decide

/-- Arts. 93 y 94: un tratado de cesión de competencias va por ley orgánica,
uno militar por autorización de las Cortes y uno sin las clases del art. 94.1
solo se comunica. -/
theorem tratados :
    vigenteCortes.autorizacionTratado [.cesionCompetencias, .politico] = .leyOrganica ∧
      vigenteCortes.autorizacionTratado [.militar] = .autorizacionCortes ∧
      vigenteCortes.autorizacionTratado [.otro] = .informacion := by decide

/-- Art. 93, segunda frase: Cortes y Gobierno pueden ser garantes. -/
theorem garantes_93 :
    vigenteCortes.garanteTratadoCesion .cortesGenerales = true ∧
      vigenteCortes.garanteTratadoCesion .gobierno = true := by decide

/-- Art. 96.2: fuera de los tratados de cesión, la denuncia sigue el mismo
procedimiento que la aprobación, para cualesquiera reglas. -/
theorem denuncia_como_aprobacion (r : ReglasCortes) (clases : List ClaseTratado)
    (h : clases.any r.tratadosLeyOrganica.contains = false) :
    r.autorizacionDenuncia clases = r.autorizacionTratado clases := by
  simp [autorizacionDenuncia, autorizacionTratado, h]

/-- Art. 95.1: un tratado contrario a la Constitución no se celebra sin
revisión previa. -/
theorem tratado_contrario : tratadoCelebrable true false = false := rfl

/-- Art. 95.2: requieren el Gobierno y cada Cámara por acuerdo de su Pleno; un
acuerdo con el recuento de la otra Cámara no vale. -/
theorem requerimiento_95_2 :
    vigenteCortes.requerimientoTratadoProcede composicionEjemplo .gobierno = true ∧
      vigenteCortes.requerimientoTratadoProcede composicionEjemplo
        (.camara .senado { miembros := 265, aFavor := 140 }) = true ∧
      vigenteCortes.requerimientoTratadoProcede composicionEjemplo
        (.camara .congreso { miembros := 265, aFavor := 140 }) = false := by decide

/-- Art. 96.1: el tratado válido y publicado forma parte del ordenamiento y
solo se altera por sus propias normas o por el Derecho internacional general,
no por una norma interna. -/
theorem tratados_96_1 :
    vigenteCortes.tratadoEnOrdenamiento true true = true ∧
      vigenteCortes.tratadoEnOrdenamiento true false = false ∧
      vigenteCortes.alteracionTratadoAdmisible .previstaEnTratado = true ∧
      vigenteCortes.alteracionTratadoAdmisible .normaInterna = false := by decide

/-! ### Enmiendas como datos -/

/-- Ejemplo de enmienda (no vigente) al art. 87.3: 750.000 firmas. -/
def enmiendaFirmas : ReglasCortes := { vigenteCortes with firmasIniciativaPopular := 750000 }

/-- La enmienda del ejemplo vuelve inadmisible una iniciativa que hoy lo es y
conserva los invariantes. -/
theorem enmiendaFirmas_efecto :
    vigenteCortes.iniciativaAdmisible (.popular 600000) proyectoGeneral = true ∧
      enmiendaFirmas.iniciativaAdmisible (.popular 600000) proyectoGeneral = false ∧
      ReglasCortes.invariantes.all (fun i => i.2 enmiendaFirmas) = true := by decide

/-- Ejemplo de enmienda (no vigente) al art. 68.1 que fija un máximo inferior
al mínimo: rompe el invariante de intervalo no vacío. -/
theorem enmienda_rompe_intervalo :
    ReglasCortes.invariantes.all
      (fun i => i.2 { vigenteCortes with diputadosMaximo := 250 }) = false := by decide

/-- Todas las mayorías entran en el invariante: una enmienda (no vigente) que
hiciera inalcanzable la mayoría sobre las enmiendas del Senado, o la de
sesión extraordinaria, lo rompe. -/
theorem enmienda_rompe_mayorias :
    ReglasCortes.invariantes.all
        (fun i => i.2 { vigenteCortes with
          mayoriaEnmiendasCongreso := ⟨.emitidos, ⟨2, 1, false⟩⟩ }) = false ∧
      ReglasCortes.invariantes.all
        (fun i => i.2 { vigenteCortes with
          mayoriaSesionExtraordinaria := ⟨.miembros, ⟨1, 1, true⟩⟩ }) = false := by decide

/-- Una enmienda (no vigente) que permitiera el Decreto-ley en las demás
reservas orgánicas sin listarlas en el art. 86.1 rompe el invariante. -/
theorem enmienda_rompe_reserva_organica :
    ReglasCortes.invariantes.all
      (fun i => i.2 { vigenteCortes with decretoLeyExcluyeOrganicas := false }) = false := by
  decide

/-- Durante el mandato no basta una detención no flagrante, aunque exista
autorización para procesar (arts. 71.2 y 79.3 son reglas independientes). -/
example : vigenteCortes.detencionAdmisible true false = false := by decide

/-- La comparecencia requerida es obligatoria bajo el art. 76.2. -/
example : vigenteCortes.debeComparecer true = true := by decide

/-- Una petición presentada por manifestación ciudadana es inadmisible (art.
77.1), y el voto delegado es inválido (art. 79.3). -/
example : vigenteCortes.peticionAdmisible true true = false ∧
    vigenteCortes.votoValido false true = false := by decide

end Cortes

end CE78
