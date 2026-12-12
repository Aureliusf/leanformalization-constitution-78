import CE78.Comun

/-!
# Título X. De la reforma constitucional (arts. 166-169)

Fuente: BOE-A-1978-31229, texto consolidado (`source/BOE-A-1978-31229.xml`).
Las reglas son campos de `ReglasReforma`: una enmienda puede cambiarlas y el
procedimiento se vuelve a calcular con el texto entonces vigente.
-/

namespace CE78

/-- Parámetros ejecutables de los arts. 166-169. Las fracciones se expresan
como numerador y denominador de los miembros de derecho de cada Cámara.

INTERPRETACIÓN: las mayorías cualificadas se cuentan sobre los miembros de
derecho, no sobre los presentes ni los votos emitidos (arts. 167.1-2 y 168). -/
structure ReglasReforma where
  protegidos : List Nat
  mayoriaComun : Nat × Nat
  mayoriaCongresoSinAcuerdo : Nat × Nat
  mayoriaAgravada : Nat × Nat
  iniciativaApartados87 : List Nat
  solicitantesReferendum : Nat × Nat
  plazoSolicitudReferendumDias : Nat
  referendumAgravadoObligatorio : Bool
  disolucionInmediataAgravada : Bool
  bloqueadaPorGuerra : Bool
  bloqueosPorEstado : List EstadoExcepcional

deriving Repr, DecidableEq

/-- Artículos de una división que contiene una lista continua de artículos. -/
def enumerarArticulos (primero cantidad : Nat) : List Nat := List.range' primero cantidad

/-- Texto vigente de los arts. 167-169.

INTERPRETACIÓN (art. 168.1): lectura literal. El art. 14 está en el Capítulo
segundo pero antes de la Sección 1.ª, así que queda fuera de las partes
protegidas. Los arts. 167 y 168 tampoco se protegen a sí mismos. -/
def vigenteReforma : ReglasReforma where
  protegidos := enumerarArticulos 1 9 ++ enumerarArticulos 15 15 ++ enumerarArticulos 56 10
  mayoriaComun := (3, 5)
  mayoriaCongresoSinAcuerdo := (2, 3)
  mayoriaAgravada := (2, 3)
  iniciativaApartados87 := [1, 2]
  solicitantesReferendum := (1, 10)
  plazoSolicitudReferendumDias := 15
  referendumAgravadoObligatorio := true
  disolucionInmediataAgravada := true
  bloqueadaPorGuerra := true
  bloqueosPorEstado := [.alarma, .excepcion, .sitio]

namespace Reforma

/-- Art. 166: la iniciativa se limita a los arts. 87.1 y 87.2, sin la
iniciativa popular del apartado 3. -/
def iniciativaAutorizada (r : ReglasReforma) (apartado87 : Nat) : Bool :=
  r.iniciativaApartados87.contains apartado87

/-- Art. 168.1: pertenencia de un artículo a las divisiones protegidas. -/
def protegido (r : ReglasReforma) (art : Nat) : Bool := r.protegidos.contains art

/-- Alcance de una propuesta de reforma (arts. 167 y 168.1). -/
inductive Alcance where
  | total
  | parcial (articulos : List Nat) (disposiciones : List String := [])
  deriving Repr

/-- Procedimiento previsto por los arts. 167 y 168. -/
inductive Procedimiento where
  | ordinario
  | agravado
  deriving Repr, DecidableEq

/-- Art. 167.1: la primera vía exige la fracción indicada en cada Cámara. -/
abbrev alcanzaFraccion (fraccion : Nat × Nat) (v : Votacion) : Prop :=
  fraccion.2 * v.aFavor ≥ fraccion.1 * v.miembros

/-- Fracción mínima de miembros de una Cámara que puede pedir referéndum
(art. 167.3). -/
abbrev suficientesSolicitantes (r : ReglasReforma) (miembros solicitantes : Nat) : Prop :=
  r.solicitantesReferendum.2 * solicitantes ≥
    r.solicitantesReferendum.1 * miembros

/-- Art. 168.1: procedimiento agravado para revisión total o parcial de una
parte protegida; art. 167 para las demás reformas parciales. -/
def procedimiento (r : ReglasReforma) : Alcance → Procedimiento
  | .total => .agravado
  | .parcial arts _ => if arts.any (protegido r) then .agravado else .ordinario

