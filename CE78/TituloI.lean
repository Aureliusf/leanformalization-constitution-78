import CE78.Cobertura

/-!
# Título I. De los derechos y deberes fundamentales (arts. 10–55)

De los derechos no se formaliza su significado sino su estatuto jurídico:
dónde está cada uno, quién es su titular según el texto, qué reserva de ley
contiene, qué nivel de garantía le da el art. 53, si el art. 55 permite
suspenderlo y en qué estado. Además se formalizan las reglas duras del Título:
cifras (mayoría de edad, plazo de detención), listas cerradas (habilitaciones
de entrada en domicilio, asociaciones prohibidas, derechos suspendibles) y
condiciones (extradición, sufragio de extranjeros, expropiación).

Sigue la forma de `CE78/TituloX.lean`: `Reglas`, `vigente`, funciones sobre
`Reglas`, teoremas, `invariantes`, `cobertura`.
-/

namespace CE78.TituloI

/-! ## Auxiliares -/

/-- Pertenencia a una lista como `Bool`, sobre la igualdad decidible. Helper:
evita depender de instancias `BEq` sin leyes en los teoremas generales. -/
def esta {α : Type} [DecidableEq α] (a : α) (l : List α) : Bool :=
  l.any fun x => decide (x = a)

theorem esta_iff {α : Type} [DecidableEq α] (a : α) (l : List α) :
    esta a l = true ↔ a ∈ l := by
  simp [esta]

/-- ¿Está el artículo `n` en alguna de las partes? Usa la ubicación del texto
vigente; lo que no es un artículo del texto no está en ninguna parte. -/
def enPartes (ps : List Parte) (n : Nat) : Bool :=
  match ubicacionDe n with
  | some u => ps.any (·.contiene n u)
  | none => false

/-- `p.dentroDe q`: todo artículo de la parte `p` es de la parte `q`.
Comparación sintáctica para Títulos, Capítulos y Secciones; para un artículo
suelto se usa su ubicación en el texto vigente. -/
def dentroDe : Parte → Parte → Bool
  | .articulo m, q => match ubicacionDe m with
    | some u => q.contiene m u
    | none => false
  | .titulo t, .titulo t' => t == t'
  | .capitulo t _, .titulo t' => t == t'
  | .capitulo t c, .capitulo t' c' => t == t' && c == c'
  | .seccion t _ _, .titulo t' => t == t'
  | .seccion t c _, .capitulo t' c' => t == t' && c == c'
  | .seccion t c s, .seccion t' c' s' => t == t' && c == c' && s == s'
  | _, _ => false

theorem contiene_of_dentroDe {p q : Parte} {n : Nat} {u : Ubicacion}
    (hu : ubicacionDe n = some u) (h : dentroDe p q = true)
    (hp : p.contiene n u = true) : q.contiene n u = true := by
  cases p with
  | articulo m =>
    have hm : m = n := by simpa [Parte.contiene] using hp
    subst hm
    simpa [dentroDe, hu] using h
  | titulo t => cases q <;> simp_all [dentroDe, Parte.contiene]
  | capitulo t c => cases q <;> simp_all [dentroDe, Parte.contiene]
  | seccion t c s => cases q <;> simp_all [dentroDe, Parte.contiene]

/-- Si cada parte de `ps` está dentro de alguna de `qs`, todo artículo de `ps`
lo es de `qs`. -/
theorem enPartes_mono {ps qs : List Parte} {n : Nat}
    (h : ps.all (fun p => qs.any (dentroDe p ·)) = true)
    (hp : enPartes ps n = true) : enPartes qs n = true := by
  unfold enPartes at *
  cases hu : ubicacionDe n with
  | none => simp [hu] at hp
  | some u =>
    simp only [hu, List.any_eq_true] at hp ⊢
    obtain ⟨p, hmem, hc⟩ := hp
    have := List.all_eq_true.mp h p hmem
    obtain ⟨q, hq, hd⟩ := List.any_eq_true.mp this
    exact ⟨q, hq, contiene_of_dentroDe hu hd hc⟩

/-! ## Tabla de derechos y deberes -/

/-- Qué enuncia un apartado, según su redacción. -/
inductive Naturaleza where
  /-- "tienen derecho", "se reconoce", "se garantiza" un derecho o libertad. -/
  | derecho
  /-- "deben", "contribuirán", obligaciones de los particulares. -/
  | deber
  /-- "el derecho y el deber" en la misma frase (arts. 30.1, 35.1, 45.1). -/
  | derechoYDeber
  /-- Fundamento, fin o mandato dirigido a los poderes públicos. -/
  | principio
  /-- Regla, límite, prohibición, garantía o mandato concreto al legislador. -/
  | regla
  deriving DecidableEq, Repr

/-- El titular que nombra el texto de cada apartado. -/
inductive Titular where
  /-- "Todos", "Toda persona", "Todas las personas", "Nadie". -/
  | todos
  /-- "Los españoles", "Todos los españoles". -/
  | espanoles
  /-- "Los ciudadanos". -/
  | ciudadanos
  /-- "Los extranjeros" (art. 13.1). -/
  | extranjeros
  /-- "los ciudadanos de otros países y los apátridas" (art. 13.4). -/
  | extranjerosYApatridas
  /-- "los individuos y las comunidades" (art. 16.1). -/
  | individuosYComunidades
  /-- "el detenido", "toda persona detenida" (art. 17). -/
  | detenidos
  /-- "El condenado a pena de prisión" (art. 25.2). -/
  | condenados
  /-- "los padres" (arts. 27.3, 39.3). -/
  | padres
  /-- "las personas físicas y jurídicas" (art. 27.6). -/
  | personasFisicasYJuridicas
  /-- "Los profesores, los padres y, en su caso, los alumnos" (art. 27.7). -/
  | sectoresEducativos
  /-- "las Universidades" (art. 27.10). -/
  | universidades
  /-- "los trabajadores" (art. 28.2). -/
  | trabajadores
  /-- "trabajadores y empresarios" (art. 37). -/
  | trabajadoresYEmpresarios
  /-- "trabajadores españoles en el extranjero" (art. 42). -/
  | trabajadoresEspanolesEnElExtranjero
  /-- Miembros de Fuerzas o Institutos armados o Cuerpos sometidos a
  disciplina militar (art. 29.2). -/
  | militares
  /-- "El hombre y la mujer" (art. 32.1). -/
  | hombreYMujer
  /-- "Los niños" (art. 39.4). -/
  | ninos
  /-- "la juventud" (art. 48). -/
  | juventud
  /-- "Las personas con discapacidad" (art. 49, redacción de 2024). -/
  | personasConDiscapacidad
  /-- "los consumidores y usuarios" (art. 51). -/
  | consumidoresYUsuarios
  /-- El texto no nombra titular ("Se reconoce", "Se garantiza", mandatos a
  los poderes públicos sin destinatario personal). -/
  | sinDesignar
  deriving DecidableEq, Repr

/-- La fuente a la que un apartado remite la regulación.

INTERPRETACIÓN: "la ley" se registra como `ley`, sin decidir si ha de ser
orgánica u ordinaria: eso lo fija el art. 81.1, de otro Título. Solo es
`leyOrganica` donde el Título I lo dice (arts. 54 y 55.2). Se rechaza anotar
aquí como orgánica la reserva de los arts. 15–29 por su conexión con el
art. 81.1. -/
inductive Reserva where
  /-- "la ley", "las leyes", "por ley". -/
  | ley
  /-- "Una ley orgánica". -/
  | leyOrganica
  /-- "tratado o ley" (arts. 13.2 y 13.3): basta una de las dos fuentes. -/
  | tratadoOLey
  /-- "los tratados y la ley" (art. 13.1): las dos fuentes concurren. -/
  | tratadosYLey
  /-- "concertar tratados" (art. 11.3): solo el tratado. -/
  | tratado
  deriving DecidableEq, Repr

/-- ¿Satisface esta clase de norma la reserva?

INTERPRETACIÓN: "ley" es la ley formal, orgánica u ordinaria. Se rechaza dar
por bastantes aquí el decreto-ley y el decreto legislativo: si alcanzan o no
lo deciden los arts. 82 a 86, de otro Título, y el art. 86.1 excluye
expresamente que el decreto-ley afecte a los derechos del Título I.

INTERPRETACIÓN (arts. 13.1, 13.2 y 13.3): la función responde a una sola
pregunta: ¿es esta clase de norma una de las fuentes a las que el apartado
remite? Por eso "tratado o ley" y "los tratados y la ley" dan aquí la misma
respuesta: en las dos fórmulas un tratado es fuente apta y una ley también.
La diferencia entre ambas (en el art. 13.1 las dos fuentes fijan juntas el
régimen; en los arts. 13.2 y 13.3 basta una) la da `Reserva.bastaUnaFuente`.
Se rechaza leer "los tratados y la ley" como exigencia de que cada regla
sobre extranjeros esté a la vez en un tratado y en una ley.

INTERPRETACIÓN (art. 11.3): "concertar tratados de doble nacionalidad" solo
se cumple con un tratado. Se rechaza dar por apta la ley, que no concierta
nada con otro país. -/
def Reserva.satisfechaPor : Reserva → Norma → Bool
  | .ley, n => n == .leyOrganica || n == .leyOrdinaria
  | .leyOrganica, n => n == .leyOrganica
  | .tratadoOLey, n => n == .tratado || n == .leyOrganica || n == .leyOrdinaria
  | .tratadosYLey, n => n == .tratado || n == .leyOrganica || n == .leyOrdinaria
  | .tratado, n => n == .tratado

/-- Arts. 13.1, 13.2 y 13.3: ¿basta una sola clase de fuente para agotar la
remisión? En "tratado o ley" sí; en "los tratados y la ley" no, porque el
régimen resulta de las dos. Las reservas de una sola fuente la agotan con
ella. -/
def Reserva.bastaUnaFuente : Reserva → Bool
  | .tratadosYLey => false
  | _ => true

/-- Fila de la tabla: un apartado, lo que enuncia, su titular textual y la
reserva de ley que contiene, si contiene alguna. -/
structure Entrada where
  ref : Ref
  naturaleza : Naturaleza
  titular : Titular
  reserva : Option Reserva
  deriving DecidableEq, Repr

/-! ## Tipos de las reglas duras -/

/-- Art. 10.2: clase de un instrumento internacional. -/
inductive ClaseInstrumento where
  /-- "la Declaración Universal de Derechos Humanos". -/
  | declaracionUniversal
  /-- "los tratados". -/
  | tratado
  /-- "y acuerdos internacionales". -/
  | acuerdo
  | otro
  deriving DecidableEq, Repr

/-- Art. 10.2: un instrumento que se propone como canon de interpretación,
con los hechos que el texto exige de él. -/
structure Instrumento where
  clase : ClaseInstrumento
  /-- "ratificados por España". -/
  ratificadoPorEspana : Bool
  /-- "sobre las mismas materias": versa sobre derechos fundamentales y
  libertades. -/
  mismasMaterias : Bool
  deriving DecidableEq, Repr

/-- Art. 11.3: relación de un país con España. -/
inductive VinculoPais where
  | iberoamericano
  | particularVinculacion
  | ninguno
  deriving DecidableEq, Repr

/-- Art. 13.2: clases de elección. -/
inductive Eleccion where
  | municipales | autonomicas | generales
  deriving DecidableEq, Repr

/-- Art. 14: causas de discriminación que el texto nombra; `otra` es
"cualquier otra condición o circunstancia personal o social". -/
inductive Causa where
  | nacimiento | raza | sexo | religion | opinion | otra
  deriving DecidableEq, Repr

/-- Prohibiciones que el texto enuncia sin condición ni excepción. -/
inductive Prohibicion where
  /-- Art. 15: "en ningún caso" tortura. -/
  | tortura
  /-- Art. 15: penas o tratos inhumanos o degradantes. -/
  | tratosInhumanosODegradantes
  /-- Art. 16.2: obligar a declarar sobre ideología, religión o creencias. -/
  | obligarADeclararIdeologia
  /-- Art. 16.3: confesión de carácter estatal. -/
  | confesionEstatal
  /-- Art. 20.2: censura previa de cualquier tipo. -/
  | censuraPrevia
  /-- Art. 24.1: "en ningún caso" indefensión. -/
  | indefension
  /-- Art. 25.2: trabajos forzados como pena o medida de seguridad. -/
  | trabajosForzados
  /-- Art. 28.1: obligar a afiliarse a un sindicato. -/
  | afiliacionSindicalObligatoria
  /-- Art. 31.1: alcance confiscatorio del sistema tributario. -/
  | alcanceConfiscatorio
  /-- Art. 35.1: discriminación por razón de sexo en el trabajo. -/
  | discriminacionLaboralPorSexo
  deriving DecidableEq, Repr

/-- Apartado que enuncia cada prohibición. -/
def Prohibicion.fuente : Prohibicion → Ref
  | .tortura | .tratosInhumanosODegradantes => art 15
  | .obligarADeclararIdeologia => art 16 2
  | .confesionEstatal => art 16 3
  | .censuraPrevia => art 20 2
  | .indefension => art 24 1
  | .trabajosForzados => art 25 2
  | .afiliacionSindicalObligatoria => art 28 1
  | .alcanceConfiscatorio => art 31 1
  | .discriminacionLaboralPorSexo => art 35 1

/-- Art. 17.3: derechos de la persona detenida. -/
inductive DerechoDetenido where
  /-- Información inmediata y comprensible de sus derechos y de las razones
  de la detención. -/
  | informacion
  /-- No ser obligada a declarar. -/
  | noDeclarar
  /-- Asistencia de abogado en las diligencias policiales y judiciales. -/
  | asistenciaAbogado
  deriving DecidableEq, Repr

/-- Arts. 18.2 y 18.3: lo que habilita una injerencia. -/
inductive Habilitacion where
  | consentimientoTitular
  | resolucionJudicial
  | flagranteDelito
  deriving DecidableEq, Repr

/-- Art. 19: motivo de una limitación de la entrada y salida de España. -/
inductive Motivo where
  | politico | ideologico | otro
  deriving DecidableEq, Repr

/-- Letras de un apartado: las cuatro del art. 20.1 y la de la remisión del
art. 53.1 al "artículo 161, 1, a)". -/
inductive Letra where
  | a | b | c | d
  deriving DecidableEq, Repr

/-- Art. 20.4: límites de las libertades del art. 20. -/
inductive Limite20 where
  | derechosDelTitulo
  | leyesDeDesarrollo
  | honor
  | intimidad
  | propiaImagen
  | proteccionJuventudEInfancia
  deriving DecidableEq, Repr

/-- Art. 17.4: lo que produce el «habeas corpus». -/
inductive EfectoHabeasCorpus where
  /-- "la inmediata puesta a disposición judicial". -/
  | inmediataPuestaADisposicionJudicial
  /-- Puesta en libertad directa, sin pasar por el juez. El texto vigente no
  la prevé; está para que una enmienda pueda cambiar el efecto. -/
  | puestaEnLibertad
  deriving DecidableEq, Repr

/-- Art. 20.3: lo que ha de contener la ley de los medios de comunicación
social dependientes del Estado o de cualquier ente público. -/
inductive GarantiaMedios where
  /-- "regulará la organización". -/
  | organizacion
  /-- "y el control parlamentario". -/
  | controlParlamentario
  /-- "garantizará el acceso a dichos medios de los grupos sociales y
  políticos significativos". -/
  | accesoGruposSignificativos
  /-- "respetando el pluralismo de la sociedad". -/
  | pluralismoSocial
  /-- "y de las diversas lenguas de España". -/
  | pluralismoLinguistico
  deriving DecidableEq, Repr

/-- Art. 21.2: lo que ha de concurrir para que la autoridad pueda prohibir
una reunión en lugar de tránsito público o una manifestación. -/
inductive RequisitoProhibicion where
  /-- "razones fundadas". -/
  | razonesFundadas
  /-- "de alteración del orden público". -/
  | alteracionOrdenPublico
  /-- "con peligro para personas o bienes". -/
  | peligroPersonasOBienes
  deriving DecidableEq, Repr

/-- Arts. 22.2 y 22.5: rasgos de una asociación que el texto sanciona. -/
inductive Rasgo where
  | finesDelictivos
  | mediosDelictivos
  | secreta
  | paramilitar
  deriving DecidableEq, Repr

/-- Art. 22.3: efectos de la inscripción en el registro. -/
inductive EfectoRegistro where
  | publicidad
  | constitutivo
  deriving DecidableEq, Repr

/-- Art. 24.2: garantías del proceso. -/
inductive GarantiaProcesal where
  | juezPredeterminado
  | defensa
  | asistenciaLetrado
  | informacionAcusacion
  | procesoPublico
  | sinDilacionesIndebidas
  | todasLasGarantias
  | mediosDePrueba
  | noDeclararContraSi
  | noConfesarseCulpable
  | presuncionInocencia
  deriving DecidableEq, Repr

/-- Art. 24.2, párrafo segundo: razón por la que no se está obligado a
declarar sobre hechos presuntamente delictivos. -/
inductive RazonDispensa where
  | parentesco
  | secretoProfesional
  | otra
  deriving DecidableEq, Repr

/-- Arts. 25.3 y 26: quién impone la sanción o en qué ámbito actúa el
tribunal. -/
inductive Ambito where
  | administracionCivil
  | administracionMilitar
  | organizacionesProfesionales
  | jurisdiccion
  deriving DecidableEq, Repr

/-- Art. 25.2: de dónde puede venir la limitación de un derecho fundamental
del condenado a prisión. -/
inductive FuenteLimitePenado where
  | falloCondenatorio
  | sentidoDeLaPena
  | leyPenitenciaria
  | reglamento
  | decisionAdministrativa
  deriving DecidableEq, Repr

/-- Art. 25.2: lo que el condenado a prisión tiene "en todo caso". -/
inductive DerechoPenado where
  | trabajoRemunerado
  | seguridadSocial
  | accesoALaCultura
  | desarrolloIntegral
  deriving DecidableEq, Repr

/-- Art. 27.4: niveles de enseñanza. -/
inductive NivelEnsenanza where
  | basica | noBasica
  deriving DecidableEq, Repr

/-- Art. 27.5: medios por los que los poderes públicos garantizan el derecho
de todos a la educación. -/
inductive MedioEducacion where
  /-- "una programación general de la enseñanza". -/
  | programacionGeneral
  /-- "con participación efectiva de todos los sectores afectados". -/
  | participacionSectoresAfectados
  /-- "y la creación de centros docentes". -/
  | creacionDeCentros
  deriving DecidableEq, Repr

/-- Art. 27.8: funciones de los poderes públicos sobre el sistema
educativo. -/
inductive FuncionEducativa where
  | inspeccion
  | homologacion
  deriving DecidableEq, Repr

/-- Art. 27.7: sectores de la comunidad educativa. -/
inductive Sector where
  | profesores | padres | alumnos | otros
  deriving DecidableEq, Repr

/-- Arts. 28.1 y 29.2: colectivos con régimen propio. -/
inductive Colectivo where
  | fuerzasArmadas
  | institutosArmados
  | cuerposDisciplinaMilitar
  | funcionariosPublicos
  | otros
  deriving DecidableEq, Repr

/-- Art. 28.1: lo que la ley puede hacer con la sindicación de un colectivo. -/
inductive RegimenSindical where
  /-- Sin habilitación para limitar. -/
  | pleno
  /-- "regulará las peculiaridades de su ejercicio". -/
  | conPeculiaridades
  /-- "podrá limitar o exceptuar el ejercicio". -/
  | limitableOExceptuable
  deriving DecidableEq, Repr

/-- Art. 28.1: contenido de la libertad sindical. -/
inductive FacultadSindical where
  | fundarSindicatos
  | afiliarse
  | formarConfederaciones
  | organizacionesInternacionales
  deriving DecidableEq, Repr

/-- Art. 30.2: las materias que el apartado reúne. El art. 53.2 se refiere
solo a una de ellas. -/
inductive Materia where
  /-- "las obligaciones militares de los españoles". -/
  | obligacionesMilitares
  /-- "la objeción de conciencia". -/
  | objecionDeConciencia
  /-- "las demás causas de exención del servicio militar obligatorio". -/
  | otrasCausasDeExencion
  /-- "una prestación social sustitutoria". -/
  | prestacionSocialSustitutoria
  deriving DecidableEq, Repr

/-- Art. 53.2, inciso final: una materia de un apartado a la que se extiende
el recurso de amparo. -/
structure MateriaRef where
  ref : Ref
  materia : Materia
  deriving DecidableEq, Repr

/-- Art. 30.4: supuestos en los que la ley puede regular deberes de los
ciudadanos. -/
inductive Emergencia where
  | graveRiesgo
  | catastrofe
  | calamidadPublica
  | otro
  deriving DecidableEq, Repr

/-- Art. 33.3: causa de la privación de bienes y derechos. -/
inductive CausaPrivacion where
  | utilidadPublica | interesSocial | otra
  deriving DecidableEq, Repr

/-- Arts. 36 y 52: entidades cuya estructura y funcionamiento han de ser
democráticos. -/
inductive Entidad where
  | colegiosProfesionales
  | organizacionesProfesionales
  | otra
  deriving DecidableEq, Repr

/-- Art. 37.1: lo que la ley ha de garantizar sobre la negociación colectiva
laboral. -/
inductive GarantiaNegociacion where
  /-- "el derecho a la negociación colectiva laboral". -/
  | derechoALaNegociacion
  /-- "la fuerza vinculante de los convenios". -/
  | fuerzaVinculanteDeLosConvenios
  deriving DecidableEq, Repr

/-- Art. 49.2: lo que han de garantizar las políticas que impulsan los
poderes públicos. -/
inductive Objetivo49 where
  /-- "la plena autonomía personal". -/
  | autonomiaPersonal
  /-- "la inclusión social". -/
  | inclusionSocial
  deriving DecidableEq, Repr

/-- Art. 49.2: a quiénes se atiende "particularmente". -/
inductive Atencion49 where
  | mujeres | menores
  deriving DecidableEq, Repr

