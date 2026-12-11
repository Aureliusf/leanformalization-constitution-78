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

/-- ¿Se ha cumplido el plazo `p` cuando ha transcurrido el tiempo `t`?

INTERPRETACIÓN: un plazo se compara con el tiempo transcurrido expresado en la
unidad en que el texto lo fija ("tres años", "treinta días"). Un tiempo dado
en otra unidad no es comparable y no cumple el plazo. Se rechaza convertir
entre unidades (años a días, meses a días), que exigiría reglas de cómputo
civil que la Constitución no contiene. -/
def plazoCumplido (p t : Plazo) : Bool :=
  t.unidad == p.unidad && decide (p.cantidad ≤ t.cantidad)

/-- ¿Sigue abierto el plazo `p` cuando ha transcurrido el tiempo `t`? Misma
regla de unidades que `plazoCumplido`; el último día del plazo queda dentro. -/
def dentroDePlazo (p t : Plazo) : Bool :=
  t.unidad == p.unidad && decide (t.cantidad ≤ p.cantidad)

/-- Suma de dos plazos sucesivos, si se expresan en la misma unidad. -/
def sumaPlazos (a b : Plazo) : Option Plazo :=
  if a.unidad = b.unidad then some ⟨a.cantidad + b.cantidad, a.unidad⟩ else none

/-- Plazos que fija el resto de la Constitución, por el apartado que los
contiene. Las disposiciones que remiten a un plazo de otro Título lo buscan
aquí por su referencia. -/
abbrev TablaPlazos := Ref → Option Plazo

/-- Una cita que baja más allá del apartado: letra e inciso dentro de él. -/
structure Selector where
  ref : Ref
  letra : Option Char := none
  /-- Ordinal del inciso dentro de la letra o del apartado. -/
  inciso : Option Nat := none
  deriving DecidableEq, Repr

