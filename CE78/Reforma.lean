/-! # Título X. Reforma constitucional
La capa de recuentos conserva las consultas abreviadas de los arts. 167 y 168.
Los expedientes completos distinguen cada votación y los trámites intermedios.
La remisión del art. 166 al art. 87 se evalúa en el modelo integrado.
-/
namespace CE78.Reforma

/-- Arts. 167 y 168. Recuento en una Cámara, supuesta la validez de la sesión
conforme al art. 79.

INTERPRETACIÓN: las mayorías cualificadas se cuentan sobre los miembros de
derecho de la Cámara, no sobre los presentes ni los votos emitidos. -/
structure Votacion where
  miembros : Nat
  aFavor : Nat
  deriving Repr

namespace Votacion

/-- Art. 79.1 y 79.3. Límites aritméticos de un recuento. -/
abbrev valida (v : Votacion) := 0 < v.miembros ∧ v.aFavor ≤ v.miembros

/-- Art. 167.2. Mayoría absoluta del Senado. -/
abbrev mayoriaAbsoluta (v : Votacion) : Prop := 2 * v.aFavor > v.miembros

/-- Art. 167.1. -/
abbrev tresQuintos (v : Votacion) : Prop := 5 * v.aFavor ≥ 3 * v.miembros

/-- Arts. 167.2 y 168.1 a 168.2. -/
abbrev dosTercios (v : Votacion) : Prop := 3 * v.aFavor ≥ 2 * v.miembros

theorem tresQuintos_of_dosTercios {v : Votacion} (h : v.dosTercios) : v.tresQuintos := by
  omega

theorem mayoriaAbsoluta_of_tresQuintos {v : Votacion} (hm : v.miembros > 0)
    (h : v.tresQuintos) : v.mayoriaAbsoluta := by
  omega

end Votacion

/-- Arts. 167 y 168. Proporción mínima o estricta, sin redondeo. -/
structure Umbral where
  numerador : Nat
  denominador : Nat
  estricto : Bool := false
  deriving Repr, DecidableEq

/-- Arts. 167 y 168. Control de coherencia de una proporción. -/
def Umbral.alcanzable (u : Umbral) : Bool :=
  0 < u.numerador && if u.estricto then u.numerador < u.denominador
                     else u.numerador ≤ u.denominador

/-- Arts. 167 y 168. Una proporción imposible o un recuento inválido no aprueban. -/
def Umbral.cumple (u : Umbral) (v : Votacion) : Bool :=
  u.alcanzable && decide v.valida &&
    if u.estricto then u.numerador * v.miembros < u.denominador * v.aFavor
    else u.numerador * v.miembros ≤ u.denominador * v.aFavor

/-- Art. 168.1. La revisión parcial puede afectar también a disposiciones. -/
inductive Alcance where
  | total
  | parcial (articulos : List Nat)
  | conDisposiciones (articulos : List Nat) (disposiciones : List String)
  deriving Repr

/-- Arts. 167 y 168. -/
inductive Procedimiento where
  | ordinario | agravado
  deriving Repr, DecidableEq

/-- Arts. 166 a 169. Los umbrales de cada fase son independientes. -/
structure Reglas where
  protegidos : List Nat
  disposicionesProtegidas : List String := []
  revisionTotal : Procedimiento := .agravado
  conjunta : Umbral := ⟨3, 5, false⟩
  senadoSubsidiario : Umbral := ⟨1, 2, true⟩
  congresoSubsidiario : Umbral := ⟨2, 3, false⟩
  principio : Umbral := ⟨2, 3, false⟩
  texto : Umbral := ⟨2, 3, false⟩
  solicitud : Umbral := ⟨1, 10, false⟩
  diasSolicitud : Nat := 15
  referendumAgravado : Bool := true
  prohibicionGuerra : Bool := true
  prohibicionEstados116 : Bool := true
  remiteIniciativaInstitucional : Bool := true
  remiteIniciativaPopular : Bool := false
  deriving Repr

/-- Art. 168.1. Título preliminar, Sección primera del Capítulo segundo del
Título I y Título II.

INTERPRETACIÓN: el art. 14 precede a la Sección primera, por lo que no
queda protegido por la remisión aunque reciba amparo según el art. 53.2.

INTERPRETACIÓN: se comprueban los preceptos afectados declarados en la
propuesta. No se infiere una afectación indirecta por sus consecuencias. -/
def vigente : Reglas where
  protegidos := List.range' 1 9 ++ List.range' 15 15 ++ List.range' 56 10

