import CE78.Cobertura

/-!
# Título V. De las relaciones entre el Gobierno y las Cortes Generales (arts. 108 a 116)

Ante quién responde el Gobierno, cómo lo controlan las Cámaras, cuándo se
otorga o se niega la confianza, cuándo prospera una moción de censura y qué
efectos tiene, cuándo puede disolverse una Cámara y qué exige declarar o
prorrogar los estados de alarma, excepción y sitio.

El número de Diputados llega siempre como parámetro o dentro de una
`Votacion`: lo fija el Título III.
-/

namespace CE78.TituloV

/-! ## Tipos auxiliares -/

/-- Días de un plazo, para compararlo con una cuenta de días.

INTERPRETACIÓN (arts. 113.3, 115.3, 116.2 y 116.3): los plazos se cuentan en
días naturales; un año son 365 días y un mes 30. Se rechaza el cómputo de
fecha a fecha, que haría depender el art. 115.3 de los años bisiestos, y el
cómputo en días hábiles, que el texto no menciona. -/
def diasDe (p : Plazo) : Nat :=
  match p.unidad with
  | .horas => p.cantidad / 24
  | .dias => p.cantidad
  | .meses => 30 * p.cantidad
  | .anios => 365 * p.cantidad

/-- Arts. 109 y 110.1: quién puede dirigirse al Gobierno ("las Cámaras y sus
Comisiones"). -/
inductive Requirente where
  | congreso
  | senado
  | comisionCongreso
  | comisionSenado
  deriving DecidableEq, Repr

/-- Art. 109: de quién puede recabarse información y ayuda. -/
inductive Destinatario where
  | gobierno
  | departamentoGobierno
  | autoridadEstado
  | autoridadComunidadAutonoma
  /-- Un particular: el art. 109 no lo nombra. -/
  | particular
  deriving DecidableEq, Repr

/-- Art. 110.2: facultades de los miembros del Gobierno en las Cámaras. -/
inductive Facultad where
  | accesoSesiones
  | accesoComisiones
  | hacerseOir
  | solicitarInformeFuncionarios
  /-- Votar: el art. 110.2 no lo concede por ser miembro del Gobierno. -/
  | votar
  deriving DecidableEq, Repr

/-- Art. 111: instrumentos de control. -/
inductive Instrumento where
  | interpelacion
  | pregunta
  deriving DecidableEq, Repr

/-- Art. 112: objeto de una cuestión de confianza. -/
inductive ObjetoConfianza where
  | programa
  | declaracionPoliticaGeneral
  /-- Cualquier otro objeto, como un proyecto de ley: el art. 112 no lo
  admite. -/
  | otro
  deriving DecidableEq, Repr

/-- Art. 115.1: qué puede disolverse. -/
inductive AmbitoDisolucion where
  | congreso
  | senado
  | cortesGenerales
  deriving DecidableEq, Repr

/-- Arts. 116.2 a 116.4: extremos que la declaración ha de determinar. -/
inductive Contenido where
  | ambitoTerritorial
  | efectos
  | duracion
  | condiciones
  deriving DecidableEq, Repr

/-- Arts. 116.2 a 116.4: el régimen de un estado, como dato. -/
structure Regimen where
  /-- Quién declara el estado. -/
  declara : Organo
  /-- La declaración es un decreto acordado en Consejo de Ministros. -/
  porDecretoEnConsejo : Bool
  /-- Quién tiene la propuesta exclusiva, si el texto la reserva. -/
  propuestaExclusiva : Option Organo
  /-- El Congreso vota antes de que el estado exista: autoriza (excepción) o
  declara (sitio). -/
  congresoPrevio : Bool
  /-- Mayoría del Congreso cuando vota la declaración, la autorización o la
  prórroga. -/
  mayoria : Mayoria
  /-- Hay que dar cuenta al Congreso, reunido inmediatamente al efecto. -/
  daCuentaCongreso : Bool
  /-- Duración máxima de la declaración inicial; `none` si el texto no la
  limita. -/
  plazoMaximo : Option Plazo
  /-- La prórroga exige el voto favorable del Congreso. -/
  prorrogaConCongreso : Bool
  /-- Número máximo de prórrogas; `none` si el texto no lo limita. -/
  maxProrrogas : Option Nat
  /-- Duración máxima de cada prórroga; `none` si el texto no la limita. -/
  prorrogaMaxima : Option Plazo
  /-- La prórroga se sujeta a "los mismos requisitos" de forma y contenido
  que la declaración. -/
  prorrogaMismosRequisitos : Bool
  /-- Extremos que la declaración ha de determinar. -/
  contenido : List Contenido
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Título V como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Art. 108: órgano ante el que responde el Gobierno. -/
  responsableAnte : Organo
  /-- Art. 108: la responsabilidad es solidaria. -/
  responsabilidadSolidaria : Bool
  /-- Art. 109: quién puede recabar información y ayuda. -/
  recaban : List Requirente
  /-- Art. 109: la petición se cursa a través del Presidente de la Cámara. -/
  recabanPorPresidente : Bool
  /-- Art. 109: de quién puede recabarse. -/
  obligadosAInformar : List Destinatario
  /-- Art. 110.1: quién puede reclamar la presencia de los miembros del
  Gobierno. -/
  reclamanPresencia : List Requirente
  /-- Art. 110.2: facultades de los miembros del Gobierno en las Cámaras. -/
  facultadesGobierno : List Facultad
  /-- Art. 111.1: instrumentos a los que están sometidos el Gobierno y cada
  uno de sus miembros. -/
  instrumentosControl : List Instrumento
  /-- Art. 111.1: norma que fija el tiempo mínimo para ese debate. -/
  normaTiempoMinimo : Norma
  /-- Art. 111.1: período al que se refiere el tiempo mínimo ("semanal"). -/
  periodoTiempoMinimo : Plazo
  /-- Art. 111.2: instrumentos que pueden dar lugar a una moción. -/
  instrumentosConMocion : List Instrumento
  /-- Art. 112: quién plantea la cuestión de confianza. -/
  planteaConfianza : Organo
  /-- Art. 112: exige previa deliberación del Consejo de Ministros. -/
  confianzaPreviaDeliberacion : Bool
  /-- Art. 112: ante quién se plantea. -/
  confianzaAnte : Organo
  /-- Art. 112: sobre qué puede plantearse. -/
  objetosConfianza : List ObjetoConfianza
  /-- Art. 112: mayoría con la que se entiende otorgada. -/
  mayoriaConfianza : Mayoria
  /-- Art. 113.1: órgano que adopta la moción de censura. -/
  censuraAnte : Organo
  /-- Art. 113.1: mayoría para adoptarla. -/
  mayoriaCensura : Mayoria
  /-- Art. 113.2: fracción (numerador, denominador) de los Diputados que ha
  de proponerla. -/
  fraccionCensura : Nat × Nat
  /-- Art. 113.2: ha de incluir un candidato a la Presidencia del Gobierno. -/
  censuraExigeCandidato : Bool
  /-- Art. 113.3: plazo desde la presentación antes del cual no puede
  votarse. -/
  enfriamientoCensura : Plazo
  /-- Art. 113.3: plazo, dentro del anterior, para presentar mociones
  alternativas. -/
  plazoAlternativas : Plazo
  /-- Art. 113.4: los signatarios de una moción no aprobada no pueden
  presentar otra en el mismo período de sesiones. -/
  vetoSignatarios : Bool
  /-- Art. 114.1: negada la confianza, el Gobierno dimite. -/
  confianzaNegadaDimision : Bool
  /-- Art. 114.1: negada la confianza, se designa Presidente por el
  art. 99. -/
  confianzaNegadaAbreArt99 : Bool
  /-- Art. 114.2: adoptada la censura, el Gobierno dimite. -/
  censuraDimision : Bool
  /-- Art. 114.2: el candidato de la moción adoptada se entiende investido. -/
  censuraInvisteCandidato : Bool
  /-- Art. 114: ante quién se presenta la dimisión. -/
  dimisionAnte : Organo
  /-- Art. 114.2: quién nombra Presidente al candidato investido. -/
  nombraPresidente : Organo
  /-- Art. 115.1: quién propone la disolución. -/
  proponeDisolucion : Organo
  /-- Art. 115.1: exige previa deliberación del Consejo de Ministros. -/
  disolucionPreviaDeliberacion : Bool
  /-- Art. 115.1: quién la decreta. -/
  decretaDisolucion : Organo
  /-- Art. 115.1: qué puede disolverse. -/
  ambitosDisolucion : List AmbitoDisolucion
  /-- Art. 115.1: el decreto fija la fecha de las elecciones. -/
  decretoFijaElecciones : Bool
  /-- Art. 115.2: no cabe propuesta con una moción de censura en trámite. -/
  vedaCensuraEnTramite : Bool
  /-- Art. 115.3: tiempo que ha de transcurrir desde la disolución
  anterior. -/
  intervaloDisoluciones : Plazo
  /-- Art. 115.3: la disolución que ordena el art. 99.5 no espera ese
  plazo. -/
  salvedad995Nueva : Bool
  /-- Art. 115.3: una disolución anterior por el art. 99.5 no abre el plazo
  para la siguiente. -/
  salvedad995Anterior : Bool
  /-- Art. 116.1: clase de norma que regula los tres estados. -/
  normaEstados : Norma
  /-- Art. 116.2: régimen del estado de alarma. -/
  alarma : Regimen
  /-- Art. 116.3: régimen del estado de excepción. -/
  excepcion : Regimen
  /-- Art. 116.4: régimen del estado de sitio. -/
  sitio : Regimen
  /-- Art. 116.5: estados durante los cuales no puede disolverse el
  Congreso. -/
  vedaDisolucionEnEstados : List EstadoExcepcional
  /-- Art. 116.5: las Cámaras quedan automáticamente convocadas si no están
  en período de sesiones. -/
  convocatoriaAutomatica : Bool
  /-- Art. 116.5: el funcionamiento de las Cámaras y de los demás poderes
  constitucionales no puede interrumpirse. -/
  sinInterrupcion : Bool
  /-- Art. 116.5: quién asume las competencias del Congreso disuelto o con
  el mandato expirado. -/
  asumeCompetenciasCongreso : Organo
  /-- Art. 116.6: la declaración no modifica el principio de responsabilidad
  del Gobierno y de sus agentes. -/
  responsabilidadSubsiste : Bool
  deriving Repr

/-- El Título V en vigor.

INTERPRETACIÓN (art. 111.1): "semanal" se registra como un período de siete
días. Se rechaza leerlo como semana de sesiones, que dejaría el período a
merced del calendario de la Cámara.

INTERPRETACIÓN (art. 112): "mayoría simple de los Diputados" es la mayoría
simple de Base: más votos a favor que en contra. Se rechaza contarla sobre el
total de Diputados, que la confundiría con la absoluta del art. 113.1.

INTERPRETACIÓN (art. 115.3): "salvo lo dispuesto en el artículo 99, apartado
5" exime del año de espera a la disolución que el propio art. 99.5 ordena
(`salvedad995Nueva`). Se rechaza la lectura según la cual una disolución
anterior hecha por el art. 99.5 no cuenta como "la anterior" y deja libre al
Presidente para proponer otra antes del año (`salvedad995Anterior`): el texto
dice "desde la anterior" sin distinguir su causa.

INTERPRETACIÓN (art. 116.2): el texto no fija mayoría para autorizar la
prórroga de la alarma ni para autorizar la excepción (art. 116.3); se aplica
la regla general del art. 79.2 (mayoría simple). Se rechaza exigir la
absoluta, que el texto reserva al estado de sitio.

INTERPRETACIÓN (art. 116.2): el texto no limita el número ni la duración de
las prórrogas de la alarma; solo exige la autorización del Congreso. Se
rechaza aplicarles por analogía el plazo de quince días de la declaración.

INTERPRETACIÓN (art. 116.3): "treinta días, prorrogables por otro plazo
igual" admite una sola prórroga, de treinta días como máximo. Se rechaza la
lectura que permite prórrogas sucesivas, cada una con nueva autorización, y la
que limita la prórroga a la duración concreta de la declaración inicial
cuando fue menor de treinta días.

INTERPRETACIÓN (art. 116.4): el estado de sitio no tiene plazo máximo ni
límite de prórrogas en el texto: el Congreso determina su duración. Su
prórroga, que el texto no menciona, se trata como nueva determinación de la
duración y exige la misma mayoría del Congreso. Se rechaza que el Gobierno
pueda prorrogarlo por sí solo. -/
def vigente : Reglas where
  responsableAnte := .congreso
  responsabilidadSolidaria := true
  recaban := [.congreso, .senado, .comisionCongreso, .comisionSenado]
  recabanPorPresidente := true
  obligadosAInformar := [.gobierno, .departamentoGobierno, .autoridadEstado,
    .autoridadComunidadAutonoma]
  reclamanPresencia := [.congreso, .senado, .comisionCongreso, .comisionSenado]
  facultadesGobierno := [.accesoSesiones, .accesoComisiones, .hacerseOir,
    .solicitarInformeFuncionarios]
  instrumentosControl := [.interpelacion, .pregunta]
  normaTiempoMinimo := .reglamentoParlamentario
  periodoTiempoMinimo := dias 7
  instrumentosConMocion := [.interpelacion]
  planteaConfianza := .presidenteGobierno
  confianzaPreviaDeliberacion := true
  confianzaAnte := .congreso
  objetosConfianza := [.programa, .declaracionPoliticaGeneral]
  mayoriaConfianza := .simple
  censuraAnte := .congreso
  mayoriaCensura := .absoluta
  fraccionCensura := (1, 10)
  censuraExigeCandidato := true
  enfriamientoCensura := dias 5
  plazoAlternativas := dias 2
  vetoSignatarios := true
  confianzaNegadaDimision := true
  confianzaNegadaAbreArt99 := true
  censuraDimision := true
  censuraInvisteCandidato := true
  dimisionAnte := .rey
  nombraPresidente := .rey
  proponeDisolucion := .presidenteGobierno
  disolucionPreviaDeliberacion := true
  decretaDisolucion := .rey
  ambitosDisolucion := [.congreso, .senado, .cortesGenerales]
  decretoFijaElecciones := true
  vedaCensuraEnTramite := true
  intervaloDisoluciones := anios 1
  salvedad995Nueva := true
  salvedad995Anterior := false
  normaEstados := .leyOrganica
  alarma := {
    declara := .gobierno
    porDecretoEnConsejo := true
    propuestaExclusiva := none
    congresoPrevio := false
    mayoria := .simple
    daCuentaCongreso := true
    plazoMaximo := some (dias 15)
    prorrogaConCongreso := true
    maxProrrogas := none
    prorrogaMaxima := none
    prorrogaMismosRequisitos := false
    contenido := [.ambitoTerritorial] }
  excepcion := {
    declara := .gobierno
    porDecretoEnConsejo := true
    propuestaExclusiva := none
    congresoPrevio := true
    mayoria := .simple
    daCuentaCongreso := false
    plazoMaximo := some (dias 30)
    prorrogaConCongreso := true
    maxProrrogas := some 1
    prorrogaMaxima := some (dias 30)
    prorrogaMismosRequisitos := true
    contenido := [.efectos, .ambitoTerritorial, .duracion] }
  sitio := {
    declara := .congreso
    porDecretoEnConsejo := false
    propuestaExclusiva := some .gobierno
    congresoPrevio := true
    mayoria := .absoluta
    daCuentaCongreso := false
    plazoMaximo := none
    prorrogaConCongreso := true
    maxProrrogas := none
    prorrogaMaxima := none
    prorrogaMismosRequisitos := false
    contenido := [.ambitoTerritorial, .duracion, .condiciones] }
  vedaDisolucionEnEstados := [.alarma, .excepcion, .sitio]
  convocatoriaAutomatica := true
  sinInterrupcion := true
  asumeCompetenciasCongreso := .diputacionPermanente
  responsabilidadSubsiste := true

/-! ## Responsabilidad y control ordinario (arts. 108 a 111) -/

/-- Art. 108: ¿puede este órgano exigir la responsabilidad política del
Gobierno? -/
def Reglas.respondeAnte (r : Reglas) (o : Organo) : Bool := o == r.responsableAnte

/-- Una petición de información o ayuda del art. 109. -/
structure Requerimiento where
  de : Requirente
  /-- Cursada a través del Presidente de la Cámara. -/
  porPresidente : Bool
  a : Destinatario
  deriving Repr

/-- Art. 109: la petición es válida si la formula una Cámara o una Comisión,
por conducto del Presidente de la Cámara, a uno de los obligados.

INTERPRETACIÓN: "a través de los Presidentes de aquéllas" obliga también a
las Comisiones a cursar la petición por el Presidente de su Cámara
("aquéllas" son las Cámaras). Se rechaza que la Comisión pueda dirigirse al
Gobierno por su propio Presidente. -/
def Reglas.requerimientoValido (r : Reglas) (q : Requerimiento) : Bool :=
  r.recaban.contains q.de && (!r.recabanPorPresidente || q.porPresidente) &&
  r.obligadosAInformar.contains q.a

/-- Art. 110.1: ¿puede reclamar la presencia de un miembro del Gobierno?

INTERPRETACIÓN: el art. 110.1 no exige el conducto del Presidente de la
Cámara que sí exige el art. 109. Se rechaza trasladarle ese requisito. -/
def Reglas.puedeReclamarPresencia (r : Reglas) (q : Requirente) : Bool :=
  r.reclamanPresencia.contains q

/-- Art. 110.2: ¿tiene un miembro del Gobierno esta facultad en las Cámaras
por el hecho de serlo? -/
def Reglas.tieneFacultad (r : Reglas) (f : Facultad) : Bool :=
  r.facultadesGobierno.contains f

/-- Art. 111.1: ¿está el Gobierno sometido a este instrumento? -/
def Reglas.sometidoA (r : Reglas) (i : Instrumento) : Bool :=
  r.instrumentosControl.contains i

/-- Lo que un Reglamento dispone sobre el tiempo de interpelaciones y
preguntas. -/
structure TiempoControl where
  /-- Clase de norma que lo fija. -/
  norma : Norma
  /-- Minutos mínimos garantizados. -/
  minutos : Nat
  /-- Cada cuántos días se garantizan. -/
  cadaDias : Nat
  deriving Repr

/-- Art. 111.1: la previsión cumple el mandato si la fija un Reglamento
parlamentario, garantiza un tiempo positivo y lo hace al menos cada semana.

INTERPRETACIÓN: un "tiempo mínimo" de cero minutos no cumple el mandato. Se
rechaza la lectura formal según la cual basta con que el Reglamento mencione
el debate. -/
def Reglas.tiempoMinimoConforme (r : Reglas) (t : TiempoControl) : Bool :=
  t.norma == r.normaTiempoMinimo && decide (t.minutos > 0) &&
  decide (0 < t.cadaDias) && decide (t.cadaDias ≤ diasDe r.periodoTiempoMinimo)

/-- Art. 111.2: ¿puede este instrumento dar lugar a una moción?

INTERPRETACIÓN: "toda interpelación" no alcanza a las preguntas. Se rechaza
extender la moción a las preguntas del art. 111.1. -/
def Reglas.puedeDarLugarAMocion (r : Reglas) (i : Instrumento) : Bool :=
  r.sometidoA i && r.instrumentosConMocion.contains i

/-! ## Efectos sobre el Gobierno (art. 114) -/

/-- Art. 114: lo que una votación de confianza o de censura produce. -/
structure Efecto where
  /-- El Gobierno presenta su dimisión al Rey. -/
  dimision : Bool
  /-- Candidato que se entiende investido de la confianza de la Cámara. -/
  investido : Option Nat
  /-- Se abre la designación de Presidente por el art. 99. -/
  abreArt99 : Bool
  deriving DecidableEq, Repr

/-- El Gobierno continúa. -/
def Efecto.continua : Efecto := ⟨false, none, false⟩

/-- No hay vacío de poder: si el Gobierno dimite, o hay un candidato ya
investido o se abre el procedimiento del art. 99. -/
def Efecto.sinVacio (e : Efecto) : Bool :=
  !e.dimision || e.investido.isSome || e.abreArt99

/-! ## Cuestión de confianza (arts. 112 y 114.1) -/

/-- Una cuestión de confianza tal como se plantea. -/
structure CuestionConfianza where
  plantea : Organo
  deliberadaEnConsejo : Bool
  ante : Organo
  objeto : ObjetoConfianza
  deriving Repr

/-- Art. 112: la cuestión está bien planteada: por el Presidente, previa
deliberación del Consejo de Ministros, ante el Congreso y sobre su programa o
una declaración de política general.

INTERPRETACIÓN: la lista de objetos es cerrada. Se rechaza vincular la
cuestión de confianza a la aprobación de un proyecto de ley, que el texto no
menciona. -/
def Reglas.confianzaAdmisible (r : Reglas) (c : CuestionConfianza) : Bool :=
  c.plantea == r.planteaConfianza &&
  (!r.confianzaPreviaDeliberacion || c.deliberadaEnConsejo) &&
  c.ante == r.confianzaAnte && r.objetosConfianza.contains c.objeto

/-- Art. 112: la confianza se entiende otorgada. -/
def Reglas.confianzaOtorgada (r : Reglas) (c : CuestionConfianza) (v : Votacion) : Bool :=
  r.confianzaAdmisible c && r.mayoriaConfianza.alcanzada v

/-- Art. 114.1: negada la confianza, dimisión y designación por el art. 99.
Una cuestión mal planteada no produce efecto. -/
def Reglas.efectoConfianza (r : Reglas) (c : CuestionConfianza) (v : Votacion) : Efecto :=
  if r.confianzaAdmisible c && !r.mayoriaConfianza.alcanzada v then
    ⟨r.confianzaNegadaDimision, none, r.confianzaNegadaAbreArt99⟩
  else .continua

/-! ## Moción de censura (arts. 113 y 114.2) -/

/-- Una moción de censura. Los Diputados se identifican por un número menor
que el tamaño del Congreso; el candidato, por un número cualquiera (el
art. 113.2 no exige que sea Diputado). -/
structure Mocion where
  firmantes : List Nat
  candidato : Option Nat
  /-- Día de presentación. -/
  dia : Nat
  deriving DecidableEq, Repr

/-- Lista sin repeticiones. -/
def distintos : List Nat → List Nat
  | [] => []
  | x :: xs => if xs.contains x then distintos xs else x :: distintos xs

/-- Número de Diputados distintos que firman. -/
def Mocion.numFirmantes (m : Mocion) : Nat := (distintos m.firmantes).length

/-- Art. 113.2: `n` firmantes de un Congreso de `diputados` alcanzan la
fracción exigida. -/
def Reglas.bastanFirmas (r : Reglas) (n diputados : Nat) : Bool :=
  decide (r.fraccionCensura.2 * n ≥ r.fraccionCensura.1 * diputados)

/-- Art. 113.2: firmas mínimas en un Congreso de `diputados`. -/
def Reglas.firmasMinimas (r : Reglas) (diputados : Nat) : Nat :=
  (Mayoria.fraccion r.fraccionCensura.1 r.fraccionCensura.2).minimo diputados

/-- Arts. 113.2 y 113.4: la moción es admisible en un Congreso de `diputados`
si la firman Diputados, estos alcanzan la fracción, incluye candidato y
ningún firmante está vetado en el período de sesiones.

INTERPRETACIÓN (art. 113.4): "sus signatarios no podrán presentar otra" es
una prohibición personal: la moción que firma un Diputado vetado es
inadmisible. Se rechaza la lectura que solo descuenta su firma del cómputo de
la décima parte.

INTERPRETACIÓN (art. 113.3): las mociones alternativas son mociones de
censura y cumplen los mismos requisitos del art. 113.2. Se rechaza eximirlas
de la décima parte o del candidato. -/
def Reglas.admisible (r : Reglas) (diputados : Nat) (vetados : List Nat) (m : Mocion) : Bool :=
  m.firmantes.all (fun d => decide (d < diputados)) &&
  r.bastanFirmas m.numFirmantes diputados &&
  (!r.censuraExigeCandidato || m.candidato.isSome) &&
  (!r.vetoSignatarios || m.firmantes.all (fun d => !vetados.contains d))

/-- Art. 113.3: la moción puede votarse el día `dia`.

INTERPRETACIÓN: "hasta que transcurran cinco días desde su presentación" se
cumple el quinto día posterior al de presentación. Cada moción, también la
alternativa, cuenta desde su propia presentación. Se rechaza que la
alternativa pueda votarse con el plazo de la original, porque el art. 113.3
habla de "la moción de censura" sin excepción. -/
def Reglas.votable (r : Reglas) (m : Mocion) (dia : Nat) : Bool :=
  decide (m.dia + diasDe r.enfriamientoCensura ≤ dia)

/-- Art. 113.3: `alternativa` se presenta dentro de los dos primeros días del
plazo de `original`. -/
def Reglas.alternativaEnPlazo (r : Reglas) (original alternativa : Mocion) : Bool :=
  decide (original.dia ≤ alternativa.dia) &&
  decide (alternativa.dia ≤ original.dia + diasDe r.plazoAlternativas)

/-- Arts. 113.1 a 113.3: la moción queda adoptada: es admisible, ha pasado el
plazo y reúne la mayoría. El número de Diputados es `v.miembros`. -/
def Reglas.adoptada (r : Reglas) (vetados : List Nat) (m : Mocion) (dia : Nat)
    (v : Votacion) : Bool :=
  r.admisible v.miembros vetados m && r.votable m dia && r.mayoriaCensura.alcanzada v

/-- Art. 113.4: registro de signatarios vetados tras tramitar una moción. Si
no fue aprobada, sus firmantes se añaden. -/
def Reglas.registra (r : Reglas) (vetados : List Nat) (m : Mocion) (aprobada : Bool) :
    List Nat :=
  if r.vetoSignatarios && !aprobada then m.firmantes ++ vetados else vetados

/-- Art. 113.4: el veto dura "el mismo período de sesiones": el registro
empieza vacío en cada período. -/
def registroNuevoPeriodo : List Nat := []

/-- Art. 114.2: adoptada la censura, dimisión e investidura del candidato. -/
def Reglas.efectoCensura (r : Reglas) (vetados : List Nat) (m : Mocion) (dia : Nat)
    (v : Votacion) : Efecto :=
  if r.adoptada vetados m dia v then
    ⟨r.censuraDimision, if r.censuraInvisteCandidato then m.candidato else none, false⟩
  else .continua

/-! ## Disolución (arts. 115 y 116.5) -/

/-- La disolución anterior. -/
structure DisolucionPrevia where
  /-- Días transcurridos desde ella. -/
  dias : Nat
  /-- Fue la disolución automática del art. 99.5. -/
  porArt995 : Bool
  deriving DecidableEq, Repr

/-- Lo que hay que saber para decidir si cabe disolver. -/
structure EstadoPolitico where
  /-- Hay una moción de censura presentada y sin votar. -/
  censuraEnTramite : Bool
  /-- `none` si no ha habido ninguna disolución anterior. -/
  ultimaDisolucion : Option DisolucionPrevia
  /-- Estados del art. 116 declarados en este momento. -/
  estadosDeclarados : List EstadoExcepcional
  deriving DecidableEq, Repr

/-- Art. 116.5: la disolución alcanza al Congreso.

INTERPRETACIÓN: "disolución del Congreso" comprende la de las Cortes
Generales, que lo incluyen, y no la del Senado solo. Se rechaza extender la
prohibición al Senado, que el art. 116.5 no nombra. -/
def AmbitoDisolucion.afectaCongreso : AmbitoDisolucion → Bool
  | .congreso | .cortesGenerales => true
  | .senado => false

/-- Art. 116.5: hay declarado un estado que impide disolver el Congreso. -/
def Reglas.vedaPorEstados (r : Reglas) (s : EstadoPolitico) (a : AmbitoDisolucion) : Bool :=
  a.afectaCongreso && s.estadosDeclarados.any (fun e => r.vedaDisolucionEnEstados.contains e)

/-- Art. 115.3: ha transcurrido el plazo desde la disolución anterior.

INTERPRETACIÓN: "la anterior" es cualquier disolución previa, sea del
Congreso, del Senado o de las Cortes. Se rechaza llevar un cómputo separado
por Cámara, que el texto no distingue. -/
def Reglas.plazoTranscurrido (r : Reglas) (s : EstadoPolitico) : Bool :=
  match s.ultimaDisolucion with
  | none => true
  | some d => (r.salvedad995Anterior && d.porArt995) ||
      decide (diasDe r.intervaloDisoluciones ≤ d.dias)

/-- Arts. 115.1 a 115.3 y 116.5: ¿puede el Presidente proponer, y el Rey
decretar, la disolución de `a` en el estado `s`? -/
def Reglas.puedeDisolver (r : Reglas) (s : EstadoPolitico) (a : AmbitoDisolucion) : Bool :=
  r.ambitosDisolucion.contains a && !(r.vedaCensuraEnTramite && s.censuraEnTramite) &&
  r.plazoTranscurrido s && !r.vedaPorEstados s a

/-- Arts. 115.3 y 116.5: ¿procede la disolución automática del art. 99.5
(ambas Cámaras) en el estado `s`?

INTERPRETACIÓN: el art. 115.2 veda "la propuesta de disolución" y el
art. 99.5 no requiere propuesta, de modo que una censura en trámite no la
impide. El art. 116.5, en cambio, prohíbe "la disolución del Congreso" sin
distinguir su causa y sí la alcanza. Se rechaza que el art. 99.5 prevalezca
sobre el art. 116.5. -/
def Reglas.procedeDisolucion995 (r : Reglas) (s : EstadoPolitico) : Bool :=
  (r.salvedad995Nueva || r.plazoTranscurrido s) && !r.vedaPorEstados s .cortesGenerales

/-- Una disolución del art. 115.1 tal como se tramita. -/
structure Disolucion where
  propone : Organo
  deliberadaEnConsejo : Bool
  decreta : Organo
  ambito : AmbitoDisolucion
  /-- Día de las elecciones que fija el decreto. -/
  fechaElecciones : Option Nat
  deriving Repr

/-- Art. 115.1: la disolución es válida: la propone el Presidente previa
deliberación del Consejo de Ministros, la decreta el Rey, el decreto fija la
fecha de las elecciones y no la impide ninguno de los límites. -/
def Reglas.disolucionValida (r : Reglas) (s : EstadoPolitico) (d : Disolucion) : Bool :=
  d.propone == r.proponeDisolucion &&
  (!r.disolucionPreviaDeliberacion || d.deliberadaEnConsejo) &&
  d.decreta == r.decretaDisolucion &&
  (!r.decretoFijaElecciones || d.fechaElecciones.isSome) &&
  r.puedeDisolver s d.ambito

/-! ## Estados de alarma, excepción y sitio (art. 116) -/

/-- Arts. 116.2 a 116.4: régimen de cada estado. -/
def Reglas.regimen (r : Reglas) : EstadoExcepcional → Regimen
  | .alarma => r.alarma
  | .excepcion => r.excepcion
  | .sitio => r.sitio

/-- Art. 116.1: ¿puede esta clase de norma regular los estados? -/
def Reglas.regulaEstados (r : Reglas) (n : Norma) : Bool := n == r.normaEstados

/-- El voto del Congreso, si lo hubo, alcanza la mayoría. -/
def votoAlcanza (m : Mayoria) : Option Votacion → Bool
  | none => false
  | some v => m.alcanzada v

/-- La declaración de un estado tal como se produce. -/
structure Declaracion where
  estado : EstadoExcepcional
  declara : Organo
  /-- Por decreto acordado en Consejo de Ministros. -/
  porDecretoEnConsejo : Bool
  propone : Option Organo
  /-- Voto del Congreso (o del órgano que ejerce sus competencias) previo a
  la declaración: autorización o declaración misma. -/
  votoCongreso : Option Votacion
  /-- Se da cuenta al Congreso, reunido inmediatamente al efecto. -/
  daCuenta : Bool
  /-- Duración en días. -/
  duracion : Nat
  /-- Extremos que la declaración determina expresamente. -/
  determina : List Contenido
  deriving Repr

/-- Arts. 116.2 a 116.4: la declaración cumple el régimen de su estado:
órgano, forma, propuesta, voto del Congreso, dación de cuenta, plazo máximo y
contenido. -/
def Reglas.declaracionValida (r : Reglas) (d : Declaracion) : Bool :=
  d.declara == (r.regimen d.estado).declara &&
  (!(r.regimen d.estado).porDecretoEnConsejo || d.porDecretoEnConsejo) &&
  (match (r.regimen d.estado).propuestaExclusiva with
    | none => true
    | some o => d.propone == some o) &&
  (!(r.regimen d.estado).congresoPrevio ||
    votoAlcanza (r.regimen d.estado).mayoria d.votoCongreso) &&
  (!(r.regimen d.estado).daCuentaCongreso || d.daCuenta) &&
  (match (r.regimen d.estado).plazoMaximo with
    | none => true
    | some p => decide (d.duracion ≤ diasDe p)) &&
  (r.regimen d.estado).contenido.all (fun c => d.determina.contains c)

/-- Una prórroga. -/
structure Prorroga where
  porDecretoEnConsejo : Bool
  /-- Voto del Congreso que la autoriza o acuerda. -/
  votoCongreso : Option Votacion
  /-- Días que añade. -/
  duracion : Nat
  determina : List Contenido
  deriving Repr

/-- Arts. 116.2 a 116.4: la prórroga del estado `e`, habiendo ya `previas`
prórrogas, es válida. -/
def Reglas.prorrogaValida (r : Reglas) (e : EstadoExcepcional) (previas : Nat)
    (p : Prorroga) : Bool :=
  (match (r.regimen e).maxProrrogas with
    | none => true
    | some k => decide (previas < k)) &&
  (match (r.regimen e).prorrogaMaxima with
    | none => true
    | some q => decide (p.duracion ≤ diasDe q)) &&
  (!(r.regimen e).prorrogaConCongreso || votoAlcanza (r.regimen e).mayoria p.votoCongreso) &&
  (!(r.regimen e).prorrogaMismosRequisitos ||
    (p.porDecretoEnConsejo && (r.regimen e).contenido.all (fun c => p.determina.contains c)))

/-- Las prórrogas sucesivas son válidas, contando las `previas`. -/
def Reglas.prorrogasValidas (r : Reglas) (e : EstadoExcepcional) :
    Nat → List Prorroga → Bool
  | _, [] => true
  | previas, p :: ps => r.prorrogaValida e previas p && prorrogasValidas r e (previas + 1) ps

/-- Días que suman las prórrogas. -/
def sumaDuraciones : List Prorroga → Nat
  | [] => 0
  | p :: ps => p.duracion + sumaDuraciones ps

/-- La vida entera de un estado: declaración y prórrogas. -/
structure Vigencia where
  declaracion : Declaracion
  prorrogas : List Prorroga := []
  deriving Repr

/-- Duración total en días. -/
def Vigencia.duracionTotal (t : Vigencia) : Nat :=
  t.declaracion.duracion + sumaDuraciones t.prorrogas

/-- Arts. 116.2 a 116.4: la declaración y todas sus prórrogas son válidas. -/
def Reglas.vigenciaValida (r : Reglas) (t : Vigencia) : Bool :=
  r.declaracionValida t.declaracion && r.prorrogasValidas t.declaracion.estado 0 t.prorrogas

/-- Art. 116.5: situación del Congreso. -/
inductive SituacionCongreso where
  | enFunciones
  | disuelto
  | mandatoExpirado
  deriving DecidableEq, Repr

/-- Art. 116.5, párrafo segundo: quién ejerce las competencias del Congreso
sobre los estados del art. 116. -/
def Reglas.ejerceCompetenciasCongreso (r : Reglas) : SituacionCongreso → Organo
  | .enFunciones => .congreso
  | .disuelto | .mandatoExpirado => r.asumeCompetenciasCongreso

/-- Art. 116.5: ¿están convocadas las Cámaras? Lo están si hay período de
sesiones o si, declarado algún estado, opera la convocatoria automática. -/
def Reglas.camarasConvocadas (r : Reglas) (enPeriodoDeSesiones : Bool)
    (declarados : List EstadoExcepcional) : Bool :=
  enPeriodoDeSesiones || (r.convocatoriaAutomatica && !declarados.isEmpty)

/-- Art. 116.5: ¿puede interrumpirse el funcionamiento de las Cámaras y de
los demás poderes constitucionales con estos estados declarados? -/
def Reglas.puedeInterrumpirse (r : Reglas) (declarados : List EstadoExcepcional) : Bool :=
  !(r.sinInterrupcion && !declarados.isEmpty)

/-- Art. 116.6: ¿subsiste la responsabilidad del Gobierno y de sus agentes
con estos estados declarados? Sin estados declarados, siempre. -/
def Reglas.responsabilidadGobierno (r : Reglas) (declarados : List EstadoExcepcional) : Bool :=
  declarados.isEmpty || r.responsabilidadSubsiste

/-! ## Consecuencias: control ordinario -/

/-- El Gobierno no responde políticamente ante el Senado (art. 108). -/
theorem no_responde_ante_senado : vigente.respondeAnte .senado = false := by decide

/-- Una Comisión no puede recabar información por su cuenta, sin el
Presidente de la Cámara, ni de un particular (art. 109). -/
example : vigente.requerimientoValido ⟨.comisionSenado, true, .autoridadComunidadAutonoma⟩ = true ∧
    vigente.requerimientoValido ⟨.comisionSenado, false, .gobierno⟩ = false ∧
    vigente.requerimientoValido ⟨.congreso, true, .particular⟩ = false := by decide

/-- Ser miembro del Gobierno da voz en las Cámaras, no voto (art. 110.2). -/
theorem voz_sin_voto : vigente.tieneFacultad .hacerseOir = true ∧
    vigente.tieneFacultad .votar = false := by decide

/-- Solo la interpelación puede dar lugar a una moción (art. 111.2). -/
theorem mocion_solo_de_interpelacion (i : Instrumento) :
    vigente.puedeDarLugarAMocion i = true ↔ i = .interpelacion := by
  cases i <;> decide

/-- Un Reglamento con tiempo mínimo cero, o quincenal, no cumple el
art. 111.1. -/
example : vigente.tiempoMinimoConforme ⟨.reglamentoParlamentario, 120, 7⟩ = true ∧
    vigente.tiempoMinimoConforme ⟨.reglamentoParlamentario, 0, 7⟩ = false ∧
    vigente.tiempoMinimoConforme ⟨.reglamentoParlamentario, 120, 14⟩ = false ∧
    vigente.tiempoMinimoConforme ⟨.leyOrdinaria, 120, 7⟩ = false := by decide

/-! ## Consecuencias: confianza y censura -/

/-- La confianza otorgada y el efecto de dimisión se excluyen, con
cualesquiera reglas: una misma votación no otorga la confianza y hace caer al
Gobierno. -/
theorem confianza_otorgada_continua (r : Reglas) (c : CuestionConfianza) (v : Votacion)
    (h : r.confianzaOtorgada c v = true) : r.efectoConfianza c v = .continua := by
  simp only [Reglas.confianzaOtorgada, Bool.and_eq_true] at h
  simp [Reglas.efectoConfianza, h.1, h.2]

/-- Negada la confianza a una cuestión bien planteada, el Gobierno dimite y
se abre el art. 99 (art. 114.1). -/
theorem confianza_negada (c : CuestionConfianza) (v : Votacion)
    (hc : vigente.confianzaAdmisible c = true) (hv : v.aFavor ≤ v.enContra) :
    vigente.efectoConfianza c v = ⟨true, none, true⟩ := by
  have : vigente.mayoriaConfianza.alcanzada v = false := by
    show Mayoria.simple.alcanzada v = false
    simp [Mayoria.alcanzada]; omega
  unfold Reglas.efectoConfianza
  rw [hc, this]
  rfl

/-- La confianza se otorga con más síes que noes aunque no lleguen a la
mayoría absoluta: 170 a favor, 160 en contra y 20 abstenciones en un Congreso
de 350 (art. 112). -/
example : vigente.confianzaOtorgada
      ⟨.presidenteGobierno, true, .congreso, .programa⟩ ⟨350, 350, 170, 160⟩ = true ∧
    Mayoria.absoluta.alcanzada ⟨350, 350, 170, 160⟩ = false := by decide

/-- No cabe cuestión de confianza sin deliberación del Consejo de Ministros,
ni sobre un objeto distinto del programa o la política general, ni ante el
Senado (art. 112). -/
example :
    vigente.confianzaAdmisible ⟨.presidenteGobierno, false, .congreso, .programa⟩ = false ∧
    vigente.confianzaAdmisible ⟨.presidenteGobierno, true, .congreso, .otro⟩ = false ∧
    vigente.confianzaAdmisible ⟨.presidenteGobierno, true, .senado, .programa⟩ = false ∧
    vigente.confianzaAdmisible ⟨.gobierno, true, .congreso, .programa⟩ = false := by decide

/-- Censura constructiva (arts. 113.2 y 114.2): con reglas que exijan
candidato y lo invistan, toda moción adoptada deja un Presidente investido.
La caída del Gobierno nunca abre un vacío de poder. -/
theorem censura_deja_presidente (r : Reglas) (hc : r.censuraExigeCandidato = true)
    (hi : r.censuraInvisteCandidato = true) (vetados : List Nat) (m : Mocion) (dia : Nat)
    (v : Votacion) (h : r.adoptada vetados m dia v = true) :
    ∃ c, m.candidato = some c ∧ (r.efectoCensura vetados m dia v).investido = some c := by
  have h' := h
  simp only [Reglas.adoptada, Reglas.admisible, Bool.and_eq_true, hc, Bool.not_true,
    Bool.false_or] at h'
  cases hm : m.candidato with
  | none => simp [hm] at h'
  | some c => exact ⟨c, rfl, by simp [Reglas.efectoCensura, h, hi, hm]⟩

/-- En el texto vigente, la moción adoptada inviste a su candidato y el
efecto no deja vacío (art. 114.2). -/
theorem censura_vigente_deja_presidente (vetados : List Nat) (m : Mocion) (dia : Nat)
    (v : Votacion) (h : vigente.adoptada vetados m dia v = true) :
    ∃ c, vigente.efectoCensura vetados m dia v = ⟨true, some c, false⟩ := by
  obtain ⟨c, hm, _⟩ := censura_deja_presidente vigente rfl rfl vetados m dia v h
  refine ⟨c, ?_⟩
  unfold Reglas.efectoCensura
  rw [h, hm]
  rfl

/-- Ni la confianza ni la censura dejan vacío de poder con el texto vigente
(art. 114). -/
theorem sin_vacio_de_poder (c : CuestionConfianza) (vetados : List Nat) (m : Mocion)
    (dia : Nat) (v : Votacion) :
    (vigente.efectoConfianza c v).sinVacio = true ∧
    (vigente.efectoCensura vetados m dia v).sinVacio = true := by
  refine ⟨?_, ?_⟩
  · simp only [Reglas.efectoConfianza]
    split <;> decide
  · cases h : vigente.adoptada vetados m dia v with
    | false => simp [Reglas.efectoCensura, h, Efecto.continua, Efecto.sinVacio]
    | true =>
      obtain ⟨c, hc⟩ := censura_vigente_deja_presidente vetados m dia v h
      simp [hc, Efecto.sinVacio]

/-- Una moción no adoptada no produce efecto alguno, con cualesquiera
reglas. -/
theorem censura_fallida_continua (r : Reglas) (vetados : List Nat) (m : Mocion) (dia : Nat)
    (v : Votacion) (h : r.adoptada vetados m dia v = false) :
    r.efectoCensura vetados m dia v = .continua := by
  simp [Reglas.efectoCensura, h]

/-- Sin candidato no hay moción admisible (art. 113.2). -/
theorem sin_candidato_inadmisible (r : Reglas) (hc : r.censuraExigeCandidato = true)
    (diputados : Nat) (vetados : List Nat) (m : Mocion) (hm : m.candidato = none) :
    r.admisible diputados vetados m = false := by
  simp [Reglas.admisible, hc, hm]

/-- Si la censura exige mayoría absoluta, dos mociones no pueden prosperar en
la misma sesión con votos de Diputados distintos (art. 113.1). Vale en
particular para dos mociones con candidatos distintos: nunca resultan dos
Presidentes investidos. -/
theorem censuras_excluyentes (r : Reglas) (hr : r.mayoriaCensura = .absoluta)
    (vetados : List Nat) (m1 m2 : Mocion) (dia : Nat) (v1 v2 : Votacion)
    (hm : v2.miembros = v1.miembros) (hd : v1.aFavor + v2.aFavor ≤ v1.miembros)
    (h1 : r.adoptada vetados m1 dia v1 = true) :
    r.adoptada vetados m2 dia v2 = false := by
  simp only [Reglas.adoptada, Bool.and_eq_true, hr] at h1
  have a1 : Mayoria.absoluta.alcanzada ⟨v1.miembros, v1.miembros, v1.aFavor, 0⟩ = true := by
    have := h1.2
    simp at this ⊢
    exact this
  have a2 := Mayoria.absoluta_excluyente _ _ _ hd a1
  cases h2 : r.adoptada vetados m2 dia v2 with
  | false => rfl
  | true =>
    exfalso
    apply a2
    simp only [Reglas.adoptada, Bool.and_eq_true, hr] at h2
    have := h2.2
    simp [hm] at this ⊢
    exact this

/-- La fracción de firmantes es alcanzable en todo Congreso si no pide más
que la unidad: firmando todos los Diputados, bastan (art. 113.2). -/
theorem firmas_alcanzables (r : Reglas) (h : r.fraccionCensura.1 ≤ r.fraccionCensura.2)
    (diputados : Nat) : r.bastanFirmas diputados diputados = true := by
  simp only [Reglas.bastanFirmas, decide_eq_true_eq]
  exact Nat.mul_le_mul_right _ h

/-- La décima parte es siempre alcanzable (art. 113.2). -/
theorem decima_parte_alcanzable (diputados : Nat) :
    vigente.bastanFirmas diputados diputados = true :=
  firmas_alcanzables vigente (by decide) diputados

/-- En un Congreso de 350 bastan 35 firmas y no 34; en uno de 300, 30; en uno
de 400, 40 (art. 113.2, con los límites del art. 68.1 como parámetro). -/
example : vigente.firmasMinimas 350 = 35 ∧ vigente.bastanFirmas 35 350 = true ∧
    vigente.bastanFirmas 34 350 = false ∧ vigente.firmasMinimas 300 = 30 ∧
    vigente.firmasMinimas 400 = 40 := by decide

/-- La mayoría que adopta la censura es al menos tan exigente como la
fracción de firmantes: los votos que la adoptan bastarían para proponerla
(arts. 113.1 y 113.2). -/
theorem censura_exige_mas_que_firmas (r : Reglas)
    (h : r.mayoriaCensura.exigeAlMenos
      (.fraccion r.fraccionCensura.1 r.fraccionCensura.2) = true)
    (v : Votacion) (hm : v.miembros > 0) (hv : r.mayoriaCensura.alcanzada v = true) :
    r.bastanFirmas v.aFavor v.miembros = true := by
  have := Mayoria.alcanzada_of_exigeAlMenos hm h hv
  simpa [Reglas.bastanFirmas] using this

/-- Con el texto vigente, quien reúne la mayoría absoluta reúne de sobra la
décima parte. -/
theorem absoluta_supera_decima_parte (v : Votacion)
    (hv : Mayoria.absoluta.alcanzada v = true) :
    vigente.bastanFirmas v.aFavor v.miembros = true := by
  simp [Reglas.bastanFirmas, vigente] at *
  omega

/-- Una moción no puede adoptarse antes de que transcurra el plazo de
enfriamiento (art. 113.3). -/
theorem no_adoptada_antes_de_plazo (r : Reglas) (vetados : List Nat) (m : Mocion) (dia : Nat)
    (v : Votacion) (h : dia < m.dia + diasDe r.enfriamientoCensura) :
    r.adoptada vetados m dia v = false := by
  have : r.votable m dia = false := by
    simp [Reglas.votable]; omega
  simp [Reglas.adoptada, this]

/-- Una alternativa presentada en plazo nunca es votable antes que la
original (art. 113.3). -/
theorem alternativa_no_antes (r : Reglas) (original alternativa : Mocion) (dia : Nat)
    (ha : r.alternativaEnPlazo original alternativa = true)
    (hv : r.votable alternativa dia = true) : r.votable original dia = true := by
  simp [Reglas.alternativaEnPlazo, Reglas.votable] at *
  omega

/-- Presentada el día 10, la moción se vota desde el 15; las alternativas
caben hasta el 12 (art. 113.3). -/
example : vigente.votable ⟨[], none, 10⟩ 14 = false ∧ vigente.votable ⟨[], none, 10⟩ 15 = true ∧
    vigente.alternativaEnPlazo ⟨[], none, 10⟩ ⟨[], none, 12⟩ = true ∧
    vigente.alternativaEnPlazo ⟨[], none, 10⟩ ⟨[], none, 13⟩ = false := by decide

/-- Fracasada una moción, ninguna otra que firme uno de sus signatarios es
admisible mientras dure el registro del período de sesiones (art. 113.4). -/
theorem signatario_vetado (r : Reglas) (hv : r.vetoSignatarios = true) (vetados : List Nat)
    (m m' : Mocion) (d : Nat) (hd : d ∈ m.firmantes) (hd' : d ∈ m'.firmantes)
    (diputados : Nat) :
    r.admisible diputados (r.registra vetados m false) m' = false := by
  have h1 : d ∈ r.registra vetados m false := by
    simp [Reglas.registra, hv, hd]
  have h2 : m'.firmantes.all (fun x => !(r.registra vetados m false).contains x) = false := by
    apply Bool.eq_false_iff.mpr
    intro hall
    have := List.all_eq_true.mp hall d hd'
    simp at this
    exact this h1
  simp only [Reglas.admisible, h2, hv]
  simp

/-- La moción aprobada no veta a nadie, y el veto no pasa al período de
sesiones siguiente (art. 113.4). -/
theorem aprobada_no_veta (r : Reglas) (vetados : List Nat) (m : Mocion) :
    r.registra vetados m true = vetados := by
  simp [Reglas.registra]

/-- Tras una moción fallida de 35 firmantes en un Congreso de 350, los mismos
no pueden presentar otra en el período, y sí en el siguiente. -/
example :
    let m : Mocion := ⟨List.range 35, some 0, 1⟩
    vigente.admisible 350 registroNuevoPeriodo m = true ∧
    vigente.admisible 350 (vigente.registra registroNuevoPeriodo m false) m = false ∧
    vigente.admisible 350 (vigente.registra registroNuevoPeriodo m false)
      ⟨(List.range 35).map (· + 100), some 1, 20⟩ = true := by decide

/-! ## Consecuencias: disolución -/

/-- Con un estado vedado declarado, no cabe disolver el Congreso ni las
Cortes, con cualesquiera reglas (art. 116.5). -/
theorem sin_disolucion_en_estado (r : Reglas) (s : EstadoPolitico) (e : EstadoExcepcional)
    (hv : r.vedaDisolucionEnEstados.contains e = true) (hs : e ∈ s.estadosDeclarados)
    (a : AmbitoDisolucion) (ha : a.afectaCongreso = true) :
    r.puedeDisolver s a = false := by
  have : r.vedaPorEstados s a = true := by
    simp only [Reglas.vedaPorEstados, ha, Bool.true_and, List.any_eq_true]
    exact ⟨e, hs, hv⟩
  simp [Reglas.puedeDisolver, this]

/-- Durante cualquiera de los tres estados, el texto vigente no permite
disolver el Congreso, ni solo ni con el Senado (art. 116.5). -/
theorem congreso_indisoluble_en_estado (s : EstadoPolitico) (e : EstadoExcepcional)
    (hs : e ∈ s.estadosDeclarados) :
    vigente.puedeDisolver s .congreso = false ∧
    vigente.puedeDisolver s .cortesGenerales = false :=
  have hv : vigente.vedaDisolucionEnEstados.contains e = true := by cases e <;> decide
  ⟨sin_disolucion_en_estado vigente s e hv hs _ rfl,
   sin_disolucion_en_estado vigente s e hv hs _ rfl⟩

/-- Tampoco procede entonces la disolución automática del art. 99.5. -/
theorem sin_disolucion995_en_estado (s : EstadoPolitico) (e : EstadoExcepcional)
    (hs : e ∈ s.estadosDeclarados) : vigente.procedeDisolucion995 s = false := by
  have hv : vigente.vedaDisolucionEnEstados.contains e = true := by cases e <;> decide
  have : vigente.vedaPorEstados s .cortesGenerales = true := by
    simp only [Reglas.vedaPorEstados, AmbitoDisolucion.afectaCongreso, Bool.true_and,
      List.any_eq_true]
    exact ⟨e, hs, hv⟩
  simp [Reglas.procedeDisolucion995, this]

/-- Lectura literal: el Senado solo sí puede disolverse con un estado
declarado (art. 116.5 nombra únicamente al Congreso). -/
example : vigente.puedeDisolver ⟨false, none, [.alarma]⟩ .senado = true := by decide

/-- Con una moción de censura en trámite no cabe disolución alguna
(art. 115.2): el Presidente no puede eludir la censura disolviendo. -/
theorem sin_disolucion_con_censura (r : Reglas) (hv : r.vedaCensuraEnTramite = true)
    (s : EstadoPolitico) (hs : s.censuraEnTramite = true) (a : AmbitoDisolucion) :
    r.puedeDisolver s a = false := by
  simp [Reglas.puedeDisolver, hv, hs]

/-- Antes del año no cabe nueva disolución por el art. 115, cualquiera que
fuese la causa de la anterior (art. 115.3, lectura literal). -/
theorem sin_disolucion_antes_del_anio (s : EstadoPolitico) (d : DisolucionPrevia)
    (hs : s.ultimaDisolucion = some d) (hd : d.dias < 365) (a : AmbitoDisolucion) :
    vigente.puedeDisolver s a = false := by
  have : vigente.plazoTranscurrido s = false := by
    simp [Reglas.plazoTranscurrido, hs, vigente, diasDe]; omega
  simp [Reglas.puedeDisolver, this]

/-- La disolución del art. 99.5 sí procede antes del año, y aun con una
censura en trámite, si no hay estados declarados (art. 115.3). -/
theorem disolucion995_no_espera (s : EstadoPolitico) (hs : s.estadosDeclarados = []) :
    vigente.procedeDisolucion995 s = true := by
  simp [Reglas.procedeDisolucion995, Reglas.vedaPorEstados, hs, vigente]

/-- Pasado el año, sin censura en trámite y sin estados declarados, cabe
disolver cualquiera de los tres ámbitos (art. 115). -/
theorem disolucion_libre (d : DisolucionPrevia) (hd : 365 ≤ d.dias) (a : AmbitoDisolucion) :
    vigente.puedeDisolver ⟨false, some d, []⟩ a = true := by
  have : vigente.plazoTranscurrido ⟨false, some d, []⟩ = true := by
    simp [Reglas.plazoTranscurrido, vigente, diasDe]; omega
  cases a <;> (unfold Reglas.puedeDisolver; rw [this]; rfl)

/-- El decreto sin fecha de elecciones, o no decretado por el Rey, o no
propuesto por el Presidente, no es una disolución válida (art. 115.1). -/
example :
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.presidenteGobierno, true, .rey, .cortesGenerales, some 54⟩ = true ∧
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.presidenteGobierno, true, .rey, .cortesGenerales, none⟩ = false ∧
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.consejoMinistros, true, .rey, .cortesGenerales, some 54⟩ = false ∧
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.presidenteGobierno, false, .rey, .senado, some 54⟩ = false := by decide

/-! ## Consecuencias: estados del art. 116 -/

/-- Si el régimen limita el número y la duración de las prórrogas, las
prórrogas válidas que quedan suman como mucho ese número por esa duración. -/
theorem suma_prorrogas_le (r : Reglas) (e : EstadoExcepcional) (k : Nat) (q : Plazo)
    (hk : (r.regimen e).maxProrrogas = some k) (hq : (r.regimen e).prorrogaMaxima = some q)
    (ps : List Prorroga) (n : Nat) (h : r.prorrogasValidas e n ps = true) :
    sumaDuraciones ps ≤ (k - n) * diasDe q := by
  induction ps generalizing n with
  | nil => simp [sumaDuraciones]
  | cons p ps ih =>
    simp only [Reglas.prorrogasValidas, Bool.and_eq_true] at h
    have hi := ih (n + 1) h.2
    have hp := h.1
    simp only [Reglas.prorrogaValida, hk, hq, Bool.and_eq_true, decide_eq_true_eq] at hp
    have hn : n < k := hp.1.1.1
    have hdur : p.duracion ≤ diasDe q := hp.1.1.2
    have hkn : k - n = (k - (n + 1)) + 1 := by omega
    rw [hkn, Nat.succ_mul]
    simp only [sumaDuraciones]
    omega

/-- Cota general de duración: un estado con plazo máximo `p`, a lo sumo `k`
prórrogas y cada una de a lo sumo `q`, no dura más de `p + k·q`. -/
theorem duracion_acotada (r : Reglas) (t : Vigencia) (p q : Plazo) (k : Nat)
    (hp : (r.regimen t.declaracion.estado).plazoMaximo = some p)
    (hk : (r.regimen t.declaracion.estado).maxProrrogas = some k)
    (hq : (r.regimen t.declaracion.estado).prorrogaMaxima = some q)
    (h : r.vigenciaValida t = true) :
    t.duracionTotal ≤ diasDe p + k * diasDe q := by
  simp only [Reglas.vigenciaValida, Bool.and_eq_true] at h
  have hs := suma_prorrogas_le r _ k q hk hq t.prorrogas 0 h.2
  have hd := h.1
  simp only [Reglas.declaracionValida, hp, Bool.and_eq_true, decide_eq_true_eq] at hd
  have : t.declaracion.duracion ≤ diasDe p := hd.1.2
  simp only [Vigencia.duracionTotal]
  simp only [Nat.sub_zero] at hs
  omega

/-- El estado de excepción no dura más de sesenta días: treinta y una sola
prórroga de otros treinta (art. 116.3, lectura literal). -/
theorem excepcion_maximo_sesenta (t : Vigencia) (he : t.declaracion.estado = .excepcion)
    (h : vigente.vigenciaValida t = true) : t.duracionTotal ≤ 60 := by
  have := duracion_acotada vigente t (dias 30) (dias 30) 1
    (by rw [he]; rfl) (by rw [he]; rfl) (by rw [he]; rfl) h
  simpa [diasDe] using this

/-- No cabe segunda prórroga del estado de excepción (art. 116.3). -/
theorem excepcion_una_prorroga (t : Vigencia) (he : t.declaracion.estado = .excepcion)
    (h : vigente.vigenciaValida t = true) : t.prorrogas.length ≤ 1 := by
  simp only [Reglas.vigenciaValida, Bool.and_eq_true, he] at h
  have h2 := h.2
  match hps : t.prorrogas with
  | [] => simp
  | [_] => simp
  | a :: b :: ps =>
    rw [hps] at h2
    simp [Reglas.prorrogasValidas, Reglas.prorrogaValida, Reglas.regimen, vigente] at h2

/-- Si la prórroga exige al Congreso y este no ha votado ninguna, el estado
no pasa de su plazo máximo, con cualesquiera reglas. -/
theorem sin_congreso_no_pasa_del_plazo (r : Reglas) (t : Vigencia) (p : Plazo)
    (hc : (r.regimen t.declaracion.estado).prorrogaConCongreso = true)
    (hp : (r.regimen t.declaracion.estado).plazoMaximo = some p)
    (h : r.vigenciaValida t = true) (hn : ∀ x ∈ t.prorrogas, x.votoCongreso = none) :
    t.duracionTotal ≤ diasDe p := by
  simp only [Reglas.vigenciaValida, Bool.and_eq_true] at h
  have hd := h.1
  simp only [Reglas.declaracionValida, hp, Bool.and_eq_true, decide_eq_true_eq] at hd
  have hdur : t.declaracion.duracion ≤ diasDe p := hd.1.2
  have h2 := h.2
  match hps : t.prorrogas with
  | [] => simp [Vigencia.duracionTotal, hps, sumaDuraciones]; exact hdur
  | x :: xs =>
    rw [hps] at h2
    have hx : x.votoCongreso = none := hn x (by simp [hps])
    simp [Reglas.prorrogasValidas, Reglas.prorrogaValida, hc, hx, votoAlcanza] at h2

/-- El estado de alarma sin autorización del Congreso no pasa de quince días
(art. 116.2). -/
theorem alarma_sin_congreso_quince_dias (t : Vigencia) (he : t.declaracion.estado = .alarma)
    (h : vigente.vigenciaValida t = true) (hn : ∀ x ∈ t.prorrogas, x.votoCongreso = none) :
    t.duracionTotal ≤ 15 := by
  have := sin_congreso_no_pasa_del_plazo vigente t (dias 15)
    (by rw [he]; rfl) (by rw [he]; rfl) h hn
  simpa [diasDe] using this

/-- Sin el voto favorable del Congreso no hay estado de excepción ni de sitio
(arts. 116.3 y 116.4). -/
theorem sin_congreso_no_hay_excepcion_ni_sitio (d : Declaracion)
    (he : d.estado ≠ .alarma) (hv : d.votoCongreso = none) :
    vigente.declaracionValida d = false := by
  cases hd : d.estado with
  | alarma => exact absurd hd he
  | excepcion => simp [Reglas.declaracionValida, hd, Reglas.regimen, vigente, hv, votoAlcanza]
  | sitio => simp [Reglas.declaracionValida, hd, Reglas.regimen, vigente, hv, votoAlcanza]

/-- El estado de sitio válido reunió la mayoría absoluta del Congreso
(art. 116.4). -/
theorem sitio_por_mayoria_absoluta (d : Declaracion) (he : d.estado = .sitio)
    (h : vigente.declaracionValida d = true) :
    ∃ v, d.votoCongreso = some v ∧ Mayoria.absoluta.alcanzada v = true := by
  cases hv : d.votoCongreso with
  | none =>
    have := sin_congreso_no_hay_excepcion_ni_sitio d (by rw [he]; decide) hv
    rw [h] at this; cases this
  | some v =>
    refine ⟨v, rfl, ?_⟩
    simp [Reglas.declaracionValida, he, Reglas.regimen, vigente, hv, votoAlcanza] at h
    simp [Mayoria.alcanzada]
    omega

/-- Declaraciones de ejemplo: alarma de 15 días válida y de 16 no; excepción
sin determinar los efectos, no; sitio declarado por el Gobierno, no. -/
example :
    vigente.declaracionValida
      ⟨.alarma, .gobierno, true, none, none, true, 15, [.ambitoTerritorial]⟩ = true ∧
    vigente.declaracionValida
      ⟨.alarma, .gobierno, true, none, none, true, 16, [.ambitoTerritorial]⟩ = false ∧
    vigente.declaracionValida
      ⟨.excepcion, .gobierno, true, none, some ⟨350, 350, 180, 170⟩, false, 30,
        [.ambitoTerritorial, .duracion]⟩ = false ∧
    vigente.declaracionValida
      ⟨.sitio, .congreso, false, some .gobierno, some ⟨350, 350, 176, 174⟩, false, 90,
        [.ambitoTerritorial, .duracion, .condiciones]⟩ = true ∧
    vigente.declaracionValida
      ⟨.sitio, .gobierno, true, some .gobierno, some ⟨350, 350, 176, 174⟩, false, 90,
        [.ambitoTerritorial, .duracion, .condiciones]⟩ = false ∧
    vigente.declaracionValida
      ⟨.sitio, .congreso, false, some .gobierno, some ⟨350, 350, 175, 100⟩, false, 90,
        [.ambitoTerritorial, .duracion, .condiciones]⟩ = false := by decide

/-- Siempre hay un órgano que ejerce las competencias del Congreso: el propio
Congreso o quien lo suple, con cualesquiera reglas (art. 116.5). -/
theorem siempre_hay_organo (r : Reglas) (s : SituacionCongreso) :
    r.ejerceCompetenciasCongreso s = .congreso ∨
    r.ejerceCompetenciasCongreso s = r.asumeCompetenciasCongreso := by
  cases s <;> simp [Reglas.ejerceCompetenciasCongreso]

/-- Con el texto vigente es el Congreso o su Diputación Permanente. -/
theorem congreso_o_diputacion_permanente (s : SituacionCongreso) :
    vigente.ejerceCompetenciasCongreso s = .congreso ∨
    vigente.ejerceCompetenciasCongreso s = .diputacionPermanente :=
  siempre_hay_organo vigente s

/-- Declarado un estado, las Cámaras están convocadas aunque no haya período
de sesiones (art. 116.5). -/
theorem camaras_convocadas_en_estado (e : EstadoExcepcional) (es : List EstadoExcepcional)
    (enPeriodo : Bool) : vigente.camarasConvocadas enPeriodo (e :: es) = true := by
  simp [Reglas.camarasConvocadas, vigente]

/-- Ningún estado permite interrumpir el funcionamiento de los poderes ni
suspende la responsabilidad del Gobierno (arts. 116.5 y 116.6). -/
theorem sin_interrupcion_ni_irresponsabilidad (e : EstadoExcepcional)
    (es : List EstadoExcepcional) :
    vigente.puedeInterrumpirse (e :: es) = false ∧
    vigente.responsabilidadGobierno (e :: es) = true := by
  simp [Reglas.puedeInterrumpirse, Reglas.responsabilidadGobierno, vigente]

/-! ## Invariantes -/

/-- Propiedades del Título V que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "control_ante_un_mismo_organo"
    descripcion := "Confianza y censura se sustancian ante el órgano ante el que responde el Gobierno."
    articulos := [art 108, art 112, art 113 1]
    vale := fun r => r.respondeAnte r.confianzaAnte && r.respondeAnte r.censuraAnte },
  { nombre := "censura_constructiva"
    descripcion := "La moción de censura exige candidato y, adoptada, lo inviste."
    articulos := [art 113 2, art 114 2]
    vale := fun r => r.censuraExigeCandidato && r.censuraInvisteCandidato },
  { nombre := "caida_sin_vacio"
    descripcion := "La dimisión por confianza negada abre siempre la designación del art. 99."
    articulos := [art 114 1]
    vale := fun r => !r.confianzaNegadaDimision || r.confianzaNegadaAbreArt99 },
  { nombre := "firmas_alcanzables"
    descripcion := "La fracción de firmantes de la censura no supera la unidad."
    articulos := [art 113 2]
    vale := fun r => decide (0 < r.fraccionCensura.2) &&
      decide (r.fraccionCensura.1 ≤ r.fraccionCensura.2) },
  { nombre := "censura_exige_mas_que_firmas"
    descripcion := "La mayoría que adopta la censura exige al menos la fracción que la propone."
    articulos := [art 113 1, art 113 2]
    vale := fun r => r.mayoriaCensura.exigeAlMenos
      (.fraccion r.fraccionCensura.1 r.fraccionCensura.2) },
  { nombre := "alternativas_dentro_del_plazo"
    descripcion := "El plazo de las mociones alternativas cabe en el de enfriamiento."
    articulos := [art 113 3]
    vale := fun r => decide (diasDe r.plazoAlternativas ≤ diasDe r.enfriamientoCensura) },
  { nombre := "sin_disolucion_con_censura"
    descripcion := "Con una moción de censura en trámite no cabe disolver ninguna Cámara."
    articulos := [art 115 2, art 113 1]
    vale := fun r => [AmbitoDisolucion.congreso, .senado, .cortesGenerales].all fun a =>
      !r.puedeDisolver ⟨true, none, []⟩ a },
  { nombre := "disolucion_posible_en_normalidad"
    descripcion := "Sin censura, sin disolución anterior y sin estados declarados, cabe disolver."
    articulos := [art 115 1]
    vale := fun r => [AmbitoDisolucion.congreso, .senado, .cortesGenerales].all fun a =>
      r.puedeDisolver ⟨false, none, []⟩ a },
  { nombre := "congreso_indisoluble_en_estados_116"
    descripcion := "Declarado cualquiera de los tres estados, no cabe disolver el Congreso."
    articulos := [art 116 5, art 115 1]
    vale := fun r => [EstadoExcepcional.alarma, .excepcion, .sitio].all fun e =>
      !r.puedeDisolver ⟨false, none, [e]⟩ .congreso &&
      !r.puedeDisolver ⟨false, none, [e]⟩ .cortesGenerales &&
      !r.procedeDisolucion995 ⟨false, none, [e]⟩ },
  { nombre := "congreso_suplido"
    descripcion := "Disuelto o expirado el Congreso, otro órgano asume sus competencias."
    articulos := [art 116 5]
    vale := fun r => r.ejerceCompetenciasCongreso .disuelto != .congreso &&
      r.ejerceCompetenciasCongreso .mandatoExpirado != .congreso },
  { nombre := "alarma_acotada_sin_congreso"
    descripcion := "La alarma tiene plazo máximo y su prórroga exige al Congreso."
    articulos := [art 116 2]
    vale := fun r => r.alarma.plazoMaximo.isSome && r.alarma.prorrogaConCongreso },
  { nombre := "excepcion_acotada"
    descripcion := "La excepción tiene plazo máximo y prórrogas limitadas en número y duración."
    articulos := [art 116 3]
    vale := fun r => r.excepcion.plazoMaximo.isSome && r.excepcion.maxProrrogas.isSome &&
      r.excepcion.prorrogaMaxima.isSome },
  { nombre := "gradacion_de_estados"
    descripcion := "Excepción y sitio exigen el voto previo del Congreso, y el sitio al menos la mayoría de la excepción."
    articulos := [art 116 3, art 116 4]
    vale := fun r => r.excepcion.congresoPrevio && r.sitio.congresoPrevio &&
      r.excepcion.prorrogaConCongreso && r.sitio.prorrogaConCongreso &&
      (r.sitio.mayoria == r.excepcion.mayoria ||
        r.excepcion.mayoria == .simple ||
        r.sitio.mayoria.exigeAlMenos r.excepcion.mayoria) },
  { nombre := "estados_no_suspenden_el_control"
    descripcion := "Los estados no interrumpen los poderes, convocan las Cámaras y mantienen la responsabilidad del Gobierno."
    articulos := [art 116 5, art 116 6, art 108]
    vale := fun r => [EstadoExcepcional.alarma, .excepcion, .sitio].all fun e =>
      !r.puedeInterrumpirse [e] && r.camarasConvocadas false [e] &&
      r.responsabilidadGobierno [e] },
  { nombre := "estados_por_ley_organica"
    descripcion := "Los estados del art. 116 se regulan por ley orgánica."
    articulos := [art 116 1]
    vale := fun r => r.regulaEstados .leyOrganica }
]

