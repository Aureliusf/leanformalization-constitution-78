import CE78.Constitucion
import CE78.Texto

/-!
# Título IX. Del Tribunal Constitucional (arts. 159–165)

La composición, las mayorías, los plazos y los umbrales de legitimación
se consultan en `Constitucion.constitucional`.
-/

namespace CE78.Reglas.TribunalConstitucional

open CE78 CE78.Texto

/-! ## Composición y mandato -/

/-- Art. 159.1. Suma de los miembros propuestos al Rey por los cuatro órganos. -/
def totalPropuestas (c : Constitucion) : Nat :=
  let t := c.constitucional
  t.porCongreso + t.porSenado + t.porGobierno + t.porCGPJ

/-- Art. 159.1. Nombramiento por el Rey y distribución de las propuestas
entre los cuatro órganos. -/
def composicionValida (c : Constitucion) (nombradosPorRey : Bool)
    (congreso senado gobierno cgpj : Nat) : Bool :=
  let t := c.constitucional
  nombradosPorRey && congreso == t.porCongreso && senado == t.porSenado &&
    gobierno == t.porGobierno && cgpj == t.porCGPJ && totalPropuestas c == t.miembros

/-- Art. 159.1. Los cupos agotan la composición del Tribunal. -/
theorem sumaPropuestas : totalPropuestas vigente = vigente.constitucional.miembros := by
  decide

/-- Art. 159.1. Distribución de los nombramientos en el texto vigente. -/
theorem composicionVigente :
    composicionValida vigente true 4 4 2 2 = true ∧
    vigente.constitucional.miembros = 12 ∧
    vigente.constitucional.mayoriaPropuesta = .tresQuintos := by decide

/-- Art. 159.1. Mayoría exigida a cada Cámara para su propuesta al Rey. -/
abbrev mayoriaPropuesta (c : Constitucion) (v : Votacion) : Prop :=
  c.constitucional.mayoriaPropuesta.cumple v

/-- Art. 159.1. Los tres quintos de una Cámara no vacía implican mayoría absoluta. -/
theorem mayoriaAbsolutaDePropuesta {v : Votacion} (hm : 0 < v.miembros)
    (h : mayoriaPropuesta vigente v) : v.mayoriaAbsoluta :=
  Votacion.mayoriaAbsoluta_de_tresQuintos hm h

/-- Art. 159.2. Procedencias profesionales admitidas para el nombramiento. -/
inductive Profesion where
  | magistrado | fiscal | profesorUniversidad | funcionarioPublico | abogado
  deriving Repr, DecidableEq

/-- Art. 159.2. Todos los candidatos de las profesiones enumeradas han de
ser juristas de reconocida competencia.

INTERPRETACIÓN: «más de» excluye el aniversario exacto. Basta una fracción
adicional de ejercicio sin esperar al siguiente aniversario. -/
def elegible (c : Constitucion) (_profesion : Profesion) (jurista competenciaReconocida : Bool)
    (aniosCompletos : Nat) (fraccionAdicional : Bool) : Bool :=
  jurista && competenciaReconocida && (aniosCompletos > c.constitucional.antiguedadMinima ||
    (aniosCompletos == c.constitucional.antiguedadMinima && fraccionAdicional))

/-- Art. 159.2. El ejercicio profesional debe superar los quince años. -/
theorem limiteEjercicio :
    elegible vigente .abogado true true 15 false = false ∧
    elegible vigente .abogado true true 15 true = true := by decide

/-- Art. 159.3. Una renovación sustituye una parte igual del Tribunal y
un ciclo completo de renovaciones dura un mandato.

INTERPRETACIÓN: se comprueba el régimen periódico ordinario. No se asignan
turnos iniciales a los órganos proponentes ni se redondean cupos. -/
def renovacionCoherente (c : Constitucion) (miembrosPorTurno : Nat) : Bool :=
  let t := c.constitucional
  t.tercios > 0 && t.tercios * miembrosPorTurno == t.miembros &&
    t.tercios * t.renovacionAnios == t.anios

/-- Art. 159.3. Tres renovaciones de cuatro miembros cubren los nueve años. -/
theorem renovacionVigente :
    vigente.constitucional.anios = 9 ∧ vigente.constitucional.tercios = 3 ∧
    vigente.constitucional.renovacionAnios = 3 ∧ renovacionCoherente vigente 4 = true := by
  decide

