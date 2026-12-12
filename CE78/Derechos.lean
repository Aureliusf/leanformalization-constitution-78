/-!
# Título preliminar y Títulos I y II

Las referencias denotan preceptos del texto consolidado. Los predicados de
garantía clasifican la protección aplicable si la norma reconoce un derecho.
No deciden el contenido esencial de ese derecho ni valoran los hechos.
-/
namespace CE78.Derechos

/-- Arts. 6, 7, 36 y 52. Organizaciones con exigencias de democracia interna. -/
inductive Organizacion where
  | partido | sindicato | asociacionEmpresarial | colegio | organizacionProfesional
  deriving DecidableEq, BEq, Repr

/-- Art. 4.1. Las anchuras se expresan en unidades de la franja superior. -/
inductive Color where
  | rojo | amarillo
  deriving DecidableEq, BEq, Repr

/-- Arts. 1.2–3, 3.1–2, 4, 5, 6, 7, 8, 9.3, 36 y 52. Datos institucionales. -/
structure Estado where
  soberania : String := "pueblo español"
  monarquiaParlamentaria : Bool := true
  lenguaOficial : String := "castellano"
  cooficialidadEstatutaria : Bool := true
  deberConocimiento : Bool := true
  derechoUso : Bool := true
  banderaHorizontal : List (Color × Nat) := [(.rojo, 1), (.amarillo, 2), (.rojo, 1)]
  usoConjunto : Bool := true
  capital : String := "Madrid"
  democraciaInterna : List Organizacion :=
    [.partido, .sindicato, .asociacionEmpresarial, .colegio, .organizacionProfesional]
  fuerzasArmadas : List String := ["Ejército de Tierra", "Armada", "Ejército del Aire"]
  basesMilitaresOrganicas : Bool := true
  irretroactividadDesfavorable : Bool := true

/-- Art. 3.1–2. Oficialidad en el territorio de la comunidad cuyo Estatuto se consulta. -/
def oficial (r : Estado) (lengua : String) (otrasEspanolasEstatutarias : List String) : Bool :=
  lengua == r.lenguaOficial ||
  (r.cooficialidadEstatutaria && otrasEspanolasEstatutarias.contains lengua)

/-- Art. 4.2. Exigencia de uso conjunto para la enseña reconocida estatutariamente. -/
def exigeAmbasBanderas (r : Estado) (reconocida edificioPublico actoOficial : Bool) : Bool :=
  r.usoConjunto && reconocida && (edificioPublico || actoOficial)

/-- Arts. 6, 7, 36 y 52. Democracia en estructura y funcionamiento. -/
def cumpleDemocracia (r : Estado) (o : Organizacion) (estructura funcionamiento : Bool) : Bool :=
  !r.democraciaInterna.contains o || (estructura && funcionamiento)

/-- Art. 9.3. La restricción de derechos individuales es un supuesto autónomo. -/
def prohibeRetroactividad (r : Estado) (sancionadora desfavorable restringeDerechos : Bool) : Bool :=
  r.irretroactividadDesfavorable && ((sancionadora && desfavorable) || restringeDerechos)

/-- Arts. 20.1, 30.2 y 53.2. Se distingue la objeción de los demás contenidos del art. 30.2. -/
inductive Parte where
  | general | a | b | c | d | objecion
  deriving BEq, DecidableEq, Repr

/-- Arts. 53 y 55. Localizador de un derecho. Cero indica artículo sin desglosar. -/
structure Referencia where
  articulo : Nat
  apartado : Nat
  parte : Parte
  deriving BEq, DecidableEq, Repr

/-- Art. 53. Referencia al conjunto del artículo. -/
def articulo (n : Nat) : Referencia := ⟨n, 0, .general⟩

/-- Art. 55.1–2. Referencia a un apartado sin seleccionar una letra. -/
def apartado (n k : Nat) : Referencia := ⟨n, k, .general⟩

/-- Arts. 30.2 y 53.2. Sólo la objeción de conciencia. -/
def objecion : Referencia := ⟨30, 2, .objecion⟩

/-- Arts. 11–13, 17.2, 22.2 y 4, 34.2, 49.1–2, 53–55 y 81.1.

INTERPRETACIÓN: se identifica el desarrollo del art. 81.1 con la Sección
primera del Capítulo segundo. No se extiende por analogía al art. 14 ni a la
objeción de conciencia por el hecho de que tengan amparo.

