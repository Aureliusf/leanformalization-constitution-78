import CE78.Cobertura

/-!
# Título VII. Economía y Hacienda (arts. 128-136)

Reservas de ley de la constitución económica, dominio público, potestad
tributaria, procedimiento y prórroga de los Presupuestos Generales del Estado,
estabilidad presupuestaria (redacción de 2011 del art. 135) y Tribunal de
Cuentas.

Sigue la forma de `CE78/TituloX.lean`: `Reglas`, `vigente`, funciones sobre
`Reglas`, teoremas, `invariantes`, `cobertura`.
-/

namespace CE78.TituloVII

/-! ## Tipos -/

/-- Forma en que el texto exige la intervención de la ley.

INTERPRETACIÓN: "mediante ley" (arts. 128.2, 131.1, 133.1), "por ley" (arts.
131.2, 132.3, 135.3) y "la ley regulará / establecerá / determine" (arts.
129.1, 132.1, 132.2) se leen como una misma reserva, `ley`. "En virtud de ley"
(art. 133.3) se registra aparte, `enVirtudDeLey`, porque el texto usa otra
fórmula. Se rechaza tratar las dos fórmulas como idénticas. -/
inductive Reserva where
  /-- La materia la regula la ley misma. -/
  | ley
  /-- La medida descansa en una ley, que puede habilitar a una norma inferior. -/
  | enVirtudDeLey
  /-- Arts. 135.2, 135.5 y 136.4. -/
  | leyOrganica
  deriving DecidableEq, Repr

/-- La norma que adopta una medida y si una ley la habilita para ello. -/
structure Fuente where
  norma : Norma
  habilitadaPorLey : Bool := false
  deriving DecidableEq, Repr

/-- ¿Satisface la fuente la reserva? `asimiladas` son las normas que otros
Títulos equiparan a la ley ordinaria para la materia de que se trate (arts. 82
y 86, leyes autonómicas); este Título no las fija y las recibe como parámetro.

INTERPRETACIÓN: "ley" a secas es la ley ordinaria de las Cortes Generales. Se
rechaza decidir aquí si un decreto-ley o un decreto legislativo cubren la
reserva: depende de los arts. 82 y 86, que pertenecen a otro Título.

INTERPRETACIÓN: la reserva de ley orgánica solo la cubre una ley orgánica. Se
rechaza que una norma asimilada a la ley ordinaria pueda cubrirla. -/
def Reserva.cubre (asimiladas : List Norma) : Reserva → Fuente → Bool
  | .ley, f => f.norma == .leyOrdinaria || asimiladas.contains f.norma
  | .enVirtudDeLey, f =>
      f.norma == .leyOrdinaria || asimiladas.contains f.norma || f.habilitadaPorLey
  | .leyOrganica, f => f.norma == .leyOrganica

/-- Medidas del art. 128.2 sobre la economía. -/
inductive Medida where
  /-- Reserva al sector público de recursos o servicios esenciales. -/
  | reservaAlSectorPublico
  /-- Intervención de empresas. -/
  | intervencionDeEmpresas
  deriving DecidableEq, Repr

/-- Sectores que el art. 130.1 nombra "en particular". -/
inductive Sector where
  | agricultura | ganaderia | pesca | artesania
  deriving DecidableEq, Repr

/-- Fines que el art. 131.1 asigna a la planificación. -/
inductive FinPlanificacion where
  | atenderNecesidadesColectivas
  | equilibrarYArmonizarDesarrollo
  | estimularCrecimientoYDistribucion
  deriving DecidableEq, Repr

/-- Principios del régimen del dominio público (art. 132.1). -/
inductive PrincipioDemanial where
  | inalienabilidad | imprescriptibilidad | inembargabilidad
  deriving DecidableEq, Repr

/-- Bienes a efectos del art. 132.2. `otro` identifica cualquier bien que el
texto no nombra. -/
inductive Bien where
  | zonaMaritimoTerrestre
  | playas
  | marTerritorial
  | recursosZonaEconomica
  | recursosPlataformaContinental
  | otro (id : Nat)
  deriving DecidableEq, Repr

/-- Administraciones que nombran los arts. 133 y 135.

INTERPRETACIÓN: las "Corporaciones locales" del art. 133.2 y las "Entidades
Locales" del art. 135.2 son el mismo sujeto, `entidadLocal`. Se rechaza
distinguirlas. "Todas las Administraciones Públicas" (art. 135.1) son los tres
niveles que el propio artículo nombra; no se modelan aparte otros entes. -/
inductive Administracion where
  | estado | comunidadAutonoma | entidadLocal
  deriving DecidableEq, Repr

/-- Título con el que una Administración establece tributos (art. 133). -/
inductive Potestad where
  /-- Art. 133.1. -/
  | originaria
  /-- Art. 133.2: "de acuerdo con la Constitución y las leyes". -/
  | derivada
  deriving DecidableEq, Repr

/-- Funciones de las Cortes sobre los Presupuestos (art. 134.1). -/
inductive FuncionPresupuestaria where
  | examen | enmienda | aprobacion
  deriving DecidableEq, Repr

/-- Las tres funciones que el art. 134.1 da a las Cortes. -/
def FuncionPresupuestaria.todas : List FuncionPresupuestaria :=
  [.examen, .enmienda, .aprobacion]

/-- Contenido necesario de los Presupuestos (art. 134.2). -/
inductive Contenido where
  | totalidadGastos
  | totalidadIngresos
  | importeBeneficiosFiscales
  deriving DecidableEq, Repr

/-- Clases de iniciativa a efectos de los arts. 134.5 y 134.6. -/
inductive ClaseIniciativa where
  | proyectoDeLey | proposicion | enmienda
  deriving DecidableEq, Repr

/-- Efecto de la Ley de Presupuestos sobre un tributo (art. 134.7). -/
inductive EfectoTributario where
  | crea | modifica
  deriving DecidableEq, Repr

/-- Supuestos del art. 135.4. -/
inductive Excepcion where
  | catastrofeNatural | recesionEconomica | emergenciaExtraordinaria
  deriving DecidableEq, Repr

/-- Reglas del art. 135 que unas cuentas pueden incumplir. -/
inductive Incumplimiento where
  /-- Art. 135.2, primer y segundo párrafos. -/
  | deficitEstructural
  /-- Art. 135.2, segundo párrafo, inciso final. -/
  | equilibrioLocal
  /-- Art. 135.3, primer párrafo. -/
  | deudaSinAutorizacion
  /-- Art. 135.3, tercer párrafo. -/
  | volumenDeuda
  deriving DecidableEq, Repr

/-- Todas las reglas que comprueba el validador del art. 135. -/
def Incumplimiento.todos : List Incumplimiento :=
  [.deficitEstructural, .equilibrioLocal, .deudaSinAutorizacion, .volumenDeuda]

/-- Materias que la ley orgánica del art. 135.5 regula "en todo caso", más las
dos del inciso inicial. -/
inductive MateriaLO135 where
  /-- Inciso inicial: desarrollo de los principios del artículo. -/
  | desarrolloPrincipios
  /-- Inciso inicial: participación de los órganos de coordinación. -/
  | participacionOrganosCoordinacion
  /-- Letra a). -/
  | distribucionLimites
  /-- Letra a). -/
  | supuestosExcepcionales
  /-- Letra a). -/
  | correccionDesviaciones
  /-- Letra b). -/
  | metodologiaDeficitEstructural
  /-- Letra c). -/
  | responsabilidadPorIncumplimiento
  deriving DecidableEq, Repr

/-- Ámbitos sobre los que actúa el Tribunal de Cuentas (art. 136). -/
inductive Ambito where
  | estado
  | sectorPublicoEstatal
  /-- El sector público entero, que incluye el estatal. -/
  | sectorPublico
  deriving DecidableEq, Repr

/-- `a.dentroDe b`: fiscalizar `b` alcanza a `a`. El sector público estatal es
parte del sector público. -/
def Ambito.dentroDe (a b : Ambito) : Bool :=
  a == b || (a == .sectorPublicoEstatal && b == .sectorPublico)

/-- Garantías del estatuto de los Jueces que el art. 136.3 extiende a los
miembros del Tribunal de Cuentas. -/
inductive Garantia where
  | independencia | inamovilidad | incompatibilidades
  deriving DecidableEq, Repr

/-! ## Reglas -/