/-- Art. 50: ámbitos de los servicios sociales de la tercera edad. -/
inductive Servicio50 where
  | salud | vivienda | cultura | ocio
  deriving DecidableEq, Repr

/-- Art. 54: actividad que puede quedar bajo supervisión. -/
inductive Supervisable where
  | administracion
  | gobierno
  | cortesGenerales
  | poderJudicial
  deriving DecidableEq, Repr

/-- Art. 54: el Defensor del Pueblo. -/
structure Defensor where
  /-- "Una ley orgánica regulará la institución". -/
  regulacion : Norma
  /-- "alto comisionado de las Cortes Generales". -/
  comisionadoDe : Organo
  /-- "designado por éstas". -/
  designadoPor : Organo
  /-- "los derechos comprendidos en este Título". -/
  ambito : Parte
  /-- "podrá supervisar la actividad de la Administración". -/
  supervisa : List Supervisable
  /-- "dando cuenta a las Cortes Generales". -/
  daCuentaA : Organo
  deriving DecidableEq, Repr

/-- Arts. 55.1 y 55.2: una mención de la lista de derechos suspendibles.
`apartado = 0` es el artículo entero; `letras = []` es el apartado entero. -/
structure Clausula where
  articulo : Nat
  apartado : Nat := 0
  letras : List Letra := []
  deriving DecidableEq, Repr

/-- Art. 55.1, inciso final: un apartado exceptuado de la suspensión en un
estado determinado. -/
structure Salvedad where
  estado : EstadoExcepcional
  ref : Ref
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Título I como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Arts. 10–52: tabla de derechos, deberes y principios, una fila por
  apartado. -/
  tabla : List Entrada
  /-- Art. 10.2: instrumentos que el texto nombra como canon de
  interpretación sin más condición ("la Declaración Universal de Derechos
  Humanos"). -/
  canonNombrado : List ClaseInstrumento
  /-- Art. 10.2: clases de instrumento que son canon si cumplen las
  condiciones ("los tratados y acuerdos internacionales"). -/
  canonInternacional : List ClaseInstrumento
  /-- Art. 10.2: esos instrumentos han de estar "ratificados por España". -/
  canonExigeRatificacion : Bool
  /-- Art. 10.2: y han de versar "sobre las mismas materias". -/
  canonExigeMismasMaterias : Bool
  /-- Art. 11.2: ¿puede un español de origen ser privado de su nacionalidad? -/
  espanolDeOrigenPrivable : Bool
  /-- Art. 11.3: países con los que cabe la doble nacionalidad. -/
  dobleNacionalidad : List VinculoPais
  /-- Art. 11.3: ¿exige reciprocidad naturalizarse en esos países sin perder
  la nacionalidad de origen? ("aun cuando no reconozcan a sus ciudadanos un
  derecho recíproco"). -/
  naturalizacionExigeReciprocidad : Bool
  /-- Art. 12: edad de la mayoría de edad. -/
  mayoriaDeEdad : Nat
  /-- Art. 13.2: artículos cuyos derechos solo tienen los españoles. -/
  reservadosAEspanoles : List Nat
  /-- Art. 13.2: elecciones en las que tratado o ley pueden dar sufragio a
  extranjeros. -/
  sufragioExtranjeros : List Eleccion
  /-- Art. 13.2: la salvedad alcanza al sufragio activo. -/
  sufragioExtranjerosActivo : Bool
  /-- Art. 13.2: la salvedad alcanza al sufragio pasivo (reforma de 1992). -/
  sufragioExtranjerosPasivo : Bool
  /-- Art. 13.2: "atendiendo a criterios de reciprocidad". -/
  sufragioExtranjerosReciprocidad : Bool
  /-- Art. 13.3: la extradición atiende al principio de reciprocidad. -/
  extradicionReciprocidad : Bool
  /-- Art. 13.3: los delitos políticos quedan excluidos de la extradición. -/
  extradicionExcluyePoliticos : Bool
  /-- Art. 13.3: ¿se consideran delito político los actos de terrorismo? -/
  terrorismoEsDelitoPolitico : Bool
  /-- Art. 14: causas de discriminación vedadas, incluida la cláusula abierta
  `otra`. -/
  causasVedadas : List Causa
  /-- Arts. 15, 16.2, 16.3, 20.2, 24.1, 25.2, 28.1, 31.1 y 35.1: prohibiciones
  sin excepción. -/
  prohibiciones : List Prohibicion
  /-- Art. 15: "Queda abolida la pena de muerte". -/
  penaDeMuerteAbolida : Bool
  /-- Art. 15: "salvo lo que puedan disponer las leyes penales militares para
  tiempos de guerra". -/
  salvedadMilitarEnGuerra : Bool
  /-- Art. 17.1: nadie es privado de libertad sino "en los casos y en la
  forma previstos en la ley". -/
  privacionLibertadSegunLey : Bool
  /-- Art. 17.2: plazo máximo de la detención preventiva. -/
  plazoDetencion : Plazo
  /-- Art. 17.3: derechos de la persona detenida. -/
  derechosDetenido : List DerechoDetenido
  /-- Art. 17.4: existe un procedimiento de «habeas corpus». -/
  habeasCorpus : Bool
  /-- Art. 17.4: lo que el «habeas corpus» produce para la persona detenida
  ilegalmente. -/
  efectoHabeasCorpus : EfectoHabeasCorpus
  /-- Art. 17.4: la prisión provisional tiene un plazo máximo fijado por
  ley. -/
  prisionProvisionalConPlazo : Bool
  /-- Art. 18.2: lo que permite la entrada o registro en un domicilio. -/
  habilitanEntrada : List Habilitacion
  /-- Art. 18.3: lo que permite levantar el secreto de las comunicaciones. -/
  habilitanInterceptacion : List Habilitacion
  /-- Art. 19: motivos por los que no puede limitarse la entrada y salida de
  España. -/
  motivosVedados : List Motivo
  /-- Art. 20.1: letras del apartado, cada una un grupo de derechos. -/
  letras20 : List Letra
  /-- Art. 20.3: lo que ha de contener la ley de los medios de comunicación
  públicos: organización, control parlamentario, acceso de los grupos
  significativos y respeto del pluralismo. -/
  garantiasMediosPublicos : List GarantiaMedios
  /-- Art. 20.4: límites de las libertades del art. 20. -/
  limites20 : List Limite20
  /-- Art. 20.5: lo que permite el secuestro de publicaciones, grabaciones y
  otros medios de información. -/
  habilitanSecuestro : List Habilitacion
  /-- Art. 21.1: ¿necesita autorización previa el derecho de reunión? -/
  reunionAutorizacionPrevia : Bool
  /-- Art. 21.2: las reuniones en lugares de tránsito público y las
  manifestaciones se comunican antes a la autoridad. -/
  reunionComunicacionPrevia : Bool
  /-- Art. 21.2: lo que ha de concurrir para prohibir esas reuniones:
  "razones fundadas de alteración del orden público, con peligro para
  personas o bienes". -/
  requisitosProhibicionReunion : List RequisitoProhibicion
  /-- Art. 22.2: rasgos que hacen ilegal una asociación. -/
  asociacionesIlegales : List Rasgo
  /-- Art. 22.5: asociaciones prohibidas. -/
  asociacionesProhibidas : List Rasgo
  /-- Art. 22.3: efectos de la inscripción registral. -/
  efectoRegistro : EfectoRegistro
  /-- Art. 22.3: las asociaciones "deberán inscribirse en un registro". -/
  inscripcionObligatoria : Bool
  /-- Art. 22.4: la disolución o suspensión exige resolución judicial. -/
  disolucionJudicial : Bool
  /-- Art. 22.4: la resolución ha de ser motivada. -/
  disolucionMotivada : Bool
  /-- Art. 24.2: garantías del proceso. -/
  garantiasProcesales : List GarantiaProcesal
  /-- Art. 24.2, párrafo segundo: razones por las que la ley puede dispensar
  de declarar sobre hechos presuntamente delictivos. -/
  dispensasDeDeclarar : List RazonDispensa
  /-- Art. 25.1: nadie es condenado o sancionado por lo que no era delito,
  falta o infracción administrativa al producirse. -/
  legalidadSancionadora : Bool
  /-- Art. 25.2: fuentes que pueden limitar los derechos fundamentales del
  condenado a prisión. -/
  limitesPenado : List FuenteLimitePenado
  /-- Art. 25.2: lo que el condenado a prisión tiene "en todo caso". -/
  derechosPenado : List DerechoPenado
  /-- Art. 25.3: quiénes no pueden imponer sanciones que impliquen privación
  de libertad. -/
  sinPrivacionDeLibertad : List Ambito
  /-- Art. 26: ámbitos en los que se prohíben los Tribunales de Honor. -/
  sinTribunalesDeHonor : List Ambito
  /-- Art. 27.4: niveles de enseñanza obligatorios. -/
  ensenanzaObligatoria : List NivelEnsenanza
  /-- Art. 27.4: niveles de enseñanza gratuitos. -/
  ensenanzaGratuita : List NivelEnsenanza
  /-- Art. 27.5: medios por los que los poderes públicos garantizan el derecho
  a la educación, incluida la participación efectiva de todos los sectores
  afectados. -/
  mediosGarantiaEducacion : List MedioEducacion
  /-- Art. 27.7: quiénes intervienen en el control y gestión de los centros
  sostenidos con fondos públicos. -/
  intervienenEnCentros : List Sector
  /-- Art. 27.7: sectores que solo intervienen "en su caso". -/
  intervienenEnSuCaso : List Sector
  /-- Art. 27.8: funciones que los poderes públicos ejercen sobre el sistema
  educativo. -/
  funcionesSistemaEducativo : List FuncionEducativa
  /-- Art. 27.8: esas funciones las ejercen "los poderes públicos". -/
  inspeccionPorPoderesPublicos : Bool
  /-- Art. 28.1: colectivos cuya sindicación puede la ley limitar o
  exceptuar. -/
  sindicacionLimitable : List Colectivo
  /-- Art. 28.1: colectivos para los que la ley regula peculiaridades. -/
  sindicacionPeculiar : List Colectivo
  /-- Art. 28.1: contenido de la libertad sindical. -/
  libertadSindical : List FacultadSindical
  /-- Art. 28.2: la ley de huelga asegura el mantenimiento de los servicios
  esenciales de la comunidad. -/
  huelgaServiciosEsenciales : Bool
  /-- Art. 29.1: la petición se hace por escrito. -/
  peticionPorEscrito : Bool
  /-- Art. 29.2: colectivos que solo pueden pedir individualmente. -/
  peticionSoloIndividual : List Colectivo
  /-- Art. 30.4: supuestos en los que la ley puede regular deberes de los
  ciudadanos. -/
  supuestosDeberes : List Emergencia
  /-- Art. 31.3: las prestaciones personales o patrimoniales de carácter
  público solo se establecen con arreglo a la ley. -/
  prestacionesReserva : Reserva
  /-- Art. 33.3: causas que justifican la privación de bienes y derechos. -/
  causasPrivacion : List CausaPrivacion
  /-- Art. 33.3: la causa ha de ser "justificada". -/
  privacionCausaJustificada : Bool
  /-- Art. 33.3: la privación exige indemnización. -/
  privacionIndemnizada : Bool
  /-- Art. 34.2: apartados del art. 22 que rigen también para las
  fundaciones. -/
  remisionFundaciones : List Ref
  /-- Arts. 36 y 52: entidades de estructura y funcionamiento democráticos. -/
  democraticas : List Entidad
  /-- Art. 37.1: lo que la ley ha de garantizar: la negociación colectiva y
  la fuerza vinculante de los convenios. -/
  garantiasNegociacion : List GarantiaNegociacion
  /-- Art. 37.2: la ley de conflicto colectivo asegura el funcionamiento de
  los servicios esenciales de la comunidad. -/
  conflictoServiciosEsenciales : Bool
  /-- Art. 49.2: lo que han de garantizar las políticas sobre discapacidad. -/
  objetivos49 : List Objetivo49
  /-- Art. 49.2: "en entornos universalmente accesibles". -/
  entornosAccesibles49 : Bool
  /-- Art. 49.2: los poderes públicos "fomentarán la participación de sus
  organizaciones, en los términos que la ley establezca". -/
  participacionOrganizaciones49 : Bool
  /-- Art. 49.2: colectivos cuyas necesidades se atienden particularmente. -/
  atencionParticular49 : List Atencion49
  /-- Art. 50: las pensiones han de ser adecuadas. -/
  pensionesAdecuadas : Bool
  /-- Art. 50: las pensiones han de actualizarse periódicamente. -/
  pensionesActualizadas : Bool
  /-- Art. 50: ámbitos del sistema de servicios sociales. -/
  servicios50 : List Servicio50
  /-- Art. 51.2: los poderes públicos oyen a las organizaciones de
  consumidores y usuarios "en las cuestiones que puedan afectar a
  aquéllos". -/
  audienciaConsumidores : Bool
  /-- Art. 53.1: partes cuyos derechos y libertades vinculan a todos los
  poderes públicos. -/
  vinculantes : List Parte
  /-- Art. 53.1: partes cuyo ejercicio solo puede regularse por ley ("tales
  derechos y libertades"). -/
  reservadosALey : List Parte
  /-- Art. 53.1: "Sólo por ley" puede regularse su ejercicio. -/
  reservaEjercicio : Reserva
  /-- Art. 53.1: la ley "en todo caso deberá respetar su contenido
  esencial". -/
  contenidoEsencial : Bool
  /-- Art. 53.1: partes que "se tutelarán de acuerdo con lo previsto en el
  artículo 161, 1, a)". -/
  tuteladosFrenteALaLey : List Parte
  /-- Art. 53.1: apartado al que remite la tutela frente a la ley (el
  art. 161.1). -/
  remisionTutela : Ref
  /-- Art. 53.1: letra de ese apartado ("artículo 161, 1, a)"). -/
  remisionTutelaLetra : Letra
  /-- Art. 53.2: partes tuteladas por el procedimiento preferente y
  sumario. -/
  tutelaReforzada : List Parte
  /-- Art. 53.2: ese procedimiento se sigue "ante los Tribunales
  ordinarios". -/
  foroPreferente : Organo
  /-- Art. 53.2: partes tuteladas por el recurso de amparo. -/
  amparables : List Parte
  /-- Art. 53.2: el amparo procede "en su caso". -/
  amparoEnSuCaso : Bool
  /-- Art. 53.2: materias a las que se aplica solo el recurso de amparo ("la
  objeción de conciencia reconocida en el artículo 30"). -/
  amparoAdicional : List MateriaRef
  /-- Art. 53.2: órgano del recurso de amparo. -/
  organoAmparo : Organo
  /-- Art. 53.2: quién puede recabar la tutela ("Cualquier ciudadano"). -/
  legitimadoTutela : Titular
  /-- Art. 53.3: partes cuyos principios informan la legislación, la práctica
  judicial y la actuación de los poderes públicos. -/
  rectores : List Parte
  /-- Art. 53.3: esos principios solo se alegan ante la Jurisdicción ordinaria
  según las leyes que los desarrollen. -/
  rectoresSegunLeyes : Bool
  /-- Art. 54: el Defensor del Pueblo. -/
  defensor : Defensor
  /-- Art. 55.1: estados en los que cabe la suspensión. -/
  estadosSuspension : List EstadoExcepcional
  /-- Art. 55.1: lista de derechos que pueden suspenderse. -/
  suspendibles : List Clausula
  /-- Art. 55.1, inciso final: apartados exceptuados en un estado. -/
  exceptuados : List Salvedad
  /-- Art. 55.2: derechos que pueden suspenderse de forma individual. -/
  individuales : List Clausula
  /-- Art. 55.2: clase de norma que determina la forma y los casos. -/
  normaIndividual : Norma
  /-- Art. 55.2: "con la necesaria intervención judicial". -/
  individualIntervencionJudicial : Bool
  /-- Art. 55.2: "y el adecuado control parlamentario". -/
  individualControlParlamentario : Bool
  /-- Art. 55.2: solo en relación con investigaciones sobre bandas armadas o
  elementos terroristas. -/
  individualSoloTerrorismo : Bool
  /-- Art. 55.2: el uso injustificado o abusivo produce responsabilidad
  penal. -/
  abusoResponsabilidadPenal : Bool
  deriving Repr

/-- Arts. 10–52: la tabla en vigor.

INTERPRETACIÓN (titular): se anota el sujeto que la frase nombra con una
categoría de personas ("Todos", "Los españoles", "Los ciudadanos"). Las
fórmulas impersonales ("Se reconoce", "Se garantiza") y los mandatos a los
poderes públicos sin destinatario personal quedan como `sinDesignar`. Se
rechaza completar el titular por inferencia (por ejemplo, dar por de "todos"
el derecho de asociación del art. 22.1).

INTERPRETACIÓN (naturaleza): se anota por la redacción y no por la ubicación.
Los arts. 43.1, 44.1, 45.1 y 47 dicen "derecho" y son `derecho` o
`derechoYDeber` aunque estén en el Capítulo tercero; su nivel de garantía lo
calcula `Reglas.garantia` desde la ubicación. Se rechaza rebajarlos a
`principio` en la tabla por el art. 53.3.

INTERPRETACIÓN (reserva): se anota cuando el apartado remite a "la ley", "las
leyes" o a un tratado para regular o condicionar su contenido. La mención
"orden público protegido por la ley" del art. 16.1 no es una remisión y no se
anota. -/
def tablaVigente : List Entrada := [
  ⟨art 10 1, .principio, .sinDesignar, none⟩,
  ⟨art 10 2, .regla, .sinDesignar, none⟩,
  ⟨art 11 1, .regla, .sinDesignar, some .ley⟩,
  ⟨art 11 2, .regla, .espanoles, none⟩,
  ⟨art 11 3, .regla, .espanoles, some .tratado⟩,
  ⟨art 12, .regla, .espanoles, none⟩,
  ⟨art 13 1, .derecho, .extranjeros, some .tratadosYLey⟩,
  ⟨art 13 2, .regla, .espanoles, some .tratadoOLey⟩,
  ⟨art 13 3, .regla, .sinDesignar, some .tratadoOLey⟩,
  ⟨art 13 4, .derecho, .extranjerosYApatridas, some .ley⟩,
  ⟨art 14, .derecho, .espanoles, none⟩,
  ⟨art 15, .derecho, .todos, some .ley⟩,
  ⟨art 16 1, .derecho, .individuosYComunidades, none⟩,
  ⟨art 16 2, .derecho, .todos, none⟩,
  ⟨art 16 3, .regla, .sinDesignar, none⟩,
  ⟨art 17 1, .derecho, .todos, some .ley⟩,
  ⟨art 17 2, .regla, .detenidos, none⟩,
  ⟨art 17 3, .derecho, .detenidos, some .ley⟩,
  ⟨art 17 4, .regla, .detenidos, some .ley⟩,
  ⟨art 18 1, .derecho, .sinDesignar, none⟩,
  ⟨art 18 2, .derecho, .sinDesignar, none⟩,
  ⟨art 18 3, .derecho, .sinDesignar, none⟩,
  ⟨art 18 4, .regla, .ciudadanos, some .ley⟩,
  ⟨art 19, .derecho, .espanoles, some .ley⟩,
  ⟨art 20 1, .derecho, .sinDesignar, some .ley⟩,
  ⟨art 20 2, .regla, .sinDesignar, none⟩,
  ⟨art 20 3, .regla, .sinDesignar, some .ley⟩,
  ⟨art 20 4, .regla, .sinDesignar, some .ley⟩,
  ⟨art 20 5, .regla, .sinDesignar, none⟩,
  ⟨art 21 1, .derecho, .sinDesignar, none⟩,
  ⟨art 21 2, .regla, .sinDesignar, none⟩,
  ⟨art 22 1, .derecho, .sinDesignar, none⟩,
  ⟨art 22 2, .regla, .sinDesignar, none⟩,
  ⟨art 22 3, .regla, .sinDesignar, none⟩,
  ⟨art 22 4, .regla, .sinDesignar, none⟩,
  ⟨art 22 5, .regla, .sinDesignar, none⟩,
  ⟨art 23 1, .derecho, .ciudadanos, none⟩,
  ⟨art 23 2, .derecho, .ciudadanos, some .ley⟩,
  ⟨art 24 1, .derecho, .todos, none⟩,
  ⟨art 24 2, .derecho, .todos, some .ley⟩,
  ⟨art 25 1, .derecho, .todos, none⟩,
  ⟨art 25 2, .derecho, .condenados, some .ley⟩,
  ⟨art 25 3, .regla, .sinDesignar, none⟩,
  ⟨art 26, .regla, .sinDesignar, none⟩,
  ⟨art 27 1, .derecho, .todos, none⟩,
  ⟨art 27 2, .principio, .sinDesignar, none⟩,
  ⟨art 27 3, .derecho, .padres, none⟩,
  ⟨art 27 4, .regla, .sinDesignar, none⟩,
  ⟨art 27 5, .principio, .todos, none⟩,
  ⟨art 27 6, .derecho, .personasFisicasYJuridicas, none⟩,
  ⟨art 27 7, .derecho, .sectoresEducativos, some .ley⟩,
  ⟨art 27 8, .principio, .sinDesignar, none⟩,
  ⟨art 27 9, .principio, .sinDesignar, some .ley⟩,
  ⟨art 27 10, .derecho, .universidades, some .ley⟩,
  ⟨art 28 1, .derecho, .todos, some .ley⟩,
  ⟨art 28 2, .derecho, .trabajadores, some .ley⟩,
  ⟨art 29 1, .derecho, .espanoles, some .ley⟩,
  ⟨art 29 2, .regla, .militares, some .ley⟩,
  ⟨art 30 1, .derechoYDeber, .espanoles, none⟩,
  ⟨art 30 2, .deber, .espanoles, some .ley⟩,
  ⟨art 30 3, .deber, .sinDesignar, none⟩,
  ⟨art 30 4, .deber, .ciudadanos, some .ley⟩,
  ⟨art 31 1, .deber, .todos, none⟩,
  ⟨art 31 2, .principio, .sinDesignar, none⟩,
  ⟨art 31 3, .regla, .sinDesignar, some .ley⟩,
  ⟨art 32 1, .derecho, .hombreYMujer, none⟩,
  ⟨art 32 2, .regla, .sinDesignar, some .ley⟩,
  ⟨art 33 1, .derecho, .sinDesignar, none⟩,
  ⟨art 33 2, .regla, .sinDesignar, some .ley⟩,
  ⟨art 33 3, .derecho, .todos, some .ley⟩,
  ⟨art 34 1, .derecho, .sinDesignar, some .ley⟩,
  ⟨art 34 2, .regla, .sinDesignar, none⟩,
  ⟨art 35 1, .derechoYDeber, .espanoles, none⟩,
  ⟨art 35 2, .regla, .sinDesignar, some .ley⟩,
  ⟨art 36, .regla, .sinDesignar, some .ley⟩,
  ⟨art 37 1, .derecho, .trabajadoresYEmpresarios, some .ley⟩,
  ⟨art 37 2, .derecho, .trabajadoresYEmpresarios, some .ley⟩,
  ⟨art 38, .derecho, .sinDesignar, none⟩,
  ⟨art 39 1, .principio, .sinDesignar, none⟩,
  ⟨art 39 2, .principio, .sinDesignar, some .ley⟩,
  ⟨art 39 3, .deber, .padres, some .ley⟩,
  ⟨art 39 4, .principio, .ninos, none⟩,
  ⟨art 40 1, .principio, .sinDesignar, none⟩,
  ⟨art 40 2, .principio, .sinDesignar, none⟩,
  ⟨art 41, .principio, .ciudadanos, none⟩,
  ⟨art 42, .principio, .trabajadoresEspanolesEnElExtranjero, none⟩,
  ⟨art 43 1, .derecho, .sinDesignar, none⟩,
  ⟨art 43 2, .principio, .todos, some .ley⟩,
  ⟨art 43 3, .principio, .sinDesignar, none⟩,
  ⟨art 44 1, .derecho, .todos, none⟩,
  ⟨art 44 2, .principio, .sinDesignar, none⟩,
  ⟨art 45 1, .derechoYDeber, .todos, none⟩,
  ⟨art 45 2, .principio, .sinDesignar, none⟩,
  ⟨art 45 3, .regla, .sinDesignar, some .ley⟩,
  ⟨art 46, .principio, .sinDesignar, some .ley⟩,
  ⟨art 47, .derecho, .espanoles, none⟩,
  ⟨art 48, .principio, .juventud, none⟩,
  ⟨art 49 1, .derecho, .personasConDiscapacidad, some .ley⟩,
  ⟨art 49 2, .principio, .personasConDiscapacidad, some .ley⟩,
  ⟨art 50, .principio, .ciudadanos, none⟩,
  ⟨art 51 1, .principio, .consumidoresYUsuarios, none⟩,
  ⟨art 51 2, .principio, .consumidoresYUsuarios, some .ley⟩,
  ⟨art 51 3, .regla, .sinDesignar, some .ley⟩,
  ⟨art 52, .regla, .sinDesignar, some .ley⟩
]

/-- El Título I en vigor.

INTERPRETACIÓN (art. 53.2): "el artículo 14 y la Sección primera del Capítulo
segundo" son el art. 14 y los arts. 15–29. Se rechaza extender la tutela
reforzada a la Sección 2.ª (arts. 30–38).

INTERPRETACIÓN (art. 53.2): "la objeción de conciencia reconocida en el
artículo 30" está en el apartado 2 de ese artículo, y a ella se aplica "este
último recurso", el de amparo, no el procedimiento preferente y sumario. El
apartado 30.2 trata además de las obligaciones militares, de las demás causas
de exención y de la prestación social sustitutoria, que el art. 53.2 no
menciona: el amparo se anota para la materia y no para el apartado. Se
rechaza dar amparo al art. 30 entero, al apartado 30.2 entero, y extender a
la objeción el procedimiento preferente y sumario.

INTERPRETACIÓN (art. 53.1): la remisión "artículo 161, 1, a)" se guarda en
dos campos: el apartado (`remisionTutela`, que comparan otros Títulos) y la
letra (`remisionTutelaLetra`), porque `Ref` no baja a letras.

INTERPRETACIÓN (art. 53.1): "tales derechos y libertades" (los que solo se
regulan por ley) y los "que se tutelarán" por el art. 161.1.a) son los mismos
del Capítulo segundo que vinculan. Se guardan en tres listas para que una
enmienda pueda cambiar una garantía sin las otras. Se rechaza leer la
reserva de ley o la tutela como referidas a un conjunto distinto.

INTERPRETACIÓN (art. 53.2): el procedimiento preferente y sumario y el
recurso de amparo tutelan las mismas partes, en dos listas separadas por la
misma razón.

INTERPRETACIÓN (art. 10.2): "ratificados por España" y "sobre las mismas
materias" califican a "los tratados y acuerdos internacionales", no a la
Declaración Universal, que el texto nombra por sí misma y que no es un
tratado que se ratifique. Se rechaza exigir ratificación de la Declaración.

INTERPRETACIÓN (art. 27.7): "en su caso" condiciona solo a los alumnos, el
sector al que precede. Se rechaza extenderlo a profesores y padres.

INTERPRETACIÓN (art. 55.1): en "los artículos 17, 18, apartados 2 y 3,
artículos 19, 20, apartados 1, a) y d), y 5, artículos 21, 28, apartado 2, y
artículo 37, apartado 2" cada mención de apartados califica solo al artículo
que la precede: los arts. 17, 19 y 21 van enteros. Se rechaza leer "apartados
2 y 3" como referida también al art. 17; el art. 55.2 escribe "artículos 17,
apartado 2, y 18, apartados 2 y 3" cuando quiere limitar el art. 17.

