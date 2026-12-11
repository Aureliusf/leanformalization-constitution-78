import CE78.Cobertura

/-!
# Título X. De la reforma constitucional (arts. 166–169)

Qué procedimiento de reforma corresponde a una propuesta, qué mayorías exige
cada uno, cuándo hay referéndum y cuándo no puede iniciarse la reforma.

Es el módulo de referencia: los demás Títulos siguen su forma (`Reglas`,
`vigente`, funciones sobre `Reglas`, teoremas, `invariantes`, `cobertura`).
-/

namespace CE78.TituloX

/-! ## Reglas -/

/-- Situaciones en las que el art. 169 impide iniciar la reforma. -/
inductive Situacion where
  | normalidad
  | guerra
  | estado (e : EstadoExcepcional)
  deriving DecidableEq, Repr

/-- Las reglas del Título X como datos. Una enmienda las cambia sustituyendo
campos. -/
structure Reglas where
  /-- Art. 166: quién tiene la iniciativa de reforma (remisión al art. 87.1 y
  87.2). -/
  iniciativa : List Organo
  /-- Art. 166: la remisión no alcanza al art. 87.3, la iniciativa popular. -/
  iniciativaPopular : Bool
  /-- Art. 167.1: mayoría de cada Cámara. -/
  mayoriaOrdinaria : Mayoria
  /-- Art. 167.2: mayoría del Senado que abre la vía subsidiaria. -/
  mayoriaSenadoSubsidiaria : Mayoria
  /-- Art. 167.2: mayoría del Congreso en la vía subsidiaria. -/
  mayoriaCongresoSubsidiaria : Mayoria
  /-- Art. 167.3: fracción (numerador, denominador) de los miembros de una
  Cámara que puede pedir el referéndum. -/
  fraccionReferendum : Nat × Nat
  /-- Art. 167.3: plazo para pedirlo desde la aprobación. -/
  plazoReferendum : Plazo
  /-- Art. 168.1: la revisión total sigue el procedimiento agravado. -/
  revisionTotalAgravada : Bool
  /-- Art. 168.1: partes cuya reforma parcial sigue el procedimiento agravado. -/
  protegidas : List Parte
  /-- Art. 168.1: mayoría de cada Cámara para aprobar el principio. -/
  mayoriaPrincipio : Mayoria
  /-- Art. 168.2: mayoría de las Cámaras elegidas para ratificar la decisión. -/
  mayoriaRatificacion : Mayoria
  /-- Art. 168.2: mayoría de ambas Cámaras para aprobar el nuevo texto. -/
  mayoriaTextoAgravado : Mayoria
  /-- Art. 168.3: el referéndum es obligatorio en el procedimiento agravado. -/
  referendumAgravado : Bool
  /-- Art. 169: situaciones en las que no puede iniciarse la reforma. -/
  vedadas : List Situacion
  deriving Repr

/-- El Título X en vigor.

INTERPRETACIÓN (art. 166): "los apartados 1 y 2 del artículo 87" dan la
iniciativa al Gobierno, al Congreso, al Senado y a las Asambleas de las
Comunidades Autónomas. Se rechaza leer la remisión como comprensiva de la
iniciativa popular del art. 87.3, que el art. 166 no cita.

INTERPRETACIÓN (art. 168.1): "Capítulo segundo, Sección primera del Título I"
es la Sección 1.ª (arts. 15–29). El art. 14 está en el Capítulo segundo pero
antes de la Sección 1.ª y queda fuera. Se rechaza la lectura que lo incluye
por su conexión con el art. 53.2.

INTERPRETACIÓN (art. 168.2): "ratificar la decisión" no fija mayoría; se
aplica la regla general del art. 79.2 (mayoría simple). Se rechaza exigir los
dos tercios, que el texto reserva a la aprobación del nuevo texto.

INTERPRETACIÓN (art. 169): "alguno de los estados previstos en el artículo
116" son alarma, excepción y sitio; "tiempo de guerra" es una situación
distinta de ellos. -/
def vigente : Reglas where
  iniciativa := [.gobierno, .congreso, .senado, .asambleaAutonomica]
  iniciativaPopular := false
  mayoriaOrdinaria := .tresQuintos
  mayoriaSenadoSubsidiaria := .absoluta
  mayoriaCongresoSubsidiaria := .dosTercios
  fraccionReferendum := (1, 10)
  plazoReferendum := dias 15
  revisionTotalAgravada := true
  protegidas := [.titulo 0, .seccion 1 2 1, .titulo 2]
  mayoriaPrincipio := .dosTercios
  mayoriaRatificacion := .simple
  mayoriaTextoAgravado := .dosTercios
  referendumAgravado := true
  vedadas := [.guerra, .estado .alarma, .estado .excepcion, .estado .sitio]