/-- Art. 159.3. Ningún otro tamaño de turno permite la renovación por tercios. -/
theorem tamanoTurno {n : Nat} (h : renovacionCoherente vigente n = true) : n = 4 := by
  simp [renovacionCoherente, vigente] at h
  omega

/-- Art. 159.4. Incompatibilidades expresas y remisión residual al régimen
de los miembros del poder judicial. -/
inductive Actividad where
  | mandatoRepresentativo | cargoPolitico | cargoAdministrativo
  | direccionPartido | direccionSindicato | empleoPartido | empleoSindicato
  | carreraJudicial | carreraFiscal | profesional | mercantil
  | otra (incompatibleConPoderJudicial : Bool)
  deriving Repr, DecidableEq

/-- Art. 159.4, párrafos primero y segundo. Para las actividades no
enumeradas se consulta la incompatibilidad judicial.

INTERPRETACIÓN: la remisión «en lo demás» se aplica solo fuera de la
lista expresa. No permite dispensar de una prohibición del primer párrafo. -/
def incompatible : Actividad → Bool
  | .otra incompatibleConPoderJudicial => incompatibleConPoderJudicial
  | _ => true

/-- Art. 159.5. Garantías concurrentes durante el mandato. -/
def garantiasMandato (independiente inamovible : Bool) : Bool :=
  independiente && inamovible

/-- Art. 160. El Pleno propone a uno de sus miembros y el Rey lo nombra
Presidente por el plazo constitucional. -/
def presidenciaValida (c : Constitucion) (miembro propuestaPleno nombradoPorRey : Bool)
    (anios : Nat) : Bool :=
  miembro && propuestaPleno && nombradoPorRey && anios == c.constitucional.presidenteAnios

/-- Art. 160. Duración vigente de la presidencia. -/
theorem mandatoPresidente : vigente.constitucional.presidenteAnios = 3 := by decide

/-! ## Competencia y suspensión -/

/-- Art. 161.1.c. Partes de los conflictos de competencia. -/
inductive Conflicto where
  | estadoYComunidad | entreComunidades
  deriving Repr, DecidableEq

/-- Art. 161.1.a–d. Materias sometidas al Tribunal en todo el territorio español. -/
inductive Competencia where
  | recursoInconstitucionalidad (leyONormaConFuerzaDeLey : Bool)
  | amparo (derecho : Derecho) (objecionConciencia : Bool)
  | conflicto (partes : Conflicto)
  | otra (atribuidaPorConstitucion atribuidaPorLeyOrganica : Bool)
  deriving Repr

/-- Arts. 161.1.a–d y 53.2. Ámbito material de cada vía. En amparo se
consulta el derecho de la tabla correspondiente a la violación alegada.

INTERPRETACIÓN: la entrada conjunta del art. 30 en la tabla de derechos
abre el amparo solo para la objeción de conciencia del art. 30.2, no para
todos los deberes del artículo. -/
def competente : Competencia → Bool
  | .recursoInconstitucionalidad conFuerzaDeLey => conFuerzaDeLey
  | .amparo d objecion => d.amparo && (d.articulo != 30 || objecion)
  | .conflicto _ => true
  | .otra constitucion leyOrganica => constitucion || leyOrganica

/-- Art. 161.2. Impugnar una disposición o resolución autonómica por esta
vía produce la suspensión inmediata. El Tribunal puede ratificarla o levantarla. -/
inductive EstadoSuspension where
  | suspendida | ratificada | levantada
  deriving Repr, DecidableEq

/-- Art. 161.2. Estado inicial tras la impugnación del Gobierno. La
ausencia de impugnación deja sin activar esta vía de suspensión. -/
def suspensionInicial (impugnacionGobierno : Bool) : Option EstadoSuspension :=
  if impugnacionGobierno then some .suspendida else none

/-- Art. 161.2. Comprobación de la decisión del Tribunal desde la impugnación.

INTERPRETACIÓN: el plazo máximo incluye su último instante. El vencimiento
sin decisión no se asimila a un levantamiento ni a una ratificación tácita. -/
def decisionEnPlazo (c : Constitucion) (mesesTranscurridos : Nat)
    (estado : EstadoSuspension) : Bool :=
  estado != .suspendida && mesesTranscurridos ≤ c.constitucional.suspensionMeses