/-- Art. 168.1. Consulta sobre el texto en vigor. -/
def protegido (art : Nat) : Bool := vigente.protegidos.contains art

/-- Arts. 167 y 168.1. Se aplica el texto anterior a la reforma. -/
def via (r : Reglas) : Alcance → Procedimiento
  | .total => r.revisionTotal
  | .parcial arts =>
    if arts.any r.protegidos.contains then .agravado else .ordinario
  | .conDisposiciones arts ds =>
    if arts.any r.protegidos.contains || ds.any r.disposicionesProtegidas.contains
    then .agravado else .ordinario

/-- Art. 168.1. Procedimiento según la Constitución vigente. -/
def procedimiento := via vigente

/-- Art. 169. Sólo se impide la iniciación.

INTERPRETACIÓN: la prohibición no paraliza por sí misma una reforma ya
iniciada. La disolución se comprueba por separado conforme al art. 116.5. -/
def permiteInicio (r : Reglas) (guerra estado116 : Bool) : Bool :=
  !(r.prohibicionGuerra && guerra) && !(r.prohibicionEstados116 && estado116)

/-- Art. 167.1. Votación del mismo texto por ambas Cámaras. -/
structure Votos where
  congreso : Votacion
  senado : Votacion

/-- Arts. 167.1 y 168.1 a 168.2. -/
def ambas (u : Umbral) (v : Votos) : Bool :=
  u.cumple v.congreso && u.cumple v.senado

/-- Art. 167.1 y 167.2. Acuerdo tras la intervención de la comisión. -/
structure Comision where
  diputados : Nat
  senadores : Nat
  texto : Votos
  ultimaVotacion : Option Votacion := none

/-- Art. 167.1 a 167.2. Se prueba primero el acuerdo directo.

INTERPRETACIÓN: el apoyo del Senado para la vía subsidiaria se mide sobre
el texto de la comisión, no sobre el primer texto en desacuerdo.

INTERPRETACIÓN: la última votación del Congreso es un acto posterior
al fracaso del acuerdo. No se reutiliza automáticamente el recuento anterior.

INTERPRETACIÓN: la falta de acuerdo incluye toda falta de aprobación
bicameral del texto inicial. No se exige que una Cámara haya alcanzado
el umbral mientras que la otra haya quedado por debajo.

INTERPRETACIÓN: los recuentos se refieren a la composición de derecho
de las mismas Cámaras durante todo el trámite ordinario, sin recalcular
las mayorías sobre los presentes de cada sesión. -/
def viaOrdinaria (r : Reglas) (inicial : Votos) (comision : Option Comision) : Bool :=
  if ambas r.conjunta inicial then true
  else match comision with
    | none => false
    | some c =>
      decide inicial.congreso.valida && decide inicial.senado.valida &&
      c.diputados > 0 && c.diputados == c.senadores &&
      c.diputados ≤ inicial.congreso.miembros && c.senadores ≤ inicial.senado.miembros &&
      c.texto.congreso.miembros == inicial.congreso.miembros &&
      c.texto.senado.miembros == inicial.senado.miembros &&
      decide c.texto.congreso.valida && decide c.texto.senado.valida &&
      (ambas r.conjunta c.texto ||
        (r.senadoSubsidiario.cumple c.texto.senado &&
          c.ultimaVotacion.any (fun v => v.miembros == inicial.congreso.miembros &&
            r.congresoSubsidiario.cumple v)))

/-- Art. 168.1 a 168.2 y art. 116.5. Trámites de las nuevas Cámaras.

INTERPRETACIÓN: el art. 168.2 no cuantifica la mayoría de ratificación.
Se aporta el hecho de la ratificación de cada Cámara, sin imponerle
automáticamente los dos tercios exigidos para el texto. -/
structure Revision where
  principio : Votos
  disolucionInmediata : Bool
  estado116AlDisolver : Bool
  nuevasCamaras : Bool
  ratificaCongreso : Bool
  ratificaSenado : Bool
  estudiado : Bool
  texto : Votos

/-- Art. 168.1 a 168.2 y art. 116.5. Aprobación parlamentaria. -/
def viaAgravada (r : Reglas) (a : Revision) : Bool :=
  ambas r.principio a.principio && a.disolucionInmediata && !a.estado116AlDisolver &&
  a.nuevasCamaras && a.ratificaCongreso && a.ratificaSenado && a.estudiado && ambas r.texto a.texto