/-! ## Procedimiento aplicable (art. 168.1) -/

/-- Alcance de una propuesta de reforma. -/
inductive Alcance where
  /-- Revisión total. -/
  | total
  /-- Reforma parcial que afecta a los preceptos indicados. -/
  | parcial (preceptos : List Precepto)
  deriving Repr

inductive Procedimiento where
  /-- Art. 167. -/
  | ordinario
  /-- Art. 168. -/
  | agravado
  deriving Repr, DecidableEq

/-- Art. 168.1: ¿está el precepto en alguna parte protegida? Solo los
artículos tienen ubicación; el preámbulo y las disposiciones no pertenecen a
ningún Título. -/
def Reglas.protege (r : Reglas) : Precepto → Bool
  | .art n => match ubicacionDe n with
    | some u => r.protegidas.any (·.contiene n u)
    | none => r.protegidas.contains (.articulo n)
  | _ => false

/-- Art. 168.1: procedimiento agravado para la revisión total o la parcial que
afecte a una parte protegida; en otro caso, el art. 167. -/
def Reglas.procedimiento (r : Reglas) : Alcance → Procedimiento
  | .total => if r.revisionTotalAgravada then .agravado else .ordinario
  | .parcial ps => if ps.any r.protege then .agravado else .ordinario

/-! ## Aprobación por el art. 167 -/

/-- Una votación del mismo texto en las dos Cámaras. -/
structure Intento where
  congreso : Votacion
  senado : Votacion
  deriving Repr

/-- Art. 167.1: el intento reúne la mayoría ordinaria en cada Cámara. -/
def Reglas.acuerdo (r : Reglas) (i : Intento) : Bool :=
  r.mayoriaOrdinaria.alcanzada i.congreso && r.mayoriaOrdinaria.alcanzada i.senado

/-- La tramitación del art. 167: votación inicial, texto de la Comisión
paritaria si no hubo acuerdo (art. 167.1) y votación final del Congreso
(art. 167.2). -/
structure Tramite167 where
  inicial : Intento
  comision : Option Intento := none
  congresoFinal : Option Votacion := none
  deriving Repr

/-- La última votación del Senado sobre el texto. -/
def Tramite167.senadoUltimo (t : Tramite167) : Votacion :=
  match t.comision with
  | some i => i.senado
  | none => t.inicial.senado

/-- Arts. 167.1 y 167.2: la reforma queda aprobada por las Cortes si hay
acuerdo en la votación inicial, o sobre el texto de la Comisión, o si el
Congreso la aprueba por la vía subsidiaria.

INTERPRETACIÓN (art. 167.2): "el texto hubiere obtenido el voto favorable de
la mayoría absoluta del Senado" se refiere a la última votación del Senado,
la del texto de la Comisión si existió. Se rechaza tomar la mejor de las dos
votaciones del Senado. -/
def Reglas.aprobada167 (r : Reglas) (t : Tramite167) : Bool :=
  r.acuerdo t.inicial ||
  (match t.comision with
    | some i => r.acuerdo i
    | none => false) ||
  (match t.congresoFinal with
    | some c => r.mayoriaSenadoSubsidiaria.alcanzada t.senadoUltimo &&
        r.mayoriaCongresoSubsidiaria.alcanzada c
    | none => false)

/-- Art. 167.3: `n` miembros de una Cámara de `miembros` bastan para pedir el
referéndum. -/
def Reglas.bastanParaReferendum (r : Reglas) (n miembros : Nat) : Bool :=
  r.fraccionReferendum.2 * n ≥ r.fraccionReferendum.1 * miembros

/-- Una solicitud de referéndum del art. 167.3. -/
structure Solicitud where
  firmantes : Nat
  miembrosCamara : Nat
  /-- Días transcurridos desde la aprobación por las Cortes. -/
  dia : Nat
  deriving Repr

/-- Art. 167.3: la solicitud es válida si llega en plazo y reúne la fracción
de una Cámara.

INTERPRETACIÓN: el plazo del art. 167.3 se cuenta en días naturales. Si una
enmienda lo expresa en otra unidad, ninguna solicitud es válida hasta que el
modelo sepa contarla: se rechaza leer la cantidad como días. -/
def Reglas.solicitudValida (r : Reglas) (s : Solicitud) : Bool :=
  r.plazoReferendum.unidad == .dias && s.dia ≤ r.plazoReferendum.cantidad &&
  r.bastanParaReferendum s.firmantes s.miembrosCamara