/-- Las reglas del Título VII como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Reservas de ley del Título, por apartado: arts. 128.2, 129.1, 131.1,
  131.2, 132.1, 132.2, 132.3, 133.1, 133.3, 135.2, 135.3, 135.5 y 136.4. -/
  reservas : List (Ref × Reserva)
  /-- Art. 128.2: se reconoce la iniciativa pública en la actividad económica. -/
  iniciativaPublica : Bool
  /-- Art. 128.2: medidas que la ley puede acordar. -/
  medidas : List Medida
  /-- Art. 128.2: medidas que solo caben sobre recursos o servicios
  esenciales. -/
  medidasSobreEsenciales : List Medida
  /-- Art. 128.2: medidas que solo caben cuando lo exige el interés general. -/
  medidasPorInteresGeneral : List Medida
  /-- Art. 130.1: sectores a los que se atiende "en particular". -/
  sectoresPreferentes : List Sector
  /-- Art. 131.1: fines de la planificación. -/
  finesPlanificacion : List FinPlanificacion
  /-- Art. 131.2: quién elabora los proyectos de planificación. -/
  elaboraPlanificacion : Organo
  /-- Art. 131.2: el proyecto se elabora de acuerdo con las previsiones de las
  Comunidades Autónomas. -/
  planExigePrevisionesAutonomicas : Bool
  /-- Art. 131.2: y con el asesoramiento y colaboración de sindicatos y
  organizaciones profesionales, empresariales y económicas. -/
  planExigeAsesoramiento : Bool
  /-- Art. 132.1: principios en que se inspira el régimen del dominio público
  y de los comunales. -/
  principiosDemaniales : List PrincipioDemanial
  /-- Art. 132.2: bienes de dominio público estatal "en todo caso". -/
  demanioNecesario : List Bien
  /-- Art. 133.1: quién tiene la potestad originaria de establecer tributos. -/
  potestadOriginaria : List Administracion
  /-- Art. 133.2: quién puede establecer y exigir tributos de acuerdo con la
  Constitución y las leyes. -/
  potestadDerivada : List Administracion
  /-- Art. 133.4: las administraciones solo contraen obligaciones financieras y
  realizan gastos de acuerdo con las leyes. -/
  gastoSegunLeyes : Bool
  /-- Art. 134.1: quién elabora los Presupuestos Generales del Estado. -/
  elaboraPresupuestos : Organo
  /-- Art. 134.1: quién los examina, enmienda y aprueba. -/
  apruebaPresupuestos : Organo
  /-- Art. 134.1: funciones de las Cortes sobre los Presupuestos. -/
  funcionesCortes : List FuncionPresupuestaria
  /-- Arts. 134.4 y 134.7: los Presupuestos se aprueban por "Ley de
  Presupuestos". -/
  normaPresupuestos : Norma
  /-- Art. 134.2: vigencia de los Presupuestos ("carácter anual"). -/
  vigenciaPresupuestos : Plazo
  /-- Art. 134.2: contenido necesario. -/
  contenidoPresupuestos : List Contenido
  /-- Art. 134.3: Cámara ante la que se presentan. -/
  presentacionAnte : Organo
  /-- Art. 134.3: antelación mínima respecto de la expiración de los del año
  anterior. -/
  antelacionPresentacion : Plazo
  /-- Art. 134.4: prórroga automática de los Presupuestos anteriores. -/
  prorrogaAutomatica : Bool
  /-- Art. 134.5: aprobados los Presupuestos, clase de iniciativa con la que
  el Gobierno puede aumentar el gasto o disminuir los ingresos del ejercicio. -/
  iniciativaGobiernoTrasAprobacion : List ClaseIniciativa
  /-- Art. 134.6: iniciativas que necesitan la conformidad del Gobierno si
  aumentan créditos o disminuyen ingresos. -/
  sujetasAConformidad : List ClaseIniciativa
  /-- Art. 134.6: órgano cuya conformidad se requiere. -/
  organoConformidad : Organo
  /-- Art. 134.7: efectos tributarios vedados a la Ley de Presupuestos. -/
  efectosVedados : List EfectoTributario
  /-- Art. 134.7: efectos que solo caben si una ley tributaria sustantiva los
  prevé. -/
  efectosConPrevision : List EfectoTributario
  /-- Art. 135.1: Administraciones sujetas al principio de estabilidad. -/
  estabilidadVincula : List Administracion
  /-- Art. 135.2: Administraciones con límite de déficit estructural. -/
  sujetasADeficit : List Administracion
  /-- Art. 135.2: Administraciones que deben presentar equilibrio
  presupuestario. -/
  sujetasAEquilibrio : List Administracion
  /-- Art. 135.3: Administraciones que necesitan autorización por ley para
  emitir deuda pública o contraer crédito. -/
  deudaConAutorizacion : List Administracion
  /-- Art. 135.3: los créditos para intereses y capital de la deuda se
  entienden siempre incluidos en el estado de gastos. -/
  servicioDeudaSiempreIncluido : Bool
  /-- Art. 135.3: su pago goza de prioridad absoluta. -/
  prioridadAbsolutaDeuda : Bool
  /-- Art. 135.3: esos créditos no admiten enmienda ni modificación mientras
  se ajusten a las condiciones de la ley de emisión. -/
  creditosDeudaIntangibles : Bool
  /-- Art. 135.3, tercer párrafo: el volumen de deuda pública del conjunto de
  las Administraciones no puede superar el valor de referencia del Tratado de
  Funcionamiento de la Unión Europea. -/
  limiteVolumenDeuda : Bool
  /-- Art. 135.4: límites que pueden superarse en los supuestos
  excepcionales. -/
  limitesSuperables : List Incumplimiento
  /-- Art. 135.4: supuestos excepcionales. -/
  excepciones : List Excepcion
  /-- Art. 135.4: supuestos que además deben escapar al control del Estado y
  perjudicar considerablemente su situación financiera o su sostenibilidad
  económica o social. -/
  excepcionesCualificadas : List Excepcion
  /-- Art. 135.4: órgano que aprecia el supuesto. -/
  organoExcepcion : Organo
  /-- Art. 135.4: mayoría con que lo aprecia. -/
  mayoriaExcepcion : Mayoria
  /-- Art. 135.5: materias de la ley orgánica de desarrollo. -/
  contenidoLeyOrganica135 : List MateriaLO135
  /-- Art. 135.6: quién adopta las disposiciones para aplicar el principio de
  estabilidad en sus normas y decisiones presupuestarias. -/
  aplicanEstabilidad : List Administracion
  /-- Art. 136.1: supremo órgano fiscalizador. -/
  fiscalizadorSupremo : Organo
  /-- Art. 136.1: ámbitos cuyas cuentas y gestión económica fiscaliza. -/
  ambitoFiscalizacion : List Ambito
  /-- Art. 136.1: órgano del que depende directamente y por cuya delegación
  examina la Cuenta General del Estado. -/
  fiscalizadorDependeDe : Organo
  /-- Art. 136.2: ámbitos que le rinden cuentas. -/
  rindenCuentas : List Ambito
  /-- Art. 136.2: periodicidad del informe ("informe anual"). -/
  periodoInforme : Plazo
  /-- Art. 136.2: destinatario del informe. -/
  destinatarioInforme : Organo
  /-- Art. 136.3: garantías de los Jueces que se extienden a sus miembros. -/
  garantiasComoJueces : List Garantia
  deriving Repr

/-- El Título VII en vigor.

INTERPRETACIÓN (art. 128.2): "cuando así lo exigiere el interés general"
condiciona solo la intervención de empresas, que es la oración que cierra. Se
rechaza extender la condición a la reserva al sector público, cuyo requisito
propio es que recaiga sobre "recursos o servicios esenciales".

INTERPRETACIÓN (art. 128.2): "especialmente en caso de monopolio" señala un
caso típico y no es requisito. Se rechaza exigir monopolio para la reserva.

INTERPRETACIÓN (art. 128.2): "y asimismo acordar la intervención" depende de
"Mediante ley se podrá". Se rechaza que la intervención de empresas pueda
acordarse sin ley.

INTERPRETACIÓN (art. 129.2): "mediante una legislación adecuada" es un mandato
de fomento y no una reserva de ley; no entra en `reservas`. Se rechaza
contarla como reserva.

INTERPRETACIÓN (art. 132.2): "los recursos naturales de la zona económica y la
plataforma continental" son los recursos de una y de otra: "de" rige los dos
términos coordinados, y la zona económica y la plataforma son espacios sobre
los que el Estado tiene derechos de explotación, no territorio, a diferencia
del mar territorial, que la lista nombra por sí mismo. Se rechaza la lectura
alternativa, también gramatical, que coordina "la plataforma continental" con
"los recursos naturales" como quinto bien de la lista y hace demanial la
plataforma misma y no sus recursos. El dato es `demanioNecesario`; una enmienda
o una revisión de la lectura lo cambia ahí.

INTERPRETACIÓN (art. 133.1): "exclusivamente" impide que otra Administración
tenga potestad originaria. La potestad de Comunidades Autónomas y
Corporaciones locales (art. 133.2) es derivada.

INTERPRETACIÓN (art. 134): la "Ley de Presupuestos" es una ley ordinaria de
las Cortes. Se rechaza que otra norma con rango de ley pueda aprobar los
Presupuestos, porque el art. 134.1 atribuye la aprobación a las Cortes.

INTERPRETACIÓN (art. 134.6): "aumento de los créditos" (134.6) y "aumento del
gasto público" (134.5) se tratan como el mismo hecho, aumentar el gasto. Se
rechaza distinguirlos.

INTERPRETACIÓN (art. 135.3): el primer párrafo nombra solo al Estado y a las
Comunidades Autónomas. Se rechaza extender a las Entidades Locales la exigencia
constitucional de autorización por ley.

INTERPRETACIÓN (art. 135.4): la oración "que escapen al control del Estado y
perjudiquen considerablemente..." califica a su antecedente inmediato, las
"situaciones de emergencia extraordinaria". Es una relativa especificativa,
sin coma que la separe de ese antecedente, y la concordancia no decide: el
plural "escapen" concuerda igual con "situaciones" sola que con los tres
supuestos coordinados. Se rechaza la lectura alternativa, que la exige también
a las catástrofes naturales y a la recesión económica; es la que desarrolla el
art. 11.3 de la Ley Orgánica 2/2012, pero esa ley no es texto constitucional y
el art. 135.5 a) le remite precisamente "los supuestos excepcionales". El dato
es `excepcionesCualificadas`: la lectura alternativa es poner en él los tres
supuestos, y `excepcionApreciada` la evalúa sin más cambios.

INTERPRETACIÓN (art. 135.4): solo pueden superarse "los límites de déficit
estructural y de volumen de deuda pública". Se rechaza que la excepción
dispense del equilibrio de las Entidades Locales o de la autorización por ley
de la deuda.

INTERPRETACIÓN (art. 136): el art. 136.1 extiende la fiscalización al "sector
público" entero y el art. 136.2 limita la rendición de cuentas al Estado y al
"sector público estatal". Se conserva la diferencia; se rechaza igualar los
dos ámbitos. -/
def vigente : Reglas where
  reservas := [
    (art 128 2, .ley), (art 129 1, .ley), (art 131 1, .ley), (art 131 2, .ley),
    (art 132 1, .ley), (art 132 2, .ley), (art 132 3, .ley),
    (art 133 1, .ley), (art 133 3, .enVirtudDeLey),
    (art 135 2, .leyOrganica), (art 135 3, .ley), (art 135 5, .leyOrganica),
    (art 136 4, .leyOrganica)]
  iniciativaPublica := true
  medidas := [.reservaAlSectorPublico, .intervencionDeEmpresas]
  medidasSobreEsenciales := [.reservaAlSectorPublico]
  medidasPorInteresGeneral := [.intervencionDeEmpresas]
  sectoresPreferentes := [.agricultura, .ganaderia, .pesca, .artesania]
  finesPlanificacion := [.atenderNecesidadesColectivas,
    .equilibrarYArmonizarDesarrollo, .estimularCrecimientoYDistribucion]
  elaboraPlanificacion := .gobierno
  planExigePrevisionesAutonomicas := true
  planExigeAsesoramiento := true
  principiosDemaniales := [.inalienabilidad, .imprescriptibilidad, .inembargabilidad]
  demanioNecesario := [.zonaMaritimoTerrestre, .playas, .marTerritorial,
    .recursosZonaEconomica, .recursosPlataformaContinental]
  potestadOriginaria := [.estado]
  potestadDerivada := [.comunidadAutonoma, .entidadLocal]
  gastoSegunLeyes := true
  elaboraPresupuestos := .gobierno
  apruebaPresupuestos := .cortesGenerales
  funcionesCortes := [.examen, .enmienda, .aprobacion]
  normaPresupuestos := .leyOrdinaria
  vigenciaPresupuestos := anios 1
  contenidoPresupuestos := [.totalidadGastos, .totalidadIngresos,
    .importeBeneficiosFiscales]
  presentacionAnte := .congreso
  antelacionPresentacion := meses 3
  prorrogaAutomatica := true
  iniciativaGobiernoTrasAprobacion := [.proyectoDeLey]
  sujetasAConformidad := [.proposicion, .enmienda]
  organoConformidad := .gobierno
  efectosVedados := [.crea]
  efectosConPrevision := [.modifica]
  estabilidadVincula := [.estado, .comunidadAutonoma, .entidadLocal]
  sujetasADeficit := [.estado, .comunidadAutonoma]
  sujetasAEquilibrio := [.entidadLocal]
  deudaConAutorizacion := [.estado, .comunidadAutonoma]
  servicioDeudaSiempreIncluido := true
  prioridadAbsolutaDeuda := true
  creditosDeudaIntangibles := true
  limiteVolumenDeuda := true
  limitesSuperables := [.deficitEstructural, .volumenDeuda]
  excepciones := [.catastrofeNatural, .recesionEconomica, .emergenciaExtraordinaria]
  excepcionesCualificadas := [.emergenciaExtraordinaria]
  organoExcepcion := .congreso
  mayoriaExcepcion := .absoluta
  contenidoLeyOrganica135 := [.desarrolloPrincipios,
    .participacionOrganosCoordinacion, .distribucionLimites,
    .supuestosExcepcionales, .correccionDesviaciones,
    .metodologiaDeficitEstructural, .responsabilidadPorIncumplimiento]
  aplicanEstabilidad := [.comunidadAutonoma]
  fiscalizadorSupremo := .tribunalDeCuentas
  ambitoFiscalizacion := [.estado, .sectorPublico]
  fiscalizadorDependeDe := .cortesGenerales
  rindenCuentas := [.estado, .sectorPublicoEstatal]
  periodoInforme := anios 1
  destinatarioInforme := .cortesGenerales
  garantiasComoJueces := [.independencia, .inamovilidad, .incompatibilidades]

