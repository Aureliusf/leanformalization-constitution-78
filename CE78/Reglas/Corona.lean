import CE78.Constitucion
import CE78.Texto

/-!
# Título II. De la Corona (arts. 56–65)

Las consultas reciben la Constitución para poder evaluar también una enmienda.
Los datos de parentesco y los hechos que reconocen las Cortes son entradas.
-/

namespace CE78.Reglas.Corona

open CE78 CE78.Texto

/-! ## Sucesión -/

/-- Art. 57.1: sexos que distingue la regla de preferencia. -/
inductive Sexo where
  | varon | mujer
  deriving Repr, DecidableEq

/-- Arts. 59.4 y 60.1: la tutela testamentaria exige nacionalidad de nacimiento. -/
inductive Nacionalidad where
  | espanolaDeNacimiento | espanolaAdquirida | extranjera
  deriving Repr, DecidableEq

/-- Arts. 57.1, 59.4 y 60.1: datos de una persona. El identificador distingue
personas con iguales datos sucesorios.

INTERPRETACIÓN: la numeración de las líneas ya incorpora la primogenitura y
la representación. No se reconstruye la genealogía a partir de la edad. -/
structure Persona where
  id : Nat
  linea : Nat
  grado : Nat
  sexo : Sexo
  edad : Nat
  nacionalidad : Nacionalidad
  deriving Repr, DecidableEq

/-- Art. 57.1: orden lexicográfico por línea, grado, preferencia por sexo y
edad decreciente. El signo negativo invierte la edad sin acotarla.

INTERPRETACIÓN: al suprimir la preferencia del varón se compara directamente
la edad en el mismo grado, sin introducir una preferencia por la mujer. -/
def claveSucesoria (c : Constitucion) (p : Persona) : List Int :=
  [p.linea, p.grado, if c.corona.preferenciaVaron && p.sexo == .mujer then 1 else 0,
   -(p.edad : Int)]

/-- Art. 57.1: precedencia no estricta, incluidos los empates. -/
abbrev precede (c : Constitucion) (p q : Persona) : Prop :=
  claveSucesoria c p ≤ claveSucesoria c q

/-- Art. 57.1: siempre se pueden comparar dos aspirantes. -/
theorem ordenTotal (c : Constitucion) (p q : Persona) :
    precede c p q ∨ precede c q p :=
  Std.Total.total (r := (· ≤ ·)) (claveSucesoria c p) (claveSucesoria c q)

/-- Art. 57.1: mínimo entre los sucesores de Don Juan Carlos I con derecho.

INTERPRETACIÓN: a igualdad de las cuatro claves se devuelve el primer mínimo
de la lista. El identificador no da preferencia jurídica ni resuelve las
dudas reservadas a ley orgánica por el art. 57.5. -/
def sucesor (c : Constitucion) (ps : List Persona) (h : ps ≠ []) : Persona :=
  ps.minOn (claveSucesoria c) h

/-- Art. 57.1: el sucesor pertenece a la lista de aspirantes. -/
theorem sucesorPertenece (c : Constitucion) (ps : List Persona) (h : ps ≠ []) :
    sucesor c ps h ∈ ps :=
  List.minOn_mem

/-- Art. 57.1: ningún aspirante aventaja al elegido. -/
theorem sucesorMinimo (c : Constitucion) (ps : List Persona) (h : ps ≠ [])
    (p : Persona) (hp : p ∈ ps) : precede c (sucesor c ps h) p :=
  List.apply_minOn_le_of_mem hp

/-- Art. 57.1: en la misma línea y grado el texto vigente antepone al varón
incluso si es más joven. -/
theorem preferenciaVigente (p : Persona) (edadVaron edadMujer : Nat) :
    claveSucesoria vigente { p with sexo := .varon, edad := edadVaron } <
    claveSucesoria vigente { p with sexo := .mujer, edad := edadMujer } := by
  have h : vigente.corona.preferenciaVaron = true := by decide
  simp [claveSucesoria, h]
  exact List.Lex.rel (by decide)

/-- Art. 57.4: matrimonio de una persona con derecho a la sucesión y
prohibiciones expresas existentes al contraerlo. -/
structure Matrimonio where
  prohibicionRey : Bool
  prohibicionCortes : Bool
  deriving Repr

/-- Art. 57.4: se examinan los matrimonios propios y de los ascendientes.