INTERPRETACIÓN: para el art. 55.1 se enumeran los apartados de los arts. 17
y 21 y se toma el art. 19 entero, sin extender la suspensión de una letra
del art. 20 a todas las demás. -/
structure Garantias where
  edadMayor : Nat := 18
  horasDetencion : Nat := 72
  protegeOrigen : Bool := true
  excepcionPenalMilitar : Bool := true
  excepcionesDomicilio : Bool := true
  exigeMotivacionDisolucion : Bool := true
  comunicacionPrevia : Bool := true
  peticionMilitarIndividual : Bool := true
  permiteServicioCivil : Bool := true
  excepcionMunicipal : Bool := true
  excluyePoliticos : Bool := true
  capituloSegundo : List Nat := List.range' 14 25
  preferentes : List Nat := List.range' 14 16
  amparosEspeciales : List Referencia := [objecion]
  desarrolloOrganico : List Nat := List.range' 15 15
  principios : List Nat := List.range' 39 14
  suspendibles : List Referencia :=
    [apartado 17 1, apartado 17 2, apartado 17 3, apartado 17 4, apartado 18 2,
     apartado 18 3, articulo 19, ⟨20, 1, .a⟩, ⟨20, 1, .d⟩, apartado 20 5,
     apartado 21 1, apartado 21 2, apartado 28 2, apartado 37 2]
  aSalvoEnExcepcion : List Referencia := [apartado 17 3]
  individuales : List Referencia := [apartado 17 2, apartado 18 2, apartado 18 3]
  responsabilidadPorAbuso : Bool := true
  remisionFundaciones : List Referencia := [apartado 22 2, apartado 22 4]
  atencionMujeres : Bool := true
  atencionMenores : Bool := true
  defensorPorCortes : Bool := true
  supervisionAdministrativa : Bool := true

/-- Arts. 11.1–2. La ley no puede privar al español de origen de su nacionalidad.
Se distingue esta privación de otras causas de pérdida. -/
def cabePrivacion (r : Garantias) (deOrigen previstaEnLey : Bool) : Bool :=
  previstaEnLey && !(deOrigen && r.protegeOrigen)

/-- Art. 11.3. Países con los que cabe tratado y naturalización sin pérdida de la
nacionalidad de origen, incluso sin reciprocidad. -/
def paisDobleNacionalidad (iberoamericano vinculacionPasada vinculacionActual : Bool) : Bool :=
  iberoamericano || vinculacionPasada || vinculacionActual

/-- Art. 12. Mayoría de edad de los españoles, en años cumplidos. -/
def mayor (r : Garantias) (edad : Nat) : Bool := edad ≥ r.edadMayor

/-- Arts. 13.2 y 23. La excepción incluye las dos modalidades de sufragio municipal. -/
inductive Participacion where
  | votoMunicipal | candidaturaMunicipal | otraParticipacion | accesoFuncionPublica
  deriving DecidableEq, BEq

/-- Arts. 13.2 y 23.1–2. Requisito de nacionalidad, sin prejuzgar otras condiciones. -/
def titular23 (r : Garantias) (p : Participacion)
    (espanol reciprocidad habilitadoPorTratadoOLey : Bool) : Bool :=
  espanol || (r.excepcionMunicipal && reciprocidad && habilitadoPorTratadoOLey &&
    (p == .votoMunicipal || p == .candidaturaMunicipal))

/-- Art. 13.3. El terrorismo queda fuera de la exclusión de delitos políticos. -/
def cabeExtradicion (r : Garantias) (tratado ley reciprocidad politico terrorismo : Bool) : Bool :=
  (tratado || ley) && reciprocidad && !(r.excluyePoliticos && politico && !terrorismo)

/-- Art. 15. Sólo se comprueba la excepción constitucional a la abolición.
El supuesto de legislación penal militar es un dato, no su contenido. -/
def excepcionAbolicion (r : Garantias) (guerra previstaPorLeyPenalMilitar : Bool) : Bool :=
  r.excepcionPenalMilitar && guerra && previstaPorLeyPenalMilitar

/-- Art. 17.2. Duración hasta liberación o puesta a disposición judicial.
Se recibe el tiempo estrictamente necesario como dato externo. -/
def detencionEnPlazo (r : Garantias) (horas necesarias : Nat) : Bool :=
  horas ≤ necesarias && horas ≤ r.horasDetencion

/-- Art. 21.2. Supuestos de comunicación previa, distinta de la autorización
que el art. 21.1 no exige. -/
def exigeComunicacion (r : Garantias) (transitoPublico manifestacion : Bool) : Bool :=
  r.comunicacionPrevia && (transitoPublico || manifestacion)

