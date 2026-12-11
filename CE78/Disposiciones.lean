import CE78.Cobertura

/-!
# Preámbulo y disposiciones adicionales, transitorias, derogatoria y final

Régimen foral y de Canarias (adicionales), acceso a la autonomía de los
territorios con régimen provisional, Navarra, Ceuta y Melilla, tramitación de
Estatutos, disolución de los organismos provisionales, primeras Cortes y
primer Gobierno constitucionales, primeras renovaciones del Tribunal
Constitucional (transitorias), normas derogadas (derogatoria) y entrada en
vigor (final).

Las transitorias de aplicación ya agotada siguen siendo texto vigente y se
formalizan igual que las demás. El módulo no registra cuáles están agotadas:
eso depende de hechos posteriores a 1978 que el texto no contiene.
-/

namespace CE78.Disposiciones

/-! ## Tipos -/

/-- Una fecha del calendario, tal como las escribe el texto. -/
structure Fecha where
  anio : Nat
  mes : Nat
  dia : Nat
  deriving DecidableEq, Repr

/-- La fecha como número `aaaammdd`, que conserva el orden cronológico. -/
def Fecha.num (f : Fecha) : Nat := f.anio * 10000 + f.mes * 100 + f.dia

/-- `a` no es posterior a `b`. -/
def Fecha.noPosterior (a b : Fecha) : Bool := a.num ≤ b.num

/-- Preámbulo: lo que la Nación española desea al proclamar su voluntad. -/
inductive Deseo where
  | justicia | libertad | seguridad | bienDeCuantosLaIntegran
  deriving DecidableEq, Repr

/-- Preámbulo: las seis voluntades que proclama la Nación española. -/
inductive Proclamacion where
  /-- "Garantizar la convivencia democrática dentro de la Constitución y de
  las leyes conforme a un orden económico y social justo". -/
  | convivenciaDemocratica
  /-- "Consolidar un Estado de Derecho que asegure el imperio de la ley". -/
  | estadoDeDerecho
  /-- "Proteger a todos los españoles y pueblos de España en el ejercicio de
  los derechos humanos, sus culturas y tradiciones, lenguas e instituciones". -/
  | proteccionDerechosYCulturas
  /-- "Promover el progreso de la cultura y de la economía". -/
  | progresoCulturaYEconomia
  /-- "Establecer una sociedad democrática avanzada". -/
  | sociedadDemocraticaAvanzada
  /-- "Colaborar en el fortalecimiento de unas relaciones pacíficas y de
  eficaz cooperación entre todos los pueblos de la Tierra". -/
  | cooperacionPacifica
  deriving DecidableEq, Repr

/-- D.A. 2.ª: ámbitos del Derecho en que puede darse una situación foral. -/
inductive Ambito where
  | derechoPrivado | derechoPublico
  deriving DecidableEq, Repr

/-- D.A. 3.ª: quién informa la modificación del régimen económico y fiscal
canario. -/
inductive Informante where
  | comunidadAutonoma | organoProvisional
  deriving DecidableEq, Repr

/-- D.T. 5.ª: las ciudades a las que se refiere. -/
inductive Ciudad where
  | ceuta | melilla
  deriving DecidableEq, Repr

/-- D.T. 7.ª: causas de disolución de los organismos provisionales
autonómicos, letras a), b) y c). -/
inductive CausaDisolucion where
  /-- a) Constituidos los órganos que establezcan los Estatutos. -/
  | organosEstatutariosConstituidos
  /-- b) La iniciativa no prospera por no cumplir los requisitos del
  art. 143. -/
  | iniciativaFracasada
  /-- c) No haber ejercido el derecho de la D.T. 1.ª en plazo. -/
  | derechoNoEjercidoEnPlazo
  deriving DecidableEq, Repr

/-- D.T. 8.ª 2: opciones del Presidente del Gobierno en el período abierto por
la promulgación. -/
inductive OpcionPresidente where
  /-- "utilizar la facultad que le reconoce el artículo 115". -/
  | disolver
  /-- "dar paso, mediante la dimisión, a la aplicación de lo establecido en el
  artículo 99". -/
  | dimitir
  deriving DecidableEq, Repr

/-- D.T. 8.ª 3: reglas de la Constitución que se aplican directamente a unas
elecciones regidas por las normas anteriores. -/
inductive ExcepcionElectoral where
  /-- Inelegibilidades e incompatibilidades: inciso segundo de la letra b) del
  art. 70.1. -/
  | inelegibilidadesArt70
  /-- "lo dispuesto en la misma respecto a la edad para el voto". -/
  | edadDeVoto
  /-- "lo establecido en el artículo 69,3". -/
  | art69_3
  deriving DecidableEq, Repr

/-- D.D.: las leyes que la disposición derogatoria nombra, y `otra` para
cualquier disposición que no nombra. -/
inductive LeyPrevia where
  /-- Ley 1/1977, de 4 de enero, para la Reforma Política. -/
  | reformaPolitica
  /-- Ley de Principios del Movimiento Nacional, de 17 de mayo de 1958. -/
  | principiosMovimiento
  /-- Fuero de los Españoles, de 17 de julio de 1945. -/
  | fueroEspanoles
  /-- Fuero del Trabajo, de 9 de marzo de 1938. -/
  | fueroTrabajo
  /-- Ley Constitutiva de las Cortes, de 17 de julio de 1942. -/
  | constitutivaCortes
  /-- Ley de Sucesión en la Jefatura del Estado, de 26 de julio de 1947. -/
  | sucesionJefatura
  /-- Ley Orgánica del Estado, de 10 de enero de 1967. -/
  | organicaEstado
  /-- Ley de Referéndum Nacional, de 22 de octubre de 1945. -/
  | referendumNacional
  /-- Ley de 25 de octubre de 1839. -/
  | ley1839
  /-- Ley de 21 de julio de 1876. -/
  | ley1876
  | otra
  deriving DecidableEq, Repr

/-- D.D.: condición bajo la que se deroga cada ley. -/
inductive CondicionDerogacion where
  /-- "Queda derogada", sin condición. -/
  | incondicional
  /-- "en tanto en cuanto no estuvieran ya derogadas por la anteriormente
  mencionada Ley" (la de Reforma Política). -/
  | siNoDerogadaYa
  /-- "En tanto en cuanto pudiera conservar alguna vigencia". -/
  | siConservaVigencia
  deriving DecidableEq, Repr

/-- D.D. 2: provincias a las que se limita la derogación de 1839 y 1876. -/
inductive Provincia where
  | alava | guipuzcoa | vizcaya
  deriving DecidableEq, Repr