INTERPRETACIÓN: se requieren ambas prohibiciones para el mismo matrimonio.
No basta la de uno solo de los órganos ni se suman prohibiciones distintas. -/
def excluido (propios deAscendientes : List Matrimonio) : Bool :=
  (propios ++ deAscendientes).any fun m => m.prohibicionRey && m.prohibicionCortes

/-- Art. 57.3: provisión hereditaria o por las Cortes Generales. -/
inductive Sucesion where
  | hereditaria (persona : Persona)
  | porCortes
  deriving Repr, DecidableEq

/-- Arts. 57.1, 57.3 y 57.4: la lista comprende todas las líneas llamadas
en Derecho, una vez aplicadas las exclusiones. -/
def proveerSucesion (c : Constitucion) (aspirantes : List Persona) : Sucesion :=
  if h : aspirantes = [] then .porCortes else .hereditaria (sucesor c aspirantes h)

/-- Art. 57.5: asuntos sucesorios reservados a ley orgánica. -/
inductive AsuntoSucesorio where
  | abdicacion | renuncia | dudaDeHecho | dudaDeDerecho
  deriving Repr, DecidableEq

/-- Arts. 57.5 y 81.2: todos estos asuntos se resuelven por ley orgánica.
Se exige su mayoría en la votación final de conjunto del Congreso. -/
def mayoriaLeySucesoria (c : Constitucion) (_asunto : AsuntoSucesorio) : Mayoria :=
  c.cortes.mayoriaLeyOrganica

/-! ## Consorte y Regencia -/

/-- Art. 58: la única función constitucional que puede asumir el consorte
es la Regencia, si le corresponde conforme al art. 59. -/
def permiteAlConsorte (esRegencia leCorresponde : Bool) : Bool :=
  esRegencia && leCorresponde

/-- Arts. 12 y 59.4: se exige nacionalidad española y mayoría de edad. -/
def puedeRegir (c : Constitucion) (p : Persona) : Bool :=
  p.nacionalidad != .extranjera && p.edad ≥ c.corona.mayoriaEdad

/-- Arts. 12 y 59.4: la mayoría de edad se alcanza a los dieciocho años. -/
theorem edadRegenteVigente {p : Persona} (h : puedeRegir vigente p) : 18 ≤ p.edad := by
  have edad : vigente.corona.mayoriaEdad = 18 := by decide
  simp [puedeRegir, edad] at h
  omega

/-- Arts. 59.1–3: título por el que se ejerce la Regencia. -/
inductive Regencia where
  | noProcede
  | deDerecho (regente : Persona)
  | porCortes
  deriving Repr, DecidableEq

/-- Arts. 59.1, 59.3 y 59.4: en defecto de progenitor hábil se toma el
primer pariente hábil en el orden de sucesión.

INTERPRETACIÓN: el progenitor disponible se aporta como dato. El texto no
establece preferencia entre padre y madre, por lo que no se aplica entre
ellos la preferencia del art. 57.1. -/
def regenciaPorMinoria (c : Constitucion) (progenitor : Option Persona)
    (parientes : List Persona) : Regencia :=
  match progenitor.filter (puedeRegir c) with
  | some p => .deDerecho p
  | none =>
    match (parientes.filter (puedeRegir c)).minOn? (claveSucesoria c) with
    | some p => .deDerecho p
    | none => .porCortes

/-- Arts. 59.1–4: se evalúa la Regencia en cada momento. Al alcanzar el
heredero la mayoría de edad cesa la sustitución del art. 59.2.

INTERPRETACIÓN: durante la minoría del Rey se aplica el art. 59.1 aunque
concurra inhabilitación. No se anticipa la vía del heredero del art. 59.2.

INTERPRETACIÓN: si falta heredero se sigue la vía subsidiaria de la minoría
como cuando es menor, sin omitir al progenitor ni a los parientes hábiles.

INTERPRETACIÓN: si hay heredero mayor pero extranjero, el art. 59.4 impide
que ejerza. Se pasa al art. 59.3 porque el art. 59.2 solo remite al primero
por minoría de edad, no por falta de nacionalidad. -/
def regencia (c : Constitucion) (edadRey : Nat) (inhabilitado reconocidaPorCortes : Bool)
    (heredero progenitor : Option Persona) (parientes : List Persona) : Regencia :=
  if edadRey < c.corona.mayoriaEdad then regenciaPorMinoria c progenitor parientes
  else if inhabilitado && reconocidaPorCortes then
    match heredero with
    | some p =>
      if p.edad < c.corona.mayoriaEdad then regenciaPorMinoria c progenitor parientes
      else if puedeRegir c p then .deDerecho p else .porCortes
    | none => regenciaPorMinoria c progenitor parientes
  else .noProcede