/-- Art. 168.1: tras aprobar el principio de una reforma agravada se disuelven
inmediatamente las Cortes. La aprobación es una premisa del estado posterior. -/
def exigeDisolucionInmediata (r : ReglasReforma) (a : Alcance) : Bool :=
  r.disolucionInmediataAgravada && procedimiento r a == .agravado

/-- Art. 167.1-2.

INTERPRETACIÓN: la negociación y votación de la Comisión paritaria se abstrae a
su resultado. El recuento modelo solo distingue acuerdo por la vía del
apartado 1 y aprobación por la vía alternativa del apartado 2. -/
def aprobada167 (r : ReglasReforma) (comp : ComposicionCamaras)
    (congreso senado : Votacion) : Prop :=
  comp.votacionValida .congreso congreso = true ∧
    comp.votacionValida .senado senado = true ∧
    ((alcanzaFraccion r.mayoriaComun congreso ∧ alcanzaFraccion r.mayoriaComun senado) ∨
      (senado.mayoriaAbsoluta ∧ alcanzaFraccion r.mayoriaCongresoSinAcuerdo congreso))

instance (r : ReglasReforma) (comp : ComposicionCamaras) (c s : Votacion) :
    Decidable (aprobada167 r comp c s) := by
  unfold aprobada167; infer_instance

/-- Art. 168.1-2: aprobación del principio por dos tercios de cada Cámara,
elecciones, ratificación por las nuevas Cámaras y aprobación del nuevo texto
por dos tercios. La ratificación usa la mayoría de presentes del art. 79.2. -/
def aprobada168 (r : ReglasReforma) (antes despues : ComposicionCamaras)
    (eleccionesCelebradas : Bool) (principioC principioS ratificacionC ratificacionS
      textoC textoS : Votacion) : Prop :=
  eleccionesCelebradas = true ∧
    antes.votacionValida .congreso principioC = true ∧
    antes.votacionValida .senado principioS = true ∧
    despues.votacionValida .congreso ratificacionC = true ∧
    despues.votacionValida .senado ratificacionS = true ∧
    despues.votacionValida .congreso textoC = true ∧
    despues.votacionValida .senado textoS = true ∧
    alcanzaFraccion r.mayoriaAgravada principioC ∧
    alcanzaFraccion r.mayoriaAgravada principioS ∧
    ratificacionC.mayoriaPresentes ∧ ratificacionS.mayoriaPresentes ∧
    alcanzaFraccion r.mayoriaAgravada textoC ∧
    alcanzaFraccion r.mayoriaAgravada textoS

instance (r : ReglasReforma) (antes despues : ComposicionCamaras)
    (elecciones : Bool) (pc ps rc rs tc ts : Votacion) :
    Decidable (aprobada168 r antes despues elecciones pc ps rc rs tc ts) := by
  unfold aprobada168; infer_instance

/-- Art. 167.3: referéndum si lo pide la fracción suficiente dentro del plazo.
Art. 168.3: referéndum siempre obligatorio. -/
def hayReferendum (r : ReglasReforma) : Procedimiento →
    (solicitudValida : Bool) → Bool
  | .agravado, solicitud => solicitud || r.referendumAgravadoObligatorio
  | .ordinario, solicitud => solicitud

/-- Art. 167.3: validez temporal y de firmas de la solicitud de referéndum. -/
def solicitudReferendumValida (r : ReglasReforma) (comp : ComposicionCamaras)
    (camara : Camara) (miembros solicitantes dias : Nat) : Bool :=
  comp.legal && miembros == comp.miembros camara &&
    decide (suficientesSolicitantes r miembros solicitantes) &&
    decide (dias ≤ r.plazoSolicitudReferendumDias)

/-- Art. 169: no cabe iniciar la reforma en guerra o durante uno de los estados
del art. 116. Los interruptores están en los datos para hacer enmendable 169. -/
def iniciacionPermitida (r : ReglasReforma) (enGuerra : Bool)
    (estados : List EstadoExcepcional) : Bool :=
  !(enGuerra && r.bloqueadaPorGuerra) &&
    !(estados.any (fun e => r.bloqueosPorEstado.contains e))