/-- Art. 29.1–2. Forma de petición para españoles. La observancia de la
legislación aplicable incluye la específica en el supuesto del apartado 2. -/
def formaPeticion (r : Garantias) (porEscrito conformeLey disciplinaMilitar colectiva : Bool) :
    Bool :=
  porEscrito && conformeLey && !(r.peticionMilitarIndividual && disciplinaMilitar && colectiva)

/-- Art. 30.3. Facultad de establecer un servicio civil. -/
def cabeServicioCivil (r : Garantias) (interesGeneral : Bool) : Bool :=
  r.permiteServicioCivil && interesGeneral

/-- Arts. 39.3 y 12. La ley puede prolongar la asistencia más allá de la minoría. -/
def asistenciaExigible (r : Garantias) (edad : Nat) (otroCasoLegal : Bool) : Bool :=
  !(mayor r edad) || otroCasoLegal

/-- Arts. 49.2 y 12. Grupos que requieren particular atención dentro de las
personas con discapacidad. -/
def atencionParticular (r : Garantias) (mujer menor : Bool) : Bool :=
  (r.atencionMujeres && mujer) || (r.atencionMenores && menor)

/-- Arts. 53.1–3 y 81.1. Régimen del ejercicio (ley y contenido esencial),
tutela preferente y sumaria, amparo, desarrollo por ley orgánica y principios rectores. -/
structure Regimen where
  vincula : Bool
  preferente : Bool
  amparo : Bool
  organica : Bool
  rector : Bool
  deriving DecidableEq, Repr

/-- Arts. 53.1–3 y 81.1. Clasificación de la garantía aplicable a los derechos
reconocidos en cada ubicación, sin atribuir derechos a los meros deberes.

INTERPRETACIÓN: «este último recurso» amplía sólo el amparo, no el procedimiento
preferente y sumario, y únicamente respecto de la objeción de conciencia. -/
def regimen (r : Garantias) (d : Referencia) : Regimen :=
  let preferente := r.preferentes.contains d.articulo
  { vincula := r.capituloSegundo.contains d.articulo
    preferente
    amparo := preferente || r.amparosEspeciales.contains d
    organica := r.desarrolloOrganico.contains d.articulo
    rector := r.principios.contains d.articulo }

/-- Art. 53.1. Control de la regulación del ejercicio de un derecho del capítulo
segundo. El respeto al contenido esencial se recibe como hecho. -/
def cumpleReserva (r : Garantias) (d : Referencia) (ley respetaContenido : Bool) : Bool :=
  !(regimen r d).vincula || (ley && respetaContenido)

/-- Art. 53.3. Sólo se alega el principio rector en los términos de su ley de desarrollo. -/
def alegableComoPrincipio (r : Garantias) (d : Referencia) (conformeLey : Bool) : Bool :=
  (regimen r d).rector && conformeLey

/-- Arts. 54 y 10–55. Defensa de los derechos del Título I mediante supervisión
administrativa con rendición de cuentas ante las Cortes. -/
def supervisionDefensor (r : Garantias) (d : Referencia)
    (designadoPorCortes daCuenta : Bool) : Bool :=
  r.supervisionAdministrativa && (!r.defensorPorCortes || designadoPorCortes) &&
  daCuenta && 10 ≤ d.articulo && d.articulo ≤ 55

/-- Arts. 55.1 y 116.2–4. Situaciones para la suspensión general. -/
inductive Situacion where
  | normal | alarma | excepcion | sitio
  deriving DecidableEq, Repr

/-- Art. 55.1. Posibilidad de suspensión de un derecho, no suspensión automática.
La declaración del estado se presume válidamente acordada. Se consulta la
unidad precisa (p. ej. el art. 17.2 y no un art. 17 sin desglosar). -/
def suspensionGeneral (r : Garantias) (s : Situacion) (d : Referencia) : Bool :=
  match s with
  | .normal | .alarma => false
  | .excepcion => r.suspendibles.contains d && !r.aSalvoEnExcepcion.contains d
  | .sitio => r.suspendibles.contains d

/-- Art. 55.2. Garantías acumulativas de la suspensión individual. -/
structure Investigacion where
  habilitacionOrganica : Bool
  personaDeterminada : Bool
  intervencionJudicial : Bool
  controlParlamentario : Bool
  bandasArmadasOTerrorismo : Bool