INTERPRETACIÓN (art. 54): "los derechos comprendidos en este Título" es el
Título I entero, incluidos el Capítulo primero y el tercero. Se rechaza
limitar el ámbito del Defensor a los derechos con amparo.

INTERPRETACIÓN (art. 28.1): los colectivos son los que el art. 28.1 nombra.
La prohibición de sindicarse de Jueces, Magistrados y Fiscales es del
art. 127.1, de otro Título, y no se anota aquí. -/
def vigente : Reglas where
  tabla := tablaVigente
  canonNombrado := [.declaracionUniversal]
  canonInternacional := [.tratado, .acuerdo]
  canonExigeRatificacion := true
  canonExigeMismasMaterias := true
  espanolDeOrigenPrivable := false
  dobleNacionalidad := [.iberoamericano, .particularVinculacion]
  naturalizacionExigeReciprocidad := false
  mayoriaDeEdad := 18
  reservadosAEspanoles := [23]
  sufragioExtranjeros := [.municipales]
  sufragioExtranjerosActivo := true
  sufragioExtranjerosPasivo := true
  sufragioExtranjerosReciprocidad := true
  extradicionReciprocidad := true
  extradicionExcluyePoliticos := true
  terrorismoEsDelitoPolitico := false
  causasVedadas := [.nacimiento, .raza, .sexo, .religion, .opinion, .otra]
  prohibiciones := [.tortura, .tratosInhumanosODegradantes,
    .obligarADeclararIdeologia, .confesionEstatal, .censuraPrevia, .indefension,
    .trabajosForzados, .afiliacionSindicalObligatoria, .alcanceConfiscatorio,
    .discriminacionLaboralPorSexo]
  penaDeMuerteAbolida := true
  salvedadMilitarEnGuerra := true
  privacionLibertadSegunLey := true
  plazoDetencion := horas 72
  derechosDetenido := [.informacion, .noDeclarar, .asistenciaAbogado]
  habeasCorpus := true
  efectoHabeasCorpus := .inmediataPuestaADisposicionJudicial
  prisionProvisionalConPlazo := true
  habilitanEntrada := [.consentimientoTitular, .resolucionJudicial, .flagranteDelito]
  habilitanInterceptacion := [.resolucionJudicial]
  motivosVedados := [.politico, .ideologico]
  letras20 := [.a, .b, .c, .d]
  garantiasMediosPublicos := [.organizacion, .controlParlamentario,
    .accesoGruposSignificativos, .pluralismoSocial, .pluralismoLinguistico]
  limites20 := [.derechosDelTitulo, .leyesDeDesarrollo, .honor, .intimidad,
    .propiaImagen, .proteccionJuventudEInfancia]
  habilitanSecuestro := [.resolucionJudicial]
  reunionAutorizacionPrevia := false
  reunionComunicacionPrevia := true
  requisitosProhibicionReunion := [.razonesFundadas, .alteracionOrdenPublico,
    .peligroPersonasOBienes]
  asociacionesIlegales := [.finesDelictivos, .mediosDelictivos]
  asociacionesProhibidas := [.secreta, .paramilitar]
  efectoRegistro := .publicidad
  inscripcionObligatoria := true
  disolucionJudicial := true
  disolucionMotivada := true
  garantiasProcesales := [.juezPredeterminado, .defensa, .asistenciaLetrado,
    .informacionAcusacion, .procesoPublico, .sinDilacionesIndebidas,
    .todasLasGarantias, .mediosDePrueba, .noDeclararContraSi,
    .noConfesarseCulpable, .presuncionInocencia]
  dispensasDeDeclarar := [.parentesco, .secretoProfesional]
  legalidadSancionadora := true
  limitesPenado := [.falloCondenatorio, .sentidoDeLaPena, .leyPenitenciaria]
  derechosPenado := [.trabajoRemunerado, .seguridadSocial, .accesoALaCultura,
    .desarrolloIntegral]
  sinPrivacionDeLibertad := [.administracionCivil]
  sinTribunalesDeHonor := [.administracionCivil, .organizacionesProfesionales]
  ensenanzaObligatoria := [.basica]
  ensenanzaGratuita := [.basica]
  mediosGarantiaEducacion := [.programacionGeneral, .participacionSectoresAfectados,
    .creacionDeCentros]
  intervienenEnCentros := [.profesores, .padres, .alumnos]
  intervienenEnSuCaso := [.alumnos]
  funcionesSistemaEducativo := [.inspeccion, .homologacion]
  inspeccionPorPoderesPublicos := true
  sindicacionLimitable := [.fuerzasArmadas, .institutosArmados,
    .cuerposDisciplinaMilitar]
  sindicacionPeculiar := [.funcionariosPublicos]
  libertadSindical := [.fundarSindicatos, .afiliarse, .formarConfederaciones,
    .organizacionesInternacionales]
  huelgaServiciosEsenciales := true
  peticionPorEscrito := true
  peticionSoloIndividual := [.fuerzasArmadas, .institutosArmados,
    .cuerposDisciplinaMilitar]
  supuestosDeberes := [.graveRiesgo, .catastrofe, .calamidadPublica]
  prestacionesReserva := .ley
  causasPrivacion := [.utilidadPublica, .interesSocial]
  privacionCausaJustificada := true
  privacionIndemnizada := true
  remisionFundaciones := [art 22 2, art 22 4]
  democraticas := [.colegiosProfesionales, .organizacionesProfesionales]
  garantiasNegociacion := [.derechoALaNegociacion, .fuerzaVinculanteDeLosConvenios]
  conflictoServiciosEsenciales := true
  objetivos49 := [.autonomiaPersonal, .inclusionSocial]
  entornosAccesibles49 := true
  participacionOrganizaciones49 := true
  atencionParticular49 := [.mujeres, .menores]
  pensionesAdecuadas := true
  pensionesActualizadas := true
  servicios50 := [.salud, .vivienda, .cultura, .ocio]
  audienciaConsumidores := true
  vinculantes := [.capitulo 1 2]
  reservadosALey := [.capitulo 1 2]
  reservaEjercicio := .ley
  contenidoEsencial := true
  tuteladosFrenteALaLey := [.capitulo 1 2]
  remisionTutela := art 161 1
  remisionTutelaLetra := .a
  tutelaReforzada := [.articulo 14, .seccion 1 2 1]
  foroPreferente := .juecesYTribunales
  amparables := [.articulo 14, .seccion 1 2 1]
  amparoEnSuCaso := true
  amparoAdicional := [⟨art 30 2, .objecionDeConciencia⟩]
  organoAmparo := .tribunalConstitucional
  legitimadoTutela := .ciudadanos
  rectores := [.capitulo 1 3]
  rectoresSegunLeyes := true
  defensor := {
    regulacion := .leyOrganica
    comisionadoDe := .cortesGenerales
    designadoPor := .cortesGenerales
    ambito := .titulo 1
    supervisa := [.administracion]
    daCuentaA := .cortesGenerales }
  estadosSuspension := [.excepcion, .sitio]
  suspendibles := [⟨17, 0, []⟩, ⟨18, 2, []⟩, ⟨18, 3, []⟩, ⟨19, 0, []⟩,
    ⟨20, 1, [.a, .d]⟩, ⟨20, 5, []⟩, ⟨21, 0, []⟩, ⟨28, 2, []⟩, ⟨37, 2, []⟩]
  exceptuados := [⟨.excepcion, art 17 3⟩]
  individuales := [⟨17, 2, []⟩, ⟨18, 2, []⟩, ⟨18, 3, []⟩]
  normaIndividual := .leyOrganica
  individualIntervencionJudicial := true
  individualControlParlamentario := true
  individualSoloTerrorismo := true
  abusoResponsabilidadPenal := true

-- La tabla tiene una fila por cada apartado de los arts. 10–52, en el orden
-- del texto.
#guard vigente.tabla.map (·.ref) == apartadosDe (articulos 10 52)

/-! ## Consulta de la tabla -/

/-- Arts. 10–52: fila de un apartado. -/
def Reglas.entrada (r : Reglas) (ref : Ref) : Option Entrada :=
  r.tabla.find? fun e => decide (e.ref = ref)

/-- Arts. 10–52: titular que el texto nombra en el apartado. -/
def Reglas.titular (r : Reglas) (ref : Ref) : Option Titular :=
  (r.entrada ref).map (·.titular)

/-- Arts. 10–52: reserva de ley que contiene el apartado. -/
def Reglas.reservaDe (r : Reglas) (ref : Ref) : Option Reserva :=
  (r.entrada ref).bind (·.reserva)

/-- Arts. 10–52: ¿puede esta clase de norma regular lo que el apartado remite
a la ley? Si el apartado no contiene reserva, el apartado no lo impide. -/
def Reglas.normaApta (r : Reglas) (ref : Ref) (n : Norma) : Bool :=
  match r.reservaDe ref with
  | some res => res.satisfechaPor n
  | none => true

/-- Arts. 10–52: apartados cuyo titular textual es `t`. -/
def Reglas.apartadosDe (r : Reglas) (t : Titular) : List Ref :=
  (r.tabla.filter fun e => decide (e.titular = t)).map (·.ref)

/-! ## Capítulo primero y art. 10 -/

/-- Art. 10.2: ¿se interpretan las normas sobre derechos fundamentales de
conformidad con este instrumento? La Declaración Universal, siempre; un
tratado o un acuerdo internacional, si España lo ha ratificado y versa sobre
las mismas materias. -/
def Reglas.esCanon (r : Reglas) (i : Instrumento) : Bool :=
  esta i.clase r.canonNombrado ||
  (esta i.clase r.canonInternacional &&
    (i.ratificadoPorEspana || !r.canonExigeRatificacion) &&
    (i.mismasMaterias || !r.canonExigeMismasMaterias))

/-- Arts. 11.1 y 11.2: ¿es admisible privar de la nacionalidad? Ha de preverlo
la ley, y nunca al español de origen. -/
def Reglas.privacionAdmisible (r : Reglas) (deOrigen previstaEnLey : Bool) : Bool :=
  previstaEnLey && (!deOrigen || r.espanolDeOrigenPrivable)

/-- Art. 11.3: ¿puede el Estado concertar un tratado de doble nacionalidad con
un país de este vínculo? -/
def Reglas.cabeTratadoDobleNacionalidad (r : Reglas) (v : VinculoPais) : Bool :=
  esta v r.dobleNacionalidad

/-- Art. 11.3: ¿puede establecerse la doble nacionalidad con un país de este
vínculo mediante esta clase de norma? El texto habla de "concertar tratados":
una ley no basta. La naturalización sin pérdida de la nacionalidad de origen
es regla aparte (`Reglas.conservaAlNaturalizarse`) y no pasa por esta
reserva. -/
def Reglas.dobleNacionalidadPor (r : Reglas) (v : VinculoPais) (n : Norma) : Bool :=
  r.cabeTratadoDobleNacionalidad v && r.normaApta (art 11 3) n

/-- Art. 11.3: ¿conserva su nacionalidad de origen el español que se
naturaliza en un país de este vínculo? -/
def Reglas.conservaAlNaturalizarse (r : Reglas) (v : VinculoPais)
    (reconoceReciproco : Bool) : Bool :=
  esta v r.dobleNacionalidad && (reconoceReciproco || !r.naturalizacionExigeReciprocidad)

/-- Art. 12: ¿es mayor de edad quien tiene `edad` años cumplidos?

INTERPRETACIÓN: "a los dieciocho años" es desde que se cumplen. Se rechaza
exigir haberlos superado (diecinueve). -/
def Reglas.mayorDeEdad (r : Reglas) (edad : Nat) : Bool := edad ≥ r.mayoriaDeEdad

/-- Art. 13.2: un supuesto de ejercicio del derecho de sufragio. -/
structure Sufragio where
  espanol : Bool
  eleccion : Eleccion
  pasivo : Bool
  /-- Hay reciprocidad con el país del extranjero. -/
  reciprocidad : Bool
  /-- Un tratado o una ley lo establece. -/
  previstoEnTratadoOLey : Bool
  deriving Repr

/-- Arts. 13.2 y 23: ¿puede ser titular del derecho de sufragio en este
supuesto? Los españoles, siempre; los extranjeros, solo en las elecciones que
el art. 13.2 abre, con reciprocidad y si lo establece tratado o ley. -/
def Reglas.titularSufragio (r : Reglas) (s : Sufragio) : Bool :=
  !esta 23 r.reservadosAEspanoles || s.espanol ||
  (esta s.eleccion r.sufragioExtranjeros &&
    (if s.pasivo then r.sufragioExtranjerosPasivo else r.sufragioExtranjerosActivo) &&
    (s.reciprocidad || !r.sufragioExtranjerosReciprocidad) &&
    s.previstoEnTratadoOLey)

/-- Art. 13.3: una solicitud de extradición. -/
structure Extradicion where
  /-- Se concede en cumplimiento de un tratado o de la ley. -/
  enTratadoOLey : Bool
  reciprocidad : Bool
  delitoPolitico : Bool
  terrorismo : Bool
  deriving Repr

/-- Art. 13.3: ¿puede concederse la extradición?

INTERPRETACIÓN: "atendiendo al principio de reciprocidad" es condición de la
concesión. Se rechaza leerlo como un criterio que solo orienta al legislador
y al tratado.

INTERPRETACIÓN: un acto de terrorismo no cuenta como delito político aunque
se alegue ese carácter; la exclusión no lo ampara. -/
def Reglas.extradicionAdmisible (r : Reglas) (x : Extradicion) : Bool :=
  x.enTratadoOLey && (x.reciprocidad || !r.extradicionReciprocidad) &&
  !(r.extradicionExcluyePoliticos && x.delitoPolitico &&
    (!x.terrorismo || r.terrorismoEsDelitoPolitico))

/-! ## Capítulo segundo: igualdad y Sección 1.ª -/

/-- Art. 14: ¿está vedada la discriminación por esta causa? -/
def Reglas.discriminacionVedada (r : Reglas) (c : Causa) : Bool := esta c r.causasVedadas

/-- Arts. 15, 16.2, 16.3, 20.2, 24.1, 25.2, 28.1, 31.1 y 35.1: ¿está prohibido
sin excepción? -/
def Reglas.prohibido (r : Reglas) (p : Prohibicion) : Bool := esta p r.prohibiciones

/-- Art. 15: ¿puede preverse la pena de muerte? Solo por ley penal militar y
para tiempos de guerra. -/
def Reglas.penaDeMuerteAdmisible (r : Reglas) (leyPenalMilitar tiempoDeGuerra : Bool) :
    Bool :=
  !r.penaDeMuerteAbolida || (r.salvedadMilitarEnGuerra && leyPenalMilitar && tiempoDeGuerra)

/-- Horas que dura un plazo, para compararlo con una duración medida en
horas. Helper.

INTERPRETACIÓN: un día son veinticuatro horas. Un plazo en meses o en años no
tiene un número fijo de horas y queda sin convertir. Se rechaza comparar solo
las cantidades sin mirar la unidad, que trataría "tres días" como tres
horas. -/
def horasDe (p : Plazo) : Option Nat :=
  match p.unidad with
  | .horas => some p.cantidad
  | .dias => some (24 * p.cantidad)
  | .meses | .anios => none

/-- Art. 17: una detención preventiva en un momento dado. -/
structure Detencion where
  /-- Art. 17.1: se practicó en uno de los casos previstos en la ley. -/
  casoLegal : Bool
  /-- Art. 17.1: se practicó en la forma prevista en la ley. -/
  formaLegal : Bool
  /-- Horas transcurridas desde la detención hasta el momento que se
  examina. -/
  horas : Nat
  /-- Las averiguaciones para esclarecer los hechos siguieron siendo
  necesarias durante todo el tiempo que la detención ha durado. -/
  averiguacionesPendientes : Bool
  /-- Hora, contada desde la detención, en la que el detenido fue puesto en
  libertad o a disposición judicial; `none` si aún no lo ha sido. -/
  resuelta : Option Nat
  /-- Derechos del art. 17.3 que se le han respetado. -/
  respetados : List DerechoDetenido
  deriving Repr

/-- Art. 17.2: horas que ha durado la detención: hasta la puesta en libertad
o a disposición judicial si ya se produjo, o hasta el momento examinado. -/
def Detencion.duracion (d : Detencion) : Nat :=
  match d.resuelta with
  | some h => h
  | none => d.horas

/-- Art. 17.1: ¿tiene la detención base legal? Caso y forma previstos en la
ley. -/
def Reglas.detencionConBaseLegal (r : Reglas) (d : Detencion) : Bool :=
  (d.casoLegal && d.formaLegal) || !r.privacionLibertadSegunLey

