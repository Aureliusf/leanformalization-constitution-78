import CE78.Comun

/-!
# Título VIII. De la Organización Territorial del Estado (arts. 137-158)

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`),
leído con `scripts/texto 137-158`.

Las reglas del Título VIII viven como datos en `ReglasTerritorio`, de modo que
una enmienda (`ReglasTerritorio → ReglasTerritorio`) puede cambiar umbrales,
plazos, tablas de competencias o requisitos de control. `vigenteTerritorio` es
el texto en vigor. Las funciones de evaluación reciben siempre las reglas como
argumento; los teoremas sobre `vigenteTerritorio` son los hechos del texto en
vigor y los teoremas generales se enuncian para toda `ReglasTerritorio` que
cumpla las hipótesis indicadas.

Cada decisión de lectura está marcada con `INTERPRETACIÓN`.
-/

namespace CE78

/-! ## Umbrales y rango normativo -/

/-- Umbral sobre un recuento `parte / total`. Se usa para las fracciones de
municipios (arts. 143.2 y 151.1), la mayoría del censo (arts. 143.2 y 151.1),
la mayoría de electores o de votos válidos en referéndum (art. 151.1 y 151.2) y
las mayorías de Cámara (arts. 150.3 y 155.1).

`alMenos n d` exige `parte / total ≥ n / d`; `masDe n d` exige
`parte / total > n / d`. -/
inductive Umbral where
  | alMenos (num den : Nat)
  | masDe (num den : Nat)
  deriving Repr, DecidableEq

namespace Umbral

/-- Evalúa el umbral sobre un recuento sin divisiones. -/
def cumple : Umbral → (parte total : Nat) → Bool
  | alMenos n d, parte, total => decide (d * parte ≥ n * total)
  | masDe n d, parte, total => decide (d * parte > n * total)

/-- Mayoría: más de la mitad (arts. 143.2, 150.3, 151.1, 151.2 y 155.1).

INTERPRETACIÓN: "mayoría" significa más de la mitad, también en "al menos, la
mayoría del censo" (arts. 143.2 y 151.1). Se rechaza leer "al menos" como
"la mitad o más": el "al menos" acompaña a "la mayoría", que ya es estricta. -/
def mayoria : Umbral := masDe 1 2

/-- Comparación de fracciones entre dos umbrales `alMenos`: `u` exige una
fracción mayor o igual que `v`. Para pares de distinto tipo devuelve `false`
(comparación conservadora). Ayuda para invariantes. -/
def masExigenteQue : Umbral → Umbral → Bool
  | alMenos a b, alMenos c d => decide (a * d ≥ c * b)
  | masDe a b, masDe c d => decide (a * d ≥ c * b)
  | _, _ => false

end Umbral

/-- Una ley del rango `dado` satisface una exigencia de rango `exigido`
(arts. 141.1, 144, 147.3, 150.2 y 157.3).

INTERPRETACIÓN: la exigencia de ley orgánica solo la cumple una ley orgánica;
la de ley sin calificar la cumple cualquier ley de Cortes. Se rechaza la lectura
que exige separar estrictamente los ámbitos (una ley orgánica nunca cumpliría
una exigencia de ley ordinaria), porque este módulo solo formula exigencias de
ley orgánica y esa cuestión pertenece al art. 81. -/
def cumpleRango (exigido dado : TipoLey) : Bool :=
  exigido == .ordinaria || dado == .organica

/-! ## Entes territoriales (arts. 137-142) -/

/-- Entes de la organización territorial: arts. 137 (municipios, provincias y
Comunidades Autónomas) y 141.4 (islas en los archipiélagos). -/
inductive EntidadTerritorial where
  | municipio
  | provincia
  | isla
  | comunidadAutonoma
  deriving Repr, DecidableEq

/-- Quién puede elegir a los Alcaldes (art. 140). -/
inductive ElectorAlcalde where
  | concejales
  | vecinos
  deriving Repr, DecidableEq

/-- Fuentes de las Haciendas locales (art. 142). -/
inductive RecursoLocal where
  | tributosPropios
  | participacionTributosEstado
  | participacionTributosComunidades
  deriving Repr, DecidableEq

/-- Reglas de los arts. 137 a 142. -/
structure ReglasLocales where
  /-- Art. 137: entes en que se organiza territorialmente el Estado. -/
  entidades : List EntidadTerritorial
  /-- Art. 137: entes con autonomía para la gestión de sus intereses. -/
  autonomiaGestion : List EntidadTerritorial
  /-- Art. 140: los Concejales los eligen los vecinos por sufragio universal. -/
  concejalesPorSufragioUniversal : Bool
  /-- Art. 140: quién puede elegir a los Alcaldes. -/
  electoresAlcalde : List ElectorAlcalde
  /-- Art. 141.1: rango de la ley que altera los límites provinciales. -/
  rangoLimitesProvinciales : TipoLey
  /-- Art. 141.3: agrupaciones de municipios distintas de la provincia. -/
  agrupacionesMunicipios : Bool
  /-- Art. 141.4: las islas tienen administración propia (Cabildos o Consejos). -/
  islasAdministracionPropia : Bool
  /-- Art. 142: fuentes fundamentales de las Haciendas locales. -/
  recursosLocales : List RecursoLocal
  deriving Repr

/-! ## Acceso a la autonomía (arts. 143-145 y 151.1) -/

/-- Ámbitos territoriales que pueden acceder al autogobierno: art. 143.1
(provincias limítrofes con características comunes, territorios insulares,
provincias con entidad regional histórica) y art. 144 a) y b) (provincia sin
esas condiciones, territorio no integrado en la organización provincial). -/
inductive TipoAmbito where
  | provinciasLimitrofes
  | territorioInsular
  | provinciaEntidadHistorica
  | provinciaSinCondiciones
  | territorioNoProvincial
  deriving Repr, DecidableEq

/-- Reglas de acceso a la autonomía: arts. 143, 144, 145 y 151.1. -/
structure ReglasAcceso where
  /-- Art. 143.1: ámbitos que acceden por sí mismos. -/
  ambitosAdmisibles : List TipoAmbito
  /-- Art. 144 a) y b): ámbitos que requieren ley orgánica por interés nacional. -/
  ambitosLeyOrganica : List TipoAmbito
  /-- Art. 143.2: la iniciativa exige el acuerdo de todas las Diputaciones
  interesadas o del órgano interinsular. -/
  exigeDiputaciones : Bool
  /-- Art. 143.2: fracción de municipios de cada provincia o isla (dos tercios). -/
  fraccionMunicipios : Umbral
  /-- Arts. 143.2 y 151.1: fracción del censo electoral que deben representar
  los municipios que acuerdan (la mayoría). -/
  censoMunicipios : Umbral
  /-- Art. 143.2: plazo, en meses, desde el primer acuerdo local (seis). -/
  plazoIniciativaMeses : Nat
  /-- Art. 143.3: meses que deben pasar para reiterar una iniciativa fallida
  (cinco años). -/
  reiteracionMeses : Nat
  /-- Art. 144 c): las Cortes pueden sustituir la iniciativa local por ley orgánica. -/
  sustitucionLeyOrganica : Bool
  /-- Art. 151.1: fracción de municipios de cada provincia (tres cuartas partes). -/
  fraccionMunicipios151 : Umbral
  /-- Art. 151.1: ratificación en referéndum por mayoría absoluta de los
  electores de cada provincia. -/
  mayoriaRatificacion151 : Umbral
  /-- Art. 145.1: se admite la federación de Comunidades Autónomas. -/
  federacionPermitida : Bool
  /-- Art. 145.2: los convenios previstos en los Estatutos se comunican a las
  Cortes Generales. -/
  convenioRequiereComunicacion : Bool
  /-- Art. 145.2: los acuerdos de cooperación no previstos en los Estatutos
  necesitan autorización de las Cortes Generales. -/
  cooperacionRequiereAutorizacion : Bool
  deriving Repr

/-- Ayuda: ningún identificador se repite en la lista. -/
def sinRepetidos (l : List Nat) : Bool := l.all fun x => l.count x == 1

/-- Datos de una provincia o isla durante la iniciativa autonómica
(arts. 143.2 y 151.1).

INTERPRETACIÓN: "municipios cuya población represente, al menos, la mayoría del
censo electoral" se mide con el censo electoral de los municipios que acuerdan
(`censoAcuerdan`) frente al censo de la provincia (`censo`). Se rechaza medir la
población padronal, porque el término de comparación que da el texto es el censo. -/
structure DatosProvincia where
  /-- Identificador de la provincia o isla. -/
  id : Nat
  /-- La Diputación (u órgano interinsular) ha adoptado el acuerdo. -/
  diputacionAcuerda : Bool
  municipios : Nat
  municipiosAcuerdan : Nat
  censo : Nat
  censoAcuerdan : Nat
  /-- Art. 151.1: votos afirmativos en el referéndum de ratificación. -/
  votosRatificacion : Nat := 0
  deriving Repr

/-- Arts. 143.2 y 151.1: el recuento de la provincia es coherente. La provincia
tiene municipios y censo, los que acuerdan no superan a los existentes y los
votos afirmativos no superan el censo. Sin esta comprobación, 200 municipios
"de" una provincia de 90 cumplirían los dos tercios. -/
def DatosProvincia.coherente (p : DatosProvincia) : Bool :=
  decide (0 < p.municipios) && decide (p.municipiosAcuerdan ≤ p.municipios) &&
    decide (0 < p.censo) && decide (p.censoAcuerdan ≤ p.censo) &&
    decide (p.votosRatificacion ≤ p.censo)

/-- Una iniciativa del proceso autonómico (arts. 143.2, 143.3, 144 c) y 151.1). -/
structure Iniciativa where
  ambito : List DatosProvincia
  /-- Meses transcurridos entre el primer acuerdo local y el último requisito. -/
  mesesDesdePrimerAcuerdo : Nat
  /-- Meses desde que no prosperó una iniciativa anterior, si la hubo. -/
  mesesDesdeFracasoPrevio : Option Nat := none
  /-- Art. 144 c): las Cortes han sustituido la iniciativa local por ley orgánica. -/
  sustituidaPorLeyOrganica : Bool := false
  deriving Repr

/-- Arts. 143.2 y 151.1: el ámbito no está vacío, cada provincia o isla figura
una sola vez y todos los recuentos son coherentes. -/
def Iniciativa.datosValidos (i : Iniciativa) : Bool :=
  !i.ambito.isEmpty && sinRepetidos (i.ambito.map (·.id)) && i.ambito.all (·.coherente)

/-- Acuerdo de cooperación entre Comunidades Autónomas (art. 145.2). -/
structure AcuerdoCooperacion where
  /-- Convenio "para la gestión y prestación de servicios propios de las mismas". -/
  serviciosPropios : Bool
  /-- Los Estatutos prevén el supuesto, requisitos y términos del convenio. -/
  previstoEnEstatutos : Bool
  /-- Se ha hecho la comunicación a las Cortes Generales. -/
  comunicadoCortes : Bool
  /-- Las Cortes Generales lo han autorizado. -/
  autorizadoCortes : Bool
  deriving Repr

namespace ReglasAcceso

/-- Art. 143.1 y art. 144 a) y b): el ámbito puede constituirse en Comunidad
Autónoma, por sí mismo o con la ley orgánica de interés nacional. -/
def ambitoAdmisible (a : ReglasAcceso) (t : TipoAmbito) (leyOrganica144 : Bool) : Bool :=
  a.ambitosAdmisibles.contains t || (leyOrganica144 && a.ambitosLeyOrganica.contains t)

/-- Art. 143.3: una iniciativa que no prosperó solo puede reiterarse pasados
cinco años.

INTERPRETACIÓN: "pasados cinco años" se cumple al completarse el plazo
(`≥ 60` meses). Se rechaza exigir que transcurra un mes más. La regla se aplica
también a la iniciativa del art. 151.1, que el texto llama igualmente
"iniciativa del proceso autonómico". -/
def puedeReiterar (a : ReglasAcceso) (i : Iniciativa) : Bool :=
  match i.mesesDesdeFracasoPrevio with
  | none => true
  | some m => decide (m ≥ a.reiteracionMeses)

/-- Art. 143.2: requisitos de una provincia o isla en la vía ordinaria.

INTERPRETACIÓN: las dos terceras partes de los municipios se cuentan en cada
provincia o isla, igual que la mayoría del censo. Se rechaza contar los dos
tercios sobre el conjunto del ámbito: el art. 151.1, que agrava esta misma
iniciativa, dice expresamente "de cada una de las provincias afectadas". -/
def provinciaCumple143 (a : ReglasAcceso) (p : DatosProvincia) : Bool :=
  (!a.exigeDiputaciones || p.diputacionAcuerda) &&
    a.fraccionMunicipios.cumple p.municipiosAcuerdan p.municipios &&
    a.censoMunicipios.cumple p.censoAcuerdan p.censo

/-- Art. 143.2 y 143.3, con la sustitución del art. 144 c).

INTERPRETACIÓN: "en el plazo de seis meses" incluye el último día del plazo
(`≤ 6`). La sustitución por ley orgánica del art. 144 c) reemplaza los
requisitos locales y su plazo, no la espera del art. 143.3. -/
def iniciativa143 (a : ReglasAcceso) (i : Iniciativa) : Bool :=
  a.puedeReiterar i && i.datosValidos &&
    ((a.sustitucionLeyOrganica && i.sustituidaPorLeyOrganica) ||
      (decide (i.mesesDesdePrimerAcuerdo ≤ a.plazoIniciativaMeses) &&
        i.ambito.all a.provinciaCumple143))

/-- Art. 151.1: requisitos de una provincia en la vía reforzada: Diputación,
tres cuartas partes de los municipios con la mayoría del censo, y ratificación
por la mayoría absoluta de los electores. -/
def provinciaCumple151 (a : ReglasAcceso) (p : DatosProvincia) : Bool :=
  (!a.exigeDiputaciones || p.diputacionAcuerda) &&
    a.fraccionMunicipios151.cumple p.municipiosAcuerdan p.municipios &&
    a.censoMunicipios.cumple p.censoAcuerdan p.censo &&
    a.mayoriaRatificacion151.cumple p.votosRatificacion p.censo

/-- Art. 151.1: iniciativa acordada dentro del plazo del art. 143.2 con los
requisitos reforzados y ratificada en referéndum.

INTERPRETACIÓN: la sustitución del art. 144 c) no sirve para esta vía; el art.
144 c) remite solo al art. 143.2 y el art. 151.1 exige expresamente los
municipios y el referéndum. Se rechaza extender la sustitución al art. 151.1. -/
def iniciativa151 (a : ReglasAcceso) (i : Iniciativa) : Bool :=
  a.puedeReiterar i && i.datosValidos &&
    decide (i.mesesDesdePrimerAcuerdo ≤ a.plazoIniciativaMeses) &&
    i.ambito.all a.provinciaCumple151

/-- Art. 145.2: un acuerdo de cooperación entre Comunidades es válido si es un
convenio de servicios propios previsto en los Estatutos y comunicado a las
Cortes Generales, o si lo autorizan las Cortes Generales.

INTERPRETACIÓN: "la correspondiente comunicación a las Cortes Generales"
presupone que la comunicación se hace siempre; los Estatutos fijan solo su
"carácter y efectos". Se rechaza leer la comunicación como algo que cada
Estatuto puede suprimir: sin ella el convenio cae en "los demás supuestos" y
necesita autorización.

INTERPRETACIÓN: "En los demás supuestos" abarca tanto los acuerdos no previstos
en los Estatutos como los que no son convenios de servicios propios. Se rechaza
que la mera previsión estatutaria valga para cualquier acuerdo. -/
def cooperacionValida (a : ReglasAcceso) (k : AcuerdoCooperacion) : Bool :=
  (k.serviciosPropios && k.previstoEnEstatutos &&
      (!a.convenioRequiereComunicacion || k.comunicadoCortes)) ||
    !a.cooperacionRequiereAutorizacion || k.autorizadoCortes

end ReglasAcceso

/-! ## Estatutos (arts. 146, 147, 151.2-151.3 y 152) -/

/-- Vía por la que se aprobó el Estatuto: art. 143 (con art. 146) o art. 151. -/
inductive ViaAcceso where
  | ordinaria143
  | reforzada151
  deriving Repr, DecidableEq

/-- Contenido mínimo de un Estatuto (art. 147.2 a)-d)). -/
inductive ContenidoEstatuto where
  | denominacion
  | delimitacionTerritorio
  | instituciones
  | competencias
  deriving Repr, DecidableEq

/-- Elementos de la organización institucional exigida por el art. 152.1. -/
inductive RequisitoInstitucional where
  | asambleaSufragioUniversal
  | representacionProporcional
  | consejoGobierno
  | presidenteElegidoPorAsamblea
  | presidenteNombradoPorRey
  | responsabilidadPolitica
  | tribunalSuperiorJusticia
  deriving Repr, DecidableEq

/-- Miembros de la asamblea que elabora el proyecto de Estatuto (arts. 146 y
151.2.1.º). -/
inductive MiembroAsamblea where
  | miembroDiputacion
  | diputado
  | senador
  deriving Repr, DecidableEq

/-- Pasos de la elaboración del Estatuto por la vía del art. 151.2. -/
inductive Paso151 where
  /-- 151.2.1.º: el Gobierno convoca a Diputados y Senadores. -/
  | convocatoriaAsamblea
  /-- 151.2.1.º: proyecto aprobado por mayoría absoluta de la Asamblea. -/
  | proyectoAsamblea
  /-- 151.2.2.º: examen en la Comisión Constitucional del Congreso. -/
  | examenComision
  /-- 151.2.3.º y 5.º: referéndum en las provincias del ámbito. -/
  | referendumProvincial
  /-- 151.2.4.º: voto de ratificación de los plenos de ambas Cámaras. -/
  | ratificacionCortes
  /-- 151.2.5.º: tramitación como proyecto de ley. -/
  | tramitacionLey
  /-- 151.2.4.º: sanción y promulgación por el Rey. -/
  | sancionPromulgacion
  deriving Repr, DecidableEq

/-- Reglas sobre Estatutos: arts. 146, 147, 151.2, 151.3 y 152. -/
structure ReglasEstatuto where
  /-- Art. 146: composición de la asamblea de la vía ordinaria. -/
  composicionAsamblea146 : List MiembroAsamblea
  /-- Art. 151.2.1.º: composición de la Asamblea de Parlamentarios. -/
  composicionAsamblea151 : List MiembroAsamblea
  /-- Art. 147.2: contenido obligatorio. -/
  contenidoObligatorio : List ContenidoEstatuto
  /-- Art. 147.3: la reforma sigue el procedimiento del propio Estatuto. -/
  reformaProcedimientoPropio : Bool
  /-- Art. 147.3: la reforma requiere aprobación de las Cortes Generales. -/
  reformaAprobacionCortes : Bool
  /-- Art. 147.3: rango de esa aprobación (ley orgánica). -/
  rangoReforma : TipoLey
  /-- Art. 152.2: los Estatutos de la vía del art. 151 se reforman con referéndum. -/
  referendumReforma151 : Bool
  /-- Art. 151.2.1.º: mayoría de la Asamblea de Parlamentarios (absoluta). -/
  mayoriaAsamblea151 : Umbral
  /-- Art. 151.2.2.º: plazo de la Comisión Constitucional, en meses (dos). -/
  plazoComisionMeses : Nat
  /-- Art. 151.2.4.º y 5.º: mayoría de votos válidos en cada provincia. -/
  mayoriaReferendumEstatuto : Umbral
  /-- Art. 151.2.4.º: Cámaras cuyos plenos votan la ratificación (ambas). -/
  camarasRatificacion : List Camara
  /-- Art. 151.2.4.º con art. 79.2: mayoría del voto de ratificación, sobre los
  miembros presentes. -/
  mayoriaRatificacion : Umbral
  /-- Art. 151.2.5.º con art. 81: Cámara de la votación final sobre el conjunto
  del proyecto de ley orgánica (Congreso). -/
  camaraVotacionFinal : Camara
  /-- Art. 151.2.5.º con art. 81.2: mayoría de esa votación final, sobre los
  miembros de derecho (absoluta). -/
  mayoriaVotacionFinal : Umbral
  /-- Art. 151.3: el rechazo en alguna provincia no impide constituir la
  Comunidad entre las restantes. -/
  constitucionParcial : Bool
  /-- Art. 152.1: organización institucional de los Estatutos del art. 151. -/
  organizacion151 : List RequisitoInstitucional
  /-- Art. 152.3: circunscripciones propias por agrupación de municipios. -/
  circunscripcionesPropias : Bool
  deriving Repr

/-- Hechos de una reforma de Estatuto (arts. 147.3 y 152.2). -/
structure ReformaEstatuto where
  siguioProcedimientoPropio : Bool
  aprobadaCortes : Bool
  rango : TipoLey
  /-- Art. 152.2: referéndum favorable entre los electores inscritos.

  INTERPRETACIÓN: el art. 152.2 no fija la mayoría del referéndum; se registra
  solo su resultado. Se rechaza importar la mayoría de votos válidos del art.
  151.2, que se refiere a la aprobación y no a la reforma. -/
  referendumFavorable : Bool
  deriving Repr

/-! ## Competencias (arts. 148-150) -/

/-- Función sobre una materia.

INTERPRETACIÓN: cada materia se divide en tres funciones. Las entradas del art.
149.1 que dicen "bases", "básica" o "normas básicas" reservan al Estado solo la
`legislacionBasica`; las que dicen "legislación" reservan además el
`desarrolloLegislativo` y dejan la `ejecucion`; el resto las reserva todas. Se
rechaza tratar cada número del art. 149.1 como un bloque indivisible, porque
entonces "legislación laboral; sin perjuicio de su ejecución por los órganos de
las Comunidades Autónomas" (149.1.7.ª) no dejaría nada a las Comunidades. -/
inductive Funcion where
  | legislacionBasica
  | desarrolloLegislativo
  | ejecucion
  deriving Repr, DecidableEq

/-- Todas las funciones. -/
def Funcion.todas : List Funcion := [.legislacionBasica, .desarrolloLegislativo, .ejecucion]

/-- Alcance de una reserva estatal del art. 149.1 (ver `Funcion`). -/
inductive AlcanceEstatal where
  | integra
  | legislacion
  | bases
  deriving Repr, DecidableEq

/-- Funciones que cubre cada alcance (art. 149.1). -/
def AlcanceEstatal.cubre : AlcanceEstatal → Funcion → Bool
  | .integra, _ => true
  | .legislacion, f => f != .ejecucion
  | .bases, f => f == .legislacionBasica

/-- Materias nombradas en los arts. 148.1 y 149.1, más `otra n` para las
materias que la Constitución no enumera (art. 149.3).

INTERPRETACIÓN: cuando un número del art. 148.1 y otro del art. 149.1 nombran
la misma materia con las mismas palabras (montes y aprovechamientos forestales,
sanidad, protección del medio ambiente) se usa una sola materia y el
solapamiento queda a la vista (`ReglasCompetencias.solapamientos`). Cuando el
texto distingue por ámbito (interés de la Comunidad frente a interés general,
intracomunitario frente a supracomunitario) son materias distintas. Se rechaza
resolver los solapamientos con doctrina del Tribunal Constitucional.

INTERPRETACIÓN: "Fomento y coordinación general de la investigación científica
y técnica" (149.1.15.ª) reserva el fomento general y la coordinación general;
"general" califica a los dos sustantivos. El fomento de la investigación del
art. 148.1.17.ª es materia distinta. Se rechaza leer el 149.1.15.ª como reserva
de todo fomento de la investigación, que dejaría sin contenido una materia que
el art. 148.1 ofrece expresamente.

INTERPRETACIÓN: las salvedades del art. 149.1 que nombran una materia propia
de las Comunidades ("derechos civiles, forales o especiales", "ordenación del
sector" pesquero, "normas adicionales de protección", "policías", especialidades
procesales y procedimentales) son materias distintas de la reserva a la que
acompañan y no están reservadas al Estado (`tabla149Salvedades`). Se rechaza
dejarlas dentro de la reserva, que las haría inasumibles. -/
inductive Materia where
  /-- 148.1.1.ª -/ | organizacionInstituciones
  /-- 148.1.2.ª -/ | terminosMunicipalesRegimenLocal
  /-- 148.1.3.ª -/ | ordenacionTerritorioUrbanismoVivienda
  /-- 148.1.4.ª -/ | obrasPublicasInteresAutonomico
  /-- 148.1.5.ª -/ | transportesIntracomunitarios
  /-- 148.1.6.ª -/ | puertosAeropuertosNoComerciales
  /-- 148.1.7.ª -/ | agriculturaGanaderia
  /-- 148.1.8.ª y 149.1.23.ª -/ | montesAprovechamientosForestales
  /-- 148.1.9.ª y 149.1.23.ª -/ | medioAmbiente
  /-- 148.1.10.ª -/ | aprovechamientosHidraulicosAutonomicos
  /-- 148.1.11.ª -/ | pescaInteriorCaza
  /-- 148.1.12.ª -/ | feriasInteriores
  /-- 148.1.13.ª -/ | fomentoDesarrolloEconomico
  /-- 148.1.14.ª -/ | artesania
  /-- 148.1.15.ª -/ | museosInteresAutonomico
  /-- 148.1.16.ª -/ | patrimonioMonumentalAutonomico
  /-- 148.1.17.ª y 149.2 -/ | fomentoCultura
  /-- 148.1.17.ª -/ | fomentoInvestigacion
  /-- 148.1.17.ª -/ | ensenanzaLengua
  /-- 148.1.18.ª -/ | turismo
  /-- 148.1.19.ª -/ | deporteOcio
  /-- 148.1.20.ª -/ | asistenciaSocial
  /-- 148.1.21.ª y 149.1.16.ª -/ | sanidad
  /-- 148.1.22.ª -/ | vigilanciaEdificiosPropios
  /-- 148.1.22.ª -/ | policiasLocales
  /-- 149.1.1.ª -/ | condicionesBasicasIgualdad
  /-- 149.1.2.ª -/ | nacionalidadExtranjeria
  /-- 149.1.3.ª -/ | relacionesInternacionales
  /-- 149.1.4.ª -/ | defensa
  /-- 149.1.5.ª -/ | administracionJusticia
  /-- 149.1.6.ª -/ | legislacionMercantil
  /-- 149.1.6.ª -/ | legislacionPenalPenitenciaria
  /-- 149.1.6.ª -/ | legislacionProcesal
  /-- 149.1.6.ª, salvedad -/ | especialidadesProcesales
  /-- 149.1.7.ª -/ | legislacionLaboral
  /-- 149.1.8.ª -/ | legislacionCivil
  /-- 149.1.8.ª, salvedad -/ | derechoCivilForal
  /-- 149.1.8.ª, "En todo caso" -/ | reglasCivilesEnTodoCaso
  /-- 149.1.9.ª -/ | propiedadIntelectualIndustrial
  /-- 149.1.10.ª -/ | regimenAduaneroComercioExterior
  /-- 149.1.11.ª -/ | sistemaMonetario
  /-- 149.1.11.ª -/ | creditoBancaSeguros
  /-- 149.1.12.ª -/ | pesasMedidasHora
  /-- 149.1.13.ª -/ | planificacionEconomica
  /-- 149.1.13.ª -/ | coordinacionPlanificacionEconomica
  /-- 149.1.14.ª -/ | haciendaGeneralDeuda
  /-- 149.1.15.ª -/ | fomentoCoordinacionGeneralInvestigacion
  /-- 149.1.16.ª -/ | sanidadExterior
  /-- 149.1.16.ª -/ | coordinacionGeneralSanidad
  /-- 149.1.16.ª -/ | productosFarmaceuticos
  /-- 149.1.17.ª -/ | seguridadSocial
  /-- 149.1.17.ª -/ | regimenEconomicoSeguridadSocial
  /-- 149.1.18.ª -/ | regimenJuridicoAdministraciones
  /-- 149.1.18.ª -/ | procedimientoAdministrativoComun
  /-- 149.1.18.ª, salvedad -/ | especialidadesProcedimentales
  /-- 149.1.18.ª -/ | expropiacionForzosa
  /-- 149.1.18.ª -/ | contratosAdministrativos
  /-- 149.1.18.ª -/ | responsabilidadAdministraciones
  /-- 149.1.19.ª -/ | pescaMaritima
  /-- 149.1.19.ª, salvedad -/ | ordenacionSectorPesquero
  /-- 149.1.20.ª -/ | marinaMercanteTransporteAereo
  /-- 149.1.20.ª -/ | puertosAeropuertosInteresGeneral
  /-- 149.1.21.ª -/ | transportesSupracomunitarios
  /-- 149.1.21.ª -/ | comunicaciones
  /-- 149.1.22.ª -/ | aguasSupracomunitarias
  /-- 149.1.22.ª -/ | instalacionesElectricasSupracomunitarias
  /-- 149.1.23.ª, salvedad -/ | normasAdicionalesMedioAmbiente
  /-- 149.1.24.ª -/ | obrasPublicasInteresGeneral
  /-- 149.1.25.ª -/ | regimenMineroEnergetico
  /-- 149.1.26.ª -/ | armasExplosivos
  /-- 149.1.27.ª -/ | mediosComunicacionSocial
  /-- 149.1.28.ª -/ | patrimonioCulturalExportacion
  /-- 149.1.28.ª -/ | museosTitularidadEstatal
  /-- 149.1.29.ª -/ | seguridadPublica
  /-- 149.1.29.ª, salvedad -/ | policiaAutonomica
  /-- 149.1.30.ª -/ | titulosAcademicos
  /-- 149.1.30.ª -/ | normasBasicasEducacion
  /-- 149.1.31.ª -/ | estadisticaEstatal
  /-- 149.1.32.ª -/ | autorizacionReferendum
  /-- Art. 149.3: materia no enumerada, identificada por un número. -/
  | otra (n : Nat)
  deriving Repr, DecidableEq

/-- Entrada del art. 148.1: número, materia y funciones que puede asumir la
Comunidad. -/
structure EntradaAutonomica where
  numero : Nat
  materia : Materia
  funciones : List Funcion := Funcion.todas
  deriving Repr

/-- Entrada del art. 149.1: número, materia y alcance de la reserva estatal. -/
structure EntradaEstatal where
  numero : Nat
  materia : Materia
  alcance : AlcanceEstatal := .integra
  deriving Repr

/-- Condición que una salvedad del art. 149.1 impone a la Comunidad. -/
inductive RequisitoSalvedad where
  | ninguno
  /-- 149.1.8.ª: "allí donde existan" derechos civiles, forales o especiales. -/
  | derechoCivilPropio
  deriving Repr, DecidableEq

/-- Salvedad del art. 149.1: materia que el número reserva al Estado "sin
perjuicio" de lo que corresponda a las Comunidades. -/
structure Salvedad149 where
  numero : Nat
  materia : Materia
  requisito : RequisitoSalvedad := .ninguno
  deriving Repr

/-- Reglas de competencias: arts. 148, 149, 150 y 151.1. -/
structure ReglasCompetencias where
  /-- Art. 148.1: materias que las Comunidades pueden asumir. -/
  asumibles : List EntradaAutonomica
  /-- Art. 149.1: competencias exclusivas del Estado. -/
  exclusivasEstado : List EntradaEstatal
  /-- Art. 149.1: salvedades a favor de las Comunidades. -/
  salvedades : List Salvedad149
  /-- Art. 149.2: materias en que concurren el Estado y las Comunidades. -/
  concurrentes : List Materia
  /-- Art. 149.2: el Estado considera el servicio de la cultura como deber y
  atribución esencial. -/
  culturaDeberEstatal : Bool
  /-- Art. 149.2: el Estado facilita la comunicación cultural entre las
  Comunidades "de acuerdo con ellas". -/
  comunicacionCulturalDeAcuerdo : Bool
  /-- Art. 148.2: meses que deben transcurrir para ampliar competencias por
  reforma del Estatuto (cinco años). -/
  esperaAmpliacionMeses : Nat
  /-- Art. 151.1: la vía reforzada dispensa de la espera del art. 148.2. -/
  dispensaVia151 : Bool
  /-- Art. 149.3, primera frase: las materias no atribuidas expresamente al
  Estado pueden corresponder a las Comunidades por sus Estatutos. -/
  residualAutonomico : Bool
  /-- Art. 149.3, segunda frase: lo no asumido por los Estatutos corresponde al
  Estado. -/
  residualEstatal : Bool
  /-- Art. 149.3, segunda frase: las normas estatales prevalecen en caso de
  conflicto fuera de la competencia exclusiva autonómica. -/
  prevalenciaEstatal : Bool
  /-- Art. 149.3, tercera frase: el derecho estatal es supletorio. -/
  supletoriedadEstatal : Bool
  /-- Art. 150.1: cada ley marco establece el control de las Cortes. -/
  leyMarcoControlCortes : Bool
  /-- Art. 150.2: rango de la transferencia o delegación (ley orgánica). -/
  rangoTransferencia : TipoLey
  /-- Art. 150.2: la ley prevé la transferencia de medios financieros. -/
  transferenciaMedios : Bool
  /-- Art. 150.2: la ley prevé las formas de control que se reserva el Estado. -/
  transferenciaControl : Bool
  /-- Art. 150.3: Cámaras que aprecian la necesidad de armonizar (cada una). -/
  camarasArmonizacion : List Camara
  /-- Art. 150.3: mayoría de cada Cámara para apreciar la necesidad de
  armonizar (absoluta). -/
  mayoriaArmonizacion : Umbral
  deriving Repr

/-- Instrumento por el que un Estatuto asume una competencia (arts. 147.2 d)
y 148.2). -/
inductive Origen where
  /-- Texto del Estatuto tal como se aprobó. -/
  | textoOriginario
  /-- Reforma del Estatuto aprobada a los `meses` de su aprobación. -/
  | reforma (meses : Nat)
  deriving Repr, DecidableEq

/-- Reforma de un Estatuto que amplía sus competencias (art. 148.2). -/
structure AmpliacionEstatutaria where
  /-- Meses entre la aprobación del Estatuto y la de esta reforma. -/
  mesesDesdeAprobacion : Nat
  /-- Competencias que la reforma añade. -/
  competencias : List (Materia × Funcion)
  /-- Hechos de la reforma (arts. 147.3 y 152.2). -/
  reforma : ReformaEstatuto
  deriving Repr

/-- Estatuto de autonomía, reducido a lo que evalúan los arts. 147.2, 148, 149.3
y 152.1. El contenido de cada Estatuto queda fuera del alcance (SCOPE.md); este
tipo describe el Estatuto que se somete a comprobación. -/
structure Estatuto where
  via : ViaAcceso
  /-- Competencias asumidas en el texto originario (art. 147.2 d)). -/
  competencias : List (Materia × Funcion)
  /-- Reformas posteriores que amplían competencias (art. 148.2). -/
  ampliaciones : List AmpliacionEstatutaria := []
  /-- Art. 149.1.8.ª: en el territorio existe un derecho civil foral o especial. -/
  derechoCivilPropio : Bool := false
  /-- Contenido presente (art. 147.2). -/
  contenido : List ContenidoEstatuto := [.denominacion, .delimitacionTerritorio, .instituciones, .competencias]
  /-- Organización institucional (art. 152.1). -/
  organizacion : List RequisitoInstitucional := []
  deriving Repr

/-- Arts. 147.2 d) y 148.2: cada competencia asumida, con el instrumento que la
asume. -/
def Estatuto.adquisiciones (e : Estatuto) : List (Origen × Materia × Funcion) :=
  e.competencias.map (fun p => (.textoOriginario, p.1, p.2)) ++
    e.ampliaciones.flatMap fun a => a.competencias.map fun p => (.reforma a.mesesDesdeAprobacion, p.1, p.2)

/-- Titular de una competencia según el art. 149.3. `sinAtribuir` solo aparece
si una enmienda suprime la cláusula residual estatal. -/
inductive Titular where
  | estado
  | comunidad
  | sinAtribuir
  deriving Repr, DecidableEq

/-- Norma que prevalece en caso de conflicto (art. 149.3). -/
inductive Norma where
  | estatal
  | autonomica
  deriving Repr, DecidableEq

/-- Votos de las dos Cámaras, para los preceptos que exigen una votación en
cada una (arts. 150.3 y 151.2.4.º). -/
def porCamara (congreso senado : Votacion) : Camara → Votacion
  | .congreso => congreso
  | .senado => senado

namespace ReglasCompetencias

/-- Art. 149.1: la función `f` sobre la materia `m` está reservada al Estado. -/
def reservadaEstado (c : ReglasCompetencias) (m : Materia) (f : Funcion) : Bool :=
  c.exclusivasEstado.any fun e => e.materia == m && e.alcance.cubre f

/-- Art. 148.1: la función `f` sobre la materia `m` figura entre las asumibles. -/
def enLista148 (c : ReglasCompetencias) (m : Materia) (f : Funcion) : Bool :=
  c.asumibles.any fun e => e.materia == m && e.funciones.contains f

/-- Art. 149.1: el Estatuto `e` cumple la condición de toda salvedad sobre `m`
(149.1.8.ª: "allí donde existan"). -/
def requisitoSalvedad (c : ReglasCompetencias) (e : Estatuto) (m : Materia) : Bool :=
  c.salvedades.all fun s =>
    s.materia != m ||
      match s.requisito with
      | .ninguno => true
      | .derechoCivilPropio => e.derechoCivilPropio

/-- Arts. 148.1, 148.2, 149.1, 149.3 y 151.1: el Estatuto `e` puede asumir por
el instrumento `o` la función `f` sobre la materia `m`.

INTERPRETACIÓN: lo reservado al Estado por el art. 149.1 nunca es asumible,
tampoco si figura en el art. 148.1 ("dentro del marco establecido en el
artículo 149", 148.2, y "materias no atribuidas expresamente al Estado", 149.3).

INTERPRETACIÓN: fuera de la lista del art. 148.1, un Estatuto de la vía
ordinaria solo asume competencias "transcurridos cinco años, y mediante la
reforma de sus Estatutos": hace falta una reforma aprobada al menos cinco años
después del Estatuto. Se rechaza que baste la antigüedad del Estatuto para
validar competencias de su texto originario, y se rechaza leer el art. 148.1
como techo permanente. Uno de la vía del art. 151 no espera (art. 151.1).

INTERPRETACIÓN: las salvedades del art. 149.1 no figuran en el art. 148.1 y
siguen la misma regla de los cinco años. Se rechaza leerlas como título
constitucional directo que dispensa del art. 148.2, porque el art. 148.2 remite
al "marco establecido en el artículo 149" para la ampliación, no para el
acceso inicial. -/
def puedeAsumir (c : ReglasCompetencias) (e : Estatuto) (o : Origen) (m : Materia) (f : Funcion) :
    Bool :=
  !c.reservadaEstado m f && c.requisitoSalvedad e m &&
    (c.enLista148 m f ||
      (c.residualAutonomico &&
        ((c.dispensaVia151 && e.via == .reforzada151) ||
          match o with
          | .textoOriginario => false
          | .reforma k => decide (k ≥ c.esperaAmpliacionMeses))))

/-- Arts. 147.2 d) y 148: el Estatuto `e` ha asumido válidamente `f` sobre `m`
por alguno de sus instrumentos. -/
def asumida (c : ReglasCompetencias) (e : Estatuto) (ampliacionesValidas : Bool)
    (m : Materia) (f : Funcion) : Bool :=
  ampliacionesValidas &&
    e.adquisiciones.any fun a => a.2.1 == m && a.2.2 == f && c.puedeAsumir e a.1 m f

/-- Art. 149.3: titular de la función `f` sobre la materia `m` en el territorio
de la Comunidad cuyo Estatuto es `e`. -/
def titular (c : ReglasCompetencias) (e : Estatuto) (ampliacionesValidas : Bool)
    (m : Materia) (f : Funcion) : Titular :=
  if c.reservadaEstado m f then .estado
  else if c.asumida e ampliacionesValidas m f then .comunidad
  else if c.residualEstatal then .estado
  else .sinAtribuir

/-- Art. 149.3: la competencia es exclusiva de la Comunidad.

INTERPRETACIÓN: una competencia válidamente asumida por el Estatuto y no
reservada al Estado es "exclusiva competencia" de la Comunidad a efectos de la
prevalencia. Se rechaza exigir que el Estatuto la califique de exclusiva, porque
el contenido de los Estatutos queda fuera del alcance. -/
def exclusivaComunidad (c : ReglasCompetencias) (e : Estatuto)
    (ampliacionesValidas : Bool) (m : Materia) (f : Funcion) : Bool :=
  c.titular e ampliacionesValidas m f == .comunidad

/-- Art. 149.3: norma que prevalece en conflicto entre una norma estatal y una
autonómica sobre `(m, f)`. `none` si una enmienda suprime la regla. -/
def prevalece (c : ReglasCompetencias) (e : Estatuto) (ampliacionesValidas : Bool)
    (m : Materia) (f : Funcion) : Option Norma :=
  if c.prevalenciaEstatal then
    some (if c.exclusivaComunidad e ampliacionesValidas m f then .autonomica else .estatal)
  else none

/-- Art. 149.3: derecho supletorio del autonómico. -/
def supletorio (c : ReglasCompetencias) : Option Norma :=
  if c.supletoriedadEstatal then some .estatal else none

/-- Arts. 148.1 y 149.1: pares (número del art. 148.1, materia, función) que el
art. 148.1 ofrece y el art. 149.1 reserva al Estado. Informe del checker. -/
def solapamientos (c : ReglasCompetencias) : List (Nat × Materia × Funcion) :=
  c.asumibles.flatMap fun e =>
    (e.funciones.filter (c.reservadaEstado e.materia)).map fun f => (e.numero, e.materia, f)

/-- Art. 150.1: ley marco que atribuye a una o varias Comunidades la facultad de
dictar normas legislativas.

INTERPRETACIÓN: "materias de competencia estatal" incluye tanto lo reservado
por el art. 149.1 como lo que corresponde al Estado por la cláusula residual
(149.3); se comprueba con `titular` para cada Comunidad destinataria. -/
structure LeyMarco where
  materia : Materia
  destinatarios : List Estatuto
  fijaPrincipiosBases : Bool
  modalidadControlCortes : Bool
  deriving Repr

/-- Art. 150.1: validez de una ley marco. -/
def leyMarcoValida (c : ReglasCompetencias) (validas : Estatuto → Bool)
    (l : LeyMarco) : Bool :=
  !l.destinatarios.isEmpty &&
    l.destinatarios.all (fun e => c.titular e (validas e) l.materia .desarrolloLegislativo == .estado) &&
    l.fijaPrincipiosBases && (!c.leyMarcoControlCortes || l.modalidadControlCortes)

/-- Art. 150.2: ley de transferencia o delegación. -/
structure Transferencia where
  materia : Materia
  funcion : Funcion
  destinatarios : List Estatuto
  rango : TipoLey
  /-- "por su propia naturaleza sean susceptibles de transferencia o delegación". -/
  susceptible : Bool
  mediosFinancieros : Bool
  formasControl : Bool
  deriving Repr

/-- Art. 150.2: validez de una transferencia o delegación. -/
def transferenciaValida (c : ReglasCompetencias) (validas : Estatuto → Bool)
    (t : Transferencia) : Bool :=
  !t.destinatarios.isEmpty &&
    t.destinatarios.all (fun e => c.titular e (validas e) t.materia t.funcion == .estado) &&
    cumpleRango c.rangoTransferencia t.rango && t.susceptible &&
    (!c.transferenciaMedios || t.mediosFinancieros) &&
    (!c.transferenciaControl || t.formasControl)

/-- Art. 150.3: ley de armonización. Vale "aun en el caso de materias atribuidas
a la competencia" de las Comunidades, si lo exige el interés general y lo
aprecian las Cortes por mayoría absoluta de cada Cámara. Cada votación tiene que
ser válida y pertenecer a su Cámara en la legislatura `comp` (arts. 68, 69 y
79): el voto del Senado no puede ocupar el lugar del del Congreso.

INTERPRETACIÓN: "por mayoría absoluta de cada Cámara" exige dos votaciones
separadas, una por Cámara, cada una contada sobre los miembros de derecho de esa
Cámara. Se rechaza sumar los votos de ambas Cámaras como si fueran una sola. -/
def armonizacionValida (c : ReglasCompetencias) (comp : ComposicionCamaras)
    (interesGeneral : Bool) (congreso senado : Votacion) : Bool :=
  interesGeneral &&
    c.camarasArmonizacion.all fun cam =>
      comp.votacionValida cam (porCamara congreso senado cam) &&
        c.mayoriaArmonizacion.cumple (porCamara congreso senado cam).aFavor
          (porCamara congreso senado cam).miembros

end ReglasCompetencias

/-! ## Control y coerción (arts. 153-155) -/

/-- Actividades de los órganos autonómicos sometidas a control (art. 153 a)-d)). -/
inductive ActividadAutonomica where
  | normasConFuerzaLey
  | funcionesDelegadas
  | administracionReglamentos
  | economicaPresupuestaria
  deriving Repr, DecidableEq

/-- Todas las actividades del art. 153. -/
def ActividadAutonomica.todas : List ActividadAutonomica :=
  [.normasConFuerzaLey, .funcionesDelegadas, .administracionReglamentos, .economicaPresupuestaria]

theorem ActividadAutonomica.mem_todas (a : ActividadAutonomica) : a ∈ ActividadAutonomica.todas := by
  cases a <;> simp [ActividadAutonomica.todas]

/-- Órganos de control del art. 153. -/
inductive OrganoControl where
  | tribunalConstitucional
  | gobierno
  | contenciosoAdministrativo
  | tribunalCuentas
  deriving Repr, DecidableEq

/-- Fila de la tabla del art. 153. -/
structure EntradaControl where
  actividad : ActividadAutonomica
  organo : OrganoControl
  /-- Art. 153 b): previo dictamen del Consejo de Estado. -/
  dictamenConsejoEstado : Bool := false
  deriving Repr

/-- Reglas de control y coerción: arts. 153, 154 y 155. -/
structure ReglasControl where
  /-- Art. 153: tabla actividad → órgano de control. -/
  control153 : List EntradaControl
  /-- Art. 154: un Delegado del Gobierno dirige la Administración del Estado en
  la Comunidad. -/
  delegadoGobierno : Bool
  /-- Art. 155.1: requerimiento previo al Presidente de la Comunidad. -/
  requerimientoPrevio155 : Bool
  /-- Art. 155.1: Cámara que aprueba las medidas (Senado). -/
  camara155 : Camara
  /-- Art. 155.1: mayoría exigida (absoluta). -/
  mayoria155 : Umbral
  /-- Art. 155.2: el Gobierno puede dar instrucciones a todas las autoridades
  de las Comunidades Autónomas. -/
  instruccionesTodasAutoridades : Bool
  deriving Repr

/-- Supuesto de aplicación del art. 155.1. -/
structure Supuesto155 where
  incumpleObligaciones : Bool
  atentaInteresGeneral : Bool
  requerimientoAlPresidente : Bool
  requerimientoAtendido : Bool
  camara : Camara
  votacion : Votacion
  deriving Repr

namespace ReglasControl

/-- Art. 153: órganos que controlan la actividad `a`. -/
def controladores (r : ReglasControl) (a : ActividadAutonomica) : List OrganoControl :=
  (r.control153.filter (·.actividad == a)).map (·.organo)

/-- Art. 153 b): el control de `a` exige dictamen previo del Consejo de Estado. -/
def exigeDictamen (r : ReglasControl) (a : ActividadAutonomica) : Bool :=
  r.control153.any fun e => e.actividad == a && e.dictamenConsejoEstado

/-- Art. 155.1: el Gobierno puede adoptar las medidas necesarias. La votación
tiene que ser del Senado, válida y con los miembros de derecho del Senado en la
legislatura `comp` (arts. 69 y 79).

INTERPRETACIÓN: la mayoría absoluta del Senado se cuenta sobre sus miembros de
derecho (`ComposicionCamaras.miembros`), como el resto de mayorías cualificadas
(`CE78.Votacion`). Se rechaza contarla sobre los presentes o sobre un número de
miembros declarado por la propia votación. -/
def medidas155 (r : ReglasControl) (comp : ComposicionCamaras) (s : Supuesto155) : Bool :=
  (s.incumpleObligaciones || s.atentaInteresGeneral) &&
    (!r.requerimientoPrevio155 || (s.requerimientoAlPresidente && !s.requerimientoAtendido)) &&
    s.camara == r.camara155 && comp.votacionValida s.camara s.votacion &&
    r.mayoria155.cumple s.votacion.aFavor s.votacion.miembros

end ReglasControl

/-! ## Financiación (arts. 156-158) -/

/-- Principios de la autonomía financiera (art. 156.1). -/
inductive PrincipioFinanciero where
  | coordinacionHaciendaEstatal
  | solidaridad
  deriving Repr, DecidableEq

/-- Recursos de las Comunidades Autónomas (art. 157.1 a)-e)). -/
inductive RecursoAutonomico where
  /-- 157.1 a) -/ | impuestosCedidos
  /-- 157.1 a) -/ | recargosImpuestosEstatales
  /-- 157.1 a) -/ | participacionesIngresosEstado
  /-- 157.1 b) -/ | impuestosPropios
  /-- 157.1 b) -/ | tasas
  /-- 157.1 b) -/ | contribucionesEspeciales
  /-- 157.1 c) -/ | transferenciasFondoCompensacion
  /-- 157.1 c) -/ | asignacionesPresupuestos
  /-- 157.1 d) -/ | rendimientosPatrimonio
  /-- 157.1 d) -/ | ingresosDerechoPrivado
  /-- 157.1 e) -/ | operacionesCredito
  deriving Repr, DecidableEq

/-- Criterios de la asignación del art. 158.1. -/
inductive CriterioAsignacion where
  | volumenServiciosAsumidos
  | nivelMinimoServiciosFundamentales
  deriving Repr, DecidableEq

/-- Reglas de financiación: arts. 156, 157 y 158. -/
structure ReglasFinanciacion where
  /-- Art. 156.1: autonomía financiera de las Comunidades. -/
  autonomiaFinanciera : Bool
  /-- Art. 156.1: principios a que se sujeta. -/
  principios : List PrincipioFinanciero
  /-- Art. 156.2: colaboración en la recaudación de tributos estatales. -/
  colaboracionRecaudatoria : Bool
  /-- Art. 157.1: recursos de las Comunidades. -/
  recursos : List RecursoAutonomico
  /-- Art. 157.2: prohibidas las medidas tributarias sobre bienes situados fuera
  del territorio. -/
  prohibeTributosFueraTerritorio : Bool
  /-- Art. 157.2: prohibidas las medidas tributarias que obstaculicen la libre
  circulación de mercancías o servicios. -/
  prohibeObstaculoCirculacion : Bool
  /-- Art. 157.3: rango de la ley que puede regular las competencias financieras. -/
  rangoRegulacionFinanciera : TipoLey
  /-- Art. 158.1: criterios de la asignación en los Presupuestos Generales. -/
  criteriosAsignacion : List CriterioAsignacion
  /-- Art. 158.2: se constituye un Fondo de Compensación. -/
  fondoCompensacion : Bool
  /-- Art. 158.2: el Fondo se destina a gastos de inversión. -/
  fondoSoloInversion : Bool
  /-- Art. 158.2: entes entre los que las Cortes distribuyen el Fondo. -/
  beneficiariosFondo : List EntidadTerritorial
  deriving Repr

/-- Medida tributaria autonómica sometida al art. 157.2. -/
structure MedidaTributaria where
  sobreBienesFueraTerritorio : Bool
  obstaculizaCirculacion : Bool
  deriving Repr

/-- Art. 157.2: la medida tributaria es admisible. -/
def ReglasFinanciacion.medidaAdmisible (r : ReglasFinanciacion) (m : MedidaTributaria) : Bool :=
  !(r.prohibeTributosFueraTerritorio && m.sobreBienesFueraTerritorio) &&
    !(r.prohibeObstaculoCirculacion && m.obstaculizaCirculacion)

/-! ## Reglas del Título VIII -/

/-- Todas las reglas formalizadas del Título VIII. Una enmienda al Título VIII
es una función `ReglasTerritorio → ReglasTerritorio`. -/
structure ReglasTerritorio where
  locales : ReglasLocales
  acceso : ReglasAcceso
  estatuto : ReglasEstatuto
  competencias : ReglasCompetencias
  control : ReglasControl
  financiacion : ReglasFinanciacion
  deriving Repr

/-- Art. 148.1 1.ª-22.ª, tal como aparece en el texto en vigor.

INTERPRETACIÓN: la 9.ª ("La gestión en materia de protección del medio
ambiente") solo ofrece la `ejecucion`. Las demás, sin calificativo funcional,
ofrecen todas las funciones. Se rechaza leer "gestión" como competencia plena. -/
def tabla148 : List EntradaAutonomica :=
  [ { numero := 1, materia := .organizacionInstituciones },
    { numero := 2, materia := .terminosMunicipalesRegimenLocal },
    { numero := 3, materia := .ordenacionTerritorioUrbanismoVivienda },
    { numero := 4, materia := .obrasPublicasInteresAutonomico },
    { numero := 5, materia := .transportesIntracomunitarios },
    { numero := 6, materia := .puertosAeropuertosNoComerciales },
    { numero := 7, materia := .agriculturaGanaderia },
    { numero := 8, materia := .montesAprovechamientosForestales },
    { numero := 9, materia := .medioAmbiente, funciones := [.ejecucion] },
    { numero := 10, materia := .aprovechamientosHidraulicosAutonomicos },
    { numero := 11, materia := .pescaInteriorCaza },
    { numero := 12, materia := .feriasInteriores },
    { numero := 13, materia := .fomentoDesarrolloEconomico },
    { numero := 14, materia := .artesania },
    { numero := 15, materia := .museosInteresAutonomico },
    { numero := 16, materia := .patrimonioMonumentalAutonomico },
    { numero := 17, materia := .fomentoCultura },
    { numero := 17, materia := .fomentoInvestigacion },
    { numero := 17, materia := .ensenanzaLengua },
    { numero := 18, materia := .turismo },
    { numero := 19, materia := .deporteOcio },
    { numero := 20, materia := .asistenciaSocial },
    { numero := 21, materia := .sanidad },
    { numero := 22, materia := .vigilanciaEdificiosPropios },
    { numero := 22, materia := .policiasLocales } ]

/-- Art. 149.1 1.ª-32.ª, tal como aparece en el texto en vigor, con el alcance de
cada reserva (ver `Funcion`).

INTERPRETACIÓN: las salvedades "sin perjuicio de su ejecución" (7.ª), "sin
perjuicio de la ejecución de sus servicios" (17.ª), "sin perjuicio de su
gestión" (28.ª, museos estatales) y "desarrollo y ejecución" (27.ª) se leen como
la parte que la reserva deja fuera, y por eso esos números llevan alcance
`legislacion` o `bases`. Las salvedades que nombran una materia son materias
propias (`tabla149Salvedades`); se rechaza convertirlas en funciones inventadas.

INTERPRETACIÓN: "Bases y coordinación" (13.ª, 16.ª) y "Fomento y coordinación
general" (15.ª) separan la coordinación como materia reservada entera; las bases
llevan alcance `bases`. "Legislación básica y régimen económico de la Seguridad
Social" (17.ª) da alcance `bases` a la legislación y reserva entero el régimen
económico. Se rechaza el alcance `legislacion` para la 17.ª, que reservaría
también el desarrollo legislativo que el texto no nombra. -/
def tabla149 : List EntradaEstatal :=
  [ { numero := 1, materia := .condicionesBasicasIgualdad },
    { numero := 2, materia := .nacionalidadExtranjeria },
    { numero := 3, materia := .relacionesInternacionales },
    { numero := 4, materia := .defensa },
    { numero := 5, materia := .administracionJusticia },
    { numero := 6, materia := .legislacionMercantil, alcance := .legislacion },
    { numero := 6, materia := .legislacionPenalPenitenciaria, alcance := .legislacion },
    { numero := 6, materia := .legislacionProcesal, alcance := .legislacion },
    { numero := 7, materia := .legislacionLaboral, alcance := .legislacion },
    { numero := 8, materia := .legislacionCivil, alcance := .legislacion },
    { numero := 8, materia := .reglasCivilesEnTodoCaso },
    { numero := 9, materia := .propiedadIntelectualIndustrial, alcance := .legislacion },
    { numero := 10, materia := .regimenAduaneroComercioExterior },
    { numero := 11, materia := .sistemaMonetario },
    { numero := 11, materia := .creditoBancaSeguros, alcance := .bases },
    { numero := 12, materia := .pesasMedidasHora, alcance := .legislacion },
    { numero := 13, materia := .planificacionEconomica, alcance := .bases },
    { numero := 13, materia := .coordinacionPlanificacionEconomica },
    { numero := 14, materia := .haciendaGeneralDeuda },
    { numero := 15, materia := .fomentoCoordinacionGeneralInvestigacion },
    { numero := 16, materia := .sanidadExterior },
    { numero := 16, materia := .sanidad, alcance := .bases },
    { numero := 16, materia := .coordinacionGeneralSanidad },
    { numero := 16, materia := .productosFarmaceuticos, alcance := .legislacion },
    { numero := 17, materia := .seguridadSocial, alcance := .bases },
    { numero := 17, materia := .regimenEconomicoSeguridadSocial },
    { numero := 18, materia := .regimenJuridicoAdministraciones, alcance := .bases },
    { numero := 18, materia := .procedimientoAdministrativoComun },
    { numero := 18, materia := .expropiacionForzosa, alcance := .legislacion },
    { numero := 18, materia := .contratosAdministrativos, alcance := .bases },
    { numero := 18, materia := .responsabilidadAdministraciones },
    { numero := 19, materia := .pescaMaritima },
    { numero := 20, materia := .marinaMercanteTransporteAereo },
    { numero := 20, materia := .puertosAeropuertosInteresGeneral },
    { numero := 21, materia := .transportesSupracomunitarios },
    { numero := 21, materia := .comunicaciones },
    { numero := 22, materia := .aguasSupracomunitarias },
    { numero := 22, materia := .instalacionesElectricasSupracomunitarias },
    { numero := 23, materia := .medioAmbiente, alcance := .bases },
    { numero := 23, materia := .montesAprovechamientosForestales, alcance := .bases },
    { numero := 24, materia := .obrasPublicasInteresGeneral },
    { numero := 25, materia := .regimenMineroEnergetico, alcance := .bases },
    { numero := 26, materia := .armasExplosivos },
    { numero := 27, materia := .mediosComunicacionSocial, alcance := .bases },
    { numero := 28, materia := .patrimonioCulturalExportacion },
    { numero := 28, materia := .museosTitularidadEstatal, alcance := .legislacion },
    { numero := 29, materia := .seguridadPublica },
    { numero := 30, materia := .titulosAcademicos },
    { numero := 30, materia := .normasBasicasEducacion, alcance := .bases },
    { numero := 31, materia := .estadisticaEstatal },
    { numero := 32, materia := .autorizacionReferendum } ]

/-- Salvedades del art. 149.1 a favor de las Comunidades:
6.ª "sin perjuicio de las necesarias especialidades que en este orden se deriven
de las particularidades del derecho sustantivo de las Comunidades Autónomas";
8.ª "sin perjuicio de la conservación, modificación y desarrollo por las
Comunidades Autónomas de los derechos civiles, forales o especiales, allí donde
existan"; 18.ª "sin perjuicio de las especialidades derivadas de la
organización propia de las Comunidades Autónomas"; 19.ª "sin perjuicio de las
competencias que en la ordenación del sector se atribuyan a las Comunidades
Autónomas"; 23.ª "sin perjuicio de las facultades de las Comunidades Autónomas
de establecer normas adicionales de protección"; 29.ª "sin perjuicio de la
posibilidad de creación de policías por las Comunidades Autónomas en la forma
que se establezca en los respectivos Estatutos en el marco de lo que disponga
una ley orgánica".

INTERPRETACIÓN: "allí donde existan" (8.ª) es condición de la Comunidad
(`Estatuto.derechoCivilPropio`). Se rechaza leerlo como mera descripción.

INTERPRETACIÓN: el marco de la ley orgánica de la 29.ª limita el ejercicio de
la competencia, no su asunción por el Estatuto, que es el instrumento que el
texto nombra ("en la forma que se establezca en los respectivos Estatutos"). Se
rechaza condicionar la asunción a que exista ya esa ley orgánica. -/
def tabla149Salvedades : List Salvedad149 :=
  [ { numero := 6, materia := .especialidadesProcesales },
    { numero := 8, materia := .derechoCivilForal, requisito := .derechoCivilPropio },
    { numero := 18, materia := .especialidadesProcedimentales },
    { numero := 19, materia := .ordenacionSectorPesquero },
    { numero := 23, materia := .normasAdicionalesMedioAmbiente },
    { numero := 29, materia := .policiaAutonomica } ]

/-- Texto en vigor del Título VIII (arts. 137-158). -/
def vigenteTerritorio : ReglasTerritorio where
  locales :=
    { entidades := [.municipio, .provincia, .comunidadAutonoma]          -- 137
      autonomiaGestion := [.municipio, .provincia, .comunidadAutonoma]   -- 137
      concejalesPorSufragioUniversal := true                             -- 140
      electoresAlcalde := [.concejales, .vecinos]                        -- 140
      rangoLimitesProvinciales := .organica                              -- 141.1
      agrupacionesMunicipios := true                                     -- 141.3
      islasAdministracionPropia := true                                  -- 141.4
      recursosLocales := [.tributosPropios, .participacionTributosEstado,
        .participacionTributosComunidades] }                             -- 142
  acceso :=
    { ambitosAdmisibles := [.provinciasLimitrofes, .territorioInsular,
        .provinciaEntidadHistorica]                                      -- 143.1
      ambitosLeyOrganica := [.provinciaSinCondiciones, .territorioNoProvincial] -- 144 a), b)
      exigeDiputaciones := true                                          -- 143.2
      fraccionMunicipios := .alMenos 2 3                                 -- 143.2
      censoMunicipios := Umbral.mayoria                                  -- 143.2
      plazoIniciativaMeses := 6                                          -- 143.2
      reiteracionMeses := 5 * 12                                         -- 143.3
      sustitucionLeyOrganica := true                                     -- 144 c)
      fraccionMunicipios151 := .alMenos 3 4                              -- 151.1
      mayoriaRatificacion151 := Umbral.mayoria                           -- 151.1
      federacionPermitida := false                                       -- 145.1
      convenioRequiereComunicacion := true                               -- 145.2
      cooperacionRequiereAutorizacion := true }                          -- 145.2
  estatuto :=
    { composicionAsamblea146 := [.miembroDiputacion, .diputado, .senador] -- 146
      composicionAsamblea151 := [.diputado, .senador]                    -- 151.2.1.º
      contenidoObligatorio := [.denominacion, .delimitacionTerritorio,
        .instituciones, .competencias]                                   -- 147.2
      reformaProcedimientoPropio := true                                 -- 147.3
      reformaAprobacionCortes := true                                    -- 147.3
      rangoReforma := .organica                                          -- 147.3
      referendumReforma151 := true                                       -- 152.2
      mayoriaAsamblea151 := Umbral.mayoria                               -- 151.2.1.º
      plazoComisionMeses := 2                                            -- 151.2.2.º
      mayoriaReferendumEstatuto := Umbral.mayoria                        -- 151.2.4.º, 5.º
      camarasRatificacion := [.congreso, .senado]                        -- 151.2.4.º
      mayoriaRatificacion := Umbral.mayoria                              -- 151.2.4.º, 79.2
      camaraVotacionFinal := .congreso                                   -- 151.2.5.º, 81.2
      mayoriaVotacionFinal := Umbral.mayoria                             -- 151.2.5.º, 81.2
      constitucionParcial := true                                        -- 151.3
      organizacion151 := [.asambleaSufragioUniversal, .representacionProporcional,
        .consejoGobierno, .presidenteElegidoPorAsamblea, .presidenteNombradoPorRey,
        .responsabilidadPolitica, .tribunalSuperiorJusticia]             -- 152.1
      circunscripcionesPropias := true }                                 -- 152.3
  competencias :=
    { asumibles := tabla148                                              -- 148.1
      exclusivasEstado := tabla149                                       -- 149.1
      salvedades := tabla149Salvedades                                   -- 149.1
      concurrentes := [.fomentoCultura]                                  -- 149.2
      culturaDeberEstatal := true                                        -- 149.2
      comunicacionCulturalDeAcuerdo := true                              -- 149.2
      esperaAmpliacionMeses := 5 * 12                                    -- 148.2
      dispensaVia151 := true                                             -- 151.1
      residualAutonomico := true                                         -- 149.3
      residualEstatal := true                                            -- 149.3
      prevalenciaEstatal := true                                         -- 149.3
      supletoriedadEstatal := true                                       -- 149.3
      leyMarcoControlCortes := true                                      -- 150.1
      rangoTransferencia := .organica                                    -- 150.2
      transferenciaMedios := true                                        -- 150.2
      transferenciaControl := true                                       -- 150.2
      camarasArmonizacion := [.congreso, .senado]                        -- 150.3
      mayoriaArmonizacion := Umbral.mayoria }                            -- 150.3
  control :=
    { control153 :=
        [ { actividad := .normasConFuerzaLey, organo := .tribunalConstitucional },     -- 153 a)
          { actividad := .funcionesDelegadas, organo := .gobierno,
            dictamenConsejoEstado := true },                                           -- 153 b)
          { actividad := .administracionReglamentos, organo := .contenciosoAdministrativo }, -- 153 c)
          { actividad := .economicaPresupuestaria, organo := .tribunalCuentas } ]      -- 153 d)
      delegadoGobierno := true                                           -- 154
      requerimientoPrevio155 := true                                     -- 155.1
      camara155 := .senado                                               -- 155.1
      mayoria155 := Umbral.mayoria                                       -- 155.1
      instruccionesTodasAutoridades := true }                            -- 155.2
  financiacion :=
    { autonomiaFinanciera := true                                        -- 156.1
      principios := [.coordinacionHaciendaEstatal, .solidaridad]         -- 156.1
      colaboracionRecaudatoria := true                                   -- 156.2
      recursos := [.impuestosCedidos, .recargosImpuestosEstatales,
        .participacionesIngresosEstado, .impuestosPropios, .tasas,
        .contribucionesEspeciales, .transferenciasFondoCompensacion,
        .asignacionesPresupuestos, .rendimientosPatrimonio,
        .ingresosDerechoPrivado, .operacionesCredito]                    -- 157.1
      prohibeTributosFueraTerritorio := true                             -- 157.2
      prohibeObstaculoCirculacion := true                                -- 157.2
      rangoRegulacionFinanciera := .organica                             -- 157.3
      criteriosAsignacion := [.volumenServiciosAsumidos,
        .nivelMinimoServiciosFundamentales]                              -- 158.1
      fondoCompensacion := true                                          -- 158.2
      fondoSoloInversion := true                                         -- 158.2
      beneficiariosFondo := [.comunidadAutonoma, .provincia] }           -- 158.2

/-! ## Evaluación sobre `ReglasTerritorio` -/

namespace ReglasTerritorio

/-- Art. 141.1: una alteración de los límites provinciales es válida si la
aprueban las Cortes Generales con el rango exigido. -/
def alteracionLimitesValida (r : ReglasTerritorio) (aprobadaCortes : Bool) (rango : TipoLey) : Bool :=
  aprobadaCortes && cumpleRango r.locales.rangoLimitesProvinciales rango

/-- Art. 147.2: el Estatuto contiene todo el contenido obligatorio. -/
def contenidoCompleto (r : ReglasTerritorio) (e : Estatuto) : Bool :=
  r.estatuto.contenidoObligatorio.all e.contenido.contains

/-- Art. 152.1: un Estatuto de la vía del art. 151 tiene la organización exigida.

INTERPRETACIÓN: el art. 152.1 obliga solo a "los Estatutos aprobados por el
procedimiento a que se refiere el artículo anterior". Se rechaza extender la
exigencia a los Estatutos de la vía ordinaria. -/
def organizacionValida (r : ReglasTerritorio) (e : Estatuto) : Bool :=
  e.via != .reforzada151 || r.estatuto.organizacion151.all e.organizacion.contains

/-- Arts. 148, 149.1 y 149.3: todas las competencias asumidas, por el texto
originario o por reforma, son asumibles por ese instrumento. -/
def competenciasValidas (r : ReglasTerritorio) (e : Estatuto) : Bool :=
  e.adquisiciones.all fun a => r.competencias.puedeAsumir e a.1 a.2.1 a.2.2

/-- Requisitos de una reforma de Estatuto (arts. 147.3 y 152.2). -/
structure RequisitosReforma where
  procedimientoPropio : Bool
  aprobacionCortes : Bool
  rango : TipoLey
  referendum : Bool
  deriving Repr, DecidableEq

/-- Arts. 147.3 y 152.2: requisitos de reforma según la vía del Estatuto.

INTERPRETACIÓN: la aprobación por ley orgánica del art. 147.3 ("en todo caso")
se suma al referéndum del art. 152.2 en los Estatutos de la vía del art. 151.
Se rechaza leer el art. 152.2 como regla especial que excluye a las Cortes. -/
def requisitosReforma (r : ReglasTerritorio) (v : ViaAcceso) : RequisitosReforma :=
  { procedimientoPropio := r.estatuto.reformaProcedimientoPropio
    aprobacionCortes := r.estatuto.reformaAprobacionCortes
    rango := r.estatuto.rangoReforma
    referendum := v == .reforzada151 && r.estatuto.referendumReforma151 }

/-- Arts. 147.3 y 152.2: la reforma cumple los requisitos de su vía. -/
def reformaValida (r : ReglasTerritorio) (v : ViaAcceso) (f : ReformaEstatuto) : Bool :=
  let q := r.requisitosReforma v
  (!q.procedimientoPropio || f.siguioProcedimientoPropio) &&
    (!q.aprobacionCortes || (f.aprobadaCortes && cumpleRango q.rango f.rango)) &&
    (!q.referendum || f.referendumFavorable)

/-- Art. 148.2: cada ampliación de competencias se hizo "mediante la reforma de
sus Estatutos", y la reforma es válida según los arts. 147.3 y 152.2. -/
def ampliacionesValidas (r : ReglasTerritorio) (e : Estatuto) : Bool :=
  e.ampliaciones.all fun a => r.reformaValida e.via a.reforma

/-- Arts. 147.2, 147.3, 148, 149 y 152.1: el Estatuto es compatible con el
Título VIII. -/
def estatutoValido (r : ReglasTerritorio) (e : Estatuto) : Bool :=
  r.contenidoCompleto e && r.organizacionValida e && r.competenciasValidas e &&
    r.ampliacionesValidas e

/-- Resultado del referéndum sobre el proyecto de Estatuto en una provincia
(art. 151.2.3.º-5.º). -/
structure ResultadoProvincial where
  provincia : Nat
  votosAfirmativos : Nat
  votosValidos : Nat
  deriving Repr

/-- Hechos de la elaboración de un Estatuto por la vía del art. 151.2. -/
structure Elaboracion151 where
  /-- Art. 151.2.3.º: provincias comprendidas en el ámbito territorial. -/
  ambito : List Nat
  asamblea : Votacion
  mesesComision : Nat
  acuerdoComision : Bool
  /-- 4.º: voto de ratificación del Pleno del Congreso. 5.º: votación final
  sobre el conjunto del proyecto de ley orgánica en el Congreso (art. 81.2). -/
  votoCongreso : Votacion
  /-- 4.º: voto de ratificación del Pleno del Senado. En el 5.º no se usa: la
  intervención del Senado sigue el art. 90 y se resume en `tramitacionLey`. -/
  votoSenado : Votacion
  /-- 5.º: el resto de la tramitación como proyecto de ley terminó con la
  aprobación del texto por las Cortes Generales. -/
  tramitacionLey : Bool := false
  referendum : List ResultadoProvincial
  /-- Art. 151.2: resultado afirmativo de la iniciativa del apartado anterior. -/
  iniciativaValida : Bool := true
  /-- Provincias que participaron válidamente en esa iniciativa (art. 151.1). -/
  iniciativaProvincias : List Nat := ambito
  deriving Repr

/-- Art. 151.2.2.º: hay acuerdo de la Comisión Constitucional en plazo.

INTERPRETACIÓN: el acuerdo solo cuenta si se alcanza dentro de los dos meses;
fuera de plazo se sigue el 5.º. Se rechaza leer el plazo como referido solo al
examen y admitir un acuerdo posterior. -/
def acuerdoEnPlazo (r : ReglasTerritorio) (x : Elaboracion151) : Bool :=
  x.acuerdoComision && decide (x.mesesComision ≤ r.estatuto.plazoComisionMeses)

/-- Art. 151.2: secuencia de pasos según haya o no acuerdo en la Comisión. -/
def pasos151 (acuerdo : Bool) : List Paso151 :=
  if acuerdo then
    [.convocatoriaAsamblea, .proyectoAsamblea, .examenComision, .referendumProvincial,
      .ratificacionCortes, .sancionPromulgacion]
  else
    [.convocatoriaAsamblea, .proyectoAsamblea, .examenComision, .tramitacionLey,
      .referendumProvincial, .sancionPromulgacion]

/-- Art. 151.2.3.º-5.º: el referéndum tiene exactamente un resultado por cada
provincia del ámbito, ninguno de fuera, sin provincias repetidas, y ningún
resultado tiene más votos afirmativos que válidos. Sin esta comprobación, una
provincia que falta del recuento no puede rechazar el proyecto y una repetida
puede contar dos veces. -/
def resultadosCompletos (x : Elaboracion151) : Bool :=
  !x.ambito.isEmpty && sinRepetidos x.ambito &&
    x.referendum.length == x.ambito.length &&
    x.ambito.all (fun p => (x.referendum.filter (·.provincia == p)).length == 1) &&
    x.referendum.all fun res => decide (res.votosAfirmativos ≤ res.votosValidos)

/-- Art. 151.2.4.º y 5.º: la provincia `p` aprueba el proyecto por la mayoría de
los votos válidamente emitidos. -/
def provinciaAprueba (r : ReglasTerritorio) (x : Elaboracion151) (p : Nat) : Bool :=
  match x.referendum.find? (·.provincia == p) with
  | some res => r.estatuto.mayoriaReferendumEstatuto.cumple res.votosAfirmativos res.votosValidos
  | none => false

/-- Art. 151.2.4.º y 5.º: provincias del ámbito en que el proyecto obtiene la
mayoría de los votos válidamente emitidos. -/
def provinciasAprobatorias (r : ReglasTerritorio) (x : Elaboracion151) : List Nat :=
  x.ambito.filter (r.provinciaAprueba x)

/-- Art. 151.2.4.º y 5.º: las Cortes Generales aprueban el texto en la
legislatura `comp`.

INTERPRETACIÓN: con acuerdo en la Comisión (4.º), "los plenos de ambas Cámaras
decidirán sobre el texto mediante un voto de ratificación": una votación válida
en cada Cámara, aprobada por la mayoría de los presentes (art. 79.2), porque el
precepto no fija mayoría especial. Se rechaza que baste el voto de una sola
Cámara. Sin acuerdo (5.º), el proyecto se tramita "como proyecto de ley" y el
Estatuto se aprueba por ley orgánica (art. 81.1): votación final válida del
Congreso por mayoría absoluta de sus miembros (art. 81.2), más el resto de la
tramitación (`tramitacionLey`). Se rechaza exigir en el 5.º un voto de
ratificación del Senado que el texto no prevé. -/
def aprobacionCortes151 (r : ReglasTerritorio) (comp : ComposicionCamaras)
    (x : Elaboracion151) : Bool :=
  if r.acuerdoEnPlazo x then
    r.estatuto.camarasRatificacion.all fun cam =>
      comp.votacionValida cam (porCamara x.votoCongreso x.votoSenado cam) &&
        r.estatuto.mayoriaRatificacion.cumple (porCamara x.votoCongreso x.votoSenado cam).aFavor
          (porCamara x.votoCongreso x.votoSenado cam).presentes
  else
    let v := porCamara x.votoCongreso x.votoSenado r.estatuto.camaraVotacionFinal
    comp.votacionValida r.estatuto.camaraVotacionFinal v &&
      r.estatuto.mayoriaVotacionFinal.cumple v.aFavor v.miembros && x.tramitacionLey

/-- Arts. 151.2 y 151.3: provincias entre las que queda constituida la
Comunidad. Vacía si el Estatuto no se aprueba o si los datos del referéndum no
son completos. -/
def ambitoConstituido (r : ReglasTerritorio) (comp : ComposicionCamaras)
    (x : Elaboracion151) : List Nat :=
  let aprueban := r.provinciasAprobatorias x
  let todas := aprueban.length == x.ambito.length
  if resultadosCompletos x && x.iniciativaValida && x.iniciativaProvincias == x.ambito &&
      decide (x.asamblea.aFavor ≤ x.asamblea.miembros) &&
      r.estatuto.mayoriaAsamblea151.cumple x.asamblea.aFavor x.asamblea.miembros &&
      r.aprobacionCortes151 comp x && !aprueban.isEmpty &&
      (r.estatuto.constitucionParcial || todas) then aprueban
  else []

end ReglasTerritorio

/-! ## Invariantes del Título VIII -/

/-- Invariante decidible sobre las reglas territoriales (SCOPE.md). -/
structure InvarianteTerritorio where
  nombre : String
  cita : String
  comprobar : ReglasTerritorio → Bool

/-- Art. 145.1: no se admite la federación de Comunidades Autónomas. -/
def sinFederacion (r : ReglasTerritorio) : Bool := !r.acceso.federacionPermitida

/-- Arts. 143.2 y 151.1: la vía del art. 151 exige al menos la fracción de
municipios de la vía ordinaria. -/
def via151MasExigente (r : ReglasTerritorio) : Bool :=
  r.acceso.fraccionMunicipios151.masExigenteQue r.acceso.fraccionMunicipios

/-- Art. 149.3: toda competencia tiene titular (cláusula residual estatal). -/
def residualCerrado (r : ReglasTerritorio) : Bool := r.competencias.residualEstatal

/-- Art. 153: cada actividad autonómica tiene exactamente un órgano de control. -/
def controlUnico (r : ReglasTerritorio) : Bool :=
  ActividadAutonomica.todas.all fun a => (r.control.controladores a).length == 1

/-- Arts. 157.1 c) y 158.2: si hay Fondo de Compensación, sus transferencias
figuran entre los recursos autonómicos. -/
def fondoEnRecursos (r : ReglasTerritorio) : Bool :=
  !r.financiacion.fondoCompensacion ||
    r.financiacion.recursos.contains .transferenciasFondoCompensacion

/-- Arts. 149.1 y 149.2: ninguna materia concurrente está reservada al Estado. -/
def concurrentesNoReservadas (r : ReglasTerritorio) : Bool :=
  r.competencias.concurrentes.all fun m =>
    Funcion.todas.all fun f => !r.competencias.reservadaEstado m f

/-- Arts. 147.3 y 152.2: reformar un Estatuto de la vía del art. 151 exige más
que reformar uno de la vía ordinaria (referéndum además de ley orgánica). -/
def reforma151Agravada (r : ReglasTerritorio) : Bool :=
  (r.requisitosReforma .reforzada151).referendum &&
    (r.requisitosReforma .reforzada151).aprobacionCortes

/-- Art. 155.1: las medidas exigen la mayoría absoluta del Senado. -/
def coercionPorSenado (r : ReglasTerritorio) : Bool :=
  r.control.camara155 == .senado && r.control.mayoria155 == Umbral.mayoria &&
    r.control.requerimientoPrevio155

/-- Art. 149.3: el derecho estatal es supletorio y prevalece fuera de la
competencia exclusiva autonómica. -/
def prevalenciaYSupletoriedad (r : ReglasTerritorio) : Bool :=
  r.competencias.prevalenciaEstatal && r.competencias.supletoriedadEstatal

/-- Art. 149.1: ninguna salvedad a favor de las Comunidades está reservada al
Estado; si lo estuviera, el "sin perjuicio" quedaría sin efecto. -/
def salvedadesNoReservadas (r : ReglasTerritorio) : Bool :=
  r.competencias.salvedades.all fun s =>
    Funcion.todas.all fun f => !r.competencias.reservadaEstado s.materia f

/-- Arts. 150.3 y 151.2.4.º: la armonización y la ratificación del Estatuto
exigen una votación en cada Cámara. -/
def votacionEnCadaCamara (r : ReglasTerritorio) : Bool :=
  [Camara.congreso, .senado].all fun cam =>
    r.competencias.camarasArmonizacion.contains cam &&
      r.estatuto.camarasRatificacion.contains cam

/-- Invariantes del Título VIII que el checker compara antes y después de una
enmienda. -/
def invariantesTerritorio : List InvarianteTerritorio :=
  [ ⟨"sinFederacion", "Art. 145.1", sinFederacion⟩,
    ⟨"via151MasExigente", "Arts. 143.2 y 151.1", via151MasExigente⟩,
    ⟨"residualCerrado", "Art. 149.3", residualCerrado⟩,
    ⟨"controlUnico", "Art. 153", controlUnico⟩,
    ⟨"fondoEnRecursos", "Arts. 157.1 c) y 158.2", fondoEnRecursos⟩,
    ⟨"concurrentesNoReservadas", "Arts. 149.1 y 149.2", concurrentesNoReservadas⟩,
    ⟨"reforma151Agravada", "Arts. 147.3 y 152.2", reforma151Agravada⟩,
    ⟨"coercionPorSenado", "Art. 155.1", coercionPorSenado⟩,
    ⟨"prevalenciaYSupletoriedad", "Art. 149.3", prevalenciaYSupletoriedad⟩,
    ⟨"salvedadesNoReservadas", "Art. 149.1", salvedadesNoReservadas⟩,
    ⟨"votacionEnCadaCamara", "Arts. 150.3 y 151.2.4.º", votacionEnCadaCamara⟩ ]

/-- Nombres de los invariantes que `r` incumple. -/
def invariantesIncumplidos (r : ReglasTerritorio) : List String :=
  (invariantesTerritorio.filter fun i => !i.comprobar r).map (·.nombre)

/-! ## Propiedades del texto en vigor -/

section Propiedades

open ReglasAcceso ReglasCompetencias ReglasControl ReglasTerritorio

/-- El texto en vigor cumple todos los invariantes del Título VIII. -/
theorem vigente_cumple_invariantes : invariantesIncumplidos vigenteTerritorio = [] := by decide

/-- Composición de ejemplo de las Cámaras en una legislatura. Los números son
datos de prueba; los rangos constitucionales se comprueban en `CE78.Cortes`. -/
def composicionEjemplo : ComposicionCamaras := { diputados := 350, senadores := 265 }

/-! ### Entes locales (arts. 137-141) -/

/-- Art. 137: la isla no figura entre los entes del art. 137; su administración
propia viene del art. 141.4. -/
theorem isla_por_141_4 :
    vigenteTerritorio.locales.entidades.contains .isla = false ∧
      vigenteTerritorio.locales.islasAdministracionPropia = true := by decide

/-- Art. 141.1: una ley ordinaria no basta para alterar límites provinciales. -/
theorem limites_ley_ordinaria :
    vigenteTerritorio.alteracionLimitesValida true .ordinaria = false ∧
      vigenteTerritorio.alteracionLimitesValida true .organica = true := by decide

/-! ### Iniciativa autonómica (arts. 143-145 y 151.1) -/

/-- Provincia de ejemplo: 90 municipios, censo de 1000 electores. -/
def provinciaEjemplo (acuerdan censoAcuerdan votos : Nat) : DatosProvincia :=
  { id := 1, diputacionAcuerda := true, municipios := 90, municipiosAcuerdan := acuerdan,
    censo := 1000, censoAcuerdan := censoAcuerdan, votosRatificacion := votos }

/-- Art. 143.2: 60 de 90 municipios (dos tercios exactos) con 501 de 1000
electores, en el sexto mes, bastan. -/
theorem iniciativa143_dos_tercios :
    iniciativa143 vigenteTerritorio.acceso
      { ambito := [provinciaEjemplo 60 501 0], mesesDesdePrimerAcuerdo := 6 } = true := by
  decide

/-- Art. 143.2: con 59 de 90 municipios no basta. -/
theorem iniciativa143_falta_un_municipio :
    iniciativa143 vigenteTerritorio.acceso
      { ambito := [provinciaEjemplo 59 900 0], mesesDesdePrimerAcuerdo := 1 } = false := by
  decide

/-- Art. 143.2: la mitad exacta del censo no es mayoría. -/
theorem iniciativa143_mitad_censo :
    iniciativa143 vigenteTerritorio.acceso
      { ambito := [provinciaEjemplo 80 500 0], mesesDesdePrimerAcuerdo := 1 } = false := by
  decide

/-- Art. 143.2: fuera del plazo de seis meses no basta. -/
theorem iniciativa143_fuera_plazo :
    iniciativa143 vigenteTerritorio.acceso
      { ambito := [provinciaEjemplo 90 1000 0], mesesDesdePrimerAcuerdo := 7 } = false := by
  decide

/-- Art. 143.3: tras una iniciativa fallida hay que esperar cinco años. -/
theorem iniciativa143_reiteracion :
    iniciativa143 vigenteTerritorio.acceso
        { ambito := [provinciaEjemplo 90 1000 0], mesesDesdePrimerAcuerdo := 1,
          mesesDesdeFracasoPrevio := some 59 } = false ∧
      iniciativa143 vigenteTerritorio.acceso
        { ambito := [provinciaEjemplo 90 1000 0], mesesDesdePrimerAcuerdo := 1,
          mesesDesdeFracasoPrevio := some 60 } = true := by
  decide

/-- Art. 144 c): la ley orgánica sustituye la iniciativa local aunque ningún
municipio la haya acordado. -/
theorem iniciativa143_sustitucion144 :
    iniciativa143 vigenteTerritorio.acceso
      { ambito := [provinciaEjemplo 0 0 0], mesesDesdePrimerAcuerdo := 30,
        sustituidaPorLeyOrganica := true } = true := by
  decide

/-- Regresión, arts. 143.2 y 151.1: recuentos imposibles no cumplen. 200
municipios que acuerdan en una provincia de 90, 1500 electores de un censo de
1000, una provincia sin municipios o 1200 votos afirmativos sobre 1000 electores
superaban antes los umbrales. -/
theorem iniciativa_recuento_incoherente :
    iniciativa143 vigenteTerritorio.acceso
        { ambito := [provinciaEjemplo 200 501 0], mesesDesdePrimerAcuerdo := 1 } = false ∧
      iniciativa143 vigenteTerritorio.acceso
        { ambito := [provinciaEjemplo 60 1500 0], mesesDesdePrimerAcuerdo := 1 } = false ∧
      iniciativa143 vigenteTerritorio.acceso
        { ambito := [{ provinciaEjemplo 0 501 0 with municipios := 0 }],
          mesesDesdePrimerAcuerdo := 1 } = false ∧
      iniciativa151 vigenteTerritorio.acceso
        { ambito := [provinciaEjemplo 90 1000 1200], mesesDesdePrimerAcuerdo := 1 } = false := by
  decide

/-- Regresión, arts. 143.2 y 151.1: una provincia no puede figurar dos veces en
el ámbito de la iniciativa, ni siquiera con los mismos datos. -/
theorem iniciativa_provincia_repetida :
    iniciativa143 vigenteTerritorio.acceso
      { ambito := [provinciaEjemplo 90 1000 0, provinciaEjemplo 90 1000 0],
        mesesDesdePrimerAcuerdo := 1 } = false := by
  decide

/-- Arts. 143.2 y 151.1: con un recuento incoherente no prospera ninguna de las
dos vías, para cualesquiera reglas de acceso. -/
theorem iniciativa_exige_coherencia (a : ReglasAcceso) (i : Iniciativa)
    (h : i.datosValidos = false) :
    iniciativa143 a i = false ∧ iniciativa151 a i = false := by
  simp [iniciativa143, iniciativa151, h]

/-- Art. 151.1: los dos tercios no bastan; hacen falta tres cuartos (68 de 90). -/
theorem iniciativa151_tres_cuartos :
    iniciativa151 vigenteTerritorio.acceso
        { ambito := [provinciaEjemplo 67 900 600], mesesDesdePrimerAcuerdo := 1 } = false ∧
      iniciativa151 vigenteTerritorio.acceso
        { ambito := [provinciaEjemplo 68 900 600], mesesDesdePrimerAcuerdo := 1 } = true := by
  decide

/-- Art. 151.1: la ratificación exige la mayoría absoluta de los electores,
no de los votantes: 500 votos afirmativos sobre 1000 electores no bastan. -/
theorem iniciativa151_referendum_electores :
    iniciativa151 vigenteTerritorio.acceso
      { ambito := [provinciaEjemplo 90 1000 500], mesesDesdePrimerAcuerdo := 1 } = false := by
  decide

/-- Art. 151.1 frente a 143.2: toda iniciativa que cumple la vía reforzada
cumple la ordinaria. -/
theorem iniciativa151_implica_143 (i : Iniciativa)
    (h : iniciativa151 vigenteTerritorio.acceso i = true) :
    iniciativa143 vigenteTerritorio.acceso i = true := by
  simp only [iniciativa151, iniciativa143, Bool.and_eq_true] at h ⊢
  obtain ⟨⟨⟨hr, hv⟩, hp⟩, ha⟩ := h
  refine ⟨⟨hr, hv⟩, ?_⟩
  simp only [Bool.or_eq_true, Bool.and_eq_true]
  refine Or.inr ⟨hp, ?_⟩
  rw [List.all_eq_true] at ha ⊢
  intro p hp'
  have hq := ha p hp'
  simp only [provinciaCumple151, provinciaCumple143, Bool.and_eq_true, vigenteTerritorio,
    Umbral.cumple, Umbral.mayoria, decide_eq_true_eq] at hq ⊢
  obtain ⟨⟨⟨hd, hm⟩, hc⟩, _⟩ := hq
  exact ⟨⟨hd, by omega⟩, hc⟩

/-- Art. 144 a): una provincia sin las condiciones del art. 143.1 solo accede con
ley orgánica. -/
theorem provinciaSinCondiciones_ley144 :
    vigenteTerritorio.acceso.ambitoAdmisible .provinciaSinCondiciones false = false ∧
      vigenteTerritorio.acceso.ambitoAdmisible .provinciaSinCondiciones true = true := by
  decide

/-- Art. 145.2: un convenio de servicios propios previsto en los Estatutos vale
si se comunica a las Cortes; sin comunicación (regresión) o fuera de los
servicios propios necesita autorización. -/
theorem cooperacion_comunicacion :
    let k : AcuerdoCooperacion :=
      { serviciosPropios := true, previstoEnEstatutos := true, comunicadoCortes := true,
        autorizadoCortes := false }
    vigenteTerritorio.acceso.cooperacionValida k = true ∧
      vigenteTerritorio.acceso.cooperacionValida { k with comunicadoCortes := false } = false ∧
      vigenteTerritorio.acceso.cooperacionValida { k with serviciosPropios := false } = false ∧
      vigenteTerritorio.acceso.cooperacionValida
        { k with
          previstoEnEstatutos := false, comunicadoCortes := false, autorizadoCortes := true }
        = true := by
  decide

/-- Art. 145.2: en el texto en vigor, ningún acuerdo sin comunicación ni
autorización de las Cortes Generales es válido. -/
theorem cooperacion_requiere_cortes (k : AcuerdoCooperacion)
    (hc : k.comunicadoCortes = false) (ha : k.autorizadoCortes = false) :
    vigenteTerritorio.acceso.cooperacionValida k = false := by
  simp [cooperacionValida, vigenteTerritorio, hc, ha]

/-! ### Competencias (arts. 148-150) -/

/-- Estatuto de ejemplo con competencias en su texto originario. -/
def estatutoEjemplo (v : ViaAcceso) (cs : List (Materia × Funcion)) : Estatuto :=
  { via := v, competencias := cs, organizacion := vigenteTerritorio.estatuto.organizacion151 }

/-- Reforma de Estatuto válida en las dos vías (arts. 147.3 y 152.2). -/
def reformaEjemplo : ReformaEstatuto :=
  { siguioProcedimientoPropio := true, aprobadaCortes := true, rango := .organica,
    referendumFavorable := true }

/-- Estatuto de la vía ordinaria que asume `cs` por una reforma aprobada a los
`meses` de su aprobación (art. 148.2). -/
def estatutoAmpliado (meses : Nat) (cs : List (Materia × Funcion)) : Estatuto :=
  { estatutoEjemplo .ordinaria143 [] with
    ampliaciones :=
      [{ mesesDesdeAprobacion := meses, competencias := cs, reforma := reformaEjemplo }] }

/-- Arts. 148.1 y 149.1: solapamientos literales entre ambas listas. La 8.ª y la
21.ª del art. 148.1 chocan con las bases estatales de los números 23.ª y 16.ª
del art. 149.1. El fomento de la investigación (148.1.17.ª) ya no choca con el
149.1.15.ª. -/
theorem solapamientos_vigentes :
    vigenteTerritorio.competencias.solapamientos =
      [ (8, .montesAprovechamientosForestales, .legislacionBasica),
        (21, .sanidad, .legislacionBasica) ] := by
  decide

/-- Regresión, arts. 148.1.17.ª y 149.1.15.ª: un Estatuto de la vía ordinaria
asume desde el principio todas las funciones sobre el fomento de la
investigación; el fomento y la coordinación generales son siempre del Estado. -/
theorem investigacion_148_17 :
    let e := estatutoEjemplo .ordinaria143 (Funcion.todas.map (Materia.fomentoInvestigacion, ·))
    vigenteTerritorio.estatutoValido e = true ∧
      vigenteTerritorio.competencias.prevalece e (vigenteTerritorio.ampliacionesValidas e)
        .fomentoInvestigacion .legislacionBasica = some .autonomica := by
  decide

/-- Art. 149.1.15.ª: nadie asume el fomento y la coordinación generales de la
investigación, por ningún instrumento. -/
theorem coordinacionInvestigacion_no_asumible (e : Estatuto) (o : Origen) (f : Funcion) :
    vigenteTerritorio.competencias.puedeAsumir e o .fomentoCoordinacionGeneralInvestigacion f
      = false := by
  cases f <;> rfl

/-- Art. 149.1.3.ª: ninguna Comunidad puede asumir función alguna sobre
relaciones internacionales, cualquiera que sea su vía o el instrumento. -/
theorem relacionesInternacionales_no_asumible (e : Estatuto) (o : Origen) (f : Funcion) :
    vigenteTerritorio.competencias.puedeAsumir e o .relacionesInternacionales f = false := by
  cases f <;> rfl

/-- Art. 149.1: si una función está reservada al Estado, su titular es el
Estado, para toda tabla y todo Estatuto. -/
theorem titular_reservada (c : ReglasCompetencias) (e : Estatuto) (validas : Bool)
    (m : Materia) (f : Funcion)
    (h : c.reservadaEstado m f = true) : c.titular e validas m f = .estado := by
  unfold titular
  simp only [h, ↓reduceIte]

/-- Art. 149.3: con la cláusula residual estatal, toda competencia tiene
titular, para cualesquiera reglas y Estatuto. -/
theorem titular_definido (c : ReglasCompetencias) (h : c.residualEstatal = true)
    (e : Estatuto) (validas : Bool) (m : Materia) (f : Funcion) :
    c.titular e validas m f ≠ .sinAtribuir := by
  unfold titular
  repeat' split
  all_goals simp_all

/-- Art. 149.3: con prevalencia estatal, la norma autonómica solo prevalece en
la competencia exclusiva de la Comunidad. -/
theorem prevalece_autonomica_solo_exclusiva (c : ReglasCompetencias) (e : Estatuto)
    (validas : Bool) (m : Materia) (f : Funcion)
    (h : c.prevalece e validas m f = some .autonomica) :
    c.exclusivaComunidad e validas m f = true := by
  unfold prevalece at h
  split at h
  · split at h
    · assumption
    · simp at h
  · simp at h

/-- Art. 149.3: una competencia que el Estatuto no asume por ningún instrumento
es del Estado y su norma prevalece, para cualesquiera reglas con cláusula
residual estatal y prevalencia estatal. -/
theorem no_asumida_estatal (c : ReglasCompetencias) (hres : c.residualEstatal = true)
    (hprev : c.prevalenciaEstatal = true) (e : Estatuto) (validas : Bool)
    (hv : validas = true) (m : Materia) (f : Funcion)
    (h : ∀ o, (o, m, f) ∉ e.adquisiciones) :
    c.titular e validas m f = .estado ∧ c.prevalece e validas m f = some .estatal := by
  have ha : c.asumida e validas m f = false := by
    rw [asumida, hv, Bool.true_and, List.any_eq_false]
    rintro ⟨o, m', f'⟩ hmem hp
    simp only [Bool.and_eq_true, beq_iff_eq] at hp
    obtain ⟨⟨rfl, rfl⟩, _⟩ := hp
    exact h o hmem
  have ht : c.titular e validas m f = .estado := by
    simp only [titular, ha, hres, Bool.false_eq_true, ↓reduceIte]
    split <;> rfl
  refine ⟨ht, ?_⟩
  simp [prevalece, exclusivaComunidad, ht, hprev]

/-- Art. 148.2: en la vía ordinaria, el texto originario del Estatuto no asume
nada fuera del art. 148.1, para cualesquiera reglas y Estatuto. La antigüedad
del Estatuto no interviene. -/
theorem originario_ordinaria_fuera148 (c : ReglasCompetencias) (e : Estatuto) (m : Materia)
    (f : Funcion) (hvia : e.via = .ordinaria143) (h : c.enLista148 m f = false) :
    c.puedeAsumir e .textoOriginario m f = false := by
  simp [puedeAsumir, hvia, h]

/-- Regresión, art. 148.2: la ejecución de la legislación laboral no está en el
art. 148.1. Un Estatuto de la vía ordinaria no la asume en su texto originario,
tampoco por una reforma del mes 59; sí por una reforma del mes 60, siempre que
la reforma sea válida (ley orgánica, art. 147.3). Uno de la vía del art. 151 la
asume desde el principio. La legislación laboral misma, nunca. -/
theorem ampliacion_148_2 :
    let lab : List (Materia × Funcion) := [(.legislacionLaboral, .ejecucion)]
    vigenteTerritorio.estatutoValido (estatutoEjemplo .ordinaria143 lab) = false ∧
      vigenteTerritorio.estatutoValido (estatutoAmpliado 59 lab) = false ∧
      vigenteTerritorio.estatutoValido (estatutoAmpliado 60 lab) = true ∧
      vigenteTerritorio.estatutoValido
        { estatutoAmpliado 60 lab with
          ampliaciones := (estatutoAmpliado 60 lab).ampliaciones.map fun a =>
            { a with reforma := { reformaEjemplo with rango := .ordinaria } } } = false ∧
      vigenteTerritorio.estatutoValido (estatutoEjemplo .reforzada151 lab) = true ∧
      vigenteTerritorio.competencias.puedeAsumir (estatutoEjemplo .reforzada151 [])
        .textoOriginario .legislacionLaboral .desarrolloLegislativo = false := by
  decide

/-- Estatuto de la vía del art. 151 en un territorio con derecho civil propio. -/
def estatutoForal151 : Estatuto :=
  { estatutoEjemplo .reforzada151 [] with derechoCivilPropio := true }

/-- Regresión, art. 149.1: todas las salvedades del art. 149.1 son asumibles en
todas sus funciones por un Estatuto de la vía del art. 151 con derecho civil
propio. -/
theorem salvedades_asumibles :
    vigenteTerritorio.competencias.salvedades.all (fun s =>
      Funcion.todas.all fun f =>
        vigenteTerritorio.competencias.puedeAsumir estatutoForal151 .textoOriginario
          s.materia f) = true := by
  decide

/-- Art. 149.1.8.ª: la conservación, modificación y desarrollo del derecho civil
foral solo "allí donde existan"; la legislación civil y las reglas "en todo
caso" siguen siendo del Estado. En la vía ordinaria entra por reforma tras
cinco años. -/
theorem derecho_foral :
    let c := vigenteTerritorio.competencias
    let foral : List (Materia × Funcion) := [(.derechoCivilForal, .desarrolloLegislativo)]
    vigenteTerritorio.estatutoValido { estatutoForal151 with competencias := foral } = true ∧
      vigenteTerritorio.estatutoValido (estatutoEjemplo .reforzada151 foral) = false ∧
      vigenteTerritorio.estatutoValido
        { estatutoAmpliado 60 foral with derechoCivilPropio := true } = true ∧
      vigenteTerritorio.estatutoValido
        { estatutoEjemplo .ordinaria143 foral with derechoCivilPropio := true } = false ∧
      c.puedeAsumir estatutoForal151 .textoOriginario .legislacionCivil
        .desarrolloLegislativo = false ∧
      c.puedeAsumir estatutoForal151 .textoOriginario .reglasCivilesEnTodoCaso
        .desarrolloLegislativo = false := by
  decide

/-- Regresión, art. 149.1.19.ª, 23.ª y 29.ª: la ordenación del sector pesquero,
las normas adicionales de protección ambiental y la policía autonómica son
asumibles; la pesca marítima y la seguridad pública, no. -/
theorem salvedades_pesca_ambiente_policia :
    let ok : List (Materia × Funcion) :=
      [(.ordenacionSectorPesquero, .desarrolloLegislativo),
        (.normasAdicionalesMedioAmbiente, .desarrolloLegislativo),
        (.policiaAutonomica, .ejecucion)]
    vigenteTerritorio.estatutoValido (estatutoEjemplo .reforzada151 ok) = true ∧
      vigenteTerritorio.estatutoValido (estatutoAmpliado 60 ok) = true ∧
      vigenteTerritorio.estatutoValido
        (estatutoEjemplo .reforzada151 [(.pescaMaritima, .ejecucion)]) = false ∧
      vigenteTerritorio.estatutoValido
        (estatutoEjemplo .reforzada151 [(.seguridadPublica, .ejecucion)]) = false := by
  decide

/-- Art. 149.1: una materia no reservada cuyo requisito de salvedad se cumple es
asumible desde el principio por un Estatuto de la vía del art. 151, para
cualesquiera reglas con cláusula residual autonómica y dispensa del art. 151.1. -/
theorem no_reservada_asumible_151 (c : ReglasCompetencias) (e : Estatuto) (o : Origen)
    (m : Materia) (f : Funcion) (hr : c.reservadaEstado m f = false)
    (hs : c.requisitoSalvedad e m = true) (hres : c.residualAutonomico = true)
    (hd : c.dispensaVia151 = true) (hvia : e.via = .reforzada151) :
    c.puedeAsumir e o m f = true := by
  simp [puedeAsumir, hr, hs, hres, hd, hvia]

/-- Art. 149.1.17.ª: la legislación básica de la Seguridad Social y su régimen
económico son del Estado; el desarrollo legislativo y la ejecución, no. -/
theorem seguridadSocial_bases :
    let c := vigenteTerritorio.competencias
    let e := estatutoEjemplo .reforzada151 []
    c.puedeAsumir e .textoOriginario .seguridadSocial .desarrolloLegislativo = true ∧
      c.puedeAsumir e .textoOriginario .seguridadSocial .ejecucion = true ∧
      c.puedeAsumir e .textoOriginario .seguridadSocial .legislacionBasica = false ∧
      c.puedeAsumir e .textoOriginario .regimenEconomicoSeguridadSocial .ejecucion = false := by
  decide

/-- Arts. 148.1.21.ª y 149.1.16.ª: un Estatuto que asume desarrollo y ejecución
de sanidad es válido desde el principio; si además asume las bases, no. La
coordinación general de la sanidad no es asumible. -/
theorem sanidad_bases_estatales :
    let ok := estatutoEjemplo .ordinaria143
      [(.sanidad, .desarrolloLegislativo), (.sanidad, .ejecucion)]
    let mal := estatutoEjemplo .ordinaria143 [(.sanidad, .legislacionBasica)]
    vigenteTerritorio.estatutoValido ok = true ∧ vigenteTerritorio.estatutoValido mal = false ∧
      vigenteTerritorio.competencias.prevalece ok (vigenteTerritorio.ampliacionesValidas ok)
        .sanidad .ejecucion = some .autonomica ∧
      vigenteTerritorio.competencias.prevalece ok (vigenteTerritorio.ampliacionesValidas ok)
        .sanidad .legislacionBasica = some .estatal ∧
      vigenteTerritorio.estatutoValido
        (estatutoEjemplo .reforzada151 [(.coordinacionGeneralSanidad, .ejecucion)]) = false := by
  decide

/-- Art. 149.2: el fomento de la cultura es concurrente. El Estado tiene el
deber de servicio de la cultura y facilita la comunicación cultural de acuerdo
con las Comunidades, y aun así un Estatuto de la vía ordinaria asume el fomento
de la cultura desde el principio y su norma prevalece. -/
theorem cultura_149_2 :
    let e := estatutoEjemplo .ordinaria143 (Funcion.todas.map (Materia.fomentoCultura, ·))
    vigenteTerritorio.competencias.concurrentes.contains .fomentoCultura = true ∧
      vigenteTerritorio.competencias.culturaDeberEstatal = true ∧
      vigenteTerritorio.competencias.comunicacionCulturalDeAcuerdo = true ∧
      vigenteTerritorio.estatutoValido e = true ∧
      vigenteTerritorio.competencias.prevalece e (vigenteTerritorio.ampliacionesValidas e)
        .fomentoCultura .desarrolloLegislativo =
        some .autonomica := by
  decide

/-- Art. 149.3: una materia no enumerada (`otra 0`) asumida por un Estatuto de
la vía del art. 151 es de la Comunidad. En uno de la vía ordinaria sigue siendo
del Estado si la asume el texto originario, y pasa a la Comunidad con una
reforma del mes 60. -/
theorem residual_materia_no_enumerada :
    let c := vigenteTerritorio.competencias
    c.titular (estatutoEjemplo .reforzada151 [(.otra 0, .ejecucion)])
        (vigenteTerritorio.ampliacionesValidas (estatutoEjemplo .reforzada151 [])) (.otra 0) .ejecucion
        = .comunidad ∧
      c.titular (estatutoEjemplo .ordinaria143 [(.otra 0, .ejecucion)])
        (vigenteTerritorio.ampliacionesValidas (estatutoEjemplo .ordinaria143 [])) (.otra 0) .ejecucion
      = .estado ∧
      c.titular (estatutoAmpliado 60 [(.otra 0, .ejecucion)])
        (vigenteTerritorio.ampliacionesValidas (estatutoAmpliado 60 [])) (.otra 0) .ejecucion
      = .comunidad := by
  decide

/-- Regresión, arts. 147.3 y 148.2: una expansión registrada pero aprobada sin
las Cortes no atribuye la competencia a la Comunidad. -/
theorem competencia_reforma_invalida :
    let e : Estatuto :=
      { estatutoEjemplo .ordinaria143 [] with
        ampliaciones :=
          [{ mesesDesdeAprobacion := 60, competencias := [(.legislacionLaboral, .ejecucion)],
             reforma := { reformaEjemplo with aprobadaCortes := false } }] }
    vigenteTerritorio.ampliacionesValidas e = false ∧
      vigenteTerritorio.competencias.titular e false .legislacionLaboral .ejecucion = .estado := by
  decide

/-- Art. 149.3: el derecho estatal es supletorio. -/
theorem supletorio_estatal : vigenteTerritorio.competencias.supletorio = some .estatal := by decide

/-- Art. 150.2: la transferencia de la ejecución de legislación laboral exige
ley orgánica; una ley ordinaria no basta. -/
theorem transferencia_ley_organica :
    let e := estatutoEjemplo .ordinaria143 []
    let t : Transferencia :=
      { materia := .legislacionLaboral, funcion := .ejecucion, destinatarios := [e],
        rango := .organica, susceptible := true, mediosFinancieros := true,
        formasControl := true }
    vigenteTerritorio.competencias.transferenciaValida (vigenteTerritorio.ampliacionesValidas ·) t = true ∧
      vigenteTerritorio.competencias.transferenciaValida (vigenteTerritorio.ampliacionesValidas ·)
        { t with rango := .ordinaria } = false ∧
      vigenteTerritorio.competencias.transferenciaValida (vigenteTerritorio.ampliacionesValidas ·)
        { t with mediosFinancieros := false }
        = false := by
  decide

/-- Art. 150.2: no se transfiere lo que ya es de la Comunidad. -/
theorem transferencia_competencia_autonomica :
    let e := estatutoEjemplo .ordinaria143 [(.turismo, .ejecucion)]
    vigenteTerritorio.competencias.transferenciaValida (vigenteTerritorio.ampliacionesValidas ·)
      { materia := .turismo, funcion := .ejecucion, destinatarios := [e], rango := .organica,
        susceptible := true, mediosFinancieros := true, formasControl := true } = false := by
  decide

/-- Art. 150.1: una ley marco sin modalidad de control de las Cortes no vale. -/
theorem leyMarco_control :
    let l : LeyMarco :=
      { materia := .legislacionLaboral, destinatarios := [estatutoEjemplo .reforzada151 []],
        fijaPrincipiosBases := true, modalidadControlCortes := true }
    vigenteTerritorio.competencias.leyMarcoValida (vigenteTerritorio.ampliacionesValidas ·) l = true ∧
      vigenteTerritorio.competencias.leyMarcoValida (vigenteTerritorio.ampliacionesValidas ·)
        { l with modalidadControlCortes := false }
        = false := by
  decide

/-- Art. 150.3: la armonización exige, en cada Cámara por separado, una votación
válida de esa Cámara en la legislatura y la mayoría absoluta de sus miembros. -/
theorem armonizacion_mayoria_absoluta (comp : ComposicionCamaras) (c s : Votacion) :
    vigenteTerritorio.competencias.armonizacionValida comp true c s = true ↔
      (comp.votacionValida .congreso c = true ∧ c.mayoriaAbsoluta) ∧
        (comp.votacionValida .senado s = true ∧ s.mayoriaAbsoluta) := by
  simp [armonizacionValida, vigenteTerritorio, porCamara, Umbral.cumple, Umbral.mayoria,
    Votacion.mayoriaAbsoluta]

/-- Regresión, art. 150.3: con 350 Diputados y 265 Senadores, 200 votos sobre
350 y 140 sobre 265 bastan; la votación del Senado puesta en el lugar de la del
Congreso, una votación que declara 100 miembros o una con más votos que
presentes no valen. -/
theorem armonizacion_camara_correcta :
    let cong : Votacion := { miembros := 350, aFavor := 200 }
    let sen : Votacion := { miembros := 265, aFavor := 140 }
    let c := vigenteTerritorio.competencias
    c.armonizacionValida composicionEjemplo true cong sen = true ∧
      c.armonizacionValida composicionEjemplo true sen sen = false ∧
      c.armonizacionValida composicionEjemplo true cong { miembros := 100, aFavor := 60 }
        = false ∧
      c.armonizacionValida composicionEjemplo true cong
        { miembros := 265, aFavor := 140, presentes := 140, enContra := 100 } = false := by
  decide

/-! ### Estatutos (arts. 146-147, 151.2-152) -/

/-- Arts. 146 y 151.2.1.º: los miembros de la Diputación forman parte de la
asamblea de la vía ordinaria, no de la Asamblea de Parlamentarios. -/
theorem asambleas :
    vigenteTerritorio.estatuto.composicionAsamblea146.contains .miembroDiputacion = true ∧
      vigenteTerritorio.estatuto.composicionAsamblea151.contains .miembroDiputacion = false := by
  decide

/-- Art. 147.2: un Estatuto sin delimitación del territorio no es válido. -/
theorem estatuto_sin_territorio :
    vigenteTerritorio.estatutoValido
      { estatutoEjemplo .ordinaria143 [] with
        contenido := [.denominacion, .instituciones, .competencias] } = false := by
  decide

/-- Art. 152.1: un Estatuto de la vía del art. 151 sin Tribunal Superior de
Justicia no es válido; uno de la vía ordinaria sí. -/
theorem organizacion152 :
    let org := [RequisitoInstitucional.asambleaSufragioUniversal, .representacionProporcional,
      .consejoGobierno, .presidenteElegidoPorAsamblea, .presidenteNombradoPorRey,
      .responsabilidadPolitica]
    vigenteTerritorio.estatutoValido
        { estatutoEjemplo .reforzada151 [] with organizacion := org } = false ∧
      vigenteTerritorio.estatutoValido
        { estatutoEjemplo .ordinaria143 [] with organizacion := org } = true := by
  decide

/-- Arts. 147.3 y 152.2: requisitos de reforma de cada vía. -/
theorem requisitos_reforma :
    vigenteTerritorio.requisitosReforma .ordinaria143 =
        { procedimientoPropio := true, aprobacionCortes := true, rango := .organica,
          referendum := false } ∧
      vigenteTerritorio.requisitosReforma .reforzada151 =
        { procedimientoPropio := true, aprobacionCortes := true, rango := .organica,
          referendum := true } := by
  decide

/-- Arts. 147.3 y 152.2: una reforma sin referéndum vale para un Estatuto de la
vía ordinaria y no para uno de la vía del art. 151; por ley ordinaria no vale
para ninguno. -/
theorem reforma_referendum :
    let f : ReformaEstatuto :=
      { siguioProcedimientoPropio := true, aprobadaCortes := true, rango := .organica,
        referendumFavorable := false }
    vigenteTerritorio.reformaValida .ordinaria143 f = true ∧
      vigenteTerritorio.reformaValida .reforzada151 f = false ∧
      vigenteTerritorio.reformaValida .ordinaria143 { f with rango := .ordinaria } = false := by
  decide

/-- Art. 151.2: con y sin acuerdo hay referéndum provincial; con acuerdo precede
a las Cortes (4.º), sin acuerdo las sigue (5.º). -/
theorem pasos151_referendum (acuerdo : Bool) :
    Paso151.referendumProvincial ∈ ReglasTerritorio.pasos151 acuerdo := by
  cases acuerdo <;> decide

/-- Elaboración de ejemplo: tres provincias, acuerdo en la Comisión, ratificación
por 200 de 350 Diputados y 140 de 265 Senadores; la provincia 3 rechaza el
proyecto. -/
def elaboracionEjemplo : ReglasTerritorio.Elaboracion151 :=
  { ambito := [1, 2, 3], asamblea := ⟨20, 11, 20, 9⟩, mesesComision := 2,
    acuerdoComision := true,
    votoCongreso := { miembros := 350, aFavor := 200 },
    votoSenado := { miembros := 265, aFavor := 140 },
    referendum := [⟨1, 600, 1000⟩, ⟨2, 501, 1000⟩, ⟨3, 500, 1000⟩] }

/-- Art. 151.2.2.º: un acuerdo alcanzado en el tercer mes no cuenta. -/
theorem acuerdo_fuera_plazo :
    vigenteTerritorio.acuerdoEnPlazo { elaboracionEjemplo with mesesComision := 3 } = false := by
  decide

/-- Art. 151.3: el rechazo de la provincia 3 (empate) no impide constituir la
Comunidad entre la 1 y la 2. -/
theorem constitucion_parcial :
    vigenteTerritorio.ambitoConstituido composicionEjemplo elaboracionEjemplo = [1, 2] := by
  decide

/-- Art. 151.2: no se elabora un Estatuto sin una iniciativa válida del
apartado anterior ni cambiando las provincias que la impulsaron. -/
theorem ambito_exige_iniciativa :
    vigenteTerritorio.ambitoConstituido composicionEjemplo
        { elaboracionEjemplo with iniciativaValida := false } = [] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { elaboracionEjemplo with iniciativaProvincias := [1, 2] } = [] := by decide

/-- Art. 151.2.1.º: sin mayoría absoluta de la Asamblea (10 de 20) no hay
Estatuto. -/
theorem asamblea_mayoria_absoluta :
    vigenteTerritorio.ambitoConstituido composicionEjemplo
      { elaboracionEjemplo with asamblea := ⟨20, 10, 20, 10⟩ } = [] := by decide

/-- Regresión, art. 151.2.3.º-5.º: el referéndum tiene que dar un resultado por
cada provincia del ámbito. Si falta la provincia 3, si la 1 aparece dos veces,
si aparece una provincia de fuera o si hay más votos afirmativos que válidos,
no se constituye nada. Antes, sin la 3, la Comunidad se constituía entre la 1 y
la 2 como si la 3 no existiera. -/
theorem referendum_por_provincia :
    let x := elaboracionEjemplo
    vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with referendum := [⟨1, 600, 1000⟩, ⟨2, 501, 1000⟩] } = [] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with referendum := [⟨1, 600, 1000⟩, ⟨1, 100, 1000⟩, ⟨2, 501, 1000⟩] } = [] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with referendum := [⟨1, 600, 1000⟩, ⟨2, 501, 1000⟩, ⟨4, 900, 1000⟩] } = [] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with referendum := [⟨1, 600, 1000⟩, ⟨2, 1501, 1000⟩, ⟨3, 500, 1000⟩] } = [] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with ambito := [1, 2, 3, 3] } = [] := by
  decide

/-- Arts. 151.2 y 151.3: la Comunidad solo se constituye entre provincias de su
ámbito, para cualesquiera reglas, legislatura y elaboración. -/
theorem ambitoConstituido_en_ambito (r : ReglasTerritorio) (comp : ComposicionCamaras)
    (x : Elaboracion151) (p : Nat) (h : p ∈ r.ambitoConstituido comp x) : p ∈ x.ambito := by
  dsimp only [ambitoConstituido] at h
  split at h
  · simp only [provinciasAprobatorias, List.mem_filter] at h
    exact h.1
  · simp at h

/-- Regresión, art. 151.2.4.º: con acuerdo, los plenos de ambas Cámaras
ratifican. No basta el Congreso si el voto del Senado no alcanza la mayoría de
los presentes, ni vale un voto del Senado contado sobre 350 miembros. -/
theorem ratificacion_ambas_camaras :
    let x := elaboracionEjemplo
    vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with
          votoSenado := { miembros := 265, aFavor := 100, presentes := 250, enContra := 150 } }
        = [] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with votoSenado := { miembros := 350, aFavor := 200 } } = [] := by
  decide

/-- Art. 151.2.4.º: con acuerdo en plazo, si la votación del Senado no es válida
para la legislatura, no se constituye la Comunidad, para cualquier elaboración. -/
theorem ratificacion_exige_senado (comp : ComposicionCamaras) (x : Elaboracion151)
    (hac : vigenteTerritorio.acuerdoEnPlazo x = true)
    (hs : comp.votacionValida .senado x.votoSenado = false) :
    vigenteTerritorio.ambitoConstituido comp x = [] := by
  have hcam : vigenteTerritorio.estatuto.camarasRatificacion = [.congreso, .senado] := rfl
  have hap : vigenteTerritorio.aprobacionCortes151 comp x = false := by
    simp [aprobacionCortes151, hac, hcam, porCamara, hs]
  simp [ambitoConstituido, hap]

/-- Regresión, art. 151.2.5.º con art. 81.2: sin acuerdo en plazo, el Estatuto
se aprueba como ley orgánica. La mayoría de los presentes del Congreso (170 de
300 presentes) no basta; la mayoría absoluta (176 de 350) sí, una vez concluida
la tramitación. -/
theorem sin_acuerdo_ley_organica :
    let x := { elaboracionEjemplo with mesesComision := 3, tramitacionLey := true }
    vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with
          votoCongreso := { miembros := 350, aFavor := 170, presentes := 300, enContra := 130 } }
        = [] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with votoCongreso := { miembros := 350, aFavor := 176 } } = [1, 2] ∧
      vigenteTerritorio.ambitoConstituido composicionEjemplo
        { x with
          votoCongreso := { miembros := 350, aFavor := 176 }, tramitacionLey := false }
        = [] := by
  decide

/-! ### Control y coerción (arts. 153-155) -/

/-- Art. 153 b): el Gobierno solo controla las funciones delegadas del art.
150.2, y con dictamen previo del Consejo de Estado. -/
theorem control_gobierno :
    ActividadAutonomica.todas.filter
        (fun a => vigenteTerritorio.control.controladores a |>.contains .gobierno) =
      [.funcionesDelegadas] ∧
      vigenteTerritorio.control.exigeDictamen .funcionesDelegadas = true := by
  decide

/-- Art. 153 a): las normas autonómicas con fuerza de ley las controla solo el
Tribunal Constitucional. -/
theorem control_leyes_tc :
    vigenteTerritorio.control.controladores .normasConFuerzaLey = [.tribunalConstitucional] := by
  decide

/-- Art. 155.1: la aprobación del Congreso no sirve. -/
theorem medidas155_no_congreso (comp : ComposicionCamaras) (s : Supuesto155)
    (h : s.camara = .congreso) : vigenteTerritorio.control.medidas155 comp s = false := by
  simp [medidas155, h, vigenteTerritorio]

/-- Art. 155.1: sin mayoría absoluta del Senado no hay medidas. -/
theorem medidas155_mayoria (comp : ComposicionCamaras) (s : Supuesto155)
    (h : 2 * s.votacion.aFavor ≤ s.votacion.miembros) :
    vigenteTerritorio.control.medidas155 comp s = false := by
  simp [medidas155, vigenteTerritorio, Umbral.cumple, Umbral.mayoria]
  intros
  omega

/-- Art. 155.1: si el Presidente atiende el requerimiento, no hay medidas. -/
theorem medidas155_requerimiento_atendido (comp : ComposicionCamaras) (s : Supuesto155)
    (h : s.requerimientoAtendido = true) :
    vigenteTerritorio.control.medidas155 comp s = false := by
  simp [medidas155, h, vigenteTerritorio]

/-- Art. 155.1: una votación que no es válida para el Senado de la legislatura
no aprueba medidas, para cualesquiera reglas de control. -/
theorem medidas155_votacion_valida (r : ReglasControl) (comp : ComposicionCamaras)
    (s : Supuesto155) (h : comp.votacionValida s.camara s.votacion = false) :
    r.medidas155 comp s = false := by
  simp [medidas155, h]

/-- Art. 155.1: incumplimiento, requerimiento desatendido y mayoría absoluta
de los Senadores de la legislatura bastan. -/
theorem medidas155_procede (comp : ComposicionCamaras)
    (v : Votacion) (hv : comp.votacionValida .senado v = true)
    (hm : v.miembros = comp.senadores) (ha : 2 * v.aFavor > v.miembros) :
    vigenteTerritorio.control.medidas155 comp
      { incumpleObligaciones := true, atentaInteresGeneral := false,
        requerimientoAlPresidente := true, requerimientoAtendido := false,
        camara := .senado, votacion := v }
      = true := by
  simp [medidas155, vigenteTerritorio, Umbral.cumple, Umbral.mayoria, hv, hm]
  rw [← hm]
  exact ha

/-- Regresión, art. 155.1: 60 votos de una votación que declara 100 miembros
no son la mayoría absoluta de un Senado de 265, y una votación con más votos que
presentes no vale. -/
theorem medidas155_miembros_del_senado :
    let s : Supuesto155 :=
      { incumpleObligaciones := true, atentaInteresGeneral := false,
        requerimientoAlPresidente := true, requerimientoAtendido := false,
        camara := .senado, votacion := { miembros := 100, aFavor := 60 } }
    vigenteTerritorio.control.medidas155 composicionEjemplo s = false ∧
      vigenteTerritorio.control.medidas155 composicionEjemplo
        { s with
          votacion := { miembros := 265, aFavor := 200, presentes := 150, enContra := 0 } }
        = false := by
  decide

/-! ### Financiación (arts. 156-158) -/

/-- Art. 157.2: no caben tributos autonómicos sobre bienes situados fuera del
territorio. -/
theorem tributo_fuera_territorio :
    vigenteTerritorio.financiacion.medidaAdmisible ⟨true, false⟩ = false ∧
      vigenteTerritorio.financiacion.medidaAdmisible ⟨false, false⟩ = true := by
  decide

/-- Art. 158.2: el Fondo de Compensación se reparte entre Comunidades y, en su
caso, provincias; los municipios no son beneficiarios. -/
theorem beneficiarios_fondo :
    vigenteTerritorio.financiacion.beneficiariosFondo.contains .provincia = true ∧
      vigenteTerritorio.financiacion.beneficiariosFondo.contains .municipio = false := by
  decide

/-! ### Enmiendas de ejemplo -/

/-- Enmienda hipotética al art. 145.1 que admite la federación. -/
def enmiendaFederacion (r : ReglasTerritorio) : ReglasTerritorio :=
  { r with acceso := { r.acceso with federacionPermitida := true } }

theorem enmiendaFederacion_rompe :
    invariantesIncumplidos (enmiendaFederacion vigenteTerritorio) = ["sinFederacion"] := by
  decide

/-- Enmienda hipotética al art. 155.1 que exige tres quintos del Senado. Los
invariantes de la lista siguen intactos salvo `coercionPorSenado`, que fija la
mayoría absoluta; una votación de 140 sobre 265 deja de bastar. -/
def enmienda155TresQuintos (r : ReglasTerritorio) : ReglasTerritorio :=
  { r with control := { r.control with mayoria155 := .alMenos 3 5 } }

theorem enmienda155TresQuintos_efecto :
    let s : Supuesto155 :=
      { incumpleObligaciones := true, atentaInteresGeneral := false,
        requerimientoAlPresidente := true, requerimientoAtendido := false,
        camara := .senado, votacion := { miembros := 265, aFavor := 140 } }
    vigenteTerritorio.control.medidas155 composicionEjemplo s = true ∧
      (enmienda155TresQuintos vigenteTerritorio).control.medidas155 composicionEjemplo s = false ∧
      invariantesIncumplidos (enmienda155TresQuintos vigenteTerritorio) =
        ["coercionPorSenado"] := by
  decide

/-- Enmienda hipotética que pasa la sanidad entera al Estado (art. 149.1.16.ª).
El solapamiento con el art. 148.1.21.ª crece de una función a tres. -/
def enmiendaSanidadEstatal (r : ReglasTerritorio) : ReglasTerritorio :=
  { r with competencias := { r.competencias with
      exclusivasEstado := r.competencias.exclusivasEstado.map fun e =>
        if e.materia == .sanidad then { e with alcance := .integra } else e } }

theorem enmiendaSanidadEstatal_solapamientos :
    ((enmiendaSanidadEstatal vigenteTerritorio).competencias.solapamientos.filter
        (·.2.1 == .sanidad)).length = 3 := by
  decide

/-- Enmienda hipotética al art. 149.1.29.ª que reserva al Estado también la
policía autonómica sin suprimir la salvedad: rompe `salvedadesNoReservadas` y
la policía autonómica deja de ser asumible. -/
def enmiendaPoliciaEstatal (r : ReglasTerritorio) : ReglasTerritorio :=
  { r with competencias := { r.competencias with
      exclusivasEstado := r.competencias.exclusivasEstado ++
        [{ numero := 29, materia := .policiaAutonomica }] } }

theorem enmiendaPoliciaEstatal_rompe :
    invariantesIncumplidos (enmiendaPoliciaEstatal vigenteTerritorio) =
        ["salvedadesNoReservadas"] ∧
      (enmiendaPoliciaEstatal vigenteTerritorio).competencias.puedeAsumir estatutoForal151
        .textoOriginario .policiaAutonomica .ejecucion = false := by
  decide

end Propiedades

end CE78