/-! ## Aprobación por el art. 168 -/

/-- La tramitación del art. 168: principio (168.1), ratificación y texto por
las Cámaras elegidas tras la disolución (168.2). -/
structure Tramite168 where
  principio : Intento
  ratificacion : Intento
  texto : Intento
  deriving Repr

/-- Art. 168.1: aprobado el principio, las Cortes se disuelven. -/
def Reglas.disuelveCortes (r : Reglas) (t : Tramite168) : Bool :=
  r.mayoriaPrincipio.alcanzada t.principio.congreso &&
  r.mayoriaPrincipio.alcanzada t.principio.senado

/-- Arts. 168.1 y 168.2: aprobación por las Cortes Generales. -/
def Reglas.aprobada168 (r : Reglas) (t : Tramite168) : Bool :=
  r.disuelveCortes t &&
  r.mayoriaRatificacion.alcanzada t.ratificacion.congreso &&
  r.mayoriaRatificacion.alcanzada t.ratificacion.senado &&
  r.mayoriaTextoAgravado.alcanzada t.texto.congreso &&
  r.mayoriaTextoAgravado.alcanzada t.texto.senado

/-- Arts. 167.3 y 168.3: ¿hay referéndum? En el ordinario, solo si hay una
solicitud válida. -/
def Reglas.hayReferendum (r : Reglas) : Procedimiento → List Solicitud → Bool
  | .agravado, _ => r.referendumAgravado
  | .ordinario, ss => ss.any r.solicitudValida

/-! ## Límites (arts. 166 y 169) -/

/-- Art. 166: ¿puede este órgano iniciar la reforma? El cuerpo electoral
(iniciativa popular del art. 87.3) solo si la remisión lo alcanza. -/
def Reglas.puedeIniciar (r : Reglas) (o : Organo) : Bool :=
  if o == .cuerpoElectoral then r.iniciativaPopular else r.iniciativa.contains o

/-- Art. 169: ¿puede iniciarse la reforma en esta situación? -/
def Reglas.iniciable (r : Reglas) (s : Situacion) : Bool := !r.vedadas.contains s

/-! ## Consecuencias -/

/-- Reformar cualquier artículo del Título preliminar (arts. 1 a 9) va por el
art. 168. -/
theorem titulo_preliminar_agravado (n : Nat) (h1 : 1 ≤ n) (h9 : n ≤ 9) :
    vigente.procedimiento (.parcial [.art n]) = .agravado := by
  have : n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6 ∨ n = 7 ∨ n = 8 ∨ n = 9 := by omega
  rcases this with h | h | h | h | h | h | h | h | h <;> subst h <;> decide

/-- Lectura literal: reformar solo el art. 14 va por el art. 167. -/
theorem art14_ordinario : vigente.procedimiento (.parcial [.art 14]) = .ordinario := by
  decide

/-- El art. 168 no se protege a sí mismo: reformarlo va por el art. 167. Es la
base formal del debate sobre la "doble reforma". -/
theorem art168_ordinario : vigente.procedimiento (.parcial [.art 168]) = .ordinario := by
  decide

/-- Ni el preámbulo ni ninguna disposición están protegidos por el art. 168,
con cualesquiera reglas: solo los artículos pertenecen a un Título. -/
theorem disposiciones_no_protegidas (r : Reglas) (n : Nat) :
    r.protege .preambulo = false ∧ r.protege (.adicional n) = false ∧
    r.protege (.transitoria n) = false ∧ r.protege .derogatoria = false ∧
    r.protege .final = false := ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- Una reforma que solo toca el preámbulo y las disposiciones va por el
art. 167. -/
theorem disposiciones_ordinario :
    vigente.procedimiento (.parcial [.preambulo, .adicional 1, .transitoria 1,
      .derogatoria, .final]) = .ordinario := by decide

/-- Añadir preceptos a una reforma agravada la mantiene agravada, con
cualesquiera reglas. -/
theorem agravado_mono (r : Reglas) (a b : List Precepto)
    (h : r.procedimiento (.parcial a) = .agravado) :
    r.procedimiento (.parcial (a ++ b)) = .agravado := by
  simp only [Reglas.procedimiento, List.any_append] at *
  split at h <;> simp_all