/-- Art. 17.2: ¿respeta la detención el límite temporal?

INTERPRETACIÓN: son dos límites acumulados: el tiempo estrictamente necesario
para las averiguaciones y, "en todo caso", el plazo máximo. Se rechaza leer
el plazo máximo como un tiempo del que la autoridad dispone siempre.

INTERPRETACIÓN: la puesta en libertad o a disposición judicial no sana el
exceso: lo que se mide es lo que la detención duró hasta ese hecho. Se
rechaza dar por buena toda detención ya resuelta.

INTERPRETACIÓN: si el plazo máximo no se puede expresar en horas (meses,
años), ninguna detención se da por ajustada a él. Se rechaza la alternativa
de no aplicar entonces límite alguno. -/
def Reglas.detencionEnPlazo (r : Reglas) (d : Detencion) : Bool :=
  d.averiguacionesPendientes &&
  match horasDe r.plazoDetencion with
  | some m => decide (d.duracion ≤ m)
  | none => false

/-- Art. 17.3: ¿se han respetado todos los derechos del detenido? -/
def Reglas.derechosRespetados (r : Reglas) (d : Detencion) : Bool :=
  r.derechosDetenido.all fun x => esta x d.respetados

/-- Arts. 17.1, 17.2 y 17.3: la detención es lícita si tiene base legal, está
en plazo y respeta los derechos del detenido ("con la observancia de lo
establecido en este artículo y en los casos y en la forma previstos en la
ley"). -/
def Reglas.detencionLicita (r : Reglas) (d : Detencion) : Bool :=
  r.detencionConBaseLegal d && r.detencionEnPlazo d && r.derechosRespetados d

/-- Art. 17.4: ¿procede el «habeas corpus»? Procede frente a toda detención
ilegal: sin base legal, fuera de plazo o sin respeto de los derechos del
detenido. -/
def Reglas.procedeHabeasCorpus (r : Reglas) (d : Detencion) : Bool :=
  r.habeasCorpus && !r.detencionLicita d

/-- Art. 17.4: lo que el «habeas corpus» produce en esta detención: "la
inmediata puesta a disposición judicial" si es ilegal, nada si es lícita. -/
def Reglas.efectoDelHabeasCorpus (r : Reglas) (d : Detencion) :
    Option EfectoHabeasCorpus :=
  if r.procedeHabeasCorpus d then some r.efectoHabeasCorpus else none

/-- Art. 17.4: ¿es conforme la prisión provisional? La ley ha de fijarle un
plazo máximo (`plazoLegal`, en días) y no puede superarlo. -/
def Reglas.prisionProvisionalConforme (r : Reglas) (plazoLegal : Option Nat)
    (transcurrido : Nat) : Bool :=
  match plazoLegal with
  | some m => transcurrido ≤ m
  | none => !r.prisionProvisionalConPlazo

/-- Art. 18.2: ¿es lícita la entrada o registro en un domicilio con estas
habilitaciones? Basta una de las que el texto admite. -/
def Reglas.entradaLicita (r : Reglas) (hs : List Habilitacion) : Bool :=
  hs.any fun h => esta h r.habilitanEntrada

/-- Art. 18.3: ¿es lícito levantar el secreto de las comunicaciones? -/
def Reglas.interceptacionLicita (r : Reglas) (hs : List Habilitacion) : Bool :=
  hs.any fun h => esta h r.habilitanInterceptacion

/-- Art. 19: ¿es válido un límite al derecho de entrar y salir de España? Ha
de estar en la ley y no puede fundarse en un motivo vedado. -/
def Reglas.limiteEntradaSalidaValido (r : Reglas) (previstoEnLey : Bool) (m : Motivo) :
    Bool :=
  previstoEnLey && !esta m r.motivosVedados

/-- Art. 20.3: ¿contiene la ley de los medios de comunicación públicos todo
lo que el texto le pide? `contiene` es lo que la ley regula o garantiza. -/
def Reglas.leyMediosConforme (r : Reglas) (contiene : List GarantiaMedios) : Bool :=
  r.garantiasMediosPublicos.all fun g => esta g contiene

/-- Art. 20.4: ¿es un límite de las libertades del art. 20? -/
def Reglas.esLimite20 (r : Reglas) (l : Limite20) : Bool := esta l r.limites20

/-- Art. 20.5: ¿es lícito el secuestro de una publicación, grabación u otro
medio de información? -/
def Reglas.secuestroLicito (r : Reglas) (hs : List Habilitacion) : Bool :=
  hs.any fun h => esta h r.habilitanSecuestro

/-- Art. 21: una reunión. -/
structure Reunion where
  pacifica : Bool
  sinArmas : Bool
  /-- Reunión en lugar de tránsito público o manifestación. -/
  transitoPublico : Bool
  /-- Se dio comunicación previa a la autoridad. -/
  comunicada : Bool
  /-- Se obtuvo una autorización previa. -/
  autorizada : Bool
  deriving Repr

/-- Art. 21: ¿está la reunión dentro del derecho y cumple sus cargas? Ha de
ser pacífica y sin armas; no necesita autorización; en lugares de tránsito
público y manifestaciones, se comunica antes. -/
def Reglas.reunionRegular (r : Reglas) (x : Reunion) : Bool :=
  x.pacifica && x.sinArmas &&
  (!r.reunionAutorizacionPrevia || x.autorizada) &&
  (!(x.transitoPublico && r.reunionComunicacionPrevia) || x.comunicada)

/-- Art. 21.2: ¿puede la autoridad prohibir la reunión? `concurren` son los
requisitos que se dan en el caso; han de darse todos los que el texto pide:
"razones fundadas de alteración del orden público, con peligro para personas
o bienes".

INTERPRETACIÓN: la facultad de prohibir del art. 21.2 se refiere a "los casos
de reuniones en lugares de tránsito público y manifestaciones". Se rechaza
extenderla a las demás reuniones.

INTERPRETACIÓN: los tres requisitos son acumulativos ("sólo podrá
prohibirlas cuando"). Se rechaza que baste la alteración del orden público
sin peligro para personas o bienes. -/
def Reglas.reunionProhibible (r : Reglas) (x : Reunion)
    (concurren : List RequisitoProhibicion) : Bool :=
  x.transitoPublico && r.requisitosProhibicionReunion.all fun q => esta q concurren

/-- Arts. 22.2 y 22.5: ¿es admisible una asociación con estos rasgos? -/
def Reglas.asociacionAdmisible (r : Reglas) (rasgos : List Rasgo) : Bool :=
  !rasgos.any fun x => esta x r.asociacionesIlegales || esta x r.asociacionesProhibidas

/-- Art. 22.3: ¿está constituida la asociación? La inscripción es obligada,
pero "a los solos efectos de publicidad".

INTERPRETACIÓN: la asociación existe desde antes de inscribirse; la
inscripción no la constituye. Se rechaza leer el deber de inscripción como
requisito de existencia. -/
def Reglas.asociacionConstituida (r : Reglas) (inscrita : Bool) : Bool :=
  inscrita || r.efectoRegistro == .publicidad

/-- Art. 22.3: ¿ha cumplido la asociación el deber de inscribirse? "deberán
inscribirse en un registro": el deber existe aunque la inscripción no la
constituya. -/
def Reglas.cumpleDeberDeInscripcion (r : Reglas) (inscrita : Bool) : Bool :=
  inscrita || !r.inscripcionObligatoria

/-- Art. 22.4: una decisión de disolver o suspender. -/
structure Disolucion where
  judicial : Bool
  motivada : Bool
  deriving Repr

/-- Art. 22.4: ¿es válida la disolución o suspensión de una asociación? -/
def Reglas.disolucionValida (r : Reglas) (x : Disolucion) : Bool :=
  (x.judicial || !r.disolucionJudicial) && (x.motivada || !r.disolucionMotivada)

/-- Art. 24.2: ¿respeta el proceso todas las garantías? -/
def Reglas.procesoConGarantias (r : Reglas) (respetadas : List GarantiaProcesal) : Bool :=
  r.garantiasProcesales.all fun g => esta g respetadas

/-- Art. 24.2, párrafo segundo: ¿está dispensado de declarar sobre hechos
presuntamente delictivos quien alega esta razón? Solo por parentesco o
secreto profesional, y en los casos que la ley regule. -/
def Reglas.dispensadoDeDeclarar (r : Reglas) (razon : RazonDispensa)
    (casoReguladoPorLey : Bool) : Bool :=
  casoReguladoPorLey && esta razon r.dispensasDeDeclarar

/-- Art. 25: una condena o sanción. -/
structure Sancion where
  /-- El hecho era delito, falta o infracción administrativa cuando se
  produjo, según la legislación vigente entonces. -/
  tipificadaAlProducirse : Bool
  imponente : Ambito
  /-- Implica privación de libertad, directa o subsidiariamente. -/
  privativaDeLibertad : Bool
  trabajosForzados : Bool
  deriving Repr

/-- Arts. 25.1, 25.2 y 25.3: ¿es admisible la sanción? Legalidad e
irretroactividad; sin trabajos forzados; sin privación de libertad impuesta
por la Administración civil.

INTERPRETACIÓN (art. 25.3): la regla habla de la "Administración civil"; para
la militar el art. 25.3 no dispone nada. Se rechaza extender la prohibición a
toda Administración. -/
def Reglas.sancionAdmisible (r : Reglas) (s : Sancion) : Bool :=
  (s.tipificadaAlProducirse || !r.legalidadSancionadora) &&
  !(s.trabajosForzados && r.prohibido .trabajosForzados) &&
  !(s.privativaDeLibertad && esta s.imponente r.sinPrivacionDeLibertad)

/-- Art. 25.2: ¿puede esta fuente limitar un derecho fundamental del condenado
a prisión? -/
def Reglas.limitaAlPenado (r : Reglas) (f : FuenteLimitePenado) : Bool :=
  esta f r.limitesPenado

/-- Art. 25.2: ¿lo tiene el condenado a prisión "en todo caso"? -/
def Reglas.garantizadoAlPenado (r : Reglas) (d : DerechoPenado) : Bool :=
  esta d r.derechosPenado

/-- Art. 26: ¿puede haber un Tribunal de Honor en este ámbito? -/
def Reglas.tribunalDeHonorAdmisible (r : Reglas) (a : Ambito) : Bool :=
  !esta a r.sinTribunalesDeHonor

/-- Art. 27.4: ¿es conforme una enseñanza de este nivel, con este régimen? La
básica ha de ser obligatoria y gratuita. -/
def Reglas.ensenanzaConforme (r : Reglas) (n : NivelEnsenanza)
    (obligatoria gratuita : Bool) : Bool :=
  (!esta n r.ensenanzaObligatoria || obligatoria) &&
  (!esta n r.ensenanzaGratuita || gratuita)

/-- Art. 27.5: ¿garantizan los poderes públicos el derecho a la educación por
todos los medios que el texto nombra? `medios` son los que emplean; entre
ellos ha de estar la participación efectiva de todos los sectores
afectados. -/
def Reglas.garantiaEducacionConforme (r : Reglas) (medios : List MedioEducacion) : Bool :=
  r.mediosGarantiaEducacion.all fun m => esta m medios

/-- Art. 27.7: ¿interviene este sector en el control y gestión del centro?
Solo en los sostenidos por la Administración con fondos públicos; los
sectores que intervienen "en su caso" (los alumnos), solo si se da el caso
que la ley establezca (`seDaElCaso`). -/
def Reglas.intervieneEnCentro (r : Reglas) (s : Sector) (fondosPublicos : Bool)
    (seDaElCaso : Bool) : Bool :=
  fondosPublicos && esta s r.intervienenEnCentros &&
  (!esta s r.intervienenEnSuCaso || seDaElCaso)

/-- Art. 27.8: ¿se cumple el mandato de inspección y homologación del sistema
educativo? Han de ejercerse las dos funciones (`ejercidas`) y han de
ejercerlas los poderes públicos. -/
def Reglas.controlEducativoConforme (r : Reglas) (ejercidas : List FuncionEducativa)
    (porPoderesPublicos : Bool) : Bool :=
  (r.funcionesSistemaEducativo.all fun f => esta f ejercidas) &&
  (porPoderesPublicos || !r.inspeccionPorPoderesPublicos)

/-- Art. 28.1: régimen de la sindicación de un colectivo. -/
def Reglas.regimenSindical (r : Reglas) (c : Colectivo) : RegimenSindical :=
  if esta c r.sindicacionLimitable then .limitableOExceptuable
  else if esta c r.sindicacionPeculiar then .conPeculiaridades
  else .pleno

/-- Art. 28.1: ¿comprende la libertad sindical esta facultad? -/
def Reglas.comprendeLibertadSindical (r : Reglas) (f : FacultadSindical) : Bool :=
  esta f r.libertadSindical

/-- Arts. 28.2 y 37.2: ¿es conforme la ley que regula la huelga, o el
conflicto colectivo, según asegure o no los servicios esenciales de la
comunidad? -/
def Reglas.leyHuelgaConforme (r : Reglas) (aseguraServiciosEsenciales : Bool) : Bool :=
  aseguraServiciosEsenciales || !r.huelgaServiciosEsenciales

/-- Art. 37.2: lo mismo para las medidas de conflicto colectivo. -/
def Reglas.leyConflictoConforme (r : Reglas) (aseguraServiciosEsenciales : Bool) : Bool :=
  aseguraServiciosEsenciales || !r.conflictoServiciosEsenciales

/-- Art. 29: una petición. -/
structure Peticion where
  porEscrito : Bool
  colectiva : Bool
  colectivo : Colectivo
  deriving Repr

/-- Arts. 29.1 y 29.2: ¿es admisible la petición? Por escrito; individual o
colectiva, salvo para los colectivos del art. 29.2, que solo pueden pedir
individualmente. -/
def Reglas.peticionAdmisible (r : Reglas) (p : Peticion) : Bool :=
  (p.porEscrito || !r.peticionPorEscrito) &&
  !(p.colectiva && esta p.colectivo r.peticionSoloIndividual)

/-! ## Capítulo segundo: Sección 2.ª -/

/-- Art. 30.4: ¿pueden regularse deberes de los ciudadanos en este supuesto y
con esta clase de norma? Solo "mediante ley" y en los casos de grave riesgo,
catástrofe o calamidad pública. -/
def Reglas.deberesRegulables (r : Reglas) (s : Emergencia) (n : Norma) : Bool :=
  esta s r.supuestosDeberes && r.normaApta (art 30 4) n

/-- Art. 31.3: ¿puede esta clase de norma establecer una prestación personal o
patrimonial de carácter público? -/
def Reglas.prestacionValida (r : Reglas) (n : Norma) : Bool :=
  r.prestacionesReserva.satisfechaPor n

/-- Art. 33.3: una privación de bienes o derechos. -/
structure Privacion where
  causa : CausaPrivacion
  /-- La causa invocada está justificada en el caso ("causa justificada"). -/
  causaJustificada : Bool
  indemnizada : Bool
  conformeALasLeyes : Bool
  deriving Repr

/-- Art. 33.3: ¿es válida la privación? Causa justificada de utilidad pública
o interés social, indemnización y conformidad con las leyes.

INTERPRETACIÓN: "justificada" es un requisito distinto de la clase de causa:
no basta invocar la utilidad pública, ha de estar justificada en el caso. El
juicio llega como hecho de entrada. Se rechaza dar por justificada toda causa
que lleve uno de los dos nombres. -/
def Reglas.privacionValida (r : Reglas) (p : Privacion) : Bool :=
  esta p.causa r.causasPrivacion &&
  (p.causaJustificada || !r.privacionCausaJustificada) &&
  (p.indemnizada || !r.privacionIndemnizada) &&
  p.conformeALasLeyes

/-- Arts. 34.2 y 22.2: ¿es admisible una fundación con estos rasgos? Solo le
alcanza el art. 22.2 si la remisión lo cita. -/
def Reglas.fundacionAdmisible (r : Reglas) (rasgos : List Rasgo) : Bool :=
  !(esta (art 22 2) r.remisionFundaciones &&
    rasgos.any fun x => esta x r.asociacionesIlegales)

/-- Arts. 34.2 y 22.4: ¿es válida la disolución o suspensión de una
fundación? -/
def Reglas.disolucionFundacionValida (r : Reglas) (x : Disolucion) : Bool :=
  !esta (art 22 4) r.remisionFundaciones || r.disolucionValida x

/-- Art. 37.1: ¿garantiza la ley lo que el texto le pide? `garantiza` es lo
que la ley asegura: la negociación colectiva y la fuerza vinculante de los
convenios. -/
def Reglas.leyNegociacionConforme (r : Reglas) (garantiza : List GarantiaNegociacion) :
    Bool :=
  r.garantiasNegociacion.all fun g => esta g garantiza

/-- Art. 37.1: ¿tienen fuerza vinculante los convenios colectivos? -/
def Reglas.convenioVinculante (r : Reglas) : Bool :=
  esta .fuerzaVinculanteDeLosConvenios r.garantiasNegociacion

/-- Arts. 36 y 52: ¿es conforme la estructura interna y el funcionamiento de
la entidad? -/
def Reglas.estructuraConforme (r : Reglas) (e : Entidad) (democratica : Bool) : Bool :=
  !esta e r.democraticas || democratica

/-! ## Capítulo tercero -/

/-- Arts. 39.3 y 12: ¿deben los padres asistencia a un hijo de esta edad?
Durante la minoría de edad y en los demás casos en que legalmente proceda.

INTERPRETACIÓN: la "minoría de edad" se mide con el art. 12. Se rechaza una
edad propia del art. 39.3. -/
def Reglas.debenAsistencia (r : Reglas) (edadHijo : Nat) (otroCasoLegal : Bool) : Bool :=
  !r.mayorDeEdad edadHijo || otroCasoLegal

/-- Art. 49.2: una política pública sobre discapacidad. -/
structure Politica49 where
  /-- Lo que la política garantiza. -/
  garantiza : List Objetivo49
  /-- Lo garantiza en entornos universalmente accesibles. -/
  entornosUniversalmenteAccesibles : Bool
  /-- Fomenta la participación de las organizaciones de las personas con
  discapacidad. -/
  fomentaParticipacionOrganizaciones : Bool
  deriving Repr

/-- Art. 49.2: ¿cumple la política lo que el texto pide? Plena autonomía
personal e inclusión social, en entornos universalmente accesibles, y
fomento de la participación de las organizaciones. -/
def Reglas.politica49Conforme (r : Reglas) (p : Politica49) : Bool :=
  (r.objetivos49.all fun o => esta o p.garantiza) &&
  (p.entornosUniversalmenteAccesibles || !r.entornosAccesibles49) &&
  (p.fomentaParticipacionOrganizaciones || !r.participacionOrganizaciones49)

/-- Art. 49.2: ¿puede esta clase de norma fijar los términos de la
participación de las organizaciones? "en los términos que la ley
establezca". -/
def Reglas.terminosParticipacion49 (r : Reglas) (n : Norma) : Bool :=
  r.participacionOrganizaciones49 && r.normaApta (art 49 2) n

/-- Art. 49.2: ¿se atienden particularmente las necesidades de este
colectivo? -/
def Reglas.atencionParticular (r : Reglas) (a : Atencion49) : Bool :=
  esta a r.atencionParticular49

/-- Art. 50: ¿cumplen las pensiones de la tercera edad lo que el texto pide? -/
def Reglas.pensionesConformes (r : Reglas) (adecuadas actualizadas : Bool) : Bool :=
  (adecuadas || !r.pensionesAdecuadas) && (actualizadas || !r.pensionesActualizadas)

/-- Art. 50: ¿atiende el sistema de servicios sociales este ámbito? -/
def Reglas.servicioTerceraEdad (r : Reglas) (s : Servicio50) : Bool := esta s r.servicios50

/-- Art. 51.2: ¿se ha cumplido el trámite de audiencia? En las cuestiones que
puedan afectar a consumidores y usuarios, los poderes públicos han de oír a
sus organizaciones. -/
def Reglas.audienciaConsumidoresCumplida (r : Reglas) (afectaAConsumidores oidas : Bool) :
    Bool :=
  !(afectaAConsumidores && r.audienciaConsumidores) || oidas

/-! ## Garantías (art. 53) -/

/-- Art. 53: lo que el artículo da a un derecho, apartado por apartado. -/
structure Garantia where
  /-- Art. 53.1: vincula a todos los poderes públicos. -/
  vinculaPoderes : Bool
  /-- Art. 53.1: su ejercicio solo se regula por ley. -/
  reservaDeLey : Bool
  /-- Art. 53.1: la ley ha de respetar su contenido esencial. -/
  contenidoEsencial : Bool
  /-- Art. 53.1: tutela frente a la ley por la vía del art. 161.1.a). -/
  tutelaFrenteALaLey : Bool
  /-- Art. 53.2: procedimiento preferente y sumario ante los Tribunales
  ordinarios. -/
  preferenteYSumario : Bool
  /-- Art. 53.2: recurso de amparo ante el Tribunal Constitucional. -/
  amparo : Bool
  /-- Art. 53.3: informa la legislación positiva, la práctica judicial y la
  actuación de los poderes públicos. -/
  informador : Bool
  /-- Art. 53.3: solo alegable ante la Jurisdicción ordinaria según las leyes
  que lo desarrollen. -/
  alegableSegunLeyes : Bool
  deriving DecidableEq, Repr

/-- Lo que el art. 53 da a lo que no menciona. -/
def Garantia.ninguna : Garantia := ⟨false, false, false, false, false, false, false, false⟩

/-- Art. 53: garantía del artículo `n` por la parte en que está.

INTERPRETACIÓN: los tres apartados se aplican por ubicación, sin atender a si
el artículo enuncia un derecho, un deber o una regla. Se rechaza excluir, por
ejemplo, los deberes del art. 30 o del 31 del art. 53.1. -/
def Reglas.garantiaArticulo (r : Reglas) (n : Nat) : Garantia :=
  let l := enPartes r.reservadosALey n
  let p := enPartes r.rectores n
  { vinculaPoderes := enPartes r.vinculantes n
    reservaDeLey := l
    contenidoEsencial := l && r.contenidoEsencial
    tutelaFrenteALaLey := enPartes r.tuteladosFrenteALaLey n
    preferenteYSumario := enPartes r.tutelaReforzada n
    amparo := enPartes r.amparables n
    informador := p
    alegableSegunLeyes := p && r.rectoresSegunLeyes }

/-- Art. 53: garantía de un apartado entero: la de su artículo. El amparo que
el art. 53.2 extiende a una materia (la objeción de conciencia) no es del
apartado entero y lo añade `Reglas.garantiaMateria`. -/
def Reglas.garantia (r : Reglas) (ref : Ref) : Garantia :=
  match ref.precepto with
  | .art n => r.garantiaArticulo n
  | _ => Garantia.ninguna

/-- Art. 53.2, inciso final: garantía de una materia de un apartado. A la del
apartado añade el amparo si el art. 53.2 lo extiende a esa materia; no le
añade el procedimiento preferente y sumario. -/
def Reglas.garantiaMateria (r : Reglas) (ref : Ref) (m : Materia) : Garantia :=
  let g := r.garantia ref
  { g with amparo := g.amparo || esta ⟨ref, m⟩ r.amparoAdicional }

/-- Art. 53.2: ¿procede el recurso de amparo para un derecho con esta
garantía?

INTERPRETACIÓN: "en su caso" condiciona el amparo a que se dé el caso que
fijan el art. 161.1.b) y la ley ("en los casos y formas que la ley
establezca"); llega como hecho de entrada (`seDaElCaso`). Se rechaza leerlo
como una vía siempre abierta junto a la ordinaria. -/
def Reglas.amparoProcede (r : Reglas) (g : Garantia) (seDaElCaso : Bool) : Bool :=
  g.amparo && (seDaElCaso || !r.amparoEnSuCaso)

/-- Art. 53.2: órganos ante los que puede recabarse la tutela reforzada de un
apartado: los Tribunales ordinarios por el procedimiento preferente y sumario
y, en su caso, el Tribunal Constitucional en amparo. -/
def Reglas.tutelaAnte (r : Reglas) (ref : Ref) (seDaElCaso : Bool) : List Organo :=
  let g := r.garantia ref
  (if g.preferenteYSumario then [r.foroPreferente] else []) ++
  (if r.amparoProcede g seDaElCaso then [r.organoAmparo] else [])

/-- Art. 53.1: ¿es válida una regulación del ejercicio de un derecho del
artículo `n`? Para los que vinculan, solo por ley y respetando el contenido
esencial; para los demás el art. 53.1 no exige nada. -/
def Reglas.regulacionValida (r : Reglas) (n : Nat) (norma : Norma)
    (respetaContenidoEsencial : Bool) : Bool :=
  let g := r.garantiaArticulo n
  (!g.reservaDeLey || r.reservaEjercicio.satisfechaPor norma) &&
  (!g.contenidoEsencial || respetaContenidoEsencial)

/-- Arts. 53.1 y 53.3: ¿puede alegarse el artículo `n` ante la Jurisdicción
ordinaria en virtud del art. 53? Los que vinculan, directamente; los
principios rectores, según haya o no ley que los desarrolle. -/
def Reglas.alegable (r : Reglas) (n : Nat) (hayLeyDeDesarrollo : Bool) : Bool :=
  let g := r.garantiaArticulo n
  g.vinculaPoderes || (g.informador && (hayLeyDeDesarrollo || !g.alegableSegunLeyes))

/-- Coherencia del art. 53: toda parte con procedimiento preferente y sumario
o con amparo (53.2) está dentro de una parte vinculante (53.1). -/
def Reglas.reforzadaDentroDeVinculante (r : Reglas) : Bool :=
  (r.tutelaReforzada.all fun p => r.vinculantes.any (dentroDe p ·)) &&
  (r.amparables.all fun p => r.vinculantes.any (dentroDe p ·))

/-- Coherencia del art. 53: toda materia a la que se extiende el amparo es de
un artículo vinculante. -/
def Reglas.amparoAdicionalVinculado (r : Reglas) : Bool :=
  r.amparoAdicional.all fun x =>
    match x.ref.precepto with
    | .art m => enPartes r.vinculantes m
    | _ => false

/-- Coherencia del art. 53.1: la reserva de ley y la tutela frente a la ley
recaen sobre derechos que vinculan ("tales derechos y libertades"). -/
def Reglas.garantias531DentroDeVinculante (r : Reglas) : Bool :=
  (r.reservadosALey.all fun p => r.vinculantes.any (dentroDe p ·)) &&
  (r.tuteladosFrenteALaLey.all fun p => r.vinculantes.any (dentroDe p ·))

/-! ## Defensor del Pueblo (art. 54) -/

/-- Art. 54: ¿defiende el Defensor del Pueblo los derechos del artículo `n`? -/
def Reglas.defensorDefiende (r : Reglas) (n : Nat) : Bool := enPartes [r.defensor.ambito] n

/-- Art. 54: ¿puede el Defensor supervisar esta actividad? -/
def Reglas.defensorSupervisa (r : Reglas) (s : Supervisable) : Bool :=
  esta s r.defensor.supervisa

/-- Art. 54: ¿puede esta clase de norma regular la institución? -/
def Reglas.regulaDefensor (r : Reglas) (n : Norma) : Bool := n == r.defensor.regulacion

/-! ## Suspensión (art. 55) -/

/-- Art. 55: ¿alcanza la mención a este apartado, en todo o en parte? Una
mención de artículo entero alcanza a todos sus apartados. -/
def Clausula.cubre (c : Clausula) (ref : Ref) : Bool :=
  decide (ref.precepto = .art c.articulo) && (c.apartado == 0 || c.apartado == ref.apartado)

/-- Art. 55: ¿alcanza la mención al apartado entero, y no solo a algunas
letras? -/
def Clausula.cubreEntero (c : Clausula) (ref : Ref) : Bool := c.cubre ref && c.letras.isEmpty

/-- Art. 55: ¿alcanza la mención a esta letra del apartado? -/
def Clausula.cubreLetra (c : Clausula) (ref : Ref) (l : Letra) : Bool :=
  c.cubre ref && (c.letras.isEmpty || esta l c.letras)

/-- Art. 55: la mención `c` no va más allá que la mención `d`. -/
def Clausula.dentroDe (c d : Clausula) : Bool :=
  d.articulo == c.articulo && (d.apartado == 0 || d.apartado == c.apartado) &&
  (d.letras.isEmpty || (!c.letras.isEmpty && c.letras.all fun l => esta l d.letras))

/-- Art. 55.1: esquema común de las tres preguntas siguientes: el estado
permite suspender, alguna mención de la lista alcanza lo pedido (`alcanza`) y
el apartado no está exceptuado en ese estado. Helper. -/
def Reglas.suspendibleCon (r : Reglas) (alcanza : Clausula → Bool)
    (e : EstadoExcepcional) (ref : Ref) : Bool :=
  esta e r.estadosSuspension && r.suspendibles.any alcanza &&
  !esta ⟨e, ref⟩ r.exceptuados

/-- Art. 55.1: ¿puede suspenderse este apartado, en todo o en parte, cuando
se declara el estado `e`? Es la pregunta del estatuto de un apartado; para
validar lo que una declaración pide está `Reglas.suspensionPedidaValida`. -/
def Reglas.suspendible (r : Reglas) (e : EstadoExcepcional) (ref : Ref) : Bool :=
  r.suspendibleCon (·.cubre ref) e ref

/-- Art. 55.1: ¿puede suspenderse el apartado entero? El art. 20.1 no: solo
sus letras a) y d). -/
def Reglas.suspendibleEntero (r : Reglas) (e : EstadoExcepcional) (ref : Ref) : Bool :=
  r.suspendibleCon (·.cubreEntero ref) e ref