/-- Arts. 59.3 y 59.4: las Cortes solo nombran a falta de regente de
derecho. Se cuentan personas distintas y se comprueba cada una. -/
def nombramientoRegenciaValido (c : Constitucion) (via : Regencia)
    (miembros : List Persona) : Bool :=
  via == .porCortes && c.corona.tamanosRegencia.contains miembros.length &&
    decide (miembros.map Persona.id).Nodup && miembros.all (puedeRegir c)

/-- Art. 59.3: tamaños admisibles de la Regencia nombrada por las Cortes. -/
theorem tamanosRegenciaVigentes : vigente.corona.tamanosRegencia = [1, 3, 5] := by
  decide

/-- Art. 59.5: mandato y representación de quien ejerce la Regencia. -/
def ejercicioRegenciaValido (mandatoConstitucional enNombreDelRey : Bool) : Bool :=
  mandatoConstitucional && enNombreDelRey

/-! ## Tutela y juramento -/

/-- Art. 60.1: parentesco que permite acumular Regencia y tutela. -/
inductive Parentesco where
  | progenitor | otroAscendienteDirecto | otro
  deriving Repr, DecidableEq

/-- Arts. 60.1 y 60.2: circunstancias de quien va a ejercer la tutela. -/
structure Tutor where
  persona : Persona
  parentesco : Parentesco
  viudo : Bool
  regente : Bool
  cargoPolitico : Bool
  representacionPolitica : Bool
  deriving Repr, DecidableEq

/-- Arts. 60.1 y 60.2: la excepción por ascendencia directa solo permite
acumular la tutela con la Regencia. -/
def tutelaCompatible (c : Constitucion) (t : Tutor) : Bool :=
  (!t.regente || t.parentesco != .otro) &&
    (!c.corona.tutelaIncompatibleCargo || !(t.cargoPolitico || t.representacionPolitica))

/-- Art. 60.1: condiciones adicionales del tutor nombrado por el Rey difunto. -/
def tutorTestamentarioValido (c : Constitucion) (t : Tutor) : Bool :=
  t.persona.edad ≥ c.corona.mayoriaEdad &&
    t.persona.nacionalidad == .espanolaDeNacimiento && tutelaCompatible c t

/-- Art. 60.1: orden de designación del tutor del Rey menor. -/
inductive Tutela where
  | noProcede
  | testamentaria (tutor : Tutor)
  | progenitorViudo (tutor : Tutor)
  | porCortes
  deriving Repr, DecidableEq

/-- Arts. 60.1 y 60.2: en defecto de tutor testamentario y de progenitor
viudo compatible, las Cortes deben nombrar a quien cumpla `tutelaCompatible`.

INTERPRETACIÓN: se trata el nombramiento testamentario ineficaz como ausencia
de nombramiento, en vez de bloquear la vía subsidiaria.

INTERPRETACIÓN: la mayoría de edad y la nacionalidad española de nacimiento
se exigen al tutor testamentario. No se extienden a las otras dos vías. -/
def tutela (c : Constitucion) (edadRey : Nat) (testamentario progenitor : Option Tutor) :
    Tutela :=
  if edadRey ≥ c.corona.mayoriaEdad then .noProcede
  else
    match testamentario.filter (tutorTestamentarioValido c) with
    | some t => .testamentaria t
    | none =>
      match progenitor with
      | some t =>
        if t.parentesco == .progenitor && t.viudo && tutelaCompatible c t then
          .progenitorViudo t
        else .porCortes
      | none => .porCortes

/-- Art. 60.2: ni siquiera un ascendiente directo puede simultanear la
tutela con el ejercicio de un cargo político. -/
theorem cargoImpideTutela (t : Tutor) (h : t.cargoPolitico = true) :
    tutelaCompatible vigente t = false := by
  have hc : vigente.corona.tutelaIncompatibleCargo = true := by decide
  simp [tutelaCompatible, h, hc]

/-- Arts. 61.1 y 61.2: hechos que obligan a prestar juramento. -/
inductive OcasionJuramento where
  | proclamacionReyAnteCortes | mayoriaEdadHeredero | tomaPosesionRegente
  deriving Repr, DecidableEq