/-- D.T. 2.ª: quién convoca la asamblea que elabora el proyecto de Estatuto.
El art. 151.2 encarga la convocatoria al Gobierno; la D.T. 2.ª, al órgano
colegiado preautonómico. -/
inductive Convocante where
  | gobierno
  | organoPreautonomico
  deriving DecidableEq, Repr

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
  /-- D.A. 4.ª: el reparto ha de quedar "dentro de la unidad e independencia"
  del poder judicial. -/
  audienciasDentroDeUnidad : Bool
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
  /-- D.T. 2.ª: quién convoca la elaboración del proyecto ("a convocatoria
  del órgano colegiado preautonómico"). -/
  convocanteEstatutoDT2 : Convocante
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
  /-- D.T. 8.ª 1: órganos cuyas funciones y competencias asumen las Cámaras
  que aprobaron la Constitución ("respectivamente, para el Congreso y el
  Senado"). -/
  organosAsumidos : List Organo
  /-- D.T. 8.ª 2: precepto del que la promulgación se considera supuesto de
  aplicación ("A los efectos de lo establecido en el artículo 99"). -/
  supuestoPromulgacion : Ref
  /-- D.T. 8.ª 2: el Presidente del Gobierno del momento asume las funciones
  y competencias que la Constitución establece para el cargo. -/
  presidenteAsumeFunciones : Bool
  /-- D.T. 8.ª 2: precepto que da la facultad de disolver ("la facultad que
  le reconoce el artículo 115"). -/
  facultadDisolucion : Ref
  /-- D.T. 8.ª 2: situación en que queda el Presidente que dimite ("la
  situación prevista en el apartado 2 del artículo 101"). -/
  situacionTrasDimision : Ref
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
  /-- D.T. 9.ª: número de sorteos: el de los tres años y el que se hace "del
  mismo modo" pasados otros tres. -/
  sorteosTransitorios : Nat
  /-- D.T. 9.ª: precepto que rige las renovaciones después ("A partir de
  entonces se estará a lo establecido en el número 3 del artículo 159"). -/
  regimenTrasSorteos : Ref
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
  audienciasDentroDeUnidad := true
  mayoriaSustitucion := .absoluta
  mayoriaAccesoInmediato := .absoluta
  comunicacionAlGobierno := true
  formaAccesoInmediato := art 148 2
  elaboracionEstatutoDT2 := art 151 2
  convocanteEstatutoDT2 := .organoPreautonomico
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
  organosAsumidos := [.congreso, .senado]
  supuestoPromulgacion := art 99
  presidenteAsumeFunciones := true
  facultadDisolucion := art 115
  situacionTrasDimision := art 101 2
  plazoOpcionPresidente := dias 30
  opcionesPresidente := [.disolver, .dimitir]
  excepcionesElectorales := [.inelegibilidadesArt70, .edadDeVoto, .art69_3]
  plazoPrimerSorteo := anios 3
  plazoSegundoSorteo := anios 3
  tamanoGrupoSorteo := 4
  agrupadosSorteo := [(.gobierno, 2), (.consejoGeneralPoderJudicial, 2)]
  sorteosTransitorios := 2
  regimenTrasSorteos := art 159 3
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
con sede en su Comunidad. Las Audiencias y las competencias se identifican
por un número. -/
structure PlanAudiencias where
  /-- Audiencias Territoriales con sede en la Comunidad. -/
  existentes : List Nat
  /-- Audiencias que el Estatuto mantiene. -/
  mantenidas : List Nat
  /-- Reparto de competencias: cada par `(competencia, audiencia)` atribuye
  una competencia a una Audiencia. -/
  reparto : List (Nat × Nat)
  /-- Clase de la norma que lo dispone. -/
  norma : Norma
  /-- Clases de norma a cuyas previsiones se ajusta el plan. Hecho de
  entrada: el contenido de esas normas no está en la Constitución. -/
  conformeCon : List Norma
  /-- El reparto queda dentro de la unidad e independencia del poder
  judicial. Juicio de textura abierta, recibido como hecho de entrada. -/
  dentroDeUnidadEIndependencia : Bool
  deriving DecidableEq, Repr

/-- La lista no repite ningún número. -/
def sinRepetir (l : List Nat) : Bool := l.all fun x => l.count x == 1

/-- D.A. 4.ª: ¿distribuye el plan las competencias entre las Audiencias
mantenidas? Cada competencia va a una sola Audiencia, toda Audiencia que
recibe competencias es una de las mantenidas y ninguna mantenida queda sin
competencias.

INTERPRETACIÓN: "distribuyendo las competencias entre ellas" reparte entre
las Audiencias mantenidas, y solo entre ellas, sin atribuir la misma
competencia a dos. Se rechaza que el Estatuto mantenga una Audiencia vacía de
competencias o atribuya competencias a una que no mantiene. -/
def PlanAudiencias.repartoValido (p : PlanAudiencias) : Bool :=
  sinRepetir (p.reparto.map (·.1)) &&
  p.reparto.all (fun c => p.mantenidas.contains c.2) &&
  p.mantenidas.all (fun a => p.reparto.any (·.2 == a))

/-- D.A. 4.ª: ¿puede el Estatuto mantener así las Audiencias Territoriales?
Ha de haber más de las del umbral, mantenerse solo Audiencias existentes,
disponerlo la norma competente, repartir las competencias entre las
mantenidas, ajustarse a la clase de norma que fija `limiteAudiencias` y quedar
dentro de la unidad e independencia del poder judicial.

INTERPRETACIÓN: "podrán mantener las existentes" permite conservar, no crear.
Se rechaza que el Estatuto pueda añadir Audiencias a las que ya tenían sede
en la Comunidad.

INTERPRETACIÓN: "siempre de conformidad con lo previsto en la ley orgánica
del poder judicial" exige la conformidad con una norma de esa clase, que las
reglas nombran en `limiteAudiencias`; que el plan se ajusta a ella es un hecho
de entrada. Se rechaza dar por buena la conformidad con otra clase de norma,
como una ley ordinaria o el propio Estatuto. -/
def Reglas.planAudienciasValido (r : Reglas) (p : PlanAudiencias) : Bool :=
  decide (r.umbralAudiencias < p.existentes.length) &&
  sinRepetir p.existentes && sinRepetir p.mantenidas &&
  p.mantenidas.all (p.existentes.contains ·) &&
  p.norma == r.normaAudiencias && p.repartoValido &&
  p.conformeCon.contains r.limiteAudiencias &&
  (!r.audienciasDentroDeUnidad || p.dentroDeUnidadEIndependencia)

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

/-- D.T. 2.ª: ¿es válida la convocatoria para elaborar el proyecto de
Estatuto del territorio? Solo si el territorio puede acceder de inmediato y
convoca quien la disposición señala.

INTERPRETACIÓN: "de acuerdo con lo establecido en el artículo 151, número 2,
a convocatoria del órgano colegiado preautonómico" sustituye al convocante
del art. 151.2 (el Gobierno) y deja igual el resto del procedimiento. Se
rechaza que el Gobierno conserve la convocatoria junto al órgano
preautonómico. -/
def Reglas.convocatoriaEstatutoValida (r : Reglas) (t : TerritorioHistorico)
    (convocante : Convocante) : Bool :=
  r.accesoInmediato t && convocante == r.convocanteEstatutoDT2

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

/-- D.T. 4.ª 2: ¿puede reproducirse una iniciativa adoptada en el período
`anterior` y que no prosperó? `transcurrido` es el tiempo pasado desde el
fracaso. El plazo mínimo no es de esta disposición: se busca en `plazos` por
la referencia que guardan las reglas (`plazoMinimoReproduccion`, el
art. 143.3, del Título VIII).

INTERPRETACIÓN: "solamente [...] en distinto período del mandato [...], y en
todo caso, cuando haya transcurrido el plazo mínimo" acumula las dos
condiciones. Se rechaza que baste una de ellas.

INTERPRETACIÓN: si el precepto al que se remite no fija ningún plazo, la
condición "cuando haya transcurrido el plazo mínimo que establece" no puede
cumplirse y la iniciativa no se reproduce. Se rechaza entender que la
remisión vacía deja la reproducción sin límite temporal. -/
def Reglas.puedeReproducirse (r : Reglas) (plazos : TablaPlazos)
    (anterior actual : Nat) (transcurrido : Plazo) : Bool :=
  (!r.distintoPeriodoExigido || anterior != actual) &&
  (match plazos r.plazoMinimoReproduccion with
    | some p => plazoCumplido p transcurrido
    | none => false)

/-- D.T. 4.ª: fases de la iniciativa de incorporación de Navarra. -/
inductive FaseNavarra where
  /-- Nunca se ha intentado. -/
  | inicial
  /-- El Órgano Foral la adoptó en el período indicado; falta el referéndum. -/
  | acordada (periodo : Nat)
  /-- Iniciativa válida: adoptada y, si las reglas lo exigen, ratificada. -/
  | valida
  /-- No prosperó. `periodoIniciativa` es el período del mandato en que el
  Órgano Foral votó la iniciativa; `periodoFracaso`, aquel en que fracasó (el
  mismo si no reunió la mayoría, el del referéndum si este no la ratificó). -/
  | fallida (periodoIniciativa periodoFracaso : Nat)
  deriving DecidableEq, Repr

/-- D.T. 4.ª: hechos que mueven la iniciativa. -/
inductive HechoNavarra where
  /-- Votación del Órgano Foral en un período de su mandato, pasado el tiempo
  `transcurrido` desde el último fracaso. -/
  | decision (periodo : Nat) (transcurrido : Plazo) (v : Votacion)
  /-- Referéndum convocado al efecto, celebrado en el período indicado del
  mandato del Órgano Foral. -/
  | referendum (periodo : Nat) (c : Consulta)
  deriving DecidableEq, Repr

/-- D.T. 4.ª 1: fase a la que lleva una votación del Órgano Foral en el
período `p`. Sin mayoría, la iniciativa no prospera. Con ella, queda pendiente
de referéndum si las reglas exigen ratificación, y es válida sin más si no la
exigen. -/
def Reglas.trasDecision (r : Reglas) (p : Nat) (v : Votacion) : FaseNavarra :=
  if r.decisionForal v then (if r.referendumNavarra then .acordada p else .valida)
  else .fallida p p

/-- D.T. 4.ª: transición de la iniciativa de Navarra. La decisión del Órgano
Foral la deja acordada, válida o fallida; el referéndum la valida o la hace
fallar; tras un fracaso solo cuenta una nueva decisión si puede reproducirse.

INTERPRETACIÓN: la iniciativa "no prospera" tanto si el Órgano Foral no reúne
la mayoría como si el referéndum no la ratifica. Se rechaza que solo el
referéndum negativo abra los límites del apartado 2.

INTERPRETACIÓN: "en distinto período del mandato del Órgano Foral" se mide
contra el período en que el Órgano Foral adoptó la iniciativa fracasada
(`periodoIniciativa`), porque la iniciativa es un acto suyo ("la iniciativa
corresponde al Órgano Foral") y el referéndum solo la ratifica. Se rechaza
medirlo contra el período en que se celebró el referéndum
(`periodoFracaso`), que la fase conserva para que la otra lectura pueda
evaluarse. -/
def Reglas.pasoNavarra (r : Reglas) (plazos : TablaPlazos) :
    FaseNavarra → HechoNavarra → FaseNavarra
  | .inicial, .decision p _ v => r.trasDecision p v
  | .acordada p, .referendum q c =>
    if !r.referendumNavarra || r.ratifica c then .valida else .fallida p q
  | .fallida p q, .decision p' t v =>
    if r.puedeReproducirse plazos p p' t then r.trasDecision p' v else .fallida p q
  | f, _ => f

/-- D.T. 4.ª: fase tras una sucesión de hechos. -/
def Reglas.recorridoNavarra (r : Reglas) (plazos : TablaPlazos) (hs : List HechoNavarra) :
    FaseNavarra :=
  hs.foldl (r.pasoNavarra plazos) .inicial

/-- D.T. 4.ª 2: el plazo del art. 143.3 ("pasados cinco años"). Es un dato del
Título VIII, copiado aquí solo para enunciar teoremas e invariantes; las
funciones reciben la tabla de plazos como parámetro. -/
def plazos143 : TablaPlazos := fun ref => if ref = art 143 3 then some (anios 5) else none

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

/-- Cómputo civil de plazos: día en que vence un plazo que empieza el día
dado. La Constitución no dice cómo se cuentan los meses; quien evalúa aporta
la regla. -/
abbrev Calendario := Nat → Plazo → Nat

/-- D.T. 6.ª: el plazo del art. 151 para un proyecto: día en que empieza y
día en que vence. -/
structure ComputoPlazo where
  inicio : Nat
  vence : Nat
  deriving DecidableEq, Repr

/-- D.T. 6.ª: cómputo del plazo de la Comisión para cada proyecto. El plazo
(`plazoComision`) corre desde el inicio que da `iniciosPlazo`, no desde la
entrada del proyecto. -/
def Reglas.computosPlazo (r : Reglas) (cal : Calendario) (libreDesde : Nat)
    (proyectos : List (Nat × Nat)) : List ComputoPlazo :=
  (r.iniciosPlazo libreDesde proyectos).map fun i => ⟨i, cal i r.plazoComision⟩

/-- D.T. 6.ª: ¿cae el día dentro del plazo ya iniciado? -/
def ComputoPlazo.enPlazo (c : ComputoPlazo) (dia : Nat) : Bool :=
  decide (c.inicio ≤ dia) && decide (dia ≤ c.vence)

/-- Calendario de ejemplo, con meses de treinta días, para los casos
concretos. No es una regla del texto. -/
def calendarioDeEjemplo : Calendario := fun dia p => dia + 30 * p.cantidad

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
  /-- Tiempo transcurrido del plazo de la letra c). -/
  transcurrido : Plazo
  deriving DecidableEq, Repr

/-- D.T. 7.ª: ¿concurre la causa en la situación?

INTERPRETACIÓN (letra c): el texto no dice desde cuándo corren los tres años;
el modelo recibe el tiempo transcurrido y no fija el día inicial. El organismo
se considera disuelto al cumplirse el plazo sin haber ejercido el derecho. Se
rechaza exigir que el plazo se haya superado en más. -/
def Reglas.causaConcurre (r : Reglas) (s : SituacionOrganismo) : CausaDisolucion → Bool
  | .organosEstatutariosConstituidos => s.organosEstatutariosConstituidos
  | .iniciativaFracasada => s.iniciativaFracasada
  | .derechoNoEjercidoEnPlazo =>
    !s.ejercioDerechoDT1 && plazoCumplido r.plazoEjercicioDT1 s.transcurrido

/-- D.T. 7.ª: ¿se considera disuelto el organismo? -/
def Reglas.disuelto (r : Reglas) (s : SituacionOrganismo) : Bool :=
  r.causasDisolucion.any (r.causaConcurre s)

/-! ## Primeras Cortes y primer Gobierno (D.T. 8.ª) -/

/-- D.T. 8.ª 1: ¿sigue en la fecha `f` el mandato de las Cámaras que aprobaron
la Constitución dentro de su límite? -/
def Reglas.mandatoConstituyentesAdmisible (r : Reglas) (f : Fecha) : Bool :=
  f.noPosterior r.finMandatoConstituyentes

/-- D.T. 8.ª 1: ¿ejercen en la fecha `f` las Cámaras que aprobaron la
Constitución las funciones y competencias del órgano `o`? Solo tras la
entrada en vigor, para los órganos que las reglas nombran y dentro del límite
de su mandato.

INTERPRETACIÓN: "respectivamente, para el Congreso y el Senado" hace
corresponder cada Cámara con su homónima; el modelo registra los órganos
cuyas funciones se asumen y no cuál de las dos Cámaras asume cada una. Se
rechaza que las Cámaras constituyentes asuman funciones de otros órganos o
las conserven pasado el límite del mandato. -/
def Reglas.constituyentesEjercen (r : Reglas) (constitucionEnVigor : Bool) (f : Fecha)
    (o : Organo) : Bool :=
  constitucionEnVigor && r.organosAsumidos.contains o &&
    r.mandatoConstituyentesAdmisible f

/-- D.T. 8.ª 2: precepto cuya aplicación procede cuando ha pasado el tiempo
`transcurrido` desde la promulgación: el del supuesto, mientras dure el
período, y ninguno después. -/
def Reglas.aplicacionAbierta (r : Reglas) (transcurrido : Plazo) : Option Ref :=
  if dentroDePlazo r.plazoOpcionPresidente transcurrido then some r.supuestoPromulgacion
  else none

/-- D.T. 8.ª 2: consecuencias de la opción del Presidente del Gobierno. -/
inductive EfectoOpcion where
  /-- Disolución, por la facultad del precepto indicado (art. 115). -/
  | disolucion (facultad : Ref)
  /-- Aplicación del precepto `aplica` (art. 99), con el Presidente en la
  situación del precepto `situacion` (art. 101.2). -/
  | investiduraConPresidenteEnFunciones (aplica situacion : Ref)
  deriving DecidableEq, Repr

/-- D.T. 8.ª 2: efecto de la opción ejercida cuando ha pasado el tiempo
`transcurrido` desde la promulgación, o `none` si no puede ejercerse.

INTERPRETACIÓN: el período de treinta días se cuenta en días naturales desde
la promulgación, y la opción solo cabe "durante este período". Se rechaza que
el Presidente pueda disolver al amparo de esta disposición pasado el
período.

INTERPRETACIÓN: la opción la tiene el Presidente "que asumirá las funciones y
competencias que para dicho cargo establece la Constitución": la facultad del
art. 115 y la dimisión del art. 101 son del cargo, y el Presidente del momento
las ejerce porque asume el cargo. Se rechaza que la disposición le dé la
opción al margen de esa asunción. -/
def Reglas.efectoOpcion (r : Reglas) (transcurrido : Plazo) (o : OpcionPresidente) :
    Option EfectoOpcion :=
  match r.aplicacionAbierta transcurrido with
  | none => none
  | some supuesto =>
    if r.presidenteAsumeFunciones && r.opcionesPresidente.contains o then
      match o with
      | .disolver => some (.disolucion r.facultadDisolucion)
      | .dimitir => some (.investiduraConPresidenteEnFunciones supuesto r.situacionTrasDimision)
    else none

/-- D.T. 8.ª 3: normas que rigen unas elecciones. -/
inductive NormasElectorales where
  /-- La disposición no se aplica: no hay disolución conforme al art. 115. -/
  | noAplicable
  /-- El desarrollo legal de los arts. 68 y 69. -/
  | desarrolloLegal
  /-- Las normas vigentes con anterioridad, con las excepciones indicadas. -/
  | anteriores (excepciones : List ExcepcionElectoral)
  deriving DecidableEq, Repr

/-- D.T. 8.ª 3: normas aplicables a las elecciones. Sin disolución conforme al
art. 115 la disposición no se aplica. Con disolución, rigen las normas
anteriores con sus excepciones si no se han desarrollado legalmente los
arts. 68 y 69, y ese desarrollo si existe.

INTERPRETACIÓN: "En caso de disolución [...] y si no se hubiera desarrollado
legalmente" pone dos condiciones; faltando la primera el apartado no dice
nada sobre las normas electorales, y el resultado es `noAplicable`. Se rechaza
deducir de él que, sin disolución, rige el desarrollo legal. -/
def Reglas.normasElecciones (r : Reglas) (disolucion115 desarrolladosArts68y69 : Bool) :
    NormasElectorales :=
  if !disolucion115 then .noAplicable
  else if desarrolladosArts68y69 then .desarrolloLegal
  else .anteriores r.excepcionesElectorales

/-- D.T. 8.ª 3: lugar exacto de la Constitución al que remite cada excepción.
"El inciso segundo de la letra b) del apartado 1 del artículo 70" se conserva
con su letra y su inciso. La edad para el voto se cita sin artículo. -/
def ExcepcionElectoral.selector : ExcepcionElectoral → Option Selector
  | .inelegibilidadesArt70 => some ⟨art 70 1, some 'b', some 2⟩
  | .edadDeVoto => none
  | .art69_3 => some ⟨art 69 3, none, none⟩

/-- D.T. 8.ª 3: apartado de la Constitución en que está lo que cada excepción
cita. Es menos preciso que `ExcepcionElectoral.selector`. -/
def ExcepcionElectoral.ref (e : ExcepcionElectoral) : Option Ref :=
  e.selector.map (·.ref)

/-! ## Primeras renovaciones del Tribunal Constitucional (D.T. 9.ª) -/

/-- D.T. 9.ª: un grupo de miembros "de la misma procedencia electiva". -/
structure Grupo where
  procedencias : List Organo
  miembros : Nat
  deriving DecidableEq, Repr

/-- D.T. 9.ª: grupos entre los que se sortea, a partir de la composición del
Tribunal por procedencias (art. 159.1, del Título IX, recibida como
parámetro). Las procedencias agrupadas forman un solo grupo, con los miembros
que la composición les da; cada una de las demás, el suyo. -/
def Reglas.gruposSorteo (r : Reglas) (composicion : List (Organo × Nat)) : List Grupo :=
  let agrupadas := r.agrupadosSorteo.map (·.1)
  ((composicion.filter fun p => !agrupadas.contains p.1).map fun p => ⟨[p.1], p.2⟩) ++
    [⟨agrupadas, ((composicion.filter fun p => agrupadas.contains p.1).map (·.2)).sum⟩]

/-- D.T. 9.ª: ¿coincide la composición con las cuotas que la regla transitoria
da por supuestas? Cada procedencia agrupada ha de figurar en la composición
con el número de miembros que la disposición nombra ("los dos designados a
propuesta del Gobierno y [...] los dos" del Consejo General del Poder
Judicial).

INTERPRETACIÓN: la agrupación es de "los dos" y "los dos": la disposición
supone esas cuotas y no vale para otras que sumen lo mismo (tres y uno). Se
rechaza comparar solo la suma del grupo agrupado. -/
def Reglas.cuotasConformes (r : Reglas) (composicion : List (Organo × Nat)) : Bool :=
  r.agrupadosSorteo.all fun a => composicion.contains a

/-- D.T. 9.ª: ¿tiene el grupo el tamaño del que cesa y se renueva? -/
def Reglas.sorteable (r : Reglas) (g : Grupo) : Bool := g.miembros == r.tamanoGrupoSorteo

/-- D.T. 9.ª: ¿puede sortearse con esta composición? Las cuotas agrupadas son
las de la regla transitoria y todos los grupos tienen el tamaño exigido. -/
def Reglas.sorteoValido (r : Reglas) (composicion : List (Organo × Nat)) : Bool :=
  r.cuotasConformes composicion && (r.gruposSorteo composicion).all r.sorteable

/-- D.T. 9.ª: una renovación: tiempo desde la primera elección y grupo que
cesa. -/
structure Renovacion where
  desdePrimeraEleccion : Plazo
  grupo : Grupo
  deriving DecidableEq, Repr

/-- D.T. 9.ª: los sorteos entre unos grupos dados. `s1` es la posición que
sale en el primer sorteo entre todos los grupos; `s2`, la que sale en el
segundo entre "los dos grupos no afectados por el sorteo anterior". No se
sortea si algún grupo no tiene el tamaño exigido; un sorteo fuera de rango no
designa a nadie; el segundo solo tiene fecha si los dos plazos se expresan en
la misma unidad; y no hay más sorteos que `sorteosTransitorios`. -/
def Reglas.sortea (r : Reglas) (grupos : List Grupo) (s1 s2 : Nat) : List Renovacion :=
  if grupos.all r.sorteable then
    List.take r.sorteosTransitorios
      (match grupos[s1]? with
        | none => []
        | some g1 =>
          Renovacion.mk r.plazoPrimerSorteo g1 ::
            (match (grupos.eraseIdx s1)[s2]?,
                sumaPlazos r.plazoPrimerSorteo r.plazoSegundoSorteo with
              | some g2, some t => [Renovacion.mk t g2]
              | _, _ => []))
  else []

/-- D.T. 9.ª: las renovaciones por sorteo de un Tribunal con la composición
dada. Antes de sortear se comprueba que las cuotas son las de la regla
transitoria; si no lo son, no hay sorteo. -/
def Reglas.renovaciones (r : Reglas) (composicion : List (Organo × Nat)) (s1 s2 : Nat) :
    List Renovacion :=
  if r.cuotasConformes composicion then r.sortea (r.gruposSorteo composicion) s1 s2 else []

/-- D.T. 9.ª: grupos a los que no alcanza ningún sorteo y que siguen el
art. 159.3. -/
def noSorteados (grupos : List Grupo) (s1 s2 : Nat) : List Grupo :=
  (grupos.eraseIdx s1).eraseIdx s2

/-- D.T. 9.ª: cómo se renueva el Tribunal. -/
inductive RegimenRenovacion where
  /-- Por el sorteo de la disposición transitoria. -/
  | sorteoTransitorio
  /-- Por el régimen ordinario del precepto indicado. -/
  | ordinario (ref : Ref)
  deriving DecidableEq, Repr

/-- D.T. 9.ª: régimen de la siguiente renovación cuando ya se han celebrado
`sorteosCelebrados` sorteos. Agotados los sorteos transitorios, "se estará a
lo establecido en el número 3 del artículo 159". -/
def Reglas.regimenRenovacion (r : Reglas) (sorteosCelebrados : Nat) : RegimenRenovacion :=
  if sorteosCelebrados < r.sorteosTransitorios then .sorteoTransitorio
  else .ordinario r.regimenTrasSorteos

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

/-- D.A. 4.ª: con cualesquiera reglas, un plan válido solo mantiene
Audiencias existentes, parte de más de las del umbral y se ajusta a la clase
de norma que las reglas fijan como límite. -/
theorem audiencias_no_crecen (r : Reglas) (p : PlanAudiencias)
    (h : r.planAudienciasValido p) :
    (∀ a ∈ p.mantenidas, a ∈ p.existentes) ∧ r.umbralAudiencias < p.existentes.length ∧
    r.limiteAudiencias ∈ p.conformeCon := by
  simp [Reglas.planAudienciasValido] at h
  exact ⟨h.1.1.1.1.2, h.1.1.1.1.1.1.1, h.1.2⟩

/-- D.A. 4.ª: donde solo hay una Audiencia Territorial la disposición no se
aplica. -/
theorem una_audiencia_no_basta (p : PlanAudiencias) (h : p.existentes.length ≤ 1) :
    vigente.planAudienciasValido p = false := by
  have : ¬ 1 < p.existentes.length := by omega
  simp [Reglas.planAudienciasValido, vigente, this]

/-- D.A. 4.ª: dos Audiencias existentes, las dos mantenidas por Estatuto con
las competencias repartidas y conforme a la ley orgánica: válido. No lo es si
la conformidad es solo con una ley ordinaria, si queda fuera de la unidad del
poder judicial, si una competencia va a una Audiencia no mantenida, si una
mantenida queda sin competencias o si se mantiene una que no existía. Y el
límite se lee de las reglas: cambiarlo cambia el resultado. -/
example :
    vigente.planAudienciasValido
      ⟨[1, 2], [1, 2], [(10, 1), (11, 2)], .estatutoAutonomia, [.leyOrganica], true⟩ = true ∧
    vigente.planAudienciasValido
      ⟨[1, 2], [1, 2], [(10, 1), (11, 2)], .estatutoAutonomia, [.leyOrdinaria], true⟩ = false ∧
    vigente.planAudienciasValido
      ⟨[1, 2], [1, 2], [(10, 1), (11, 2)], .estatutoAutonomia, [.leyOrganica], false⟩ = false ∧
    vigente.planAudienciasValido
      ⟨[1, 2], [1], [(10, 1), (11, 2)], .estatutoAutonomia, [.leyOrganica], true⟩ = false ∧
    vigente.planAudienciasValido
      ⟨[1, 2], [1, 2], [(10, 1), (11, 1)], .estatutoAutonomia, [.leyOrganica], true⟩ = false ∧
    vigente.planAudienciasValido
      ⟨[1, 2], [1, 3], [(10, 1), (11, 3)], .estatutoAutonomia, [.leyOrganica], true⟩ = false ∧
    { vigente with limiteAudiencias := .leyOrdinaria }.planAudienciasValido
      ⟨[1, 2], [1, 2], [(10, 1), (11, 2)], .estatutoAutonomia, [.leyOrganica], true⟩ = false := by
  decide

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

/-- D.T. 2.ª: en el texto vigente el proyecto de Estatuto se elabora a
convocatoria del órgano preautonómico, no del Gobierno, y solo si el
territorio puede acceder de inmediato. -/
example :
    vigente.convocatoriaEstatutoValida ⟨true, true, ⟨20, 20, 11, 9⟩, true⟩
      .organoPreautonomico = true ∧
    vigente.convocatoriaEstatutoValida ⟨true, true, ⟨20, 20, 11, 9⟩, true⟩ .gobierno = false ∧
    vigente.convocatoriaEstatutoValida ⟨false, true, ⟨20, 20, 11, 9⟩, true⟩
      .organoPreautonomico = false := by decide

/-- D.T. 2.ª: con cualesquiera reglas, una convocatoria válida es la del
convocante que las reglas señalan para un territorio con acceso inmediato. -/
theorem convocatoria_requisitos (r : Reglas) (t : TerritorioHistorico) (c : Convocante)
    (h : r.convocatoriaEstatutoValida t c) :
    r.accesoInmediato t = true ∧ c = r.convocanteEstatutoDT2 := by
  simpa [Reglas.convocatoriaEstatutoValida] using h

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
theorem valida_estable (r : Reglas) (plazos : TablaPlazos) (h : HechoNavarra) :
    r.pasoNavarra plazos .valida h = .valida := by
  cases h <;> rfl

/-- D.T. 4.ª 1: mientras el referéndum sea exigido, la iniciativa solo llega a
ser válida desde una decisión del Órgano Foral ya adoptada y por un referéndum
que la ratifica. Ni el Órgano Foral solo ni el referéndum solo bastan. -/
theorem valida_exige_decision_y_referendum (r : Reglas) (plazos : TablaPlazos)
    (f : FaseNavarra) (h : HechoNavarra) (hr : r.referendumNavarra = true)
    (hv : r.pasoNavarra plazos f h = .valida) :
    f = .valida ∨ ∃ p q c, f = .acordada p ∧ h = .referendum q c ∧ r.ratifica c = true := by
  cases f <;> cases h <;> simp only [Reglas.pasoNavarra, Reglas.trasDecision, hr] at hv
  case inicial.decision => (repeat' split at hv) <;> simp_all
  case inicial.referendum => cases hv
  case acordada.decision => cases hv
  case acordada.referendum p q c =>
    refine .inr ⟨p, q, c, rfl, rfl, ?_⟩
    split at hv
    · simp_all
    · cases hv
  case valida.decision => exact .inl rfl
  case valida.referendum => exact .inl rfl
  case fallida.decision => (repeat' split at hv) <;> simp_all
  case fallida.referendum => cases hv

/-- D.T. 4.ª 1: si las reglas no exigen ratificación, la decisión del Órgano
Foral por la mayoría exigida da iniciativa válida sin esperar referéndum
alguno, con cualesquiera reglas. -/
theorem sin_referendum_decision_basta (r : Reglas) (plazos : TablaPlazos) (p : Nat)
    (t : Plazo) (v : Votacion) (hr : r.referendumNavarra = false)
    (hd : r.decisionForal v = true) :
    r.pasoNavarra plazos .inicial (.decision p t v) = .valida := by
  simp [Reglas.pasoNavarra, Reglas.trasDecision, hr, hd]

/-- D.T. 4.ª 1: lo mismo en la reiteración: sin ratificación exigida, la
decisión aprobada que puede reproducirse da iniciativa válida. -/
theorem sin_referendum_reiteracion_basta (r : Reglas) (plazos : TablaPlazos)
    (p q p' : Nat) (t : Plazo) (v : Votacion) (hr : r.referendumNavarra = false)
    (hp : r.puedeReproducirse plazos p p' t = true) (hd : r.decisionForal v = true) :
    r.pasoNavarra plazos (.fallida p q) (.decision p' t v) = .valida := by
  simp [Reglas.pasoNavarra, Reglas.trasDecision, hr, hd, hp]

/-- D.T. 4.ª 1: sin ratificación exigida, la decisión aprobada no queda
esperando un referéndum; con ella exigida, sí. -/
example :
    { vigente with referendumNavarra := false }.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩] = .valida ∧
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩] = .acordada 1 := by decide

/-- D.T. 4.ª 1: toda fase acordada procede de una votación que reunió la
mayoría del Órgano Foral, con cualesquiera reglas. -/
theorem acordada_exige_mayoria (r : Reglas) (plazos : TablaPlazos) (f : FaseNavarra)
    (h : HechoNavarra) (p : Nat) (hf : f ≠ .acordada p)
    (ha : r.pasoNavarra plazos f h = .acordada p) :
    ∃ t v, h = .decision p t v ∧ r.decisionForal v = true := by
  cases f <;> cases h <;> simp only [Reglas.pasoNavarra, Reglas.trasDecision] at ha
  case inicial.decision p' t v =>
    split at ha
    · split at ha
      · cases ha; exact ⟨t, v, rfl, by assumption⟩
      · cases ha
    · cases ha
  case inicial.referendum => cases ha
  case acordada.decision => exact absurd ha hf
  case acordada.referendum => split at ha <;> cases ha
  case valida.decision => cases ha
  case valida.referendum => cases ha
  case fallida.decision q q' p' t v =>
    split at ha
    · split at ha
      · split at ha
        · cases ha; exact ⟨t, v, rfl, by assumption⟩
        · cases ha
      · cases ha
    · cases ha
  case fallida.referendum => cases ha

/-- D.T. 4.ª 2: con cualesquiera reglas, una iniciativa fallida no se
reproduce antes del plazo mínimo que fija el precepto al que las reglas
remiten: la fase no cambia. -/
theorem fallida_antes_de_plazo (r : Reglas) (plazos : TablaPlazos) (pl t : Plazo)
    (p q p' : Nat) (v : Votacion) (hp : plazos r.plazoMinimoReproduccion = some pl)
    (h : t.cantidad < pl.cantidad) :
    r.pasoNavarra plazos (.fallida p q) (.decision p' t v) = .fallida p q := by
  have : r.puedeReproducirse plazos p p' t = false := by
    simp [Reglas.puedeReproducirse, hp, plazoCumplido]; omega
  simp [Reglas.pasoNavarra, this]

/-- D.T. 4.ª 2: con cualesquiera reglas, si el precepto al que remiten no fija
plazo, la iniciativa fallida no se reproduce. -/
theorem fallida_sin_plazo_de_remision (r : Reglas) (plazos : TablaPlazos) (t : Plazo)
    (p q p' : Nat) (v : Votacion) (hp : plazos r.plazoMinimoReproduccion = none) :
    r.pasoNavarra plazos (.fallida p q) (.decision p' t v) = .fallida p q := by
  simp [Reglas.pasoNavarra, Reglas.puedeReproducirse, hp]

/-- D.T. 4.ª 2: en el texto vigente tampoco se reproduce en el mismo período
del mandato en que se adoptó la iniciativa fallida, por mucho tiempo que pase
y cualquiera que sea el período en que fracasó. -/
theorem fallida_mismo_periodo (plazos : TablaPlazos) (p q : Nat) (t : Plazo) (v : Votacion) :
    vigente.pasoNavarra plazos (.fallida p q) (.decision p t v) = .fallida p q := by
  simp [Reglas.pasoNavarra, Reglas.puedeReproducirse, vigente]

/-- D.T. 4.ª 2: el plazo mínimo es el del precepto al que remiten las reglas.
Con el art. 143.3 bastan cinco años; cuatro años no bastan, ni sesenta meses,
que no se expresan en la unidad del plazo; y si las reglas remitieran a un
apartado sin plazo, no habría reproducción. -/
example :
    vigente.puedeReproducirse plazos143 1 2 (anios 5) = true ∧
    vigente.puedeReproducirse plazos143 1 2 (anios 4) = false ∧
    vigente.puedeReproducirse plazos143 1 2 (meses 60) = false ∧
    vigente.puedeReproducirse plazos143 1 1 (anios 10) = false ∧
    { vigente with plazoMinimoReproduccion := art 143 2 }.puedeReproducirse plazos143 1 2
      (anios 5) = false := by decide

/-- D.T. 4.ª: un recorrido completo con el plazo de cinco años del art. 143.3:
decisión y referéndum favorables dan iniciativa válida; el referéndum
contrario la hace fallar, y solo otro período del mandato pasados cinco años
permite repetirla. Un referéndum sin decisión previa no mueve nada. -/
example :
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩, .referendum 1 ⟨1000, 501⟩] = .valida ∧
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩, .referendum 1 ⟨1000, 500⟩] = .fallida 1 1 ∧
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩, .referendum 1 ⟨1000, 500⟩,
       .decision 2 (anios 4) ⟨50, 50, 50, 0⟩] = .fallida 1 1 ∧
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩, .referendum 1 ⟨1000, 500⟩,
       .decision 2 (anios 5) ⟨50, 50, 50, 0⟩, .referendum 2 ⟨1000, 600⟩] = .valida ∧
    vigente.recorridoNavarra plazos143 [.referendum 1 ⟨1000, 1000⟩] = .inicial := by decide

/-- D.T. 4.ª 2: referéndum celebrado cuando el mandato ya ha cambiado. La
iniciativa se adoptó en el período 1 y fracasó en el referéndum del período 2;
la fase guarda los dos. Rige el de la iniciativa: pasados cinco años, el
Órgano Foral del período 2 puede reproducirla, y el del período 1 no podría. -/
example :
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩, .referendum 2 ⟨1000, 500⟩] = .fallida 1 2 ∧
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩, .referendum 2 ⟨1000, 500⟩,
       .decision 2 (anios 5) ⟨50, 50, 50, 0⟩] = .acordada 2 ∧
    vigente.recorridoNavarra plazos143
      [.decision 1 (anios 0) ⟨50, 50, 26, 24⟩, .referendum 2 ⟨1000, 500⟩,
       .decision 1 (anios 5) ⟨50, 50, 50, 0⟩] = .fallida 1 2 := by decide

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

/-- D.T. 6.ª: el cómputo de cada plazo arranca del inicio calculado y vence
según el plazo de las reglas, con cualesquiera reglas y calendario. -/
theorem computosPlazo_desde_inicio (r : Reglas) (cal : Calendario) (libre : Nat)
    (ps : List (Nat × Nat)) :
    r.computosPlazo cal libre ps =
      (r.iniciosPlazo libre ps).map fun i => ⟨i, cal i r.plazoComision⟩ := rfl

/-- D.T. 6.ª: el segundo proyecto entra el día 10, pero su plazo de dos meses
corre desde el día 60, en que la Comisión termina el primero: vence el 120 y
no el 70. El día 100 está en plazo; el 50, anterior al inicio, y el 121 no. -/
example :
    vigente.computosPlazo calendarioDeEjemplo 0 [(0, 60), (10, 30)] =
      [⟨0, 60⟩, ⟨60, 120⟩] ∧
    (ComputoPlazo.mk 60 120).enPlazo 100 = true ∧
    (ComputoPlazo.mk 60 120).enPlazo 50 = false ∧
    (ComputoPlazo.mk 60 120).enPlazo 121 = false := by decide

/-- D.T. 7.ª: la disolución no se revierte con el paso del tiempo, con
cualesquiera reglas. -/
theorem disuelto_mono (r : Reglas) (s : SituacionOrganismo) (k : Nat) (h : r.disuelto s) :
    r.disuelto { s with
      transcurrido := ⟨s.transcurrido.cantidad + k, s.transcurrido.unidad⟩ } = true := by
  simp only [Reglas.disuelto, List.any_eq_true] at *
  obtain ⟨c, hc, hcc⟩ := h
  refine ⟨c, hc, ?_⟩
  cases c <;> simp_all [Reglas.causaConcurre, plazoCumplido]
  omega

/-- D.T. 7.ª c): con las reglas vigentes, el organismo que ejerció el derecho
de la D.T. 1.ª, no ha visto fracasar la iniciativa y no ha sido sustituido por
órganos estatutarios no se disuelve por el mero paso del tiempo. -/
theorem ejercido_no_disuelve (t : Plazo) :
    vigente.disuelto ⟨false, false, true, t⟩ = false := by
  simp [Reglas.disuelto, Reglas.causaConcurre, vigente]

/-- D.T. 7.ª c): sin ejercer el derecho, el organismo se disuelve exactamente
al cumplirse los tres años. -/
theorem no_ejercido_disuelve (n : Nat) :
    vigente.disuelto ⟨false, false, false, anios n⟩ = true ↔ n ≥ 3 := by
  simp [Reglas.disuelto, Reglas.causaConcurre, vigente, plazoCumplido]

/-- D.T. 7.ª c): el plazo se mide en su unidad. Tres años lo cumplen; tres
meses o tres días, que llevan la misma cantidad en otra unidad, no. -/
example :
    vigente.disuelto ⟨false, false, false, anios 3⟩ = true ∧
    vigente.disuelto ⟨false, false, false, meses 3⟩ = false ∧
    vigente.disuelto ⟨false, false, false, dias 3⟩ = false := by decide

/-- D.T. 8.ª 1: el 15 de junio de 1981 es el último día admisible del mandato
de las Cámaras constituyentes. -/
example :
    vigente.mandatoConstituyentesAdmisible ⟨1981, 6, 15⟩ = true ∧
    vigente.mandatoConstituyentesAdmisible ⟨1981, 6, 16⟩ = false ∧
    vigente.mandatoConstituyentesAdmisible ⟨1979, 12, 31⟩ = true := by decide

/-- D.T. 8.ª 1: en vigor la Constitución, las Cámaras constituyentes ejercen
las funciones del Congreso y del Senado hasta el 15 de junio de 1981; no
después, no antes de la entrada en vigor y no las de otro órgano. -/
example :
    vigente.constituyentesEjercen true ⟨1979, 1, 10⟩ .congreso = true ∧
    vigente.constituyentesEjercen true ⟨1981, 6, 15⟩ .senado = true ∧
    vigente.constituyentesEjercen true ⟨1981, 6, 16⟩ .congreso = false ∧
    vigente.constituyentesEjercen false ⟨1978, 12, 1⟩ .congreso = false ∧
    vigente.constituyentesEjercen true ⟨1979, 1, 10⟩ .gobierno = false := by decide

/-- D.T. 8.ª 1: con cualesquiera reglas, las Cámaras constituyentes solo
ejercen funciones de un órgano que las reglas nombran, con la Constitución en
vigor y dentro del límite de su mandato. -/
theorem constituyentes_requisitos (r : Reglas) (v : Bool) (f : Fecha) (o : Organo)
    (h : r.constituyentesEjercen v f o) :
    v = true ∧ o ∈ r.organosAsumidos ∧ r.mandatoConstituyentesAdmisible f = true := by
  simp [Reglas.constituyentesEjercen] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-- D.T. 8.ª 2: en el texto vigente la promulgación abre la aplicación del
art. 99 durante treinta días, contados en días. -/
theorem promulgacion_abre_art99 (n : Nat) :
    vigente.aplicacionAbierta (dias n) = if n ≤ 30 then some (art 99) else none := by
  by_cases h : n ≤ 30 <;> simp [Reglas.aplicacionAbierta, dentroDePlazo, vigente, h]

/-- D.T. 8.ª 2: con cualesquiera reglas, fuera del período no cabe opción. -/
theorem opcion_fuera_de_plazo (r : Reglas) (t : Plazo) (o : OpcionPresidente)
    (h : dentroDePlazo r.plazoOpcionPresidente t = false) : r.efectoOpcion t o = none := by
  simp [Reglas.efectoOpcion, Reglas.aplicacionAbierta, h]

/-- D.T. 8.ª 2: con cualesquiera reglas, si el Presidente no asumiera las
funciones del cargo no tendría la opción. -/
theorem opcion_exige_asumir_funciones (r : Reglas) (t : Plazo) (o : OpcionPresidente)
    (h : r.presidenteAsumeFunciones = false) : r.efectoOpcion t o = none := by
  simp only [Reglas.efectoOpcion, h]
  split <;> simp

/-- D.T. 8.ª 2: en el texto vigente, dentro de los treinta días la disolución
se apoya en el art. 115 y la dimisión abre el art. 99 con el Presidente en la
situación del art. 101.2. -/
theorem opcion_en_plazo (n : Nat) (h : n ≤ 30) :
    vigente.efectoOpcion (dias n) .disolver = some (.disolucion (art 115)) ∧
    vigente.efectoOpcion (dias n) .dimitir =
      some (.investiduraConPresidenteEnFunciones (art 99) (art 101 2)) := by
  simp [Reglas.efectoOpcion, Reglas.aplicacionAbierta, dentroDePlazo, vigente, h]

/-- D.T. 8.ª 2: el período se mide en días: el día 31 ya no cabe la opción, y
"un mes" no es una medida del período. -/
example :
    vigente.efectoOpcion (dias 30) .disolver = some (.disolucion (art 115)) ∧
    vigente.efectoOpcion (dias 31) .disolver = none ∧
    vigente.efectoOpcion (meses 1) .dimitir = none := by decide

/-- D.T. 8.ª 3: con cualesquiera reglas, sin disolución o con los arts. 68 y
69 desarrollados no rigen las normas anteriores. -/
theorem normas_anteriores_solo_si (r : Reglas) (d l : Bool) (es : List ExcepcionElectoral)
    (h : r.normasElecciones d l = .anteriores es) :
    d = true ∧ l = false ∧ es = r.excepcionesElectorales := by
  cases d <;> cases l <;> simp [Reglas.normasElecciones] at h
  exact ⟨rfl, rfl, h.symm⟩

/-- D.T. 8.ª 3: con cualesquiera reglas, sin disolución la disposición no se
aplica, estén o no desarrollados los arts. 68 y 69. -/
theorem sin_disolucion_no_aplicable (r : Reglas) (l : Bool) :
    r.normasElecciones false l = .noAplicable := by
  simp [Reglas.normasElecciones]

/-- D.T. 8.ª 3: la excepción de inelegibilidades remite al inciso segundo de
la letra b) del art. 70.1, no a todo el apartado. -/
theorem selector_inelegibilidades :
    ExcepcionElectoral.inelegibilidadesArt70.selector =
      some ⟨art 70 1, some 'b', some 2⟩ ∧
    ExcepcionElectoral.inelegibilidadesArt70.ref = some (art 70 1) ∧
    ExcepcionElectoral.edadDeVoto.selector = none := by decide

/-- D.T. 9.ª: la composición del Tribunal por procedencias según el
art. 159.1 (cuatro del Congreso, cuatro del Senado, dos del Gobierno y dos del
Consejo General del Poder Judicial). Es un dato del Título IX, copiado aquí
solo para enunciar los teoremas; las funciones lo reciben como parámetro. -/
def composicion159 : List (Organo × Nat) :=
  [(.congreso, 4), (.senado, 4), (.gobierno, 2), (.consejoGeneralPoderJudicial, 2)]

/-- D.T. 9.ª: tres grupos de cuatro: Congreso, Senado, y Gobierno con Consejo
General del Poder Judicial; la composición del art. 159.1 admite el sorteo. -/
theorem grupos_vigentes :
    vigente.gruposSorteo composicion159 =
      [⟨[.congreso], 4⟩, ⟨[.senado], 4⟩,
       ⟨[.gobierno, .consejoGeneralPoderJudicial], 4⟩] ∧
    (vigente.gruposSorteo composicion159).all vigente.sorteable = true ∧
    vigente.sorteoValido composicion159 = true := by decide

/-- D.T. 9.ª: con tres miembros del Gobierno y uno del Consejo el grupo
agrupado también suma cuatro, pero no son "los dos" y "los dos" de la
disposición: las cuotas no son conformes y no hay sorteo. Tampoco lo hay con
un grupo que no tenga cuatro miembros. -/
example :
    vigente.cuotasConformes
      [(.congreso, 4), (.senado, 4), (.gobierno, 3), (.consejoGeneralPoderJudicial, 1)]
      = false ∧
    vigente.sorteoValido
      [(.congreso, 4), (.senado, 4), (.gobierno, 3), (.consejoGeneralPoderJudicial, 1)]
      = false ∧
    vigente.renovaciones
      [(.congreso, 4), (.senado, 4), (.gobierno, 3), (.consejoGeneralPoderJudicial, 1)] 0 0
      = [] ∧
    vigente.sortea [⟨[.congreso], 1⟩] 0 0 = [] ∧
    vigente.sorteoValido
      [(.congreso, 5), (.senado, 3), (.gobierno, 2), (.consejoGeneralPoderJudicial, 2)]
      = false := by decide

/-- D.T. 9.ª: salga lo que salga en los dos sorteos, hay dos renovaciones, a
los tres y a los seis años, de grupos distintos de cuatro miembros, y queda
exactamente un grupo sin sortear, distinto de los otros dos. -/
theorem sorteos_renuevan_por_terceras_partes :
    (List.range 3).all (fun s1 => (List.range 2).all fun s2 =>
      match vigente.renovaciones composicion159 s1 s2,
        noSorteados (vigente.gruposSorteo composicion159) s1 s2 with
      | [⟨a1, g1⟩, ⟨a2, g2⟩], [g3] =>
        a1 == anios 3 && a2 == anios 6 && g1 != g2 && g1 != g3 && g2 != g3 &&
          vigente.sorteable g1 && vigente.sorteable g2 && vigente.sorteable g3
      | _, _ => false) = true := by decide

/-- D.T. 9.ª: con cualesquiera reglas no hay más renovaciones por sorteo que
sorteos transitorios, y nunca más de dos. -/
theorem renovaciones_a_lo_sumo_dos (r : Reglas) (gs : List Grupo) (s1 s2 : Nat) :
    (r.sortea gs s1 s2).length ≤ r.sorteosTransitorios ∧ (r.sortea gs s1 s2).length ≤ 2 := by
  simp only [Reglas.sortea]
  split
  · refine ⟨List.length_take_le .., Nat.le_trans (List.length_take_le' ..) ?_⟩
    split
    · simp
    · split <;> simp
  · simp

/-- D.T. 9.ª: con cualesquiera reglas, lo que designa el primer sorteo es uno
de los grupos sorteados y tiene el tamaño exigido. No afirma que el sorteo
designe a alguien: eso es `primer_sorteo_designa`. -/
theorem primer_sorteo_entre_los_grupos (r : Reglas) (gs : List Grupo) (s1 s2 : Nat)
    (x : Renovacion) (h : (r.sortea gs s1 s2).head? = some x) :
    x.grupo ∈ gs ∧ r.sorteable x.grupo = true := by
  simp only [Reglas.sortea] at h
  split at h
  · rename_i hv
    split at h
    · simp at h
    · rename_i g1 hg
      cases hn : r.sorteosTransitorios with
      | zero => simp [hn] at h
      | succ n =>
        simp [hn] at h
        subst h
        have hm := List.mem_of_getElem? hg
        exact ⟨hm, List.all_eq_true.mp hv _ hm⟩
  · simp at h

/-- D.T. 9.ª: un sorteo válido siempre designa un grupo: si todos los grupos
tienen el tamaño exigido, la posición sorteada existe y las reglas prevén
algún sorteo, el primero designa a uno de los grupos, a la distancia de la
primera elección que fijan las reglas. -/
theorem primer_sorteo_designa (r : Reglas) (gs : List Grupo) (s1 s2 : Nat)
    (hv : gs.all r.sorteable = true) (hs : s1 < gs.length)
    (hn : 0 < r.sorteosTransitorios) :
    ∃ g, (r.sortea gs s1 s2).head? = some ⟨r.plazoPrimerSorteo, g⟩ ∧ g ∈ gs := by
  refine ⟨gs[s1], ?_, List.getElem_mem hs⟩
  obtain ⟨n, hn'⟩ : ∃ n, r.sorteosTransitorios = n + 1 := ⟨r.sorteosTransitorios - 1, by omega⟩
  simp [Reglas.sortea, hv, List.getElem?_eq_getElem hs, hn']

/-- D.T. 9.ª: agotados los dos sorteos se vuelve al art. 159.3; antes, rige el
sorteo transitorio. -/
theorem vuelta_al_159_3 :
    vigente.regimenRenovacion 0 = .sorteoTransitorio ∧
    vigente.regimenRenovacion 1 = .sorteoTransitorio ∧
    vigente.regimenRenovacion 2 = .ordinario (art 159 3) := by decide

/-- D.T. 9.ª: con cualesquiera reglas, celebrados todos los sorteos
transitorios rige el precepto al que las reglas remiten. -/
theorem tras_los_sorteos_regimen_ordinario (r : Reglas) (n : Nat)
    (h : r.sorteosTransitorios ≤ n) :
    r.regimenRenovacion n = .ordinario r.regimenTrasSorteos := by
  have : ¬ n < r.sorteosTransitorios := by omega
  simp [Reglas.regimenRenovacion, this]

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

/-- D.D.: la Constitución no deroga una disposición que la derogatoria no
nombra y que no se opone a ella. El teorema no dice que esa disposición esté
vigente: si lo estaba antes (`vig`) es un hecho ajeno a la derogatoria, y el
resultado vale también cuando ya no lo estaba. -/
theorem no_opuesta_no_nombrada_no_derogada (ya vig : Bool) (p : Option Provincia) :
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
      !r.planAudienciasValido
        ⟨[1], [1], [(1, 1)], r.normaAudiencias, [r.limiteAudiencias], true⟩ &&
      r.normaAudiencias == .estatutoAutonomia },
  { nombre := "audiencias_conforme_a_ley_organica"
    descripcion := "El reparto entre Audiencias mantenidas vale si se ajusta a la ley orgánica del poder judicial y queda dentro de su unidad e independencia; no vale sin esa conformidad."
    articulos := [adicional 4, art 122 1]
    vale := fun r => r.limiteAudiencias == .leyOrganica && r.audienciasDentroDeUnidad &&
      r.planAudienciasValido
        ⟨[1, 2], [1, 2], [(1, 1), (2, 2)], r.normaAudiencias, [.leyOrganica], true⟩ &&
      !r.planAudienciasValido
        ⟨[1, 2], [1, 2], [(1, 1), (2, 2)], r.normaAudiencias, [], true⟩ &&
      !r.planAudienciasValido
        ⟨[1, 2], [1, 2], [(1, 1), (2, 2)], r.normaAudiencias, [.leyOrganica], false⟩ },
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
  { nombre := "estatuto_dt2_convoca_el_preautonomico"
    descripcion := "El proyecto de Estatuto de la D.T. 2.ª se elabora a convocatoria del órgano preautonómico y no del Gobierno."
    articulos := [transitoria 2, art 151 2]
    vale := fun r =>
      r.convocatoriaEstatutoValida ⟨true, true, ⟨20, 20, 20, 0⟩, true⟩ .organoPreautonomico &&
      !r.convocatoriaEstatutoValida ⟨true, true, ⟨20, 20, 20, 0⟩, true⟩ .gobierno },
  { nombre := "navarra_decision_y_referendum"
    descripcion := "La incorporación de Navarra exige decisión del Órgano Foral y referéndum; ninguno basta solo."
    articulos := [transitoria 4 1]
    vale := fun r => r.referendumNavarra &&
      r.recorridoNavarra plazos143 [.decision 1 (anios 0) ⟨50, 50, 50, 0⟩] != .valida &&
      r.recorridoNavarra plazos143 [.referendum 1 ⟨100, 100⟩] != .valida &&
      r.recorridoNavarra plazos143
        [.decision 1 (anios 0) ⟨50, 50, 50, 0⟩, .referendum 1 ⟨100, 100⟩] == .valida },
  { nombre := "navarra_reproduccion_limitada"
    descripcion := "La iniciativa fallida no se reproduce en el mismo período ni antes del plazo mínimo del art. 143."
    articulos := [transitoria 4 2, art 143 3]
    vale := fun r => !r.puedeReproducirse plazos143 1 1 (anios 10) &&
      !r.puedeReproducirse plazos143 1 2 (anios 4) &&
      r.puedeReproducirse plazos143 1 2 (anios 5) &&
      r.plazoMinimoReproduccion.precepto == .art 143 },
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
      !r.disuelto ⟨false, false, false, ⟨0, r.plazoEjercicioDT1.unidad⟩⟩ &&
      r.disuelto ⟨false, false, false, r.plazoEjercicioDT1⟩ },
  { nombre := "constituyentes_como_congreso_y_senado"
    descripcion := "Las Cámaras constituyentes ejercen las funciones del Congreso y del Senado desde la entrada en vigor y hasta el límite de su mandato, no antes."
    articulos := [transitoria 8 1, art 66 1]
    vale := fun r => [Organo.congreso, .senado].all fun o =>
      r.constituyentesEjercen true r.finMandatoConstituyentes o &&
      !r.constituyentesEjercen false r.finMandatoConstituyentes o },
  { nombre := "opcion_del_presidente"
    descripcion := "El Presidente dispone de un período positivo y de las dos opciones, disolver o dimitir."
    articulos := [transitoria 8 2, art 99, art 115]
    vale := fun r => decide (0 < r.plazoOpcionPresidente.cantidad) &&
      r.aplicacionAbierta r.plazoOpcionPresidente == some (art 99) &&
      r.efectoOpcion r.plazoOpcionPresidente .disolver == some (.disolucion (art 115)) &&
      r.efectoOpcion r.plazoOpcionPresidente .dimitir ==
        some (.investiduraConPresidenteEnFunciones (art 99) (art 101 2)) },
  { nombre := "normas_electorales_solo_con_disolucion"
    descripcion := "Sin disolución conforme al art. 115 la D.T. 8.ª 3 no se aplica; con ella y sin desarrollo legal rigen las normas anteriores con sus excepciones."
    articulos := [transitoria 8 3, art 115]
    vale := fun r => r.normasElecciones false false == .noAplicable &&
      r.normasElecciones false true == .noAplicable &&
      r.normasElecciones true false == .anteriores r.excepcionesElectorales },
  { nombre := "sorteo_tc_grupos_iguales"
    descripcion := "Las procedencias agrupadas suman el tamaño del grupo que se sortea, y los dos sorteos están separados en el tiempo."
    articulos := [transitoria 9, art 159 1, art 159 3]
    vale := fun r => (r.agrupadosSorteo.map (·.2)).sum == r.tamanoGrupoSorteo &&
      decide (0 < r.tamanoGrupoSorteo) && decide (0 < r.plazoPrimerSorteo.cantidad) &&
      decide (0 < r.plazoSegundoSorteo.cantidad) &&
      r.plazoPrimerSorteo.unidad == r.plazoSegundoSorteo.unidad },
  { nombre := "sorteo_tc_vuelve_al_159_3"
    descripcion := "Hay algún sorteo transitorio y, agotados, las renovaciones siguen el art. 159.3."
    articulos := [transitoria 9, art 159 3]
    vale := fun r => decide (0 < r.sorteosTransitorios) &&
      r.regimenRenovacion 0 == .sorteoTransitorio &&
      r.regimenRenovacion r.sorteosTransitorios == .ordinario (art 159 3) },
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
  ⟨adicional 4, .formalizado [``Reglas.umbralAudiencias, ``Reglas.normaAudiencias,
    ``Reglas.limiteAudiencias, ``Reglas.audienciasDentroDeUnidad,
    ``PlanAudiencias.repartoValido, ``Reglas.planAudienciasValido]⟩,
  ⟨transitoria 1, .formalizado [``Reglas.mayoriaSustitucion, ``Reglas.sustituyeIniciativa,
    ``Reglas.iniciativaProvincialPosible]⟩,
  ⟨transitoria 2, .formalizado [``Reglas.mayoriaAccesoInmediato, ``Reglas.accesoInmediato,
    ``Reglas.formaAccesoInmediato, ``Reglas.elaboracionEstatutoDT2,
    ``Reglas.convocanteEstatutoDT2, ``Reglas.convocatoriaEstatutoValida]⟩,
  ⟨transitoria 3, .formalizado [``Reglas.iniciativaLocalDiferida,
    ``Reglas.iniciativaLocalAbierta]⟩,
  ⟨transitoria 4 1, .formalizado [``Reglas.decisionForal, ``Reglas.referendumNavarra,
    ``Reglas.ratifica, ``Reglas.trasDecision, ``Reglas.pasoNavarra]⟩,
  ⟨transitoria 4 2, .formalizado [``Reglas.distintoPeriodoExigido,
    ``Reglas.plazoMinimoReproduccion, ``Reglas.puedeReproducirse, ``Reglas.pasoNavarra]⟩,
  ⟨transitoria 5, .formalizado [``Reglas.ciudades, ``Reglas.ciudadPuedeConstituirse]⟩,
  ⟨transitoria 6, .formalizado [``Reglas.ordenDictamenValido, ``Reglas.iniciosPlazo,
    ``Reglas.plazoComision, ``Reglas.computosPlazo, ``ComputoPlazo.enPlazo]⟩,
  ⟨transitoria 7, .formalizado [``Reglas.causasDisolucion, ``Reglas.plazoEjercicioDT1,
    ``Reglas.causaConcurre, ``Reglas.disuelto]⟩,
  ⟨transitoria 8 1, .formalizado [``Reglas.organosAsumidos,
    ``Reglas.finMandatoConstituyentes, ``Reglas.mandatoConstituyentesAdmisible,
    ``Reglas.constituyentesEjercen]⟩,
  ⟨transitoria 8 2, .formalizado [``Reglas.supuestoPromulgacion,
    ``Reglas.plazoOpcionPresidente, ``Reglas.aplicacionAbierta,
    ``Reglas.presidenteAsumeFunciones, ``Reglas.facultadDisolucion,
    ``Reglas.situacionTrasDimision, ``Reglas.efectoOpcion]⟩,
  ⟨transitoria 8 3, .formalizado [``Reglas.excepcionesElectorales,
    ``Reglas.normasElecciones, ``ExcepcionElectoral.selector, ``ExcepcionElectoral.ref]⟩,
  ⟨transitoria 9, .formalizado [``Reglas.gruposSorteo, ``Reglas.cuotasConformes,
    ``Reglas.sorteable, ``Reglas.sorteoValido, ``Reglas.sortea, ``Reglas.renovaciones,
    ``noSorteados, ``Reglas.sorteosTransitorios, ``Reglas.regimenTrasSorteos,
    ``Reglas.regimenRenovacion]⟩,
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