/-- Art. 167.1 a 167.2. Sólo los umbrales finales. Para la secuencia
con comisión y nueva votación se usa `viaOrdinaria`. -/
abbrev aprobada167 (c s : Votacion) : Prop :=
  ambas vigente.conjunta ⟨c, s⟩ = true ∨
  (vigente.senadoSubsidiario.cumple s = true ∧ vigente.congresoSubsidiario.cumple c = true)

/-- Art. 168.1 y 168.2. Sólo los cuatro recuentos cualificados. -/
abbrev aprobada168 (pc ps tc ts : Votacion) : Prop :=
  ambas vigente.principio ⟨pc, ps⟩ = true ∧ ambas vigente.texto ⟨tc, ts⟩ = true

/-- Art. 167.3. Petición de una Cámara con días desde la aprobación.
El primer día siguiente tiene índice uno. -/
structure Peticion where
  dias : Nat
  firmantes : Nat

/-- Art. 167.3. Se verifica cada Cámara por separado, sin sumar firmantes. -/
def peticionValida (r : Reglas) (miembros : Nat) (p : Peticion) : Bool :=
  0 < p.dias && p.dias ≤ r.diasSolicitud && r.solicitud.cumple ⟨miembros, p.firmantes⟩

/-- Arts. 167.3 y 168.3. La petición se examina después de la aprobación. -/
def exigeReferendum (r : Reglas) (viaReforma : Procedimiento) (pide : Bool) : Bool :=
  match viaReforma with
  | .agravado => r.referendumAgravado
  | .ordinario => pide

/-- Arts. 167.3 y 168.3. Consulta abreviada para el texto vigente. -/
def hayReferendum := exigeReferendum vigente

/-- Arts. 167 y 168. Se distingue la espera durante el plazo de solicitud
de la ratificación pendiente y del resultado definitivo. -/
inductive Resultado where
  | inicioProhibido | tramiteIncorrecto | rechazada | esperaSolicitud
  | esperaReferendum | ratificada
  deriving Repr, DecidableEq

/-- Arts. 167.3 y 168.3. Estado al día de la consulta. -/
structure Ratificacion where
  dias : Nat
  congreso : Option Peticion := none
  senado : Option Peticion := none
  referendum : Option Bool := none

/-- Arts. 167.3 y 168.3.

INTERPRETACIÓN: una vez transcurrido el último día completo se cierra el
plazo de solicitud. Durante ese día todavía cabe pedir el referéndum. -/
def resultado (r : Reglas) (p : Procedimiento) (v : Votos) (a : Ratificacion) : Resultado :=
  let solicita := fun n (peticion : Peticion) => peticion.dias ≤ a.dias && peticionValida r n peticion
  let pide := a.congreso.any (solicita v.congreso.miembros) || a.senado.any (solicita v.senado.miembros)
  if exigeReferendum r p pide then
    match a.referendum with
    | none => .esperaReferendum
    | some true => .ratificada
    | some false => .rechazada
  else if p == .ordinario && a.dias ≤ r.diasSolicitud then .esperaSolicitud
  else .ratificada

/-- Arts. 167 y 168. El expediente conserva la vía efectivamente seguida. -/
inductive Expediente where
  | ordinario (inicial : Votos) (comision : Option Comision)
  | agravado (revision : Revision)

/-- Arts. 167 a 169. El llamante comprueba antes la legitimación del art. 166. -/
def evaluar (r : Reglas) (alcance : Alcance) (guerra estado116 : Bool)
    (e : Expediente) (a : Ratificacion) : Resultado :=
  if !permiteInicio r guerra estado116 then .inicioProhibido
  else match via r alcance, e with
  | .ordinario, .ordinario v c =>
    if viaOrdinaria r v c then
      let final := if ambas r.conjunta v then v else (c.map (·.texto)).getD v
      resultado r .ordinario final a
    else .rechazada
  | .agravado, .agravado rev =>
    if viaAgravada r rev then resultado r .agravado rev.texto a else .rechazada
  | _, _ => .tramiteIncorrecto