/-- Art. 161.2. Ambas decisiones caben al quinto mes, ninguna después. -/
theorem plazoSuspension (meses : Nat) :
    (decisionEnPlazo vigente meses .ratificada = true ↔ meses ≤ 5) ∧
    (decisionEnPlazo vigente meses .levantada = true ↔ meses ≤ 5) := by
  simp [decisionEnPlazo, vigente]
  exact decide_eq_true_iff

/-! ## Legitimación y cuestión de inconstitucionalidad -/

/-- Art. 162.1.a y b. Recursos con legitimación fijada por la Constitución. -/
inductive Recurso where
  | inconstitucionalidad | amparo
  deriving Repr, DecidableEq

/-- Art. 162.1.a y b. Sujetos que pueden interponer los recursos. -/
inductive Recurrente where
  | presidenteGobierno | defensorPueblo
  | diputados (numero : Nat) | senadores (numero : Nat)
  | ejecutivoColegiadoAutonomico | asambleaAutonomica (procede : Bool)
  | personaNatural (invocaInteresLegitimo : Bool)
  | personaJuridica (invocaInteresLegitimo : Bool)
  | ministerioFiscal
  deriving Repr, DecidableEq

/-- Art. 162.1.a y b. Legitimación por recurso y recurrente.

INTERPRETACIÓN: los números de diputados y senadores son mínimos por
Cámara. No se exige un número exacto ni se suman firmas de ambas Cámaras.

INTERPRETACIÓN: «en su caso» condiciona la legitimación de las Asambleas
autonómicas. Se recibe esa condición como dato sin extenderla a los
órganos colegiados ejecutivos.

INTERPRETACIÓN: invocar interés legítimo se exige a las personas naturales
y jurídicas, no al Defensor del Pueblo ni al Ministerio Fiscal. -/
def legitimado (c : Constitucion) : Recurso → Recurrente → Bool
  | _, .defensorPueblo => true
  | .inconstitucionalidad, .presidenteGobierno
  | .inconstitucionalidad, .ejecutivoColegiadoAutonomico => true
  | .inconstitucionalidad, .asambleaAutonomica procede => procede
  | .inconstitucionalidad, .diputados n => n ≥ c.constitucional.diputadosLegitimados
  | .inconstitucionalidad, .senadores n => n ≥ c.constitucional.senadoresLegitimados
  | .amparo, .personaNatural interes | .amparo, .personaJuridica interes => interes
  | .amparo, .ministerioFiscal => true
  | _, _ => false

/-- Art. 162.1.a. Exactamente el mismo umbral rige en ambas Cámaras. -/
theorem umbralParlamentario (n : Nat) :
    (legitimado vigente .inconstitucionalidad (.diputados n) = true ↔ 50 ≤ n) ∧
    (legitimado vigente .inconstitucionalidad (.senadores n) = true ↔ 50 ≤ n) := by
  simp [legitimado, vigente]

/-- Art. 162.1.b. El Ministerio Fiscal está legitimado para el amparo y
carece de legitimación para el recurso de inconstitucionalidad. -/
theorem amparoFiscal :
    legitimado vigente .amparo .ministerioFiscal = true ∧
    legitimado vigente .inconstitucionalidad .ministerioFiscal = false := by decide

/-- Art. 163. Presupuestos de la cuestión que debe plantear el órgano
judicial en un proceso, dentro de los supuestos establecidos por la ley. -/
def debePlantearCuestion (rangoLey aplicableAlCaso falloDependeDeValidez
    posibleInconstitucionalidad supuestoLegal : Bool) : Bool :=
  rangoLey && aplicableAlCaso && falloDependeDeValidez &&
    posibleInconstitucionalidad && supuestoLegal

/-- Art. 163. La cuestión judicial carece de efectos suspensivos. -/
def cuestionSuspensiva : Bool := false

/-! ## Sentencias -/

/-- Art. 164.1. Publicación obligatoria de la sentencia con los votos
particulares que se hayan formulado. -/
def publicacionConforme (publicadaEnBOE hayVotosParticulares incluyeVotos : Bool) : Bool :=
  publicadaEnBOE && (!hayVotosParticulares || incluyeVotos)

/-- Arts. 161.1.a y 164.1–2. Clases de fallo según su alcance. -/
inductive Fallo where
  | inconstitucionalidad (normaInterpretadaPorJurisprudencia : Bool)
      (hayParteNoAfectada disponeOtraCosa : Bool)
  | soloEstimacionSubjetiva
  | otro
  deriving Repr, DecidableEq