/-- D.D. 1 y 2: una derogación expresa. `provincias` vacía significa que no
tiene límite territorial. -/
structure Derogacion where
  ley : LeyPrevia
  fecha : Fecha
  condicion : CondicionDerogacion
  provincias : List Provincia := []
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del preámbulo y de las disposiciones como datos. Una enmienda
las cambia sustituyendo campos. -/
structure Reglas where
  /-- Preámbulo: deseos de la Nación española. -/
  deseos : List Deseo
  /-- Preámbulo: voluntades proclamadas. -/
  proclamaciones : List Proclamacion
  /-- D.A. 1.ª, párrafo primero: la Constitución ampara y respeta los derechos
  históricos de los territorios forales. -/
  amparoDerechosHistoricos : Bool
  /-- D.A. 1.ª, párrafo segundo: normas en cuyo marco se actualiza el régimen
  foral. -/
  marcoActualizacionForal : List Norma
  /-- D.A. 2.ª: ámbitos en que la mayoría de edad del art. 12 no perjudica las
  situaciones forales. -/
  ambitosSalvedadForal : List Ambito
  /-- D.A. 3.ª: modificar el régimen económico y fiscal canario requiere
  informe previo. -/
  informeCanariasExigido : Bool
  /-- D.A. 3.ª: ¿ha de ser favorable el informe? El texto no lo pide. -/
  informeCanariasFavorable : Bool
  /-- D.A. 4.ª: número de Audiencias Territoriales que la Comunidad ha de
  superar ("más de una"). -/
  umbralAudiencias : Nat
  /-- D.A. 4.ª: norma que puede mantener las Audiencias existentes. -/
  normaAudiencias : Norma
  /-- D.A. 4.ª: clase de la norma a la que ha de conformarse (la ley orgánica
  del poder judicial). -/
  limiteAudiencias : Norma
  /-- D.T. 1.ª: mayoría del órgano colegiado superior para sustituir la
  iniciativa del art. 143.2. -/
  mayoriaSustitucion : Mayoria
  /-- D.T. 2.ª: mayoría de los órganos preautonómicos para el acceso
  inmediato. -/
  mayoriaAccesoInmediato : Mayoria
  /-- D.T. 2.ª: el acuerdo se comunica al Gobierno. -/
  comunicacionAlGobierno : Bool
  /-- D.T. 2.ª: precepto conforme al que se procede ("apartado 2 del artículo
  148"). -/
  formaAccesoInmediato : Ref
  /-- D.T. 2.ª: precepto conforme al que se elabora el Estatuto ("artículo
  151, número 2"). -/
  elaboracionEstatutoDT2 : Ref
  /-- D.T. 3.ª: la iniciativa local del art. 143.2 queda diferida hasta las
  primeras elecciones locales. -/
  iniciativaLocalDiferida : Bool
  /-- D.T. 4.ª 1: mayoría del Órgano Foral competente. -/
  mayoriaOrganoForal : Mayoria
  /-- D.T. 4.ª 1: la decisión ha de ratificarse por referéndum. -/
  referendumNavarra : Bool
  /-- D.T. 4.ª 1: mayoría del referéndum, contada sobre los votos válidos
  emitidos. -/
  mayoriaReferendumNavarra : Mayoria
  /-- D.T. 4.ª 2: la iniciativa solo se reproduce en distinto período del
  mandato del Órgano Foral. -/
  distintoPeriodoExigido : Bool
  /-- D.T. 4.ª 2: precepto que fija el plazo mínimo para reproducirla. -/
  plazoMinimoReproduccion : Ref
  /-- D.T. 5.ª: ciudades que pueden constituirse en Comunidad Autónoma. -/
  ciudades : List Ciudad
  /-- D.T. 5.ª: mayoría del Ayuntamiento respectivo. -/
  mayoriaAyuntamiento : Mayoria
  /-- D.T. 5.ª: clase de norma con que las Cortes Generales lo autorizan. -/
  normaAutorizacionCiudades : Norma
  /-- D.T. 6.ª: los proyectos de Estatuto se dictaminan por orden de entrada
  en la Comisión Constitucional del Congreso. -/
  dictamenPorOrdenDeEntrada : Bool
  /-- D.T. 6.ª: el plazo del art. 151 cuenta desde que la Comisión termina el
  estudio de los proyectos anteriores. -/
  plazoDesdeFinEstudioAnterior : Bool
  /-- D.T. 6.ª: "el plazo de dos meses a que se refiere el artículo 151". -/
  plazoComision : Plazo
  /-- D.T. 7.ª: causas de disolución de los organismos provisionales. -/
  causasDisolucion : List CausaDisolucion
  /-- D.T. 7.ª c): plazo para ejercer el derecho de la D.T. 1.ª. -/
  plazoEjercicioDT1 : Plazo
  /-- D.T. 8.ª 1: fecha límite del mandato de las Cámaras que aprobaron la
  Constitución. -/
  finMandatoConstituyentes : Fecha
  /-- D.T. 8.ª 2: período abierto por la promulgación para aplicar el
  art. 99. -/
  plazoOpcionPresidente : Plazo
  /-- D.T. 8.ª 2: opciones del Presidente del Gobierno en ese período. -/
  opcionesPresidente : List OpcionPresidente
  /-- D.T. 8.ª 3: reglas constitucionales de aplicación directa a las
  elecciones regidas por las normas anteriores. -/
  excepcionesElectorales : List ExcepcionElectoral
  /-- D.T. 9.ª: plazo desde la primera elección del Tribunal Constitucional
  hasta el primer sorteo. -/
  plazoPrimerSorteo : Plazo
  /-- D.T. 9.ª: "otros tres años" hasta el segundo sorteo. -/
  plazoSegundoSorteo : Plazo
  /-- D.T. 9.ª: tamaño del grupo que cesa y se renueva. -/
  tamanoGrupoSorteo : Nat
  /-- D.T. 9.ª: procedencias que se agrupan a estos solos efectos, con el
  número de miembros de cada una. -/
  agrupadosSorteo : List (Organo × Nat)
  /-- D.D. 1 y 2: derogaciones expresas. -/
  derogadas : List Derogacion
  /-- D.D. 3: quedan derogadas cuantas disposiciones se opongan a la
  Constitución. -/
  clausulaDerogatoriaGeneral : Bool
  /-- D.F.: días entre la publicación en el Boletín Oficial del Estado y la
  entrada en vigor ("el mismo día": cero). -/
  diasHastaVigencia : Nat
  /-- D.F.: se publica también en las demás lenguas de España. -/
  publicacionDemasLenguas : Bool
  deriving Repr

/-- El preámbulo y las disposiciones en vigor.

INTERPRETACIÓN (D.A. 3.ª): "requerirá informe previo" exige que el informe
exista y preceda a la modificación, no que sea favorable. Se rechaza leerlo
como informe vinculante.

INTERPRETACIÓN (D.T. 4.ª 1): "mayoría de los miembros que lo componen" es la
mayoría absoluta del Órgano Foral, contada sobre sus miembros de derecho. Se
rechaza la mayoría de los presentes.

INTERPRETACIÓN (D.T. 4.ª 1): "aprobado por mayoría de los votos válidos
emitidos" pide que los votos afirmativos superen la mitad de los válidos,
entre los que cuentan los votos en blanco. Se rechaza la lectura que solo
compara síes y noes.

INTERPRETACIÓN (D.D. 1): la Ley para la Reforma Política se deroga sin
condición; las otras siete, incluidas la Ley Orgánica del Estado y la de
Referéndum Nacional ("en los mismos términos"), solo "en tanto en cuanto no
estuvieran ya derogadas" por aquella. Se rechaza leer que "en los mismos
términos" remite a la derogación incondicional de la primera.

INTERPRETACIÓN (D.D. 2): "En los mismos términos" aplica a la Ley de 21 de
julio de 1876 los dos términos del párrafo anterior: la condición ("en tanto
en cuanto pudiera conservar alguna vigencia") y el alcance ("en lo que
pudiera afectar a las provincias de Álava, Guipúzcoa y Vizcaya"). Se rechaza
que la de 1876 se derogue sin límite territorial.

INTERPRETACIÓN (D.F.): "el mismo día de la publicación" es un plazo de cero
días desde la publicación. Se rechaza contar desde el día siguiente. -/
def vigente : Reglas where
  deseos := [.justicia, .libertad, .seguridad, .bienDeCuantosLaIntegran]
  proclamaciones := [.convivenciaDemocratica, .estadoDeDerecho,
    .proteccionDerechosYCulturas, .progresoCulturaYEconomia,
    .sociedadDemocraticaAvanzada, .cooperacionPacifica]
  amparoDerechosHistoricos := true
  marcoActualizacionForal := [.constitucion, .estatutoAutonomia]
  ambitosSalvedadForal := [.derechoPrivado]
  informeCanariasExigido := true
  informeCanariasFavorable := false
  umbralAudiencias := 1
  normaAudiencias := .estatutoAutonomia
  limiteAudiencias := .leyOrganica
  mayoriaSustitucion := .absoluta
  mayoriaAccesoInmediato := .absoluta
  comunicacionAlGobierno := true
  formaAccesoInmediato := art 148 2
  elaboracionEstatutoDT2 := art 151 2
  iniciativaLocalDiferida := true
  mayoriaOrganoForal := .absoluta
  referendumNavarra := true
  mayoriaReferendumNavarra := .absoluta
  distintoPeriodoExigido := true
  plazoMinimoReproduccion := art 143 3
  ciudades := [.ceuta, .melilla]
  mayoriaAyuntamiento := .absoluta
  normaAutorizacionCiudades := .leyOrganica
  dictamenPorOrdenDeEntrada := true
  plazoDesdeFinEstudioAnterior := true
  plazoComision := meses 2
  causasDisolucion := [.organosEstatutariosConstituidos, .iniciativaFracasada,
    .derechoNoEjercidoEnPlazo]
  plazoEjercicioDT1 := anios 3
  finMandatoConstituyentes := ⟨1981, 6, 15⟩
  plazoOpcionPresidente := dias 30
  opcionesPresidente := [.disolver, .dimitir]
  excepcionesElectorales := [.inelegibilidadesArt70, .edadDeVoto, .art69_3]
  plazoPrimerSorteo := anios 3
  plazoSegundoSorteo := anios 3
  tamanoGrupoSorteo := 4
  agrupadosSorteo := [(.gobierno, 2), (.consejoGeneralPoderJudicial, 2)]
  derogadas := [
    ⟨.reformaPolitica, ⟨1977, 1, 4⟩, .incondicional, []⟩,
    ⟨.principiosMovimiento, ⟨1958, 5, 17⟩, .siNoDerogadaYa, []⟩,
    ⟨.fueroEspanoles, ⟨1945, 7, 17⟩, .siNoDerogadaYa, []⟩,
    ⟨.fueroTrabajo, ⟨1938, 3, 9⟩, .siNoDerogadaYa, []⟩,
    ⟨.constitutivaCortes, ⟨1942, 7, 17⟩, .siNoDerogadaYa, []⟩,
    ⟨.sucesionJefatura, ⟨1947, 7, 26⟩, .siNoDerogadaYa, []⟩,
    ⟨.organicaEstado, ⟨1967, 1, 10⟩, .siNoDerogadaYa, []⟩,
    ⟨.referendumNacional, ⟨1945, 10, 22⟩, .siNoDerogadaYa, []⟩,
    ⟨.ley1839, ⟨1839, 10, 25⟩, .siConservaVigencia, [.alava, .guipuzcoa, .vizcaya]⟩,
    ⟨.ley1876, ⟨1876, 7, 21⟩, .siConservaVigencia, [.alava, .guipuzcoa, .vizcaya]⟩]
  clausulaDerogatoriaGeneral := true
  diasHastaVigencia := 0
  publicacionDemasLenguas := true

/-! ## Disposiciones adicionales -/

/-- D.A. 1.ª: ¿se ajusta al marco una actualización del régimen foral?
`respeta n` dice si respeta la norma de clase `n`. Ha de respetar todas las
del marco.

INTERPRETACIÓN: "en el marco de la Constitución y de los Estatutos de
Autonomía" exige las dos a la vez. Se rechaza que baste el Estatuto para
actualizar el régimen foral al margen de la Constitución. -/
def Reglas.actualizacionForalValida (r : Reglas) (respeta : Norma → Bool) : Bool :=
  r.marcoActualizacionForal.all respeta

/-- D.A. 2.ª: una situación amparada, o no, por un derecho foral. -/
structure SituacionForal where
  amparadaPorDerechoForal : Bool
  ambito : Ambito
  deriving DecidableEq, Repr

/-- D.A. 2.ª: ¿queda la situación a salvo de la mayoría de edad del art. 12?
Solo si la ampara un derecho foral y pertenece a un ámbito salvado.

INTERPRETACIÓN: "en el ámbito del Derecho privado" limita la salvedad a ese
ámbito. Se rechaza extenderla a los efectos de Derecho público de la mayoría
de edad, como el sufragio. -/
def Reglas.aSalvoDelArt12 (r : Reglas) (s : SituacionForal) : Bool :=
  s.amparadaPorDerechoForal && r.ambitosSalvedadForal.contains s.ambito

/-- D.A. 3.ª: una modificación del régimen económico y fiscal canario. -/
structure ModificacionCanarias where
  /-- Está constituida la Comunidad Autónoma. -/
  comunidadConstituida : Bool
  /-- Quién ha informado, si alguien. -/
  informante : Option Informante
  /-- El informe se emitió antes de la modificación. -/
  informePrevio : Bool
  informeFavorable : Bool
  deriving DecidableEq, Repr

/-- D.A. 3.ª: a quién corresponde informar.

INTERPRETACIÓN: "o, en su caso, del órgano provisional autonómico" llama al
órgano provisional solo cuando la Comunidad Autónoma no está constituida. Se
rechaza que los dos informantes sean alternativos a elección de quien
modifica. -/
def informanteCompetente (comunidadConstituida : Bool) : Informante :=
  if comunidadConstituida then .comunidadAutonoma else .organoProvisional

/-- D.A. 3.ª: ¿cumple la modificación el requisito de informe previo? -/
def Reglas.modificacionCanariasValida (r : Reglas) (m : ModificacionCanarias) : Bool :=
  !r.informeCanariasExigido ||
  (m.informante == some (informanteCompetente m.comunidadConstituida) &&
    m.informePrevio && (!r.informeCanariasFavorable || m.informeFavorable))

/-- D.A. 4.ª: lo que un Estatuto dispone sobre las Audiencias Territoriales
con sede en su Comunidad. -/
structure PlanAudiencias where
  /-- Audiencias Territoriales con sede en la Comunidad. -/
  existentes : Nat
  /-- Audiencias que se mantienen. -/
  mantenidas : Nat
  /-- Clase de la norma que lo dispone. -/
  norma : Norma
  /-- Se ajusta a la ley orgánica del poder judicial y a la unidad e
  independencia de este. -/
  conformeLeyPoderJudicial : Bool
  deriving DecidableEq, Repr

/-- D.A. 4.ª: ¿puede mantenerse más de una Audiencia Territorial? Ha de haber
más de las del umbral, no mantenerse más de las existentes, disponerlo la
norma competente y ajustarse a la ley orgánica del poder judicial.

INTERPRETACIÓN: "podrán mantener las existentes" permite conservar, no crear.
Se rechaza que el Estatuto pueda añadir Audiencias a las que ya tenían sede
en la Comunidad. -/
def Reglas.planAudienciasValido (r : Reglas) (p : PlanAudiencias) : Bool :=
  decide (r.umbralAudiencias < p.existentes) && decide (p.mantenidas ≤ p.existentes) &&
  p.norma == r.normaAudiencias && p.conformeLeyPoderJudicial

/-! ## Acceso a la autonomía (D.T. 1.ª, 2.ª, 3.ª y 5.ª) -/

/-- D.T. 1.ª: ¿sustituye el acuerdo del órgano colegiado superior la
iniciativa que el art. 143.2 da a las Diputaciones u órganos interinsulares?
Solo en territorios con régimen provisional de autonomía y con la mayoría
exigida. -/
def Reglas.sustituyeIniciativa (r : Reglas) (regimenProvisional : Bool) (v : Votacion) :
    Bool :=
  regimenProvisional && r.mayoriaSustitucion.alcanzada v

/-- D.T. 3.ª: ¿pueden ya las Corporaciones locales ejercer la iniciativa del
art. 143.2? -/
def Reglas.iniciativaLocalAbierta (r : Reglas) (eleccionesLocalesCelebradas : Bool) : Bool :=
  !r.iniciativaLocalDiferida || eleccionesLocalesCelebradas

/-- D.T. 1.ª y 3.ª: ¿puede iniciarse el proceso autonómico por la parte que
el art. 143.2 da a Diputaciones y órganos interinsulares? Por estos, cuando su
iniciativa está abierta, o por el órgano preautonómico que los sustituye. -/
def Reglas.iniciativaProvincialPosible (r : Reglas) (regimenProvisional : Bool)
    (acuerdo : Votacion) (eleccionesLocalesCelebradas : Bool) : Bool :=
  r.iniciativaLocalAbierta eleccionesLocalesCelebradas ||
  r.sustituyeIniciativa regimenProvisional acuerdo

/-- D.T. 2.ª: un territorio y el acuerdo de su órgano preautonómico. -/
structure TerritorioHistorico where
  /-- Plebiscitó afirmativamente en el pasado un proyecto de Estatuto. -/
  plebiscitoAfirmativo : Bool
  /-- Contaba con régimen provisional de autonomía al promulgarse la
  Constitución. -/
  regimenProvisionalAlPromulgarse : Bool
  /-- Acuerdo del órgano preautonómico colegiado superior. -/
  acuerdo : Votacion
  comunicadoAlGobierno : Bool
  deriving DecidableEq, Repr

/-- D.T. 2.ª: ¿puede el territorio proceder inmediatamente en la forma del
art. 148.2?

INTERPRETACIÓN: "comunicándolo al Gobierno" es un requisito del acuerdo y no
una mera noticia posterior. Se rechaza que el acceso inmediato valga sin la
comunicación. -/
def Reglas.accesoInmediato (r : Reglas) (t : TerritorioHistorico) : Bool :=
  t.plebiscitoAfirmativo && t.regimenProvisionalAlPromulgarse &&
  r.mayoriaAccesoInmediato.alcanzada t.acuerdo &&
  (!r.comunicacionAlGobierno || t.comunicadoAlGobierno)

/-- D.T. 5.ª: ¿puede la ciudad constituirse en Comunidad Autónoma? Con el
acuerdo de su Ayuntamiento por la mayoría exigida y la autorización de las
Cortes Generales por la clase de norma exigida.

INTERPRETACIÓN: "si así lo deciden sus respectivos Ayuntamientos [...] y así
lo autorizan las Cortes Generales" son dos requisitos acumulados, y cada
ciudad decide por sí. Se rechaza que la ley orgánica del art. 144 baste sin
acuerdo municipal y que haga falta el acuerdo de las dos ciudades. -/
def Reglas.ciudadPuedeConstituirse (r : Reglas) (c : Ciudad) (ayuntamiento : Votacion)
    (autorizacion : Option Norma) : Bool :=
  r.ciudades.contains c && r.mayoriaAyuntamiento.alcanzada ayuntamiento &&
  autorizacion == some r.normaAutorizacionCiudades

/-! ## Navarra (D.T. 4.ª) -/

/-- D.T. 4.ª 1: resultado de un referéndum: votos válidos emitidos y, de
ellos, afirmativos. -/
structure Consulta where
  validos : Nat
  afirmativos : Nat
  deriving DecidableEq, Repr

/-- D.T. 4.ª 1: el referéndum visto como votación cuyo censo son los votos
válidos emitidos, para aplicarle una `Mayoria`. -/
def Consulta.comoVotacion (c : Consulta) : Votacion :=
  ⟨c.validos, c.validos, c.afirmativos, c.validos - c.afirmativos⟩

/-- D.T. 4.ª 1: ¿adopta el Órgano Foral la iniciativa? -/
def Reglas.decisionForal (r : Reglas) (v : Votacion) : Bool :=
  r.mayoriaOrganoForal.alcanzada v

/-- D.T. 4.ª 1: ¿ratifica el referéndum la decisión? -/
def Reglas.ratifica (r : Reglas) (c : Consulta) : Bool :=
  r.mayoriaReferendumNavarra.alcanzada c.comoVotacion

/-- D.T. 4.ª 2: ¿puede reproducirse una iniciativa que no prosperó en el
período `anterior`? `aniosDesdeFracaso` son los años transcurridos y
`plazoMinimo143` el plazo del art. 143.3, que pertenece al Título VIII y se
recibe como parámetro.

INTERPRETACIÓN: "solamente [...] en distinto período del mandato [...], y en
todo caso, cuando haya transcurrido el plazo mínimo" acumula las dos
condiciones. Se rechaza que baste una de ellas. -/
def Reglas.puedeReproducirse (r : Reglas) (plazoMinimo143 : Nat)
    (anterior actual aniosDesdeFracaso : Nat) : Bool :=
  (!r.distintoPeriodoExigido || anterior != actual) &&
  decide (plazoMinimo143 ≤ aniosDesdeFracaso)

/-- D.T. 4.ª: fases de la iniciativa de incorporación de Navarra. -/
inductive FaseNavarra where
  /-- Nunca se ha intentado. -/
  | inicial
  /-- El Órgano Foral la adoptó en el período indicado; falta el referéndum. -/
  | acordada (periodo : Nat)
  /-- Iniciativa válida: adoptada y ratificada. -/
  | valida
  /-- No prosperó en el período indicado. -/
  | fallida (periodo : Nat)
  deriving DecidableEq, Repr

/-- D.T. 4.ª: hechos que mueven la iniciativa. -/
inductive HechoNavarra where
  /-- Votación del Órgano Foral en un período de su mandato, a tantos años del
  último fracaso. -/
  | decision (periodo aniosDesdeFracaso : Nat) (v : Votacion)
  /-- Referéndum convocado al efecto. -/
  | referendum (c : Consulta)
  deriving DecidableEq, Repr

/-- D.T. 4.ª: transición de la iniciativa de Navarra. La decisión del Órgano
Foral la deja acordada o fallida; el referéndum la valida o la hace fallar;
tras un fracaso solo cuenta una nueva decisión si puede reproducirse.

INTERPRETACIÓN: la iniciativa "no prospera" tanto si el Órgano Foral no reúne
la mayoría como si el referéndum no la ratifica. Se rechaza que solo el
referéndum negativo abra los límites del apartado 2. -/
def Reglas.pasoNavarra (r : Reglas) (plazoMinimo143 : Nat) :
    FaseNavarra → HechoNavarra → FaseNavarra
  | .inicial, .decision p _ v => if r.decisionForal v then .acordada p else .fallida p
  | .acordada p, .referendum c =>
    if !r.referendumNavarra || r.ratifica c then .valida else .fallida p
  | .fallida p, .decision p' a v =>
    if r.puedeReproducirse plazoMinimo143 p p' a then
      (if r.decisionForal v then .acordada p' else .fallida p')
    else .fallida p
  | f, _ => f

/-- D.T. 4.ª: fase tras una sucesión de hechos. -/
def Reglas.recorridoNavarra (r : Reglas) (plazoMinimo143 : Nat) (hs : List HechoNavarra) :
    FaseNavarra :=
  hs.foldl (r.pasoNavarra plazoMinimo143) .inicial

/-! ## Tramitación de Estatutos (D.T. 6.ª) -/

/-- Los números no decrecen a lo largo de la lista. -/
def noDecreciente : List Nat → Bool
  | a :: b :: t => decide (a ≤ b) && noDecreciente (b :: t)
  | _ => true

/-- D.T. 6.ª: ¿respeta el orden de entrada una secuencia de dictámenes? Cada
número es el ordinal de entrada del proyecto dictaminado en ese lugar. -/
def Reglas.ordenDictamenValido (r : Reglas) (entradas : List Nat) : Bool :=
  !r.dictamenPorOrdenDeEntrada || noDecreciente entradas

/-- D.T. 6.ª: día en que empieza a contar el plazo del art. 151 para cada
proyecto. Cada proyecto es `(entrada, estudio)`: día de entrada en la Comisión
y días que dura su estudio; `libreDesde` es el día en que la Comisión terminó
el estudio de los anteriores. El plazo no empieza antes de la entrada ni antes
de que la Comisión quede libre. -/
def Reglas.iniciosPlazo (r : Reglas) (libreDesde : Nat) : List (Nat × Nat) → List Nat
  | [] => []
  | (entrada, estudio) :: t =>
    let inicio := if r.plazoDesdeFinEstudioAnterior then max entrada libreDesde else entrada
    inicio :: r.iniciosPlazo (inicio + estudio) t

/-! ## Disolución de los organismos provisionales (D.T. 7.ª) -/

/-- D.T. 7.ª: situación de un organismo provisional autonómico. -/
structure SituacionOrganismo where
  /-- a) Constituidos los órganos del Estatuto. -/
  organosEstatutariosConstituidos : Bool
  /-- b) La iniciativa no prosperó por no cumplir los requisitos del
  art. 143. -/
  iniciativaFracasada : Bool
  /-- Ha ejercido el derecho de la D.T. 1.ª. -/
  ejercioDerechoDT1 : Bool
  /-- Años completos transcurridos del plazo de la letra c). -/
  aniosTranscurridos : Nat
  deriving DecidableEq, Repr