/-- Art. 55.2. La vía individual no presupone un estado de excepción o de sitio. -/
def suspensionIndividual (r : Garantias) (d : Referencia) (i : Investigacion) : Bool :=
  r.individuales.contains d && i.habilitacionOrganica && i.personaDeterminada &&
  i.intervencionJudicial && i.controlParlamentario && i.bandasArmadasOTerrorismo

/-- Art. 55.2. Responsabilidad penal por uso injustificado o abusivo. -/
def responsabilidadPenal (r : Garantias) (injustificado abusivo : Bool) : Bool :=
  r.responsabilidadPorAbuso && (injustificado || abusivo)

theorem excepcionImplicaSitio (r : Garantias) (d : Referencia)
    (h : suspensionGeneral r .excepcion d = true) :
    suspensionGeneral r .sitio d = true := (Bool.and_eq_true_iff.mp h).1

theorem individualExigeJuez (r : Garantias) (d : Referencia) (i : Investigacion)
    (h : suspensionIndividual r d i = true) : i.intervencionJudicial = true := by
  simp only [suspensionIndividual, Bool.and_eq_true] at h
  exact h.1.1.2

theorem preferenciaImplicaAmparo (r : Garantias) (d : Referencia)
    (h : (regimen r d).preferente = true) : (regimen r d).amparo = true := by
  simp [regimen] at h ⊢
  exact Or.inl h

/-- Arts. 10.2, 11, 13, 15–20, 23–25, 27–37, 39, 43–46, 49, 51–52, 54 y 55.
Remisiones expresas de materias del Título I a la ley.

INTERPRETACIÓN: la remisión se registra por materia, aunque sólo una parte del
apartado se remita a la ley. No se deduce que todo el apartado necesite desarrollo
ni que una facultad de legislar sea un mandato de legislar. -/
structure Remisiones where
  ley : List Referencia :=
    [apartado 11 1, apartado 13 1, apartado 13 2, apartado 13 3, apartado 13 4,
     articulo 15, apartado 16 1, apartado 17 1, apartado 17 3, apartado 17 4,
     apartado 18 4, articulo 19, ⟨20, 1, .d⟩, apartado 20 3, apartado 20 4,
     apartado 23 2, apartado 24 2, apartado 25 1, apartado 25 2, apartado 27 7,
     apartado 27 9, apartado 27 10, apartado 28 1, apartado 28 2, apartado 29 1,
     apartado 29 2, apartado 30 2, apartado 30 4, apartado 31 3, apartado 32 2,
     apartado 33 2, apartado 33 3, apartado 34 1, apartado 35 2, articulo 36,
     apartado 37 1, apartado 37 2, apartado 39 2, apartado 39 3, apartado 43 2,
     apartado 45 3, articulo 46, apartado 49 1, apartado 49 2, apartado 51 2,
     apartado 51 3, articulo 52]
  leyOrganica : List Referencia := [articulo 54, apartado 55 2]
  internacional : List Referencia := [apartado 10 2, apartado 11 3, apartado 13 1,
    apartado 13 2, apartado 13 3, apartado 39 4]
  resolucionJudicial : List Referencia := [apartado 18 2, apartado 18 3,
    apartado 20 5, apartado 22 4]

/-- Arts. 22.2 y 22.4, 34.2. La ilegalidad por fines o medios delictivos y la
reserva judicial motivada se trasladan a las fundaciones, no todo el art. 22. -/
def aplicableAFundaciones (r : Garantias) (d : Referencia) : Bool :=
  r.remisionFundaciones.contains d

/-- Arts. 18.2–3, 20.5, 22.4 y 34.2. Actos en los que interviene la autoridad
judicial, distinguiendo los supuestos alternativos del art. 18.2. -/
inductive Intervencion where
  | entradaORegistro | comunicaciones | secuestroMedios | disolucionAsociacion | disolucionFundacion
  deriving DecidableEq, BEq, Repr

/-- Arts. 18.2–3, 20.5, 22.4 y 34.2. Reserva judicial en régimen ordinario.
La disolución incluye la suspensión de actividades. -/
def cumpleControlJudicial (g : Garantias) (m : Remisiones) (acto : Intervencion)
    (resolucion motivada consentimiento flagrancia : Bool) : Bool :=
  let exige (d : Referencia) := m.resolucionJudicial.contains d
  let disolucion := !exige (apartado 22 4) ||
    (resolucion && (!g.exigeMotivacionDisolucion || motivada))
  match acto with
  | .entradaORegistro => !exige (apartado 18 2) || resolucion ||
      (g.excepcionesDomicilio && (consentimiento || flagrancia))
  | .comunicaciones => !exige (apartado 18 3) || resolucion
  | .secuestroMedios => !exige (apartado 20 5) || resolucion
  | .disolucionAsociacion => disolucion
  | .disolucionFundacion => !aplicableAFundaciones g (apartado 22 4) || disolucion