/-- Toda reforma del Título preliminar va por el art. 168. -/
theorem art1_agravado : procedimiento vigenteReforma (.parcial [1]) = .agravado := by decide

/-- Lectura literal: reformar solo el art. 14 va por el art. 167. -/
theorem art14_ordinario : procedimiento vigenteReforma (.parcial [14]) = .ordinario := by decide

/-- El art. 168 no se protege a sí mismo: reformarlo va por el art. 167. -/
theorem art168_ordinario : procedimiento vigenteReforma (.parcial [168]) = .ordinario := by decide

/-- La revisión total siempre usa el procedimiento agravado (art. 168.1). -/
theorem total_agravada (_r : ReglasReforma) : procedimiento _r .total = .agravado := by
  rfl

/-- Añadir artículos a una reforma agravada la mantiene agravada. -/
theorem agravado_mono (r : ReglasReforma) (a b : List Nat)
    (h : procedimiento r (.parcial a) = .agravado) :
    procedimiento r (.parcial (a ++ b)) = .agravado := by
  simp only [procedimiento, List.any_append] at *
  split at h <;> simp_all

/-- Por el art. 167.2, el Congreso puede superar un Senado por debajo de tres
quintos con dos tercios y mayoría absoluta senatorial. -/
example : aprobada167 vigenteReforma { diputados := 350, senadores := 260 }
    { miembros := 350, aFavor := 234 } { miembros := 260, aFavor := 140 } ∧
    ¬ (Votacion.tresQuintos { miembros := 260, aFavor := 140 }) := by decide

/-- La vía del art. 167.1 basta cuando ambas Cámaras alcanzan tres quintos. -/
theorem aprobada167_of_dosTercios {r : ReglasReforma} {comp : ComposicionCamaras}
    {c s : Votacion} (hcomun : r.mayoriaComun = (3, 5))
    (hvc : comp.votacionValida .congreso c = true)
    (hvs : comp.votacionValida .senado s = true)
    (hc : c.dosTercios) (hs : s.tresQuintos) : aprobada167 r comp c s := by
  refine ⟨hvc, hvs, .inl ⟨?_, ?_⟩⟩
  · simpa [alcanzaFraccion, hcomun] using Votacion.tresQuintos_of_dosTercios hc
  · simpa [alcanzaFraccion, hcomun] using hs

/-- La solicitud de una décima parte del Congreso es suficiente y está a tiempo
si se presenta el día quince (art. 167.3). -/
example : solicitudReferendumValida vigenteReforma
    { diputados := 350, senadores := 260 } .congreso 350 35 15 = true := by decide

/-- No cabe aprobar una reforma con una Cámara vacía (arts. 79 y 167). -/
example : ¬ aprobada167 vigenteReforma { diputados := 350, senadores := 260 }
    { miembros := 0, aFavor := 0 } { miembros := 0, aFavor := 0 } := by decide

/-- Cero miembros y cero firmantes no hacen una petición válida de referéndum. -/
theorem referendum_cero_invalido : solicitudReferendumValida vigenteReforma
    { diputados := 350, senadores := 260 } .congreso 0 0 0 = false := by decide

/-- El art. 168 exige elecciones y ratificación de las nuevas Cámaras, no solo
cuatro recuentos aritméticamente favorables. -/
example : aprobada168 vigenteReforma
    { diputados := 350, senadores := 260 } { diputados := 350, senadores := 260 } true
    { miembros := 350, aFavor := 234 } { miembros := 260, aFavor := 174 }
    { miembros := 350, aFavor := 176 } { miembros := 260, aFavor := 131 }
    { miembros := 350, aFavor := 234 } { miembros := 260, aFavor := 174 } := by decide

/-- La guerra bloquea el inicio de cualquier reforma bajo el texto vigente. -/
example : iniciacionPermitida vigenteReforma true [] = false := by decide

/-- Cualquier estado del art. 116 bloquea el inicio bajo el texto vigente. -/
example : iniciacionPermitida vigenteReforma false [.alarma] = false := by decide

end Reforma
end CE78