/-- D.T. 7.ª: ¿concurre la causa en la situación?

INTERPRETACIÓN (letra c): el texto no dice desde cuándo corren los tres años;
el modelo recibe los años transcurridos y no fija el día inicial. El organismo
se considera disuelto al cumplirse el plazo sin haber ejercido el derecho. Se
rechaza exigir que el plazo se haya superado en más. -/
def Reglas.causaConcurre (r : Reglas) (s : SituacionOrganismo) : CausaDisolucion → Bool
  | .organosEstatutariosConstituidos => s.organosEstatutariosConstituidos
  | .iniciativaFracasada => s.iniciativaFracasada
  | .derechoNoEjercidoEnPlazo =>
    !s.ejercioDerechoDT1 && decide (r.plazoEjercicioDT1.cantidad ≤ s.aniosTranscurridos)

/-- D.T. 7.ª: ¿se considera disuelto el organismo? -/
def Reglas.disuelto (r : Reglas) (s : SituacionOrganismo) : Bool :=
  r.causasDisolucion.any (r.causaConcurre s)

/-! ## Primeras Cortes y primer Gobierno (D.T. 8.ª) -/

/-- D.T. 8.ª 1: ¿sigue en la fecha `f` el mandato de las Cámaras que aprobaron
la Constitución dentro de su límite? -/
def Reglas.mandatoConstituyentesAdmisible (r : Reglas) (f : Fecha) : Bool :=
  f.noPosterior r.finMandatoConstituyentes