/-- Arts. 56.3, 62, 63, 64.1 y 65. Actos y atribuciones de la Corona. Se
distingue la disolución del art. 99.5 por su refrendo especial. -/
inductive Acto where
  | sancionPromulgacion | convocatoriaCortes | disolucionOrdinaria | disolucion99
  | elecciones | referendum | propuestaPresidente | nombramientoPresidente
  | cesePresidente | nombramientoMinistro | separacionMinistro | decretos
  | empleos | honores | informacion | presidenciaConsejo | mandoSupremo
  | gracia | patronazgo | acreditacion | consentimientoTratado | guerra | paz
  | distribucionCasa | personalCasa
  deriving BEq, Repr

/-- Art. 64.1. Autoridades que pueden refrendar según el acto. -/
inductive Autoridad where
  | presidenteGobierno | ministroCompetente | presidenteCongreso
  deriving DecidableEq, BEq, Repr

/-- Arts. 56–65. Reglas de sucesión, Regencia, tutela y ejercicio de funciones reales. -/
structure Corona where
  titulo : String := "Rey de España"
  jefeEstado : Bool := true
  inviolable : Bool := true
  dinastia : String := "Juan Carlos I de Borbón"
  preferenciaVaron : Bool := true
  exclusionDescendientes : Bool := true
  tituloHeredero : String := "Príncipe de Asturias"
  sucesionPorCortesAlExtinguirse : Bool := true
  abdicacionRenunciaDudasOrganica : Bool := true
  consorteSoloRegencia : Bool := true
  tamanosRegencia : List Nat := [1, 3, 5]
  exigeEspanol : Bool := true
  regenciaEnNombreDelRey : Bool := true
  tutelaNacimiento : Bool := true
  incompatibilidadPolitica : Bool := true
  fidelidadAdicional : Bool := true
  atribuciones : List Acto :=
    [.sancionPromulgacion, .convocatoriaCortes, .disolucionOrdinaria, .disolucion99,
     .elecciones, .referendum, .propuestaPresidente, .nombramientoPresidente,
     .cesePresidente, .nombramientoMinistro, .separacionMinistro, .decretos,
     .empleos, .honores, .informacion, .presidenciaConsejo, .mandoSupremo,
     .gracia, .patronazgo, .acreditacion, .consentimientoTratado, .guerra, .paz,
     .distribucionCasa, .personalCasa]
  refrendoCongreso : List Acto := [.propuestaPresidente, .nombramientoPresidente, .disolucion99]
  sinRefrendo : List Acto := [.personalCasa]
  propuestaGobierno : List Acto := [.nombramientoMinistro, .separacionMinistro, .presidenciaConsejo]
  autorizacionCortes : List Acto := [.guerra, .paz]
  prohibeIndultoGeneral : Bool := true
  asignacionGlobal : Bool := true

/-- Arts. 57.1 y 57.4. Candidato de la dinastía llamada. La línea de representación
y el grado son ordinales positivos en orden de preferencia.

INTERPRETACIÓN: la genealogía y la ordenación de las líneas son entradas. No se
supone que baste el grado de parentesco para determinar la línea. La edad se
expresa en unidades comunes con la precisión necesaria para distinguir nacimientos. -/
structure Sucesor where
  linea : Nat
  grado : Nat
  varon : Bool
  edad : Nat
  matrimonioProhibidoPorRey : Bool := false
  matrimonioProhibidoPorCortes : Bool := false
  desciendeDeExcluido : Bool := false

/-- Art. 57.4. Prohibición expresa conjunta al contraer matrimonio, con efectos
sobre los descendientes. -/
def excluido (r : Corona) (p : Sucesor) : Bool :=
  (p.matrimonioProhibidoPorRey && p.matrimonioProhibidoPorCortes) ||
  (r.exclusionDescendientes && p.desciendeDeExcluido)

/-- Art. 57.1. Comparación estricta de dos personas llamadas a suceder. -/
def precede (r : Corona) (a b : Sucesor) : Bool :=
  if a.linea != b.linea then a.linea < b.linea
  else if a.grado != b.grado then a.grado < b.grado
  else if r.preferenciaVaron && a.varon != b.varon then a.varon
  else a.edad > b.edad