/-- Arts. 161.1.a y 164.1–2. Efectos acumulables de una sentencia. -/
inductive Efecto where
  | irrecurrible | cosaJuzgadaDesde (dia : Nat) | plenosFrenteATodos
  | afectaJurisprudencia | conservaCosaJuzgadaAnterior | subsisteParteNoAfectada
  deriving Repr, DecidableEq

/-- Arts. 161.1.a y 164.1–2. Efectos a partir del fallo y del día de publicación.

INTERPRETACIÓN: el día siguiente fija el inicio de la cosa juzgada. No
se traslada ese plazo a la imposibilidad de recurrir.

INTERPRETACIÓN: solo la estimación exclusivamente subjetiva queda fuera
de los plenos efectos frente a todos. No se excluyen en bloque los fallos
dictados en amparo.

INTERPRETACIÓN: la subsistencia de la parte no afectada opera por defecto.
Un pronunciamiento distinto elimina esa presunción sin predeterminar su contenido. -/
def efectos (diaPublicacion : Nat) (fallo : Fallo) : List Efecto :=
  let comunes : List Efecto := [.irrecurrible, .cosaJuzgadaDesde (diaPublicacion + 1)]
  comunes ++ match fallo with
    | .soloEstimacionSubjetiva => []
    | .otro => [.plenosFrenteATodos]
    | .inconstitucionalidad interpretada hayResto disponeOtraCosa =>
      [.plenosFrenteATodos] ++
      (if interpretada then [.afectaJurisprudencia, .conservaCosaJuzgadaAnterior] else []) ++
      (if hayResto && !disponeOtraCosa then [.subsisteParteNoAfectada] else [])

/-- Art. 164.1. La cosa juzgada desde el día siguiente es común a todo fallo. -/
theorem cosaJuzgada (dia : Nat) (fallo : Fallo) :
    Efecto.cosaJuzgadaDesde (dia + 1) ∈ efectos dia fallo := by
  simp [efectos]

/-! ## Cobertura -/

/-- Arts. 159–165. Estado de cada apartado del título IX. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloIX.a159_1.formalizado "CE78.Reglas.TribunalConstitucional.composicionValida"
  , TituloIX.a159_2.formalizado "CE78.Reglas.TribunalConstitucional.elegible"
  , TituloIX.a159_3.formalizado "CE78.Reglas.TribunalConstitucional.renovacionCoherente"
  , TituloIX.a159_4.formalizado "CE78.Reglas.TribunalConstitucional.incompatible"
  , TituloIX.a159_4_2.formalizado "CE78.Reglas.TribunalConstitucional.incompatible"
  , TituloIX.a159_5.formalizado "CE78.Reglas.TribunalConstitucional.garantiasMandato"
  , TituloIX.a160.formalizado "CE78.Reglas.TribunalConstitucional.presidenciaValida"
  , TituloIX.a161_1.formalizado "CE78.Reglas.TribunalConstitucional.Competencia"
  , TituloIX.a161_1_a.formalizado "CE78.Reglas.TribunalConstitucional.efectos"
  , TituloIX.a161_1_b.formalizado "CE78.Reglas.TribunalConstitucional.competente"
  , TituloIX.a161_1_c.formalizado "CE78.Reglas.TribunalConstitucional.Conflicto"
  , TituloIX.a161_1_d.formalizado "CE78.Reglas.TribunalConstitucional.competente"
  , TituloIX.a161_2.formalizado "CE78.Reglas.TribunalConstitucional.decisionEnPlazo"
  , TituloIX.a162_1.formalizado "CE78.Reglas.TribunalConstitucional.legitimado"
  , TituloIX.a162_1_a.formalizado "CE78.Reglas.TribunalConstitucional.legitimado"
  , TituloIX.a162_1_b.formalizado "CE78.Reglas.TribunalConstitucional.legitimado"
  , TituloIX.a162_2.declarativo "La ley orgánica determina la legitimación en los demás casos."
  , TituloIX.a163.formalizado "CE78.Reglas.TribunalConstitucional.debePlantearCuestion"
  , TituloIX.a164_1.formalizado "CE78.Reglas.TribunalConstitucional.efectos"
  , TituloIX.a164_2.formalizado "CE78.Reglas.TribunalConstitucional.efectos"
  , TituloIX.a165.declarativo "El funcionamiento, el estatuto, el procedimiento y las acciones se remiten a ley orgánica." ]

end CE78.Reglas.TribunalConstitucional