/-- Art. 55.1: ¿puede suspenderse esta letra del apartado? -/
def Reglas.suspendibleLetra (r : Reglas) (e : EstadoExcepcional) (ref : Ref) (l : Letra) :
    Bool :=
  r.suspendibleCon (·.cubreLetra ref l) e ref

/-- Art. 55.1: apartados que pide quien pide `ref`. Un artículo entero
(`apartado = 0`) son todos sus apartados en la tabla; un apartado es él
mismo. -/
def Reglas.apartadosPedidos (r : Reglas) (ref : Ref) : List Ref :=
  if ref.apartado = 0 then
    (r.tabla.filter fun e => decide (e.ref.precepto = ref.precepto)).map (·.ref)
  else [ref]

/-- Art. 55.1: ¿puede suspenderse todo lo que pide `ref`? Cada apartado
pedido ha de ser suspendible entero en ese estado.

INTERPRETACIÓN: pedir un artículo es pedir todos sus apartados, y pedir un
apartado es pedirlo con todas sus letras. Se rechaza dar por buena la
petición porque la lista alcance a una parte de lo pedido: el art. 17 entero
no se suspende en el estado de excepción (el 17.3 está exceptuado) ni el
art. 20.1 entero en ningún estado (solo sus letras a y d). -/
def Reglas.suspensionPedidaValida (r : Reglas) (e : EstadoExcepcional) (ref : Ref) : Bool :=
  !(r.apartadosPedidos ref).isEmpty &&
  (r.apartadosPedidos ref).all (r.suspendibleEntero e)

/-- Art. 55.1: una declaración de estado con lo que suspende: artículos o
apartados enteros (`suspendidos`) y letras sueltas de un apartado
(`letras`). -/
structure Declaracion where
  estado : EstadoExcepcional
  suspendidos : List Ref
  letras : List (Ref × Letra) := []
  deriving Repr

/-- Art. 55.1: ¿suspende la declaración solo lo que el texto permite? Todo
artículo, apartado o letra que pide ha de ser suspendible. -/
def Reglas.declaracionValida (r : Reglas) (d : Declaracion) : Bool :=
  d.suspendidos.all (r.suspensionPedidaValida d.estado) &&
  d.letras.all fun x => r.suspendibleLetra d.estado x.1 x.2

/-- Art. 55.2: ¿puede suspenderse este apartado de forma individual? -/
def Reglas.suspendibleIndividual (r : Reglas) (ref : Ref) : Bool :=
  r.individuales.any (·.cubre ref)

/-- Art. 55.2: una suspensión individual. -/
structure SuspensionIndividual where
  derecho : Ref
  /-- Clase de la norma que prevé la forma y el caso. -/
  norma : Norma
  intervencionJudicial : Bool
  controlParlamentario : Bool
  /-- Se dirige a personas determinadas. -/
  personasDeterminadas : Bool
  /-- Se relaciona con investigaciones sobre bandas armadas o elementos
  terroristas. -/
  investigacionTerrorismo : Bool
  deriving Repr

/-- Art. 55.2: ¿es válida la suspensión individual? -/
def Reglas.suspensionIndividualValida (r : Reglas) (s : SuspensionIndividual) : Bool :=
  r.suspendibleIndividual s.derecho && s.norma == r.normaIndividual &&
  s.personasDeterminadas &&
  (s.intervencionJudicial || !r.individualIntervencionJudicial) &&
  (s.controlParlamentario || !r.individualControlParlamentario) &&
  (s.investigacionTerrorismo || !r.individualSoloTerrorismo)

/-- Art. 55.2, párrafo segundo: ¿produce responsabilidad penal este uso de las
facultades de suspensión individual? El uso injustificado o el abusivo. -/
def Reglas.abusoPunible (r : Reglas) (injustificado abusivo : Bool) : Bool :=
  r.abusoResponsabilidadPenal && (injustificado || abusivo)

/-- Coherencia del art. 55: lo exceptuado en el estado de sitio lo está
también en el de excepción, y el de sitio permite suspender si lo permite el
de excepción. -/
def Reglas.sitioNoMenosQueExcepcion (r : Reglas) : Bool :=
  (!esta .excepcion r.estadosSuspension || esta .sitio r.estadosSuspension) &&
  r.exceptuados.all fun x =>
    !decide (x.estado = .sitio) || esta ⟨.excepcion, x.ref⟩ r.exceptuados

/-- Coherencia del art. 55: toda mención del 55.2 cabe en una del 55.1. -/
def Reglas.individualesDentroDeGenerales (r : Reglas) : Bool :=
  r.individuales.all fun c => r.suspendibles.any (c.dentroDe ·)

/-! ## Estatuto de un apartado -/

/-- El estatuto jurídico completo de un apartado de los arts. 10–52. -/
structure Estatuto where
  entrada : Entrada
  ubicacion : Option Ubicacion
  garantia : Garantia
  /-- Art. 53.2: materias del apartado a las que se extiende el amparo. -/
  amparoPorMateria : List Materia
  /-- Estados del art. 116 en los que el art. 55.1 permite suspenderlo. -/
  suspendibleEn : List EstadoExcepcional
  /-- El art. 55.2 permite suspenderlo de forma individual. -/
  suspensionIndividual : Bool
  /-- El art. 54 lo pone bajo la defensa del Defensor del Pueblo. -/
  defensor : Bool
  deriving Repr

/-- Arts. 10–55: estatuto de un apartado, calculado desde la tabla, la
ubicación y los arts. 53, 54 y 55. -/
def Reglas.estatuto (r : Reglas) (ref : Ref) : Option Estatuto :=
  match r.entrada ref, ref.precepto with
  | some e, .art n => some {
      entrada := e
      ubicacion := ubicacionDe n
      garantia := r.garantia ref
      amparoPorMateria := (r.amparoAdicional.filter fun x => decide (x.ref = ref)).map
        (·.materia)
      suspendibleEn := [EstadoExcepcional.alarma, .excepcion, .sitio].filter
        (r.suspendible · ref)
      suspensionIndividual := r.suspendibleIndividual ref
      defensor := r.defensorDefiende n }
  | _, _ => none

/-! ## Consecuencias: Capítulo primero -/

/-- Un tratado o un acuerdo internacional es canon de interpretación
exactamente cuando España lo ha ratificado y versa sobre las mismas
materias. -/
theorem canon_tratados (i : Instrumento) (h : i.clase = .tratado ∨ i.clase = .acuerdo) :
    vigente.esCanon i = (i.ratificadoPorEspana && i.mismasMaterias) := by
  obtain ⟨c, a, b⟩ := i
  simp only at h
  rcases h with rfl | rfl <;> cases a <;> cases b <;> decide

/-- Un tratado no ratificado por España no es canon de interpretación; uno
ratificado que trata de otra materia, tampoco; un acuerdo internacional
ratificado sobre las mismas materias, sí. -/
theorem canon_casos :
    vigente.esCanon ⟨.tratado, false, true⟩ = false ∧
    vigente.esCanon ⟨.tratado, true, false⟩ = false ∧
    vigente.esCanon ⟨.acuerdo, true, true⟩ = true ∧
    vigente.esCanon ⟨.otro, true, true⟩ = false := by decide

/-- La Declaración Universal es canon por sí misma: el texto la nombra. -/
theorem declaracion_universal_canon (a b : Bool) :
    vigente.esCanon ⟨.declaracionUniversal, a, b⟩ = true := by
  cases a <;> cases b <;> decide

/-- La doble nacionalidad del art. 11.3 se establece por tratado: una ley,
orgánica u ordinaria, no satisface la cláusula. -/
theorem doble_nacionalidad_solo_por_tratado :
    vigente.normaApta (art 11 3) .tratado = true ∧
    vigente.normaApta (art 11 3) .leyOrdinaria = false ∧
    vigente.normaApta (art 11 3) .leyOrganica = false ∧
    vigente.dobleNacionalidadPor .iberoamericano .tratado = true ∧
    vigente.dobleNacionalidadPor .iberoamericano .leyOrdinaria = false ∧
    vigente.dobleNacionalidadPor .ninguno .tratado = false := by decide

/-- "tratado o ley" (arts. 13.2 y 13.3) se agota con una fuente; "los
tratados y la ley" (art. 13.1), no. En las dos fórmulas un tratado y una ley
son, cada uno, fuente apta. -/
theorem tratado_o_ley_frente_a_tratados_y_ley :
    Reserva.tratadoOLey.bastaUnaFuente = true ∧
    Reserva.tratadosYLey.bastaUnaFuente = false ∧
    vigente.reservaDe (art 13 1) = some .tratadosYLey ∧
    vigente.reservaDe (art 13 2) = some .tratadoOLey ∧
    vigente.reservaDe (art 13 3) = some .tratadoOLey ∧
    vigente.normaApta (art 13 1) .tratado = true ∧
    vigente.normaApta (art 13 1) .leyOrdinaria = true := by decide

/-- Ningún español de origen puede ser privado de su nacionalidad, lo prevea
o no la ley. -/
theorem origen_no_privable (previstaEnLey : Bool) :
    vigente.privacionAdmisible true previstaEnLey = false := by
  cases previstaEnLey <;> decide

/-- En un país iberoamericano el español se naturaliza sin perder la
nacionalidad aunque no haya reciprocidad; en un país sin vínculo, nunca por
el art. 11.3. -/
theorem naturalizacion (reciproco : Bool) :
    vigente.conservaAlNaturalizarse .iberoamericano reciproco = true ∧
    vigente.conservaAlNaturalizarse .ninguno reciproco = false := by
  cases reciproco <;> decide

/-- La mayoría de edad se alcanza a los 18 y no a los 17. -/
theorem mayoria_de_edad :
    vigente.mayorDeEdad 18 = true ∧ vigente.mayorDeEdad 17 = false := by decide

/-- La mayoría de edad no se pierde con los años, con cualesquiera reglas. -/
theorem mayorDeEdad_mono (r : Reglas) (a b : Nat) (hab : a ≤ b)
    (h : r.mayorDeEdad a = true) : r.mayorDeEdad b = true := by
  simp [Reglas.mayorDeEdad] at *; omega

/-- Un extranjero no es titular del sufragio fuera de las elecciones
municipales, haya o no reciprocidad, tratado o ley. -/
theorem extranjero_solo_municipales (s : Sufragio) (he : s.espanol = false)
    (hm : s.eleccion ≠ .municipales) : vigente.titularSufragio s = false := by
  obtain ⟨esp, el, pas, rec, prev⟩ := s
  simp only at he hm
  subst he
  cases el <;> simp_all [Reglas.titularSufragio, vigente, esta]

/-- Sin reciprocidad, un extranjero tampoco lo es en las municipales. -/
theorem extranjero_sin_reciprocidad (s : Sufragio) (he : s.espanol = false)
    (hr : s.reciprocidad = false) : vigente.titularSufragio s = false := by
  obtain ⟨esp, el, pas, rec, prev⟩ := s
  simp only at he hr
  subst he hr
  cases el <;> simp [Reglas.titularSufragio, vigente, esta]

/-- Con reciprocidad y tratado o ley, un extranjero puede ser elegido en unas
municipales (reforma de 1992). -/
example : vigente.titularSufragio ⟨false, .municipales, true, true, true⟩ = true := by
  decide

/-- El terrorismo no se beneficia de la exclusión de los delitos políticos: se
extradita en las mismas condiciones que un delito común. -/
theorem terrorismo_extraditable (x : Extradicion) (ht : x.terrorismo = true) :
    vigente.extradicionAdmisible x = (x.enTratadoOLey && x.reciprocidad) := by
  obtain ⟨a, b, c, d⟩ := x
  simp only at ht
  subst ht
  cases a <;> cases b <;> cases c <;> decide

/-- Un delito político que no es terrorismo nunca da lugar a extradición. -/
theorem politico_no_extraditable (x : Extradicion) (hp : x.delitoPolitico = true)
    (ht : x.terrorismo = false) : vigente.extradicionAdmisible x = false := by
  obtain ⟨a, b, c, d⟩ := x
  simp only at hp ht
  subst hp ht
  cases a <;> cases b <;> decide

/-! ## Consecuencias: Capítulo segundo -/

/-- La cláusula abierta del art. 14 veda la discriminación por cualquier
causa. -/
theorem discriminacion_siempre_vedada (c : Causa) :
    vigente.discriminacionVedada c = true := by cases c <;> decide

/-- La pena de muerte solo cabe por ley penal militar y en tiempo de guerra. -/
theorem pena_de_muerte (ley guerra : Bool) :
    vigente.penaDeMuerteAdmisible ley guerra = (ley && guerra) := by
  cases ley <;> cases guerra <;> decide

/-- Con cualesquiera reglas, una detención que está en plazo no ha durado más
que el plazo máximo, medido en horas, esté o no resuelta. -/
theorem detencion_cota (r : Reglas) (d : Detencion) (h : r.detencionEnPlazo d = true) :
    ∃ m, horasDe r.plazoDetencion = some m ∧ d.duracion ≤ m := by
  unfold Reglas.detencionEnPlazo at h
  cases hm : horasDe r.plazoDetencion with
  | none => simp [hm] at h
  | some m =>
    simp [hm] at h
    exact ⟨m, rfl, h.2⟩

/-- Toda detención que dura 73 horas o más es ilegal y procede el «habeas
corpus», aunque ya esté resuelta. -/
theorem habeas_corpus_a_las_73 (d : Detencion) (hh : d.duracion ≥ 73) :
    vigente.procedeHabeasCorpus d = true := by
  have : vigente.detencionEnPlazo d = false := by
    cases hp : vigente.detencionEnPlazo d with
    | false => rfl
    | true =>
      obtain ⟨m, hm, hle⟩ := detencion_cota vigente d hp
      have h72 : horasDe vigente.plazoDetencion = some 72 := rfl
      rw [h72] at hm
      injection hm with hm
      omega
  have hc : vigente.habeasCorpus = true := rfl
  simp [Reglas.procedeHabeasCorpus, Reglas.detencionLicita, this, hc]

/-- El caso que antes pasaba por lícito: una detención resuelta a las 73
horas es ilegal; resuelta a las 70, con base legal y derechos respetados, es
lícita. -/
example :
    vigente.detencionLicita ⟨true, true, 100, true, some 73,
      [.informacion, .noDeclarar, .asistenciaAbogado]⟩ = false ∧
    vigente.detencionLicita ⟨true, true, 100, true, some 70,
      [.informacion, .noDeclarar, .asistenciaAbogado]⟩ = true := by decide

