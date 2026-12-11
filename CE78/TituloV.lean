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

/-- Arts. 116.2 a 116.4: extremos que la declaración, o el acuerdo del
Congreso que la autoriza, ha de determinar. -/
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
  /-- Extremos que el acuerdo del Congreso (autorización de la excepción,
  declaración del sitio) ha de determinar expresamente. -/
  contenidoAcuerdo : List Contenido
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
  /-- La prórroga se sujeta a "los mismos requisitos" que la declaración:
  órgano, forma, propuesta, acuerdo del Congreso y contenido. -/
  prorrogaMismosRequisitos : Bool
  /-- Extremos que la declaración o proclamación ha de determinar. -/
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
  /-- Art. 115.1: quién responde de la propuesta ("bajo su exclusiva
  responsabilidad"). -/
  responsableDisolucion : Organo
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
igual" admite una sola prórroga (`maxProrrogas`). Se rechaza la lectura que
permite prórrogas sucesivas, cada una con nueva autorización.

INTERPRETACIÓN (art. 116.3): el "plazo igual" de la prórroga es el plazo de
treinta días que el texto acaba de nombrar: la prórroga puede durar hasta
treinta días aunque la declaración inicial fuese más corta
(`prorrogaMaxima`). Se rechaza limitar la prórroga a la duración concreta de
la declaración inicial: "otro plazo igual" remite al plazo del texto, no al
que fijó el decreto.

INTERPRETACIÓN (art. 116.3): "con los mismos requisitos" sujeta la prórroga a
todo lo que el apartado exige de la declaración: decreto acordado en Consejo
de Ministros, autorización previa del Congreso y determinación expresa, en la
autorización y en la proclamación, de efectos, ámbito y duración. Se rechaza
leerlo solo como exigencia de una nueva autorización.

INTERPRETACIÓN (art. 116.3): la proclamación no puede fijar una duración
mayor que la que la autorización determinó. Se rechaza tratar las dos
duraciones como independientes, que dejaría sin efecto la determinación del
Congreso.

INTERPRETACIÓN (art. 116.4): el estado de sitio no tiene plazo máximo ni
límite de prórrogas en el texto: el Congreso determina su duración. Se
rechaza aplicarle por analogía los treinta días de la excepción.

INTERPRETACIÓN (art. 116.4): la prórroga del sitio, que el texto no menciona,
es una nueva determinación de su duración y cumple los requisitos de la
declaración: la acuerda el Congreso por mayoría absoluta, a propuesta
exclusiva del Gobierno, y determina ámbito, duración y condiciones
(`prorrogaMismosRequisitos`). Se rechaza que el Gobierno pueda prorrogarlo
por sí solo y que el Congreso pueda hacerlo sin propuesta del Gobierno.

INTERPRETACIÓN (art. 116.4): en el estado de sitio el acuerdo del Congreso es
la declaración misma, de modo que `contenidoAcuerdo` y `contenido` coinciden.
Se rechaza separar una autorización previa, que el texto no prevé. -/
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
  responsableDisolucion := .presidenteGobierno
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
    contenidoAcuerdo := []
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
    contenidoAcuerdo := [.efectos, .ambitoTerritorial, .duracion]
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
    contenidoAcuerdo := [.ambitoTerritorial, .duracion, .condiciones]
    daCuentaCongreso := false
    plazoMaximo := none
    prorrogaConCongreso := true
    maxProrrogas := none
    prorrogaMaxima := none
    prorrogaMismosRequisitos := true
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
  /-- El Gobierno presenta su dimisión. -/
  dimision : Bool
  /-- Órgano ante el que la presenta, si dimite. -/
  dimisionAnte : Option Organo
  /-- Candidato que se entiende investido de la confianza de la Cámara. -/
  investido : Option Nat
  /-- Órgano que nombra Presidente al investido, si lo hay. -/
  nombra : Option Organo
  /-- Se abre la designación de Presidente por el art. 99. -/
  abreArt99 : Bool
  deriving DecidableEq, Repr

/-- El Gobierno continúa. -/
def Efecto.continua : Efecto := ⟨false, none, none, none, false⟩

/-- El efecto no deja la Presidencia sin sucesión prevista: si el Gobierno
dimite, o hay un candidato investido con órgano que lo nombre o se abre el
procedimiento del art. 99. -/
def Efecto.sinVacio (e : Efecto) : Bool :=
  !e.dimision || (e.investido.isSome && e.nombra.isSome) || e.abreArt99

/-- Art. 114: órgano ante el que se presenta la dimisión, si la hay. -/
def Reglas.dimiteAnte (r : Reglas) (dimite : Bool) : Option Organo :=
  if dimite then some r.dimisionAnte else none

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

/-- Arts. 112 y 79.1: la confianza se entiende otorgada: cuestión bien
planteada, votación coherente y con quórum (`quorum` es la fracción del
art. 79.1) y mayoría. -/
def Reglas.confianzaOtorgada (r : Reglas) (quorum : Nat × Nat) (c : CuestionConfianza)
    (v : Votacion) : Bool :=
  r.confianzaAdmisible c && v.valida quorum && r.mayoriaConfianza.alcanzada v

/-- Arts. 114.1 y 79.1: negada la confianza, dimisión ante el Rey y
designación por el art. 99. Una cuestión mal planteada no produce efecto.

INTERPRETACIÓN (art. 79.1): una votación sin quórum o incoherente no es
acuerdo del Congreso: ni otorga la confianza ni la niega, y el Gobierno
continúa hasta que se vote válidamente. Se rechaza tenerla por negativa de
confianza, que haría caer al Gobierno por la ausencia de los Diputados. -/
def Reglas.efectoConfianza (r : Reglas) (quorum : Nat × Nat) (c : CuestionConfianza)
    (v : Votacion) : Efecto :=
  if r.confianzaAdmisible c && v.valida quorum && !r.mayoriaConfianza.alcanzada v then
    ⟨r.confianzaNegadaDimision, r.dimiteAnte r.confianzaNegadaDimision, none, none,
      r.confianzaNegadaAbreArt99⟩
  else .continua

/-! ## Moción de censura (arts. 113 y 114.2) -/

/-- Una moción de censura. Los Diputados se identifican por un número menor
que el tamaño del Congreso; el candidato, por un número cualquiera (el
art. 113.2 no exige que sea Diputado). -/
structure Mocion where
  /-- Órgano ante el que se presenta y que la vota. -/
  ante : Organo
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

/-- Arts. 113.1 y 113.2: requisitos propios de la moción en un Congreso de
`diputados`: se dirige al órgano que adopta la censura, la firman Diputados,
estos alcanzan la fracción e incluye candidato.

INTERPRETACIÓN (art. 113.3): las mociones alternativas son mociones de
censura y cumplen los mismos requisitos del art. 113.2. Se rechaza eximirlas
de la décima parte o del candidato. -/
def Reglas.requisitos (r : Reglas) (diputados : Nat) (m : Mocion) : Bool :=
  m.ante == r.censuraAnte &&
  m.firmantes.all (fun d => decide (d < diputados)) &&
  r.bastanFirmas m.numFirmantes diputados &&
  (!r.censuraExigeCandidato || m.candidato.isSome)

/-- Art. 113.4: ningún firmante está vetado en el período de sesiones.

INTERPRETACIÓN: "sus signatarios no podrán presentar otra" es una prohibición
personal: la moción que firma un Diputado vetado es inadmisible. Se rechaza
la lectura que solo descuenta su firma del cómputo de la décima parte. -/
def Reglas.sinVeto (r : Reglas) (vetados : List Nat) (m : Mocion) : Bool :=
  !r.vetoSignatarios || m.firmantes.all (fun d => !vetados.contains d)

/-- Arts. 113.1, 113.2 y 113.4: la moción puede presentarse: cumple sus
requisitos y ningún firmante está vetado el día de la presentación.

INTERPRETACIÓN (art. 113.4): el veto prohíbe "presentar", de modo que se
comprueba al presentar y no al votar: una moción presentada válidamente no
decae porque después se rechace otra que firmaron los mismos Diputados. Se
rechaza volver a comprobarlo en la votación, que impediría votar una
alternativa por el rechazo de la moción original. -/
def Reglas.admisible (r : Reglas) (diputados : Nat) (vetados : List Nat) (m : Mocion) : Bool :=
  r.requisitos diputados m && r.sinVeto vetados m

/-- Art. 113.3: la moción puede votarse el día `dia`.

INTERPRETACIÓN: "hasta que transcurran cinco días desde su presentación" se
cumple el quinto día posterior al de presentación, que no se cuenta. Se
rechaza contar el día de presentación como primero de los cinco.

INTERPRETACIÓN: cada moción, también la alternativa, cuenta los cinco días
desde su propia presentación, porque la alternativa es una moción de censura
y el art. 113.3 habla de "la moción de censura" sin excepción. Se rechaza que
la alternativa se vote con el plazo de la original, que permitiría votarla a
los tres días de presentada. -/
def Reglas.votable (r : Reglas) (m : Mocion) (dia : Nat) : Bool :=
  decide (m.dia + diasDe r.enfriamientoCensura ≤ dia)

/-- Art. 113.3: `alternativa` se presenta dentro de los dos primeros días del
plazo de `original`.

INTERPRETACIÓN: los dos primeros días del plazo son los dos siguientes al de
presentación de la original, contados como los cinco del enfriamiento; el
propio día de presentación, una vez presentada la original, también se
admite porque el plazo ya corre. La ventana abarca así tres fechas: `dia`,
`dia + 1` y `dia + 2`. Se rechaza contar el día de presentación como primero
de los dos (ventana `dia`, `dia + 1`), que contaría estos dos días de otro
modo que los cinco del mismo plazo, y se rechaza excluirlo, que dejaría fuera
la alternativa presentada horas después de la original. -/
def Reglas.alternativaEnPlazo (r : Reglas) (original alternativa : Mocion) : Bool :=
  decide (original.dia ≤ alternativa.dia) &&
  decide (alternativa.dia ≤ original.dia + diasDe r.plazoAlternativas)

/-- Arts. 113.3 y 113.4: el trámite que abre una moción de censura. -/
structure Tramite where
  /-- Número de Diputados del Congreso. -/
  diputados : Nat
  /-- La moción que abre el trámite. -/
  original : Mocion
  /-- Mociones presentadas y aún no votadas. -/
  pendientes : List Mocion
  /-- La moción adoptada, si alguna lo ha sido. -/
  adoptada : Option Mocion
  /-- Signatarios vetados en el período de sesiones (art. 113.4). -/
  vetados : List Nat
  deriving DecidableEq, Repr

/-- Art. 113.4: el veto dura "el mismo período de sesiones": el registro
empieza vacío en cada período. -/
def registroNuevoPeriodo : List Nat := []

/-- Arts. 113.1 y 113.2: presentación de la moción original. Abre el trámite
si es admisible con el registro de vetados de ese día. -/
def Reglas.abre (r : Reglas) (diputados : Nat) (vetados : List Nat) (m : Mocion) :
    Option Tramite :=
  if r.admisible diputados vetados m then some ⟨diputados, m, [m], none, vetados⟩ else none

/-- Art. 113.3: `a` puede presentarse como alternativa en el trámite `t`: la
original sigue pendiente, `a` es admisible, se dirige al mismo órgano, llega
dentro de la ventana y no está ya presentada. -/
def Reglas.alternativaPresentable (r : Reglas) (t : Tramite) (a : Mocion) : Bool :=
  t.adoptada.isNone && t.pendientes.contains t.original && !t.pendientes.contains a &&
  a.ante == t.original.ante && r.admisible t.diputados t.vetados a &&
  r.alternativaEnPlazo t.original a

/-- Art. 113.3: presentación de una moción alternativa. -/
def Reglas.presentaAlternativa (r : Reglas) (t : Tramite) (a : Mocion) : Option Tramite :=
  if r.alternativaPresentable t a then some { t with pendientes := t.pendientes ++ [a] }
  else none

/-- Arts. 113.1, 113.3 y 79.1: el día `dia` se completa una votación de `m`:
no hay moción adoptada, `m` está pendiente y cumple sus requisitos, ha pasado
su plazo y la votación es del Congreso entero, coherente y con quórum. Los
requisitos se vuelven a comprobar para que el resultado no dependa de cómo se
construyó el trámite; el veto no (véase `Reglas.admisible`). -/
def Reglas.votacionCompletada (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) : Bool :=
  t.adoptada.isNone && t.pendientes.contains m && r.requisitos t.diputados m &&
  r.votable m dia && decide (v.miembros = t.diputados) && v.valida quorum

/-- Arts. 113.1 a 113.3: la moción queda adoptada: se completa su votación y
reúne la mayoría. -/
def Reglas.adoptada (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion) (dia : Nat)
    (v : Votacion) : Bool :=
  r.votacionCompletada quorum t m dia v && r.mayoriaCensura.alcanzada v

/-- Art. 113.4: la moción queda rechazada: se completa su votación y no
reúne la mayoría. -/
def Reglas.rechazada (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion) (dia : Nat)
    (v : Votacion) : Bool :=
  r.votacionCompletada quorum t m dia v && !r.mayoriaCensura.alcanzada v

/-- Arts. 113.4 y 114.2: el trámite después de votar `m`. Adoptada, el
Gobierno ha dimitido y las demás mociones decaen. Rechazada, sale de las
pendientes y sus firmantes quedan vetados. Si la votación no se completa,
nada cambia.

INTERPRETACIÓN (art. 114.2): adoptada una moción, el Gobierno censurado ya
ha dimitido y su candidato está investido, de modo que las demás mociones
pendientes decaen sin votarse. Se rechaza seguir votándolas, que permitiría
investir a dos candidatos en un mismo trámite.

INTERPRETACIÓN (art. 113.4): "si la moción de censura no fuere aprobada por
el Congreso" presupone que el Congreso la votó: solo veta la moción rechazada
en una votación completada. Se rechaza vetar a los firmantes de una moción
retirada, decaída o votada sin quórum. -/
def Reglas.vota (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion) (dia : Nat)
    (v : Votacion) : Tramite :=
  if r.adoptada quorum t m dia v then { t with pendientes := [], adoptada := some m }
  else if r.rechazada quorum t m dia v then
    { t with
      pendientes := t.pendientes.erase m
      vetados := if r.vetoSignatarios then m.firmantes ++ t.vetados else t.vetados }
  else t

/-- Art. 115.2: hay una moción de censura en trámite: presentada y sin
votar. Es el hecho que recoge `EstadoPolitico.censuraEnTramite`. -/
def Tramite.enTramite (t : Tramite) : Bool := !t.pendientes.isEmpty

/-- Art. 114.2: candidato que la moción adoptada inviste. -/
def Reglas.investidoPorCensura (r : Reglas) (m : Mocion) : Option Nat :=
  if r.censuraInvisteCandidato then m.candidato else none

/-- Art. 114.2: adoptada la censura, dimisión ante el Rey, investidura del
candidato y nombramiento por el Rey. -/
def Reglas.efectoCensura (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) : Efecto :=
  if r.adoptada quorum t m dia v then
    ⟨r.censuraDimision, r.dimiteAnte r.censuraDimision, r.investidoPorCensura m,
      (r.investidoPorCensura m).map (fun _ => r.nombraPresidente), false⟩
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
decretar, la disolución de `a` en el estado `s`? Decide solo la disolución
por propuesta presidencial; la automática del art. 99.5 la decide
`Reglas.procedeDisolucion995`. -/
def Reglas.puedeProponerDisolucion (r : Reglas) (s : EstadoPolitico)
    (a : AmbitoDisolucion) : Bool :=
  r.ambitosDisolucion.contains a && !(r.vedaCensuraEnTramite && s.censuraEnTramite) &&
  r.plazoTranscurrido s && !r.vedaPorEstados s a

/-- Arts. 99.5, 115.3 y 116.5: ¿procede la disolución automática del
art. 99.5 (ambas Cámaras) en el estado `s`? Es la única función que lo
decide: el Título IV fija cuándo se cumplen los dos meses sin investidura y
consulta aquí si la disolución está vedada.

INTERPRETACIÓN (art. 115.2): el art. 115.2 veda "la propuesta de disolución"
y el art. 99.5 no requiere propuesta, de modo que una censura en trámite no
la impide. Se rechaza extender el art. 115.2 a una disolución que nadie
propone.

INTERPRETACIÓN (arts. 99.5 y 116.5): el art. 116.5 prohíbe "la disolución del
Congreso" sin distinguir su causa y prevalece sobre el art. 99.5: mientras
esté declarado un estado vedado la disolución automática no procede, y
procede cuando el estado termina. Se rechaza que el art. 99.5 prevalezca
sobre el art. 116.5, y se rechaza que la veda extinga la disolución en vez de
aplazarla. El orden de precedencia es: art. 116.5, después art. 99.5, y este
sobre el año del art. 115.3 (`salvedad995Nueva`). -/
def Reglas.procedeDisolucion995 (r : Reglas) (s : EstadoPolitico) : Bool :=
  (r.salvedad995Nueva || r.plazoTranscurrido s) && !r.vedaPorEstados s .cortesGenerales

/-- Una disolución del art. 115.1 tal como se tramita. -/
structure Disolucion where
  propone : Organo
  deliberadaEnConsejo : Bool
  /-- Quién asume la responsabilidad de la propuesta. -/
  responde : Organo
  decreta : Organo
  ambito : AmbitoDisolucion
  /-- Día de las elecciones que fija el decreto. -/
  fechaElecciones : Option Nat
  deriving Repr

/-- Art. 115.1: ¿responde este órgano de la propuesta de disolución?

INTERPRETACIÓN: "bajo su exclusiva responsabilidad" atribuye la
responsabilidad de la propuesta al Presidente solo, pese a la deliberación
del Consejo de Ministros: no es solidaria del Gobierno (art. 108). Se rechaza
leerlo como mera reiteración de que la propuesta es suya. -/
def Reglas.respondeDeDisolucion (r : Reglas) (o : Organo) : Bool :=
  o == r.responsableDisolucion

/-- Art. 115.1: la disolución es válida: la propone el Presidente previa
deliberación del Consejo de Ministros y bajo su responsabilidad, la decreta
el Rey, el decreto fija la fecha de las elecciones y no la impide ninguno de
los límites. -/
def Reglas.disolucionValida (r : Reglas) (s : EstadoPolitico) (d : Disolucion) : Bool :=
  d.propone == r.proponeDisolucion &&
  (!r.disolucionPreviaDeliberacion || d.deliberadaEnConsejo) &&
  r.respondeDeDisolucion d.responde &&
  d.decreta == r.decretaDisolucion &&
  (!r.decretoFijaElecciones || d.fechaElecciones.isSome) &&
  r.puedeProponerDisolucion s d.ambito

/-! ## Estados de alarma, excepción y sitio (art. 116) -/

/-- Arts. 116.2 a 116.4: régimen de cada estado. -/
def Reglas.regimen (r : Reglas) : EstadoExcepcional → Regimen
  | .alarma => r.alarma
  | .excepcion => r.excepcion
  | .sitio => r.sitio

/-- Art. 116.1: ¿puede esta clase de norma regular los estados? -/
def Reglas.regulaEstados (r : Reglas) (n : Norma) : Bool := n == r.normaEstados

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

/-- Art. 116.5, párrafo segundo: órgano que actúa donde el régimen nombra a
`o`. Al Congreso lo sustituye quien ejerce sus competencias; los demás
órganos actúan por sí. -/
def Reglas.actor (r : Reglas) (sit : SituacionCongreso) (o : Organo) : Organo :=
  if o == .congreso then r.ejerceCompetenciasCongreso sit else o

/-- Un acuerdo del Congreso, o de quien ejerce sus competencias, sobre un
estado: la autorización de la excepción o de una prórroga, o la declaración
del sitio. -/
structure Acuerdo where
  /-- Órgano que lo adopta. -/
  organo : Organo
  votacion : Votacion
  /-- Duración en días que el acuerdo determina o autoriza. -/
  duracion : Nat
  /-- Extremos que el acuerdo determina expresamente. -/
  determina : List Contenido
  deriving Repr

/-- Arts. 116.2 a 116.5 y 79.1: hay acuerdo, lo adopta el órgano que ejerce
las competencias del Congreso en la situación `sit`, la votación es coherente
y con quórum y alcanza la mayoría `m`.

INTERPRETACIÓN (art. 116.5): cuando la Diputación Permanente asume las
competencias del Congreso, la mayoría y el quórum se cuentan sobre sus
propios miembros. Se rechaza que la mayoría absoluta "del Congreso" del
art. 116.4 impida a la Diputación Permanente declarar el estado de sitio,
porque el texto le hace asumir "las competencias del Congreso" sin
excepción. -/
def Reglas.acuerdoAlcanza (r : Reglas) (quorum : Nat × Nat) (sit : SituacionCongreso)
    (m : Mayoria) : Option Acuerdo → Bool
  | none => false
  | some a => a.organo == r.ejerceCompetenciasCongreso sit && a.votacion.valida quorum &&
      m.alcanzada a.votacion

/-- Arts. 116.3 y 116.4: el acuerdo determina los extremos que el régimen le
exige y, si entre ellos está la duración, cubre la de la declaración o
prórroga. -/
def Regimen.acuerdoCubre (g : Regimen) (duracion : Nat) : Option Acuerdo → Bool
  | none => false
  | some a => g.contenidoAcuerdo.all (fun c => a.determina.contains c) &&
      (!g.contenidoAcuerdo.contains .duracion || decide (duracion ≤ a.duracion))

/-- Arts. 116.2 a 116.4: requisitos que comparten la declaración y la
prórroga sujeta a "los mismos requisitos": órgano, forma, propuesta, acuerdo
del Congreso con su contenido y contenido del acto. -/
def Reglas.requisitosComunes (r : Reglas) (quorum : Nat × Nat) (sit : SituacionCongreso)
    (g : Regimen) (actua : Organo) (porDecretoEnConsejo : Bool) (propone : Option Organo)
    (acuerdo : Option Acuerdo) (duracion : Nat) (determina : List Contenido) : Bool :=
  actua == r.actor sit g.declara &&
  (!g.porDecretoEnConsejo || porDecretoEnConsejo) &&
  (match g.propuestaExclusiva with
    | none => true
    | some o => propone == some o) &&
  (!g.congresoPrevio ||
    (r.acuerdoAlcanza quorum sit g.mayoria acuerdo && g.acuerdoCubre duracion acuerdo)) &&
  g.contenido.all (fun c => determina.contains c)

/-- Arts. 116.2 y 116.3: la duración cabe en el plazo máximo del régimen. -/
def Regimen.dentroDelPlazo (g : Regimen) (duracion : Nat) : Bool :=
  match g.plazoMaximo with
  | none => true
  | some p => decide (duracion ≤ diasDe p)

/-- La declaración o proclamación de un estado tal como se produce. -/
structure Declaracion where
  estado : EstadoExcepcional
  /-- Situación del Congreso cuando se declara (art. 116.5). -/
  situacion : SituacionCongreso
  declara : Organo
  /-- Por decreto acordado en Consejo de Ministros. -/
  porDecretoEnConsejo : Bool
  propone : Option Organo
  /-- Acuerdo previo del Congreso o de quien ejerce sus competencias:
  autorización (excepción) o declaración misma (sitio). -/
  acuerdo : Option Acuerdo
  /-- Órgano al que se da cuenta, reunido inmediatamente al efecto. -/
  daCuentaA : Option Organo
  /-- Duración en días. -/
  duracion : Nat
  /-- Extremos que la declaración determina expresamente. -/
  determina : List Contenido
  deriving Repr

/-- Arts. 116.2 a 116.5: la declaración cumple el régimen de su estado: plazo
máximo, dación de cuenta y los requisitos comunes de órgano, forma,
propuesta, acuerdo del Congreso y contenido. Donde el régimen nombra al
Congreso actúa quien ejerce sus competencias en la situación de la
declaración. `quorum` es la fracción del art. 79.1. -/
def Reglas.declaracionValida (r : Reglas) (quorum : Nat × Nat) (d : Declaracion) : Bool :=
  (r.regimen d.estado).dentroDelPlazo d.duracion &&
  (!(r.regimen d.estado).daCuentaCongreso ||
    d.daCuentaA == some (r.ejerceCompetenciasCongreso d.situacion)) &&
  r.requisitosComunes quorum d.situacion (r.regimen d.estado) d.declara
    d.porDecretoEnConsejo d.propone d.acuerdo d.duracion d.determina

/-- Una prórroga. -/
structure Prorroga where
  /-- Situación del Congreso cuando se prorroga (art. 116.5). -/
  situacion : SituacionCongreso
  /-- Órgano que la acuerda. -/
  acuerda : Organo
  porDecretoEnConsejo : Bool
  propone : Option Organo
  /-- Acuerdo del Congreso, o de quien ejerce sus competencias, que la
  autoriza o la adopta. -/
  acuerdo : Option Acuerdo
  /-- Días que añade. -/
  duracion : Nat
  determina : List Contenido
  deriving Repr

/-- Arts. 116.2 a 116.5: la prórroga del estado `e`, habiendo ya `previas`
prórrogas, es válida: caben más prórrogas, no excede la duración máxima, la
acuerda el órgano que declara, el Congreso (o quien ejerce sus competencias)
la vota con quórum y mayoría y, si el régimen lo dispone, cumple los mismos
requisitos que la declaración.

INTERPRETACIÓN (art. 116.2): la prórroga la acuerda el mismo órgano que
declara el estado. Se rechaza que la autorización del Congreso prorrogue por
sí sola la alarma: el texto la llama "autorización". -/
def Reglas.prorrogaValida (r : Reglas) (quorum : Nat × Nat) (e : EstadoExcepcional)
    (previas : Nat) (p : Prorroga) : Bool :=
  (match (r.regimen e).maxProrrogas with
    | none => true
    | some k => decide (previas < k)) &&
  (match (r.regimen e).prorrogaMaxima with
    | none => true
    | some q => decide (p.duracion ≤ diasDe q)) &&
  p.acuerda == r.actor p.situacion (r.regimen e).declara &&
  (!(r.regimen e).prorrogaConCongreso ||
    r.acuerdoAlcanza quorum p.situacion (r.regimen e).mayoria p.acuerdo) &&
  (!(r.regimen e).prorrogaMismosRequisitos ||
    r.requisitosComunes quorum p.situacion (r.regimen e) p.acuerda p.porDecretoEnConsejo
      p.propone p.acuerdo p.duracion p.determina)

/-- Las prórrogas sucesivas son válidas, contando las `previas`. -/
def Reglas.prorrogasValidas (r : Reglas) (quorum : Nat × Nat) (e : EstadoExcepcional) :
    Nat → List Prorroga → Bool
  | _, [] => true
  | previas, p :: ps =>
    r.prorrogaValida quorum e previas p && prorrogasValidas r quorum e (previas + 1) ps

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
def Reglas.vigenciaValida (r : Reglas) (quorum : Nat × Nat) (t : Vigencia) : Bool :=
  r.declaracionValida quorum t.declaracion &&
  r.prorrogasValidas quorum t.declaracion.estado 0 t.prorrogas

/-- Art. 116.5: ¿está convocado el Congreso en funciones? Lo está si hay
período de sesiones o si, declarado algún estado, opera la convocatoria
automática. Un Congreso disuelto o con el mandato expirado no se convoca: lo
sustituye el órgano de `Reglas.organoQueActua`.

INTERPRETACIÓN: "quedando automáticamente convocadas las Cámaras" se aplica a
las Cámaras que existen; la disuelta no revive, y el párrafo segundo da la
regla para ese caso. Se rechaza que la declaración de un estado reúna de
nuevo al Congreso disuelto. Del Senado disuelto el art. 116.5 no dice nada y
no se modela: el art. 116 no le atribuye competencias sobre los estados. -/
def Reglas.camarasConvocadas (r : Reglas) (sit : SituacionCongreso)
    (enPeriodoDeSesiones : Bool) (declarados : List EstadoExcepcional) : Bool :=
  sit == .enFunciones &&
  (enPeriodoDeSesiones || (r.convocatoriaAutomatica && !declarados.isEmpty))

/-- Art. 116.5: órgano que puede ejercer en este momento las competencias del
Congreso sobre los estados: el Congreso si está en funciones y convocado,
quien lo suple si está disuelto o con el mandato expirado, y ninguno si el
Congreso en funciones no está convocado. -/
def Reglas.organoQueActua (r : Reglas) (sit : SituacionCongreso)
    (enPeriodoDeSesiones : Bool) (declarados : List EstadoExcepcional) : Option Organo :=
  match sit with
  | .enFunciones =>
    if r.camarasConvocadas sit enPeriodoDeSesiones declarados then some .congreso else none
  | .disuelto | .mandatoExpirado => some (r.ejerceCompetenciasCongreso sit)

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
theorem confianza_otorgada_continua (r : Reglas) (quorum : Nat × Nat) (c : CuestionConfianza)
    (v : Votacion) (h : r.confianzaOtorgada quorum c v = true) :
    r.efectoConfianza quorum c v = .continua := by
  simp only [Reglas.confianzaOtorgada, Bool.and_eq_true] at h
  simp [Reglas.efectoConfianza, h.1.1, h.1.2, h.2]

/-- Sin quórum no hay confianza otorgada ni negada, con cualesquiera reglas
(art. 79.1). -/
theorem confianza_sin_quorum (r : Reglas) (quorum : Nat × Nat) (c : CuestionConfianza)
    (v : Votacion) (h : v.valida quorum = false) :
    r.confianzaOtorgada quorum c v = false ∧ r.efectoConfianza quorum c v = .continua := by
  simp [Reglas.confianzaOtorgada, Reglas.efectoConfianza, h]

/-- Negada la confianza a una cuestión bien planteada, en votación con
quórum, el Gobierno dimite ante el Rey y se abre el art. 99 (art. 114.1). -/
theorem confianza_negada (quorum : Nat × Nat) (c : CuestionConfianza) (v : Votacion)
    (hc : vigente.confianzaAdmisible c = true) (hq : v.valida quorum = true)
    (hv : v.aFavor ≤ v.enContra) :
    vigente.efectoConfianza quorum c v = ⟨true, some .rey, none, none, true⟩ := by
  have : vigente.mayoriaConfianza.alcanzada v = false := by
    show Mayoria.simple.alcanzada v = false
    simp [Mayoria.alcanzada]; omega
  unfold Reglas.efectoConfianza
  rw [hc, hq, this]
  rfl

/-- La dimisión por confianza negada se presenta ante el órgano que fijan las
reglas: cambiar `dimisionAnte` cambia el efecto (art. 114.1). -/
theorem confianza_negada_dimite_ante (r : Reglas) (quorum : Nat × Nat) (c : CuestionConfianza)
    (v : Votacion) (hd : (r.efectoConfianza quorum c v).dimision = true) :
    (r.efectoConfianza quorum c v).dimisionAnte = some r.dimisionAnte := by
  unfold Reglas.efectoConfianza at hd ⊢
  split
  · simp_all [Reglas.dimiteAnte]
  · simp_all [Efecto.continua]

/-- La confianza se otorga con más síes que noes aunque no lleguen a la
mayoría absoluta: 170 a favor, 160 en contra y 20 abstenciones en un Congreso
de 350 (art. 112). Con un solo Diputado presente no se otorga ni se niega
(art. 79.1). -/
example : vigente.confianzaOtorgada (1, 2)
      ⟨.presidenteGobierno, true, .congreso, .programa⟩ ⟨350, 350, 170, 160⟩ = true ∧
    Mayoria.absoluta.alcanzada ⟨350, 350, 170, 160⟩ = false ∧
    vigente.confianzaOtorgada (1, 2)
      ⟨.presidenteGobierno, true, .congreso, .programa⟩ ⟨350, 1, 1, 0⟩ = false ∧
    vigente.efectoConfianza (1, 2)
      ⟨.presidenteGobierno, true, .congreso, .programa⟩ ⟨350, 1, 0, 1⟩ = .continua := by
  decide

/-- No cabe cuestión de confianza sin deliberación del Consejo de Ministros,
ni sobre un objeto distinto del programa o la política general, ni ante el
Senado (art. 112). -/
example :
    vigente.confianzaAdmisible ⟨.presidenteGobierno, false, .congreso, .programa⟩ = false ∧
    vigente.confianzaAdmisible ⟨.presidenteGobierno, true, .congreso, .otro⟩ = false ∧
    vigente.confianzaAdmisible ⟨.presidenteGobierno, true, .senado, .programa⟩ = false ∧
    vigente.confianzaAdmisible ⟨.gobierno, true, .congreso, .programa⟩ = false := by decide

/-- Censura constructiva (arts. 113.2 y 114.2): con reglas que exijan
candidato y lo invistan, toda moción adoptada deja un candidato investido y
un órgano que lo nombra. -/
theorem censura_deja_presidente (r : Reglas) (hc : r.censuraExigeCandidato = true)
    (hi : r.censuraInvisteCandidato = true) (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) (h : r.adoptada quorum t m dia v = true) :
    ∃ c, m.candidato = some c ∧ (r.efectoCensura quorum t m dia v).investido = some c ∧
      (r.efectoCensura quorum t m dia v).nombra = some r.nombraPresidente := by
  have h' := h
  simp only [Reglas.adoptada, Reglas.votacionCompletada, Reglas.requisitos, Bool.and_eq_true,
    hc, Bool.not_true, Bool.false_or] at h'
  cases hm : m.candidato with
  | none => simp [hm] at h'
  | some c =>
    exact ⟨c, rfl, by simp [Reglas.efectoCensura, Reglas.investidoPorCensura, h, hi, hm]⟩

/-- En el texto vigente, adoptada la moción, el Gobierno dimite ante el Rey,
el candidato queda investido y el Rey lo nombra (art. 114.2). -/
theorem censura_vigente_deja_presidente (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) (h : vigente.adoptada quorum t m dia v = true) :
    ∃ c, vigente.efectoCensura quorum t m dia v = ⟨true, some .rey, some c, some .rey, false⟩ := by
  obtain ⟨c, hm, _⟩ := censura_deja_presidente vigente rfl rfl quorum t m dia v h
  refine ⟨c, ?_⟩
  unfold Reglas.efectoCensura
  rw [h]
  simp [Reglas.investidoPorCensura, Reglas.dimiteAnte, hm, vigente]

/-- La moción solo se adopta ante el órgano que fijan las reglas: cambiar
`censuraAnte` cambia el resultado (art. 113.1). -/
theorem censura_solo_ante_su_organo (r : Reglas) (quorum : Nat × Nat) (t : Tramite)
    (m : Mocion) (dia : Nat) (v : Votacion) (h : r.adoptada quorum t m dia v = true) :
    m.ante = r.censuraAnte := by
  simp only [Reglas.adoptada, Reglas.votacionCompletada, Reglas.requisitos,
    Bool.and_eq_true] at h
  simpa using h.1.1.1.1.2.1.1.1

/-- Con el texto vigente, el efecto de una votación de confianza o de censura
nunca es una dimisión sin sucesión prevista: o hay candidato investido y
órgano que lo nombra, o se abre la designación del art. 99 (art. 114). El
teorema no afirma que esa designación culmine ni que el Gobierno siga en
funciones entretanto: la continuidad del Gobierno cesante es del art. 101.2
(Título IV). -/
theorem sin_vacio_de_poder (quorum : Nat × Nat) (c : CuestionConfianza) (t : Tramite)
    (m : Mocion) (dia : Nat) (v : Votacion) :
    (vigente.efectoConfianza quorum c v).sinVacio = true ∧
    (vigente.efectoCensura quorum t m dia v).sinVacio = true := by
  refine ⟨?_, ?_⟩
  · simp only [Reglas.efectoConfianza]
    split <;> decide
  · cases h : vigente.adoptada quorum t m dia v with
    | false => simp [Reglas.efectoCensura, h, Efecto.continua, Efecto.sinVacio]
    | true =>
      obtain ⟨c, hc⟩ := censura_vigente_deja_presidente quorum t m dia v h
      simp [hc, Efecto.sinVacio]

/-- Una moción no adoptada no produce efecto alguno, con cualesquiera
reglas. -/
theorem censura_fallida_continua (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) (h : r.adoptada quorum t m dia v = false) :
    r.efectoCensura quorum t m dia v = .continua := by
  simp [Reglas.efectoCensura, h]

/-- Sin candidato no hay moción admisible (art. 113.2). -/
theorem sin_candidato_inadmisible (r : Reglas) (hc : r.censuraExigeCandidato = true)
    (diputados : Nat) (vetados : List Nat) (m : Mocion) (hm : m.candidato = none) :
    r.admisible diputados vetados m = false := by
  simp [Reglas.admisible, Reglas.requisitos, hc, hm]

/-- Adoptada una moción, el trámite queda cerrado: ninguna votación posterior
se completa y nada cambia, con cualesquiera reglas (art. 114.2). -/
theorem tras_adopcion_nada_se_vota (r : Reglas) (quorum : Nat × Nat) (t : Tramite)
    (ht : t.adoptada.isSome = true) (m : Mocion) (dia : Nat) (v : Votacion) :
    r.adoptada quorum t m dia v = false ∧ r.vota quorum t m dia v = t := by
  have hn : t.adoptada.isNone = false := by
    cases ha : t.adoptada with
    | none => simp [ha] at ht
    | some _ => rfl
  have hc : r.votacionCompletada quorum t m dia v = false := by
    simp [Reglas.votacionCompletada, hn]
  simp [Reglas.adoptada, Reglas.rechazada, Reglas.vota, hc]

/-- Exclusividad dentro del procedimiento: adoptada una moción, las demás
decaen y ninguna otra puede adoptarse en el mismo trámite, con cualesquiera
reglas. Nunca resultan dos candidatos investidos (arts. 113.1 y 114.2). -/
theorem censura_unica (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion) (dia : Nat)
    (v : Votacion) (h : r.adoptada quorum t m dia v = true) (m' : Mocion) (dia' : Nat)
    (v' : Votacion) :
    (r.vota quorum t m dia v).adoptada = some m ∧
    (r.vota quorum t m dia v).enTramite = false ∧
    r.adoptada quorum (r.vota quorum t m dia v) m' dia' v' = false := by
  have hv : r.vota quorum t m dia v = { t with pendientes := [], adoptada := some m } := by
    simp [Reglas.vota, h]
  refine ⟨by rw [hv], by rw [hv]; rfl, ?_⟩
  exact (tras_adopcion_nada_se_vota r quorum _ (by rw [hv]; rfl) m' dia' v').1

/-- Lema aritmético: si la censura exige mayoría absoluta, dos votaciones del
mismo Congreso cuyos síes suman como mucho sus miembros no la alcanzan las
dos. No dice nada de votaciones sucesivas en las que un Diputado vota a favor
de dos mociones; la exclusividad dentro del procedimiento es
`censura_unica`. -/
theorem absolutas_con_votos_distintos (r : Reglas) (hr : r.mayoriaCensura = .absoluta)
    (v1 v2 : Votacion) (hm : v2.miembros = v1.miembros)
    (hd : v1.aFavor + v2.aFavor ≤ v1.miembros)
    (h1 : r.mayoriaCensura.alcanzada v1 = true) : r.mayoriaCensura.alcanzada v2 = false := by
  rw [hr] at h1 ⊢
  simp [Mayoria.alcanzada] at h1 ⊢
  omega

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
theorem no_adoptada_antes_de_plazo (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) (h : dia < m.dia + diasDe r.enfriamientoCensura) :
    r.adoptada quorum t m dia v = false := by
  have : r.votable m dia = false := by
    simp [Reglas.votable]; omega
  simp [Reglas.adoptada, Reglas.votacionCompletada, this]

/-- Una alternativa presentada en plazo nunca es votable antes que la
original (art. 113.3). -/
theorem alternativa_no_antes (r : Reglas) (original alternativa : Mocion) (dia : Nat)
    (ha : r.alternativaEnPlazo original alternativa = true)
    (hv : r.votable alternativa dia = true) : r.votable original dia = true := by
  simp [Reglas.alternativaEnPlazo, Reglas.votable] at *
  omega

/-- Una alternativa solo se presenta en la ventana de la original, mientras
esta sigue pendiente y ante el mismo órgano (art. 113.3). -/
theorem alternativa_ligada_a_la_original (r : Reglas) (t t' : Tramite) (a : Mocion)
    (h : r.presentaAlternativa t a = some t') :
    r.alternativaEnPlazo t.original a = true ∧ t.original ∈ t.pendientes ∧
    a.ante = t.original.ante ∧ r.admisible t.diputados t.vetados a = true := by
  unfold Reglas.presentaAlternativa at h
  split at h
  · rename_i hp
    simp only [Reglas.alternativaPresentable, Bool.and_eq_true] at hp
    exact ⟨hp.2, by simpa using hp.1.1.1.1.2, by simpa using hp.1.1.2, hp.1.2⟩
  · cases h

/-- Presentada el día 10, la moción se vota desde el 15; las alternativas
caben hasta el 12 (art. 113.3). -/
example : vigente.votable ⟨.congreso, [], none, 10⟩ 14 = false ∧
    vigente.votable ⟨.congreso, [], none, 10⟩ 15 = true ∧
    vigente.alternativaEnPlazo ⟨.congreso, [], none, 10⟩ ⟨.congreso, [], none, 12⟩ = true ∧
    vigente.alternativaEnPlazo ⟨.congreso, [], none, 10⟩ ⟨.congreso, [], none, 13⟩ = false ∧
    vigente.alternativaEnPlazo ⟨.congreso, [], none, 10⟩ ⟨.congreso, [], none, 9⟩ = false := by
  decide

/-- Rechazada una moción en votación, ninguna otra que firme uno de sus
signatarios puede presentarse mientras dure el registro del período de
sesiones (art. 113.4). -/
theorem signatario_vetado (r : Reglas) (hv : r.vetoSignatarios = true) (quorum : Nat × Nat)
    (t : Tramite) (m m' : Mocion) (dia : Nat) (v : Votacion)
    (hr : r.rechazada quorum t m dia v = true) (d : Nat) (hd : d ∈ m.firmantes)
    (hd' : d ∈ m'.firmantes) (diputados : Nat) :
    r.admisible diputados (r.vota quorum t m dia v).vetados m' = false := by
  have hr' := hr
  simp only [Reglas.rechazada, Bool.and_eq_true, Bool.not_eq_true'] at hr'
  have ha : r.adoptada quorum t m dia v = false := by
    simp [Reglas.adoptada, hr'.2]
  have h1 : d ∈ (r.vota quorum t m dia v).vetados := by
    simp [Reglas.vota, ha, hr, hv, hd]
  have h2 : m'.firmantes.all (fun x => !(r.vota quorum t m dia v).vetados.contains x) = false := by
    apply Bool.eq_false_iff.mpr
    intro hall
    have := List.all_eq_true.mp hall d hd'
    simp at this
    exact this h1
  simp only [Reglas.admisible, Reglas.sinVeto, h2, hv]
  simp

/-- El veto solo nace de una moción rechazada en votación: si la votación no
se completa (sin quórum, antes de plazo, moción no pendiente), el trámite no
cambia (art. 113.4). -/
theorem sin_votacion_no_hay_veto (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) (h : r.votacionCompletada quorum t m dia v = false) :
    r.vota quorum t m dia v = t := by
  simp [Reglas.vota, Reglas.adoptada, Reglas.rechazada, h]

/-- La moción adoptada no veta a nadie (art. 113.4). -/
theorem aprobada_no_veta (r : Reglas) (quorum : Nat × Nat) (t : Tramite) (m : Mocion)
    (dia : Nat) (v : Votacion) (h : r.adoptada quorum t m dia v = true) :
    (r.vota quorum t m dia v).vetados = t.vetados := by
  simp [Reglas.vota, h]

/-- Un trámite completo en un Congreso de 350. La moción original (día 10) y
una alternativa con los mismos 35 firmantes (día 12) quedan pendientes. El
día 15 la original se rechaza y sus firmantes quedan vetados: no pueden
presentar otra en el período, y sí en el siguiente. La alternativa,
presentada antes del rechazo, sigue siendo votable y se adopta el día 17.
Una votación sin quórum o de una moción no presentada no cambia nada. -/
example :
    let m : Mocion := ⟨.congreso, List.range 35, some 0, 10⟩
    let a : Mocion := ⟨.congreso, List.range 35, some 1, 12⟩
    let n : Mocion := ⟨.congreso, List.range 35, some 2, 16⟩
    let t1 : Tramite := ⟨350, m, [m, a], none, []⟩
    let t2 := vigente.vota (1, 2) t1 m 15 ⟨350, 350, 170, 180⟩
    let t3 := vigente.vota (1, 2) t2 a 17 ⟨350, 350, 176, 174⟩
    (vigente.abre 350 registroNuevoPeriodo m).bind (vigente.presentaAlternativa · a) = some t1 ∧
    vigente.presentaAlternativa t1 ⟨.congreso, List.range 35, some 3, 13⟩ = none ∧
    vigente.vota (1, 2) t1 m 15 ⟨350, 170, 170, 0⟩ = t1 ∧
    vigente.vota (1, 2) t1 n 21 ⟨350, 350, 176, 174⟩ = t1 ∧
    vigente.rechazada (1, 2) t1 m 15 ⟨350, 350, 170, 180⟩ = true ∧
    t2 = ⟨350, m, [a], none, List.range 35⟩ ∧
    vigente.admisible 350 t2.vetados n = false ∧
    vigente.admisible 350 registroNuevoPeriodo n = true ∧
    vigente.admisible 350 t2.vetados
      ⟨.congreso, (List.range 35).map (· + 100), some 2, 16⟩ = true ∧
    vigente.adoptada (1, 2) t2 a 17 ⟨350, 350, 176, 174⟩ = true ∧
    t3.adoptada = some a ∧ t3.enTramite = false := by decide

/-- Una moción dirigida al Senado no es admisible (art. 113.1). -/
example : vigente.admisible 350 [] ⟨.senado, List.range 35, some 0, 1⟩ = false ∧
    vigente.admisible 350 [] ⟨.congreso, List.range 35, some 0, 1⟩ = true := by decide

/-! ## Consecuencias: disolución -/

/-- Con un estado vedado declarado, el Presidente no puede proponer la
disolución del Congreso ni de las Cortes, con cualesquiera reglas
(art. 116.5). -/
theorem sin_disolucion_en_estado (r : Reglas) (s : EstadoPolitico) (e : EstadoExcepcional)
    (hv : r.vedaDisolucionEnEstados.contains e = true) (hs : e ∈ s.estadosDeclarados)
    (a : AmbitoDisolucion) (ha : a.afectaCongreso = true) :
    r.puedeProponerDisolucion s a = false := by
  have : r.vedaPorEstados s a = true := by
    simp only [Reglas.vedaPorEstados, ha, Bool.true_and, List.any_eq_true]
    exact ⟨e, hs, hv⟩
  simp [Reglas.puedeProponerDisolucion, this]

/-- Durante cualquiera de los tres estados, el texto vigente no permite
proponer la disolución del Congreso, ni solo ni con el Senado (art. 116.5). -/
theorem congreso_indisoluble_en_estado (s : EstadoPolitico) (e : EstadoExcepcional)
    (hs : e ∈ s.estadosDeclarados) :
    vigente.puedeProponerDisolucion s .congreso = false ∧
    vigente.puedeProponerDisolucion s .cortesGenerales = false :=
  have hv : vigente.vedaDisolucionEnEstados.contains e = true := by cases e <;> decide
  ⟨sin_disolucion_en_estado vigente s e hv hs _ rfl,
   sin_disolucion_en_estado vigente s e hv hs _ rfl⟩

/-- Tampoco procede entonces la disolución automática del art. 99.5: el
art. 116.5 prevalece. -/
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
example : vigente.puedeProponerDisolucion ⟨false, none, [.alarma]⟩ .senado = true := by decide

/-- Con una moción de censura en trámite el Presidente no puede proponer
disolución alguna (art. 115.2): no puede eludir la censura disolviendo. El
teorema se refiere solo a la propuesta presidencial; la disolución automática
del art. 99.5 no la impide la censura (`disolucion995_no_espera`). -/
theorem sin_propuesta_de_disolucion_con_censura (r : Reglas)
    (hv : r.vedaCensuraEnTramite = true) (s : EstadoPolitico)
    (hs : s.censuraEnTramite = true) (a : AmbitoDisolucion) :
    r.puedeProponerDisolucion s a = false := by
  simp [Reglas.puedeProponerDisolucion, hv, hs]

/-- Antes del año no cabe nueva disolución por el art. 115, cualquiera que
fuese la causa de la anterior (art. 115.3, lectura literal). La cifra de 365
días depende del cómputo de `diasDe` (año de 365 días). -/
theorem sin_disolucion_antes_del_anio (s : EstadoPolitico) (d : DisolucionPrevia)
    (hs : s.ultimaDisolucion = some d) (hd : d.dias < 365) (a : AmbitoDisolucion) :
    vigente.puedeProponerDisolucion s a = false := by
  have : vigente.plazoTranscurrido s = false := by
    simp [Reglas.plazoTranscurrido, hs, vigente, diasDe]; omega
  simp [Reglas.puedeProponerDisolucion, this]

/-- La disolución del art. 99.5 sí procede antes del año, y aun con una
censura en trámite, si no hay estados declarados (art. 115.3). -/
theorem disolucion995_no_espera (s : EstadoPolitico) (hs : s.estadosDeclarados = []) :
    vigente.procedeDisolucion995 s = true := by
  simp [Reglas.procedeDisolucion995, Reglas.vedaPorEstados, hs, vigente]

/-- Con censura en trámite y a diez días de la disolución anterior, el
Presidente no puede proponer la disolución y la del art. 99.5 sí procede
(arts. 115.2 y 115.3). -/
example : vigente.puedeProponerDisolucion ⟨true, some ⟨10, false⟩, []⟩ .cortesGenerales = false ∧
    vigente.procedeDisolucion995 ⟨true, some ⟨10, false⟩, []⟩ = true := by decide

/-- Pasado el año, sin censura en trámite y sin estados declarados, cabe
proponer la disolución de cualquiera de los tres ámbitos (art. 115). La cifra
de 365 días depende del cómputo de `diasDe` (año de 365 días). -/
theorem disolucion_libre (d : DisolucionPrevia) (hd : 365 ≤ d.dias) (a : AmbitoDisolucion) :
    vigente.puedeProponerDisolucion ⟨false, some d, []⟩ a = true := by
  have : vigente.plazoTranscurrido ⟨false, some d, []⟩ = true := by
    simp [Reglas.plazoTranscurrido, vigente, diasDe]; omega
  cases a <;> (unfold Reglas.puedeProponerDisolucion; rw [this]; rfl)

/-- De la propuesta de disolución responde solo el Presidente del Gobierno,
no el Gobierno ni el Consejo de Ministros que delibera (art. 115.1). -/
theorem responsabilidad_exclusiva_del_presidente (o : Organo) :
    vigente.respondeDeDisolucion o = true ↔ o = .presidenteGobierno := by
  cases o <;> decide

/-- El decreto sin fecha de elecciones, o no decretado por el Rey, o no
propuesto por el Presidente, o sin deliberación, o de cuya propuesta responde
el Gobierno entero, no es una disolución válida (art. 115.1). -/
example :
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.presidenteGobierno, true, .presidenteGobierno, .rey, .cortesGenerales, some 54⟩ = true ∧
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.presidenteGobierno, true, .presidenteGobierno, .rey, .cortesGenerales, none⟩ = false ∧
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.consejoMinistros, true, .presidenteGobierno, .rey, .cortesGenerales, some 54⟩ = false ∧
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.presidenteGobierno, false, .presidenteGobierno, .rey, .senado, some 54⟩ = false ∧
    vigente.disolucionValida ⟨false, none, []⟩
      ⟨.presidenteGobierno, true, .gobierno, .rey, .cortesGenerales, some 54⟩ = false := by
  decide

/-! ## Consecuencias: estados del art. 116 -/

/-- Si el régimen limita el número y la duración de las prórrogas, las
prórrogas válidas que quedan suman como mucho ese número por esa duración. -/
theorem suma_prorrogas_le (r : Reglas) (quorum : Nat × Nat) (e : EstadoExcepcional) (k : Nat)
    (q : Plazo) (hk : (r.regimen e).maxProrrogas = some k)
    (hq : (r.regimen e).prorrogaMaxima = some q)
    (ps : List Prorroga) (n : Nat) (h : r.prorrogasValidas quorum e n ps = true) :
    sumaDuraciones ps ≤ (k - n) * diasDe q := by
  induction ps generalizing n with
  | nil => simp [sumaDuraciones]
  | cons p ps ih =>
    simp only [Reglas.prorrogasValidas, Bool.and_eq_true] at h
    have hi := ih (n + 1) h.2
    have hp := h.1
    simp only [Reglas.prorrogaValida, hk, hq, Bool.and_eq_true, decide_eq_true_eq] at hp
    have hn : n < k := hp.1.1.1.1
    have hdur : p.duracion ≤ diasDe q := hp.1.1.1.2
    have hkn : k - n = (k - (n + 1)) + 1 := by omega
    rw [hkn, Nat.succ_mul]
    simp only [sumaDuraciones]
    omega

/-- La declaración válida no excede el plazo máximo de su régimen. -/
theorem declaracion_dentro_del_plazo (r : Reglas) (quorum : Nat × Nat) (d : Declaracion)
    (p : Plazo) (hp : (r.regimen d.estado).plazoMaximo = some p)
    (h : r.declaracionValida quorum d = true) : d.duracion ≤ diasDe p := by
  simp only [Reglas.declaracionValida, Bool.and_eq_true] at h
  have := h.1.1
  simpa [Regimen.dentroDelPlazo, hp] using this

/-- Cota general de duración: un estado con plazo máximo `p`, a lo sumo `k`
prórrogas y cada una de a lo sumo `q`, no dura más de `p + k·q`. -/
theorem duracion_acotada (r : Reglas) (quorum : Nat × Nat) (t : Vigencia) (p q : Plazo)
    (k : Nat)
    (hp : (r.regimen t.declaracion.estado).plazoMaximo = some p)
    (hk : (r.regimen t.declaracion.estado).maxProrrogas = some k)
    (hq : (r.regimen t.declaracion.estado).prorrogaMaxima = some q)
    (h : r.vigenciaValida quorum t = true) :
    t.duracionTotal ≤ diasDe p + k * diasDe q := by
  simp only [Reglas.vigenciaValida, Bool.and_eq_true] at h
  have hs := suma_prorrogas_le r quorum _ k q hk hq t.prorrogas 0 h.2
  have := declaracion_dentro_del_plazo r quorum _ p hp h.1
  simp only [Vigencia.duracionTotal]
  simp only [Nat.sub_zero] at hs
  omega

/-- El estado de excepción no dura más de sesenta días: treinta y una sola
prórroga de otros treinta (art. 116.3, lectura literal). -/
theorem excepcion_maximo_sesenta (quorum : Nat × Nat) (t : Vigencia)
    (he : t.declaracion.estado = .excepcion)
    (h : vigente.vigenciaValida quorum t = true) : t.duracionTotal ≤ 60 := by
  have := duracion_acotada vigente quorum t (dias 30) (dias 30) 1
    (by rw [he]; rfl) (by rw [he]; rfl) (by rw [he]; rfl) h
  simpa [diasDe] using this

/-- No cabe segunda prórroga del estado de excepción (art. 116.3). -/
theorem excepcion_una_prorroga (quorum : Nat × Nat) (t : Vigencia)
    (he : t.declaracion.estado = .excepcion)
    (h : vigente.vigenciaValida quorum t = true) : t.prorrogas.length ≤ 1 := by
  simp only [Reglas.vigenciaValida, Bool.and_eq_true, he] at h
  have h2 := h.2
  match hps : t.prorrogas with
  | [] => simp
  | [_] => simp
  | a :: b :: ps =>
    rw [hps] at h2
    simp [Reglas.prorrogasValidas, Reglas.prorrogaValida, Reglas.regimen, vigente] at h2

/-- Si la prórroga exige al Congreso y ni este ni quien lo suple ha adoptado
ningún acuerdo, el estado no pasa de su plazo máximo, con cualesquiera
reglas. -/
theorem sin_congreso_no_pasa_del_plazo (r : Reglas) (quorum : Nat × Nat) (t : Vigencia)
    (p : Plazo)
    (hc : (r.regimen t.declaracion.estado).prorrogaConCongreso = true)
    (hp : (r.regimen t.declaracion.estado).plazoMaximo = some p)
    (h : r.vigenciaValida quorum t = true) (hn : ∀ x ∈ t.prorrogas, x.acuerdo = none) :
    t.duracionTotal ≤ diasDe p := by
  simp only [Reglas.vigenciaValida, Bool.and_eq_true] at h
  have hdur := declaracion_dentro_del_plazo r quorum _ p hp h.1
  have h2 := h.2
  match hps : t.prorrogas with
  | [] => simp [Vigencia.duracionTotal, hps, sumaDuraciones]; exact hdur
  | x :: xs =>
    rw [hps] at h2
    have hx : x.acuerdo = none := hn x (by simp [hps])
    simp [Reglas.prorrogasValidas, Reglas.prorrogaValida, hc, hx, Reglas.acuerdoAlcanza] at h2

/-- El estado de alarma sin autorización del Congreso no pasa de quince días
(art. 116.2). -/
theorem alarma_sin_congreso_quince_dias (quorum : Nat × Nat) (t : Vigencia)
    (he : t.declaracion.estado = .alarma)
    (h : vigente.vigenciaValida quorum t = true) (hn : ∀ x ∈ t.prorrogas, x.acuerdo = none) :
    t.duracionTotal ≤ 15 := by
  have := sin_congreso_no_pasa_del_plazo vigente quorum t (dias 15)
    (by rw [he]; rfl) (by rw [he]; rfl) h hn
  simpa [diasDe] using this

/-- Todo acuerdo que cuenta lo adopta, con quórum y mayoría, el órgano que
ejerce las competencias del Congreso en esa situación, con cualesquiera
reglas (arts. 116.5 y 79.1). -/
theorem acuerdo_del_organo_que_ejerce (r : Reglas) (quorum : Nat × Nat)
    (sit : SituacionCongreso) (m : Mayoria) (a : Acuerdo)
    (h : r.acuerdoAlcanza quorum sit m (some a) = true) :
    a.organo = r.ejerceCompetenciasCongreso sit ∧ a.votacion.valida quorum = true ∧
    m.alcanzada a.votacion = true := by
  simp only [Reglas.acuerdoAlcanza, Bool.and_eq_true] at h
  exact ⟨by simpa using h.1.1, h.1.2, h.2⟩

/-- Sin el acuerdo del Congreso, o de quien lo suple, no hay estado de
excepción ni de sitio (arts. 116.3 y 116.4). -/
theorem sin_congreso_no_hay_excepcion_ni_sitio (quorum : Nat × Nat) (d : Declaracion)
    (he : d.estado ≠ .alarma) (hv : d.acuerdo = none) :
    vigente.declaracionValida quorum d = false := by
  cases hd : d.estado with
  | alarma => exact absurd hd he
  | excepcion =>
    simp [Reglas.declaracionValida, Reglas.requisitosComunes, hd, Reglas.regimen, vigente, hv,
      Reglas.acuerdoAlcanza]
  | sitio =>
    simp [Reglas.declaracionValida, Reglas.requisitosComunes, hd, Reglas.regimen, vigente, hv,
      Reglas.acuerdoAlcanza]

/-- El acuerdo previo que exige una declaración válida de excepción o de
sitio. -/
theorem acuerdo_de_declaracion_valida (quorum : Nat × Nat) (d : Declaracion)
    (he : d.estado ≠ .alarma) (h : vigente.declaracionValida quorum d = true) :
    ∃ a, d.acuerdo = some a ∧
      vigente.acuerdoAlcanza quorum d.situacion (vigente.regimen d.estado).mayoria
        (some a) = true ∧
      (vigente.regimen d.estado).acuerdoCubre d.duracion (some a) = true := by
  cases hv : d.acuerdo with
  | none =>
    have := sin_congreso_no_hay_excepcion_ni_sitio quorum d he hv
    rw [h] at this; cases this
  | some a =>
    refine ⟨a, rfl, ?_⟩
    have hp : (vigente.regimen d.estado).congresoPrevio = true := by
      cases hd : d.estado with
      | alarma => exact absurd hd he
      | excepcion => rfl
      | sitio => rfl
    simp only [Reglas.declaracionValida, Reglas.requisitosComunes, Bool.and_eq_true, hp,
      Bool.not_true, Bool.false_or, hv] at h
    exact h.2.1.2

/-- El estado de sitio válido lo declaró, con quórum y mayoría absoluta de
sus miembros, el Congreso o el órgano que ejerce sus competencias (arts.
116.4, 116.5 y 79.1). -/
theorem sitio_por_mayoria_absoluta (quorum : Nat × Nat) (d : Declaracion)
    (he : d.estado = .sitio) (h : vigente.declaracionValida quorum d = true) :
    ∃ a, d.acuerdo = some a ∧ a.organo = vigente.ejerceCompetenciasCongreso d.situacion ∧
      a.votacion.valida quorum = true ∧ Mayoria.absoluta.alcanzada a.votacion = true := by
  obtain ⟨a, ha, hal, _⟩ := acuerdo_de_declaracion_valida quorum d (by rw [he]; decide) h
  rw [he] at hal
  exact ⟨a, ha, acuerdo_del_organo_que_ejerce vigente quorum _ _ a hal⟩

/-- La autorización de un estado de excepción válido determinó expresamente
efectos, ámbito territorial y duración, y la proclamación no excede la
duración autorizada (art. 116.3). -/
theorem excepcion_autorizacion_determina (quorum : Nat × Nat) (d : Declaracion)
    (he : d.estado = .excepcion) (h : vigente.declaracionValida quorum d = true) :
    ∃ a, d.acuerdo = some a ∧ .efectos ∈ a.determina ∧ .ambitoTerritorial ∈ a.determina ∧
      .duracion ∈ a.determina ∧ d.duracion ≤ a.duracion := by
  obtain ⟨a, ha, _, hc⟩ := acuerdo_de_declaracion_valida quorum d (by rw [he]; decide) h
  rw [he] at hc
  refine ⟨a, ha, ?_⟩
  simpa [Regimen.acuerdoCubre, Reglas.regimen, vigente, and_assoc] using hc

/-- Declaraciones de ejemplo con el Congreso en funciones: alarma de 15 días
válida y de 16 no; excepción válida; excepción cuya proclamación no determina
los efectos, no; excepción con proclamación completa y autorización que omite
los efectos, no; excepción por más días de los autorizados, no; excepción
autorizada con un solo Diputado presente, no (art. 79.1). -/
example :
    let completo : List Contenido := [.efectos, .ambitoTerritorial, .duracion]
    let voto : Votacion := ⟨350, 350, 180, 170⟩
    vigente.declaracionValida (1, 2)
      ⟨.alarma, .enFunciones, .gobierno, true, none, none, some .congreso, 15,
        [.ambitoTerritorial]⟩ = true ∧
    vigente.declaracionValida (1, 2)
      ⟨.alarma, .enFunciones, .gobierno, true, none, none, some .congreso, 16,
        [.ambitoTerritorial]⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.excepcion, .enFunciones, .gobierno, true, none, some ⟨.congreso, voto, 30, completo⟩,
        none, 30, completo⟩ = true ∧
    vigente.declaracionValida (1, 2)
      ⟨.excepcion, .enFunciones, .gobierno, true, none, some ⟨.congreso, voto, 30, completo⟩,
        none, 30, [.ambitoTerritorial, .duracion]⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.excepcion, .enFunciones, .gobierno, true, none,
        some ⟨.congreso, voto, 30, [.ambitoTerritorial, .duracion]⟩, none, 30,
        completo⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.excepcion, .enFunciones, .gobierno, true, none, some ⟨.congreso, voto, 20, completo⟩,
        none, 30, completo⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.excepcion, .enFunciones, .gobierno, true, none,
        some ⟨.congreso, ⟨350, 1, 1, 0⟩, 30, completo⟩, none, 30, completo⟩ = false := by
  decide

/-- Estado de sitio: lo declara el Congreso por mayoría absoluta a propuesta
del Gobierno; no el Gobierno, ni con 175 votos, ni sin propuesta. Disuelto el
Congreso lo declara su Diputación Permanente por mayoría absoluta de sus
miembros, y no cabe ya exigir al Congreso (arts. 116.4 y 116.5). -/
example :
    let completo : List Contenido := [.ambitoTerritorial, .duracion, .condiciones]
    let pleno : Acuerdo := ⟨.congreso, ⟨350, 350, 176, 174⟩, 90, completo⟩
    let permanente : Acuerdo := ⟨.diputacionPermanente, ⟨21, 21, 11, 10⟩, 90, completo⟩
    vigente.declaracionValida (1, 2)
      ⟨.sitio, .enFunciones, .congreso, false, some .gobierno, some pleno, none, 90,
        completo⟩ = true ∧
    vigente.declaracionValida (1, 2)
      ⟨.sitio, .enFunciones, .gobierno, true, some .gobierno, some pleno, none, 90,
        completo⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.sitio, .enFunciones, .congreso, false, some .gobierno,
        some ⟨.congreso, ⟨350, 350, 175, 100⟩, 90, completo⟩, none, 90, completo⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.sitio, .enFunciones, .congreso, false, none, some pleno, none, 90,
        completo⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.sitio, .disuelto, .diputacionPermanente, false, some .gobierno, some permanente, none,
        90, completo⟩ = true ∧
    vigente.declaracionValida (1, 2)
      ⟨.sitio, .disuelto, .congreso, false, some .gobierno, some pleno, none, 90,
        completo⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.sitio, .enFunciones, .diputacionPermanente, false, some .gobierno, some permanente,
        none, 90, completo⟩ = false ∧
    vigente.declaracionValida (1, 2)
      ⟨.alarma, .mandatoExpirado, .gobierno, true, none, none, some .diputacionPermanente, 15,
        [.ambitoTerritorial]⟩ = true ∧
    vigente.declaracionValida (1, 2)
      ⟨.alarma, .mandatoExpirado, .gobierno, true, none, none, some .congreso, 15,
        [.ambitoTerritorial]⟩ = false := by
  decide

/-- Prórrogas de ejemplo. Excepción: válida con decreto, autorización y
proclamación completas, de treinta días aunque la declaración fuese más
corta; inválida si la autorización omite la duración, y no cabe una segunda.
Sitio: la acuerda el Congreso por mayoría absoluta a propuesta del Gobierno;
sin propuesta, no. Alarma: basta la autorización por mayoría simple, sin
límite de días (arts. 116.2 a 116.4). -/
example :
    let completo : List Contenido := [.efectos, .ambitoTerritorial, .duracion]
    let sitio : List Contenido := [.ambitoTerritorial, .duracion, .condiciones]
    let voto : Votacion := ⟨350, 350, 180, 170⟩
    vigente.prorrogaValida (1, 2) .excepcion 0
      ⟨.enFunciones, .gobierno, true, none, some ⟨.congreso, voto, 30, completo⟩, 30,
        completo⟩ = true ∧
    vigente.prorrogaValida (1, 2) .excepcion 0
      ⟨.enFunciones, .gobierno, true, none,
        some ⟨.congreso, voto, 30, [.efectos, .ambitoTerritorial]⟩, 30, completo⟩ = false ∧
    vigente.prorrogaValida (1, 2) .excepcion 1
      ⟨.enFunciones, .gobierno, true, none, some ⟨.congreso, voto, 30, completo⟩, 30,
        completo⟩ = false ∧
    vigente.prorrogaValida (1, 2) .sitio 3
      ⟨.enFunciones, .congreso, false, some .gobierno, some ⟨.congreso, voto, 60, sitio⟩, 60,
        sitio⟩ = true ∧
    vigente.prorrogaValida (1, 2) .sitio 0
      ⟨.enFunciones, .congreso, false, none, some ⟨.congreso, voto, 60, sitio⟩, 60,
        sitio⟩ = false ∧
    vigente.prorrogaValida (1, 2) .alarma 5
      ⟨.enFunciones, .gobierno, true, none, some ⟨.congreso, ⟨350, 300, 151, 149⟩, 180, []⟩,
        180, []⟩ = true ∧
    vigente.prorrogaValida (1, 2) .alarma 0
      ⟨.enFunciones, .gobierno, true, none, some ⟨.congreso, ⟨350, 100, 51, 49⟩, 15, []⟩,
        15, []⟩ = false := by
  decide

/-- La prórroga del estado de sitio cumple los requisitos de su declaración:
propuesta del Gobierno y acuerdo por mayoría absoluta del Congreso o de quien
ejerce sus competencias (art. 116.4, véase la INTERPRETACIÓN en `vigente`). -/
theorem prorroga_sitio_mismos_requisitos (quorum : Nat × Nat) (previas : Nat) (p : Prorroga)
    (h : vigente.prorrogaValida quorum .sitio previas p = true) :
    p.propone = some .gobierno ∧
    vigente.acuerdoAlcanza quorum p.situacion .absoluta p.acuerdo = true := by
  have h1 : (vigente.regimen .sitio).prorrogaConCongreso = true := rfl
  have h2 : (vigente.regimen .sitio).prorrogaMismosRequisitos = true := rfl
  have h3 : (vigente.regimen .sitio).propuestaExclusiva = some .gobierno := rfl
  have h4 : (vigente.regimen .sitio).mayoria = .absoluta := rfl
  simp only [Reglas.prorrogaValida, Reglas.requisitosComunes, h1, h2, h3, h4, Bool.and_eq_true,
    Bool.not_true, Bool.false_or] at h
  exact ⟨by simpa using h.2.1.1.2, h.1.2⟩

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

/-- Declarado un estado, el Congreso en funciones está convocado aunque no
haya período de sesiones; el disuelto o expirado no se convoca (art. 116.5). -/
theorem camaras_convocadas_en_estado (e : EstadoExcepcional) (es : List EstadoExcepcional)
    (enPeriodo : Bool) :
    vigente.camarasConvocadas .enFunciones enPeriodo (e :: es) = true ∧
    vigente.camarasConvocadas .disuelto enPeriodo (e :: es) = false ∧
    vigente.camarasConvocadas .mandatoExpirado enPeriodo (e :: es) = false := by
  simp [Reglas.camarasConvocadas, vigente]

/-- Declarado un estado, siempre hay un órgano que puede ejercer las
competencias del Congreso: el Congreso por convocatoria automática o la
Diputación Permanente por sustitución (art. 116.5). -/
theorem organo_que_actua_en_estado (sit : SituacionCongreso) (e : EstadoExcepcional)
    (es : List EstadoExcepcional) (enPeriodo : Bool) :
    vigente.organoQueActua sit enPeriodo (e :: es) =
      some (vigente.ejerceCompetenciasCongreso sit) := by
  cases sit <;> simp [Reglas.organoQueActua, Reglas.camarasConvocadas,
    Reglas.ejerceCompetenciasCongreso, vigente]

/-- Fuera del período de sesiones y sin estados declarados, el Congreso en
funciones no está convocado por el art. 116.5. -/
example : vigente.organoQueActua .enFunciones false [] = none ∧
    vigente.organoQueActua .enFunciones false [.alarma] = some .congreso ∧
    vigente.organoQueActua .disuelto false [.alarma] = some .diputacionPermanente := by decide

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
  { nombre := "sin_propuesta_de_disolucion_con_censura"
    descripcion := "Con una moción de censura en trámite el Presidente no puede proponer la disolución de ninguna Cámara."
    articulos := [art 115 2, art 113 1]
    vale := fun r => [AmbitoDisolucion.congreso, .senado, .cortesGenerales].all fun a =>
      !r.puedeProponerDisolucion ⟨true, none, []⟩ a },
  { nombre := "disolucion_posible_en_normalidad"
    descripcion := "Sin censura, sin disolución anterior y sin estados declarados, cabe proponer la disolución."
    articulos := [art 115 1]
    vale := fun r => [AmbitoDisolucion.congreso, .senado, .cortesGenerales].all fun a =>
      r.puedeProponerDisolucion ⟨false, none, []⟩ a },
  { nombre := "disolucion_bajo_responsabilidad_de_quien_propone"
    descripcion := "De la propuesta de disolución responde el mismo órgano que la propone."
    articulos := [art 115 1]
    vale := fun r => r.respondeDeDisolucion r.proponeDisolucion },
  { nombre := "congreso_indisoluble_en_estados_116"
    descripcion := "Declarado cualquiera de los tres estados, no cabe disolver el Congreso, ni por propuesta ni por el art. 99.5."
    articulos := [art 116 5, art 115 1]
    vale := fun r => [EstadoExcepcional.alarma, .excepcion, .sitio].all fun e =>
      !r.puedeProponerDisolucion ⟨false, none, [e]⟩ .congreso &&
      !r.puedeProponerDisolucion ⟨false, none, [e]⟩ .cortesGenerales &&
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
  { nombre := "excepcion_autorizacion_determinada"
    descripcion := "La autorización de la excepción determina todo lo que determina la proclamación, incluida la duración, y la prórroga cumple los mismos requisitos."
    articulos := [art 116 3]
    vale := fun r => r.excepcion.contenido.all (fun c => r.excepcion.contenidoAcuerdo.contains c) &&
      r.excepcion.contenidoAcuerdo.contains .duracion && r.excepcion.prorrogaMismosRequisitos },
  { nombre := "gradacion_de_estados"
    descripcion := "Excepción y sitio exigen el voto previo del Congreso, y el sitio al menos la mayoría de la excepción."
    articulos := [art 116 3, art 116 4]
    vale := fun r => r.excepcion.congresoPrevio && r.sitio.congresoPrevio &&
      r.excepcion.prorrogaConCongreso && r.sitio.prorrogaConCongreso &&
      (r.sitio.mayoria == r.excepcion.mayoria ||
        r.excepcion.mayoria == .simple ||
        r.sitio.mayoria.exigeAlMenos r.excepcion.mayoria) },
  { nombre := "estados_no_suspenden_el_control"
    descripcion := "Los estados no interrumpen los poderes, mantienen un órgano que ejerce las competencias del Congreso y la responsabilidad del Gobierno."
    articulos := [art 116 5, art 116 6, art 108]
    vale := fun r => [EstadoExcepcional.alarma, .excepcion, .sitio].all fun e =>
      !r.puedeInterrumpirse [e] && r.camarasConvocadas .enFunciones false [e] &&
      [SituacionCongreso.enFunciones, .disuelto, .mandatoExpirado].all (fun sit =>
        (r.organoQueActua sit false [e]).isSome) &&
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
  ⟨art 112, .formalizado [``Reglas.confianzaAdmisible, ``Reglas.confianzaOtorgada,
    ``confianza_sin_quorum]⟩,
  ⟨art 113 1, .formalizado [``Reglas.censuraAnte, ``Reglas.requisitos, ``Reglas.adoptada,
    ``censura_solo_ante_su_organo, ``censura_unica]⟩,
  ⟨art 113 2, .formalizado [``Reglas.bastanFirmas, ``Reglas.requisitos, ``Reglas.admisible,
    ``Reglas.abre]⟩,
  ⟨art 113 3, .formalizado [``Reglas.votable, ``Reglas.alternativaEnPlazo,
    ``Reglas.alternativaPresentable, ``Reglas.presentaAlternativa]⟩,
  ⟨art 113 4, .formalizado [``Reglas.sinVeto, ``Reglas.rechazada, ``Reglas.vota,
    ``signatario_vetado, ``sin_votacion_no_hay_veto]⟩,
  ⟨art 114 1, .formalizado [``Reglas.efectoConfianza, ``Reglas.dimiteAnte,
    ``confianza_negada_dimite_ante]⟩,
  ⟨art 114 2, .formalizado [``Reglas.efectoCensura, ``Reglas.dimiteAnte,
    ``Reglas.investidoPorCensura, ``Reglas.nombraPresidente, ``censura_deja_presidente,
    ``Reglas.vota]⟩,
  ⟨art 115 1, .formalizado [``Reglas.disolucionValida, ``Reglas.puedeProponerDisolucion,
    ``Reglas.responsableDisolucion, ``Reglas.respondeDeDisolucion]⟩,
  ⟨art 115 2, .formalizado [``Reglas.puedeProponerDisolucion, ``Tramite.enTramite,
    ``sin_propuesta_de_disolucion_con_censura]⟩,
  ⟨art 115 3, .formalizado [``Reglas.plazoTranscurrido, ``Reglas.procedeDisolucion995]⟩,
  ⟨art 116 1, .declarativo "Mandato al legislador; se registra la reserva de ley orgánica."
    [``Reglas.normaEstados, ``Reglas.regulaEstados]⟩,
  ⟨art 116 2, .formalizado [``Reglas.alarma, ``Reglas.declaracionValida,
    ``Reglas.prorrogaValida]⟩,
  ⟨art 116 3, .formalizado [``Reglas.excepcion, ``Reglas.declaracionValida,
    ``Reglas.acuerdoAlcanza, ``Regimen.acuerdoCubre, ``Reglas.prorrogaValida,
    ``excepcion_autorizacion_determina, ``excepcion_maximo_sesenta]⟩,
  ⟨art 116 4, .formalizado [``Reglas.sitio, ``Reglas.declaracionValida,
    ``Reglas.prorrogaValida, ``sitio_por_mayoria_absoluta, ``prorroga_sitio_mismos_requisitos]⟩,
  ⟨art 116 5, .formalizado [``Reglas.vedaPorEstados, ``Reglas.procedeDisolucion995,
    ``Reglas.camarasConvocadas, ``Reglas.organoQueActua, ``Reglas.puedeInterrumpirse,
    ``Reglas.ejerceCompetenciasCongreso, ``Reglas.actor]⟩,
  ⟨art 116 6, .declarativo
    "Principio de responsabilidad sin procedimiento propio; se registra que la declaración no lo altera."
    [``Reglas.responsabilidadSubsiste, ``Reglas.responsabilidadGobierno]⟩
]

#guard coberturaCompleta (articulos 108 116) cobertura

end CE78.TituloV