/-! ## Reservas de ley (arts. 128-136) -/

/-- La reserva que el Título impone en un apartado, si impone alguna. -/
def Reglas.reservaDe (r : Reglas) (ref : Ref) : Option Reserva :=
  (r.reservas.find? (·.1 == ref)).map (·.2)

/-- ¿Puede esta fuente regular la materia del apartado? Un apartado sin
reserva admite cualquier fuente. -/
def Reglas.cubre (r : Reglas) (asimiladas : List Norma) (ref : Ref) (f : Fuente) : Bool :=
  match r.reservaDe ref with
  | some res => res.cubre asimiladas f
  | none => true

/-! ## Constitución económica (arts. 128-131) -/

/-- Una medida del art. 128.2 tal como se adopta. -/
structure Adopcion where
  medida : Medida
  fuente : Fuente
  /-- Recae sobre recursos o servicios esenciales. -/
  sobreEsenciales : Bool
  /-- La exige el interés general. -/
  exigidaPorInteresGeneral : Bool
  deriving Repr

/-- Art. 128.2: la medida está entre las que el texto permite, la adopta una
fuente que cubre la reserva y cumple el requisito propio de su clase. -/
def Reglas.medidaValida (r : Reglas) (asimiladas : List Norma) (a : Adopcion) : Bool :=
  r.medidas.contains a.medida &&
  r.cubre asimiladas (art 128 2) a.fuente &&
  (!r.medidasSobreEsenciales.contains a.medida || a.sobreEsenciales) &&
  (!r.medidasPorInteresGeneral.contains a.medida || a.exigidaPorInteresGeneral)

/-- Un plan económico del art. 131 tal como se tramita. -/
structure Plan where
  /-- Norma que aprueba la planificación (art. 131.1). -/
  fuente : Fuente
  /-- Quién elaboró el proyecto (art. 131.2). -/
  elaboradoPor : Organo
  /-- Se elaboró de acuerdo con las previsiones de las Comunidades Autónomas. -/
  conPrevisionesAutonomicas : Bool
  /-- Con el asesoramiento y colaboración de sindicatos y organizaciones. -/
  conAsesoramiento : Bool
  deriving Repr

/-- Arts. 131.1 y 131.2: el plan lo aprueba una ley y su proyecto lo elabora
el órgano competente con las previsiones y el asesoramiento exigidos.

INTERPRETACIÓN (art. 131.2): el Consejo "se constituirá" para ese
asesoramiento, pero el texto no hace de su dictamen un trámite con efecto
propio; solo se comprueba que hubo previsiones y asesoramiento. Se rechaza
exigir un informe del Consejo como requisito de validez del plan. -/
def Reglas.planValido (r : Reglas) (asimiladas : List Norma) (p : Plan) : Bool :=
  r.cubre asimiladas (art 131 1) p.fuente &&
  p.elaboradoPor == r.elaboraPlanificacion &&
  (!r.planExigePrevisionesAutonomicas || p.conPrevisionesAutonomicas) &&
  (!r.planExigeAsesoramiento || p.conAsesoramiento)

/-! ## Dominio público (art. 132) -/

/-- Art. 132.1: el régimen legal recoge todos los principios en que debe
inspirarse.

INTERPRETACIÓN: "inspirándose en los principios" se comprueba sobre la ley que
regula el régimen, no sobre cada acto de disposición. Se rechaza leer el art.
132.1 como prohibición directa de enajenar, usucapir o embargar, porque el
texto la dirige a la ley y le encarga también regular la desafectación. -/
def Reglas.regimenDemanialConforme (r : Reglas) (regimen : List PrincipioDemanial) : Bool :=
  r.principiosDemaniales.all regimen.contains

/-- Art. 132.2: es de dominio público estatal lo que determine la ley y, en
todo caso, la lista del texto. -/
def Reglas.esDominioPublicoEstatal (r : Reglas) (determinadosPorLey : List Bien)
    (b : Bien) : Bool :=
  r.demanioNecesario.contains b || determinadosPorLey.contains b

/-! ## Potestad tributaria y legalidad del gasto (art. 133) -/

/-- Arts. 133.1 y 133.2: título con el que una Administración establece
tributos. La originaria prevalece si una Administración figurase en las dos
listas. -/
def Reglas.potestad (r : Reglas) (a : Administracion) : Option Potestad :=
  if r.potestadOriginaria.contains a then some .originaria
  else if r.potestadDerivada.contains a then some .derivada
  else none

/-- El establecimiento de un tributo. -/
structure Establecimiento where
  por : Administracion
  fuente : Fuente
  /-- Se ajusta a la Constitución y a las leyes que delimitan la potestad
  derivada (art. 133.2). -/
  conformeConstitucionYLeyes : Bool
  deriving Repr

/-- Arts. 133.1 y 133.2: quien tiene la potestad originaria establece el
tributo cubriendo la reserva del art. 133.1; quien la tiene derivada, de
acuerdo con la Constitución y las leyes; quien no tiene ninguna no puede.

INTERPRETACIÓN (art. 133.2): a la potestad derivada no se le exige una ley
propia, porque las Corporaciones locales no dictan leyes; basta la conformidad
con la Constitución y las leyes, que se recibe como dato. Se rechaza aplicar
la reserva "mediante ley" del art. 133.1 a la potestad derivada. -/
def Reglas.tributoValido (r : Reglas) (asimiladas : List Norma) (e : Establecimiento) :
    Bool :=
  match r.potestad e.por with
  | some .originaria => r.cubre asimiladas (art 133 1) e.fuente
  | some .derivada => e.conformeConstitucionYLeyes
  | none => false

/-- Art. 133.3: un beneficio fiscal que afecte a los tributos del Estado
necesita cubrir la reserva del apartado; los demás no la tienen aquí. -/
def Reglas.beneficioFiscalValido (r : Reglas) (asimiladas : List Norma)
    (afectaTributosDelEstado : Bool) (f : Fuente) : Bool :=
  !afectaTributosDelEstado || r.cubre asimiladas (art 133 3) f

/-- Art. 133.4: la obligación financiera o el gasto es válido si se ajusta a
las leyes. -/
def Reglas.gastoValido (r : Reglas) (deAcuerdoConLasLeyes : Bool) : Bool :=
  !r.gastoSegunLeyes || deAcuerdoConLasLeyes

/-! ## Presupuestos Generales del Estado (art. 134) -/

/-- Meses que dura un plazo expresado en meses o años; `none` en otra unidad. -/
def mesesDe (p : Plazo) : Option Nat :=
  match p.unidad with
  | .meses => some p.cantidad
  | .anios => some (12 * p.cantidad)
  | _ => none

/-- Un proyecto de Presupuestos tal como llega a las Cortes. -/
structure Proyecto where
  /-- Art. 134.1. -/
  elaboradoPor : Organo
  /-- Art. 134.3. -/
  presentadoAnte : Organo
  /-- Meses que faltan, al presentarlo, para que expiren los del año anterior
  (art. 134.3). -/
  mesesAntesDeExpirar : Nat
  /-- Art. 134.2. -/
  contenido : List Contenido
  /-- Efectos sobre tributos, cada uno con si una ley tributaria sustantiva
  lo prevé (art. 134.7). -/
  efectosTributarios : List (EfectoTributario × Bool)
  deriving Repr

/-- Art. 134.3: presentado ante la Cámara debida con la antelación mínima.

INTERPRETACIÓN: "al menos tres meses antes" se cuenta en meses completos y la
antelación exacta basta. Se rechaza exigir más de tres meses. -/
def Reglas.presentacionValida (r : Reglas) (p : Proyecto) : Bool :=
  p.presentadoAnte == r.presentacionAnte &&
  match mesesDe r.antelacionPresentacion with
  | some m => p.mesesAntesDeExpirar ≥ m
  | none => false

/-- Art. 134.2: el proyecto incluye todo el contenido necesario. -/
def Reglas.contenidoCompleto (r : Reglas) (contenido : List Contenido) : Bool :=
  r.contenidoPresupuestos.all contenido.contains

/-- Art. 134.7: la Ley de Presupuestos no puede producir los efectos vedados,
y los condicionados solo si una ley tributaria sustantiva lo prevé. -/
def Reglas.efectoAdmisible (r : Reglas) (e : EfectoTributario)
    (previstoPorLeyTributaria : Bool) : Bool :=
  !r.efectosVedados.contains e &&
  (!r.efectosConPrevision.contains e || previstoPorLeyTributaria)

/-- Arts. 134.1, 134.2, 134.3 y 134.7: el proyecto lo elabora el órgano
competente, llega en plazo a la Cámara debida, tiene el contenido necesario y
no toca tributos más allá de lo permitido. -/
def Reglas.proyectoRegular (r : Reglas) (p : Proyecto) : Bool :=
  p.elaboradoPor == r.elaboraPresupuestos &&
  r.presentacionValida p &&
  r.contenidoCompleto p.contenido &&
  p.efectosTributarios.all fun e => r.efectoAdmisible e.1 e.2

/-- Art. 134.1: la aprobación corresponde a este órgano, por la norma debida,
y las reglas le dan las tres funciones del texto: "examen, enmienda y
aprobación". -/
def Reglas.aprobacionValida (r : Reglas) (por : Organo) (norma : Norma) : Bool :=
  por == r.apruebaPresupuestos && norma == r.normaPresupuestos &&
  FuncionPresupuestaria.todas.all r.funcionesCortes.contains

/-! ### Prórroga (art. 134.4)

Los ejercicios se numeran 0, 1, 2... y `aprob n` dice cuándo se aprobó la Ley
de Presupuestos del ejercicio `n`: `none` si nunca, `some 0` si antes de su
primer día, `some d` si en su día `d` (contado desde 1). -/

/-- Art. 134.4: Presupuestos que rigen al cerrar el ejercicio `n`, dados por
el ejercicio para el que se aprobaron: los propios si llegaron a aprobarse, y
si no los que venían prorrogados.