/-- D.T. 8.ª 2: consecuencias de la opción del Presidente del Gobierno. -/
inductive EfectoOpcion where
  /-- Disolución por el art. 115. -/
  | disolucion
  /-- Aplicación del art. 99, con el Presidente en la situación del
  art. 101.2. -/
  | investiduraConPresidenteEnFunciones
  deriving DecidableEq, Repr

/-- D.T. 8.ª 2: efecto de la opción ejercida el día `dia` desde la
promulgación, o `none` si no puede ejercerse.

INTERPRETACIÓN: el período de treinta días se cuenta en días naturales desde
la promulgación, y la opción solo cabe "durante este período". Se rechaza que
el Presidente pueda disolver al amparo de esta disposición pasado el
período. -/
def Reglas.efectoOpcion (r : Reglas) (dia : Nat) (o : OpcionPresidente) :
    Option EfectoOpcion :=
  if dia ≤ r.plazoOpcionPresidente.cantidad && r.opcionesPresidente.contains o then
    match o with
    | .disolver => some .disolucion
    | .dimitir => some .investiduraConPresidenteEnFunciones
  else none

/-- D.T. 8.ª 3: normas que rigen unas elecciones. -/
inductive NormasElectorales where
  /-- El desarrollo legal de los arts. 68 y 69. -/
  | desarrolloLegal
  /-- Las normas vigentes con anterioridad, con las excepciones indicadas. -/
  | anteriores (excepciones : List ExcepcionElectoral)
  deriving DecidableEq, Repr

/-- D.T. 8.ª 3: normas aplicables a las elecciones. Las anteriores con sus
excepciones solo rigen si hay disolución conforme al art. 115 y no se han
desarrollado legalmente los arts. 68 y 69. -/
def Reglas.normasElecciones (r : Reglas) (disolucion115 desarrolladosArts68y69 : Bool) :
    NormasElectorales :=
  if disolucion115 && !desarrolladosArts68y69 then .anteriores r.excepcionesElectorales
  else .desarrolloLegal

/-- D.T. 8.ª 3: precepto de la Constitución al que remite cada excepción. La
edad para el voto se cita sin artículo. -/
def ExcepcionElectoral.ref : ExcepcionElectoral → Option Ref
  | .inelegibilidadesArt70 => some (art 70 1)
  | .edadDeVoto => none
  | .art69_3 => some (art 69 3)

/-! ## Primeras renovaciones del Tribunal Constitucional (D.T. 9.ª) -/

/-- D.T. 9.ª: un grupo de miembros "de la misma procedencia electiva". -/
structure Grupo where
  procedencias : List Organo
  miembros : Nat
  deriving DecidableEq, Repr

/-- D.T. 9.ª: grupos entre los que se sortea, a partir de la composición del
Tribunal por procedencias (art. 159.1, del Título IX, recibida como
parámetro). Las procedencias agrupadas forman un solo grupo; cada una de las
demás, el suyo. -/
def Reglas.gruposSorteo (r : Reglas) (composicion : List (Organo × Nat)) : List Grupo :=
  let agrupadas := r.agrupadosSorteo.map (·.1)
  ((composicion.filter fun p => !agrupadas.contains p.1).map fun p => ⟨[p.1], p.2⟩) ++
    [⟨agrupadas, (r.agrupadosSorteo.map (·.2)).sum⟩]

/-- D.T. 9.ª: ¿tiene el grupo el tamaño del que cesa y se renueva? -/
def Reglas.sorteable (r : Reglas) (g : Grupo) : Bool := g.miembros == r.tamanoGrupoSorteo

/-- D.T. 9.ª: una renovación: años desde la primera elección y grupo que
cesa. -/
structure Renovacion where
  anios : Nat
  grupo : Grupo
  deriving DecidableEq, Repr

/-- D.T. 9.ª: las dos renovaciones por sorteo. `s1` es la posición que sale en
el primer sorteo entre todos los grupos; `s2`, la que sale en el segundo
entre "los dos grupos no afectados por el sorteo anterior". Un sorteo fuera
de rango no designa a nadie. -/
def Reglas.renovaciones (r : Reglas) (grupos : List Grupo) (s1 s2 : Nat) : List Renovacion :=
  match grupos[s1]? with
  | none => []
  | some g1 =>
    ⟨r.plazoPrimerSorteo.cantidad, g1⟩ ::
      (match (grupos.eraseIdx s1)[s2]? with
        | none => []
        | some g2 => [⟨r.plazoPrimerSorteo.cantidad + r.plazoSegundoSorteo.cantidad, g2⟩])

