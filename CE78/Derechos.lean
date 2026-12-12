import CE78.Comun

/-!
# Título I. De los derechos y deberes fundamentales (arts. 10–55)

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`),
leído con `scripts/texto 10-55`. El art. 13.2 está en la redacción de la
Reforma de 27 de agosto de 1992 y el art. 49 en la de 15 de febrero de 2024.

El módulo registra el **estatuto jurídico** de cada precepto, no su
significado: quién es titular, qué garantías del art. 53 lo protegen, qué ley
lo desarrolla (arts. 53.1 y 81.1), si se suspende bajo el art. 55 y qué
prohibiciones, plazos y habilitaciones concretas fija el texto. Los conceptos
abiertos ("dignidad de la persona", "contenido esencial", "orden público")
quedan fuera.

Todas las reglas viven como datos en `ReglasDerechos`; `vigenteDerechos` es el
texto en vigor. Los predicados genéricos solo leen esos datos, de modo que una
`Enmienda` que cambie un campo cambia su evaluación.
-/

namespace CE78

namespace Derechos

/-! ## Referencias a preceptos -/

/-- Letra dentro de un apartado (art. 20.1 a) a d)). -/
inductive Letra where
  | a
  | b
  | c
  | d
  deriving Repr, DecidableEq

/-- Referencia a un precepto: artículo, apartado y letra.

INTERPRETACIÓN: los párrafos sin numerar (art. 19, segundo párrafo del art.
24.2, art. 55.2 in fine) no reciben número propio; se citan con el apartado o
artículo que los contiene. Se rechaza numerarlos como apartados ficticios,
porque el texto nunca los cita por separado. -/
structure Ref where
  articulo : Nat
  apartado : Option Nat := none
  letra : Option Letra := none
  deriving Repr, DecidableEq

namespace Ref

/-- Artículo entero. -/
def art (n : Nat) : Ref := { articulo := n }

/-- Apartado de un artículo. -/
def ap (n m : Nat) : Ref := { articulo := n, apartado := some m }

/-- Letra de un apartado. -/
def apLetra (n m : Nat) (l : Letra) : Ref :=
  { articulo := n, apartado := some m, letra := some l }

/-- `a.contiene b`: el precepto `b` está dentro de la remisión `a`.

INTERPRETACIÓN: una remisión a un artículo entero ("artículos 17", "artículo
19" en el art. 55.1) comprende todos sus apartados y letras. Se rechaza la
lectura que la limita al primer apartado. -/
def contiene (a b : Ref) : Bool :=
  a.articulo == b.articulo &&
    (match a.apartado with
     | none => true
     | some n => b.apartado == some n) &&
    (match a.letra with
     | none => true
     | some l => b.letra == some l)

theorem contiene_refl (a : Ref) : a.contiene a = true := by
  cases a with
  | mk n ap l => cases ap <;> cases l <;> simp [contiene]

end Ref

/-! ## Sistemática del Título I -/

/-- División del Título I a la que pertenece un artículo. -/
inductive Ubicacion where
  /-- Art. 10, antes del Capítulo primero. -/
  | encabezamiento
  /-- Capítulo primero, "De los españoles y los extranjeros". -/
  | capitulo1
  /-- Capítulo segundo, fuera de sus secciones (art. 14). -/
  | capitulo2SinSeccion
  /-- Capítulo segundo, Sección 1.ª, "De los derechos fundamentales y de las
  libertades públicas". -/
  | seccion1
  /-- Capítulo segundo, Sección 2.ª, "De los derechos y deberes de los
  ciudadanos". -/
  | seccion2
  /-- Capítulo tercero, "De los principios rectores de la política social y
  económica". -/
  | capitulo3
  /-- Capítulo cuarto, "De las garantías de las libertades y derechos
  fundamentales". -/
  | capitulo4
  /-- Capítulo quinto, "De la suspensión de los derechos y libertades". -/
  | capitulo5
  deriving Repr, DecidableEq

/-- Número de capítulo de cada división (0 para el art. 10). -/
def Ubicacion.capitulo : Ubicacion → Nat
  | .encabezamiento => 0
  | .capitulo1 => 1
  | .capitulo2SinSeccion | .seccion1 | .seccion2 => 2
  | .capitulo3 => 3
  | .capitulo4 => 4
  | .capitulo5 => 5

/-- Número de sección dentro del Capítulo segundo, si lo hay. -/
def Ubicacion.seccion : Ubicacion → Option Nat
  | .seccion1 => some 1
  | .seccion2 => some 2
  | _ => none

/-- Tramo de artículos consecutivos con la misma ubicación. -/
structure Tramo where
  desde : Nat
  hasta : Nat
  ubicacion : Ubicacion
  deriving Repr, DecidableEq

/-- Ámbito al que remite una regla: una división del Título I o un precepto. -/
inductive Ambito where
  /-- "este Título" (arts. 13.1, 25.2, 49.1, 54). -/
  | titulo
  /-- "Capítulo segundo", "Capítulo tercero" (art. 53). -/
  | capitulo (n : Nat)
  /-- "Sección primera del Capítulo segundo" (art. 53.2). -/
  | seccion (n : Nat)
  /-- Remisión a un precepto concreto. -/
  | precepto (x : Ref)
  deriving Repr, DecidableEq

/-! ## Personas y titularidad -/

/-- Situación de nacionalidad de una persona (arts. 11 y 13). -/
inductive Nacionalidad where
  | espanolOrigen
  | espanolNoOrigen
  | extranjero
  | apatrida
  deriving Repr, DecidableEq

def Nacionalidad.esEspanola : Nacionalidad → Bool
  | .espanolOrigen | .espanolNoOrigen => true
  | .extranjero | .apatrida => false

/-- Grupos que el texto nombra como titulares de un derecho o deber. -/
inductive Grupo where
  | detenidos
  | condenados
  | trabajadores
  | empresarios
  | padres
  | universidades
  deriving Repr, DecidableEq

/-- Persona a efectos de titularidad.

INTERPRETACIÓN: la pertenencia a un grupo (detenido, trabajador, padre) es un
hecho del caso que aporta quien consulta; el modelo no la deriva. -/
structure Persona where
  nacionalidad : Nacionalidad
  grupos : List Grupo := []
  deriving Repr

/-- Sujeto que el texto designa como titular.

INTERPRETACIÓN: `todos` reúne las fórmulas que nombran a cualquier persona sin
condición de nacionalidad: "Todos", "Toda persona", "Todas las personas",
"Nadie", "los individuos y las comunidades" (16.1), "personas físicas y
jurídicas" (27.6) y "El hombre y la mujer" (32.1). Para el art. 32.1 solo se
registra que no hay restricción de nacionalidad; la composición de la pareja
queda fuera por ser cuestión de significado. Se rechaza tratar estas fórmulas
como sujetas al régimen de extranjería del art. 13.1, porque el propio
precepto ya incluye a todos. -/
inductive Titular where
  | todos
  | espanoles
  /-- INTERPRETACIÓN: "los ciudadanos" (arts. 23, 30.4) equivale a "los
  españoles", como confirma el art. 13.2 al reservar a los españoles los
  derechos del art. 23. Se rechaza leer "ciudadanos" como residentes. -/
  | ciudadanos
  /-- Fórmula impersonal: "Se garantiza", "Se reconoce". -/
  | sinMencion
  /-- Titulares definidos por pertenecer a alguno de los grupos. -/
  | grupos (gs : List Grupo)
  /-- "los ciudadanos de otros países y los apátridas" (art. 13.4). -/
  | extranjerosYApatridas
  deriving Repr, DecidableEq

/-- Elecciones a efectos del art. 13.2. -/
inductive TipoEleccion where
  | municipales
  | otras
  deriving Repr, DecidableEq

/-- Resultado de preguntar si una persona es titular de un derecho. -/
inductive Titularidad where
  | si
  | no
  /-- En los términos que establezcan los tratados y la ley (art. 13.1). -/
  | segunTratadosYLey
  /-- En los términos que establezca la ley (art. 13.4). -/
  | segunLey
  /-- Art. 13.2: el derecho está reservado a los españoles, salvo el sufragio
  activo y pasivo en las `elecciones` listadas, que un tratado o una ley
  pueden establecer atendiendo a criterios de reciprocidad. Si existe esa
  norma lo dice `puedeSufragar`. -/
  | sufragioSegunTratadoOLey (elecciones : List TipoEleccion)
  deriving Repr, DecidableEq

/-- Entrada del catálogo de derechos.

INTERPRETACIÓN: el catálogo recoge los preceptos cuyo texto atribuye un
derecho, libertad o garantía a un sujeto ("derecho", "libertad", "se
garantiza", "nadie podrá") y los que el propio art. 55 llama "derechos"
(17.2, 18.2, 18.3, 20.5). Los mandatos dirigidos a los poderes públicos ("Los
poderes públicos promoverán…", arts. 39–52) no son entradas: su estatuto se
lee por ubicación con `garantiasDe`. -/
structure Derecho where
  ref : Ref
  nombre : String
  titular : Titular
  deriving Repr, DecidableEq

/-- Origen del contenido de un deber. -/
inductive FuenteDeber where
  /-- El texto fija el deber por sí mismo. -/
  | constitucion
  /-- El texto remite a la ley para fijarlo. -/
  | ley
  deriving Repr, DecidableEq

/-- Deber constitucional con titular explícito. -/
structure Deber where
  ref : Ref
  nombre : String
  titular : Titular
  fuente : FuenteDeber
  deriving Repr, DecidableEq

/-! ## Garantías (art. 53) -/

/-- Garantías que el art. 53 asocia a cada parte del Título I. -/
inductive Garantia where
  /-- Art. 53.1: vinculan a todos los poderes públicos. -/
  | vinculacionPoderesPublicos
  /-- Art. 53.1: "Sólo por ley… podrá regularse el ejercicio". -/
  | reservaLey
  /-- Art. 53.1: la ley debe respetar su contenido esencial. -/
  | contenidoEsencial
  /-- Art. 53.1 con art. 161.1 a): recurso de inconstitucionalidad. -/
  | recursoInconstitucionalidad
  /-- Art. 53.2: procedimiento basado en preferencia y sumariedad. -/
  | procedimientoPreferenteSumario
  /-- Art. 53.2 con art. 161.1 b): recurso de amparo. -/
  | recursoAmparo
  /-- Art. 53.3: informan la legislación, la práctica judicial y la actuación
  de los poderes públicos. -/
  | informaPoderesPublicos
  /-- Art. 53.3: alegables ante la jurisdicción ordinaria solo según las leyes
  que los desarrollen. -/
  | alegableSegunLey
  deriving Repr, DecidableEq

/-- Regla de garantía: los ámbitos a los que se aplica y lo que otorga. -/
structure ReglaGarantia where
  ambitos : List Ambito
  garantias : List Garantia
  deriving Repr, DecidableEq

/-- Nivel de protección resumido, derivado de las garantías. -/
inductive NivelProteccion where
  /-- Protegido en amparo (art. 53.2). -/
  | amparo
  /-- Reserva de ley sin amparo (art. 53.1). -/
  | legal
  /-- Principio rector (art. 53.3). -/
  | principio
  /-- Sin garantía del art. 53. -/
  | ninguno
  deriving Repr, DecidableEq

/-! ## Prohibiciones, medidas y colectivos -/

/-- Prohibiciones y exclusiones de contenido concreto. -/
inductive Prohibicion where
  /-- Art. 11.2. -/
  | privacionNacionalidadOrigen
  /-- Art. 13.3. -/
  | extradicionDelitosPoliticos
  /-- Art. 14. -/
  | discriminacion
  /-- Art. 15. -/
  | tortura
  /-- Art. 15. -/
  | tratosInhumanos
  /-- Art. 15, con la excepción de las leyes penales militares en guerra. -/
  | penaMuerte
  /-- Art. 16.2. -/
  | declaracionObligatoriaCreencias
  /-- Art. 16.3. -/
  | confesionEstatal
  /-- Art. 19, segundo párrafo. -/
  | limitacionSalidaPorMotivosPoliticos
  /-- Art. 20.2. -/
  | censuraPrevia
  /-- Art. 21.1. -/
  | autorizacionPreviaReunion
  /-- Art. 22.2: las asociaciones con fines o medios delictivos son ilegales. -/
  | asociacionesDelictivas
  /-- Art. 22.5. -/
  | asociacionesSecretas
  /-- Art. 22.5. -/
  | asociacionesParamilitares
  /-- Art. 25.2. -/
  | trabajosForzados
  /-- Art. 25.3: sanciones que, directa o subsidiariamente, impliquen
  privación de libertad. Ceñida a la Administración civil por `alcance`. -/
  | sancionAdministrativaPrivativaLibertad
  /-- Art. 26. Ceñida a la Administración civil y a las organizaciones
  profesionales por `alcance`. -/
  | tribunalesHonor
  /-- Art. 28.1. -/
  | afiliacionSindicalObligatoria
  /-- Art. 31.1. -/
  | tributosConfiscatorios
  /-- Art. 35.1. -/
  | discriminacionSexoTrabajo
  deriving Repr, DecidableEq

/-- Esfera orgánica a la que el texto ciñe una prohibición (arts. 25.3 y 26). -/
inductive Esfera where
  /-- "la Administración civil" (arts. 25.3 y 26). -/
  | administracionCivil
  /-- Administración militar: el texto no la nombra; se modela para poder
  decir que las prohibiciones ceñidas a la civil no la alcanzan. -/
  | administracionMilitar
  /-- "las organizaciones profesionales" (art. 26). -/
  | organizacionesProfesionales
  /-- Cualquier otra esfera. -/
  | otra
  deriving Repr, DecidableEq

/-- Prohibición con el precepto que la establece y su alcance. `alcance =
none` significa que la prohibición rige en toda esfera; `some es`, que solo
rige en las esferas `es`.

INTERPRETACIÓN: "La Administración civil no podrá imponer" (25.3) y "en el
ámbito de la Administración civil y de las organizaciones profesionales" (26)
delimitan la prohibición; fuera de esas esferas el Título I no la establece,
y en particular no alcanza a la Administración militar. Se rechaza leer los
arts. 25.3 y 26 como prohibiciones generales, porque el adjetivo "civil"
quedaría sin efecto. -/
structure ReglaProhibicion where
  prohibicion : Prohibicion
  ref : Ref
  alcance : Option (List Esfera)
  deriving Repr, DecidableEq

/-- La prohibición rige en la esfera `s`. -/
def ReglaProhibicion.aplicaEn (p : ReglaProhibicion) (s : Esfera) : Bool :=
  match p.alcance with
  | none => true
  | some es => es.contains s

/-- Medidas que restringen un derecho y que el texto somete a habilitación. -/
inductive Medida where
  | entradaDomicilio
  | intervencionComunicaciones
  | secuestroPublicaciones
  | disolucionAsociacion
  | suspensionAsociacion
  | disolucionFundacion
  | suspensionFundacion
  deriving Repr, DecidableEq

/-- Medida de asociaciones homóloga a una de fundaciones (art. 34.2). Es
taxonomía fija; qué apartados del art. 22 se extienden lo dice el dato
`remisionFundaciones`. -/
def Medida.homologaAsociacion : Medida → Option Medida
  | .disolucionFundacion => some .disolucionAsociacion
  | .suspensionFundacion => some .suspensionAsociacion
  | _ => none

/-- Título que habilita una medida restrictiva. -/
inductive Habilitacion where
  | consentimientoTitular
  | resolucionJudicial
  | resolucionJudicialMotivada
  | flagranteDelito
  deriving Repr, DecidableEq

/-- `h.satisface k`: aportar `h` cumple la exigencia `k`.

INTERPRETACIÓN: una resolución judicial motivada es una resolución judicial y
basta donde se pide esta; una resolución sin motivar no basta donde el art.
22.4 exige "resolución judicial motivada". Se rechaza tratarlas como
equivalentes. -/
def Habilitacion.satisface : Habilitacion → Habilitacion → Bool
  | .resolucionJudicialMotivada, .resolucionJudicial => true
  | h, k => h == k

/-- Habilitaciones que admite una medida, con el precepto que las fija. -/
structure ReglaMedida where
  medida : Medida
  habilitaciones : List Habilitacion
  ref : Ref
  deriving Repr, DecidableEq

/-- Colectivos para los que el texto prevé un régimen especial. -/
inductive Colectivo where
  /-- "Fuerzas o Institutos armados o … Cuerpos sometidos a disciplina militar"
  (arts. 28.1 y 29.2).

  INTERPRETACIÓN: ambos artículos nombran juntos a las Fuerzas o Institutos
  armados y a los Cuerpos de disciplina militar; se modelan como un solo
  colectivo. Se rechaza separarlos porque el texto nunca les da un régimen
  distinto. -/
  | disciplinaMilitar
  /-- "funcionarios públicos" (art. 28.1). -/
  | funcionarios
  deriving Repr, DecidableEq

/-- Clase de régimen especial. Cada clase la lee un predicado propio:
`leyPuedeExceptuar`, `leyRegulaPeculiaridades` y `ejercicioPermitido`. -/
inductive Limitacion where
  /-- "La ley podrá limitar o exceptuar el ejercicio de este derecho" (28.1). -/
  | limitableOExceptuable
  /-- "y regulará las peculiaridades de su ejercicio" (28.1): la ley modula
  el ejercicio, pero no puede exceptuarlo. -/
  | peculiaridades
  /-- "podrán ejercer este derecho sólo individualmente" (29.2). -/
  | soloIndividual
  deriving Repr, DecidableEq

/-- Régimen especial de un colectivo: el precepto que lo establece (`fuente`)
y el derecho sobre el que actúa (`afecta`).

INTERPRETACIÓN: el art. 29.2 fija el régimen ("este derecho … sólo
individualmente") pero el derecho afectado es el de petición del 29.1. Se
separan ambas referencias; se rechaza citar el 29.1 como fuente del régimen o
el 29.2 como derecho afectado. Del mismo modo, "este derecho" del 28.1 es la
libertad sindical del propio 28.1, no la huelga del 28.2. -/
structure ReglaColectivo where
  fuente : Ref
  afecta : Ref
  colectivo : Colectivo
  limitacion : Limitacion
  deriving Repr, DecidableEq

/-- Causa invocada para privar de bienes o derechos (art. 33.3). -/
inductive CausaPrivacion where
  | utilidadPublica
  | interesSocial
  /-- Cualquier causa distinta de las dos que nombra el 33.3. -/
  | otra
  deriving Repr, DecidableEq

/-- Privación concreta de bienes o derechos (art. 33.3). Todos los campos son
hechos del caso que aporta quien consulta.

INTERPRETACIÓN: que la causa esté "justificada", que la indemnización sea la
"correspondiente" y que se haya seguido "lo dispuesto por las leyes" son
juicios de hecho y de legalidad que el modelo no evalúa; recibe su resultado.
Se rechaza presumirlos a partir de la mera invocación de la causa. -/
structure Privacion where
  causa : CausaPrivacion
  causaJustificada : Bool
  indemnizacion : Bool
  conformeLeyes : Bool
  deriving Repr, DecidableEq

/-! ## Reservas de ley (arts. 53.1, 81.1 y remisiones) -/

/-- Materias que los arts. 10–55 remiten expresamente a la ley.

INTERPRETACIÓN: es remisión expresa toda mención de "la ley", "las leyes",
"por ley", "legislación", "ley penal", "ley penitenciaria" o "legalmente"
que encarga a una norma de ese rango fijar, regular, limitar o habilitar una
materia concreta, incluidas las que admiten tratado como alternativa (13.1 a
13.3). Quedan fuera las remisiones genéricas de los arts. 20.4 ("las leyes que
lo desarrollen") y 53 ("Sólo por ley", "las leyes que los desarrollen"), que
se leen con `garantiasDe` y `leyDesarrollo`, y las que solo nombran leyes
como objeto de otra acción (27.8, "el cumplimiento de las leyes"). Se rechaza
limitar la lista a las fórmulas "La ley regulará", porque dejaría fuera
habilitaciones tan concretas como la del art. 15. -/
inductive MateriaNominada where
  /-- Art. 11.1. -/
  | nacionalidad
  /-- Art. 13.1: "en los términos que establezcan los tratados y la ley". -/
  | libertadesExtranjeros
  /-- Art. 13.2: "por tratado o ley". -/
  | sufragioExtranjeros
  /-- Art. 13.3: "en cumplimiento de un tratado o de la ley". -/
  | extradicion
  /-- Art. 13.4. -/
  | asilo
  /-- Art. 15: "las leyes penales militares para tiempos de guerra". -/
  | penaMuerteMilitar
  /-- Art. 16.1: "el orden público protegido por la ley". -/
  | ordenPublicoCultos
  /-- Art. 17.1: "en los casos y en la forma previstos en la ley". -/
  | privacionLibertad
  /-- Art. 17.3. -/
  | asistenciaLetrado
  /-- Art. 17.4, primera frase. -/
  | habeasCorpus
  /-- Art. 17.4, segunda frase. -/
  | prisionProvisional
  /-- Art. 18.4. -/
  | informatica
  /-- Art. 19, segundo párrafo: entrada y salida de España. -/
  | entradaSalida
  /-- Art. 20.1 d): cláusula de conciencia y secreto profesional. -/
  | clausulaConciencia
  /-- Art. 20.3. -/
  | mediosComunicacion
  /-- Art. 23.2: "con los requisitos que señalen las leyes". -/
  | accesoCargos
  /-- Art. 24.2: "Juez ordinario predeterminado por la ley". -/
  | juezPredeterminado
  /-- Art. 24.2, segundo párrafo: dispensa de declarar por parentesco o
  secreto profesional. -/
  | dispensaDeclarar
  /-- Art. 25.1: "según la legislación vigente en aquel momento". -/
  | legalidadSancionadora
  /-- Art. 25.2: "la ley penitenciaria". -/
  | penitenciaria
  /-- Art. 27.7. -/
  | controlCentrosDocentes
  /-- Art. 27.9. -/
  | ayudasCentrosDocentes
  /-- Art. 27.10. -/
  | autonomiaUniversitaria
  /-- Art. 28.1: limitación o excepción para los militares y peculiaridades
  para los funcionarios. -/
  | sindicacionColectivos
  /-- Art. 28.2. -/
  | huelga
  /-- Art. 29.1: "en la forma y con los efectos que determine la ley". -/
  | peticion
  /-- Art. 29.2: "su legislación específica". -/
  | peticionMilitar
  /-- Art. 30.2: obligaciones militares. -/
  | obligacionesMilitares
  /-- Art. 30.2: objeción de conciencia, demás causas de exención y
  prestación social sustitutoria. -/
  | objecionConciencia
  /-- Art. 30.4. -/
  | deberesCatastrofe
  /-- Art. 31.3. -/
  | prestacionesPublicas
  /-- Art. 32.2. -/
  | matrimonio
  /-- Art. 33.2: "de acuerdo con las leyes". -/
  | funcionSocialPropiedad
  /-- Art. 33.3: "de conformidad con lo dispuesto por las leyes". -/
  | expropiacion
  /-- Art. 34.1: "con arreglo a la ley". -/
  | fundaciones
  /-- Art. 35.2. -/
  | estatutoTrabajadores
  /-- Art. 36. -/
  | colegiosProfesionales
  /-- Art. 37.1. -/
  | negociacionColectiva
  /-- Art. 37.2. -/
  | conflictoColectivo
  /-- Art. 39.2. -/
  | investigacionPaternidad
  /-- Art. 39.3: "en los demás casos en que legalmente proceda". -/
  | asistenciaHijosOtrosCasos
  /-- Art. 43.2. -/
  | salud
  /-- Art. 45.3. -/
  | sancionesAmbientales
  /-- Art. 46: "La ley penal sancionará". -/
  | patrimonioHistorico
  /-- Art. 49.1. -/
  | discapacidad
  /-- Art. 49.2. -/
  | organizacionesDiscapacidad
  /-- Art. 51.2. -/
  | organizacionesConsumidores
  /-- Art. 51.3. -/
  | comercioInterior
  /-- Art. 52. -/
  | organizacionesProfesionales
  /-- Art. 54. -/
  | defensorDelPueblo
  /-- Art. 55.2. -/
  | suspensionIndividual
  deriving Repr, DecidableEq

/-- Remisión a la ley con el tipo exigido y el precepto que la contiene. -/
structure ReservaLey where
  materia : MateriaNominada
  tipo : TipoLey
  ref : Ref
  deriving Repr, DecidableEq

/-- `leyBasta exigida aportada`: una ley del tipo aportado cumple la reserva.

INTERPRETACIÓN: una ley orgánica cumple una reserva de "ley" ordinaria, porque
"ley" sin calificar incluye a las orgánicas; una ordinaria no cumple una
reserva de ley orgánica (art. 81). Sin reserva, cualquier norma basta. -/
def leyBasta : Option TipoLey → Option TipoLey → Bool
  | none, _ => true
  | some .ordinaria, some _ => true
  | some .organica, some .organica => true
  | some _, _ => false

/-! ## Defensor del Pueblo (art. 54) -/

/-- Órganos que menciona el art. 54. -/
inductive Organo where
  | cortesGenerales
  | administracion
  deriving Repr, DecidableEq

/-- Art. 54. -/
structure ReglasDefensor where
  /-- "designado por éstas" (las Cortes Generales). -/
  designadoPor : Organo
  /-- "dando cuenta a las Cortes Generales". -/
  rindeCuentasA : Organo
  /-- "podrá supervisar la actividad de la Administración". -/
  supervisa : Organo
  /-- "defensa de los derechos comprendidos en este Título". -/
  ambito : List Ambito
  deriving Repr, DecidableEq

/-! ## Suspensión (art. 55) -/

/-- Exclusión de un precepto de la suspensión en un estado concreto. -/
structure ExcepcionSuspension where
  estado : EstadoExcepcional
  ref : Ref
  deriving Repr, DecidableEq

/-- Requisitos de la suspensión individual (art. 55.2). -/
inductive RequisitoSuspension where
  /-- "de forma individual … para personas determinadas". -/
  | individual
  /-- "con la necesaria intervención judicial". -/
  | intervencionJudicial
  /-- "y el adecuado control parlamentario". -/
  | controlParlamentario
  /-- "en relación con las investigaciones correspondientes a la actuación de
  bandas armadas o elementos terroristas". -/
  | investigacionBandasArmadas
  deriving Repr, DecidableEq

/-- Identificador de una persona en un caso concreto. El modelo no le da más
contenido que la igualdad. -/
abbrev IdPersona := Nat

/-- Suspensión individual concreta: personas a las que alcanza, preceptos,
requisitos que cumple y tipo de la ley que la ampara.

INTERPRETACIÓN: "para personas determinadas" exige que la suspensión nombre a
sus destinatarios; una suspensión sin personas no es válida y una válida solo
alcanza a las personas de `personas`. Se rechaza que una suspensión
individual válida produzca efectos generales. -/
structure SolicitudSuspension where
  personas : List IdPersona
  refs : List Ref
  cumple : List RequisitoSuspension
  ley : Option TipoLey
  deriving Repr, DecidableEq

/-- Situación en la que se evalúa un derecho de una persona.

`estado` y `suspendidosPorDeclaracion` describen una declaración del estado
de excepción o de sitio que ya se ha validado conforme al art. 116 ("en los
términos previstos en la Constitución", art. 55.1). Esa validación
(propuesta, autorización o declaración del Congreso, plazo y ámbito) es un
prerrequisito externo que este módulo no comprueba: la hace el módulo del
Gobierno, y aquí se recibe su resultado. Del mismo modo, la intervención
judicial y el control parlamentario del art. 55.2 son hechos que aporta quien
consulta en `SolicitudSuspension.cumple`.

`persona` es la persona cuyo derecho se evalúa; `none` significa que se
evalúa para una persona no determinada, a la que ninguna suspensión
individual alcanza.

INTERPRETACIÓN: la declaración del estado de excepción o de sitio no suspende
nada por sí misma; el art. 55.1 dice "podrán ser suspendidos", así que la
declaración debe enumerar los preceptos que suspende. Se rechaza la
suspensión automática de toda la lista del art. 55.1. -/
structure Contexto where
  estado : Option EstadoExcepcional := none
  suspendidosPorDeclaracion : List Ref := []
  persona : Option IdPersona := none
  suspensionesIndividuales : List SolicitudSuspension := []
  deriving Repr

/-- Plazo de un derecho en horas, con su precepto. -/
structure Plazo where
  horas : Nat
  ref : Ref
  deriving Repr, DecidableEq

/-! ## Otros datos del Capítulo primero -/

/-- Pautas interpretativas del art. 10.2. -/
inductive Canon where
  | declaracionUniversal
  | tratadosRatificados
  deriving Repr, DecidableEq

/-- Relación de un país con España a efectos del art. 11.3. -/
inductive VinculoPais where
  | iberoamericano
  | vinculacionParticular
  | otro
  deriving Repr, DecidableEq

/-- Delito a efectos de extradición (art. 13.3). -/
structure Delito where
  politico : Bool
  terrorismo : Bool
  deriving Repr, DecidableEq

end Derechos

open Derechos

/-! ## Reglas del Título I como datos -/

/-- Reglas del Título I. Cada campo es enmendable: los predicados de
`ReglasDerechos` solo leen estos datos. -/
structure ReglasDerechos where
  /-- Art. 10.2: textos conforme a los que se interpretan las normas sobre
  derechos fundamentales. -/
  canonesInterpretacion : List Canon
  /-- Sistemática del Título I (rúbricas de capítulos y secciones). -/
  ubicaciones : List Tramo
  /-- Art. 11.3: países donde los españoles pueden naturalizarse sin perder la
  nacionalidad de origen. -/
  paisesNaturalizacion : List VinculoPais
  /-- Art. 11.3: "aun cuando no reconozcan a sus ciudadanos un derecho
  recíproco". -/
  naturalizacionExigeReciprocidad : Bool
  /-- Art. 12: edad de la mayoría de los españoles. -/
  mayoriaEdad : Nat
  /-- Art. 13.1: régimen de los extranjeros en las libertades del Título. -/
  regimenExtranjeros : Titularidad
  /-- Art. 13.2: artículos cuyos derechos solo tienen los españoles. -/
  reservaEspanoles : List Nat
  /-- Art. 13.2: elecciones en que tratado o ley pueden dar sufragio activo y
  pasivo a extranjeros. -/
  sufragioExtranjeros : List TipoEleccion
  /-- Art. 13.2: apartados del art. 23 que contienen el sufragio activo y
  pasivo al que alcanza la salvedad. -/
  sufragioExtranjerosEn : List Ref
  /-- Art. 13.2: "atendiendo a criterios de reciprocidad". -/
  sufragioExigeReciprocidad : Bool
  /-- Art. 13.3: "sólo se concederá en cumplimiento de un tratado o de la
  ley". -/
  extradicionExigeTratadoOLey : Bool
  /-- Art. 13.3: "no considerándose como tales los actos de terrorismo". -/
  terrorismoNoEsPolitico : Bool
  /-- Art. 13.4: régimen del derecho de asilo. -/
  regimenAsilo : Titularidad
  /-- Catálogo de derechos por artículo y apartado. -/
  derechos : List Derecho
  /-- Deberes con titular explícito. -/
  deberes : List Deber
  /-- Prohibiciones de contenido concreto, con su alcance. -/
  prohibiciones : List ReglaProhibicion
  /-- Art. 15: "salvo lo que puedan disponer las leyes penales militares para
  tiempos de guerra". -/
  excepcionPenaMuerteMilitar : Bool
  /-- Art. 17.2: plazo máximo de la detención preventiva. -/
  plazoDetencion : Plazo
  /-- Arts. 18.2, 18.3, 20.5 y 22.4: habilitaciones de medidas restrictivas. -/
  medidas : List ReglaMedida
  /-- Art. 34.2: apartados del art. 22 que rigen también para fundaciones. -/
  remisionFundaciones : List Ref
  /-- Art. 21.2: comunicación previa de reuniones en lugares de tránsito
  público y manifestaciones. -/
  comunicacionPreviaReunion : Bool
  /-- Arts. 28.1 y 29.2: regímenes especiales de colectivos, con el precepto
  que los fija y el derecho sobre el que actúan. -/
  colectivos : List ReglaColectivo
  /-- Art. 33.3: causas que permiten privar de bienes y derechos. -/
  causasPrivacion : List CausaPrivacion
  /-- Art. 33.3: "causa justificada". -/
  privacionExigeJustificacion : Bool
  /-- Art. 33.3: "mediante la correspondiente indemnización". -/
  privacionExigeIndemnizacion : Bool
  /-- Art. 33.3: "de conformidad con lo dispuesto por las leyes". -/
  privacionExigeLey : Bool
  /-- Art. 27.4: "La enseñanza básica es obligatoria". -/
  ensenanzaBasicaObligatoria : Bool
  /-- Art. 27.4: "… y gratuita". -/
  ensenanzaBasicaGratuita : Bool
  /-- Art. 53: garantías por ámbito. -/
  reglasGarantia : List ReglaGarantia
  /-- Art. 81.1: ámbito cuyo desarrollo exige ley orgánica. -/
  desarrolloOrganico : List Ambito
  /-- Remisiones expresas a la ley en los arts. 10–55, en el sentido de
  `MateriaNominada`. -/
  reservas : List ReservaLey
  /-- Art. 54. -/
  defensor : ReglasDefensor
  /-- Art. 55.1: estados cuya declaración permite suspender. -/
  estadosSuspension : List EstadoExcepcional
  /-- Art. 55.1: derechos suspendibles en esos estados. -/
  suspendiblesEstado : List Ref
  /-- Art. 55.1, segunda frase: exclusiones por estado. -/
  excepcionesSuspension : List ExcepcionSuspension
  /-- Art. 55.2: derechos suspendibles para personas determinadas. -/
  suspendiblesIndividual : List Ref
  /-- Art. 55.2: requisitos de la suspensión individual. -/
  requisitosIndividual : List RequisitoSuspension
  /-- Art. 55.2, segundo párrafo: el uso injustificado o abusivo produce
  responsabilidad penal. -/
  abusoResponsabilidadPenal : Bool
  deriving Repr

/-- Texto en vigor del Título I. -/
def vigenteDerechos : ReglasDerechos where
  canonesInterpretacion := [.declaracionUniversal, .tratadosRatificados]
  ubicaciones :=
    [ ⟨10, 10, .encabezamiento⟩, ⟨11, 13, .capitulo1⟩,
      ⟨14, 14, .capitulo2SinSeccion⟩, ⟨15, 29, .seccion1⟩,
      ⟨30, 38, .seccion2⟩, ⟨39, 52, .capitulo3⟩,
      ⟨53, 54, .capitulo4⟩, ⟨55, 55, .capitulo5⟩ ]
  paisesNaturalizacion := [.iberoamericano, .vinculacionParticular]
  naturalizacionExigeReciprocidad := false
  mayoriaEdad := 18
  regimenExtranjeros := .segunTratadosYLey
  reservaEspanoles := [23]
  sufragioExtranjeros := [.municipales]
  sufragioExtranjerosEn := [.ap 23 1, .ap 23 2]
  sufragioExigeReciprocidad := true
  extradicionExigeTratadoOLey := true
  terrorismoNoEsPolitico := true
  regimenAsilo := .segunLey
  derechos :=
    [ ⟨.ap 13 4, "asilo", .extranjerosYApatridas⟩,
      ⟨.art 14, "igualdad ante la ley", .espanoles⟩,
      ⟨.art 15, "vida e integridad física y moral", .todos⟩,
      ⟨.ap 16 1, "libertad ideológica, religiosa y de culto", .todos⟩,
      ⟨.ap 16 2, "no declarar sobre ideología, religión o creencias", .todos⟩,
      ⟨.ap 17 1, "libertad y seguridad", .todos⟩,
      ⟨.ap 17 2, "límite de la detención preventiva", .grupos [.detenidos]⟩,
      ⟨.ap 17 3, "información, no declarar y abogado", .grupos [.detenidos]⟩,
      ⟨.ap 17 4, "habeas corpus", .grupos [.detenidos]⟩,
      ⟨.ap 18 1, "honor, intimidad y propia imagen", .sinMencion⟩,
      ⟨.ap 18 2, "inviolabilidad del domicilio", .sinMencion⟩,
      ⟨.ap 18 3, "secreto de las comunicaciones", .sinMencion⟩,
      ⟨.art 19, "residencia, circulación, entrada y salida", .espanoles⟩,
      ⟨.apLetra 20 1 .a, "libertad de expresión", .sinMencion⟩,
      ⟨.apLetra 20 1 .b, "producción y creación", .sinMencion⟩,
      ⟨.apLetra 20 1 .c, "libertad de cátedra", .sinMencion⟩,
      ⟨.apLetra 20 1 .d, "información veraz", .sinMencion⟩,
      ⟨.ap 20 5, "secuestro solo por resolución judicial", .sinMencion⟩,
      ⟨.ap 21 1, "reunión", .sinMencion⟩,
      ⟨.ap 22 1, "asociación", .sinMencion⟩,
      ⟨.ap 23 1, "participación en los asuntos públicos", .ciudadanos⟩,
      ⟨.ap 23 2, "acceso a funciones y cargos públicos", .ciudadanos⟩,
      ⟨.ap 24 1, "tutela judicial efectiva", .todos⟩,
      ⟨.ap 24 2, "garantías procesales", .todos⟩,
      ⟨.ap 25 1, "legalidad penal y sancionadora", .todos⟩,
      ⟨.ap 25 2, "derechos del condenado", .grupos [.condenados]⟩,
      ⟨.ap 27 1, "educación y libertad de enseñanza", .todos⟩,
      ⟨.ap 27 3, "formación religiosa y moral de los hijos", .grupos [.padres]⟩,
      ⟨.ap 27 6, "creación de centros docentes", .todos⟩,
      ⟨.ap 27 10, "autonomía universitaria", .grupos [.universidades]⟩,
      ⟨.ap 28 1, "libertad sindical", .todos⟩,
      ⟨.ap 28 2, "huelga", .grupos [.trabajadores]⟩,
      ⟨.ap 29 1, "petición", .espanoles⟩,
      ⟨.ap 30 1, "defender a España", .espanoles⟩,
      ⟨.ap 30 2, "objeción de conciencia", .sinMencion⟩,
      ⟨.ap 32 1, "matrimonio", .todos⟩,
      ⟨.ap 33 1, "propiedad privada y herencia", .sinMencion⟩,
      ⟨.ap 33 3, "no ser privado de bienes y derechos sin causa, indemnización y ley", .todos⟩,
      ⟨.ap 34 1, "fundación", .sinMencion⟩,
      ⟨.ap 35 1, "trabajo y libre elección de profesión", .espanoles⟩,
      ⟨.ap 37 1, "negociación colectiva", .grupos [.trabajadores, .empresarios]⟩,
      ⟨.ap 37 2, "medidas de conflicto colectivo", .grupos [.trabajadores, .empresarios]⟩,
      ⟨.art 38, "libertad de empresa", .sinMencion⟩,
      ⟨.ap 43 1, "protección de la salud", .sinMencion⟩,
      ⟨.ap 44 1, "acceso a la cultura", .todos⟩,
      ⟨.ap 45 1, "medio ambiente adecuado", .todos⟩,
      ⟨.art 47, "vivienda digna y adecuada", .espanoles⟩ ]
  deberes :=
    [ ⟨.ap 27 4, "enseñanza básica obligatoria", .sinMencion, .constitucion⟩,
      ⟨.ap 30 1, "defender a España", .espanoles, .constitucion⟩,
      ⟨.ap 30 2, "obligaciones militares", .espanoles, .ley⟩,
      ⟨.ap 30 4, "deberes en grave riesgo, catástrofe o calamidad", .ciudadanos, .ley⟩,
      ⟨.ap 31 1, "contribuir al sostenimiento de los gastos públicos", .todos, .constitucion⟩,
      ⟨.ap 32 2, "deberes de los cónyuges", .sinMencion, .ley⟩,
      ⟨.ap 35 1, "trabajar", .espanoles, .constitucion⟩,
      ⟨.ap 39 3, "asistencia a los hijos", .grupos [.padres], .constitucion⟩,
      ⟨.ap 43 2, "deberes respecto de la salud", .todos, .ley⟩,
      ⟨.ap 45 1, "conservar el medio ambiente", .todos, .constitucion⟩ ]
  prohibiciones :=
    [ ⟨.privacionNacionalidadOrigen, .ap 11 2, none⟩,
      ⟨.extradicionDelitosPoliticos, .ap 13 3, none⟩,
      ⟨.discriminacion, .art 14, none⟩,
      ⟨.tortura, .art 15, none⟩,
      ⟨.tratosInhumanos, .art 15, none⟩,
      ⟨.penaMuerte, .art 15, none⟩,
      ⟨.declaracionObligatoriaCreencias, .ap 16 2, none⟩,
      ⟨.confesionEstatal, .ap 16 3, none⟩,
      ⟨.limitacionSalidaPorMotivosPoliticos, .art 19, none⟩,
      ⟨.censuraPrevia, .ap 20 2, none⟩,
      ⟨.autorizacionPreviaReunion, .ap 21 1, none⟩,
      ⟨.asociacionesDelictivas, .ap 22 2, none⟩,
      ⟨.asociacionesSecretas, .ap 22 5, none⟩,
      ⟨.asociacionesParamilitares, .ap 22 5, none⟩,
      ⟨.trabajosForzados, .ap 25 2, none⟩,
      ⟨.sancionAdministrativaPrivativaLibertad, .ap 25 3, some [.administracionCivil]⟩,
      ⟨.tribunalesHonor, .art 26,
        some [.administracionCivil, .organizacionesProfesionales]⟩,
      ⟨.afiliacionSindicalObligatoria, .ap 28 1, none⟩,
      ⟨.tributosConfiscatorios, .ap 31 1, none⟩,
      ⟨.discriminacionSexoTrabajo, .ap 35 1, none⟩ ]
  excepcionPenaMuerteMilitar := true
  plazoDetencion := ⟨72, .ap 17 2⟩
  medidas :=
    [ ⟨.entradaDomicilio,
        [.consentimientoTitular, .resolucionJudicial, .flagranteDelito], .ap 18 2⟩,
      ⟨.intervencionComunicaciones, [.resolucionJudicial], .ap 18 3⟩,
      ⟨.secuestroPublicaciones, [.resolucionJudicial], .ap 20 5⟩,
      ⟨.disolucionAsociacion, [.resolucionJudicialMotivada], .ap 22 4⟩,
      ⟨.suspensionAsociacion, [.resolucionJudicialMotivada], .ap 22 4⟩ ]
  remisionFundaciones := [.ap 22 2, .ap 22 4]
  comunicacionPreviaReunion := true
  colectivos :=
    [ ⟨.ap 28 1, .ap 28 1, .disciplinaMilitar, .limitableOExceptuable⟩,
      ⟨.ap 28 1, .ap 28 1, .funcionarios, .peculiaridades⟩,
      ⟨.ap 29 2, .ap 29 1, .disciplinaMilitar, .soloIndividual⟩ ]
  causasPrivacion := [.utilidadPublica, .interesSocial]
  privacionExigeJustificacion := true
  privacionExigeIndemnizacion := true
  privacionExigeLey := true
  ensenanzaBasicaObligatoria := true
  ensenanzaBasicaGratuita := true
  reglasGarantia :=
    [ -- Art. 53.1.
      ⟨[.capitulo 2],
        [.vinculacionPoderesPublicos, .reservaLey, .contenidoEsencial,
          .recursoInconstitucionalidad]⟩,
      -- Art. 53.2, primera frase.
      ⟨[.precepto (.art 14), .seccion 1], [.procedimientoPreferenteSumario, .recursoAmparo]⟩,
      -- Art. 53.2, última frase.
      ⟨[.precepto (.ap 30 2)], [.recursoAmparo]⟩,
      -- Art. 53.3.
      ⟨[.capitulo 3], [.informaPoderesPublicos, .alegableSegunLey]⟩ ]
  desarrolloOrganico := [.seccion 1]
  reservas :=
    [ ⟨.nacionalidad, .ordinaria, .ap 11 1⟩,
      ⟨.libertadesExtranjeros, .ordinaria, .ap 13 1⟩,
      ⟨.sufragioExtranjeros, .ordinaria, .ap 13 2⟩,
      ⟨.extradicion, .ordinaria, .ap 13 3⟩,
      ⟨.asilo, .ordinaria, .ap 13 4⟩,
      ⟨.penaMuerteMilitar, .ordinaria, .art 15⟩,
      ⟨.ordenPublicoCultos, .ordinaria, .ap 16 1⟩,
      ⟨.privacionLibertad, .ordinaria, .ap 17 1⟩,
      ⟨.asistenciaLetrado, .ordinaria, .ap 17 3⟩,
      ⟨.habeasCorpus, .ordinaria, .ap 17 4⟩,
      ⟨.prisionProvisional, .ordinaria, .ap 17 4⟩,
      ⟨.informatica, .ordinaria, .ap 18 4⟩,
      ⟨.entradaSalida, .ordinaria, .art 19⟩,
      ⟨.clausulaConciencia, .ordinaria, .apLetra 20 1 .d⟩,
      ⟨.mediosComunicacion, .ordinaria, .ap 20 3⟩,
      ⟨.accesoCargos, .ordinaria, .ap 23 2⟩,
      ⟨.juezPredeterminado, .ordinaria, .ap 24 2⟩,
      ⟨.dispensaDeclarar, .ordinaria, .ap 24 2⟩,
      ⟨.legalidadSancionadora, .ordinaria, .ap 25 1⟩,
      ⟨.penitenciaria, .ordinaria, .ap 25 2⟩,
      ⟨.controlCentrosDocentes, .ordinaria, .ap 27 7⟩,
      ⟨.ayudasCentrosDocentes, .ordinaria, .ap 27 9⟩,
      ⟨.autonomiaUniversitaria, .ordinaria, .ap 27 10⟩,
      ⟨.sindicacionColectivos, .ordinaria, .ap 28 1⟩,
      ⟨.huelga, .ordinaria, .ap 28 2⟩,
      ⟨.peticion, .ordinaria, .ap 29 1⟩,
      ⟨.peticionMilitar, .ordinaria, .ap 29 2⟩,
      ⟨.obligacionesMilitares, .ordinaria, .ap 30 2⟩,
      ⟨.objecionConciencia, .ordinaria, .ap 30 2⟩,
      ⟨.deberesCatastrofe, .ordinaria, .ap 30 4⟩,
      ⟨.prestacionesPublicas, .ordinaria, .ap 31 3⟩,
      ⟨.matrimonio, .ordinaria, .ap 32 2⟩,
      ⟨.funcionSocialPropiedad, .ordinaria, .ap 33 2⟩,
      ⟨.expropiacion, .ordinaria, .ap 33 3⟩,
      ⟨.fundaciones, .ordinaria, .ap 34 1⟩,
      ⟨.estatutoTrabajadores, .ordinaria, .ap 35 2⟩,
      ⟨.colegiosProfesionales, .ordinaria, .art 36⟩,
      ⟨.negociacionColectiva, .ordinaria, .ap 37 1⟩,
      ⟨.conflictoColectivo, .ordinaria, .ap 37 2⟩,
      ⟨.investigacionPaternidad, .ordinaria, .ap 39 2⟩,
      ⟨.asistenciaHijosOtrosCasos, .ordinaria, .ap 39 3⟩,
      ⟨.salud, .ordinaria, .ap 43 2⟩,
      ⟨.sancionesAmbientales, .ordinaria, .ap 45 3⟩,
      ⟨.patrimonioHistorico, .ordinaria, .art 46⟩,
      ⟨.discapacidad, .ordinaria, .ap 49 1⟩,
      ⟨.organizacionesDiscapacidad, .ordinaria, .ap 49 2⟩,
      ⟨.organizacionesConsumidores, .ordinaria, .ap 51 2⟩,
      ⟨.comercioInterior, .ordinaria, .ap 51 3⟩,
      ⟨.organizacionesProfesionales, .ordinaria, .art 52⟩,
      ⟨.defensorDelPueblo, .organica, .art 54⟩,
      ⟨.suspensionIndividual, .organica, .ap 55 2⟩ ]
  defensor :=
    { designadoPor := .cortesGenerales
      rindeCuentasA := .cortesGenerales
      supervisa := .administracion
      ambito := [.titulo] }
  estadosSuspension := [.excepcion, .sitio]
  suspendiblesEstado :=
    [ .art 17, .ap 18 2, .ap 18 3, .art 19, .apLetra 20 1 .a, .apLetra 20 1 .d,
      .ap 20 5, .art 21, .ap 28 2, .ap 37 2 ]
  excepcionesSuspension := [⟨.excepcion, .ap 17 3⟩]
  suspendiblesIndividual := [.ap 17 2, .ap 18 2, .ap 18 3]
  requisitosIndividual :=
    [.individual, .intervencionJudicial, .controlParlamentario, .investigacionBandasArmadas]
  abusoResponsabilidadPenal := true

namespace ReglasDerechos

variable (r : ReglasDerechos)

/-! ## Predicados genéricos -/

/-- División del Título I a la que pertenece el artículo `n`, si está en él. -/
def ubicacionDe (n : Nat) : Option Ubicacion :=
  (r.ubicaciones.find? (fun t => decide (t.desde ≤ n) && decide (n ≤ t.hasta))).map
    (·.ubicacion)

/-- El ámbito `a` comprende el precepto `x`. -/
def cubre (a : Ambito) (x : Ref) : Bool :=
  match a with
  | .titulo => (r.ubicacionDe x.articulo).isSome
  | .capitulo n =>
    match r.ubicacionDe x.articulo with
    | some u => u.capitulo == n
    | none => false
  | .seccion n =>
    match r.ubicacionDe x.articulo with
    | some u => u.seccion == some n
    | none => false
  | .precepto p => p.contiene x

/-- Alguno de los ámbitos comprende `x`. -/
def cubreAlguno (as : List Ambito) (x : Ref) : Bool := as.any (r.cubre · x)

/-! ### Capítulo primero (arts. 11–13) -/

/-- Art. 12: un español de `edad` años es mayor de edad. El predicado no
pregunta la nacionalidad; `mayoriaArt12` la tiene en cuenta. -/
abbrev mayorDeEdad (edad : Nat) : Prop := r.mayoriaEdad ≤ edad

/-- Art. 12: lo que dice el texto sobre la mayoría de edad de la persona `p`
a los `edad` años; `none` si no dice nada.

INTERPRETACIÓN: "Los españoles son mayores de edad a los dieciocho años"
fija la mayoría solo para los españoles; para extranjeros y apátridas la
Constitución no fija edad alguna. Se rechaza leer el art. 12 como una edad
universal aplicable a toda persona en España. -/
def mayoriaArt12 (p : Persona) (edad : Nat) : Option Bool :=
  if p.nacionalidad.esEspanola then some (decide (r.mayoriaEdad ≤ edad)) else none

/-- Art. 10.2: `c` es pauta de interpretación de las normas sobre derechos. -/
abbrev pautaInterpretativa (c : Canon) : Prop := c ∈ r.canonesInterpretacion

/-- El Título I prohíbe `q` en alguna esfera. -/
abbrev prohibido (q : Prohibicion) : Prop := ∃ p ∈ r.prohibiciones, p.prohibicion = q

/-- El Título I prohíbe `q` en la esfera `s` (arts. 25.3 y 26 para las
prohibiciones de alcance limitado). -/
abbrev prohibidoEn (q : Prohibicion) (s : Esfera) : Prop :=
  ∃ p ∈ r.prohibiciones, p.prohibicion = q ∧ p.aplicaEn s = true

/-- Art. 25.3: una Administración de la esfera `s` puede imponer una sanción;
`privativaLibertad` indica que la sanción implica privación de libertad,
directa o subsidiariamente.

INTERPRETACIÓN: "directa o subsidiariamente" cubre la sanción que priva de
libertad por sí misma y la que lo hace como sustitución de otra impagada o
incumplida; quien consulta marca ambas con `privativaLibertad`. Se rechaza
limitar el 25.3 a la privación directa. -/
abbrev sancionAdministrativaPermitida (s : Esfera) (privativaLibertad : Bool) : Prop :=
  ¬ (privativaLibertad = true ∧ r.prohibidoEn .sancionAdministrativaPrivativaLibertad s)

/-- Art. 26: el Título I prohíbe los Tribunales de Honor en la esfera `s`. -/
abbrev tribunalHonorProhibido (s : Esfera) : Prop := r.prohibidoEn .tribunalesHonor s

/-- Art. 11.2: quien tiene nacionalidad `n` puede ser privado de ella.

INTERPRETACIÓN: la privación de la nacionalidad derivativa queda remitida a la
ley (art. 11.1) y por eso es posible; el texto solo excluye la de origen. Se
rechaza extender la protección del 11.2 a los españoles no de origen. -/
abbrev puedeSerPrivadoNacionalidad (n : Nacionalidad) : Prop :=
  n.esEspanola = true ∧ ¬ (n = .espanolOrigen ∧ r.prohibido .privacionNacionalidadOrigen)

/-- Art. 11.3: un español de origen se naturaliza en un país de vínculo `v`
sin perder la nacionalidad de origen.

INTERPRETACIÓN: la segunda frase del 11.3 no exige tratado de doble
nacionalidad; basta que el país sea de los de la primera frase. Se rechaza
condicionarla a la existencia del tratado mencionado antes. -/
abbrev conservaOrigenAlNaturalizarse (n : Nacionalidad) (v : VinculoPais)
    (reciproco : Bool) : Prop :=
  n = .espanolOrigen ∧ v ∈ r.paisesNaturalizacion ∧
    (r.naturalizacionExigeReciprocidad = false ∨ reciproco = true)

/-- Art. 13.2: sufragio activo y pasivo de una persona en unas elecciones.
`reciprocidad` indica que se atiende a ese criterio; `previsto`, que un
tratado o ley lo establece.

INTERPRETACIÓN: "podrá establecerse por tratado o ley" es una habilitación,
no un derecho directo: sin tratado o ley el extranjero no vota. Se rechaza
que la reciprocidad baste sin norma. -/
abbrev puedeSufragar (p : Persona) (e : TipoEleccion) (reciprocidad previsto : Bool) : Prop :=
  p.nacionalidad.esEspanola = true ∨
    (e ∈ r.sufragioExtranjeros ∧
      (r.sufragioExigeReciprocidad = false ∨ reciprocidad = true) ∧ previsto = true)

/-- Art. 13.3: el delito cuenta como político a efectos de extradición. -/
abbrev esPoliticoAEfectosExtradicion (d : Delito) : Prop :=
  d.politico = true ∧ ¬ (r.terrorismoNoEsPolitico = true ∧ d.terrorismo = true)

/-- Art. 13.3: cabe conceder la extradición. `base` indica que hay tratado o
ley que la ampara.

INTERPRETACIÓN: "atendiendo al principio de reciprocidad" es un criterio de
aplicación, no un requisito de validez; no se modela. Se rechaza exigir
reciprocidad efectiva como condición. -/
abbrev extradicionPosible (d : Delito) (base : Bool) : Prop :=
  (r.extradicionExigeTratadoOLey = false ∨ base = true) ∧
    ¬ (r.prohibido .extradicionDelitosPoliticos ∧ r.esPoliticoAEfectosExtradicion d)

/-! ### Titularidad -/

/-- Entrada del catálogo para el precepto exacto `x`. -/
def derechoEn (x : Ref) : Option Derecho := r.derechos.find? (·.ref == x)

/-- Derechos reconocidos en el artículo `n`. -/
def derechosDelArticulo (n : Nat) : List Derecho :=
  r.derechos.filter (·.ref.articulo == n)

/-- Art. 13.2: el precepto `x` contiene el sufragio al que alcanza la
salvedad y hay elecciones en las que cabe.

INTERPRETACIÓN: el sufragio activo está en el art. 23.1 ("representantes,
libremente elegidos en elecciones periódicas por sufragio universal") y el
pasivo en el 23.2 ("acceder … a las funciones y cargos públicos"); la
salvedad alcanza a ambos apartados, pero solo en cuanto al sufragio en las
elecciones listadas. Se rechaza tanto leer la salvedad como apertura de todo
el art. 23 como negar a los extranjeros toda titularidad mientras no haya
tratado o ley, porque la habilitación existe en el texto con independencia
de que se use. -/
def salvedadSufragio (x : Ref) : Bool :=
  !r.sufragioExtranjeros.isEmpty && r.sufragioExtranjerosEn.any (·.contiene x)

/-- Titularidad de un derecho para una persona (arts. 13.1, 13.2 y 13.4).

INTERPRETACIÓN: el art. 13.1 se aplica a los derechos que el texto atribuye a
"los españoles", a "los ciudadanos" o en forma impersonal; los extranjeros
los tienen en los términos de tratados y ley. Los derechos de titular
universal o de grupo sin mención de nacionalidad los tienen directamente.
La reserva del 13.2 prevalece sobre todo lo anterior, con su salvedad para
el sufragio (`salvedadSufragio`), que da una titularidad condicionada y no
una negativa. Se rechaza aplicar el 13.1 a "Todos"/"Nadie", que ya incluye a
los extranjeros. -/
def titularidad (p : Persona) (d : Derecho) : Titularidad :=
  let enGrupo (gs : List Grupo) : Titularidad :=
    if gs.any (p.grupos.contains ·) then .si else .no
  if p.nacionalidad.esEspanola then
    match d.titular with
    | .extranjerosYApatridas => .no
    | .grupos gs => enGrupo gs
    | _ => .si
  else if r.reservaEspanoles.contains d.ref.articulo then
    if r.salvedadSufragio d.ref then .sufragioSegunTratadoOLey r.sufragioExtranjeros else .no
  else
    match d.titular with
    | .todos => .si
    | .grupos gs => enGrupo gs
    | .extranjerosYApatridas => r.regimenAsilo
    | .espanoles | .ciudadanos | .sinMencion => r.regimenExtranjeros

/-- Titularidad del derecho reconocido exactamente en `x`, si existe. -/
def titularidadEn (p : Persona) (x : Ref) : Option Titularidad :=
  (r.derechoEn x).map (r.titularidad p)

/-! ### Deberes -/

/-- Entrada de deber para el precepto exacto `x`. -/
def deberEn (x : Ref) : Option Deber := r.deberes.find? (·.ref == x)

/-- La persona está sujeta al deber.

INTERPRETACIÓN: el régimen de extranjería del art. 13.1 extiende libertades,
no deberes; los deberes de "los españoles" o "los ciudadanos" no alcanzan a
los extranjeros. Se rechaza extenderles los deberes por analogía. -/
def obligado (p : Persona) (d : Deber) : Bool :=
  match d.titular with
  | .espanoles | .ciudadanos => p.nacionalidad.esEspanola
  | .grupos gs => gs.any (p.grupos.contains ·)
  | .extranjerosYApatridas => !p.nacionalidad.esEspanola
  | .todos | .sinMencion => true

/-- Sujeción al deber recogido exactamente en `x`, si existe. -/
def obligadoEn (p : Persona) (x : Ref) : Option Bool :=
  (r.deberEn x).map (obligado p)

/-- Art. 39.3: deber de asistencia a un hijo de `edadHijo` años por razón de
minoría de edad.

INTERPRETACIÓN: "minoría de edad" se mide con la mayoría del art. 12. Los
"demás casos en que legalmente proceda" quedan remitidos a la ley y no se
modelan. Se rechaza una edad propia para el 39.3. -/
abbrev asistenciaPorMinoria (edadHijo : Nat) : Prop := edadHijo < r.mayoriaEdad

/-! ### Garantías del art. 53 -/

/-- Garantías que el art. 53 da al precepto `x`, acumuladas por regla. -/
def garantiasDe (x : Ref) : List Garantia :=
  r.reglasGarantia.flatMap fun g => if r.cubreAlguno g.ambitos x then g.garantias else []

/-- `x` goza de la garantía `g`. -/
abbrev tieneGarantia (x : Ref) (g : Garantia) : Prop := g ∈ r.garantiasDe x

/-- Nivel de protección de `x`.

INTERPRETACIÓN: el nivel resume la garantía más fuerte presente, en el orden
amparo, reserva de ley, principio informador. Se rechaza un orden que ponga
la reserva de ley por encima del amparo. -/
def nivelProteccion (x : Ref) : NivelProteccion :=
  let gs := r.garantiasDe x
  if gs.contains .recursoAmparo then .amparo
  else if gs.contains .reservaLey then .legal
  else if gs.contains .informaPoderesPublicos then .principio
  else .ninguno

/-! ### Reservas de ley -/

/-- Tipo de ley que exige una materia remitida expresamente. -/
def leyNominada (m : MateriaNominada) : Option TipoLey :=
  (r.reservas.find? (·.materia == m)).map (·.tipo)

/-- Tipo de ley que exige el **desarrollo** del derecho `x` (arts. 81.1 y
53.1).

INTERPRETACIÓN: "derechos fundamentales y libertades públicas" del art. 81.1
se lee con la rúbrica de la Sección 1.ª del Capítulo segundo, que usa esas
mismas palabras. Se rechaza incluir el art. 14 o todo el Capítulo segundo. -/
def leyDesarrollo (x : Ref) : Option TipoLey :=
  if r.cubreAlguno r.desarrolloOrganico x then some .organica
  else if (r.garantiasDe x).contains .reservaLey then some .ordinaria
  else none

/-- Tipo de ley que exige la **regulación del ejercicio** de `x` (art. 53.1).

INTERPRETACIÓN: el art. 53.1 dice "Sólo por ley" sin calificarla y el 81.1
habla de "desarrollo"; regular el ejercicio y desarrollar son materias
distintas. Se rechaza exigir ley orgánica para toda regulación del ejercicio
de la Sección 1.ª. -/
def leyEjercicio (x : Ref) : Option TipoLey :=
  if (r.garantiasDe x).contains .reservaLey then some .ordinaria else none

/-! ### Medidas restrictivas -/

/-- Exigencias directas de una medida en la tabla. -/
def reglaMedida (m : Medida) : Option ReglaMedida := r.medidas.find? (·.medida == m)

/-- Habilitaciones que exige la medida; `none` si el texto no la somete a
ninguna. Las de fundaciones se toman de la medida homóloga de asociaciones
cuando su apartado figura en la remisión del art. 34.2. -/
def exigencias (m : Medida) : Option (List Habilitacion) :=
  match m.homologaAsociacion with
  | some m' =>
    match r.reglaMedida m' with
    | some rm =>
      if r.remisionFundaciones.any (·.contiene rm.ref) then some rm.habilitaciones else none
    | none => none
  | none => (r.reglaMedida m).map (·.habilitaciones)

/-- Evaluación de la medida con las habilitaciones aportadas. -/
def evaluarMedida (m : Medida) (hs : List Habilitacion) : Bool :=
  match r.exigencias m with
  | none => true
  | some req => hs.any fun h => req.any (h.satisface ·)

/-- La medida es lícita con las habilitaciones aportadas. -/
abbrev medidaLicita (m : Medida) (hs : List Habilitacion) : Prop :=
  r.evaluarMedida m hs = true

/-- Art. 22.2, aplicado a fundaciones por el art. 34.2: una fundación con
fines o medios delictivos es ilegal. -/
abbrev fundacionIlegal (finesDelictivos : Bool) : Prop :=
  finesDelictivos = true ∧
    ∃ p ∈ r.prohibiciones, p.prohibicion = .asociacionesDelictivas ∧
      ∃ y ∈ r.remisionFundaciones, y.contiene p.ref = true

/-! ### Otras reglas concretas -/

/-- Art. 33.3: la privación de bienes o derechos es lícita.

INTERPRETACIÓN: "sino por causa justificada de utilidad pública o interés
social, mediante la correspondiente indemnización y de conformidad con lo
dispuesto por las leyes" enuncia tres requisitos acumulativos. Faltando
cualquiera, la privación es ilícita. Se rechaza que la conformidad con la ley
supla la falta de indemnización o de causa, y que baste invocar una causa
sin que esté justificada. -/
abbrev privacionLicita (p : Privacion) : Prop :=
  p.causa ∈ r.causasPrivacion ∧
    (r.privacionExigeJustificacion = false ∨ p.causaJustificada = true) ∧
    (r.privacionExigeIndemnizacion = false ∨ p.indemnizacion = true) ∧
    (r.privacionExigeLey = false ∨ p.conformeLeyes = true)

/-- Art. 15: cabe imponer la pena de muerte.

INTERPRETACIÓN: la excepción exige a la vez ley penal militar y tiempo de
guerra. Se rechaza que baste cualquiera de las dos. -/
abbrev penaMuertePermitida (leyPenalMilitar tiempoDeGuerra : Bool) : Prop :=
  ¬ r.prohibido .penaMuerte ∨
    (r.excepcionPenaMuerteMilitar = true ∧ leyPenalMilitar = true ∧ tiempoDeGuerra = true)

/-- Art. 21: la reunión cumple los requisitos formales. `enTransito` marca
reuniones en lugares de tránsito público y manifestaciones.

INTERPRETACIÓN: la comunicación previa del 21.2 es un requisito, no una
autorización; la posible prohibición por alteración del orden público es
concepto abierto y no se modela. -/
abbrev reunionConforme (enTransito comunicada : Bool) : Prop :=
  ¬ (r.comunicacionPreviaReunion = true ∧ enTransito = true) ∨ comunicada = true

/-- Art. 29.2: el ejercicio de `x` por un miembro de `c` (o por nadie de
régimen especial) en forma colectiva o individual está permitido por el
texto. La regla se busca por el derecho afectado (`afecta`), no por el
precepto que la fija. -/
abbrev ejercicioPermitido (x : Ref) (c : Option Colectivo) (colectivo : Bool) : Prop :=
  ¬ (colectivo = true ∧
      ∃ l ∈ r.colectivos, l.afecta.contiene x = true ∧ some l.colectivo = c ∧
        l.limitacion = .soloIndividual)

/-- Art. 28.1: una ley puede limitar o exceptuar el ejercicio de `x` a los
miembros de `c`.

INTERPRETACIÓN: fuera de los regímenes listados, el Título I no habilita a
la ley a excluir a un colectivo del ejercicio de un derecho; en particular,
regular "las peculiaridades" del ejercicio de los funcionarios no permite
exceptuarlos. Se rechaza equiparar peculiaridades con excepción. -/
abbrev leyPuedeExceptuar (x : Ref) (c : Colectivo) : Prop :=
  ∃ l ∈ r.colectivos, l.afecta.contiene x = true ∧ l.colectivo = c ∧
    l.limitacion = .limitableOExceptuable

/-- Art. 28.1: el texto encarga a la ley regular las peculiaridades del
ejercicio de `x` por los miembros de `c`. -/
abbrev leyRegulaPeculiaridades (x : Ref) (c : Colectivo) : Prop :=
  ∃ l ∈ r.colectivos, l.afecta.contiene x = true ∧ l.colectivo = c ∧
    l.limitacion = .peculiaridades

/-- Art. 54: el Defensor del Pueblo es competente para defender `x`. -/
abbrev defensorCompetente (x : Ref) : Prop := r.cubreAlguno r.defensor.ambito x = true

/-- Art. 54: tipo de ley que regula al Defensor del Pueblo. -/
def leyDefensor : Option TipoLey := r.leyNominada .defensorDelPueblo

/-! ### Suspensión (art. 55) -/

/-- Art. 55.1: `x` es suspendible bajo la declaración del estado `e`. -/
abbrev suspendibleEnEstado (e : EstadoExcepcional) (x : Ref) : Prop :=
  e ∈ r.estadosSuspension ∧ (∃ y ∈ r.suspendiblesEstado, y.contiene x = true) ∧
    ¬ ∃ z ∈ r.excepcionesSuspension, z.estado = e ∧ z.ref.contiene x = true

/-- Art. 55.2: `x` es suspendible para personas determinadas. -/
abbrev suspendibleIndividual (x : Ref) : Prop :=
  ∃ y ∈ r.suspendiblesIndividual, y.contiene x = true

/-- Art. 55.2: la suspensión individual es válida.

INTERPRETACIÓN: cada precepto suspendido debe estar dentro de alguno de la
lista; suspender "el artículo 17" entero no cabe, porque el 55.2 solo
nombra su apartado 2. Se rechaza aceptar remisiones más amplias que la
lista. -/
abbrev suspensionIndividualValida (s : SolicitudSuspension) : Prop :=
  s.personas.isEmpty = false ∧
    (∀ x ∈ s.refs, r.suspendibleIndividual x) ∧
    (∀ q ∈ r.requisitosIndividual, q ∈ s.cumple) ∧
    leyBasta (r.leyNominada .suspensionIndividual) s.ley = true

/-- Art. 55.2: alguna suspensión individual válida de `ctx` alcanza a la
persona del contexto en el precepto `x`. -/
abbrev suspendidoIndividualmenteEn (ctx : Contexto) (x : Ref) : Prop :=
  ∃ s ∈ ctx.suspensionesIndividuales,
    r.suspensionIndividualValida s ∧ (∃ p ∈ ctx.persona.toList, p ∈ s.personas) ∧
      ∃ y ∈ s.refs, y.contiene x = true

/-- `x` está suspendido para la persona del contexto `ctx`.

INTERPRETACIÓN: si la declaración nombra un artículo entero, se aplica con
las exclusiones del 55.1 (el 17.3 sigue en vigor en el estado de excepción).
Se rechaza invalidar toda la declaración por nombrar el artículo entero. La
suspensión por declaración alcanza a cualquier persona; la individual, solo a
las personas que nombra. -/
abbrev suspendidoEn (ctx : Contexto) (x : Ref) : Prop :=
  (∃ e ∈ ctx.estado.toList,
      (∃ y ∈ ctx.suspendidosPorDeclaracion, y.contiene x = true) ∧ r.suspendibleEnEstado e x) ∨
    r.suspendidoIndividualmenteEn ctx x

/-- Art. 17.2: una detención preventiva de `horas` horas de la persona del
contexto es conforme, salvo que el plazo esté suspendido para ella (art. 55).

INTERPRETACIÓN: solo se modela el plazo máximo; "el tiempo estrictamente
necesario" es concepto abierto. Se rechaza tratar las 72 horas como plazo
ordinario en lugar de máximo. -/
abbrev detencionConforme (ctx : Contexto) (horas : Nat) : Prop :=
  horas ≤ r.plazoDetencion.horas ∨ r.suspendidoEn ctx r.plazoDetencion.ref

instance (ctx : Contexto) (x : Ref) : Decidable (r.suspendidoEn ctx x) := by
  unfold suspendidoEn
  infer_instance

end ReglasDerechos

/-! ## Resumen para otros módulos (arts. 81 y 55) -/

namespace Derechos

/-- Datos del Título I que otros módulos necesitan para comprobar la
coherencia con los arts. 81 y 116: qué exige ley orgánica y qué puede
suspenderse, y cómo. El módulo padre puede registrar estos campos como
campos enmendables y sus comprobaciones como invariantes. -/
structure Resumen81y55 where
  /-- Art. 81.1: ámbitos cuyo desarrollo exige ley orgánica. -/
  desarrolloOrganico : List Ambito
  /-- Materias que el Título I remite nominalmente a ley orgánica. -/
  materiasOrganicas : List MateriaNominada
  /-- Art. 55.1: estados cuya declaración permite suspender derechos. -/
  estadosSuspension : List EstadoExcepcional
  /-- Art. 55.1: preceptos suspendibles por declaración. -/
  suspendiblesEstado : List Ref
  /-- Art. 55.1: exclusiones por estado. -/
  excepcionesSuspension : List ExcepcionSuspension
  /-- Art. 55.2: preceptos suspendibles para personas determinadas. -/
  suspendiblesIndividual : List Ref
  /-- Art. 55.2: tipo de ley que ampara la suspensión individual. -/
  leySuspensionIndividual : Option TipoLey
  /-- Art. 55.2: requisitos de la suspensión individual. -/
  requisitosIndividual : List RequisitoSuspension
  deriving Repr

end Derechos

namespace ReglasDerechos

variable (r : ReglasDerechos)

/-- Resumen de los datos del Título I relevantes para los arts. 81 y 55. -/
def resumen81y55 : Resumen81y55 where
  desarrolloOrganico := r.desarrolloOrganico
  materiasOrganicas := (r.reservas.filter (·.tipo == .organica)).map (·.materia)
  estadosSuspension := r.estadosSuspension
  suspendiblesEstado := r.suspendiblesEstado
  excepcionesSuspension := r.excepcionesSuspension
  suspendiblesIndividual := r.suspendiblesIndividual
  leySuspensionIndividual := r.leyNominada .suspensionIndividual
  requisitosIndividual := r.requisitosIndividual

/-- Comprobaciones de coherencia entre los arts. 53, 55 y 81 sobre unas
reglas cualesquiera, con su descripción. El texto vigente las cumple todas
(`Derechos.Vigente.comprobaciones81y55_vigentes`); una enmienda que rompa
alguna aparece aquí como `false`. -/
def comprobaciones81y55 : List (String × Bool) :=
  [ ("Art. 55.2: la suspensión individual exige ley orgánica",
      r.leyNominada .suspensionIndividual == some .organica),
    ("Arts. 55.2 y 81.1: lo suspendible individualmente es de desarrollo orgánico",
      r.suspendiblesIndividual.all (r.cubreAlguno r.desarrolloOrganico)),
    ("Art. 55.2: lo suspendible individualmente lo es también en estado de sitio",
      r.suspendiblesIndividual.all fun x =>
        r.estadosSuspension.contains .sitio &&
          r.suspendiblesEstado.any (·.contiene x) &&
          !r.excepcionesSuspension.any fun z => z.estado == .sitio && z.ref.contiene x),
    ("Art. 55: todo lo suspendible figura en el catálogo de derechos",
      (r.suspendiblesEstado ++ r.suspendiblesIndividual).all fun x =>
        r.derechos.any fun d => x.contiene d.ref),
    ("Art. 55.1: todo lo suspendible está en el Capítulo segundo",
      r.suspendiblesEstado.all (r.cubre (.capitulo 2))),
    ("Art. 55.1: la declaración del estado de alarma no suspende derechos",
      !r.estadosSuspension.contains .alarma),
    ("Arts. 53.2 y 81.1: lo de desarrollo orgánico tiene amparo",
      r.derechos.all fun d =>
        !r.cubreAlguno r.desarrolloOrganico d.ref || (r.garantiasDe d.ref).contains .recursoAmparo) ]

end ReglasDerechos

/-! ## Propiedades generales (para todo `ReglasDerechos`) -/

namespace ReglasDerechos

/-- La mayoría de edad es monótona. -/
theorem mayorDeEdad_mono {r : ReglasDerechos} {e₁ e₂ : Nat} (h : e₁ ≤ e₂)
    (h₁ : r.mayorDeEdad e₁) : r.mayorDeEdad e₂ := by
  simp only [mayorDeEdad] at *; omega

/-- Arts. 12 y 39.3: nadie es a la vez mayor de edad y acreedor de asistencia
por minoría. -/
theorem no_mayor_y_menor (r : ReglasDerechos) (e : Nat) :
    ¬ (r.mayorDeEdad e ∧ r.asistenciaPorMinoria e) := by
  simp only [mayorDeEdad, asistenciaPorMinoria]; omega

/-- Mientras el 11.2 prohíba la privación, la nacionalidad de origen es
irrevocable. -/
theorem origen_irrevocable (r : ReglasDerechos) (h : r.prohibido .privacionNacionalidadOrigen) :
    ¬ r.puedeSerPrivadoNacionalidad .espanolOrigen := by
  intro ⟨_, hn⟩; exact hn ⟨rfl, h⟩

/-- Un estado ausente de la lista del 55.1 no suspende ningún derecho. -/
theorem sin_suspension_fuera_de_lista (r : ReglasDerechos) (e : EstadoExcepcional) (x : Ref)
    (h : e ∉ r.estadosSuspension) : ¬ r.suspendibleEnEstado e x := by
  intro ⟨he, _⟩; exact h he

/-- Una exclusión del 55.1 prevalece sobre la lista de suspendibles. -/
theorem excepcion_prevalece (r : ReglasDerechos) (z : ExcepcionSuspension) (x : Ref)
    (hz : z ∈ r.excepcionesSuspension) (hx : z.ref.contiene x = true) :
    ¬ r.suspendibleEnEstado z.estado x := by
  intro ⟨_, _, hn⟩; exact hn ⟨z, hz, rfl, hx⟩

/-- Sin estado excepcional ni suspensión individual, nada está suspendido. -/
theorem nada_suspendido_en_normalidad (r : ReglasDerechos) (x : Ref) :
    ¬ r.suspendidoEn {} x := by
  simp [suspendidoEn, suspendidoIndividualmenteEn]

/-- En normalidad, la detención es conforme exactamente dentro del plazo. -/
theorem detencion_en_normalidad (r : ReglasDerechos) (h : Nat) :
    r.detencionConforme {} h ↔ h ≤ r.plazoDetencion.horas := by
  simp [detencionConforme, suspendidoEn, suspendidoIndividualmenteEn]

/-- Art. 55.2: una suspensión individual nunca alcanza a una persona que no
nombra, por válida que sea. -/
theorem individual_solo_personas_nombradas (r : ReglasDerechos) (ctx : Contexto) (x : Ref)
    (h : ∀ s ∈ ctx.suspensionesIndividuales, ∀ p ∈ ctx.persona.toList, p ∉ s.personas) :
    ¬ r.suspendidoIndividualmenteEn ctx x := by
  intro ⟨s, hs, _, ⟨p, hp, hps⟩, _⟩
  exact h s hs p hp hps

/-- Art. 55.2: sin persona determinada en el contexto, ninguna suspensión
individual surte efecto. -/
theorem individual_sin_persona (r : ReglasDerechos) (ctx : Contexto) (x : Ref)
    (h : ctx.persona = none) : ¬ r.suspendidoIndividualmenteEn ctx x :=
  individual_solo_personas_nombradas r ctx x (by simp [h])

/-- La reserva del 13.2 excluye a todo extranjero o apátrida, cualquiera que
sea la fórmula del titular, fuera de la salvedad del sufragio. -/
theorem reserva_excluye_extranjeros (r : ReglasDerechos) (p : Persona) (d : Derecho)
    (hres : d.ref.articulo ∈ r.reservaEspanoles) (hext : p.nacionalidad.esEspanola = false)
    (hsuf : r.salvedadSufragio d.ref = false) :
    r.titularidad p d = .no := by
  simp [titularidad, hext, hres, hsuf]

/-- Art. 13.2: si un extranjero puede sufragar en alguna elección, ningún
derecho que contenga ese sufragio le es negado en bloque: la titularidad es
la condicionada de la salvedad. -/
theorem sufragio_coherente (r : ReglasDerechos) (p : Persona) (d : Derecho)
    (e : TipoEleccion) (reciprocidad previsto : Bool)
    (hres : d.ref.articulo ∈ r.reservaEspanoles) (hext : p.nacionalidad.esEspanola = false)
    (hen : r.sufragioExtranjerosEn.any (·.contiene d.ref) = true)
    (hs : r.puedeSufragar p e reciprocidad previsto) :
    r.titularidad p d = .sufragioSegunTratadoOLey r.sufragioExtranjeros := by
  have he : e ∈ r.sufragioExtranjeros := by
    rcases hs with h | ⟨h, _⟩
    · rw [hext] at h; contradiction
    · exact h
  have hne : r.sufragioExtranjeros.isEmpty = false := by
    cases hl : r.sufragioExtranjeros with
    | nil => rw [hl] at he; contradiction
    | cons _ _ => rfl
  simp [titularidad, salvedadSufragio, hext, hres, hne, hen]

/-- Art. 33.3: sin indemnización, mientras el texto la exija, ninguna
privación de bienes es lícita. -/
theorem privacion_sin_indemnizacion (r : ReglasDerechos) (p : Privacion)
    (hr : r.privacionExigeIndemnizacion = true) (hp : p.indemnizacion = false) :
    ¬ r.privacionLicita p := by
  intro ⟨_, _, h, _⟩
  rcases h with h | h <;> simp_all

/-- Lo que cubre el art. 81.1 exige ley orgánica para su desarrollo. -/
theorem desarrollo_organico (r : ReglasDerechos) (x : Ref)
    (h : r.cubreAlguno r.desarrolloOrganico x = true) : r.leyDesarrollo x = some .organica := by
  simp [leyDesarrollo, h]

/-- La regulación del ejercicio nunca exige más que ley ordinaria. -/
theorem ejercicio_no_organico (r : ReglasDerechos) (x : Ref) :
    r.leyEjercicio x ≠ some .organica := by
  unfold leyEjercicio; split <;> simp

end ReglasDerechos

/-! ## Propiedades del texto vigente -/

namespace Derechos.Vigente

open ReglasDerechos

abbrev V : ReglasDerechos := vigenteDerechos

/-- Persona de nacionalidad extranjera sin grupos. -/
def extranjero : Persona := { nacionalidad := .extranjero }

/-- Español de origen sin grupos. -/
def espanol : Persona := { nacionalidad := .espanolOrigen }

/-! ### Sistemática y garantías -/

/-- Art. 14 está en el Capítulo segundo, fuera de la Sección 1.ª. -/
theorem ubicacion_art14 : V.ubicacionDe 14 = some .capitulo2SinSeccion := by decide

/-- El art. 66 queda fuera del Título I. -/
theorem fuera_del_titulo : V.ubicacionDe 66 = none := by decide

/-- Art. 53.2: arts. 14 a 29 tienen amparo. -/
theorem amparo_14_a_29 : ∀ n, n < 30 → 14 ≤ n → V.tieneGarantia (.art n) .recursoAmparo := by
  decide

/-- Art. 53.2 in fine: la objeción de conciencia (30.2) tiene amparo; el resto
del art. 30 no. -/
theorem amparo_objecion :
    V.tieneGarantia (.ap 30 2) .recursoAmparo ∧ ¬ V.tieneGarantia (.ap 30 1) .recursoAmparo := by
  decide

/-- Art. 53.2: el 30.2 tiene amparo pero no procedimiento preferente y sumario. -/
theorem objecion_sin_preferente :
    ¬ V.tieneGarantia (.ap 30 2) .procedimientoPreferenteSumario := by decide

/-- La Sección 2.ª tiene reserva de ley y contenido esencial, sin amparo. -/
theorem seccion2_legal : ∀ n, n < 39 → 31 ≤ n → V.nivelProteccion (.art n) = .legal := by
  decide

/-- El Capítulo tercero solo tiene el estatuto del art. 53.3. -/
theorem capitulo3_principio : ∀ n, n < 53 → 39 ≤ n → V.nivelProteccion (.art n) = .principio := by
  decide

/-- Arts. 10–13 y 53–55 no tienen garantías del art. 53. -/
theorem sin_garantia_53 :
    V.nivelProteccion (.art 10) = .ninguno ∧ V.nivelProteccion (.ap 13 4) = .ninguno ∧
      V.nivelProteccion (.art 55) = .ninguno := by
  decide

/-- En todo el catálogo, el amparo va acompañado de reserva de ley,
contenido esencial y vinculación de los poderes públicos. -/
theorem amparo_implica_53_1 :
    ∀ d ∈ V.derechos, V.tieneGarantia d.ref .recursoAmparo →
      V.tieneGarantia d.ref .reservaLey ∧ V.tieneGarantia d.ref .contenidoEsencial ∧
        V.tieneGarantia d.ref .vinculacionPoderesPublicos := by
  decide

/-- Todo derecho del catálogo está en el Título I. -/
theorem catalogo_en_titulo : ∀ d ∈ V.derechos, V.cubre .titulo d.ref = true := by decide

/-! ### Reservas de ley -/

/-- El desarrollo de la huelga (28.2) exige ley orgánica por el art. 81.1,
aunque el 28.2 diga solo "ley". -/
theorem huelga_organica :
    V.leyDesarrollo (.ap 28 2) = some .organica ∧ V.leyNominada .huelga = some .ordinaria := by
  decide

/-- Lectura literal del 81.1: el art. 14 se desarrolla por ley ordinaria. -/
theorem art14_desarrollo_ordinario : V.leyDesarrollo (.art 14) = some .ordinaria := by decide

/-- La Sección 2.ª se desarrolla por ley ordinaria; el Capítulo tercero no
tiene reserva constitucional. -/
theorem desarrollo_seccion2_y_cap3 :
    V.leyDesarrollo (.ap 35 1) = some .ordinaria ∧ V.leyDesarrollo (.ap 43 1) = none := by
  decide

/-- En el Título I solo el Defensor (54) y la suspensión individual (55.2)
se remiten nominalmente a ley orgánica. -/
theorem organicas_nominadas :
    (V.reservas.filter (·.tipo == .organica)).map (·.materia) =
      [.defensorDelPueblo, .suspensionIndividual] := by
  decide

/-- Cada materia aparece una sola vez y toda remisión está en el Título I. -/
theorem reservas_bien_formadas :
    (V.reservas.map (·.materia)).Nodup ∧ ∀ s ∈ V.reservas, V.cubre .titulo s.ref = true := by
  decide

/-- Art. 33.3 y art. 17.1: las remisiones a "las leyes" y a "la ley" que no
dicen "La ley regulará" también figuran. -/
theorem reservas_expropiacion_y_libertad :
    V.leyNominada .expropiacion = some .ordinaria ∧
      V.leyNominada .privacionLibertad = some .ordinaria ∧
      V.leyNominada .penaMuerteMilitar = some .ordinaria := by
  decide

/-! ### Defensor del Pueblo -/

/-- Art. 54: ley orgánica, designado por las Cortes y ante ellas responde. -/
theorem defensor_estatuto :
    V.leyDefensor = some .organica ∧ V.defensor.designadoPor = .cortesGenerales ∧
      V.defensor.rindeCuentasA = .cortesGenerales ∧ V.defensor.supervisa = .administracion := by
  decide

/-- El Defensor cubre todo el Título I, también los principios rectores, y
nada fuera de él. -/
theorem defensor_ambito :
    V.defensorCompetente (.art 14) ∧ V.defensorCompetente (.ap 43 1) ∧
      V.defensorCompetente (.art 47) ∧ ¬ V.defensorCompetente (.art 66) := by
  decide

/-! ### Titularidad -/

/-- Art. 13.2: un extranjero no tiene los derechos del art. 23 salvo el
sufragio municipal, condicionado a tratado o ley. -/
theorem extranjero_23_solo_sufragio :
    V.titularidadEn extranjero (.ap 23 1) = some (.sufragioSegunTratadoOLey [.municipales]) ∧
      V.titularidadEn extranjero (.ap 23 2) = some (.sufragioSegunTratadoOLey [.municipales]) ∧
      V.titularidadEn espanol (.ap 23 1) = some .si := by
  decide

/-- Si una enmienda suprimiera la salvedad del 13.2, el art. 23 quedaría
negado en bloque a los extranjeros. -/
theorem enmienda_sin_salvedad_sufragio :
    ({ V with sufragioExtranjeros := [] } : ReglasDerechos).titularidadEn extranjero
      (.ap 23 1) = some .no := by
  decide

/-- Art. 13.2: la titularidad condicionada y `puedeSufragar` coinciden. -/
theorem sufragio_y_titularidad :
    V.puedeSufragar extranjero .municipales true true ∧
      V.titularidadEn extranjero (.ap 23 1) ≠ some .no := by
  decide

/-- Art. 15: "Todos" incluye directamente a los extranjeros. -/
theorem extranjero_vida : V.titularidadEn extranjero (.art 15) = some .si := by decide

/-- Art. 13.1: la libertad de circulación (art. 19) la tienen los extranjeros
según tratados y ley. -/
theorem extranjero_circulacion :
    V.titularidadEn extranjero (.art 19) = some .segunTratadosYLey := by decide

/-- Art. 13.4: el asilo es de extranjeros y apátridas, según la ley. -/
theorem asilo :
    V.titularidadEn extranjero (.ap 13 4) = some .segunLey ∧
      V.titularidadEn espanol (.ap 13 4) = some .no := by
  decide

/-- Art. 28.2: la huelga es de los trabajadores, sin mención de nacionalidad. -/
theorem huelga_trabajadores :
    V.titularidadEn { nacionalidad := .extranjero, grupos := [.trabajadores] } (.ap 28 2) =
        some .si ∧
      V.titularidadEn espanol (.ap 28 2) = some .no := by
  decide

/-- Art. 13.2: sufragio municipal de extranjeros con reciprocidad y norma; no
en otras elecciones. -/
theorem sufragio_extranjeros :
    V.puedeSufragar extranjero .municipales true true ∧
      ¬ V.puedeSufragar extranjero .municipales false true ∧
      ¬ V.puedeSufragar extranjero .otras true true ∧
      V.puedeSufragar espanol .otras false false := by
  decide

/-! ### Capítulo primero -/

/-- Art. 12. -/
theorem mayoria_18 : V.mayorDeEdad 18 ∧ ¬ V.mayorDeEdad 17 := by decide

/-- Art. 12: fija la mayoría de los españoles y calla sobre los extranjeros. -/
theorem mayoria_solo_espanoles :
    V.mayoriaArt12 espanol 18 = some true ∧ V.mayoriaArt12 espanol 17 = some false ∧
      V.mayoriaArt12 extranjero 30 = none := by
  decide

/-- Art. 11.2. -/
theorem privacion_nacionalidad :
    ¬ V.puedeSerPrivadoNacionalidad .espanolOrigen ∧
      V.puedeSerPrivadoNacionalidad .espanolNoOrigen ∧
      ¬ V.puedeSerPrivadoNacionalidad .extranjero := by
  decide

/-- Art. 11.3: naturalización sin pérdida aun sin reciprocidad. -/
theorem naturalizacion :
    V.conservaOrigenAlNaturalizarse .espanolOrigen .iberoamericano false ∧
      ¬ V.conservaOrigenAlNaturalizarse .espanolOrigen .otro true := by
  decide

/-- Art. 13.3: no hay extradición por delito político ni sin tratado o ley; el
terrorismo no cuenta como político. -/
theorem extradicion :
    ¬ V.extradicionPosible ⟨true, false⟩ true ∧
      V.extradicionPosible ⟨true, true⟩ true ∧
      ¬ V.extradicionPosible ⟨false, false⟩ false := by
  decide

/-- Art. 10.2. -/
theorem canon_dudh : V.pautaInterpretativa .declaracionUniversal := by decide

/-! ### Sección 1.ª: reglas concretas -/

/-- Art. 15. -/
theorem pena_muerte :
    ¬ V.penaMuertePermitida false false ∧ ¬ V.penaMuertePermitida true false ∧
      V.penaMuertePermitida true true := by
  decide

/-- Art. 18.2: entrada en domicilio con consentimiento, resolución judicial o
flagrante delito; nunca sin ninguno de ellos. -/
theorem entrada_domicilio :
    V.medidaLicita .entradaDomicilio [.consentimientoTitular] ∧
      V.medidaLicita .entradaDomicilio [.flagranteDelito] ∧
      V.medidaLicita .entradaDomicilio [.resolucionJudicialMotivada] ∧
      ¬ V.medidaLicita .entradaDomicilio [] := by
  decide

/-- Art. 18.3: el consentimiento no habilita a intervenir comunicaciones de un
tercero sin resolución judicial. -/
theorem comunicaciones :
    ¬ V.medidaLicita .intervencionComunicaciones [.consentimientoTitular] ∧
      V.medidaLicita .intervencionComunicaciones [.resolucionJudicial] := by
  decide

/-- Art. 22.4: disolver una asociación exige resolución judicial motivada. -/
theorem disolucion_asociacion :
    ¬ V.medidaLicita .disolucionAsociacion [.resolucionJudicial] ∧
      V.medidaLicita .disolucionAsociacion [.resolucionJudicialMotivada] := by
  decide

/-- Art. 34.2: las fundaciones siguen el régimen de los arts. 22.2 y 22.4. -/
theorem fundaciones :
    ¬ V.medidaLicita .disolucionFundacion [.resolucionJudicial] ∧
      V.medidaLicita .suspensionFundacion [.resolucionJudicialMotivada] ∧
      V.fundacionIlegal true := by
  decide

/-- Art. 21.2: las manifestaciones exigen comunicación previa; las reuniones
en otros lugares, no. -/
theorem reuniones :
    ¬ V.reunionConforme true false ∧ V.reunionConforme true true ∧
      V.reunionConforme false false ∧ V.prohibido .autorizacionPreviaReunion := by
  decide

/-- Art. 29.2: los militares solo piden individualmente; los demás, también
colectivamente. La regla la fija el 29.2 y actúa sobre el derecho del 29.1. -/
theorem peticion_militar :
    ¬ V.ejercicioPermitido (.ap 29 1) (some .disciplinaMilitar) true ∧
      V.ejercicioPermitido (.ap 29 1) (some .disciplinaMilitar) false ∧
      V.ejercicioPermitido (.ap 29 1) none true := by
  decide

/-- La regla militar de petición cita el 29.2 como fuente y el 29.1 como
derecho afectado. -/
theorem peticion_militar_fuente :
    ∃ l ∈ V.colectivos, l.fuente = .ap 29 2 ∧ l.afecta = .ap 29 1 ∧
      l.limitacion = .soloIndividual := by
  decide

/-- Art. 28.1: la ley puede exceptuar a los militares de la libertad
sindical, no a los funcionarios, cuyo ejercicio solo tiene peculiaridades; el
28.1 no habilita a exceptuar a nadie de la huelga del 28.2. -/
theorem sindicacion_colectivos :
    V.leyPuedeExceptuar (.ap 28 1) .disciplinaMilitar ∧
      ¬ V.leyPuedeExceptuar (.ap 28 1) .funcionarios ∧
      V.leyRegulaPeculiaridades (.ap 28 1) .funcionarios ∧
      ¬ V.leyPuedeExceptuar (.ap 28 2) .disciplinaMilitar := by
  decide

/-- Art. 25.3: la Administración civil no puede imponer sanciones privativas
de libertad; el 25.3 no alcanza a la militar. -/
theorem sanciones_administrativas :
    ¬ V.sancionAdministrativaPermitida .administracionCivil true ∧
      V.sancionAdministrativaPermitida .administracionCivil false ∧
      V.sancionAdministrativaPermitida .administracionMilitar true := by
  decide

/-- Art. 26: Tribunales de Honor prohibidos en la Administración civil y en
las organizaciones profesionales; el art. 26 no los prohíbe fuera de ellas. -/
theorem tribunales_honor :
    V.tribunalHonorProhibido .administracionCivil ∧
      V.tribunalHonorProhibido .organizacionesProfesionales ∧
      ¬ V.tribunalHonorProhibido .administracionMilitar ∧
      ¬ V.tribunalHonorProhibido .otra := by
  decide

/-- Las prohibiciones sin alcance limitado rigen en toda esfera. -/
theorem tortura_en_toda_esfera : ∀ s : Esfera, V.prohibidoEn .tortura s := by
  intro s; cases s <;> decide

/-! ### Art. 33.3 -/

/-- Expropiación con causa justificada, indemnización y conforme a las leyes. -/
def expropiacionRegular : Privacion where
  causa := .utilidadPublica
  causaJustificada := true
  indemnizacion := true
  conformeLeyes := true

/-- Art. 33.3: los tres requisitos son acumulativos. -/
theorem expropiacion :
    V.privacionLicita expropiacionRegular ∧
      V.privacionLicita { expropiacionRegular with causa := .interesSocial } ∧
      ¬ V.privacionLicita { expropiacionRegular with causa := .otra } ∧
      ¬ V.privacionLicita { expropiacionRegular with causaJustificada := false } ∧
      ¬ V.privacionLicita { expropiacionRegular with indemnizacion := false } ∧
      ¬ V.privacionLicita { expropiacionRegular with conformeLeyes := false } := by
  decide

/-- El 33.3 figura en el catálogo, con titular universal ("Nadie") y el
estatuto de la Sección 2.ª. -/
theorem art33_3_catalogo :
    (V.derechoEn (.ap 33 3)).map (·.ref) = some (.ap 33 3) ∧
      V.titularidadEn extranjero (.ap 33 3) = some .si ∧
      V.nivelProteccion (.ap 33 3) = .legal := by
  decide

/-! ### Deberes -/

/-- Art. 30.1 frente a 31.1: defender a España obliga a los españoles;
contribuir al gasto obliga a todos. -/
theorem deberes_titulares :
    V.obligadoEn extranjero (.ap 30 1) = some false ∧
      V.obligadoEn espanol (.ap 30 1) = some true ∧
      V.obligadoEn extranjero (.ap 31 1) = some true ∧
      V.obligadoEn extranjero (.ap 35 1) = some false := by
  decide

/-- Arts. 12 y 39.3: la asistencia por minoría cesa a los dieciocho años. -/
theorem asistencia_hijos : V.asistenciaPorMinoria 17 ∧ ¬ V.asistenciaPorMinoria 18 := by decide

/-- Art. 27.4. -/
theorem ensenanza_basica :
    V.ensenanzaBasicaObligatoria = true ∧ V.ensenanzaBasicaGratuita = true := by decide

/-! ### Suspensión -/

/-- Art. 55.1: el 17.3 no se suspende en el estado de excepción pero sí en el
de sitio. -/
theorem art17_3_excepcion_sitio :
    ¬ V.suspendibleEnEstado .excepcion (.ap 17 3) ∧ V.suspendibleEnEstado .sitio (.ap 17 3) := by
  decide

/-- El estado de alarma no permite suspender ningún derecho. -/
theorem alarma_no_suspende (x : Ref) : ¬ V.suspendibleEnEstado .alarma x :=
  sin_suspension_fuera_de_lista _ _ _ (by decide)

/-- Ni la igualdad (14), ni la vida (15), ni la libertad religiosa (16), ni el
honor (18.1), ni la creación (20.1 b) son suspendibles en ningún estado. -/
theorem no_suspendibles :
    ∀ e : EstadoExcepcional, ∀ x ∈ [Ref.art 14, .art 15, .ap 16 1, .ap 18 1, .apLetra 20 1 .b],
      ¬ V.suspendibleEnEstado e x := by
  intro e x hx
  simp at hx
  rcases hx with rfl | rfl | rfl | rfl | rfl
  all_goals cases e <;> decide

/-- Todo lo suspendible por el 55.1 está en el Capítulo segundo. -/
theorem suspendibles_en_capitulo2 :
    ∀ x ∈ V.suspendiblesEstado, V.cubre (.capitulo 2) x = true := by decide

/-- Coherencia interna: todo lo que el art. 55 suspende figura en el
catálogo de derechos. -/
theorem suspendibles_en_catalogo :
    (∀ x ∈ V.suspendiblesEstado, ∃ d ∈ V.derechos, x.contiene d.ref = true) ∧
      (∀ x ∈ V.suspendiblesIndividual, ∃ d ∈ V.derechos, x.contiene d.ref = true) := by
  decide

/-- Lo suspendible individualmente (55.2) también lo es en el estado de sitio. -/
theorem individual_en_sitio :
    ∀ x ∈ V.suspendiblesIndividual, V.suspendibleEnEstado .sitio x := by decide

/-- Suspensión individual de la persona 1 con todos los requisitos y ley
orgánica. -/
def suspensionTerrorismo : SolicitudSuspension where
  personas := [1]
  refs := [.ap 17 2]
  cumple := [.individual, .intervencionJudicial, .controlParlamentario,
    .investigacionBandasArmadas]
  ley := some .organica

/-- Art. 55.2: válida con ley orgánica y todos los requisitos; inválida con
ley ordinaria, sin control parlamentario o sobre el 17.3. -/
theorem suspension_individual :
    V.suspensionIndividualValida suspensionTerrorismo ∧
      ¬ V.suspensionIndividualValida { suspensionTerrorismo with ley := some .ordinaria } ∧
      ¬ V.suspensionIndividualValida
          { suspensionTerrorismo with cumple := [.individual, .intervencionJudicial,
              .investigacionBandasArmadas] } ∧
      ¬ V.suspensionIndividualValida { suspensionTerrorismo with refs := [.ap 17 3] } ∧
      ¬ V.suspensionIndividualValida { suspensionTerrorismo with personas := [] } := by
  decide

/-- Art. 17.2: 72 horas son conformes y 73 no, también en estado de alarma. -/
theorem detencion_plazo :
    V.detencionConforme {} 72 ∧ ¬ V.detencionConforme {} 73 ∧
      ¬ V.detencionConforme { estado := some .alarma, suspendidosPorDeclaracion := [.art 17] } 73 := by
  decide

/-- Art. 55.1: la declaración del estado de excepción que suspende el art. 17
deja sin efecto el plazo del 17.2 pero no los derechos del 17.3. -/
theorem excepcion_art17 :
    let ctx : Contexto := { estado := some .excepcion, suspendidosPorDeclaracion := [.art 17] }
    V.detencionConforme ctx 100 ∧ ¬ V.suspendidoEn ctx (.ap 17 3) := by
  decide

/-- Art. 55.2: la suspensión individual válida deja sin efecto el plazo para
la persona que nombra, y solo para ella. -/
theorem detencion_suspension_individual :
    V.detencionConforme { persona := some 1, suspensionesIndividuales := [suspensionTerrorismo] }
        100 ∧
      ¬ V.detencionConforme
          { persona := some 2, suspensionesIndividuales := [suspensionTerrorismo] } 73 ∧
      ¬ V.detencionConforme { suspensionesIndividuales := [suspensionTerrorismo] } 73 := by
  decide

/-! ### Resumen para los arts. 81 y 55 -/

/-- El texto vigente cumple todas las comprobaciones de coherencia. -/
theorem comprobaciones81y55_vigentes : V.comprobaciones81y55.all (·.2) = true := by decide

/-- Contenido del resumen en el texto vigente. -/
theorem resumen81y55_vigente :
    V.resumen81y55.materiasOrganicas = [.defensorDelPueblo, .suspensionIndividual] ∧
      V.resumen81y55.leySuspensionIndividual = some .organica ∧
      V.resumen81y55.desarrolloOrganico = [.seccion 1] := by
  decide

/-- Si una enmienda permitiera suspender individualmente el art. 33.3, la
comprobación de los arts. 55.2 y 81.1 fallaría. -/
theorem enmienda_rompe_81y55 :
    ({ V with suspendiblesIndividual := [.ap 17 2, .ap 33 3] } :
      ReglasDerechos).comprobaciones81y55.all (·.2) = false := by
  decide

/-! ### Sensibilidad a enmiendas

Los predicados leen los datos: cambiar un campo cambia el resultado. -/

/-- Si una enmienda añadiera la alarma al art. 55.1, la circulación sería
suspendible en alarma. -/
theorem enmienda_alarma :
    ({ V with estadosSuspension := [.alarma, .excepcion, .sitio] } : ReglasDerechos).suspendibleEnEstado
      .alarma (.art 19) := by
  decide

/-- Si una enmienda llevara el art. 14 al art. 81.1, su desarrollo pasaría a
ley orgánica. -/
theorem enmienda_art14_organica :
    ({ V with desarrolloOrganico := [.precepto (.art 14), .seccion 1] } :
      ReglasDerechos).leyDesarrollo (.art 14) = some .organica := by
  decide

/-- Si una enmienda bajara la mayoría de edad a dieciséis años, el deber de
asistencia por minoría cesaría a esa edad. -/
theorem enmienda_mayoria_16 :
    ¬ ({ V with mayoriaEdad := 16 } : ReglasDerechos).asistenciaPorMinoria 17 := by
  decide

end Derechos.Vigente

end CE78