/-- Art. 57.1, 3–5. La ausencia de candidatos se distingue de una duda de prelación. -/
inductive Sucesion where
  | heredero (persona : Sucesor)
  | proveenCortes
  | duda
  | sinPrevision

/-- Art. 57.1, 3–5. Se recibe el conjunto completo de llamados antes de exclusiones.

INTERPRETACIÓN: si no hay una única persona preferente, se remite la duda del
art. 57.5 en vez de decidir según el orden accidental de entrada. -/
def sucesion (r : Corona) (llamados : List Sucesor) : Sucesion :=
  let aptos := llamados.filter (fun a => !(excluido r a))
  if aptos.isEmpty then
    if r.sucesionPorCortesAlExtinguirse then .proveenCortes else .sinPrevision
  else
    match aptos.filter (fun a => !aptos.any (fun b => precede r b a)) with
    | [p] => .heredero p
    | _ => .duda

theorem lineaAnteriorPrevalece (r : Corona) (a b : Sucesor) (h : a.linea < b.linea) :
    precede r a b = true := by
  simp [precede, Nat.ne_of_lt h, h]

/-- Art. 57.2. El hecho que determina el llamamiento puede coincidir con el nacimiento. -/
def dignidadHeredero (r : Corona) (llamado : Bool) : Option String :=
  if llamado then some r.tituloHeredero else none

/-- Arts. 59.1–4 y 60.1. Datos personales para Regencia y tutela. -/
structure Persona where
  edad : Nat
  espanola : Bool
  espanolaDeNacimiento : Bool

/-- Arts. 12 y 59.4. Requisitos comunes de los regentes. -/
def puedeRegir (g : Garantias) (r : Corona) (p : Persona) : Bool :=
  (!r.exigeEspanol || p.espanola) && mayor g p.edad

/-- Arts. 59.1–3. Fuente del llamamiento a la Regencia. -/
inductive Regencia where
  | innecesaria | progenitor | pariente | heredero | cortes
  deriving DecidableEq, Repr

/-- Arts. 59.1–4. El progenitor y el primer pariente del orden sucesorio se
declaran disponibles sólo si cumplen los requisitos del art. 59.4.

INTERPRETACIÓN: en minoría se aplica el apartado 1 aunque concurra inhabilitación.
No se impone prioridad entre padre y madre, pues el texto los une con «o». -/
def regencia (g : Garantias) (r : Corona) (edadRey : Nat)
    (inhabilitado reconocidaPorCortes : Bool) (heredero : Option Persona)
    (progenitorApto parienteApto : Bool) : Regencia :=
  let ordinaria : Regencia :=
    if progenitorApto then .progenitor else if parienteApto then .pariente else .cortes
  if !(mayor g edadRey) then ordinaria
  else if inhabilitado && reconocidaPorCortes then
    if heredero.any (puedeRegir g r) then .heredero else ordinaria
  else .innecesaria

/-- Art. 59.3–5. Las Cortes designan el colegio sólo cuando falta regente.
La lista representa personas distintas. -/
def colegioValido (g : Garantias) (r : Corona) (causa : Regencia)
    (miembros : List Persona) (enNombreDelRey : Bool) : Bool :=
  decide (causa = .cortes) && r.tamanosRegencia.contains miembros.length &&
    miembros.all (puedeRegir g r) && (!r.regenciaEnNombreDelRey || enNombreDelRey)

/-- Art. 58. Exclusión de otras funciones constitucionales por el consorte. -/
def funcionConsorte (r : Corona) (esRegencia : Bool) : Bool :=
  !r.consorteSoloRegencia || esRegencia

/-- Art. 60.1. Orden de la tutela del Rey menor. -/
inductive Tutor where
  | innecesario | testamentario | progenitorViudo | cortes
  deriving DecidableEq, Repr

/-- Arts. 12 y 60.1. Se presupone comprobada la viudedad al usar la segunda vía.

INTERPRETACIÓN: un nombramiento testamentario que no satisface las condiciones
se trata como falta de nombramiento válido, en vez de bloquear la tutela. -/
def tutela (g : Garantias) (r : Corona) (edadRey : Nat)
    (designado : Option Persona) (progenitorViudo : Bool) : Tutor :=
  if mayor g edadRey then .innecesario
  else if designado.any (fun p => mayor g p.edad &&
      (!r.tutelaNacimiento || p.espanolaDeNacimiento)) then .testamentario
  else if progenitorViudo then .progenitorViudo
  else .cortes