/-- El plazo se compara con su unidad: con un plazo enmendado a tres días,
una detención de 48 horas está en plazo y una de 73 no. -/
example :
    ({ vigente with plazoDetencion := dias 3 }).detencionEnPlazo
      ⟨true, true, 48, true, none, []⟩ = true ∧
    ({ vigente with plazoDetencion := dias 3 }).detencionEnPlazo
      ⟨true, true, 73, true, none, []⟩ = false ∧
    vigente.detencionEnPlazo ⟨true, true, 48, true, none, []⟩ = true := by decide

/-- La detención que dura más de lo estrictamente necesario para las
averiguaciones no es lícita, aunque no llegue a las 72 horas. -/
theorem detencion_sin_averiguaciones (d : Detencion)
    (ha : d.averiguacionesPendientes = false) : vigente.detencionLicita d = false := by
  simp [Reglas.detencionLicita, Reglas.detencionEnPlazo, ha]

/-- Art. 17.1: la detención fuera de los casos o de la forma previstos en la
ley es ilegal por breve que sea; procede el «habeas corpus» y produce la
inmediata puesta a disposición judicial. -/
theorem detencion_sin_base_legal (d : Detencion)
    (h : d.casoLegal = false ∨ d.formaLegal = false) :
    vigente.detencionLicita d = false ∧ vigente.procedeHabeasCorpus d = true ∧
    vigente.efectoDelHabeasCorpus d = some .inmediataPuestaADisposicionJudicial := by
  have hb : vigente.detencionConBaseLegal d = false := by
    rcases h with h | h <;> simp [Reglas.detencionConBaseLegal, h, vigente]
  have hc : vigente.habeasCorpus = true := rfl
  have he : vigente.efectoHabeasCorpus = .inmediataPuestaADisposicionJudicial := rfl
  simp [Reglas.efectoDelHabeasCorpus, Reglas.procedeHabeasCorpus, Reglas.detencionLicita,
    hb, hc, he]

/-- Frente a una detención lícita el «habeas corpus» no produce nada. -/
example :
    vigente.efectoDelHabeasCorpus ⟨true, true, 10, true, none,
      [.informacion, .noDeclarar, .asistenciaAbogado]⟩ = none := by decide

/-- Estar en plazo se conserva hacia atrás: una detención que duró menos, con
la misma necesidad de averiguaciones, también lo está, con cualesquiera
reglas. -/
theorem detencionEnPlazo_mono (r : Reglas) (d d' : Detencion)
    (ha : d'.averiguacionesPendientes = d.averiguacionesPendientes)
    (hle : d'.duracion ≤ d.duracion) (h : r.detencionEnPlazo d = true) :
    r.detencionEnPlazo d' = true := by
  unfold Reglas.detencionEnPlazo at *
  rw [ha]
  cases hm : horasDe r.plazoDetencion with
  | none => simp [hm] at h
  | some m =>
    simp [hm] at h ⊢
    exact ⟨h.1, by omega⟩

/-- Sin plazo máximo fijado por ley, la prisión provisional no es conforme. -/
theorem prision_provisional_sin_plazo (t : Nat) :
    vigente.prisionProvisionalConforme none t = false := rfl

/-- El flagrante delito permite entrar en un domicilio pero no intervenir las
comunicaciones ni secuestrar una publicación. -/
theorem flagrante_delito :
    vigente.entradaLicita [.flagranteDelito] = true ∧
    vigente.interceptacionLicita [.flagranteDelito] = false ∧
    vigente.secuestroLicito [.flagranteDelito] = false := by decide

/-- Sin habilitación no hay entrada, intervención ni secuestro, con
cualesquiera reglas. -/
theorem sin_habilitacion (r : Reglas) :
    r.entradaLicita [] = false ∧ r.interceptacionLicita [] = false ∧
    r.secuestroLicito [] = false := ⟨rfl, rfl, rfl⟩

/-- Añadir habilitaciones no vuelve ilícita una entrada, con cualesquiera
reglas. -/
theorem entradaLicita_mono (r : Reglas) (a b : List Habilitacion)
    (h : r.entradaLicita a = true) : r.entradaLicita (a ++ b) = true := by
  simp only [Reglas.entradaLicita, List.any_append, Bool.or_eq_true] at *
  exact .inl h

/-- Un motivo político o ideológico nunca justifica limitar la entrada y
salida, lo prevea o no la ley. -/
theorem sin_limite_politico (ley : Bool) :
    vigente.limiteEntradaSalidaValido ley .politico = false ∧
    vigente.limiteEntradaSalidaValido ley .ideologico = false := by
  cases ley <;> decide

/-- Una reunión pacífica y sin armas en lugar cerrado es regular sin
comunicación ni autorización, y no puede prohibirse por el art. 21.2,
concurra lo que concurra. -/
theorem reunion_cerrada (concurren : List RequisitoProhibicion) :
    vigente.reunionRegular ⟨true, true, false, false, false⟩ = true ∧
    vigente.reunionProhibible ⟨true, true, false, false, false⟩ concurren = false := by
  constructor
  · decide
  · simp [Reglas.reunionProhibible]

/-- Una manifestación no comunicada no es regular. -/
example : vigente.reunionRegular ⟨true, true, true, false, false⟩ = false := by decide

/-- Si falta alguno de los requisitos que las reglas piden, la reunión no
puede prohibirse, con cualesquiera reglas. -/
theorem sin_requisito_no_se_prohibe (r : Reglas) (x : Reunion) (q : RequisitoProhibicion)
    (concurren : List RequisitoProhibicion) (hq : q ∈ r.requisitosProhibicionReunion)
    (hn : q ∉ concurren) : r.reunionProhibible x concurren = false := by
  cases hp : r.reunionProhibible x concurren with
  | false => rfl
  | true =>
    simp only [Reglas.reunionProhibible, Bool.and_eq_true, List.all_eq_true] at hp
    exact absurd ((esta_iff _ _).mp (hp.2 q hq)) hn

/-- Una manifestación solo puede prohibirse si concurren los tres requisitos:
la alteración del orden público sin peligro para personas o bienes no
basta. -/
theorem prohibicion_de_manifestacion :
    vigente.reunionProhibible ⟨true, true, true, true, false⟩
      [.razonesFundadas, .alteracionOrdenPublico] = false ∧
    vigente.reunionProhibible ⟨true, true, true, true, false⟩
      [.razonesFundadas, .alteracionOrdenPublico, .peligroPersonasOBienes] = true := by
  decide

/-- Los requisitos de la prohibición se leen de las reglas: una enmienda que
los suprimiera permitiría prohibir sin razón alguna. -/
example :
    ({ vigente with requisitosProhibicionReunion := [] }).reunionProhibible
      ⟨true, true, true, true, false⟩ [] = true ∧
    vigente.reunionProhibible ⟨true, true, true, true, false⟩ [] = false := by decide

/-- Las asociaciones secretas y las paramilitares no son admisibles. -/
theorem asociaciones_vedadas :
    vigente.asociacionAdmisible [.secreta] = false ∧
    vigente.asociacionAdmisible [.paramilitar] = false ∧
    vigente.asociacionAdmisible [] = true := by decide

/-- La asociación no inscrita está constituida, porque el registro solo da
publicidad, pero no ha cumplido el deber de inscribirse. -/
theorem asociacion_sin_inscribir :
    vigente.asociacionConstituida false = true ∧
    vigente.cumpleDeberDeInscripcion false = false ∧
    vigente.cumpleDeberDeInscripcion true = true := by decide

/-- Solo el parentesco y el secreto profesional dispensan de declarar, y solo
en los casos que la ley regule. -/
theorem dispensa_de_declarar :
    vigente.dispensadoDeDeclarar .parentesco true = true ∧
    vigente.dispensadoDeDeclarar .secretoProfesional true = true ∧
    vigente.dispensadoDeDeclarar .otra true = false ∧
    vigente.dispensadoDeDeclarar .parentesco false = false := by decide

/-- La ley de los medios públicos que no organiza su control parlamentario, o
que no garantiza el acceso de los grupos significativos, no cumple el
art. 20.3. -/
theorem ley_de_medios_publicos :
    vigente.leyMediosConforme [.organizacion, .accesoGruposSignificativos,
      .pluralismoSocial, .pluralismoLinguistico] = false ∧
    vigente.leyMediosConforme [.organizacion, .controlParlamentario,
      .pluralismoSocial, .pluralismoLinguistico] = false ∧
    vigente.leyMediosConforme [.organizacion, .controlParlamentario,
      .accesoGruposSignificativos, .pluralismoSocial, .pluralismoLinguistico] = true := by
  decide

/-- Una asociación solo se disuelve por resolución judicial motivada. -/
theorem disolucion_judicial_motivada (x : Disolucion) :
    vigente.disolucionValida x = (x.judicial && x.motivada) := by
  obtain ⟨a, b⟩ := x
  cases a <;> cases b <;> decide

/-- La remisión del art. 34.2 no alcanza al art. 22.5: una fundación secreta
no queda prohibida por él, aunque sí una de fines delictivos; y su disolución
exige la misma resolución judicial motivada. -/
theorem fundaciones :
    vigente.fundacionAdmisible [.secreta] = true ∧
    vigente.fundacionAdmisible [.finesDelictivos] = false ∧
    vigente.disolucionFundacionValida ⟨false, true⟩ = false := by decide

/-- La Administración civil no puede imponer privación de libertad; el
art. 25.3 no dice lo mismo de la militar. -/
theorem privacion_de_libertad_administrativa :
    vigente.sancionAdmisible ⟨true, .administracionCivil, true, false⟩ = false ∧
    vigente.sancionAdmisible ⟨true, .administracionMilitar, true, false⟩ = true := by
  decide

/-- Ninguna sanción por un hecho no tipificado cuando se produjo, la imponga
quien la imponga. -/
theorem irretroactividad (s : Sancion) (h : s.tipificadaAlProducirse = false) :
    vigente.sancionAdmisible s = false := by
  simp [Reglas.sancionAdmisible, h, vigente]

/-- Un reglamento no limita los derechos fundamentales del condenado a
prisión; la ley penitenciaria sí. -/
theorem limites_del_penado :
    vigente.limitaAlPenado .reglamento = false ∧
    vigente.limitaAlPenado .leyPenitenciaria = true := by decide

/-- Los Tribunales de Honor se prohíben en la Administración civil y en las
organizaciones profesionales; el art. 26 no los prohíbe en el ámbito
militar. -/
theorem tribunales_de_honor :
    vigente.tribunalDeHonorAdmisible .administracionCivil = false ∧
    vigente.tribunalDeHonorAdmisible .organizacionesProfesionales = false ∧
    vigente.tribunalDeHonorAdmisible .administracionMilitar = true := by decide

/-- La enseñanza básica solo es conforme si es obligatoria y gratuita. -/
theorem ensenanza_basica (o g : Bool) :
    vigente.ensenanzaConforme .basica o g = (o && g) := by
  cases o <;> cases g <;> decide

/-- Una programación de la enseñanza sin participación efectiva de los
sectores afectados no cumple el art. 27.5. -/
theorem programacion_con_participacion :
    vigente.garantiaEducacionConforme [.programacionGeneral, .creacionDeCentros] = false ∧
    vigente.garantiaEducacionConforme [.programacionGeneral,
      .participacionSectoresAfectados, .creacionDeCentros] = true := by decide

/-- Profesores y padres intervienen en todo centro sostenido con fondos
públicos; los alumnos, solo "en su caso"; nadie por el art. 27.7 en un centro
sin fondos públicos. -/
theorem intervencion_en_centros (caso : Bool) :
    vigente.intervieneEnCentro .profesores true caso = true ∧
    vigente.intervieneEnCentro .padres true caso = true ∧
    vigente.intervieneEnCentro .alumnos true caso = caso ∧
    vigente.intervieneEnCentro .padres false caso = false ∧
    vigente.intervieneEnCentro .otros true caso = false := by
  cases caso <;> decide

/-- La inspección sin homologación, o hecha por quien no es poder público, no
cumple el art. 27.8. -/
theorem inspeccion_y_homologacion :
    vigente.controlEducativoConforme [.inspeccion] true = false ∧
    vigente.controlEducativoConforme [.inspeccion, .homologacion] false = false ∧
    vigente.controlEducativoConforme [.inspeccion, .homologacion] true = true := by decide

/-- La ley puede exceptuar la sindicación de las Fuerzas Armadas; para los
funcionarios solo regula peculiaridades; para los demás no hay
habilitación. -/
theorem regimen_sindical :
    vigente.regimenSindical .fuerzasArmadas = .limitableOExceptuable ∧
    vigente.regimenSindical .funcionariosPublicos = .conPeculiaridades ∧
    vigente.regimenSindical .otros = .pleno := by decide

/-- Los militares no pueden ejercer la petición colectiva; los demás sí. -/
theorem peticion_colectiva :
    vigente.peticionAdmisible ⟨true, true, .fuerzasArmadas⟩ = false ∧
    vigente.peticionAdmisible ⟨true, false, .fuerzasArmadas⟩ = true ∧
    vigente.peticionAdmisible ⟨true, true, .otros⟩ = true := by decide

/-- Ningún reglamento, decreto-ley o decreto legislativo satisface una
reserva de este Título. -/
theorem reservas (res : Reserva) :
    res.satisfechaPor .reglamento = false ∧ res.satisfechaPor .decretoLey = false ∧
    res.satisfechaPor .decretoLegislativo = false := by
  cases res <;> decide

/-- La ley orgánica satisface todas las reservas salvo la de tratado del
art. 11.3. -/
theorem reservas_ley_organica (res : Reserva) :
    res.satisfechaPor .leyOrganica = decide (res ≠ .tratado) := by
  cases res <;> decide

/-- Los deberes del art. 30.4 se regulan por ley y solo en los casos de grave
riesgo, catástrofe o calamidad pública. -/
theorem deberes_en_emergencia :
    vigente.deberesRegulables .graveRiesgo .leyOrdinaria = true ∧
    vigente.deberesRegulables .catastrofe .leyOrdinaria = true ∧
    vigente.deberesRegulables .calamidadPublica .leyOrdinaria = true ∧
    vigente.deberesRegulables .otro .leyOrdinaria = false ∧
    vigente.deberesRegulables .catastrofe .reglamento = false := by decide

/-- Legalidad tributaria: un reglamento no establece prestaciones
patrimoniales públicas. -/
theorem legalidad_tributaria :
    vigente.prestacionValida .reglamento = false ∧
    vigente.prestacionValida .leyOrdinaria = true := by decide

/-- Sin indemnización no hay privación válida de bienes, y tampoco por una
causa distinta de la utilidad pública o el interés social, ni por una causa
de esas clases que no esté justificada. -/
theorem expropiacion (p : Privacion) (h : vigente.privacionValida p = true) :
    p.causaJustificada = true ∧ p.indemnizada = true ∧ p.conformeALasLeyes = true ∧
    p.causa ≠ .otra := by
  obtain ⟨c, j, i, l⟩ := p
  cases c <;> cases j <;> cases i <;> cases l <;>
    simp_all [Reglas.privacionValida, vigente, esta]

/-- El caso que antes pasaba por válido: utilidad pública invocada sin
justificación, con indemnización y conforme a las leyes. -/
example :
    vigente.privacionValida ⟨.utilidadPublica, false, true, true⟩ = false ∧
    vigente.privacionValida ⟨.utilidadPublica, true, true, true⟩ = true := by decide

/-- Los convenios colectivos tienen fuerza vinculante, y la ley que garantiza
la negociación sin garantizarla no cumple el art. 37.1. -/
theorem fuerza_vinculante_de_los_convenios :
    vigente.convenioVinculante = true ∧
    vigente.leyNegociacionConforme [.derechoALaNegociacion] = false ∧
    vigente.leyNegociacionConforme
      [.derechoALaNegociacion, .fuerzaVinculanteDeLosConvenios] = true := by decide

/-- Colegios y organizaciones profesionales han de ser democráticos. -/
theorem estructura_democratica :
    vigente.estructuraConforme .colegiosProfesionales false = false ∧
    vigente.estructuraConforme .organizacionesProfesionales false = false := by decide

/-! ## Consecuencias: Capítulo tercero -/

/-- Los padres deben asistencia al hijo de 17 años; al de 18, solo en los
demás casos en que legalmente proceda. -/
theorem asistencia_a_los_hijos :
    vigente.debenAsistencia 17 false = true ∧ vigente.debenAsistencia 18 false = false ∧
    vigente.debenAsistencia 18 true = true := by decide

-- El art. 49 rige en su redacción de 2024: el texto vigente habla de
-- "personas con discapacidad" y ya no de "disminuidos".
#guard (CE78.texto.filter (·.ref.precepto == .art 49)).all fun a =>
  (a.texto.splitOn "personas con discapacidad").length > 1 &&
  (a.texto.splitOn "disminuidos").length == 1

/-- Art. 49.2 en su redacción de 2024: la política que no asegura entornos
universalmente accesibles, o que no fomenta la participación de las
organizaciones, no es conforme; los términos de esa participación los fija la
ley. -/
theorem politicas_de_discapacidad :
    vigente.politica49Conforme ⟨[.autonomiaPersonal, .inclusionSocial], false, true⟩
      = false ∧
    vigente.politica49Conforme ⟨[.autonomiaPersonal, .inclusionSocial], true, false⟩
      = false ∧
    vigente.politica49Conforme ⟨[.autonomiaPersonal], true, true⟩ = false ∧
    vigente.politica49Conforme ⟨[.autonomiaPersonal, .inclusionSocial], true, true⟩
      = true ∧
    vigente.terminosParticipacion49 .leyOrdinaria = true ∧
    vigente.terminosParticipacion49 .reglamento = false := by decide

-- El art. 49.2 vigente nombra los entornos universalmente accesibles y la
-- participación de las organizaciones.
#guard (CE78.texto.filter (·.ref == art 49 2)).all fun a =>
  (a.texto.splitOn "entornos universalmente accesibles").length > 1 &&
  (a.texto.splitOn "participación de sus organizaciones").length > 1

/-- En lo que pueda afectar a consumidores y usuarios hay que oír a sus
organizaciones; en lo demás el art. 51.2 no lo exige. -/
theorem audiencia_de_consumidores (oidas : Bool) :
    vigente.audienciaConsumidoresCumplida true oidas = oidas ∧
    vigente.audienciaConsumidoresCumplida false oidas = true := by
  cases oidas <;> decide

/-- Las pensiones de la tercera edad han de ser adecuadas y actualizarse
periódicamente. -/
theorem pensiones (a p : Bool) : vigente.pensionesConformes a p = (a && p) := by
  cases a <;> cases p <;> decide

/-! ## Consecuencias: art. 53 -/

/-- El art. 14 tiene amparo y procedimiento preferente y sumario aunque no
está en la Sección 1.ª (y por eso el art. 168 no lo protege). -/
theorem art14_amparo :
    (vigente.garantia (art 14)).amparo = true ∧
    (vigente.garantia (art 14)).preferenteYSumario = true ∧
    ubicacionDe 14 = some ⟨1, 2, 0⟩ := by decide

/-- La objeción de conciencia del art. 30.2 tiene amparo pero no procedimiento
preferente y sumario. Las demás materias del apartado (obligaciones
militares, otras causas de exención, prestación social sustitutoria) no
tienen amparo, ni lo tiene el apartado entero, ni el resto del art. 30. -/
theorem objecion_de_conciencia :
    (vigente.garantiaMateria (art 30 2) .objecionDeConciencia).amparo = true ∧
    (vigente.garantiaMateria (art 30 2) .objecionDeConciencia).preferenteYSumario = false ∧
    (vigente.garantiaMateria (art 30 2) .prestacionSocialSustitutoria).amparo = false ∧
    (vigente.garantiaMateria (art 30 2) .obligacionesMilitares).amparo = false ∧
    (vigente.garantiaMateria (art 30 2) .otrasCausasDeExencion).amparo = false ∧
    (vigente.garantia (art 30 2)).amparo = false ∧
    (vigente.garantia (art 30 1)).amparo = false := by decide

/-- La remisión del art. 53.1 es a la letra a) del art. 161.1. -/
theorem remision_tutela :
    vigente.remisionTutela = art 161 1 ∧ vigente.remisionTutelaLetra = .a := by decide

/-- El procedimiento preferente y sumario se sigue ante los Tribunales
ordinarios; el amparo, ante el Tribunal Constitucional y solo "en su caso".
Lo que no tiene tutela reforzada (la propiedad) no tiene ninguno de los
dos. -/
theorem foros_de_tutela :
    vigente.tutelaAnte (art 15) true = [.juecesYTribunales, .tribunalConstitucional] ∧
    vigente.tutelaAnte (art 15) false = [.juecesYTribunales] ∧
    vigente.tutelaAnte (art 33 1) true = [] ∧
    vigente.amparoProcede (vigente.garantiaMateria (art 30 2) .objecionDeConciencia) true
      = true := by decide

/-- Cada garantía del art. 53 tiene su campo: una enmienda que quitara el
amparo dejaría el procedimiento preferente y sumario, y una que quitara la
reserva de ley dejaría la vinculación y la tutela frente a la ley. -/
example :
    ({ vigente with amparables := [] }).garantiaArticulo 15 =
      ⟨true, true, true, true, true, false, false, false⟩ ∧
    ({ vigente with reservadosALey := [] }).garantiaArticulo 15 =
      ⟨true, false, false, true, true, true, false, false⟩ ∧
    ({ vigente with tuteladosFrenteALaLey := [] }).garantiaArticulo 15 =
      ⟨true, true, true, false, true, true, false, false⟩ := by decide

/-- La propiedad (art. 33) vincula a los poderes públicos y tiene reserva de
ley y contenido esencial, pero no amparo. -/
theorem propiedad_sin_amparo :
    vigente.garantiaArticulo 33 =
      ⟨true, true, true, true, false, false, false, false⟩ := by decide

/-- Los arts. 10 a 13 no reciben del art. 53 ninguna garantía. -/
theorem capitulo_primero_sin_garantia :
    (List.range 4).all (fun i => vigente.garantiaArticulo (i + 10) == Garantia.ninguna)
      = true := by decide

/-- Ningún artículo del Capítulo tercero (arts. 39–52) tiene amparo ni
vincula por el art. 53.1; todos son informadores y solo alegables según las
leyes que los desarrollen. -/
theorem capitulo_tercero :
    (List.range 14).all (fun i => vigente.garantiaArticulo (i + 39) ==
      ⟨false, false, false, false, false, false, true, true⟩) = true := by decide

/-- El derecho a la vivienda (art. 47) dice "derecho" pero solo se alega
ante los tribunales si una ley lo desarrolla. -/
theorem vivienda :
    (vigente.entrada (art 47)).map (·.naturaleza) = some .derecho ∧
    vigente.alegable 47 false = false ∧ vigente.alegable 47 true = true := by decide

/-- Los arts. 14 a 29 tienen la garantía máxima. -/
theorem seccion_primera :
    (List.range 16).all (fun i => vigente.garantiaArticulo (i + 14) ==
      ⟨true, true, true, true, true, true, false, false⟩) = true := by decide

/-- Niveles crecientes: con cualesquiera reglas coherentes, todo artículo con
amparo (53.2) vincula a los poderes públicos (53.1). -/
theorem reforzada_vincula (r : Reglas) (n : Nat)
    (h1 : r.reforzadaDentroDeVinculante = true)
    (h : (r.garantiaArticulo n).amparo = true) :
    (r.garantiaArticulo n).vinculaPoderes = true := by
  simp only [Reglas.garantiaArticulo] at h ⊢
  simp only [Reglas.reforzadaDentroDeVinculante, Bool.and_eq_true] at h1
  exact enPartes_mono h1.2 h

/-- Lo mismo para el procedimiento preferente y sumario. -/
theorem preferente_vincula (r : Reglas) (n : Nat)
    (h1 : r.reforzadaDentroDeVinculante = true)
    (h : (r.garantiaArticulo n).preferenteYSumario = true) :
    (r.garantiaArticulo n).vinculaPoderes = true := by
  simp only [Reglas.garantiaArticulo] at h ⊢
  simp only [Reglas.reforzadaDentroDeVinculante, Bool.and_eq_true] at h1
  exact enPartes_mono h1.1 h

/-- Con cualesquiera reglas coherentes, toda materia con amparo es de un
artículo que vincula a los poderes públicos. -/
theorem amparo_vincula (r : Reglas) (n k : Nat) (m : Materia)
    (h1 : r.reforzadaDentroDeVinculante = true)
    (h2 : r.amparoAdicionalVinculado = true)
    (h : (r.garantiaMateria (art n k) m).amparo = true) :
    (r.garantiaMateria (art n k) m).vinculaPoderes = true := by
  simp only [Reglas.garantiaMateria, Reglas.garantia, Bool.or_eq_true] at h ⊢
  rcases h with h | h
  · exact reforzada_vincula r n h1 h
  · have hm := (esta_iff _ _).mp h
    have := List.all_eq_true.mp h2 _ hm
    simpa [Reglas.garantiaArticulo] using this

/-- Con cualesquiera reglas coherentes, la reserva de ley y la tutela frente
a la ley solo recaen sobre artículos que vinculan. -/
theorem reserva_y_tutela_vinculan (r : Reglas) (n : Nat)
    (h1 : r.garantias531DentroDeVinculante = true)
    (h : (r.garantiaArticulo n).reservaDeLey = true ∨
      (r.garantiaArticulo n).tutelaFrenteALaLey = true) :
    (r.garantiaArticulo n).vinculaPoderes = true := by
  simp only [Reglas.garantiaArticulo] at h ⊢
  simp only [Reglas.garantias531DentroDeVinculante, Bool.and_eq_true] at h1
  rcases h with h | h
  · exact enPartes_mono h1.1 h
  · exact enPartes_mono h1.2 h

/-- Con cualesquiera reglas, aquello cuyo ejercicio el art. 53.1 no reserva a
la ley puede regularse sin que ese apartado exija ley. -/
theorem regulacion_libre (r : Reglas) (n : Nat) (norma : Norma) (b : Bool)
    (h : (r.garantiaArticulo n).reservaDeLey = false) :
    r.regulacionValida n norma b = true := by
  simp only [Reglas.garantiaArticulo] at h
  simp [Reglas.regulacionValida, Reglas.garantiaArticulo, h]

/-- Un reglamento no regula el ejercicio de la libertad de empresa (art. 38),
ni una ley que no respete su contenido esencial. -/
theorem regulacion_art38 :
    vigente.regulacionValida 38 .reglamento true = false ∧
    vigente.regulacionValida 38 .leyOrdinaria false = false ∧
    vigente.regulacionValida 38 .leyOrdinaria true = true := by decide

/-! ## Consecuencias: art. 54 -/

/-- El Defensor del Pueblo es comisionado de las Cortes, lo designan ellas y
a ellas da cuenta; lo regula una ley orgánica y no una ordinaria. -/
theorem defensor_y_cortes :
    vigente.defensor.comisionadoDe = .cortesGenerales ∧
    vigente.defensor.designadoPor = .cortesGenerales ∧
    vigente.defensor.daCuentaA = .cortesGenerales ∧
    vigente.regulaDefensor .leyOrganica = true ∧
    vigente.regulaDefensor .leyOrdinaria = false := by decide

/-- El Defensor supervisa la Administración; el art. 54 no le da la
supervisión de las Cortes ni del Poder Judicial. -/
theorem defensor_supervision :
    vigente.defensorSupervisa .administracion = true ∧
    vigente.defensorSupervisa .cortesGenerales = false ∧
    vigente.defensorSupervisa .poderJudicial = false := by decide

/-- El Defensor defiende también lo que no tiene amparo: el art. 47 y el
art. 10. -/
theorem defensor_mas_alla_del_amparo :
    vigente.defensorDefiende 47 = true ∧ (vigente.garantia (art 47)).amparo = false ∧
    vigente.defensorDefiende 10 = true := by decide

/-- Con cualesquiera reglas, si las partes vinculantes están dentro del
ámbito del Defensor, todo artículo que vincula está bajo su defensa. -/
theorem defensor_cubre_vinculantes (r : Reglas) (n : Nat)
    (h1 : r.vinculantes.all (fun p => [r.defensor.ambito].any (dentroDe p ·)) = true)
    (h : (r.garantiaArticulo n).vinculaPoderes = true) : r.defensorDefiende n = true := by
  simp only [Reglas.garantiaArticulo] at h
  exact enPartes_mono h1 h

/-! ## Consecuencias: art. 55 -/

/-- Nada es suspendible en el estado de alarma, ni en todo ni en parte. -/
theorem nada_en_alarma (alcanza : Clausula → Bool) (ref : Ref) :
    vigente.suspendibleCon alcanza .alarma ref = false := by
  simp [Reglas.suspendibleCon, vigente, esta]

/-- Nada es suspendible en el estado de alarma. -/
theorem nada_suspendible_en_alarma (ref : Ref) :
    vigente.suspendible .alarma ref = false := nada_en_alarma _ ref

/-- Ninguna declaración de alarma que suspenda algún derecho es válida. -/
theorem alarma_no_suspende (ref : Ref) (rs : List Ref) (ls : List (Ref × Letra)) :
    vigente.declaracionValida ⟨.alarma, ref :: rs, ls⟩ = false := by
  have : vigente.suspensionPedidaValida .alarma ref = false := by
    unfold Reglas.suspensionPedidaValida
    cases vigente.apartadosPedidos ref with
    | nil => simp
    | cons a l => simp [Reglas.suspendibleEntero, nada_en_alarma]
  simp [Reglas.declaracionValida, this]

/-- Tampoco la que suspenda una letra. -/
theorem alarma_no_suspende_letras (x : Ref × Letra) (rs : List Ref)
    (ls : List (Ref × Letra)) :
    vigente.declaracionValida ⟨.alarma, rs, x :: ls⟩ = false := by
  simp [Reglas.declaracionValida, Reglas.suspendibleLetra, nada_en_alarma]

/-- Con cualesquiera reglas coherentes, lo suspendible en excepción lo es en
sitio, sea cual sea el alcance que se pregunta (todo, parte o letra). -/
theorem suspendibleCon_sitio_of_excepcion (r : Reglas) (alcanza : Clausula → Bool)
    (ref : Ref) (hc : r.sitioNoMenosQueExcepcion = true)
    (h : r.suspendibleCon alcanza .excepcion ref = true) :
    r.suspendibleCon alcanza .sitio ref = true := by
  simp only [Reglas.sitioNoMenosQueExcepcion, Reglas.suspendibleCon, Bool.and_eq_true,
    Bool.or_eq_true, Bool.not_eq_true', List.all_eq_true] at *
  obtain ⟨⟨he, hs⟩, hx⟩ := h
  obtain ⟨hc1, hc2⟩ := hc
  refine ⟨⟨?_, hs⟩, ?_⟩
  · rcases hc1 with hc1 | hc1
    · simp [he] at hc1
    · exact hc1
  · cases hsit : esta (⟨.sitio, ref⟩ : Salvedad) r.exceptuados with
    | false => rfl
    | true =>
      have hm := (esta_iff _ _).mp hsit
      have := hc2 _ hm
      simp [hx] at this

/-- Con cualesquiera reglas coherentes, lo suspendible en excepción lo es en
sitio. -/
theorem suspendible_sitio_of_excepcion (r : Reglas) (ref : Ref)
    (hc : r.sitioNoMenosQueExcepcion = true)
    (h : r.suspendible .excepcion ref = true) : r.suspendible .sitio ref = true :=
  suspendibleCon_sitio_of_excepcion r _ ref hc h

/-- Una declaración de excepción válida lo sigue siendo como declaración de
sitio, con cualesquiera reglas coherentes. -/
theorem declaracion_sitio_of_excepcion (r : Reglas) (rs : List Ref)
    (ls : List (Ref × Letra)) (hc : r.sitioNoMenosQueExcepcion = true)
    (h : r.declaracionValida ⟨.excepcion, rs, ls⟩ = true) :
    r.declaracionValida ⟨.sitio, rs, ls⟩ = true := by
  simp only [Reglas.declaracionValida, Reglas.suspensionPedidaValida, Bool.and_eq_true,
    List.all_eq_true] at *
  refine ⟨fun x hx => ⟨(h.1 x hx).1, fun y hy => ?_⟩, fun x hx => ?_⟩
  · exact suspendibleCon_sitio_of_excepcion r _ y hc ((h.1 x hx).2 y hy)
  · exact suspendibleCon_sitio_of_excepcion r _ x.1 hc (h.2 x hx)

/-- Los casos que antes pasaban por válidos: una declaración que pide el
art. 20.1 entero no lo es en ningún estado (solo se suspenden sus letras a y
d), ni la de excepción que pide el art. 17 entero (el 17.3 está exceptuado);
la de sitio sí puede pedir el art. 17 entero. -/
theorem declaracion_exige_todo_lo_pedido :
    vigente.declaracionValida ⟨.excepcion, [art 20 1], []⟩ = false ∧
    vigente.declaracionValida ⟨.sitio, [art 20 1], []⟩ = false ∧
    vigente.declaracionValida ⟨.sitio, [art 20], []⟩ = false ∧
    vigente.declaracionValida ⟨.excepcion, [art 17], []⟩ = false ∧
    vigente.declaracionValida ⟨.sitio, [art 17], []⟩ = true ∧
    vigente.declaracionValida ⟨.sitio, [art 18], []⟩ = false := by decide

/-- Una declaración de excepción ajustada al art. 55.1: el art. 17 sin su
apartado 3, los arts. 19 y 21 enteros y las letras a) y d) del 20.1. La letra
b) no puede pedirse, ni un artículo que la lista no cita, ni uno que no es
del Título. -/
theorem declaracion_ajustada :
    vigente.declaracionValida ⟨.excepcion,
      [art 17 1, art 17 2, art 17 4, art 18 2, art 18 3, art 19, art 20 5, art 21,
        art 28 2, art 37 2],
      [(art 20 1, .a), (art 20 1, .d)]⟩ = true ∧
    vigente.declaracionValida ⟨.sitio, [], [(art 20 1, .b)]⟩ = false ∧
    vigente.declaracionValida ⟨.sitio, [art 15], []⟩ = false ∧
    vigente.declaracionValida ⟨.sitio, [art 99], []⟩ = false := by decide