/-- Arts. 61.1 y 61.2: contenido del juramento. -/
inductive Compromiso where
  | desempenarFielmenteFunciones
  | guardarYHacerGuardarConstitucionYLeyes
  | respetarDerechosCiudadanosYComunidades
  | fidelidadAlRey
  deriving Repr, DecidableEq

/-- Arts. 61.1 y 61.2: el heredero y cada regente añaden fidelidad al Rey
al juramento que este presta al ser proclamado. -/
def juramento (ocasion : OcasionJuramento) : List Compromiso :=
  [.desempenarFielmenteFunciones, .guardarYHacerGuardarConstitucionYLeyes,
   .respetarDerechosCiudadanosYComunidades] ++
  if ocasion == .proclamacionReyAnteCortes then [] else [.fidelidadAlRey]

/-! ## Funciones del Rey -/

/-- Art. 62.a–j: funciones del Rey. Se distinguen los actos que reciben
distinto refrendo en el art. 64.1. Los requisitos que remiten a otra norma
se aportan como datos del caso. -/
inductive FuncionRey where
  | sancionarYPromulgarLeyes
  | convocarCortes
  | disolverCortes
  | disolverYConvocarEleccionesArt99
  | convocarElecciones
  | convocarReferendum (casoConstitucional : Bool)
  | proponerPresidenteGobierno
  | nombrarPresidenteGobierno
  | ponerFinFuncionesPresidente
  | nombrarMinistro (propuestaPresidente : Bool)
  | separarMinistro (propuestaPresidente : Bool)
  | expedirDecreto (acuerdoConsejo : Bool)
  | conferirEmpleosCivilesYMilitares
  | concederHonoresYDistinciones (conformeALey : Bool)
  | serInformadoDeAsuntosDeEstado
  | presidirConsejo (oportuno peticionPresidente : Bool)
  | mandoSupremoFuerzasArmadas
  | derechoDeGracia (conformeALey indultoGeneral : Bool)
  | altoPatronazgoRealesAcademias
  deriving Repr, DecidableEq

/-- Art. 62.c, e, f, g e i: requisitos expresos de estas funciones. Los
procedimientos de convocatoria, disolución e investidura se comprueban
en sus respectivos artículos.

INTERPRETACIÓN: la petición del Presidente y el juicio de oportunidad del
Rey son acumulativos para presidir el Consejo. No se condiciona a esa
petición el derecho a ser informado. -/
def funcionPermitida : FuncionRey → Bool
  | .convocarReferendum previsto => previsto
  | .nombrarMinistro propuesta | .separarMinistro propuesta => propuesta
  | .expedirDecreto acuerdo => acuerdo
  | .concederHonoresYDistinciones legal => legal
  | .presidirConsejo oportuno peticion => oportuno && peticion
  | .derechoDeGracia legal general => legal && !general
  | _ => true

/-- Art. 62.i: ni una ley puede habilitar un indulto general. -/
theorem sinIndultosGenerales : funcionPermitida (.derechoDeGracia true true) = false := by
  decide

/-- Arts. 63.1–3: acreditación diplomática en ambos sentidos, manifestación
del consentimiento del Estado, declaración de guerra y paz. -/
inductive ActoExterior where
  | acreditarRepresentanteEspanol
  | recibirAcreditacionExtranjera
  | consentirTratado (supuestoArt94 conformeConstitucionYLeyes : Bool)
  | declararGuerra
  | hacerPaz
  deriving Repr, DecidableEq

/-- Arts. 63.2, 63.3 y 94.1: autorización previa de las Cortes Generales.

INTERPRETACIÓN: la exigencia general del art. 63.3 se limita a la guerra y
la paz. En los tratados se comprueba la autorización en los supuestos del
art. 94.1, sin extenderla a los restantes del art. 94.2. Los demás requisitos,
incluida la ley orgánica cuando proceda (art. 93), se dan como dato. -/
def actoExteriorPermitido (acto : ActoExterior) (autorizacionPreviaCortes : Bool) : Bool :=
  match acto with
  | .acreditarRepresentanteEspanol | .recibirAcreditacionExtranjera => true
  | .consentirTratado supuesto legal => legal && (!supuesto || autorizacionPreviaCortes)
  | .declararGuerra | .hacerPaz => autorizacionPreviaCortes

/-- Art. 63.3: sin autorización previa no cabe ni declarar la guerra ni hacer la paz. -/
theorem sinAutorizacionPrevia :
    actoExteriorPermitido .declararGuerra false = false ∧
    actoExteriorPermitido .hacerPaz false = false := by decide

/-! ## Casa del Rey y refrendo -/