/-- Art. 60.1–2. El padre y la madre son ascendientes directos. -/
def tutelaCompatible (r : Corona) (regente ascendienteDirecto cargoORepresentacionPolitica : Bool) :
    Bool :=
  (!regente || ascendienteDirecto) &&
    !(r.incompatibilidadPolitica && cargoORepresentacionPolitica)

/-- Art. 61.1–2. Hechos desencadenantes del juramento. -/
inductive Ocasion where
  | proclamacionRey | mayoriaHeredero | inicioRegencia
  deriving DecidableEq, BEq

/-- Art. 61.1–2. El contenido común incluye funciones, Constitución, leyes y
derechos de ciudadanos y comunidades autónomas. -/
def juramentoSuficiente (r : Corona) (o : Ocasion)
    (funciones constitucionYLeyes derechosCiudadanos derechosComunidades fidelidadRey : Bool) : Bool :=
  funciones && constitucionYLeyes && derechosCiudadanos && derechosComunidades &&
    (o == .proclamacionRey || !r.fidelidadAdicional || fidelidadRey)

/-- Arts. 56.3, 64.1 y 65.2. Refrendo necesario de un acto del Rey.

INTERPRETACIÓN: «en su caso» permite el refrendo de un ministro competente
sin exigir simultáneamente el del Presidente del Gobierno.

INTERPRETACIÓN: la excepción se ciñe al art. 65.2, no se amplía a la
distribución libre de la dotación del art. 65.1. -/
def refrendoValido (r : Corona) (acto : Acto) (firma : Option Autoridad) : Bool :=
  if r.sinRefrendo.contains acto then true
  else if r.refrendoCongreso.contains acto then firma == some .presidenteCongreso
  else firma == some .presidenteGobierno || firma == some .ministroCompetente

/-- Art. 64.2. La responsabilidad por el refrendo corresponde a quien lo presta.
Se comprueba la validez del refrendo alegado. -/
def responsable (r : Corona) (acto : Acto) (firma : Option Autoridad) (persona : Autoridad) :
    Bool :=
  refrendoValido r acto firma && firma == some persona

/-- Arts. 62.e–g e i, 63.2–3. Condiciones específicas además de las previstas
por la Constitución y la ley para cada acto. -/
structure Condiciones where
  conformeANormas : Bool
  propuestaOPeticionPresidente : Bool := false
  acuerdoConsejo : Bool := false
  autorizacionPrevia : Bool := false
  indultoGeneral : Bool := false

/-- Arts. 56.1 y 3, 62–65. Para presidir el Consejo se presupone que el Rey
lo considera oportuno. Se examinan actos, no la mera titularidad de una función. -/
def actoValido (r : Corona) (a : Acto) (firma : Option Autoridad) (c : Condiciones) : Bool :=
  r.atribuciones.contains a && c.conformeANormas && refrendoValido r a firma &&
  (!r.propuestaGobierno.contains a || c.propuestaOPeticionPresidente) &&
  (a != .decretos || c.acuerdoConsejo) &&
  (!r.autorizacionCortes.contains a || c.autorizacionPrevia) &&
  !(a == .gracia && c.indultoGeneral && r.prohibeIndultoGeneral)

theorem sinFirmaExigeExcepcion (r : Corona) (a : Acto)
    (h : refrendoValido r a none = true) : r.sinRefrendo.contains a = true := by
  unfold refrendoValido at h
  split at h
  · assumption
  · split at h <;> contradiction

/-- Arts. 1–9, 10–55 y 56–65. Parámetros de los tres títulos. -/
structure Reglas where
  estado : Estado := {}
  derechos : Garantias := {}
  remisiones : Remisiones := {}
  corona : Corona := {}

/-- Arts. 1–65. Texto consolidado, incluido el art. 49.1–2 vigente. -/
def vigente : Reglas := {}