/-- La salvedad del art. 17.3: no se suspende en excepción y sí en sitio. El
recíproco de `suspendible_sitio_of_excepcion` es falso. -/
theorem salvedad_17_3 :
    vigente.suspendible .excepcion (art 17 3) = false ∧
    vigente.suspendible .sitio (art 17 3) = true := by decide

/-- La lista del art. 55.1, apartado por apartado: lo que cita es
suspendible en sitio. -/
theorem lista_55_1 :
    [art 17 1, art 17 2, art 17 3, art 17 4, art 18 2, art 18 3, art 19, art 20 1,
      art 20 5, art 21 1, art 21 2, art 28 2, art 37 2].all
      (vigente.suspendible .sitio) = true := by decide

/-- Lo que el art. 55.1 no cita no es suspendible: la vida, la libertad
ideológica, el honor, la censura previa, la asociación, la tutela judicial,
la legalidad penal, la educación, la sindicación. -/
theorem fuera_de_la_lista :
    [art 14, art 15, art 16 1, art 18 1, art 18 4, art 20 2, art 20 3, art 20 4,
      art 22 1, art 23 1, art 24 1, art 24 2, art 25 1, art 27 1, art 28 1, art 29 1,
      art 33 1, art 37 1].all (fun x => !vigente.suspendible .sitio x) = true := by
  decide

/-- Del art. 20.1 solo se suspenden las letras a) y d): la creación
literaria, artística, científica y técnica y la libertad de cátedra no. -/
theorem letras_del_20_1 (e : EstadoExcepcional) :
    vigente.suspendibleLetra e (art 20 1) .b = false ∧
    vigente.suspendibleLetra e (art 20 1) .c = false ∧
    vigente.suspendibleEntero e (art 20 1) = false ∧
    vigente.suspendibleLetra .sitio (art 20 1) .a = true ∧
    vigente.suspendibleLetra .sitio (art 20 1) .d = true := by
  cases e <;> decide

/-- Todo lo que el art. 55.2 permite suspender individualmente puede
suspenderse también en el estado de excepción. -/
theorem individual_en_excepcion (ref : Ref)
    (h : vigente.suspendibleIndividual ref = true) :
    vigente.suspendible .excepcion ref = true := by
  obtain ⟨p, a⟩ := ref
  simp [Reglas.suspendibleIndividual, vigente, Clausula.cubre] at h
  rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> decide

/-- La suspensión individual exige ley orgánica, intervención judicial,
control parlamentario, personas determinadas e investigación de terrorismo. -/
theorem suspension_individual (s : SuspensionIndividual)
    (h : vigente.suspensionIndividualValida s = true) :
    s.norma = .leyOrganica ∧ s.intervencionJudicial = true ∧
    s.controlParlamentario = true ∧ s.personasDeterminadas = true ∧
    s.investigacionTerrorismo = true := by
  simp [Reglas.suspensionIndividualValida, vigente] at h
  simp [h]

/-- El uso injustificado y el uso abusivo de la suspensión individual
producen, cada uno, responsabilidad penal; el uso justificado y no abusivo,
no. -/
theorem abuso_de_la_suspension_individual (i a : Bool) :
    vigente.abusoPunible i a = (i || a) := by
  cases i <;> cases a <;> decide

/-- La asistencia de abogado (art. 17.3) y el «habeas corpus» (art. 17.4) no
pueden suspenderse individualmente. -/
theorem individual_no_alcanza :
    vigente.suspendibleIndividual (art 17 3) = false ∧
    vigente.suspendibleIndividual (art 17 4) = false ∧
    vigente.suspendibleIndividual (art 17 2) = true := by decide

/-- Estatuto completo del art. 18.2: Sección 1.ª, garantía máxima, suspendible
en excepción y sitio y de forma individual. -/
example :
    (vigente.estatuto (art 18 2)).map
      (fun s => (s.ubicacion, s.garantia.amparo, s.suspendibleEn, s.suspensionIndividual,
        s.defensor)) =
    some (some ⟨1, 2, 1⟩, true, [.excepcion, .sitio], true, true) := by decide

/-! ## Invariantes -/

/-- Artículos del Título I, para los invariantes que los recorren. -/
def articulosTitulo : List Nat := (List.range 46).map (· + 10)

/-- Propiedades del Título I que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "amparo_dentro_de_vinculacion"
    descripcion := "Toda parte con tutela reforzada (53.2) vincula a los poderes \
      públicos (53.1)."
    articulos := [art 53 1, art 53 2]
    vale := fun r => r.reforzadaDentroDeVinculante && r.amparoAdicionalVinculado },
  { nombre := "reserva_y_tutela_dentro_de_vinculacion"
    descripcion := "La reserva de ley y la tutela frente a la ley (53.1) recaen \
      sobre derechos que vinculan a los poderes públicos."
    articulos := [art 53 1]
    vale := fun r => r.garantias531DentroDeVinculante },
  { nombre := "amparo_con_via_ordinaria"
    descripcion := "Todo artículo con recurso de amparo por su ubicación tiene \
      también el procedimiento preferente y sumario ante los Tribunales ordinarios."
    articulos := [art 53 2]
    vale := fun r => decide (r.foroPreferente = .juecesYTribunales) &&
      articulosTitulo.all fun n =>
        let g := r.garantiaArticulo n
        !g.amparo || g.preferenteYSumario },
  { nombre := "rectores_sin_amparo"
    descripcion := "Ningún artículo es a la vez principio rector (53.3) y derecho \
      vinculante o con amparo (53.1, 53.2)."
    articulos := [art 53 1, art 53 2, art 53 3]
    vale := fun r => articulosTitulo.all fun n =>
      let g := r.garantiaArticulo n
      !(g.informador && (g.vinculaPoderes || g.amparo)) },
  { nombre := "art14_con_amparo"
    descripcion := "El art. 14 tiene recurso de amparo."
    articulos := [art 53 2, art 14]
    vale := fun r => (r.garantia (art 14)).amparo },
  { nombre := "vinculantes_con_reserva_de_ley"
    descripcion := "El ejercicio de los derechos vinculantes se reserva a la ley, \
      con respeto del contenido esencial; un reglamento no basta."
    articulos := [art 53 1]
    vale := fun r => r.contenidoEsencial && !r.reservaEjercicio.satisfechaPor .reglamento },
  { nombre := "amparo_ante_el_tribunal_constitucional"
    descripcion := "El recurso de amparo se sigue ante el Tribunal Constitucional."
    articulos := [art 53 2, art 161 1]
    vale := fun r => decide (r.organoAmparo = .tribunalConstitucional) },
  { nombre := "defensor_comisionado_de_quien_lo_designa"
    descripcion := "El Defensor del Pueblo da cuenta al órgano que lo designa y del \
      que es comisionado, y lo regula una ley orgánica."
    articulos := [art 54]
    vale := fun r => decide (r.defensor.comisionadoDe = r.defensor.designadoPor) &&
      decide (r.defensor.daCuentaA = r.defensor.comisionadoDe) &&
      decide (r.defensor.regulacion = .leyOrganica) },
  { nombre := "defensor_cubre_derechos_vinculantes"
    descripcion := "El ámbito del Defensor del Pueblo comprende todos los derechos \
      que vinculan a los poderes públicos."
    articulos := [art 54, art 53 1]
    vale := fun r => r.vinculantes.all fun p => [r.defensor.ambito].any (dentroDe p ·) },
  { nombre := "alarma_no_suspende"
    descripcion := "El estado de alarma no permite suspender derechos."
    articulos := [art 55 1, art 116]
    vale := fun r => !esta .alarma r.estadosSuspension },
  { nombre := "sitio_no_menos_que_excepcion"
    descripcion := "Lo suspendible en el estado de excepción lo es en el de sitio."
    articulos := [art 55 1]
    vale := fun r => r.sitioNoMenosQueExcepcion },
  { nombre := "suspendibles_vinculantes"
    descripcion := "Todo derecho suspendible por el art. 55.1 es del Capítulo \
      segundo: de los que vinculan a los poderes públicos."
    articulos := [art 55 1, art 53 1]
    vale := fun r => r.suspendibles.all fun c => enPartes r.vinculantes c.articulo },
  { nombre := "individuales_dentro_de_generales"
    descripcion := "La lista del art. 55.2 es subconjunto de la del art. 55.1."
    articulos := [art 55 1, art 55 2]
    vale := fun r => r.individualesDentroDeGenerales },
  { nombre := "salvedades_efectivas"
    descripcion := "Cada salvedad del art. 55.1 exceptúa algo que la lista cita, en \
      un estado que permite suspender."
    articulos := [art 55 1]
    vale := fun r => r.exceptuados.all fun x =>
      esta x.estado r.estadosSuspension && r.suspendibles.any (·.cubre x.ref) },
  { nombre := "suspension_individual_con_garantias"
    descripcion := "La suspensión individual exige ley orgánica, intervención \
      judicial y control parlamentario, y su abuso es delito."
    articulos := [art 55 2]
    vale := fun r => decide (r.normaIndividual = .leyOrganica) &&
      r.individualIntervencionJudicial && r.individualControlParlamentario &&
      r.abusoPunible true false && r.abusoPunible false true },
  { nombre := "detencion_con_plazo_en_horas"
    descripcion := "La detención preventiva tiene un plazo máximo positivo, en horas."
    articulos := [art 17 2]
    vale := fun r => decide (r.plazoDetencion.unidad = .horas) &&
      decide (r.plazoDetencion.cantidad > 0) },
  { nombre := "habeas_corpus_frente_a_la_detencion_ilegal"
    descripcion := "Superado el plazo de detención procede el «habeas corpus», \
      esté o no resuelta la detención, y también frente a la detención sin base legal."
    articulos := [art 17 1, art 17 2, art 17 4]
    vale := fun r =>
      let h := (horasDe r.plazoDetencion).getD 0 + 1
      r.procedeHabeasCorpus ⟨true, true, h, true, none, r.derechosDetenido⟩ &&
      r.procedeHabeasCorpus ⟨true, true, h, true, some h, r.derechosDetenido⟩ &&
      r.procedeHabeasCorpus ⟨false, true, 0, true, none, r.derechosDetenido⟩ },
  { nombre := "secreto_y_secuestro_solo_por_juez"
    descripcion := "Solo la resolución judicial permite intervenir comunicaciones y \
      secuestrar publicaciones, y siempre permite entrar en un domicilio."
    articulos := [art 18 2, art 18 3, art 20 5]
    vale := fun r => decide (r.habilitanInterceptacion = [.resolucionJudicial]) &&
      decide (r.habilitanSecuestro = [.resolucionJudicial]) &&
      r.entradaLicita [.resolucionJudicial] },
  { nombre := "declaracion_no_suspende_mas_de_lo_citado"
    descripcion := "Pedir entero un artículo que la lista del 55.1 solo cita en \
      parte, o un apartado exceptuado en ese estado, invalida la declaración."
    articulos := [art 55 1]
    vale := fun r =>
      (r.suspendibles.all fun c =>
        c.letras.isEmpty || c.apartado == 0 ||
        !r.declaracionValida ⟨.sitio, [art c.articulo c.apartado], []⟩) &&
      r.exceptuados.all fun x =>
        !r.declaracionValida ⟨x.estado, [⟨x.ref.precepto, 0⟩], []⟩ },
  { nombre := "militares_mismo_colectivo"
    descripcion := "Los colectivos con sindicación limitable (28.1) son los que solo \
      pueden pedir individualmente (29.2)."
    articulos := [art 28 1, art 29 2]
    vale := fun r => decide (r.sindicacionLimitable = r.peticionSoloIndividual) },
  { nombre := "fundaciones_remiten_al_22"
    descripcion := "La remisión del art. 34.2 cita apartados del art. 22 que la \
      tabla contiene."
    articulos := [art 34 2, art 22]
    vale := fun r => r.remisionFundaciones.all fun x =>
      decide (x.precepto = .art 22) && (r.entrada x).isSome },
  { nombre := "sufragio_reservado_y_tabla"
    descripcion := "Los artículos que el art. 13.2 reserva a los españoles tienen en \
      la tabla por titular a los ciudadanos o a los españoles."
    articulos := [art 13 2, art 23]
    vale := fun r => r.tabla.all fun e =>
      match e.ref.precepto with
      | .art n => !esta n r.reservadosAEspanoles ||
          decide (e.titular = .ciudadanos) || decide (e.titular = .espanoles)
      | _ => true },
  { nombre := "asistencia_hasta_la_mayoria_de_edad"
    descripcion := "El deber de asistencia de los padres (39.3) dura al menos hasta \
      la mayoría de edad (12), que es positiva."
    articulos := [art 12, art 39 3]
    vale := fun r => decide (r.mayoriaDeEdad > 0) &&
      r.debenAsistencia (r.mayoriaDeEdad - 1) false && r.mayorDeEdad r.mayoriaDeEdad },
  { nombre := "pena_de_muerte_abolida_en_paz"
    descripcion := "Fuera del tiempo de guerra no cabe la pena de muerte."
    articulos := [art 15]
    vale := fun r => !r.penaDeMuerteAdmisible true false &&
      !r.penaDeMuerteAdmisible false true },
  { nombre := "tabla_sin_repetidos"
    descripcion := "La tabla de derechos y deberes tiene una sola fila por apartado."
    articulos := []
    vale := fun r => r.tabla.all fun e =>
      (r.tabla.filter fun f => decide (f.ref = e.ref)).length == 1 }
]