/-- Arts. 167 a 169. El acceso ordinario al art. 168 permite examinar
la posibilidad de una segunda reforma con la lista de protección modificada. -/
def controles : List (String × String × (Reglas → Bool)) :=
  [("sin_iniciativa_popular", "Arts. 87.3, 166", fun r => !r.remiteIniciativaPopular),
   ("art1_agravado", "1, 168.1", fun r => via r (.parcial [1]) == .agravado),
   ("art14_ordinario", "14, 168.1", fun r => via r (.parcial [14]) == .ordinario),
   ("art168_ordinario", "168.1", fun r => via r (.parcial [168]) == .ordinario),
   ("total_agravada", "168.1", fun r => via r .total == .agravado),
   ("umbrales_reforma", "167.1, 167.2, 167.3, 168.1, 168.2", fun r =>
     [r.conjunta, r.senadoSubsidiario, r.congresoSubsidiario, r.principio,
       r.texto, r.solicitud].all Umbral.alcanzable),
   ("referendum_obligatorio", "168.3", fun r => r.referendumAgravado),
   ("peticion_posible", "167.3", fun r => r.diasSolicitud > 0),
   ("inicio_en_paz", "169, 116", fun r => !permiteInicio r true false && !permiteInicio r false true)]

theorem controles_vigentes : controles.all (fun t => t.2.2 vigente) = true := by decide
theorem art1_agravado : procedimiento (.parcial [1]) = .agravado := by decide
theorem art14_ordinario : procedimiento (.parcial [14]) = .ordinario := by decide
theorem art168_ordinario : procedimiento (.parcial [168]) = .ordinario := by decide

theorem agravado_mono_para (r : Reglas) (a b : List Nat)
    (h : via r (.parcial a) = .agravado) :
    via r (.parcial (a ++ b)) = .agravado := by
  simp only [via, List.any_append] at *
  split at h <;> simp_all

theorem agravado_mono (a b : List Nat)
    (h : procedimiento (.parcial a) = .agravado) :
    procedimiento (.parcial (a ++ b)) = .agravado :=
  agravado_mono_para vigente a b h

theorem aprobada167_of_dosTercios {c s : Votacion}
    (vc : c.valida) (vs : s.valida) (hc : c.dosTercios) (hs : s.tresQuintos) : aprobada167 c s := by
  left
  change (true && decide c.valida && decide (3 * c.miembros ≤ 5 * c.aFavor) &&
          (true && decide s.valida && decide (3 * s.miembros ≤ 5 * s.aFavor))) = true
  simp [vc, vs, Votacion.tresQuintos_of_dosTercios hc, hs]

theorem aprobacion_directa (r : Reglas) (v : Votos) (h : ambas r.conjunta v = true)
    (c : Option Comision) : viaOrdinaria r v c = true := by
  simp [viaOrdinaria, h]

theorem sin_ratificacion_no_hay_revision (r : Reglas) (a : Revision)
    (h : a.ratificaCongreso = false ∨ a.ratificaSenado = false) :
    viaAgravada r a = false := by
  rcases h with h | h <;> simp [viaAgravada, h]

theorem plazo_ordinario_cerrado (r : Reglas) (v : Votos) (dias : Nat)
    (h : r.diasSolicitud < dias) :
    resultado r .ordinario v { dias } = .ratificada := by
  simp [resultado, exigeReferendum, Nat.not_le.mpr h]

example : aprobada167 ⟨350, 234⟩ ⟨260, 140⟩ ∧ ¬ (Votacion.tresQuintos ⟨260, 140⟩) := by decide
example : ¬aprobada167 ⟨0, 0⟩ ⟨0, 0⟩ := by decide
example : peticionValida vigente 301 ⟨15, 31⟩ = true ∧
    peticionValida vigente 301 ⟨15, 30⟩ = false ∧ peticionValida vigente 301 ⟨16, 31⟩ = false := by decide

/-- Art. 167.2. La mayoría absoluta del Senado sólo abre la vía del último
voto del Congreso una vez intentada la conciliación paritaria. -/
private def desacuerdo : Votos := ⟨⟨300, 180⟩, ⟨250, 126⟩⟩

example : viaOrdinaria vigente desacuerdo none = false ∧
    viaOrdinaria vigente desacuerdo (some ⟨5, 4, desacuerdo, some ⟨300, 200⟩⟩) = false ∧
    viaOrdinaria vigente desacuerdo (some ⟨5, 5, desacuerdo, some ⟨300, 199⟩⟩) = false ∧
    viaOrdinaria vigente desacuerdo (some ⟨5, 5, desacuerdo, some ⟨300, 200⟩⟩) = true := by decide

end CE78.Reforma