/-- Art. 65.2: miembros de la Casa que el Rey nombra y releva libremente. -/
inductive PersonalCasa where
  | civil | militar
  deriving Repr, DecidableEq

/-- Art. 65.1: distribución libre de la cantidad global de los Presupuestos
del Estado entre el sostenimiento de la Familia y el de la Casa.

INTERPRETACIÓN: se comprueba un reparto completo de la dotación. No se
imponen cuotas mínimas a ninguno de los dos destinos. -/
def distribucionValida (dotacion familia casa : Nat) : Bool :=
  familia + casa == dotacion

/-- Arts. 56.1, 62–65: actos sujetos al régimen de refrendo. Se incluyen
también los demás actos atribuidos expresamente por la Constitución y las leyes. -/
inductive ActoRey where
  | funcion (f : FuncionRey)
  | exterior (acto : ActoExterior)
  | distribuirDotacion (dotacion familia casa : Nat)
  | nombrarCasa (personal : PersonalCasa)
  | relevarCasa (personal : PersonalCasa)
  | otroAtribuidoExpresamente
  deriving Repr, DecidableEq

/-- Arts. 56.3 y 65.2: excepción a la exigencia de refrendo.

INTERPRETACIÓN: la remisión al art. 65.2 cubre solo nombramientos y relevos
de la Casa. No alcanza al libre reparto de la dotación del art. 65.1. -/
def requiereRefrendo (c : Constitucion) : ActoRey → Bool
  | .nombrarCasa _ | .relevarCasa _ => false
  | _ => c.corona.refrendoObligatorio

/-- Art. 64.1: cargos que pueden refrendar. -/
inductive Refrendante where
  | presidenteGobierno | ministroCompetente | presidenteCongreso
  deriving Repr, DecidableEq

/-- Arts. 64.1 y 99.5: la propuesta y el nombramiento del Presidente del
Gobierno y la disolución con convocatoria del art. 99.5 tienen refrendo especial.

INTERPRETACIÓN: en el régimen ordinario puede refrendar el Presidente del
Gobierno o el ministro competente en su caso. No se exige la firma conjunta
de ambos en todos los actos. -/
def puedeRefrendar (acto : ActoRey) (firma : Refrendante) : Bool :=
  match acto with
  | .funcion .proponerPresidenteGobierno
  | .funcion .nombrarPresidenteGobierno
  | .funcion .disolverYConvocarEleccionesArt99 => firma == .presidenteCongreso
  | .nombrarCasa _ | .relevarCasa _ => false
  | _ => firma == .presidenteGobierno || firma == .ministroCompetente

/-- Arts. 56.3 y 64.1: si se exige refrendo, debe haber al menos una firma
y todas deben corresponder al acto. -/
def refrendoValido (c : Constitucion) (acto : ActoRey) (firmas : List Refrendante) : Bool :=
  !requiereRefrendo c acto || (!firmas.isEmpty && firmas.all (puedeRefrendar acto))

/-- Arts. 56.3 y 64.2: sujeto cuya responsabilidad se consulta. -/
inductive Sujeto where
  | rey
  | firmante (cargo : Refrendante)
  deriving Repr, DecidableEq

/-- Arts. 56.3 y 64.2: por los actos refrendados responden quienes los
refrendan, quedando el Rey exento de responsabilidad. -/
def responsable (firmas : List Refrendante) : Sujeto → Bool
  | .rey => false
  | .firmante cargo => firmas.contains cargo

/-- Arts. 56.3, 62–65: controles del Título II sobre un acto, incluido el
refrendo. Las autorizaciones externas se aportan para el acto concreto. -/
def actoValido (c : Constitucion) (acto : ActoRey) (firmas : List Refrendante)
    (autorizacionPreviaCortes : Bool) : Bool :=
  refrendoValido c acto firmas &&
    match acto with
    | .funcion f => funcionPermitida f
    | .exterior a => actoExteriorPermitido a autorizacionPreviaCortes
    | .distribuirDotacion d f casa => distribucionValida d f casa
    | _ => true

/-- Arts. 56.3, 64.1 y 65.2: la exención de la Casa no se extiende a la dotación. -/
theorem excepcionCasa (personal : PersonalCasa) (d f casa : Nat) :
    refrendoValido vigente (.nombrarCasa personal) [] = true ∧
    refrendoValido vigente (.relevarCasa personal) [] = true ∧
    refrendoValido vigente (.distribuirDotacion d f casa) [] = false := by
  exact ⟨rfl, rfl, rfl⟩