/-- El texto vigente cumple todos los invariantes del Título I. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 10 1, .declarativo "Fundamento del orden político, de textura abierta."
    [``Reglas.tabla, ``Reglas.garantia]⟩,
  ⟨art 10 2, .formalizado [``Reglas.canonNombrado, ``Reglas.canonInternacional,
    ``Reglas.canonExigeRatificacion, ``Reglas.canonExigeMismasMaterias,
    ``Reglas.esCanon]⟩,
  ⟨art 11 1, .formalizado [``Reglas.privacionAdmisible, ``Reglas.reservaDe]⟩,
  ⟨art 11 2, .formalizado [``Reglas.espanolDeOrigenPrivable, ``Reglas.privacionAdmisible]⟩,
  ⟨art 11 3, .formalizado [``Reglas.cabeTratadoDobleNacionalidad,
    ``Reglas.dobleNacionalidadPor, ``Reglas.conservaAlNaturalizarse]⟩,
  ⟨art 12, .formalizado [``Reglas.mayoriaDeEdad, ``Reglas.mayorDeEdad]⟩,
  ⟨art 13 1, .declarativo "Remite el alcance de las libertades de los extranjeros a \
    los tratados y la ley." [``Reglas.titular, ``Reglas.reservaDe,
    ``Reserva.bastaUnaFuente]⟩,
  ⟨art 13 2, .formalizado [``Reglas.reservadosAEspanoles, ``Reglas.titularSufragio]⟩,
  ⟨art 13 3, .formalizado [``Reglas.extradicionAdmisible]⟩,
  ⟨art 13 4, .declarativo "Mandato al legislador sobre el derecho de asilo."
    [``Reglas.titular, ``Reglas.reservaDe]⟩,
  ⟨art 14, .formalizado [``Reglas.causasVedadas, ``Reglas.discriminacionVedada,
    ``Reglas.garantia]⟩,
  ⟨art 15, .formalizado [``Reglas.prohibido, ``Reglas.penaDeMuerteAdmisible]⟩,
  ⟨art 16 1, .declarativo "Libertad de textura abierta; su límite es el orden \
    público." [``Reglas.titular, ``Reglas.garantia]⟩,
  ⟨art 16 2, .formalizado [``Reglas.prohibido]⟩,
  ⟨art 16 3, .formalizado [``Reglas.prohibido]⟩,
  ⟨art 17 1, .formalizado [``Reglas.privacionLibertadSegunLey,
    ``Reglas.detencionConBaseLegal, ``Reglas.detencionLicita, ``Reglas.titular,
    ``Reglas.suspendible]⟩,
  ⟨art 17 2, .formalizado [``Reglas.plazoDetencion, ``Reglas.detencionEnPlazo,
    ``Reglas.suspendibleIndividual]⟩,
  ⟨art 17 3, .formalizado [``Reglas.derechosDetenido, ``Reglas.derechosRespetados,
    ``Reglas.detencionLicita]⟩,
  ⟨art 17 4, .formalizado [``Reglas.procedeHabeasCorpus, ``Reglas.efectoHabeasCorpus,
    ``Reglas.efectoDelHabeasCorpus, ``Reglas.prisionProvisionalConforme]⟩,
  ⟨art 18 1, .declarativo "Derechos al honor, la intimidad y la propia imagen, de \
    textura abierta." [``Reglas.titular, ``Reglas.garantia]⟩,
  ⟨art 18 2, .formalizado [``Reglas.habilitanEntrada, ``Reglas.entradaLicita]⟩,
  ⟨art 18 3, .formalizado [``Reglas.habilitanInterceptacion,
    ``Reglas.interceptacionLicita]⟩,
  ⟨art 18 4, .declarativo "Mandato al legislador sobre el uso de la informática."
    [``Reglas.titular, ``Reglas.reservaDe]⟩,
  ⟨art 19, .formalizado [``Reglas.motivosVedados, ``Reglas.limiteEntradaSalidaValido,
    ``Reglas.suspendible]⟩,
  ⟨art 20 1, .formalizado [``Reglas.letras20, ``Reglas.suspendibleLetra,
    ``Reglas.garantia]⟩,
  ⟨art 20 2, .formalizado [``Reglas.prohibido]⟩,
  ⟨art 20 3, .formalizado [``Reglas.garantiasMediosPublicos, ``Reglas.leyMediosConforme,
    ``Reglas.reservaDe]⟩,
  ⟨art 20 4, .formalizado [``Reglas.limites20, ``Reglas.esLimite20]⟩,
  ⟨art 20 5, .formalizado [``Reglas.habilitanSecuestro, ``Reglas.secuestroLicito]⟩,
  ⟨art 21 1, .formalizado [``Reglas.reunionAutorizacionPrevia, ``Reglas.reunionRegular]⟩,
  ⟨art 21 2, .formalizado [``Reglas.reunionComunicacionPrevia, ``Reglas.reunionRegular,
    ``Reglas.requisitosProhibicionReunion, ``Reglas.reunionProhibible]⟩,
  ⟨art 22 1, .declarativo "Reconoce el derecho de asociación; sus reglas duras están \
    en los apartados 2 a 5." [``Reglas.titular, ``Reglas.garantia]⟩,
  ⟨art 22 2, .formalizado [``Reglas.asociacionesIlegales, ``Reglas.asociacionAdmisible]⟩,
  ⟨art 22 3, .formalizado [``Reglas.efectoRegistro, ``Reglas.asociacionConstituida,
    ``Reglas.inscripcionObligatoria, ``Reglas.cumpleDeberDeInscripcion]⟩,
  ⟨art 22 4, .formalizado [``Reglas.disolucionValida]⟩,
  ⟨art 22 5, .formalizado [``Reglas.asociacionesProhibidas, ``Reglas.asociacionAdmisible]⟩,
  ⟨art 23 1, .declarativo "Derecho de participación; su titularidad la fija el \
    art. 13.2." [``Reglas.titular, ``Reglas.titularSufragio]⟩,
  ⟨art 23 2, .declarativo "Acceso a funciones y cargos públicos con los requisitos \
    de las leyes." [``Reglas.titular, ``Reglas.reservaDe]⟩,
  ⟨art 24 1, .formalizado [``Reglas.prohibido, ``Reglas.titular]⟩,
  ⟨art 24 2, .formalizado [``Reglas.garantiasProcesales, ``Reglas.procesoConGarantias,
    ``Reglas.dispensasDeDeclarar, ``Reglas.dispensadoDeDeclarar]⟩,
  ⟨art 25 1, .formalizado [``Reglas.legalidadSancionadora, ``Reglas.sancionAdmisible]⟩,
  ⟨art 25 2, .formalizado [``Reglas.prohibido, ``Reglas.limitaAlPenado,
    ``Reglas.garantizadoAlPenado]⟩,
  ⟨art 25 3, .formalizado [``Reglas.sinPrivacionDeLibertad, ``Reglas.sancionAdmisible]⟩,
  ⟨art 26, .formalizado [``Reglas.sinTribunalesDeHonor, ``Reglas.tribunalDeHonorAdmisible]⟩,
  ⟨art 27 1, .declarativo "Derecho a la educación y libertad de enseñanza."
    [``Reglas.titular, ``Reglas.garantia]⟩,
  ⟨art 27 2, .declarativo "Objeto de la educación, de textura abierta."
    [``Reglas.tabla]⟩,
  ⟨art 27 3, .declarativo "Garantía del derecho de los padres a la formación \
    religiosa y moral de sus hijos." [``Reglas.titular]⟩,
  ⟨art 27 4, .formalizado [``Reglas.ensenanzaObligatoria, ``Reglas.ensenanzaGratuita,
    ``Reglas.ensenanzaConforme]⟩,
  ⟨art 27 5, .formalizado [``Reglas.mediosGarantiaEducacion,
    ``Reglas.garantiaEducacionConforme, ``Reglas.titular]⟩,
  ⟨art 27 6, .declarativo "Libertad de creación de centros docentes."
    [``Reglas.titular]⟩,
  ⟨art 27 7, .formalizado [``Reglas.intervienenEnCentros, ``Reglas.intervienenEnSuCaso,
    ``Reglas.intervieneEnCentro]⟩,
  ⟨art 27 8, .formalizado [``Reglas.funcionesSistemaEducativo,
    ``Reglas.inspeccionPorPoderesPublicos, ``Reglas.controlEducativoConforme]⟩,
  ⟨art 27 9, .declarativo "Mandato de ayuda a los centros que reúnan los requisitos \
    de la ley." [``Reglas.reservaDe]⟩,
  ⟨art 27 10, .declarativo "Autonomía universitaria en los términos de la ley."
    [``Reglas.titular, ``Reglas.reservaDe]⟩,
  ⟨art 28 1, .formalizado [``Reglas.regimenSindical, ``Reglas.comprendeLibertadSindical,
    ``Reglas.prohibido]⟩,
  ⟨art 28 2, .formalizado [``Reglas.leyHuelgaConforme, ``Reglas.suspendible]⟩,
  ⟨art 29 1, .formalizado [``Reglas.peticionPorEscrito, ``Reglas.peticionAdmisible]⟩,
  ⟨art 29 2, .formalizado [``Reglas.peticionSoloIndividual, ``Reglas.peticionAdmisible]⟩,
  ⟨art 30 1, .declarativo "Derecho y deber de defender a España, de textura abierta."
    [``Reglas.titular]⟩,
  ⟨art 30 2, .declarativo "Mandato al legislador sobre obligaciones militares, \
    objeción de conciencia, demás causas de exención y prestación social \
    sustitutoria; se registra, por materia, el amparo que el art. 53.2 da a la \
    objeción de conciencia."
    [``Reglas.reservaDe, ``Reglas.amparoAdicional, ``Reglas.garantiaMateria]⟩,
  ⟨art 30 3, .declarativo "Habilitación para establecer un servicio civil."
    [``Reglas.tabla]⟩,
  ⟨art 30 4, .formalizado [``Reglas.supuestosDeberes, ``Reglas.deberesRegulables,
    ``Reglas.titular, ``Reglas.reservaDe]⟩,
  ⟨art 31 1, .formalizado [``Reglas.prohibido, ``Reglas.titular]⟩,
  ⟨art 31 2, .declarativo "Criterios de asignación del gasto público, de textura \
    abierta." [``Reglas.tabla]⟩,
  ⟨art 31 3, .formalizado [``Reglas.prestacionesReserva, ``Reglas.prestacionValida]⟩,
  ⟨art 32 1, .declarativo "Derecho a contraer matrimonio con plena igualdad \
    jurídica." [``Reglas.titular]⟩,
  ⟨art 32 2, .declarativo "Mandato al legislador sobre el matrimonio."
    [``Reglas.reservaDe]⟩,
  ⟨art 33 1, .declarativo "Reconoce la propiedad privada y la herencia."
    [``Reglas.garantia]⟩,
  ⟨art 33 2, .declarativo "La función social delimita el contenido, de acuerdo con \
    las leyes." [``Reglas.reservaDe]⟩,
  ⟨art 33 3, .formalizado [``Reglas.causasPrivacion, ``Reglas.privacionCausaJustificada,
    ``Reglas.privacionIndemnizada, ``Reglas.privacionValida]⟩,
  ⟨art 34 1, .declarativo "Reconoce el derecho de fundación con arreglo a la ley."
    [``Reglas.reservaDe]⟩,
  ⟨art 34 2, .formalizado [``Reglas.remisionFundaciones, ``Reglas.fundacionAdmisible,
    ``Reglas.disolucionFundacionValida]⟩,
  ⟨art 35 1, .formalizado [``Reglas.prohibido, ``Reglas.titular]⟩,
  ⟨art 35 2, .declarativo "Mandato al legislador: estatuto de los trabajadores."
    [``Reglas.reservaDe]⟩,
  ⟨art 36, .formalizado [``Reglas.democraticas, ``Reglas.estructuraConforme]⟩,
  ⟨art 37 1, .formalizado [``Reglas.garantiasNegociacion,
    ``Reglas.leyNegociacionConforme, ``Reglas.convenioVinculante, ``Reglas.titular,
    ``Reglas.reservaDe]⟩,
  ⟨art 37 2, .formalizado [``Reglas.leyConflictoConforme, ``Reglas.suspendible]⟩,
  ⟨art 38, .declarativo "Libertad de empresa, de textura abierta."
    [``Reglas.garantia, ``Reglas.regulacionValida]⟩,
  ⟨art 39 1, .declarativo "Principio rector: protección de la familia."
    [``Reglas.garantia]⟩,
  ⟨art 39 2, .declarativo "Principio rector: protección de hijos y madres; mandato \
    sobre la investigación de la paternidad." [``Reglas.garantia, ``Reglas.reservaDe]⟩,
  ⟨art 39 3, .formalizado [``Reglas.debenAsistencia]⟩,
  ⟨art 39 4, .declarativo "Principio rector: remite a los acuerdos internacionales \
    sobre la infancia." [``Reglas.garantia, ``Reglas.titular]⟩,
  ⟨art 40 1, .declarativo "Principio rector: progreso social y pleno empleo."
    [``Reglas.garantia]⟩,
  ⟨art 40 2, .declarativo "Principio rector: formación profesional, seguridad e \
    higiene y descanso." [``Reglas.garantia]⟩,
  ⟨art 41, .declarativo "Principio rector: régimen público de Seguridad Social."
    [``Reglas.garantia, ``Reglas.titular]⟩,
  ⟨art 42, .declarativo "Principio rector: trabajadores españoles en el extranjero."
    [``Reglas.garantia, ``Reglas.titular]⟩,
  ⟨art 43 1, .declarativo "Principio rector: protección de la salud."
    [``Reglas.garantia, ``Reglas.alegable]⟩,
  ⟨art 43 2, .declarativo "Principio rector: salud pública; mandato al legislador."
    [``Reglas.garantia, ``Reglas.reservaDe]⟩,
  ⟨art 43 3, .declarativo "Principio rector: educación sanitaria, deporte y ocio."
    [``Reglas.garantia]⟩,
  ⟨art 44 1, .declarativo "Principio rector: acceso a la cultura."
    [``Reglas.garantia, ``Reglas.titular]⟩,
  ⟨art 44 2, .declarativo "Principio rector: ciencia e investigación."
    [``Reglas.garantia]⟩,
  ⟨art 45 1, .declarativo "Principio rector: derecho y deber sobre el medio \
    ambiente." [``Reglas.garantia, ``Reglas.titular]⟩,
  ⟨art 45 2, .declarativo "Principio rector: utilización racional de los recursos \
    naturales." [``Reglas.garantia]⟩,
  ⟨art 45 3, .declarativo "Mandato al legislador de fijar sanciones y la obligación \
    de reparar." [``Reglas.garantia, ``Reglas.reservaDe]⟩,
  ⟨art 46, .declarativo "Principio rector: patrimonio histórico; mandato a la ley \
    penal." [``Reglas.garantia, ``Reglas.reservaDe]⟩,
  ⟨art 47, .declarativo "Principio rector: vivienda digna y adecuada."
    [``Reglas.garantia, ``Reglas.titular, ``Reglas.alegable]⟩,
  ⟨art 48, .declarativo "Principio rector: participación de la juventud."
    [``Reglas.garantia, ``Reglas.titular]⟩,
  ⟨art 49 1, .declarativo "Principio rector en su redacción de 2024: ejercicio de \
    los derechos por las personas con discapacidad; mandato al legislador."
    [``Reglas.garantia, ``Reglas.titular, ``Reglas.reservaDe]⟩,
  ⟨art 49 2, .formalizado [``Reglas.objetivos49, ``Reglas.entornosAccesibles49,
    ``Reglas.participacionOrganizaciones49, ``Reglas.politica49Conforme,
    ``Reglas.terminosParticipacion49, ``Reglas.atencionParticular49,
    ``Reglas.atencionParticular, ``Reglas.garantia]⟩,
  ⟨art 50, .formalizado [``Reglas.pensionesConformes, ``Reglas.servicioTerceraEdad,
    ``Reglas.garantia]⟩,
  ⟨art 51 1, .declarativo "Principio rector: defensa de consumidores y usuarios."
    [``Reglas.garantia, ``Reglas.titular]⟩,
  ⟨art 51 2, .formalizado [``Reglas.audienciaConsumidores,
    ``Reglas.audienciaConsumidoresCumplida, ``Reglas.garantia, ``Reglas.reservaDe]⟩,
  ⟨art 51 3, .declarativo "Mandato al legislador: comercio interior y autorización \
    de productos." [``Reglas.garantia, ``Reglas.reservaDe]⟩,
  ⟨art 52, .formalizado [``Reglas.democraticas, ``Reglas.estructuraConforme,
    ``Reglas.reservaDe]⟩,
  ⟨art 53 1, .formalizado [``Reglas.vinculantes, ``Reglas.reservadosALey,
    ``Reglas.tuteladosFrenteALaLey, ``Reglas.garantiaArticulo, ``Reglas.regulacionValida,
    ``Reglas.remisionTutela, ``Reglas.remisionTutelaLetra]⟩,
  ⟨art 53 2, .formalizado [``Reglas.tutelaReforzada, ``Reglas.foroPreferente,
    ``Reglas.amparables, ``Reglas.amparoEnSuCaso, ``Reglas.amparoAdicional,
    ``Reglas.garantia, ``Reglas.garantiaMateria, ``Reglas.amparoProcede,
    ``Reglas.tutelaAnte, ``Reglas.organoAmparo]⟩,
  ⟨art 53 3, .formalizado [``Reglas.rectores, ``Reglas.garantiaArticulo,
    ``Reglas.alegable]⟩,
  ⟨art 54, .formalizado [``Reglas.defensor, ``Reglas.defensorDefiende,
    ``Reglas.defensorSupervisa, ``Reglas.regulaDefensor]⟩,
  ⟨art 55 1, .formalizado [``Reglas.suspendibles, ``Reglas.exceptuados,
    ``Reglas.suspendible, ``Reglas.suspendibleEntero, ``Reglas.suspendibleLetra,
    ``Reglas.suspensionPedidaValida, ``Reglas.declaracionValida]⟩,
  ⟨art 55 2, .formalizado [``Reglas.individuales, ``Reglas.suspendibleIndividual,
    ``Reglas.suspensionIndividualValida, ``Reglas.abusoResponsabilidadPenal,
    ``Reglas.abusoPunible]⟩
]

#guard coberturaCompleta (articulos 10 55) cobertura

end CE78.TituloI