/-- D.T. 9.ª: grupos a los que no alcanza ningún sorteo y que siguen el
art. 159.3. -/
def noSorteados (grupos : List Grupo) (s1 s2 : Nat) : List Grupo :=
  (grupos.eraseIdx s1).eraseIdx s2

/-! ## Disposición derogatoria -/

/-- D.D.: una ley anterior en un caso concreto de aplicación. -/
structure CasoLey where
  ley : LeyPrevia
  /-- Ya estaba derogada por la Ley para la Reforma Política. -/
  yaDerogada : Bool
  /-- Conserva alguna vigencia. -/
  conservaVigencia : Bool
  /-- Provincia a la que afecta el caso, si es una de las tres que nombra la
  D.D. 2. -/
  provincia : Option Provincia
  deriving DecidableEq, Repr

/-- D.D. 1 y 2: ¿se cumple la condición de la derogación en el caso? -/
def CondicionDerogacion.cumplida : CondicionDerogacion → CasoLey → Bool
  | .incondicional, _ => true
  | .siNoDerogadaYa, c => !c.yaDerogada
  | .siConservaVigencia, c => c.conservaVigencia

/-- D.D. 1 y 2: ¿alcanza la derogación al caso? Misma ley, condición cumplida
y, si la derogación tiene límite territorial, provincia incluida. -/
def Derogacion.alcanza (d : Derogacion) (c : CasoLey) : Bool :=
  d.ley == c.ley && d.condicion.cumplida c &&
  (d.provincias.isEmpty ||
    (match c.provincia with
      | some p => d.provincias.contains p
      | none => false))

/-- D.D. 1 y 2: ¿deroga expresamente la Constitución la ley en este caso? -/
def Reglas.derogadaExpresamente (r : Reglas) (c : CasoLey) : Bool :=
  r.derogadas.any (·.alcanza c)

/-- D.D.: ¿queda derogada la ley en este caso? Por derogación expresa o, si se
opone a lo establecido en la Constitución, por la cláusula general del
apartado 3. -/
def Reglas.derogada (r : Reglas) (c : CasoLey) (seOpone : Bool) : Bool :=
  r.derogadaExpresamente c || (r.clausulaDerogatoriaGeneral && seOpone)

/-! ## Disposición final -/

/-- D.F.: día de entrada en vigor, dado el de publicación en el Boletín
Oficial del Estado. -/
def Reglas.entradaEnVigor (r : Reglas) (diaPublicacion : Nat) : Nat :=
  diaPublicacion + r.diasHastaVigencia

/-- D.F.: ¿está en vigor la Constitución el día `dia`? -/
def Reglas.enVigor (r : Reglas) (diaPublicacion dia : Nat) : Bool :=
  r.entradaEnVigor diaPublicacion ≤ dia

/-! ## Consecuencias -/

/-- D.A. 1.ª: una actualización foral que no respeta la Constitución no es
válida, aunque respete el Estatuto. -/
theorem foral_dentro_de_la_constitucion :
    vigente.actualizacionForalValida (fun n => n != .constitucion) = false ∧
    vigente.actualizacionForalValida (fun n => n != .leyOrdinaria) = true := by decide

/-- D.A. 2.ª: la salvedad foral solo alcanza al Derecho privado. -/
theorem salvedad_solo_privada (s : SituacionForal) :
    vigente.aSalvoDelArt12 s = true ↔
      s.amparadaPorDerechoForal = true ∧ s.ambito = .derechoPrivado := by
  obtain ⟨a, b⟩ := s
  cases a <;> cases b <;> decide

/-- D.A. 3.ª: con las reglas vigentes, toda modificación válida tiene informe
previo de quien corresponde. -/
theorem canarias_informe_previo (m : ModificacionCanarias)
    (h : vigente.modificacionCanariasValida m) :
    m.informante = some (informanteCompetente m.comunidadConstituida) ∧
    m.informePrevio = true := by
  simp [Reglas.modificacionCanariasValida, vigente] at h
  exact h

/-- D.A. 3.ª: el informe desfavorable no impide la modificación, y el
posterior o el de quien no corresponde no la valida. -/
example :
    vigente.modificacionCanariasValida ⟨true, some .comunidadAutonoma, true, false⟩ = true ∧
    vigente.modificacionCanariasValida ⟨true, some .comunidadAutonoma, false, true⟩ = false ∧
    vigente.modificacionCanariasValida ⟨true, some .organoProvisional, true, true⟩ = false ∧
    vigente.modificacionCanariasValida ⟨false, some .organoProvisional, true, true⟩ = true ∧
    vigente.modificacionCanariasValida ⟨true, none, true, true⟩ = false := by decide

/-- D.A. 4.ª: con cualesquiera reglas, un plan válido no mantiene más
Audiencias de las existentes y parte de más de las del umbral. -/
theorem audiencias_no_crecen (r : Reglas) (p : PlanAudiencias)
    (h : r.planAudienciasValido p) :
    p.mantenidas ≤ p.existentes ∧ r.umbralAudiencias < p.existentes := by
  simp [Reglas.planAudienciasValido] at h
  exact ⟨h.1.1.2, h.1.1.1⟩

/-- D.A. 4.ª: donde solo hay una Audiencia Territorial la disposición no se
aplica. -/
theorem una_audiencia_no_basta (mantenidas : Nat) (n : Norma) (c : Bool) :
    vigente.planAudienciasValido ⟨1, mantenidas, n, c⟩ = false := by
  simp [Reglas.planAudienciasValido, vigente]

/-- D.T. 1.ª: con cualesquiera reglas, fuera de los territorios con régimen
provisional no hay sustitución de la iniciativa. -/
theorem sin_regimen_provisional_no_sustituye (r : Reglas) (v : Votacion) :
    r.sustituyeIniciativa false v = false := rfl

/-- D.T. 1.ª: la sustitución vigente exige el voto de más de la mitad de los
miembros del órgano. -/
theorem sustitucion_mayoria_absoluta (v : Votacion) (h : vigente.sustituyeIniciativa true v) :
    2 * v.aFavor > v.miembros := by
  simpa [Reglas.sustituyeIniciativa, vigente] using h

/-- D.T. 1.ª y 3.ª: antes de las primeras elecciones locales, la iniciativa
provincial solo es posible por sustitución del órgano preautonómico. -/
theorem antes_de_elecciones_solo_preautonomico (b : Bool) (v : Votacion) :
    vigente.iniciativaProvincialPosible b v false = vigente.sustituyeIniciativa b v := by
  simp [Reglas.iniciativaProvincialPosible, Reglas.iniciativaLocalAbierta, vigente]

/-- D.T. 3.ª: celebradas las elecciones locales, la iniciativa local está
abierta con cualesquiera reglas. -/
theorem iniciativa_abierta_tras_elecciones (r : Reglas) :
    r.iniciativaLocalAbierta true = true := by
  simp [Reglas.iniciativaLocalAbierta]

/-- D.T. 2.ª: con cualesquiera reglas, el acceso inmediato exige el plebiscito
pasado, el régimen provisional y la mayoría del órgano preautonómico. -/
theorem accesoInmediato_requisitos (r : Reglas) (t : TerritorioHistorico)
    (h : r.accesoInmediato t) :
    t.plebiscitoAfirmativo = true ∧ t.regimenProvisionalAlPromulgarse = true ∧
    r.mayoriaAccesoInmediato.alcanzada t.acuerdo = true := by
  simp [Reglas.accesoInmediato] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2⟩

/-- D.T. 2.ª: en el texto vigente el acceso inmediato exige además comunicarlo
al Gobierno, y la abstención del órgano preautonómico cuenta en contra. -/
example :
    vigente.accesoInmediato ⟨true, true, ⟨20, 20, 11, 9⟩, true⟩ = true ∧
    vigente.accesoInmediato ⟨true, true, ⟨20, 20, 11, 9⟩, false⟩ = false ∧
    vigente.accesoInmediato ⟨true, true, ⟨20, 15, 10, 0⟩, true⟩ = false ∧
    vigente.accesoInmediato ⟨false, true, ⟨20, 20, 20, 0⟩, true⟩ = false := by decide

/-- D.T. 5.ª: con cualesquiera reglas, una ciudad no se constituye en
Comunidad Autónoma sin autorización de las Cortes. -/
theorem ciudad_sin_autorizacion (r : Reglas) (c : Ciudad) (v : Votacion) :
    r.ciudadPuedeConstituirse c v none = false := by
  simp [Reglas.ciudadPuedeConstituirse]

/-- D.T. 5.ª: en el texto vigente hacen falta la mayoría absoluta del
Ayuntamiento y una ley orgánica. -/
theorem ciudad_requisitos (c : Ciudad) (v : Votacion) (n : Option Norma)
    (h : vigente.ciudadPuedeConstituirse c v n) :
    2 * v.aFavor > v.miembros ∧ n = some .leyOrganica := by
  simp [Reglas.ciudadPuedeConstituirse, vigente] at h
  exact ⟨h.1.2, h.2⟩

/-- D.T. 5.ª: un Ayuntamiento de 25 concejales necesita 13 votos; la ley
ordinaria no basta. -/
example :
    vigente.ciudadPuedeConstituirse .ceuta ⟨25, 25, 13, 12⟩ (some .leyOrganica) = true ∧
    vigente.ciudadPuedeConstituirse .melilla ⟨25, 25, 12, 0⟩ (some .leyOrganica) = false ∧
    vigente.ciudadPuedeConstituirse .ceuta ⟨25, 25, 25, 0⟩ (some .leyOrdinaria) = false := by
  decide