/-- Arts. 64.1 y 99.5: el refrendo del Presidente del Congreso distingue
la disolución por investidura fallida de la disolución ordinaria. -/
theorem refrendoDisolucion :
    refrendoValido vigente (.funcion .disolverYConvocarEleccionesArt99)
      [.presidenteCongreso] = true ∧
    refrendoValido vigente (.funcion .disolverYConvocarEleccionesArt99)
      [.presidenteGobierno] = false ∧
    refrendoValido vigente (.funcion .disolverCortes) [.presidenteCongreso] = false := by
  decide

/-! ## Cobertura -/

/-- Arts. 56–65: estado de cada apartado del Título II. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloII.a56_1.declarativo "la función simbólica y moderadora del Jefe del Estado carece de criterio de evaluación"
  , TituloII.a56_2.declarativo "la titulatura del Rey no determina sus facultades"
  , TituloII.a56_3.formalizado "CE78.Reglas.Corona.requiereRefrendo"
  , TituloII.a57_1.formalizado "CE78.Reglas.Corona.sucesor"
  , TituloII.a57_2.declarativo "la dignidad de Príncipe de Asturias y los títulos tradicionales no alteran el orden sucesorio"
  , TituloII.a57_3.formalizado "CE78.Reglas.Corona.proveerSucesion"
  , TituloII.a57_4.formalizado "CE78.Reglas.Corona.excluido"
  , TituloII.a57_5.formalizado "CE78.Reglas.Corona.mayoriaLeySucesoria"
  , TituloII.a58.formalizado "CE78.Reglas.Corona.permiteAlConsorte"
  , TituloII.a59_1.formalizado "CE78.Reglas.Corona.regenciaPorMinoria"
  , TituloII.a59_2.formalizado "CE78.Reglas.Corona.regencia"
  , TituloII.a59_3.formalizado "CE78.Reglas.Corona.nombramientoRegenciaValido"
  , TituloII.a59_4.formalizado "CE78.Reglas.Corona.puedeRegir"
  , TituloII.a59_5.formalizado "CE78.Reglas.Corona.ejercicioRegenciaValido"
  , TituloII.a60_1.formalizado "CE78.Reglas.Corona.tutela"
  , TituloII.a60_2.formalizado "CE78.Reglas.Corona.tutelaCompatible"
  , TituloII.a61_1.formalizado "CE78.Reglas.Corona.juramento"
  , TituloII.a61_2.formalizado "CE78.Reglas.Corona.juramento"
  , TituloII.a62.formalizado "CE78.Reglas.Corona.FuncionRey"
  , TituloII.a62_a.formalizado "CE78.Reglas.Corona.FuncionRey.sancionarYPromulgarLeyes"
  , TituloII.a62_b.formalizado "CE78.Reglas.Corona.FuncionRey"
  , TituloII.a62_c.formalizado "CE78.Reglas.Corona.FuncionRey.convocarReferendum"
  , TituloII.a62_d.formalizado "CE78.Reglas.Corona.FuncionRey"
  , TituloII.a62_e.formalizado "CE78.Reglas.Corona.funcionPermitida"
  , TituloII.a62_f.formalizado "CE78.Reglas.Corona.funcionPermitida"
  , TituloII.a62_g.formalizado "CE78.Reglas.Corona.funcionPermitida"
  , TituloII.a62_h.formalizado "CE78.Reglas.Corona.FuncionRey.mandoSupremoFuerzasArmadas"
  , TituloII.a62_i.formalizado "CE78.Reglas.Corona.sinIndultosGenerales"
  , TituloII.a62_j.formalizado "CE78.Reglas.Corona.FuncionRey.altoPatronazgoRealesAcademias"
  , TituloII.a63_1.formalizado "CE78.Reglas.Corona.ActoExterior"
  , TituloII.a63_2.formalizado "CE78.Reglas.Corona.actoExteriorPermitido"
  , TituloII.a63_3.formalizado "CE78.Reglas.Corona.actoExteriorPermitido"
  , TituloII.a64_1.formalizado "CE78.Reglas.Corona.puedeRefrendar"
  , TituloII.a64_2.formalizado "CE78.Reglas.Corona.responsable"
  , TituloII.a65_1.formalizado "CE78.Reglas.Corona.distribucionValida"
  , TituloII.a65_2.formalizado "CE78.Reglas.Corona.excepcionCasa" ]

end CE78.Reglas.Corona