/-- El texto vigente cumple todos los invariantes del Título V. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 108, .formalizado [``Reglas.responsableAnte, ``Reglas.respondeAnte]⟩,
  ⟨art 109, .formalizado [``Reglas.requerimientoValido]⟩,
  ⟨art 110 1, .formalizado [``Reglas.puedeReclamarPresencia]⟩,
  ⟨art 110 2, .formalizado [``Reglas.tieneFacultad]⟩,
  ⟨art 111 1, .formalizado [``Reglas.sometidoA, ``Reglas.tiempoMinimoConforme]⟩,
  ⟨art 111 2, .formalizado [``Reglas.puedeDarLugarAMocion]⟩,
  ⟨art 112, .formalizado [``Reglas.confianzaAdmisible, ``Reglas.confianzaOtorgada]⟩,
  ⟨art 113 1, .formalizado [``Reglas.adoptada, ``censuras_excluyentes]⟩,
  ⟨art 113 2, .formalizado [``Reglas.bastanFirmas, ``Reglas.admisible]⟩,
  ⟨art 113 3, .formalizado [``Reglas.votable, ``Reglas.alternativaEnPlazo]⟩,
  ⟨art 113 4, .formalizado [``Reglas.registra, ``signatario_vetado]⟩,
  ⟨art 114 1, .formalizado [``Reglas.efectoConfianza]⟩,
  ⟨art 114 2, .formalizado [``Reglas.efectoCensura, ``censura_deja_presidente,
    ``Reglas.nombraPresidente]⟩,
  ⟨art 115 1, .formalizado [``Reglas.disolucionValida, ``Reglas.puedeDisolver]⟩,
  ⟨art 115 2, .formalizado [``Reglas.puedeDisolver, ``sin_disolucion_con_censura]⟩,
  ⟨art 115 3, .formalizado [``Reglas.plazoTranscurrido, ``Reglas.procedeDisolucion995]⟩,
  ⟨art 116 1, .declarativo "Mandato al legislador; se registra la reserva de ley orgánica."
    [``Reglas.normaEstados, ``Reglas.regulaEstados]⟩,
  ⟨art 116 2, .formalizado [``Reglas.alarma, ``Reglas.declaracionValida,
    ``Reglas.prorrogaValida]⟩,
  ⟨art 116 3, .formalizado [``Reglas.excepcion, ``Reglas.declaracionValida,
    ``Reglas.prorrogaValida, ``excepcion_maximo_sesenta]⟩,
  ⟨art 116 4, .formalizado [``Reglas.sitio, ``Reglas.declaracionValida]⟩,
  ⟨art 116 5, .formalizado [``Reglas.vedaPorEstados, ``Reglas.camarasConvocadas,
    ``Reglas.puedeInterrumpirse, ``Reglas.ejerceCompetenciasCongreso]⟩,
  ⟨art 116 6, .declarativo
    "Principio de responsabilidad sin procedimiento propio; se registra que la declaración no lo altera."
    [``Reglas.responsabilidadSubsiste, ``Reglas.responsabilidadGobierno]⟩
]

#guard coberturaCompleta (articulos 108 116) cobertura

end CE78.TituloV