/-- D.T. 4.ª 1: con las reglas vigentes, ratifica el referéndum cuyos votos
afirmativos superan la mitad de los válidos. -/
theorem ratifica_iff (c : Consulta) :
    vigente.ratifica c = true ↔ 2 * c.afirmativos > c.validos := by
  simp [Reglas.ratifica, vigente, Consulta.comoVotacion]

/-- D.T. 4.ª 1: con votos en blanco, más síes que noes puede no bastar. -/
example : vigente.ratifica ⟨100, 48⟩ = false ∧ vigente.ratifica ⟨100, 51⟩ = true := by
  decide

/-- D.T. 4.ª: la iniciativa válida es definitiva: ningún hecho posterior la
deshace, con cualesquiera reglas. -/
theorem valida_estable (r : Reglas) (plazo : Nat) (h : HechoNavarra) :
    r.pasoNavarra plazo .valida h = .valida := by
  cases h <;> rfl

/-- D.T. 4.ª 1: mientras el referéndum sea exigido, la iniciativa solo llega a
ser válida desde una decisión del Órgano Foral ya adoptada y por un referéndum
que la ratifica. Ni el Órgano Foral solo ni el referéndum solo bastan. -/
theorem valida_exige_decision_y_referendum (r : Reglas) (plazo : Nat) (f : FaseNavarra)
    (h : HechoNavarra) (hr : r.referendumNavarra = true)
    (hv : r.pasoNavarra plazo f h = .valida) :
    f = .valida ∨ ∃ p c, f = .acordada p ∧ h = .referendum c ∧ r.ratifica c = true := by
  cases f <;> cases h <;> simp only [Reglas.pasoNavarra] at hv
  case inicial.decision => split at hv <;> cases hv
  case inicial.referendum => cases hv
  case acordada.decision => cases hv
  case acordada.referendum p c =>
    refine .inr ⟨p, c, rfl, rfl, ?_⟩
    split at hv
    · simp_all
    · cases hv
  case valida.decision => exact .inl rfl
  case valida.referendum => exact .inl rfl
  case fallida.decision => (repeat' split at hv) <;> cases hv
  case fallida.referendum => cases hv

/-- D.T. 4.ª 1: toda fase acordada procede de una votación que reunió la
mayoría del Órgano Foral, con cualesquiera reglas. -/
theorem acordada_exige_mayoria (r : Reglas) (plazo : Nat) (f : FaseNavarra)
    (h : HechoNavarra) (p : Nat) (hf : f ≠ .acordada p)
    (ha : r.pasoNavarra plazo f h = .acordada p) :
    ∃ a v, h = .decision p a v ∧ r.decisionForal v = true := by
  cases f <;> cases h <;> simp only [Reglas.pasoNavarra] at ha
  case inicial.decision p' a v =>
    split at ha
    · cases ha; exact ⟨a, v, rfl, by assumption⟩
    · cases ha
  case inicial.referendum => cases ha
  case acordada.decision => exact absurd ha hf
  case acordada.referendum => split at ha <;> cases ha
  case valida.decision => cases ha
  case valida.referendum => cases ha
  case fallida.decision q p' a v =>
    split at ha
    · split at ha
      · cases ha; exact ⟨a, v, rfl, by assumption⟩
      · cases ha
    · cases ha
  case fallida.referendum => cases ha

/-- D.T. 4.ª 2: con cualesquiera reglas, una iniciativa fallida no se
reproduce antes del plazo mínimo del art. 143: la fase no cambia. -/
theorem fallida_antes_de_plazo (r : Reglas) (plazo p p' a : Nat) (v : Votacion)
    (h : a < plazo) : r.pasoNavarra plazo (.fallida p) (.decision p' a v) = .fallida p := by
  have : r.puedeReproducirse plazo p p' a = false := by
    simp [Reglas.puedeReproducirse]; omega
  simp [Reglas.pasoNavarra, this]

/-- D.T. 4.ª 2: en el texto vigente tampoco se reproduce en el mismo período
del mandato, por muchos años que pasen. -/
theorem fallida_mismo_periodo (plazo p a : Nat) (v : Votacion) :
    vigente.pasoNavarra plazo (.fallida p) (.decision p a v) = .fallida p := by
  simp [Reglas.pasoNavarra, Reglas.puedeReproducirse, vigente]

/-- D.T. 4.ª: un recorrido completo con el plazo de cinco años del art. 143.3:
decisión y referéndum favorables dan iniciativa válida; el referéndum
contrario la hace fallar, y solo otro período del mandato pasados cinco años
permite repetirla. -/
example :
    vigente.recorridoNavarra 5
      [.decision 1 0 ⟨50, 50, 26, 24⟩, .referendum ⟨1000, 501⟩] = .valida ∧
    vigente.recorridoNavarra 5
      [.decision 1 0 ⟨50, 50, 26, 24⟩, .referendum ⟨1000, 500⟩] = .fallida 1 ∧
    vigente.recorridoNavarra 5
      [.decision 1 0 ⟨50, 50, 26, 24⟩, .referendum ⟨1000, 500⟩,
       .decision 2 4 ⟨50, 50, 50, 0⟩] = .fallida 1 ∧
    vigente.recorridoNavarra 5
      [.decision 1 0 ⟨50, 50, 26, 24⟩, .referendum ⟨1000, 500⟩,
       .decision 2 5 ⟨50, 50, 50, 0⟩, .referendum ⟨1000, 600⟩] = .valida ∧
    vigente.recorridoNavarra 5 [.referendum ⟨1000, 1000⟩] = .inicial := by decide

/-- D.T. 6.ª: en una lista no decreciente la cabeza no supera a ningún
elemento posterior. -/
theorem noDecreciente_cons (a : Nat) (l : List Nat) (h : ∀ x ∈ l, a ≤ x)
    (ho : noDecreciente l) : noDecreciente (a :: l) = true := by
  cases l with
  | nil => rfl
  | cons b t => simp [noDecreciente, h b, ho]

/-- D.T. 6.ª: ningún plazo empieza antes de que la Comisión quede libre. -/
theorem iniciosPlazo_cota (r : Reglas) (h : r.plazoDesdeFinEstudioAnterior = true)
    (ps : List (Nat × Nat)) : ∀ libre, ∀ x ∈ r.iniciosPlazo libre ps, libre ≤ x := by
  induction ps with
  | nil => intro libre x hx; simp [Reglas.iniciosPlazo] at hx
  | cons p t ih =>
    intro libre x hx
    obtain ⟨e, s⟩ := p
    simp only [Reglas.iniciosPlazo, h, ite_true, List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact Nat.le_max_right ..
    · have := ih _ x hx
      have : libre ≤ max e libre := Nat.le_max_right ..
      omega

/-- D.T. 6.ª: los plazos de la Comisión no se solapan: cada uno empieza
cuando ha terminado el estudio del proyecto anterior, de modo que los inicios
se suceden en el orden de dictamen. Vale para cualesquiera reglas que
mantengan el cómputo sucesivo. -/
theorem iniciosPlazo_sucesivos (r : Reglas) (h : r.plazoDesdeFinEstudioAnterior = true)
    (ps : List (Nat × Nat)) : ∀ libre, noDecreciente (r.iniciosPlazo libre ps) = true := by
  induction ps with
  | nil => intro libre; rfl
  | cons p t ih =>
    intro libre
    obtain ⟨e, s⟩ := p
    simp only [Reglas.iniciosPlazo, h, ite_true]
    refine noDecreciente_cons _ _ (fun x hx => ?_) (ih _)
    have := iniciosPlazo_cota r h t _ x hx
    omega

/-- D.T. 6.ª: tres proyectos que entran los días 0, 10 y 20 con estudios de
60, 30 y 45 días: los plazos empiezan los días 0, 60 y 90. Dictaminar el
tercero antes que el segundo no respeta el orden de entrada. -/
example :
    vigente.iniciosPlazo 0 [(0, 60), (10, 30), (20, 45)] = [0, 60, 90] ∧
    vigente.ordenDictamenValido [1, 2, 3] = true ∧
    vigente.ordenDictamenValido [1, 3, 2] = false := by decide

/-- D.T. 7.ª: la disolución no se revierte con el paso del tiempo, con
cualesquiera reglas. -/
theorem disuelto_mono (r : Reglas) (s : SituacionOrganismo) (k : Nat) (h : r.disuelto s) :
    r.disuelto { s with aniosTranscurridos := s.aniosTranscurridos + k } = true := by
  simp only [Reglas.disuelto, List.any_eq_true] at *
  obtain ⟨c, hc, hcc⟩ := h
  refine ⟨c, hc, ?_⟩
  cases c <;> simp_all [Reglas.causaConcurre]
  omega

/-- D.T. 7.ª c): con las reglas vigentes, el organismo que ejerció el derecho
de la D.T. 1.ª, no ha visto fracasar la iniciativa y no ha sido sustituido por
órganos estatutarios no se disuelve por el mero paso del tiempo. -/
theorem ejercido_no_disuelve (anios : Nat) :
    vigente.disuelto ⟨false, false, true, anios⟩ = false := by
  simp [Reglas.disuelto, Reglas.causaConcurre, vigente]

/-- D.T. 7.ª c): sin ejercer el derecho, el organismo se disuelve exactamente
al cumplirse los tres años. -/
theorem no_ejercido_disuelve (anios : Nat) :
    vigente.disuelto ⟨false, false, false, anios⟩ = true ↔ anios ≥ 3 := by
  simp [Reglas.disuelto, Reglas.causaConcurre, vigente]

/-- D.T. 8.ª 1: el 15 de junio de 1981 es el último día admisible del mandato
de las Cámaras constituyentes. -/
example :
    vigente.mandatoConstituyentesAdmisible ⟨1981, 6, 15⟩ = true ∧
    vigente.mandatoConstituyentesAdmisible ⟨1981, 6, 16⟩ = false ∧
    vigente.mandatoConstituyentesAdmisible ⟨1979, 12, 31⟩ = true := by decide

/-- D.T. 8.ª 2: con cualesquiera reglas, pasado el período no cabe opción. -/
theorem opcion_fuera_de_plazo (r : Reglas) (dia : Nat) (o : OpcionPresidente)
    (h : dia > r.plazoOpcionPresidente.cantidad) : r.efectoOpcion dia o = none := by
  have : ¬ dia ≤ r.plazoOpcionPresidente.cantidad := by omega
  simp [Reglas.efectoOpcion, this]

/-- D.T. 8.ª 2: en el texto vigente, dentro de los treinta días la disolución
lleva al art. 115 y la dimisión al art. 99 con el Presidente en funciones. -/
theorem opcion_en_plazo (dia : Nat) (h : dia ≤ 30) :
    vigente.efectoOpcion dia .disolver = some .disolucion ∧
    vigente.efectoOpcion dia .dimitir = some .investiduraConPresidenteEnFunciones := by
  simp [Reglas.efectoOpcion, vigente, h]

/-- D.T. 8.ª 3: con cualesquiera reglas, sin disolución o con los arts. 68 y
69 desarrollados no rigen las normas anteriores. -/
theorem normas_anteriores_solo_si (r : Reglas) (d l : Bool) (es : List ExcepcionElectoral)
    (h : r.normasElecciones d l = .anteriores es) :
    d = true ∧ l = false ∧ es = r.excepcionesElectorales := by
  cases d <;> cases l <;> simp [Reglas.normasElecciones] at h
  exact ⟨rfl, rfl, h.symm⟩

/-- D.T. 9.ª: la composición del Tribunal por procedencias según el
art. 159.1 (cuatro del Congreso, cuatro del Senado, dos del Gobierno y dos del
Consejo General del Poder Judicial). Es un dato del Título IX, copiado aquí
solo para enunciar los teoremas; las funciones lo reciben como parámetro. -/
def composicion159 : List (Organo × Nat) :=
  [(.congreso, 4), (.senado, 4), (.gobierno, 2), (.consejoGeneralPoderJudicial, 2)]

/-- D.T. 9.ª: tres grupos de cuatro: Congreso, Senado, y Gobierno con Consejo
General del Poder Judicial. -/
theorem grupos_vigentes :
    vigente.gruposSorteo composicion159 =
      [⟨[.congreso], 4⟩, ⟨[.senado], 4⟩,
       ⟨[.gobierno, .consejoGeneralPoderJudicial], 4⟩] ∧
    (vigente.gruposSorteo composicion159).all vigente.sorteable = true := by decide

/-- D.T. 9.ª: salga lo que salga en los dos sorteos, hay dos renovaciones, a
los tres y a los seis años, de grupos distintos de cuatro miembros, y queda
exactamente un grupo sin sortear, distinto de los otros dos. -/
theorem sorteos_renuevan_por_terceras_partes :
    (List.range 3).all (fun s1 => (List.range 2).all fun s2 =>
      match vigente.renovaciones (vigente.gruposSorteo composicion159) s1 s2,
        noSorteados (vigente.gruposSorteo composicion159) s1 s2 with
      | [⟨a1, g1⟩, ⟨a2, g2⟩], [g3] =>
        a1 == 3 && a2 == 6 && g1 != g2 && g1 != g3 && g2 != g3 &&
          vigente.sorteable g1 && vigente.sorteable g2 && vigente.sorteable g3
      | _, _ => false) = true := by decide

/-- D.T. 9.ª: con cualesquiera reglas hay a lo sumo dos renovaciones por
sorteo. -/
theorem renovaciones_a_lo_sumo_dos (r : Reglas) (gs : List Grupo) (s1 s2 : Nat) :
    (r.renovaciones gs s1 s2).length ≤ 2 := by
  simp only [Reglas.renovaciones]
  split
  · simp
  · split <;> simp

/-- D.T. 9.ª: el primer sorteo siempre designa a uno de los grupos, con
cualesquiera reglas. -/
theorem primer_sorteo_entre_los_grupos (r : Reglas) (gs : List Grupo) (s1 s2 : Nat)
    (x : Renovacion) (h : (r.renovaciones gs s1 s2).head? = some x) : x.grupo ∈ gs := by
  simp only [Reglas.renovaciones] at h
  split at h
  · simp at h
  · rename_i g1 hg
    simp at h
    subst h
    exact List.mem_of_getElem? hg

/-- D.D. 1: la Ley para la Reforma Política queda derogada en todo caso. -/
theorem reforma_politica_derogada (ya vig : Bool) (p : Option Provincia) :
    vigente.derogadaExpresamente ⟨.reformaPolitica, ya, vig, p⟩ = true := by
  cases ya <;> cases vig <;> cases p <;> first | decide | (rename_i q; cases q <;> decide)

/-- D.D. 1: las leyes fundamentales que la Ley para la Reforma Política ya
había derogado no son alcanzadas por la derogación expresa. -/
example :
    vigente.derogadaExpresamente ⟨.fueroEspanoles, true, false, none⟩ = false ∧
    vigente.derogadaExpresamente ⟨.fueroEspanoles, false, true, none⟩ = true ∧
    vigente.derogadaExpresamente ⟨.organicaEstado, false, true, none⟩ = true := by decide

/-- D.D. 2: las Leyes de 1839 y 1876 se derogan solo en lo que afecte a
Álava, Guipúzcoa y Vizcaya y conserve vigencia. -/
example :
    vigente.derogadaExpresamente ⟨.ley1839, false, true, some .alava⟩ = true ∧
    vigente.derogadaExpresamente ⟨.ley1876, false, true, some .vizcaya⟩ = true ∧
    vigente.derogadaExpresamente ⟨.ley1839, false, true, none⟩ = false ∧
    vigente.derogadaExpresamente ⟨.ley1876, false, false, some .guipuzcoa⟩ = false := by
  decide

/-- D.D. 3: con cualesquiera reglas que mantengan la cláusula general, toda
disposición que se oponga a la Constitución queda derogada. -/
theorem opuesta_derogada (r : Reglas) (c : CasoLey) (h : r.clausulaDerogatoriaGeneral = true) :
    r.derogada c true = true := by
  simp [Reglas.derogada, h]

/-- D.D.: una disposición que la derogatoria no nombra y que no se opone a la
Constitución sigue vigente. -/
theorem no_opuesta_no_nombrada_subsiste (ya vig : Bool) (p : Option Provincia) :
    vigente.derogada ⟨.otra, ya, vig, p⟩ false = false := by
  cases ya <;> cases vig <;> cases p <;> first | decide | (rename_i q; cases q <;> decide)

/-- D.D. 1 y 2: diez derogaciones expresas, ocho del apartado 1 y dos del
apartado 2, todas de leyes anteriores a la última que se deroga. -/
theorem derogadas_vigentes :
    vigente.derogadas.length = 10 ∧
    (vigente.derogadas.filter (·.provincias.isEmpty)).length = 8 ∧
    vigente.derogadas.all (·.fecha.noPosterior ⟨1977, 1, 4⟩) = true := by decide

/-- D.F.: la Constitución entra en vigor el mismo día de su publicación. -/
theorem vigor_el_dia_de_publicacion (d : Nat) :
    vigente.entradaEnVigor d = d ∧ vigente.enVigor d d = true := by
  simp [Reglas.entradaEnVigor, Reglas.enVigor, vigente]

/-- D.F.: con cualesquiera reglas, la Constitución no está en vigor antes de
su publicación y, una vez en vigor, lo sigue estando. -/
theorem vigor_no_antes_y_estable (r : Reglas) (pub d k : Nat) (h : r.enVigor pub d) :
    pub ≤ d ∧ r.enVigor pub (d + k) = true := by
  simp only [Reglas.enVigor, Reglas.entradaEnVigor] at *
  have h' := of_decide_eq_true h
  exact ⟨by omega, decide_eq_true (by omega)⟩

/-! ## Invariantes -/

/-- La mayoría es alcanzable en órganos de 1 a 40 miembros. -/
def alcanzableSiempre (m : Mayoria) : Bool :=
  (List.range 40).all fun n => m.alcanzable (n + 1)

/-- Propiedades de las disposiciones que el comprobador vigila ante una
enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "regimen_foral_en_la_constitucion"
    descripcion := "La actualización del régimen foral se hace dentro de la Constitución."
    articulos := [adicional 1]
    vale := fun r => r.marcoActualizacionForal.contains .constitucion },
  { nombre := "canarias_informe_previo"
    descripcion := "Sin informe previo de quien corresponde no se modifica el régimen económico y fiscal canario."
    articulos := [adicional 3]
    vale := fun r => !r.modificacionCanariasValida ⟨true, none, false, false⟩ &&
      !r.modificacionCanariasValida ⟨true, some .comunidadAutonoma, false, true⟩ &&
      r.modificacionCanariasValida ⟨true, some .comunidadAutonoma, true, true⟩ &&
      r.modificacionCanariasValida ⟨false, some .organoProvisional, true, true⟩ },
  { nombre := "audiencias_mas_de_una"
    descripcion := "La D.A. 4.ª solo opera donde hay más de una Audiencia Territorial y por Estatuto."
    articulos := [adicional 4]
    vale := fun r => decide (1 ≤ r.umbralAudiencias) &&
      !r.planAudienciasValido ⟨1, 1, r.normaAudiencias, true⟩ &&
      r.normaAudiencias == .estatutoAutonomia },
  { nombre := "mayorias_alcanzables"
    descripcion := "Las mayorías de las transitorias pueden reunirse en órganos de cualquier tamaño."
    articulos := [transitoria 1, transitoria 2, transitoria 4 1, transitoria 5]
    vale := fun r => alcanzableSiempre r.mayoriaSustitucion &&
      alcanzableSiempre r.mayoriaAccesoInmediato &&
      alcanzableSiempre r.mayoriaOrganoForal &&
      alcanzableSiempre r.mayoriaReferendumNavarra &&
      alcanzableSiempre r.mayoriaAyuntamiento },
  { nombre := "preautonomicos_misma_mayoria"
    descripcion := "Los órganos preautonómicos deciden por la misma mayoría, al menos absoluta, en las D.T. 1.ª y 2.ª."
    articulos := [transitoria 1, transitoria 2]
    vale := fun r => r.mayoriaSustitucion == r.mayoriaAccesoInmediato &&
      r.mayoriaSustitucion.exigeAlMenos .absoluta },
  { nombre := "navarra_decision_y_referendum"
    descripcion := "La incorporación de Navarra exige decisión del Órgano Foral y referéndum; ninguno basta solo."
    articulos := [transitoria 4 1]
    vale := fun r => r.referendumNavarra &&
      r.recorridoNavarra 5 [.decision 1 0 ⟨50, 50, 50, 0⟩] != .valida &&
      r.recorridoNavarra 5 [.referendum ⟨100, 100⟩] != .valida &&
      r.recorridoNavarra 5 [.decision 1 0 ⟨50, 50, 50, 0⟩, .referendum ⟨100, 100⟩]
        == .valida },
  { nombre := "navarra_reproduccion_limitada"
    descripcion := "La iniciativa fallida no se reproduce en el mismo período ni antes del plazo mínimo del art. 143."
    articulos := [transitoria 4 2, art 143 3]
    vale := fun r => !r.puedeReproducirse 5 1 1 10 && !r.puedeReproducirse 5 1 2 4 &&
      r.puedeReproducirse 5 1 2 5 && r.plazoMinimoReproduccion.precepto == .art 143 },
  { nombre := "ceuta_y_melilla_doble_llave"
    descripcion := "Ceuta y Melilla necesitan acuerdo municipal y ley orgánica; ninguno basta solo."
    articulos := [transitoria 5, art 144]
    vale := fun r => [Ciudad.ceuta, .melilla].all fun c =>
      r.ciudadPuedeConstituirse c ⟨25, 25, 25, 0⟩ (some .leyOrganica) &&
      !r.ciudadPuedeConstituirse c ⟨25, 25, 25, 0⟩ none &&
      !r.ciudadPuedeConstituirse c ⟨25, 25, 0, 25⟩ (some .leyOrganica) },
  { nombre := "disolucion_por_plazo_coherente"
    descripcion := "El plazo de la D.T. 7.ª c) es positivo: no disuelve de inmediato al organismo que aún puede ejercer el derecho de la D.T. 1.ª."
    articulos := [transitoria 7, transitoria 1]
    vale := fun r => decide (0 < r.plazoEjercicioDT1.cantidad) &&
      !r.disuelto ⟨false, false, false, 0⟩ &&
      r.disuelto ⟨false, false, false, r.plazoEjercicioDT1.cantidad⟩ },
  { nombre := "opcion_del_presidente"
    descripcion := "El Presidente dispone de un período positivo y de las dos opciones, disolver o dimitir."
    articulos := [transitoria 8 2, art 99, art 115]
    vale := fun r => decide (0 < r.plazoOpcionPresidente.cantidad) &&
      r.efectoOpcion 0 .disolver == some .disolucion &&
      r.efectoOpcion 0 .dimitir == some .investiduraConPresidenteEnFunciones },
  { nombre := "sorteo_tc_grupos_iguales"
    descripcion := "Las procedencias agrupadas suman el tamaño del grupo que se sortea, y los dos sorteos están separados en el tiempo."
    articulos := [transitoria 9, art 159 1, art 159 3]
    vale := fun r => (r.agrupadosSorteo.map (·.2)).sum == r.tamanoGrupoSorteo &&
      decide (0 < r.tamanoGrupoSorteo) && decide (0 < r.plazoPrimerSorteo.cantidad) &&
      decide (0 < r.plazoSegundoSorteo.cantidad) },
  { nombre := "derogatoria_sin_repetidos"
    descripcion := "Ninguna ley se deroga dos veces y se mantiene la cláusula derogatoria general."
    articulos := [⟨.derogatoria, 1⟩, ⟨.derogatoria, 2⟩, ⟨.derogatoria, 3⟩]
    vale := fun r => r.clausulaDerogatoriaGeneral &&
      r.derogadas.all fun d => (r.derogadas.map (·.ley)).count d.ley == 1 },
  { nombre := "vigor_el_dia_de_publicacion"
    descripcion := "La Constitución está en vigor el mismo día de su publicación."
    articulos := [⟨.final, 0⟩]
    vale := fun r => r.enVigor 0 0 }
]