/-- Ampliar la lista de partes protegidas nunca rebaja el procedimiento. -/
theorem agravado_mono_protegidas (r : Reglas) (p : Parte) (a : Alcance)
    (h : r.procedimiento a = .agravado) :
    { r with protegidas := p :: r.protegidas }.procedimiento a = .agravado := by
  cases a with
  | total => simpa [Reglas.procedimiento] using h
  | parcial ps =>
    simp only [Reglas.procedimiento] at *
    split at h
    · rename_i hany
      have : (ps.any { r with protegidas := p :: r.protegidas }.protege) = true := by
        rw [List.any_eq_true] at hany ⊢
        obtain ⟨x, hx, hp⟩ := hany
        refine ⟨x, hx, ?_⟩
        cases x <;> simp_all [Reglas.protege]
        split <;> simp_all
      simp [this]
    · cases h

/-- Con las mayorías vigentes, toda reforma aprobada por el art. 167 reunió al
menos tres quintos del Congreso: la vía subsidiaria exige dos tercios, que es
más. -/
theorem aprobada167_congreso (t : Tramite167) (h : vigente.aprobada167 t) :
    Mayoria.tresQuintos.alcanzada t.inicial.congreso ∨
    (∃ i, t.comision = some i ∧ Mayoria.tresQuintos.alcanzada i.congreso) ∨
    (∃ c, t.congresoFinal = some c ∧ Mayoria.tresQuintos.alcanzada c) := by
  simp only [Reglas.aprobada167, Reglas.acuerdo, vigente, Bool.or_eq_true,
    Bool.and_eq_true] at h
  rcases h with (h | h) | h
  · exact .inl h.1
  · cases hc : t.comision with
    | none => simp [hc] at h
    | some i => simp [hc] at h; exact .inr (.inl ⟨i, rfl, by simpa using h.1⟩)
  · cases hc : t.congresoFinal with
    | none => simp [hc] at h
    | some c =>
      simp only [hc, Bool.and_eq_true] at h
      exact .inr (.inr ⟨c, rfl, Mayoria.tresQuintos_of_dosTercios h.2⟩)

/-- Con las mayorías vigentes, ninguna reforma se aprueba por el art. 167 sin
la mayoría absoluta del Senado en alguna votación. -/
theorem aprobada167_senado (t : Tramite167) (h : vigente.aprobada167 t)
    (h1 : t.inicial.senado.miembros > 0)
    (h2 : ∀ i, t.comision = some i → i.senado.miembros > 0) :
    Mayoria.absoluta.alcanzada t.inicial.senado ∨
    Mayoria.absoluta.alcanzada t.senadoUltimo := by
  simp only [Reglas.aprobada167, Reglas.acuerdo, vigente, Bool.or_eq_true,
    Bool.and_eq_true] at h
  rcases h with (h | h) | h
  · exact .inl (Mayoria.absoluta_of_tresQuintos h1 h.2)
  · cases hc : t.comision with
    | none => simp [hc] at h
    | some i =>
      simp only [hc, Bool.and_eq_true] at h
      refine .inr ?_
      simp only [Tramite167.senadoUltimo, hc]
      exact Mayoria.absoluta_of_tresQuintos (h2 i hc) h.2
  · cases hc : t.congresoFinal with
    | none => simp [hc] at h
    | some c => simp only [hc, Bool.and_eq_true] at h; exact .inr h.1

/-- El Congreso puede sacar adelante una reforma con el Senado por debajo de
tres quintos (art. 167.2). -/
example :
    vigente.aprobada167
      { inicial := ⟨⟨350, 350, 234, 116⟩, ⟨266, 266, 140, 126⟩⟩
        congresoFinal := some ⟨350, 350, 234, 116⟩ } = true ∧
    Mayoria.tresQuintos.alcanzada ⟨266, 266, 140, 126⟩ = false := by decide

/-- En el procedimiento agravado vigente siempre hay referéndum. -/
theorem agravado_referendum (ss : List Solicitud) :
    vigente.hayReferendum .agravado ss = true := rfl

/-- En el ordinario, sin solicitudes no hay referéndum. -/
theorem ordinario_sin_solicitud (r : Reglas) : r.hayReferendum .ordinario [] = false := rfl

/-- 35 Diputados bastan para pedir el referéndum en un Congreso de 350, y 34
no. -/
example : vigente.bastanParaReferendum 35 350 = true ∧
    vigente.bastanParaReferendum 34 350 = false := by decide