INTERPRETACIÓN: "los Presupuestos del ejercicio anterior" son los que regían
en él, aunque estuvieran ya prorrogados; la prórroga se encadena. Se rechaza
que la prórroga solo valga un ejercicio y deje sin Presupuestos al siguiente. -/
def Reglas.alCierre (r : Reglas) (aprob : Nat → Option Nat) : Nat → Option Nat
  | 0 => if (aprob 0).isSome then some 0 else none
  | n + 1 =>
    if (aprob (n + 1)).isSome then some (n + 1)
    else if r.prorrogaAutomatica then r.alCierre aprob n
    else none

/-- Art. 134.4: Presupuestos que el ejercicio `n` hereda del anterior. -/
def Reglas.prorrogados (r : Reglas) (aprob : Nat → Option Nat) : Nat → Option Nat
  | 0 => none
  | n + 1 => if r.prorrogaAutomatica then r.alCierre aprob n else none

/-- Art. 134.4: Presupuestos que rigen el día `dia` del ejercicio `n`: los
propios desde su aprobación; antes, los prorrogados.

INTERPRETACIÓN: la prórroga dura "hasta la aprobación de los nuevos", así que
los nuevos rigen desde el día de su aprobación. Se rechaza esperar a su
publicación o al ejercicio siguiente. -/
def Reglas.rigen (r : Reglas) (aprob : Nat → Option Nat) (n dia : Nat) : Option Nat :=
  match aprob n with
  | some a => if a ≤ dia then some n else r.prorrogados aprob n
  | none => r.prorrogados aprob n

/-! ### Iniciativas con efecto presupuestario (arts. 134.5 y 134.6) -/

/-- Una iniciativa legislativa o enmienda y su efecto sobre el Presupuesto en
vigor. -/
structure Iniciativa where
  clase : ClaseIniciativa
  aumentaGasto : Bool
  disminuyeIngresos : Bool
  /-- El órgano del art. 134.6 ha dado su conformidad. -/
  conformidad : Bool := false
  deriving Repr

/-- La iniciativa aumenta el gasto o disminuye los ingresos. -/
def Iniciativa.altera (i : Iniciativa) : Bool := i.aumentaGasto || i.disminuyeIngresos

/-- Art. 134.5: aprobados los Presupuestos, el Gobierno puede presentar esta
iniciativa aunque aumente el gasto o disminuya los ingresos del ejercicio.

INTERPRETACIÓN: el art. 134.5 es una habilitación y no se deriva de él una
prohibición para antes de la aprobación. Se rechaza la lectura a contrario,
que vedaría al Gobierno toda iniciativa de gasto durante la prórroga. -/
def Reglas.habilitadaTrasAprobacion (r : Reglas) (presupuestosAprobados : Bool)
    (i : Iniciativa) : Bool :=
  presupuestosAprobados && r.iniciativaGobiernoTrasAprobacion.contains i.clase

/-- Art. 134.6: la iniciativa puede tramitarse. Las sujetas a conformidad que
aumentan créditos o disminuyen ingresos la necesitan. -/
def Reglas.tramitable (r : Reglas) (i : Iniciativa) : Bool :=
  !(r.sujetasAConformidad.contains i.clase && i.altera) || i.conformidad

/-! ## Estabilidad presupuestaria (art. 135) -/

/-- Un límite como fracción `num/den` del producto interior bruto. Se supone
`den > 0`. -/
structure Limite where
  num : Nat
  den : Nat
  deriving DecidableEq, Repr

/-- La magnitud no supera la fracción del PIB. -/
def Limite.respetado (l : Limite) (magnitud pib : Nat) : Bool :=
  decide (magnitud * l.den ≤ l.num * pib)

/-- Cifras que el art. 135 remite a otras normas: no son texto constitucional
y el validador las recibe como parámetros. -/
structure Parametros where
  /-- Art. 135.2: márgenes establecidos "en su caso" por la Unión Europea. -/
  margenUE : Option Limite
  /-- Art. 135.2: déficit estructural máximo del Estado según la ley orgánica. -/
  deficitMaximoEstado : Limite
  /-- Art. 135.2: el de las Comunidades Autónomas. -/
  deficitMaximoCCAA : Limite
  /-- Art. 135.3: valor de referencia del Tratado de Funcionamiento de la
  Unión Europea para el volumen de deuda. -/
  valorReferenciaDeuda : Limite
  deriving Repr

/-- Art. 135.2: límite que la ley orgánica fija a cada Administración. -/
def Parametros.deficitMaximo (p : Parametros) : Administracion → Option Limite
  | .estado => some p.deficitMaximoEstado
  | .comunidadAutonoma => some p.deficitMaximoCCAA
  | .entidadLocal => none