/-- El texto vigente cumple todos los invariantes de las disposiciones. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

/-- Preceptos de este módulo: preámbulo y disposiciones adicionales,
transitorias, derogatoria y final. -/
def suyo : Precepto → Bool
  | .preambulo | .adicional _ | .transitoria _ | .derogatoria | .final => true
  | .art _ => false

def cobertura : List Cobertura := [
  ⟨⟨.preambulo, 0⟩, .declarativo
    "Fórmula de promulgación y declaración de voluntad de la Nación española, sin regla evaluable. Se registran los deseos y las seis proclamaciones."
    [``Reglas.deseos, ``Reglas.proclamaciones]⟩,
  ⟨adicional 1, .formalizado [``Reglas.amparoDerechosHistoricos,
    ``Reglas.marcoActualizacionForal, ``Reglas.actualizacionForalValida]⟩,
  ⟨adicional 2, .formalizado [``Reglas.ambitosSalvedadForal, ``Reglas.aSalvoDelArt12]⟩,
  ⟨adicional 3, .formalizado [``Reglas.informeCanariasExigido, ``informanteCompetente,
    ``Reglas.modificacionCanariasValida]⟩,
  ⟨adicional 4, .formalizado [``Reglas.umbralAudiencias, ``Reglas.planAudienciasValido]⟩,
  ⟨transitoria 1, .formalizado [``Reglas.mayoriaSustitucion, ``Reglas.sustituyeIniciativa,
    ``Reglas.iniciativaProvincialPosible]⟩,
  ⟨transitoria 2, .formalizado [``Reglas.mayoriaAccesoInmediato, ``Reglas.accesoInmediato,
    ``Reglas.formaAccesoInmediato, ``Reglas.elaboracionEstatutoDT2]⟩,
  ⟨transitoria 3, .formalizado [``Reglas.iniciativaLocalDiferida,
    ``Reglas.iniciativaLocalAbierta]⟩,
  ⟨transitoria 4 1, .formalizado [``Reglas.decisionForal, ``Reglas.ratifica,
    ``Reglas.pasoNavarra]⟩,
  ⟨transitoria 4 2, .formalizado [``Reglas.puedeReproducirse, ``Reglas.pasoNavarra]⟩,
  ⟨transitoria 5, .formalizado [``Reglas.ciudades, ``Reglas.ciudadPuedeConstituirse]⟩,
  ⟨transitoria 6, .formalizado [``Reglas.ordenDictamenValido, ``Reglas.iniciosPlazo,
    ``Reglas.plazoComision]⟩,
  ⟨transitoria 7, .formalizado [``Reglas.causasDisolucion, ``Reglas.causaConcurre,
    ``Reglas.disuelto]⟩,
  ⟨transitoria 8 1, .formalizado [``Reglas.finMandatoConstituyentes,
    ``Reglas.mandatoConstituyentesAdmisible]⟩,
  ⟨transitoria 8 2, .formalizado [``Reglas.plazoOpcionPresidente, ``Reglas.efectoOpcion]⟩,
  ⟨transitoria 8 3, .formalizado [``Reglas.excepcionesElectorales,
    ``Reglas.normasElecciones, ``ExcepcionElectoral.ref]⟩,
  ⟨transitoria 9, .formalizado [``Reglas.gruposSorteo, ``Reglas.sorteable,
    ``Reglas.renovaciones, ``noSorteados]⟩,
  ⟨⟨.derogatoria, 1⟩, .formalizado [``Reglas.derogadas, ``Derogacion.alcanza,
    ``Reglas.derogadaExpresamente]⟩,
  ⟨⟨.derogatoria, 2⟩, .formalizado [``Reglas.derogadas, ``Derogacion.alcanza,
    ``Reglas.derogadaExpresamente]⟩,
  ⟨⟨.derogatoria, 3⟩, .formalizado [``Reglas.clausulaDerogatoriaGeneral,
    ``Reglas.derogada]⟩,
  ⟨⟨.final, 0⟩, .formalizado [``Reglas.diasHastaVigencia, ``Reglas.entradaEnVigor,
    ``Reglas.enVigor, ``Reglas.publicacionDemasLenguas]⟩
]

#guard coberturaCompleta suyo cobertura

end CE78.Disposiciones