/-- La reforma no puede iniciarse en ninguno de los estados del art. 116. -/
theorem no_iniciable_en_estado (e : EstadoExcepcional) :
    vigente.iniciable (.estado e) = false := by cases e <;> decide

/-- La iniciativa popular no puede iniciar la reforma con el texto vigente. -/
theorem sin_iniciativa_popular : vigente.puedeIniciar .cuerpoElectoral = false := by decide

/-- La iniciativa popular de reforma depende solo de que la remisión del
art. 166 la alcance, con cualesquiera reglas. -/
theorem iniciativa_popular_iff (r : Reglas) :
    r.puedeIniciar .cuerpoElectoral = r.iniciativaPopular := by
  simp [Reglas.puedeIniciar]

/-! ## Invariantes -/

/-- Propiedades del Título X que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "revision_total_agravada"
    descripcion := "La revisión total sigue el procedimiento agravado."
    articulos := [art 168 1]
    vale := fun r => r.procedimiento .total == .agravado },
  { nombre := "titulo_preliminar_agravado"
    descripcion := "Reformar el Título preliminar exige el procedimiento agravado."
    articulos := [art 168 1]
    vale := fun r => (List.range 9).all fun i =>
      r.procedimiento (.parcial [.art (i + 1)]) == .agravado },
  { nombre := "art14_ordinario"
    descripcion := "Reformar solo el art. 14 sigue el procedimiento ordinario."
    articulos := [art 168 1, art 14]
    vale := fun r => r.procedimiento (.parcial [.art 14]) == .ordinario },
  { nombre := "art168_ordinario"
    descripcion := "El art. 168 no se protege a sí mismo (vía de la doble reforma)."
    articulos := [art 168 1]
    vale := fun r => r.procedimiento (.parcial [.art 168]) == .ordinario },
  { nombre := "agravado_mas_exigente"
    descripcion := "Las mayorías del art. 168 exigen al menos las del art. 167."
    articulos := [art 167 1, art 168 1, art 168 2]
    vale := fun r => r.mayoriaPrincipio.exigeAlMenos r.mayoriaOrdinaria &&
      r.mayoriaTextoAgravado.exigeAlMenos r.mayoriaOrdinaria },
  { nombre := "subsidiaria_mas_exigente"
    descripcion := "La vía del art. 167.2 pide al Congreso al menos lo que la del 167.1."
    articulos := [art 167 1, art 167 2]
    vale := fun r => r.mayoriaCongresoSubsidiaria.exigeAlMenos r.mayoriaOrdinaria },
  { nombre := "referendum_agravado"
    descripcion := "La reforma agravada se somete siempre a referéndum."
    articulos := [art 168 3]
    vale := fun r => r.hayReferendum .agravado [] },
  { nombre := "sin_reforma_en_estados_116"
    descripcion := "No se inicia la reforma en guerra ni en los estados del art. 116."
    articulos := [art 169, art 116]
    vale := fun r => [Situacion.guerra, .estado .alarma, .estado .excepcion,
      .estado .sitio].all (!r.iniciable ·) && r.iniciable .normalidad },
  { nombre := "sin_iniciativa_popular_de_reforma"
    descripcion := "El cuerpo electoral no puede iniciar la reforma constitucional."
    articulos := [art 166, art 87 3]
    vale := fun r => !r.puedeIniciar .cuerpoElectoral },
  { nombre := "plazo_referendum_en_dias"
    descripcion := "El plazo para pedir el referéndum del art. 167.3 se expresa en días."
    articulos := [art 167 3]
    vale := fun r => r.plazoReferendum.unidad == .dias }
]

/-- El texto vigente cumple todos los invariantes del Título X. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 166, .formalizado [``Reglas.iniciativa, ``Reglas.puedeIniciar]⟩,
  ⟨art 167 1, .formalizado [``Reglas.acuerdo, ``Reglas.aprobada167]⟩,
  ⟨art 167 2, .formalizado [``Reglas.aprobada167]⟩,
  ⟨art 167 3, .formalizado [``Reglas.solicitudValida, ``Reglas.hayReferendum]⟩,
  ⟨art 168 1, .formalizado [``Reglas.procedimiento, ``Reglas.disuelveCortes]⟩,
  ⟨art 168 2, .formalizado [``Reglas.aprobada168]⟩,
  ⟨art 168 3, .formalizado [``Reglas.hayReferendum]⟩,
  ⟨art 169, .formalizado [``Reglas.iniciable]⟩
]

#guard coberturaCompleta (articulos 166 169) cobertura

end CE78.TituloX