/-- Las cuentas de una Administración en un ejercicio. Las cantidades van en
una misma unidad monetaria; un superávit es déficit 0. -/
structure Cuentas where
  administracion : Administracion
  /-- Su producto interior bruto (art. 135.2: "en relación con su producto
  interior bruto"). -/
  pib : Nat
  deficitEstructural : Nat
  gastos : Nat
  ingresos : Nat
  /-- Emite deuda pública o contrae crédito. -/
  emiteDeuda : Bool
  /-- Una ley lo autoriza (art. 135.3). -/
  deudaAutorizadaPorLey : Bool
  deriving Repr

/-- Art. 135.3, tercer párrafo: deuda del conjunto de las Administraciones
Públicas y PIB del Estado. -/
structure Conjunto where
  deudaPublica : Nat
  pibEstado : Nat
  deriving Repr

/-- Art. 135.2: el déficit estructural respeta el margen de la Unión Europea,
si lo hay, y el máximo de la ley orgánica.

INTERPRETACIÓN: los dos párrafos del art. 135.2 imponen dos topes que se
cumplen a la vez. Se rechaza comprobar solo el margen europeo o solo el de la
ley orgánica. -/
def Parametros.deficitDentro (p : Parametros) (c : Cuentas) : Bool :=
  (match p.margenUE with
    | some l => l.respetado c.deficitEstructural c.pib
    | none => true) &&
  (match p.deficitMaximo c.administracion with
    | some l => l.respetado c.deficitEstructural c.pib
    | none => true)

/-- Art. 135: ¿incurren estas cuentas en el incumplimiento?

INTERPRETACIÓN (art. 135.2): "equilibrio presupuestario" de las Entidades
Locales es que los gastos no superen los ingresos. Se rechaza exigir igualdad
exacta, que haría del superávit un incumplimiento. -/
def Reglas.incurre (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto) :
    Incumplimiento → Bool
  | .deficitEstructural => r.sujetasADeficit.contains c.administracion && !p.deficitDentro c
  | .equilibrioLocal =>
      r.sujetasAEquilibrio.contains c.administracion && decide (c.gastos > c.ingresos)
  | .deudaSinAutorizacion =>
      r.deudaConAutorizacion.contains c.administracion && c.emiteDeuda &&
        !c.deudaAutorizadaPorLey
  | .volumenDeuda =>
      r.limiteVolumenDeuda && !p.valorReferenciaDeuda.respetado g.deudaPublica g.pibEstado

/-- Incumplimientos del art. 135 en que incurren las cuentas. -/
def Reglas.incumplimientos (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto) :
    List Incumplimiento :=
  Incumplimiento.todos.filter (r.incurre p c g)

/-- Las cuentas respetan todas las reglas del art. 135. -/
def Reglas.cumple (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto) : Bool :=
  Incumplimiento.todos.all fun i => !r.incurre p c g i

/-- La apreciación de un supuesto excepcional del art. 135.4. -/
structure Apreciacion where
  supuesto : Excepcion
  escapaAlControlDelEstado : Bool
  perjudicaConsiderablemente : Bool
  /-- Órgano que lo aprecia. -/
  por : Organo
  votacion : Votacion
  deriving Repr

/-- Art. 135.4: el supuesto es de los previstos, cumple su calificación si la
tiene, y lo aprecia el órgano competente con la mayoría exigida. -/
def Reglas.excepcionApreciada (r : Reglas) (a : Apreciacion) : Bool :=
  r.excepciones.contains a.supuesto &&
  (!r.excepcionesCualificadas.contains a.supuesto ||
    (a.escapaAlControlDelEstado && a.perjudicaConsiderablemente)) &&
  a.por == r.organoExcepcion &&
  r.mayoriaExcepcion.alcanzada a.votacion

/-- Resultado de validar unas cuentas contra el art. 135. -/
inductive Dictamen where
  | cumple
  /-- Supera límites superables y hay excepción apreciada (art. 135.4). -/
  | amparadoPorExcepcion
  | incumple
  deriving DecidableEq, Repr

/-- Art. 135: validador de unas cuentas. Cumplen; o incumplen solo límites
superables con una excepción apreciada; o incumplen. -/
def Reglas.dictamen (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto)
    (a : Option Apreciacion) : Dictamen :=
  if r.cumple p c g then .cumple
  else if (Incumplimiento.todos.all fun i =>
        !r.incurre p c g i || r.limitesSuperables.contains i) &&
      (match a with
        | some ap => r.excepcionApreciada ap
        | none => false) then .amparadoPorExcepcion
  else .incumple

/-- Art. 135.3, segundo párrafo: crédito con que cuenta el servicio de la
deuda, dado el consignado y el debido por intereses y capital.

INTERPRETACIÓN: "se entenderán siempre incluidos" es una inclusión por
ministerio de la Constitución: el crédito existe por lo debido aunque el
presupuesto consigne menos. Se rechaza tratar la consignación insuficiente
como un incumplimiento más del validador. -/
def Reglas.creditoServicioDeuda (r : Reglas) (consignado debido : Nat) : Nat :=
  if r.servicioDeudaSiempreIncluido then max consignado debido else consignado

/-- Art. 135.3, segundo párrafo: un reparto de pagos respeta la prioridad
absoluta si no se paga nada distinto mientras quede servicio de la deuda
vencido sin pagar. -/
def Reglas.respetaPrioridad (r : Reglas) (servicioVencido pagadoDeuda pagadoOtros : Nat) :
    Bool :=
  !r.prioridadAbsolutaDeuda || pagadoOtros == 0 || decide (pagadoDeuda ≥ servicioVencido)

/-- Art. 135.3, segundo párrafo: ¿cabe enmendar o modificar un crédito del
servicio de la deuda? No mientras se ajuste a las condiciones de la ley de
emisión. -/
def Reglas.creditoDeudaEnmendable (r : Reglas) (seAjustaALeyDeEmision : Bool) : Bool :=
  !(r.creditosDeudaIntangibles && seAjustaALeyDeEmision)

/-- Art. 135.5: la ley orgánica regula todas las materias que el texto le
encarga. -/
def Reglas.leyOrganica135Completa (r : Reglas) (regula : List MateriaLO135) : Bool :=
  r.contenidoLeyOrganica135.all regula.contains

/-! ## Tribunal de Cuentas (art. 136) -/

/-- Art. 136.1: el Tribunal fiscaliza este ámbito. -/
def Reglas.fiscaliza (r : Reglas) (a : Ambito) : Bool :=
  r.ambitoFiscalizacion.any a.dentroDe

/-- Art. 136.2: este ámbito rinde sus cuentas al Tribunal. -/
def Reglas.rindeCuentas (r : Reglas) (a : Ambito) : Bool := r.rindenCuentas.contains a

/-- Art. 136.2: ¿está ya debido el informe, pasados estos años desde el
último? -/
def Reglas.informeDebido (r : Reglas) (aniosDesdeElUltimo : Nat) : Bool :=
  match mesesDe r.periodoInforme with
  | some m => 12 * aniosDesdeElUltimo ≥ m
  | none => false

/-- Art. 136.3: un miembro del Tribunal goza de la garantía si el texto la
extiende y los Jueces la tienen. El estatuto de los Jueces es de otro Título
y se recibe como parámetro. -/
def Reglas.garantiaMiembro (r : Reglas) (juecesTienen : Garantia → Bool) (g : Garantia) :
    Bool :=
  r.garantiasComoJueces.contains g && juecesTienen g

/-- Art. 136.3: una actividad es incompatible para un miembro del Tribunal si
lo es para los Jueces. La lista de los Jueces se recibe como parámetro. -/
def Reglas.incompatibleMiembro {α : Type} (r : Reglas) (incompatibleJueces : α → Bool)
    (x : α) : Bool :=
  r.garantiasComoJueces.contains .incompatibilidades && incompatibleJueces x

/-! ## Consecuencias -/

/-! ### Reservas -/

/-- Una reserva de ley orgánica no la cubre ninguna otra norma, se asimile lo
que se asimile a la ley ordinaria. -/
theorem leyOrganica_solo_leyOrganica (asimiladas : List Norma) (f : Fuente)
    (h : Reserva.leyOrganica.cubre asimiladas f = true) : f.norma = .leyOrganica := by
  simpa [Reserva.cubre] using h

/-- Lo que cubre "mediante ley" cubre también "en virtud de ley". -/
theorem enVirtud_of_ley (asimiladas : List Norma) (f : Fuente)
    (h : Reserva.ley.cubre asimiladas f = true) :
    Reserva.enVirtudDeLey.cubre asimiladas f = true := by
  simp only [Reserva.cubre, Bool.or_eq_true] at *
  exact .inl h

/-- Asimilar más normas a la ley nunca deja sin cobertura lo ya cubierto. -/
theorem cubre_mono (res : Reserva) (as bs : List Norma) (f : Fuente)
    (h : res.cubre as f = true) : res.cubre (as ++ bs) f = true := by
  cases res <;> simp only [Reserva.cubre, Bool.or_eq_true, List.contains_append] at * <;>
    first
      | exact h
      | (rcases h with h | h
         · exact .inl h
         · exact .inr (.inl h))
      | (rcases h with (h | h) | h
         · exact .inl (.inl h)
         · exact .inl (.inr (.inl h))
         · exact .inr h)

/-- El déficit máximo (135.2), el desarrollo de la estabilidad (135.5) y el
Tribunal de Cuentas (136.4) son materia de ley orgánica; los tributos (133.1),
de ley. -/
theorem reservas_vigentes :
    vigente.reservaDe (art 135 2) = some .leyOrganica ∧
    vigente.reservaDe (art 135 5) = some .leyOrganica ∧
    vigente.reservaDe (art 136 4) = some .leyOrganica ∧
    vigente.reservaDe (art 133 1) = some .ley ∧
    vigente.reservaDe (art 133 3) = some .enVirtudDeLey := by decide

/-- Un reglamento sin habilitación legal no puede reservar servicios al sector
público, ni establecer tributos del Estado, ni conceder beneficios fiscales
sobre ellos; con habilitación puede lo último y solo lo último. -/
theorem reglamento_sin_ley :
    vigente.cubre [] (art 128 2) ⟨.reglamento, false⟩ = false ∧
    vigente.cubre [] (art 133 1) ⟨.reglamento, true⟩ = false ∧
    vigente.beneficioFiscalValido [] true ⟨.reglamento, false⟩ = false ∧
    vigente.beneficioFiscalValido [] true ⟨.reglamento, true⟩ = true := by decide

/-! ### Arts. 128-132 -/

/-- La reserva al sector público exige que recaiga sobre recursos o servicios
esenciales, y la intervención de empresas que la exija el interés general. -/
theorem requisitos_128 (asimiladas : List Norma) (a : Adopcion)
    (h : vigente.medidaValida asimiladas a = true) :
    (a.medida = .reservaAlSectorPublico → a.sobreEsenciales = true) ∧
    (a.medida = .intervencionDeEmpresas → a.exigidaPorInteresGeneral = true) := by
  simp only [Reglas.medidaValida, Bool.and_eq_true] at h
  obtain ⟨⟨⟨_, _⟩, h1⟩, h2⟩ := h
  constructor
  · intro hm; rw [hm] at h1; simpa [vigente] using h1
  · intro hm; rw [hm] at h2; simpa [vigente] using h2

/-- Ninguna medida del art. 128.2 vale sin cubrir su reserva de ley, con
cualesquiera reglas. -/
theorem medida_exige_ley (r : Reglas) (asimiladas : List Norma) (a : Adopcion)
    (h : r.medidaValida asimiladas a = true) :
    r.cubre asimiladas (art 128 2) a.fuente = true := by
  simp only [Reglas.medidaValida, Bool.and_eq_true] at h
  exact h.1.1.2

/-- Un plan que no elabora el Gobierno, o sin las previsiones de las
Comunidades Autónomas, no es válido. -/
theorem plan_exige_gobierno_y_previsiones (asimiladas : List Norma) (p : Plan)
    (h : vigente.planValido asimiladas p = true) :
    p.elaboradoPor = .gobierno ∧ p.conPrevisionesAutonomicas = true ∧
    p.conAsesoramiento = true := by
  simp only [Reglas.planValido, Bool.and_eq_true] at h
  obtain ⟨⟨⟨_, h1⟩, h2⟩, h3⟩ := h
  exact ⟨by simpa [vigente] using h1, by simpa [vigente] using h2,
    by simpa [vigente] using h3⟩

/-- La ley no puede sacar del dominio público estatal los bienes que el texto
nombra: lo son con cualquier lista legal, incluso vacía. -/
theorem demanio_necesario (r : Reglas) (ley : List Bien) (b : Bien)
    (h : r.demanioNecesario.contains b = true) :
    r.esDominioPublicoEstatal ley b = true := by
  simp only [Reglas.esDominioPublicoEstatal, h, Bool.true_or]

/-- Las playas y el mar territorial son dominio público sin ley alguna; un
bien que el texto no nombra solo lo es si la ley lo determina. -/
theorem demanio_vigente (n : Nat) :
    vigente.esDominioPublicoEstatal [] .playas = true ∧
    vigente.esDominioPublicoEstatal [] .marTerritorial = true ∧
    vigente.esDominioPublicoEstatal [] (.otro n) = false ∧
    vigente.esDominioPublicoEstatal [.otro n] (.otro n) = true := by
  simp [Reglas.esDominioPublicoEstatal, vigente]

/-- Un régimen legal que omite la inembargabilidad no se ajusta al art. 132.1. -/
example : vigente.regimenDemanialConforme [.inalienabilidad, .imprescriptibilidad] = false ∧
    vigente.regimenDemanialConforme
      [.inembargabilidad, .inalienabilidad, .imprescriptibilidad] = true := by decide

/-! ### Art. 133 -/

/-- Solo el Estado tiene potestad tributaria originaria. -/
theorem originaria_solo_estado (a : Administracion) :
    vigente.potestad a = some .originaria ↔ a = .estado := by
  cases a <;> decide

/-- Toda Administración puede establecer tributos con algún título. -/
theorem toda_administracion_con_potestad (a : Administracion) :
    (vigente.potestad a).isSome = true := by
  cases a <;> decide

/-- El Estado no establece tributos por reglamento, y una Corporación local
puede hacerlo sin ley propia si se ajusta a la Constitución y a las leyes. -/
example :
    vigente.tributoValido [] ⟨.estado, ⟨.reglamento, true⟩, true⟩ = false ∧
    vigente.tributoValido [] ⟨.estado, ⟨.leyOrdinaria, false⟩, true⟩ = true ∧
    vigente.tributoValido [] ⟨.entidadLocal, ⟨.reglamento, false⟩, true⟩ = true ∧
    vigente.tributoValido [] ⟨.entidadLocal, ⟨.reglamento, false⟩, false⟩ = false := by
  decide

/-- Con cualesquiera reglas, quien tiene potestad originaria solo establece
tributos cubriendo la reserva del art. 133.1. -/
theorem originaria_exige_reserva (r : Reglas) (asimiladas : List Norma)
    (e : Establecimiento) (ho : r.potestadOriginaria.contains e.por = true)
    (h : r.tributoValido asimiladas e = true) :
    r.cubre asimiladas (art 133 1) e.fuente = true := by
  simp only [Reglas.tributoValido, Reglas.potestad, ho, ↓reduceIte] at h
  exact h

/-! ### Art. 134 -/

/-- Presentar con tres meses de antelación basta y con dos no. -/
example :
    vigente.presentacionValida ⟨.gobierno, .congreso, 3, [], []⟩ = true ∧
    vigente.presentacionValida ⟨.gobierno, .congreso, 2, [], []⟩ = false ∧
    vigente.presentacionValida ⟨.gobierno, .senado, 4, [], []⟩ = false := by decide

/-- La antelación es monótona: quien presenta antes también cumple. -/
theorem presentacion_mono (r : Reglas) (p : Proyecto) (k : Nat)
    (h : r.presentacionValida p = true) :
    r.presentacionValida { p with mesesAntesDeExpirar := p.mesesAntesDeExpirar + k } = true := by
  simp only [Reglas.presentacionValida, Bool.and_eq_true] at *
  refine ⟨h.1, ?_⟩
  have h2 := h.2
  split at h2
  · simp only [decide_eq_true_eq] at *; omega
  · cases h2

/-- La Ley de Presupuestos nunca crea tributos, lo prevea quien lo prevea, y
los modifica solo con previsión de una ley tributaria sustantiva. -/
theorem presupuestos_y_tributos (previsto : Bool) :
    vigente.efectoAdmisible .crea previsto = false ∧
    vigente.efectoAdmisible .modifica previsto = previsto := by
  cases previsto <;> decide

/-- Un proyecto regular no crea tributos. -/
theorem proyectoRegular_no_crea (p : Proyecto) (h : vigente.proyectoRegular p = true)
    (b : Bool) : (EfectoTributario.crea, b) ∉ p.efectosTributarios := by
  intro hm
  simp only [Reglas.proyectoRegular, Bool.and_eq_true, List.all_eq_true] at h
  have := h.2 _ hm
  rw [(presupuestos_y_tributos b).1] at this
  cases this

/-- Un proyecto regular lo elabora el Gobierno y consigna el importe de los
beneficios fiscales. -/
theorem proyectoRegular_contenido (p : Proyecto) (h : vigente.proyectoRegular p = true) :
    p.elaboradoPor = .gobierno ∧ p.contenido.contains .importeBeneficiosFiscales = true := by
  simp only [Reglas.proyectoRegular, Bool.and_eq_true] at h
  obtain ⟨⟨⟨h1, _⟩, h3⟩, _⟩ := h
  refine ⟨by simpa [vigente] using h1, ?_⟩
  simp only [Reglas.contenidoCompleto, vigente, List.all_cons, List.all_nil,
    Bool.and_eq_true] at h3
  exact h3.2.2.1

/-- Los Presupuestos que cierran un ejercicio no son de un ejercicio
posterior y fueron aprobados alguna vez. -/
theorem alCierre_spec (r : Reglas) (aprob : Nat → Option Nat) (n m : Nat)
    (h : r.alCierre aprob n = some m) : m ≤ n ∧ (aprob m).isSome = true := by
  induction n with
  | zero =>
    simp only [Reglas.alCierre] at h
    split at h
    · cases h; exact ⟨Nat.le_refl _, by assumption⟩
    · cases h
  | succ n ih =>
    simp only [Reglas.alCierre] at h
    split at h
    · cases h; exact ⟨Nat.le_refl _, by assumption⟩
    · split at h
      · have := ih h; exact ⟨by omega, this.2⟩
      · cases h

/-- Con prórroga automática, basta que alguna vez se aprobaran Presupuestos
para que todo ejercicio posterior cierre con Presupuestos. -/
theorem alCierre_isSome (r : Reglas) (aprob : Nat → Option Nat)
    (hp : r.prorrogaAutomatica = true) (k n : Nat) (hk : k ≤ n)
    (ha : (aprob k).isSome = true) : (r.alCierre aprob n).isSome = true := by
  induction n with
  | zero =>
    have : k = 0 := by omega
    subst this
    simp [Reglas.alCierre, ha]
  | succ n ih =>
    by_cases hn : (aprob (n + 1)).isSome = true
    · simp [Reglas.alCierre, hn]
    · have hkn : k ≤ n := by
        rcases Nat.lt_or_eq_of_le hk with h' | h'
        · omega
        · subst h'; exact absurd ha hn
      simp [Reglas.alCierre, hn, hp, ih hkn]

/-- Ausencia de bloqueo (art. 134.4): con prórroga automática, desde que se
aprueban unos Presupuestos hay Presupuestos vigentes todos los días de todos
los ejercicios siguientes, se aprueben o no los nuevos. -/
theorem siempre_hay_presupuestos (r : Reglas) (aprob : Nat → Option Nat)
    (hp : r.prorrogaAutomatica = true) (k n dia : Nat) (hk : k < n)
    (ha : (aprob k).isSome = true) : (r.rigen aprob n dia).isSome = true := by
  obtain ⟨n, rfl⟩ : ∃ n', n = n' + 1 := ⟨n - 1, by omega⟩
  have hc : (r.prorrogados aprob (n + 1)).isSome = true := by
    simp only [Reglas.prorrogados, hp, ite_true]
    exact alCierre_isSome r aprob hp k n (by omega) ha
  simp only [Reglas.rigen]
  split
  · split
    · rfl
    · exact hc
  · exact hc

/-- En el texto vigente nunca hay bloqueo presupuestario. -/
theorem siempre_hay_presupuestos_vigente (aprob : Nat → Option Nat) (k n dia : Nat)
    (hk : k < n) (ha : (aprob k).isSome = true) :
    (vigente.rigen aprob n dia).isSome = true :=
  siempre_hay_presupuestos vigente aprob rfl k n dia hk ha

/-- Sin prórroga automática sí habría bloqueo: un ejercicio cuya Ley de
Presupuestos no se aprueba quedaría sin Presupuestos. -/
theorem sin_prorroga_bloqueo (r : Reglas) (aprob : Nat → Option Nat)
    (hp : r.prorrogaAutomatica = false) (n dia : Nat) (ha : aprob n = none) :
    r.rigen aprob n dia = none := by
  cases n <;> simp [Reglas.rigen, Reglas.prorrogados, ha, hp]

/-- Aprobada la Ley antes del primer día del ejercicio, rigen los nuevos
Presupuestos desde ese día y no hay prórroga. -/
theorem aprobados_a_tiempo (r : Reglas) (aprob : Nat → Option Nat) (n dia : Nat)
    (ha : aprob n = some 0) : r.rigen aprob n dia = some n := by
  simp [Reglas.rigen, ha]

/-- Los Presupuestos que rigen un día son los propios o unos anteriores ya
aprobados, nunca unos futuros. -/
theorem rigen_spec (r : Reglas) (aprob : Nat → Option Nat) (n dia m : Nat)
    (h : r.rigen aprob n dia = some m) : m ≤ n ∧ (aprob m).isSome = true := by
  have hpr : ∀ m, r.prorrogados aprob n = some m → m ≤ n ∧ (aprob m).isSome = true := by
    intro m hm
    cases n with
    | zero => simp [Reglas.prorrogados] at hm
    | succ n =>
      simp only [Reglas.prorrogados] at hm
      split at hm
      · have := alCierre_spec r aprob n m hm; exact ⟨by omega, this.2⟩
      · cases hm
  simp only [Reglas.rigen] at h
  split at h
  · rename_i a heq
    split at h
    · cases h; exact ⟨Nat.le_refl _, by simp [heq]⟩
    · exact hpr m h
  · exact hpr m h

/-- Prórroga encadenada: aprobados solo los Presupuestos del ejercicio 0, y
los del ejercicio 2 el día 100, el ejercicio 1 y los primeros 99 días del 2
se rigen por los del ejercicio 0. -/
example :
    let aprob : Nat → Option Nat := fun n =>
      if n = 0 then some 0 else if n = 2 then some 100 else none
    vigente.rigen aprob 1 200 = some 0 ∧ vigente.rigen aprob 2 99 = some 0 ∧
    vigente.rigen aprob 2 100 = some 2 ∧ vigente.rigen aprob 3 1 = some 2 := by decide

/-- Con conformidad del Gobierno toda iniciativa es tramitable, con
cualesquiera reglas. -/
theorem tramitable_con_conformidad (r : Reglas) (i : Iniciativa)
    (h : i.conformidad = true) : r.tramitable i = true := by
  simp [Reglas.tramitable, h]

/-- Una iniciativa que ni aumenta el gasto ni disminuye los ingresos no
necesita conformidad. -/
theorem tramitable_neutral (r : Reglas) (i : Iniciativa) (h : i.altera = false) :
    r.tramitable i = true := by
  simp [Reglas.tramitable, h]

/-- En el texto vigente, una proposición o enmienda que aumenta créditos o
disminuye ingresos se tramita si y solo si el Gobierno da su conformidad. -/
theorem veto_presupuestario (i : Iniciativa) (hc : i.clase ≠ .proyectoDeLey)
    (ha : i.altera = true) : vigente.tramitable i = i.conformidad := by
  have : vigente.sujetasAConformidad.contains i.clase = true := by
    cases hcl : i.clase <;> first | exact absurd hcl hc | decide
  simp only [Reglas.tramitable, this, ha, Bool.and_self, Bool.not_true, Bool.false_or]

/-- Los proyectos de ley del Gobierno no necesitan conformidad (art. 134.6) y,
aprobados los Presupuestos, pueden alterar gasto e ingresos (art. 134.5). -/
theorem proyecto_del_gobierno (i : Iniciativa) (hc : i.clase = .proyectoDeLey) :
    vigente.tramitable i = true ∧ vigente.habilitadaTrasAprobacion true i = true := by
  simp [Reglas.tramitable, Reglas.habilitadaTrasAprobacion, vigente, hc]

/-! ### Art. 135 -/

/-- Monotonía: si una magnitud respeta un límite, toda magnitud menor también. -/
theorem Limite.respetado_mono (l : Limite) (m m' pib : Nat) (hm : m' ≤ m)
    (h : l.respetado m pib = true) : l.respetado m' pib = true := by
  simp only [Limite.respetado, decide_eq_true_eq] at *
  exact Nat.le_trans (Nat.mul_le_mul_right _ hm) h

/-- Monotonía en el PIB: con más PIB, la misma magnitud sigue dentro. -/
theorem Limite.respetado_mono_pib (l : Limite) (m pib pib' : Nat) (hp : pib ≤ pib')
    (h : l.respetado m pib = true) : l.respetado m pib' = true := by
  simp only [Limite.respetado, decide_eq_true_eq] at *
  exact Nat.le_trans h (Nat.mul_le_mul_left _ hp)

/-- Reducir el déficit estructural nunca saca del límite. -/
theorem deficitDentro_mono (p : Parametros) (c : Cuentas) (d : Nat)
    (hd : d ≤ c.deficitEstructural) (h : p.deficitDentro c = true) :
    p.deficitDentro { c with deficitEstructural := d } = true := by
  simp only [Parametros.deficitDentro, Bool.and_eq_true] at *
  obtain ⟨h1, h2⟩ := h
  constructor
  · split at h1
    · exact Limite.respetado_mono _ _ _ _ hd h1
    · rfl
  · split at h2
    · exact Limite.respetado_mono _ _ _ _ hd h2
    · rfl

/-- Monotonía del validador: unas cuentas que cumplen siguen cumpliendo si se
reduce su déficit estructural, con cualesquiera reglas y parámetros. -/
theorem cumple_mono (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto) (d : Nat)
    (hd : d ≤ c.deficitEstructural) (h : r.cumple p c g = true) :
    r.cumple p { c with deficitEstructural := d } g = true := by
  simp only [Reglas.cumple, Incumplimiento.todos, List.all_cons, List.all_nil,
    Reglas.incurre, Bool.and_eq_true, Bool.and_true, Bool.not_eq_true',
    Bool.and_eq_false_iff, Bool.not_eq_false'] at *
  obtain ⟨h1, h2, h3, h4⟩ := h
  refine ⟨?_, h2, h3, h4⟩
  rcases h1 with h1 | h1
  · exact .inl h1
  · exact .inr (deficitDentro_mono p c d hd h1)

/-- Unas cuentas que cumplen no necesitan excepción: el dictamen no depende de
la apreciación. -/
theorem dictamen_cumple (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto)
    (a : Option Apreciacion) (h : r.cumple p c g = true) : r.dictamen p c g a = .cumple := by
  simp [Reglas.dictamen, h]

/-- El amparo de la excepción exige una apreciación válida: sin ella, o sin la
mayoría exigida, el dictamen nunca es `amparadoPorExcepcion`. -/
theorem amparo_exige_apreciacion (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto)
    (a : Option Apreciacion) (h : r.dictamen p c g a = .amparadoPorExcepcion) :
    ∃ ap, a = some ap ∧ r.excepcionApreciada ap = true ∧
      r.mayoriaExcepcion.alcanzada ap.votacion = true := by
  cases a with
  | none =>
    by_cases hc : r.cumple p c g = true <;> simp [Reglas.dictamen, hc] at h
  | some ap =>
    by_cases hap : r.excepcionApreciada ap = true
    · refine ⟨ap, rfl, hap, ?_⟩
      simp only [Reglas.excepcionApreciada, Bool.and_eq_true] at hap
      exact hap.2
    · rw [Bool.not_eq_true] at hap
      by_cases hc : r.cumple p c g = true <;> simp [Reglas.dictamen, hc, hap] at h

/-- En el texto vigente, superar los límites solo queda amparado si más de la
mitad de los miembros del Congreso apreció el supuesto. -/
theorem amparo_exige_mayoria_absoluta (p : Parametros) (c : Cuentas) (g : Conjunto)
    (a : Option Apreciacion) (h : vigente.dictamen p c g a = .amparadoPorExcepcion) :
    ∃ ap, a = some ap ∧ ap.por = .congreso ∧ 2 * ap.votacion.aFavor > ap.votacion.miembros := by
  obtain ⟨ap, rfl, hap, hm⟩ := amparo_exige_apreciacion vigente p c g a h
  refine ⟨ap, rfl, ?_, by simpa [vigente] using hm⟩
  simp only [Reglas.excepcionApreciada, Bool.and_eq_true] at hap
  simpa [vigente] using hap.1.2

/-- Sin apreciación del Congreso no hay amparo. -/
theorem sin_apreciacion (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto) :
    r.dictamen p c g none ≠ .amparadoPorExcepcion := by
  intro h
  obtain ⟨ap, hap, _⟩ := amparo_exige_apreciacion r p c g none h
  cases hap

/-- La excepción no dispensa de lo que no es límite superable: unas cuentas
que incurren en un incumplimiento no superable incumplen, se aprecie lo que
se aprecie. -/
theorem no_superable_incumple (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto)
    (a : Option Apreciacion) (i : Incumplimiento) (hi : r.incurre p c g i = true)
    (hs : r.limitesSuperables.contains i = false) : r.dictamen p c g a = .incumple := by
  have hmem : i ∈ Incumplimiento.todos := by cases i <;> simp [Incumplimiento.todos]
  have h1 : r.cumple p c g = false := by
    rw [Bool.eq_false_iff]
    intro hc
    simp only [Reglas.cumple, List.all_eq_true] at hc
    have := hc i hmem
    rw [hi] at this
    exact absurd this (by decide)
  have h2 : (Incumplimiento.todos.all fun i =>
      !r.incurre p c g i || r.limitesSuperables.contains i) = false := by
    rw [Bool.eq_false_iff]
    intro hc
    simp only [List.all_eq_true] at hc
    have := hc i hmem
    rw [hi, hs] at this
    exact absurd this (by decide)
  unfold Reglas.dictamen
  rw [h1, h2]
  simp

/-- En el texto vigente la excepción no ampara ni la deuda emitida sin
autorización por ley ni el desequilibrio de una Entidad Local. -/
theorem no_dispensables (p : Parametros) (c : Cuentas) (g : Conjunto)
    (a : Option Apreciacion)
    (h : vigente.incurre p c g .deudaSinAutorizacion = true ∨
      vigente.incurre p c g .equilibrioLocal = true) :
    vigente.dictamen p c g a = .incumple := by
  rcases h with h | h
  · exact no_superable_incumple vigente p c g a _ h (by decide)
  · exact no_superable_incumple vigente p c g a _ h (by decide)

/-- Una catástrofe natural apreciada por 176 de 350 ampara un déficit
excesivo; con 175 votos no, y tampoco si la aprecia el Senado. Las cifras de
los parámetros y de la Cámara son de ejemplo. -/
example :
    let p : Parametros := ⟨some ⟨3, 100⟩, ⟨2, 100⟩, ⟨1, 100⟩, ⟨60, 100⟩⟩
    let c : Cuentas := ⟨.estado, 1000, 50, 0, 0, true, true⟩
    let g : Conjunto := ⟨500, 1000⟩
    vigente.incumplimientos p c g = [.deficitEstructural] ∧
    vigente.dictamen p c g none = .incumple ∧
    vigente.dictamen p c g
      (some ⟨.catastrofeNatural, false, false, .congreso, ⟨350, 350, 176, 174⟩⟩) =
        .amparadoPorExcepcion ∧
    vigente.dictamen p c g
      (some ⟨.catastrofeNatural, false, false, .congreso, ⟨350, 350, 175, 175⟩⟩) =
        .incumple ∧
    vigente.dictamen p c g
      (some ⟨.catastrofeNatural, false, false, .senado, ⟨350, 350, 300, 50⟩⟩) =
        .incumple ∧
    vigente.dictamen p { c with deficitEstructural := 20 } g none = .cumple := by decide

/-- Art. 135.3, tercer párrafo: una deuda del conjunto de las Administraciones
por encima del valor de referencia es un incumplimiento en el texto vigente, y
deja de serlo si una enmienda suprime el límite. Las cifras son de ejemplo. -/
example :
    let p : Parametros := ⟨some ⟨3, 100⟩, ⟨2, 100⟩, ⟨1, 100⟩, ⟨60, 100⟩⟩
    let c : Cuentas := ⟨.estado, 1000, 0, 0, 0, false, false⟩
    let g : Conjunto := ⟨700, 1000⟩
    vigente.incumplimientos p c g = [.volumenDeuda] ∧
    vigente.dictamen p c g none = .incumple ∧
    ({ vigente with limiteVolumenDeuda := false }).incumplimientos p c g = [] ∧
    ({ vigente with limiteVolumenDeuda := false }).dictamen p c g none = .cumple := by decide

/-- Art. 135.3, tercer párrafo: sin el límite en las reglas, ninguna cuenta
incurre en exceso de volumen de deuda. -/
theorem sin_limite_de_deuda (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto)
    (h : r.limiteVolumenDeuda = false) : r.incurre p c g .volumenDeuda = false := by
  simp [Reglas.incurre, h]

/-- Art. 135.3, tercer párrafo: con el límite, se incurre exactamente cuando
la deuda del conjunto supera el valor de referencia. -/
theorem con_limite_de_deuda (r : Reglas) (p : Parametros) (c : Cuentas) (g : Conjunto)
    (h : r.limiteVolumenDeuda = true) :
    r.incurre p c g .volumenDeuda =
      !p.valorReferenciaDeuda.respetado g.deudaPublica g.pibEstado := by
  simp [Reglas.incurre, h]

/-- Art. 134.1: las Cortes aprueban los Presupuestos por ley ordinaria; si una
enmienda les quita el examen y la enmienda, la aprobación deja de ser la del
art. 134.1. -/
example :
    vigente.aprobacionValida .cortesGenerales .leyOrdinaria = true ∧
    vigente.aprobacionValida .gobierno .leyOrdinaria = false ∧
    ({ vigente with funcionesCortes := [.aprobacion] }).aprobacionValida
      .cortesGenerales .leyOrdinaria = false := by decide

/-- Una emergencia extraordinaria solo vale si escapa al control del Estado y
perjudica considerablemente; a la recesión no se le pide. -/
example :
    vigente.excepcionApreciada
      ⟨.emergenciaExtraordinaria, true, false, .congreso, ⟨10, 10, 6, 4⟩⟩ = false ∧
    vigente.excepcionApreciada
      ⟨.emergenciaExtraordinaria, true, true, .congreso, ⟨10, 10, 6, 4⟩⟩ = true ∧
    vigente.excepcionApreciada
      ⟨.recesionEconomica, false, false, .congreso, ⟨10, 10, 6, 4⟩⟩ = true := by decide

/-- Una Entidad Local no tiene límite de déficit estructural, sino equilibrio:
incumple si gasta más de lo que ingresa, y no le alcanza la autorización por
ley del art. 135.3. -/
example :
    let p : Parametros := ⟨none, ⟨2, 100⟩, ⟨1, 100⟩, ⟨60, 100⟩⟩
    let g : Conjunto := ⟨500, 1000⟩
    vigente.incumplimientos p ⟨.entidadLocal, 100, 90, 11, 10, true, false⟩ g =
      [.equilibrioLocal] ∧
    vigente.cumple p ⟨.entidadLocal, 100, 90, 10, 10, true, false⟩ g = true := by decide

/-- El servicio de la deuda tiene siempre crédito por lo debido, se consigne
lo que se consigne. -/
theorem credito_deuda_suficiente (consignado debido : Nat) :
    vigente.creditoServicioDeuda consignado debido ≥ debido := by
  simp only [Reglas.creditoServicioDeuda, vigente, ite_true]
  exact Nat.le_max_right _ _

/-- Prioridad absoluta: en el texto vigente, si se paga algo distinto de la
deuda es que el servicio vencido está pagado entero. -/
theorem prioridad_absoluta (vencido pagadoDeuda otros : Nat)
    (h : vigente.respetaPrioridad vencido pagadoDeuda otros = true) (ho : otros > 0) :
    pagadoDeuda ≥ vencido := by
  simp only [Reglas.respetaPrioridad, vigente, Bool.not_true, Bool.false_or,
    Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  omega

/-- Los créditos de la deuda no se enmiendan mientras se ajusten a la ley de
emisión; si dejan de ajustarse, sí. -/
theorem creditos_deuda (ajustado : Bool) :
    vigente.creditoDeudaEnmendable ajustado = !ajustado := by
  cases ajustado <;> decide

/-- Una ley orgánica que omite la metodología del déficit estructural no
agota el encargo del art. 135.5. -/
example : vigente.leyOrganica135Completa [.desarrolloPrincipios,
    .participacionOrganosCoordinacion, .distribucionLimites, .supuestosExcepcionales,
    .correccionDesviaciones, .responsabilidadPorIncumplimiento] = false := by decide

/-! ### Art. 136 -/

/-- El Tribunal fiscaliza todos los ámbitos, y todo ámbito que le rinde
cuentas está entre los que fiscaliza. -/
theorem fiscaliza_todo (a : Ambito) :
    vigente.fiscaliza a = true ∧ (vigente.rindeCuentas a = true → vigente.fiscaliza a = true) := by
  cases a <;> decide

/-- Lectura literal: el sector público no estatal se fiscaliza pero el art.
136.2 no le impone rendir cuentas al Tribunal. -/
theorem sector_publico_no_rinde : vigente.fiscaliza .sectorPublico = true ∧
    vigente.rindeCuentas .sectorPublico = false := by decide

/-- Las incompatibilidades de los miembros del Tribunal son exactamente las
de los Jueces, sean las que sean. -/
theorem incompatibilidades_como_jueces {α : Type} (incompatibleJueces : α → Bool) (x : α) :
    vigente.incompatibleMiembro incompatibleJueces x = incompatibleJueces x := by
  simp [Reglas.incompatibleMiembro, vigente]

/-- Las tres garantías se extienden: un miembro del Tribunal tiene cada una
si y solo si la tienen los Jueces. -/
theorem garantias_como_jueces (juecesTienen : Garantia → Bool) (g : Garantia) :
    vigente.garantiaMiembro juecesTienen g = juecesTienen g := by
  cases g <;> simp [Reglas.garantiaMiembro, vigente]

/-- El informe es anual: debido al año, no antes. -/
example : vigente.informeDebido 1 = true ∧ vigente.informeDebido 0 = false := by decide

/-! ## Invariantes -/

/-- Propiedades del Título VII que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "potestad_originaria_exclusiva"
    descripcion := "Hay potestad tributaria originaria y nadie la tiene a la vez \
      originaria y derivada."
    articulos := [art 133 1, art 133 2]
    vale := fun r => !r.potestadOriginaria.isEmpty &&
      r.potestadOriginaria.all (!r.potestadDerivada.contains ·) },
  { nombre := "tributos_por_ley"
    descripcion := "La potestad originaria se ejerce mediante ley y los beneficios \
      fiscales descansan en una ley."
    articulos := [art 133 1, art 133 3]
    vale := fun r => r.reservaDe (art 133 1) == some .ley &&
      (r.reservaDe (art 133 3)).isSome },
  { nombre := "beneficios_fiscales_consignados"
    descripcion := "Los beneficios fiscales sujetos a reserva de ley figuran en el \
      contenido de los Presupuestos."
    articulos := [art 133 3, art 134 2]
    vale := fun r => (r.reservaDe (art 133 3)).isNone ||
      r.contenidoPresupuestos.contains .importeBeneficiosFiscales },
  { nombre := "elabora_distinto_de_aprueba"
    descripcion := "Quien elabora los Presupuestos no es quien los aprueba, y las \
      Cortes conservan la aprobación."
    articulos := [art 134 1]
    vale := fun r => r.elaboraPresupuestos != r.apruebaPresupuestos &&
      r.funcionesCortes.contains .aprobacion },
  { nombre := "limite_de_deuda"
    descripcion := "El volumen de deuda pública del conjunto de las \
      Administraciones tiene límite constitucional."
    articulos := [art 135 3]
    vale := fun r => r.limiteVolumenDeuda },
  { nombre := "presentacion_dentro_del_ejercicio"
    descripcion := "La antelación de la presentación se mide en meses y cabe dentro \
      de la vigencia de los Presupuestos anteriores."
    articulos := [art 134 2, art 134 3]
    vale := fun r => match mesesDe r.antelacionPresentacion, mesesDe r.vigenciaPresupuestos with
      | some a, some v => decide (0 < a ∧ a < v)
      | _, _ => false },
  { nombre := "sin_bloqueo_presupuestario"
    descripcion := "Si la Ley de Presupuestos no se aprueba, siguen rigiendo los \
      anteriores."
    articulos := [art 134 4]
    vale := fun r => r.prorrogaAutomatica &&
      (r.rigen (fun n => if n = 0 then some 0 else none) 3 1).isSome },
  { nombre := "conformidad_no_ata_al_gobierno"
    descripcion := "La conformidad la da quien elabora los Presupuestos y no se \
      exige a su propia iniciativa."
    articulos := [art 134 1, art 134 5, art 134 6]
    vale := fun r => r.organoConformidad == r.elaboraPresupuestos &&
      r.iniciativaGobiernoTrasAprobacion.all (!r.sujetasAConformidad.contains ·) },
  { nombre := "presupuestos_no_crean_tributos"
    descripcion := "La Ley de Presupuestos no crea tributos y solo los modifica con \
      previsión de una ley tributaria sustantiva."
    articulos := [art 134 7, art 133 1]
    vale := fun r => !r.efectoAdmisible .crea true && !r.efectoAdmisible .modifica false &&
      r.efectoAdmisible .modifica true },
  { nombre := "estabilidad_con_regla"
    descripcion := "Toda Administración sujeta a estabilidad tiene exactamente una \
      regla: límite de déficit estructural o equilibrio."
    articulos := [art 135 1, art 135 2]
    vale := fun r => r.estabilidadVincula.all fun a =>
      r.sujetasADeficit.contains a != r.sujetasAEquilibrio.contains a },
  { nombre := "excepcion_solo_limites"
    descripcion := "La excepción solo permite superar el déficit estructural y el \
      volumen de deuda, no la autorización legal de la deuda ni el equilibrio local."
    articulos := [art 135 3, art 135 4]
    vale := fun r => r.limitesSuperables.all
      ([Incumplimiento.deficitEstructural, .volumenDeuda].contains ·) },
  { nombre := "excepcion_por_mayoria_absoluta"
    descripcion := "La excepción la aprecia el Congreso con una mayoría que exige al \
      menos la absoluta, y sus supuestos cualificados son supuestos previstos."
    articulos := [art 135 4]
    vale := fun r => r.organoExcepcion == .congreso &&
      r.mayoriaExcepcion.exigeAlMenos .absoluta &&
      r.excepcionesCualificadas.all r.excepciones.contains },
  { nombre := "estabilidad_por_ley_organica"
    descripcion := "El déficit máximo y el desarrollo de la estabilidad son materia \
      de ley orgánica, que regula también los supuestos excepcionales."
    articulos := [art 135 2, art 135 5]
    vale := fun r => r.reservaDe (art 135 2) == some .leyOrganica &&
      r.reservaDe (art 135 5) == some .leyOrganica &&
      r.contenidoLeyOrganica135.contains .supuestosExcepcionales },
  { nombre := "deuda_protegida"
    descripcion := "El servicio de la deuda tiene crédito, prioridad de pago y \
      créditos no enmendables mientras se ajusten a la ley de emisión."
    articulos := [art 135 3]
    vale := fun r => decide (r.creditoServicioDeuda 0 1 ≥ 1) && !r.respetaPrioridad 1 0 1 &&
      !r.creditoDeudaEnmendable true },
  { nombre := "demanio_necesario"
    descripcion := "El dominio público estatal tiene un mínimo que no depende de la \
      ley y un régimen con principios."
    articulos := [art 132 1, art 132 2]
    vale := fun r => !r.demanioNecesario.isEmpty && !r.principiosDemaniales.isEmpty &&
      r.demanioNecesario.all (r.esDominioPublicoEstatal []) },
  { nombre := "quien_rinde_es_fiscalizado"
    descripcion := "Todo ámbito que rinde cuentas al Tribunal de Cuentas está entre \
      los que fiscaliza."
    articulos := [art 136 1, art 136 2]
    vale := fun r => r.rindenCuentas.all r.fiscaliza },
  { nombre := "fiscalizador_de_las_cortes"
    descripcion := "El Tribunal de Cuentas depende del órgano que aprueba los \
      Presupuestos, le remite su informe y se regula por ley orgánica."
    articulos := [art 134 1, art 136 1, art 136 2, art 136 4]
    vale := fun r => r.fiscalizadorDependeDe == r.apruebaPresupuestos &&
      r.destinatarioInforme == r.fiscalizadorDependeDe &&
      r.reservaDe (art 136 4) == some .leyOrganica }
]

/-- El texto vigente cumple todos los invariantes del Título VII. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 128 1, .declarativo "Principio de textura abierta: subordinación de toda la \
    riqueza al interés general, sin condición ni procedimiento evaluable."⟩,
  ⟨art 128 2, .formalizado [``Reglas.iniciativaPublica, ``Reglas.medidaValida]⟩,
  ⟨art 129 1, .declarativo "Mandato al legislador sobre formas de participación; se \
    registra la reserva de ley." [``Reglas.reservas, ``Reglas.reservaDe]⟩,
  ⟨art 129 2, .declarativo "Mandatos de promoción y fomento a los poderes públicos, \
    sin contenido evaluable."⟩,
  ⟨art 130 1, .declarativo "Mandato de atención a los sectores económicos; se \
    registran los sectores nombrados." [``Reglas.sectoresPreferentes]⟩,
  ⟨art 130 2, .declarativo "Mandato de tratamiento especial a las zonas de montaña, \
    sin contenido evaluable."⟩,
  ⟨art 131 1, .formalizado [``Reglas.finesPlanificacion, ``Reglas.planValido]⟩,
  ⟨art 131 2, .formalizado [``Reglas.elaboraPlanificacion, ``Reglas.planValido]⟩,
  ⟨art 132 1, .formalizado [``Reglas.principiosDemaniales,
    ``Reglas.regimenDemanialConforme]⟩,
  ⟨art 132 2, .formalizado [``Reglas.demanioNecesario, ``Reglas.esDominioPublicoEstatal]⟩,
  ⟨art 132 3, .declarativo "Mandato al legislador sobre el Patrimonio del Estado y el \
    Patrimonio Nacional; se registra la reserva de ley."
    [``Reglas.reservas, ``Reglas.reservaDe]⟩,
  ⟨art 133 1, .formalizado [``Reglas.potestad, ``Reglas.tributoValido]⟩,
  ⟨art 133 2, .formalizado [``Reglas.potestad, ``Reglas.tributoValido]⟩,
  ⟨art 133 3, .formalizado [``Reglas.beneficioFiscalValido]⟩,
  ⟨art 133 4, .formalizado [``Reglas.gastoValido]⟩,
  ⟨art 134 1, .formalizado [``Reglas.proyectoRegular, ``Reglas.aprobacionValida]⟩,
  ⟨art 134 2, .formalizado [``Reglas.vigenciaPresupuestos, ``Reglas.contenidoCompleto]⟩,
  ⟨art 134 3, .formalizado [``Reglas.presentacionValida]⟩,
  ⟨art 134 4, .formalizado [``Reglas.alCierre, ``Reglas.rigen,
    ``siempre_hay_presupuestos]⟩,
  ⟨art 134 5, .formalizado [``Reglas.habilitadaTrasAprobacion]⟩,
  ⟨art 134 6, .formalizado [``Reglas.tramitable]⟩,
  ⟨art 134 7, .formalizado [``Reglas.efectoAdmisible]⟩,
  ⟨art 135 1, .declarativo "Principio de estabilidad presupuestaria; sus reglas \
    evaluables están en los apartados 2 a 4. Se registra a quién vincula."
    [``Reglas.estabilidadVincula]⟩,
  ⟨art 135 2, .formalizado [``Parametros.deficitDentro, ``Reglas.incurre,
    ``Reglas.dictamen]⟩,
  ⟨art 135 3, .formalizado [``Reglas.incurre, ``Reglas.limiteVolumenDeuda,
    ``Reglas.creditoServicioDeuda,
    ``Reglas.respetaPrioridad, ``Reglas.creditoDeudaEnmendable]⟩,
  ⟨art 135 4, .formalizado [``Reglas.excepcionApreciada, ``Reglas.dictamen]⟩,
  ⟨art 135 5, .formalizado [``Reglas.contenidoLeyOrganica135,
    ``Reglas.leyOrganica135Completa]⟩,
  ⟨art 135 6, .declarativo "Mandato a las Comunidades Autónomas de aplicar el \
    principio según sus Estatutos; se registra el destinatario."
    [``Reglas.aplicanEstabilidad]⟩,
  ⟨art 136 1, .formalizado [``Reglas.fiscalizadorSupremo, ``Reglas.fiscaliza,
    ``Reglas.fiscalizadorDependeDe]⟩,
  ⟨art 136 2, .formalizado [``Reglas.rindeCuentas, ``Reglas.informeDebido]⟩,
  ⟨art 136 3, .formalizado [``Reglas.garantiaMiembro, ``Reglas.incompatibleMiembro]⟩,
  ⟨art 136 4, .formalizado [``Reglas.reservas, ``Reglas.reservaDe]⟩
]

#guard coberturaCompleta (articulos 128 136) cobertura

end CE78.TituloVII