/-- Arts. 1.3, 12, 17.2, 53–56, 59, 64–65 y 81.1. Propiedades comprobables
también después de modificar los datos de los títulos. -/
def controles : List (String × String × (Reglas → Bool)) :=
  [("jefatura_monarquica", "Arts. 1.3, 56.1", fun r =>
      r.estado.monarquiaParlamentaria == r.corona.jefeEstado),
   ("mayoria_a_los_dieciocho", "Art. 12", fun r => r.derechos.edadMayor == 18),
   ("limite_detencion", "Art. 17.2", fun r => r.derechos.horasDetencion == 72),
   ("igualdad_con_amparo", "Arts. 14, 53.2", fun r =>
      (regimen r.derechos (articulo 14)).preferente),
   ("objecion_solo_amparo", "Arts. 30.2, 53.2", fun r =>
      let d := regimen r.derechos objecion
      d.amparo && !d.preferente && !(regimen r.derechos (articulo 30)).amparo &&
      !(regimen r.derechos (apartado 30 2)).amparo),
   ("organica_con_tutela", "Arts. 53.1–2, 81.1", fun r =>
      r.derechos.desarrolloOrganico.all (fun n =>
        let d := regimen r.derechos (articulo n)
        d.vincula && d.preferente)),
   ("principios_fuera_capitulo_segundo", "Art. 53.1–3", fun r =>
      r.derechos.principios.all (fun n => !(regimen r.derechos (articulo n)).vincula)),
   ("garantias_detenido_en_excepcion", "Arts. 17.3, 55.1", fun r =>
      !suspensionGeneral r.derechos .excepcion (apartado 17 3) &&
      suspensionGeneral r.derechos .sitio (apartado 17 3)),
   ("individual_subconjunto_excepcion", "Art. 55.1–2", fun r =>
      r.derechos.individuales.all (suspensionGeneral r.derechos .excepcion)),
   ("regencia_impar", "Art. 59.3", fun r =>
      !r.corona.tamanosRegencia.isEmpty &&
      r.corona.tamanosRegencia.all (fun n => n % 2 == 1)),
   ("refrendo_especial_exigible", "Arts. 56.3, 64.1, 65.2, 99.5", fun r =>
      [Acto.propuestaPresidente, .nombramientoPresidente, .disolucion99].all
        (fun a => refrendoValido r.corona a (some .presidenteCongreso) &&
          !refrendoValido r.corona a none)),
   ("excepcion_casa_real", "Arts. 56.3, 65.1–2", fun r =>
      refrendoValido r.corona .personalCasa none &&
      !refrendoValido r.corona .distribucionCasa none)]

theorem controles_vigentes : controles.all (fun t => t.2.2 vigente) = true := by
  decide

example : detencionEnPlazo vigente.derechos 72 73 = true ∧
    detencionEnPlazo vigente.derechos 73 73 = false ∧
    detencionEnPlazo vigente.derechos 10 9 = false := by decide

example : regimen vigente.derechos (articulo 14) = ⟨true, true, true, false, false⟩ ∧
    regimen vigente.derechos (articulo 29) = ⟨true, true, true, true, false⟩ ∧
    regimen vigente.derechos objecion = ⟨true, false, true, false, false⟩ ∧
    regimen vigente.derechos (apartado 49 1) = ⟨false, false, false, false, true⟩ := by decide

example : suspensionGeneral vigente.derechos .excepcion ⟨20, 1, .a⟩ = true ∧
    suspensionGeneral vigente.derechos .sitio ⟨20, 1, .b⟩ = false ∧
    suspensionGeneral vigente.derechos .sitio ⟨20, 1, .c⟩ = false ∧
    suspensionGeneral vigente.derechos .excepcion ⟨20, 1, .d⟩ = true ∧
    suspensionGeneral vigente.derechos .alarma (apartado 17 2) = false := by decide

example : cumpleControlJudicial vigente.derechos vigente.remisiones .entradaORegistro
      false false false true = true ∧
    cumpleControlJudicial vigente.derechos vigente.remisiones .comunicaciones
      false false false true = false ∧
    cumpleControlJudicial vigente.derechos vigente.remisiones .disolucionFundacion
      true false false false = false := by decide

example : regencia vigente.derechos vigente.corona 17 false false none true true = .progenitor ∧
    regencia vigente.derechos vigente.corona 18 true true (some ⟨18, true, true⟩)
      true true = .heredero ∧
    regencia vigente.derechos vigente.corona 18 true false none false false = .innecesaria ∧
    regencia vigente.derechos vigente.corona 17 false false none false false = .cortes := by decide

example : tutela vigente.derechos vigente.corona 15 (some ⟨20, true, false⟩) true =
    .progenitorViudo ∧ tutelaCompatible vigente.corona true false false = false := by decide

example : actoValido vigente.corona .guerra (some .presidenteGobierno)
    { conformeANormas := true } = false ∧
    actoValido vigente.corona .gracia (some .ministroCompetente)
      { conformeANormas := true, indultoGeneral := true } = false := by decide

end CE78.Derechos
