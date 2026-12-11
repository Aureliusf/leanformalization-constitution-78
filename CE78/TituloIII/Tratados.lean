import CE78.Cobertura

/-!
# Título III, Capítulo tercero. De los Tratados Internacionales (arts. 93–96)

Qué vía de autorización corresponde a un tratado según su contenido, cuándo
puede el Estado prestar su consentimiento, quién puede llevarlo al Tribunal
Constitucional, cuándo forma parte del ordenamiento interno, cómo puede
alterarse y qué vía sigue su denuncia.

Sigue la forma de `CE78.TituloX`: `Reglas`, `vigente`, funciones sobre
`Reglas`, teoremas, `invariantes`, `cobertura`.
-/

namespace CE78.TituloIII.Tratados

/-! ## Reglas -/

/-- Art. 94.1: características de un tratado o convenio que exigen la previa
autorización de las Cortes Generales. Las letras c) y e) nombran dos cada
una. -/
inductive Supuesto where
  /-- Art. 94.1 a): carácter político. -/
  | politico
  /-- Art. 94.1 b): carácter militar. -/
  | militar
  /-- Art. 94.1 c): afecta a la integridad territorial del Estado. -/
  | integridadTerritorial
  /-- Art. 94.1 c): afecta a los derechos y deberes fundamentales
  establecidos en el Título I. -/
  | derechosYDeberesTituloI
  /-- Art. 94.1 d): implica obligaciones financieras para la Hacienda
  Pública. -/
  | obligacionesFinancieras
  /-- Art. 94.1 e): supone modificación o derogación de alguna ley. -/
  | modificaODerogaLey
  /-- Art. 94.1 e): exige medidas legislativas para su ejecución. -/
  | exigeMedidasLegislativas
  deriving DecidableEq, Repr

/-- Letra del art. 94.1 a la que pertenece el supuesto. -/
def Supuesto.letra : Supuesto → Char
  | .politico => 'a'
  | .militar => 'b'
  | .integridadTerritorial | .derechosYDeberesTituloI => 'c'
  | .obligacionesFinancieras => 'd'
  | .modificaODerogaLey | .exigeMedidasLegislativas => 'e'

/-- Vía por la que un tratado llega al consentimiento del Estado. La vía dice
qué precepto rige; la clase de norma y el órgano que autorizan los fijan los
campos de `Reglas`. -/
inductive Via where
  /-- Art. 93: tratado de cesión, autorizado mediante la norma que fije
  `Reglas.normaCesion`. -/
  | cesion
  /-- Art. 94.1: previa autorización de las Cortes Generales. -/
  | autorizacionCortes
  /-- Art. 94.2: información inmediata al Congreso y al Senado tras la
  conclusión. -/
  | informacion
  deriving DecidableEq, Repr

/-- Art. 96.1: formas en que se puede pretender derogar, modificar o
suspender las disposiciones de un tratado. -/
inductive FormaAlteracion where
  /-- La prevista en el propio tratado. -/
  | previstaEnElTratado
  /-- Las normas generales del Derecho internacional. -/
  | derechoInternacionalGeneral
  /-- Una norma interna posterior, sin más. -/
  | normaInterna (n : Norma)
  deriving DecidableEq, Repr

/-- Art. 96.1: dónde se publica oficialmente un tratado. -/
inductive LugarPublicacion where
  /-- En España. -/
  | espana
  /-- En el diario de la organización internacional o en otro Estado. -/
  | fueraDeEspana
  deriving DecidableEq, Repr

/-- Art. 96.1: operaciones sobre las disposiciones de un tratado. -/
inductive Alteracion where
  | derogacion | modificacion | suspension
  deriving DecidableEq, Repr

/-- Las reglas del Capítulo tercero del Título III como datos. Una enmienda
las cambia sustituyendo campos. -/
structure Reglas where
  /-- Art. 93: clase de norma que autoriza los tratados que atribuyen a una
  organización o institución internacional el ejercicio de competencias
  derivadas de la Constitución. -/
  normaCesion : Norma
  /-- Art. 93: quién garantiza el cumplimiento de esos tratados y de las
  resoluciones de los organismos titulares de la cesión, "según los casos". -/
  garantes : List Organo
  /-- Art. 94.1: quién autoriza. -/
  autorizante : Organo
  /-- Art. 94.1: la autorización es previa a la prestación del
  consentimiento. -/
  autorizacionPrevia : Bool
  /-- Art. 94.1: supuestos que exigen autorización, letras a) a e). -/
  supuestos : List Supuesto
  /-- Art. 94.2: quién ha de ser informado de la conclusión de los restantes
  tratados. -/
  informados : List Organo
  /-- Art. 94.2: la información ha de ser inmediata a la conclusión. -/
  informacionInmediata : Bool
  /-- Art. 95.1: un tratado con estipulaciones contrarias a la Constitución
  exige la previa revisión constitucional. -/
  contrarioExigeRevision : Bool
  /-- Art. 95.2: quién puede requerir la declaración. -/
  requirentes : List Organo
  /-- Art. 95.2: quién declara si existe la contradicción. -/
  organoDeclaracion : Organo
  /-- Art. 96.1: el tratado forma parte del ordenamiento interno solo una
  vez publicado oficialmente en España. -/
  exigePublicacion : Bool
  /-- Art. 96.1: dónde ha de publicarse oficialmente ("en España"). -/
  lugarPublicacion : LugarPublicacion
  /-- Art. 96.1: operaciones que solo caben por las formas admitidas. -/
  alteracionesLimitadas : List Alteracion
  /-- Art. 96.1: únicas formas admitidas. -/
  formasAlteracion : List FormaAlteracion
  /-- Art. 96.2: la denuncia sigue el procedimiento del art. 94. -/
  denunciaSegunArt94 : Bool
  deriving Repr

/-- El Capítulo tercero del Título III en vigor.

INTERPRETACIÓN (art. 95.2): "cualquiera de las Cámaras" son el Congreso y el
Senado, cada uno por sí. Se rechaza exigir el acuerdo de las dos.

INTERPRETACIÓN (art. 93): "las Cortes Generales o el Gobierno, según los
casos" se registra como lista de garantes; el texto no reparte los casos y el
modelo tampoco. -/
def vigente : Reglas where
  normaCesion := .leyOrganica
  garantes := [.cortesGenerales, .gobierno]
  autorizante := .cortesGenerales
  autorizacionPrevia := true
  supuestos := [.politico, .militar, .integridadTerritorial, .derechosYDeberesTituloI,
    .obligacionesFinancieras, .modificaODerogaLey, .exigeMedidasLegislativas]
  informados := [.congreso, .senado]
  informacionInmediata := true
  contrarioExigeRevision := true
  requirentes := [.gobierno, .congreso, .senado]
  organoDeclaracion := .tribunalConstitucional
  exigePublicacion := true
  lugarPublicacion := .espana
  alteracionesLimitadas := [.derogacion, .modificacion, .suspension]
  formasAlteracion := [.previstaEnElTratado, .derechoInternacionalGeneral]
  denunciaSegunArt94 := true

/-! ## Clasificación (arts. 93 y 94) -/

/-- Un tratado o convenio, con lo que los arts. 93 a 95 miran de él. -/
structure Tratado where
  /-- Art. 93: atribuye a una organización o institución internacional el
  ejercicio de competencias derivadas de la Constitución. -/
  cedeCompetencias : Bool
  /-- Art. 94.1: características que presenta. -/
  caracteres : List Supuesto
  /-- Art. 95.1: contiene estipulaciones contrarias a la Constitución. -/
  contrarioALaConstitucion : Bool
  deriving Repr

/-- Art. 94.1: el tratado presenta alguno de los supuestos que exigen
autorización. -/
def Reglas.exigeAutorizacion (r : Reglas) (t : Tratado) : Bool :=
  t.caracteres.any r.supuestos.contains

/-- Art. 94: vía del tratado mirando solo el art. 94: autorización previa si
presenta algún supuesto del apartado 1, información en los restantes
(apartado 2). -/
def Reglas.viaArt94 (r : Reglas) (t : Tratado) : Via :=
  if r.exigeAutorizacion t then .autorizacionCortes else .informacion

/-- Arts. 93 y 94: vía que corresponde al tratado.

INTERPRETACIÓN: el art. 93 prevalece sobre el art. 94. Un tratado que cede
el ejercicio de competencias derivadas de la Constitución va por ley
orgánica aunque sea además político o exija medidas legislativas; la ley
orgánica es la autorización de las Cortes. Se rechaza acumular las dos
autorizaciones y se rechaza que un supuesto del art. 94.1 rebaje la vía. -/
def Reglas.via (r : Reglas) (t : Tratado) : Via :=
  if t.cedeCompetencias then .cesion else r.viaArt94 t

/-- Arts. 93 y 94.1: clase de norma que ha de autorizar la celebración.
`none` cuando el texto no fija la clase de norma: en el art. 94.1 basta la
autorización de las Cortes, y en el art. 94.2 no hace falta ninguna. -/
def Reglas.normaAutorizacion (r : Reglas) (t : Tratado) : Option Norma :=
  match r.via t with
  | .cesion => some r.normaCesion
  | _ => none

/-- Art. 94.1: órgano que ha de autorizar la celebración, si alguno. El
art. 93 fija la norma y no nombra el órgano. -/
def Reglas.organoAutorizacion (r : Reglas) (t : Tratado) : Option Organo :=
  match r.via t with
  | .autorizacionCortes => some r.autorizante
  | _ => none

/-- Art. 93: ¿garantiza este órgano el cumplimiento de los tratados de
cesión? -/
def Reglas.esGarante (r : Reglas) (o : Organo) : Bool := r.garantes.contains o

/-! ## Consentimiento (arts. 94 y 95) -/

/-- La autorización que de hecho se ha obtenido para celebrar un tratado. -/
structure Autorizacion where
  /-- Órgano que la ha dado. -/
  organo : Organo
  /-- Clase de norma en que consta; `none` si es un acuerdo sin forma de
  norma. -/
  norma : Option Norma
  /-- Es anterior a la prestación del consentimiento. -/
  anterior : Bool
  deriving Repr

/-- Lo que ha ocurrido antes de que el Estado preste su consentimiento. -/
structure Celebracion where
  tratado : Tratado
  /-- Autorización obtenida, si alguna. -/
  autorizacion : Option Autorizacion
  /-- Se ha hecho antes la revisión constitucional que salva la
  contradicción. -/
  revisionPrevia : Bool
  deriving Repr

/-- Arts. 93 y 94.1: la autorización obtenida es la que corresponde al
tratado: en la norma de `normaCesion` para una cesión, del órgano de
`autorizante` para un supuesto del art. 94.1, y anterior al consentimiento
si `autorizacionPrevia` lo exige. La vía de información no pide
autorización.

INTERPRETACIÓN: una ley orgánica de las Cortes Generales vale como
autorización del art. 94.1, porque es un acto del órgano que ese apartado
nombra y el apartado no fija la forma. Al revés no: la autorización de las
Cortes que no es ley orgánica no sirve para un tratado del art. 93, que fija
la norma. Se rechaza que la autorización simple del art. 94.1 sirva para una
cesión.

INTERPRETACIÓN (art. 93): el artículo fija la clase de norma y no nombra el
órgano; el modelo comprueba la norma y no el órgano, que resulta de quién
aprueba esa clase de norma. Se rechaza añadir un órgano que el texto no
dice. -/
def Reglas.autorizado (r : Reglas) (c : Celebracion) : Bool :=
  match r.via c.tratado, c.autorizacion with
  | .informacion, _ => true
  | _, none => false
  | .cesion, some a => a.norma == some r.normaCesion &&
      (!r.autorizacionPrevia || a.anterior)
  | .autorizacionCortes, some a => a.organo == r.autorizante &&
      (!r.autorizacionPrevia || a.anterior)

/-- Art. 95.1: el tratado no tropieza con la Constitución, o se ha revisado
antes.

INTERPRETACIÓN: la contradicción es un dato del tratado; la declaración del
Tribunal Constitucional (art. 95.2) la constata, no la crea. Se rechaza que
sin requerimiento al Tribunal no haya contradicción que impida celebrar. -/
def Reglas.salvaConstitucion (r : Reglas) (c : Celebracion) : Bool :=
  !(r.contrarioExigeRevision && c.tratado.contrarioALaConstitucion) || c.revisionPrevia

/-- Arts. 93, 94.1 y 95.1: el Estado puede prestar su consentimiento. -/
def Reglas.puedeConsentir (r : Reglas) (c : Celebracion) : Bool :=
  r.autorizado c && r.salvaConstitucion c

/-- Art. 94.2: órganos a los que hay que informar de inmediato de la
conclusión del tratado. Ninguno si el tratado pasó por las Cortes. -/
def Reglas.aInformar (r : Reglas) (t : Tratado) : List Organo :=
  match r.via t with
  | .informacion => r.informados
  | _ => []

/-- Art. 94.2: una comunicación a una Cámara sobre un tratado. -/
structure Informe where
  /-- A quién se informa. -/
  organo : Organo
  /-- Se informa de la conclusión: el tratado ya está concluido. -/
  trasLaConclusion : Bool
  /-- La información sigue de inmediato a la conclusión. "Inmediatamente" es
  textura abierta: el modelo lo recibe como hecho del caso. -/
  inmediato : Bool
  deriving Repr

/-- Art. 94.2: el informe cumple: informa de un tratado ya concluido y lo
hace de inmediato. -/
def Reglas.informeValido (r : Reglas) (i : Informe) : Bool :=
  i.trasLaConclusion && (!r.informacionInmediata || i.inmediato)

/-- Art. 94.2: cada órgano que había que informar ha recibido un informe
válido.

INTERPRETACIÓN: "informados de la conclusión" pide un informe posterior a la
conclusión; un aviso previo de que se va a concluir no cumple. Se rechaza
dar por informada a la Cámara con cualquier comunicación, sea cuando sea. -/
def Reglas.informacionCumplida (r : Reglas) (t : Tratado) (informes : List Informe) : Bool :=
  (r.aInformar t).all fun o => informes.any fun i => i.organo == o && r.informeValido i

/-- Art. 95.2: ¿puede este órgano requerir al Tribunal Constitucional? -/
def Reglas.puedeRequerir (r : Reglas) (o : Organo) : Bool := r.requirentes.contains o

/-! ## Efectos y denuncia (art. 96) -/

/-- Art. 96.1: una publicación de un tratado. -/
structure Publicacion where
  /-- Es una publicación oficial. -/
  oficial : Bool
  /-- Dónde se hace. -/
  lugar : LugarPublicacion
  deriving Repr

/-- Art. 96.1: la publicación es oficial y en el lugar que el texto pide. -/
def Reglas.publicacionValida (r : Reglas) (p : Publicacion) : Bool :=
  p.oficial && p.lugar == r.lugarPublicacion

/-- Art. 96.1: el tratado forma parte del ordenamiento interno: válidamente
celebrado y, si se exige, publicado oficialmente en España. `publicacion` es
`none` si no se ha publicado. -/
def Reglas.formaParteDelOrdenamiento (r : Reglas) (validamenteCelebrado : Bool)
    (publicacion : Option Publicacion) : Bool :=
  validamenteCelebrado &&
  (!r.exigePublicacion || match publicacion with
    | some p => r.publicacionValida p
    | none => false)

/-- Art. 96.1: ¿cabe esta operación sobre las disposiciones del tratado por
esta forma? -/
def Reglas.alteracionValida (r : Reglas) (a : Alteracion) (f : FormaAlteracion) : Bool :=
  !r.alteracionesLimitadas.contains a || r.formasAlteracion.contains f

/-- Art. 96.2: vía que sigue la denuncia del tratado.

INTERPRETACIÓN: "el mismo procedimiento previsto para su aprobación en el
artículo 94" remite solo al art. 94, por su número. La denuncia de un
tratado celebrado por el art. 93 se clasifica por sus caracteres del
art. 94 y no exige ley orgánica: si no presenta ninguno, basta informar a
las Cámaras. El resultado es asimétrico (entrar por ley orgánica, salir
informando; ver `denuncia_asimetrica`) y es el que da la letra: el apartado
pudo remitir al "procedimiento previsto para su aprobación" sin más y citó
un solo artículo. Se rechaza extender la remisión al art. 93, que el
apartado no cita, y se rechaza exigir para la denuncia la norma que autorizó
la celebración. La asimetría no alcanza a la entrada: para celebrar, la ley
orgánica vale como autorización del art. 94.1 (ver `Reglas.autorizado`)
porque allí el texto nombra al órgano y no la forma. -/
def Reglas.viaDenuncia (r : Reglas) (t : Tratado) : Via :=
  if r.denunciaSegunArt94 then r.viaArt94 t else .informacion

/-! ## Consecuencias -/

/-- La clasificación es total y excluyente: todo tratado va por una vía, y
cada vía se caracteriza por los datos del tratado, con cualesquiera reglas. -/
theorem via_total (r : Reglas) (t : Tratado) :
    (r.via t = .cesion ↔ t.cedeCompetencias = true) ∧
    (r.via t = .autorizacionCortes ↔
      t.cedeCompetencias = false ∧ r.exigeAutorizacion t = true) ∧
    (r.via t = .informacion ↔
      t.cedeCompetencias = false ∧ r.exigeAutorizacion t = false) := by
  simp only [Reglas.via, Reglas.viaArt94]
  cases t.cedeCompetencias <;> cases r.exigeAutorizacion t <;> simp

/-- Un tratado del art. 93 nunca va por la mera información del art. 94.2,
con cualesquiera reglas y tenga los caracteres que tenga. -/
theorem cesion_nunca_informacion (r : Reglas) (t : Tratado)
    (h : t.cedeCompetencias = true) : r.via t ≠ .informacion := by
  simp [Reglas.via, h]

/-- Ni por la autorización simple del art. 94.1: exige ley orgánica. -/
theorem cesion_exige_ley_organica (t : Tratado) (h : t.cedeCompetencias = true) :
    vigente.normaAutorizacion t = some .leyOrganica := by
  simp [Reglas.normaAutorizacion, Reglas.via, h, vigente]

/-- La norma y el órgano exigidos salen de los campos, con cualesquiera
reglas: una cesión pide la norma de `normaCesion` y un supuesto del
art. 94.1 pide al órgano de `autorizante`. -/
theorem autorizacion_segun_campos (r : Reglas) (t : Tratado) :
    (t.cedeCompetencias = true → r.normaAutorizacion t = some r.normaCesion) ∧
    (t.cedeCompetencias = false → r.exigeAutorizacion t = true →
      r.organoAutorizacion t = some r.autorizante) := by
  constructor
  · intro h; simp [Reglas.normaAutorizacion, Reglas.via, h]
  · intro h h'; simp [Reglas.organoAutorizacion, Reglas.via, Reglas.viaArt94, h, h']

/-- Quien está autorizado para una cesión tiene una autorización en la norma
de `normaCesion`, y para un supuesto del art. 94.1, una del órgano de
`autorizante`, con cualesquiera reglas. -/
theorem autorizado_segun_campos (r : Reglas) (c : Celebracion)
    (h : r.autorizado c = true) :
    (r.via c.tratado = .cesion → ∃ a, c.autorizacion = some a ∧
      a.norma = some r.normaCesion) ∧
    (r.via c.tratado = .autorizacionCortes → ∃ a, c.autorizacion = some a ∧
      a.organo = r.autorizante) := by
  unfold Reglas.autorizado at h
  constructor <;> intro hv <;> rw [hv] at h <;> cases ha : c.autorizacion with
  | none => simp [ha] at h
  | some a => exact ⟨a, rfl, by simp [ha] at h; exact h.1⟩

/-- Los campos gobiernan la autorización. Si una enmienda pasara la cesión a
ley ordinaria, la ley orgánica dejaría de servir y serviría la ordinaria; si
pasara la autorización del art. 94.1 al Gobierno, la de las Cortes dejaría
de servir. -/
example :
    let cesion : Tratado := ⟨true, [], false⟩
    let politico : Tratado := ⟨false, [.politico], false⟩
    { vigente with normaCesion := .leyOrdinaria }.puedeConsentir
      ⟨cesion, some ⟨.cortesGenerales, some .leyOrganica, true⟩, false⟩ = false ∧
    { vigente with normaCesion := .leyOrdinaria }.puedeConsentir
      ⟨cesion, some ⟨.cortesGenerales, some .leyOrdinaria, true⟩, false⟩ = true ∧
    { vigente with autorizante := .gobierno }.puedeConsentir
      ⟨politico, some ⟨.cortesGenerales, none, true⟩, false⟩ = false ∧
    { vigente with autorizante := .gobierno }.puedeConsentir
      ⟨politico, some ⟨.gobierno, none, true⟩, false⟩ = true := by decide

/-- Añadir caracteres a un tratado nunca rebaja su vía a la información. -/
theorem via_mono (r : Reglas) (t : Tratado) (s : Supuesto)
    (h : r.via t ≠ .informacion) :
    r.via { t with caracteres := s :: t.caracteres } ≠ .informacion := by
  cases hc : t.cedeCompetencias <;> cases hx : t.caracteres.any r.supuestos.contains <;>
    simp_all [Reglas.via, Reglas.viaArt94, Reglas.exigeAutorizacion]

/-- Ampliar la lista del art. 94.1 nunca rebaja la vía de un tratado. -/
theorem via_mono_supuestos (r : Reglas) (t : Tratado) (s : Supuesto)
    (h : r.via t ≠ .informacion) :
    { r with supuestos := s :: r.supuestos }.via t ≠ .informacion := by
  simp only [Reglas.via, Reglas.viaArt94, Reglas.exigeAutorizacion] at h ⊢
  cases hc : t.cedeCompetencias
  · have hany : t.caracteres.any r.supuestos.contains = true := by
      cases hx : t.caracteres.any r.supuestos.contains <;> simp_all
    have : t.caracteres.any (s :: r.supuestos).contains = true := by
      rw [List.any_eq_true] at hany ⊢
      obtain ⟨x, hx, hp⟩ := hany
      exact ⟨x, hx, by simp_all⟩
    simp [this]
  · simp

/-- Cada supuesto del art. 94.1 basta por sí solo para exigir la autorización
de las Cortes. -/
theorem cada_supuesto_autoriza (s : Supuesto) :
    vigente.via ⟨false, [s], false⟩ = .autorizacionCortes := by cases s <;> decide

/-- Un tratado sin ninguno de los supuestos va por el art. 94.2: se informa
al Congreso y al Senado, y no a otros. -/
theorem restantes_informacion :
    vigente.via ⟨false, [], false⟩ = .informacion ∧
    vigente.aInformar ⟨false, [], false⟩ = [.congreso, .senado] ∧
    vigente.informacionCumplida ⟨false, [], false⟩
      [⟨.senado, true, true⟩, ⟨.congreso, true, true⟩] = true ∧
    vigente.informacionCumplida ⟨false, [], false⟩ [⟨.congreso, true, true⟩] = false := by
  decide

/-- La información del art. 94.2 es de la conclusión e inmediata: no cumple
el aviso anterior a la conclusión ni el informe tardío, aunque lleguen a las
dos Cámaras. -/
theorem informacion_inmediata :
    vigente.informacionCumplida ⟨false, [], false⟩
      [⟨.congreso, false, true⟩, ⟨.senado, false, true⟩] = false ∧
    vigente.informacionCumplida ⟨false, [], false⟩
      [⟨.congreso, true, false⟩, ⟨.senado, true, true⟩] = false ∧
    vigente.informacionCumplida ⟨false, [], false⟩
      [⟨.congreso, true, false⟩, ⟨.congreso, true, true⟩, ⟨.senado, true, true⟩] = true := by
  decide

/-- La denuncia sigue la vía del art. 94 del tratado, con cualesquiera reglas
que mantengan la remisión. -/
theorem denuncia_via_art94 (r : Reglas) (t : Tratado) (hr : r.denunciaSegunArt94 = true) :
    r.viaDenuncia t = r.viaArt94 t := by
  simp [Reglas.viaDenuncia, hr]

/-- La denuncia exige la misma vía que la celebración en todo tratado
celebrado por el art. 94. -/
theorem denuncia_misma_via (r : Reglas) (t : Tratado) (hr : r.denunciaSegunArt94 = true)
    (ht : t.cedeCompetencias = false) : r.viaDenuncia t = r.via t := by
  simp [Reglas.viaDenuncia, Reglas.via, hr, ht]

/-- La denuncia nunca sigue la vía de cesión del art. 93, y por tanto nunca
exige ley orgánica, con cualesquiera reglas. -/
theorem denuncia_sin_ley_organica (r : Reglas) (t : Tratado) :
    r.viaDenuncia t ≠ .cesion := by
  simp only [Reglas.viaDenuncia, Reglas.viaArt94]
  repeat' split
  all_goals simp

/-- Asimetría de la lectura literal del art. 96.2: todo tratado de cesión
sin caracteres del art. 94.1 entra por la vía del art. 93, con la norma de
`normaCesion`, y su denuncia solo pide informar a las Cámaras. Vale con
cualesquiera reglas que mantengan la remisión al art. 94. -/
theorem denuncia_asimetrica (r : Reglas) (t : Tratado) (hr : r.denunciaSegunArt94 = true)
    (hc : t.cedeCompetencias = true) (hx : r.exigeAutorizacion t = false) :
    r.via t = .cesion ∧ r.normaAutorizacion t = some r.normaCesion ∧
    r.viaDenuncia t = .informacion := by
  simp [Reglas.via, Reglas.normaAutorizacion, Reglas.viaDenuncia, Reglas.viaArt94, hr, hc, hx]

/-- La asimetría en el texto vigente: celebrar una cesión sin caracteres del
art. 94.1 exige ley orgánica previa, y denunciarla, solo informar. En la
entrada, en cambio, la ley orgánica sí vale para un tratado político del
art. 94.1. -/
theorem denuncia_asimetrica_vigente :
    vigente.normaAutorizacion ⟨true, [], false⟩ = some .leyOrganica ∧
    vigente.puedeConsentir ⟨⟨true, [], false⟩, none, false⟩ = false ∧
    vigente.viaDenuncia ⟨true, [], false⟩ = .informacion ∧
    vigente.puedeConsentir
      ⟨⟨false, [.politico], false⟩, some ⟨.cortesGenerales, some .leyOrganica, true⟩, false⟩
      = true := by decide

/-- Sin revisión previa, el Estado no puede consentir en un tratado contrario
a la Constitución, por mucha autorización que tenga. -/
theorem contrario_exige_revision (c : Celebracion)
    (ht : c.tratado.contrarioALaConstitucion = true) (hr : c.revisionPrevia = false) :
    vigente.puedeConsentir c = false := by
  simp [Reglas.puedeConsentir, Reglas.salvaConstitucion, ht, hr, vigente]

/-- Quien puede consentir en un tratado de cesión tiene autorización por ley
orgánica anterior al consentimiento. -/
theorem consentir_cesion (c : Celebracion) (ht : c.tratado.cedeCompetencias = true)
    (h : vigente.puedeConsentir c = true) :
    ∃ a, c.autorizacion = some a ∧ a.norma = some .leyOrganica ∧ a.anterior = true := by
  simp only [Reglas.puedeConsentir, Bool.and_eq_true] at h
  have h1 := h.1
  unfold Reglas.autorizado at h1
  simp only [Reglas.via, ht, ite_true] at h1
  cases ha : c.autorizacion with
  | none => simp [ha] at h1
  | some a =>
    simp only [ha, Bool.and_eq_true, beq_iff_eq] at h1
    exact ⟨a, rfl, h1.1, by simpa [vigente] using h1.2⟩

/-- Casos de consentimiento: la autorización de las Cortes sin ley orgánica
no sirve para una cesión, la ley orgánica sí; la ley orgánica sirve para un
tratado político; la autorización del Gobierno no sirve para uno militar, ni
la posterior de las Cortes, ni la falta de autorización; y un tratado sin
supuestos no necesita ninguna. -/
theorem consentimiento_ejemplos :
    vigente.puedeConsentir
      ⟨⟨true, [.politico], false⟩, some ⟨.cortesGenerales, none, true⟩, false⟩ = false ∧
    vigente.puedeConsentir
      ⟨⟨true, [.politico], false⟩, some ⟨.cortesGenerales, some .leyOrganica, true⟩, false⟩
      = true ∧
    vigente.puedeConsentir
      ⟨⟨false, [.politico], false⟩, some ⟨.cortesGenerales, some .leyOrganica, true⟩, false⟩
      = true ∧
    vigente.puedeConsentir
      ⟨⟨false, [.militar], false⟩, some ⟨.gobierno, none, true⟩, false⟩ = false ∧
    vigente.puedeConsentir
      ⟨⟨false, [.militar], false⟩, some ⟨.cortesGenerales, none, false⟩, false⟩ = false ∧
    vigente.puedeConsentir ⟨⟨false, [.militar], false⟩, none, false⟩ = false ∧
    vigente.puedeConsentir ⟨⟨false, [], false⟩, none, false⟩ = true ∧
    vigente.puedeConsentir ⟨⟨false, [], true⟩, none, true⟩ = true := by decide

/-- Pueden requerir al Tribunal Constitucional el Gobierno, el Congreso y el
Senado; no el Rey ni una Comunidad Autónoma. -/
theorem requirentes_art95 :
    vigente.puedeRequerir .gobierno = true ∧ vigente.puedeRequerir .congreso = true ∧
    vigente.puedeRequerir .senado = true ∧ vigente.puedeRequerir .rey = false ∧
    vigente.puedeRequerir .comunidadAutonoma = false := by decide

/-- Ninguna norma interna, de la clase que sea, deroga, modifica ni suspende
por sí sola las disposiciones de un tratado. -/
theorem tratado_resiste_norma_interna (a : Alteracion) (n : Norma) :
    vigente.alteracionValida a (.normaInterna n) = false := by
  cases a <;> cases n <;> decide

/-- Las formas del propio tratado y del Derecho internacional general sí
valen para cualquier operación. -/
theorem alteracion_admitida (a : Alteracion) :
    vigente.alteracionValida a .previstaEnElTratado = true ∧
    vigente.alteracionValida a .derechoInternacionalGeneral = true := by
  cases a <;> decide

/-- Sin publicación oficial en España, el tratado válidamente celebrado no
forma parte del ordenamiento interno: no basta la publicación oficial fuera
de España ni una publicación no oficial en España. Sin celebración válida,
tampoco con publicación. -/
theorem publicacion_necesaria :
    vigente.formaParteDelOrdenamiento true (some ⟨true, .espana⟩) = true ∧
    vigente.formaParteDelOrdenamiento true none = false ∧
    vigente.formaParteDelOrdenamiento true (some ⟨true, .fueraDeEspana⟩) = false ∧
    vigente.formaParteDelOrdenamiento true (some ⟨false, .espana⟩) = false ∧
    vigente.formaParteDelOrdenamiento false (some ⟨true, .espana⟩) = false := by decide

/-! ## Invariantes -/

/-- Propiedades del Capítulo que el comprobador vigila ante una enmienda. -/
def invariantes : List (Invariante Reglas) := [
  { nombre := "cesion_por_ley_organica"
    descripcion := "Ceder el ejercicio de competencias derivadas de la Constitución \
      exige ley orgánica."
    articulos := [art 93]
    vale := fun r => r.normaAutorizacion ⟨true, [], false⟩ == some .leyOrganica },
  { nombre := "supuestos_art94_completos"
    descripcion := "Cada supuesto de las letras a) a e) exige la autorización de las \
      Cortes."
    articulos := [art 94 1]
    vale := fun r => [Supuesto.politico, .militar, .integridadTerritorial,
      .derechosYDeberesTituloI, .obligacionesFinancieras, .modificaODerogaLey,
      .exigeMedidasLegislativas].all fun s =>
        r.via ⟨false, [s], false⟩ == .autorizacionCortes },
  { nombre := "autorizacion_previa"
    descripcion := "La autorización de las Cortes es anterior al consentimiento."
    articulos := [art 94 1]
    vale := fun r => r.autorizante == .cortesGenerales &&
      !r.puedeConsentir
        ⟨⟨false, [.politico], false⟩, some ⟨r.autorizante, none, false⟩, false⟩ &&
      r.puedeConsentir
        ⟨⟨false, [.politico], false⟩, some ⟨r.autorizante, none, true⟩, false⟩ &&
      !r.puedeConsentir ⟨⟨false, [.politico], false⟩, none, false⟩ },
  { nombre := "restantes_informados"
    descripcion := "De los tratados sin autorización se informa al Congreso y al Senado."
    articulos := [art 94 2]
    vale := fun r => r.via ⟨false, [], false⟩ == .informacion &&
      [Organo.congreso, .senado].all (r.aInformar ⟨false, [], false⟩).contains &&
      !r.informacionCumplida ⟨false, [], false⟩
        [⟨.congreso, true, false⟩, ⟨.senado, true, false⟩] },
  { nombre := "tratado_bajo_la_constitucion"
    descripcion := "No se celebra un tratado contrario a la Constitución sin revisarla \
      antes."
    articulos := [art 95 1]
    vale := fun r => !r.puedeConsentir ⟨⟨false, [], true⟩, none, false⟩ &&
      r.puedeConsentir ⟨⟨false, [], true⟩, none, true⟩ },
  { nombre := "control_previo_accesible"
    descripcion := "El Gobierno y cada Cámara pueden requerir al Tribunal \
      Constitucional."
    articulos := [art 95 2]
    vale := fun r => [Organo.gobierno, .congreso, .senado].all r.puedeRequerir &&
      r.organoDeclaracion == .tribunalConstitucional },
  { nombre := "tratado_resiste_ley_interna"
    descripcion := "Una ley interna no deroga, modifica ni suspende un tratado."
    articulos := [art 96 1]
    vale := fun r => [Alteracion.derogacion, .modificacion, .suspension].all fun a =>
      [Norma.leyOrganica, .leyOrdinaria, .decretoLey, .decretoLegislativo].all fun n =>
        !r.alteracionValida a (.normaInterna n) },
  { nombre := "publicacion_necesaria"
    descripcion := "El tratado no publicado oficialmente en España no forma parte del \
      ordenamiento interno."
    articulos := [art 96 1]
    vale := fun r => !r.formaParteDelOrdenamiento true none &&
      !r.formaParteDelOrdenamiento true (some ⟨true, .fueraDeEspana⟩) &&
      r.formaParteDelOrdenamiento true (some ⟨true, .espana⟩) },
  { nombre := "denuncia_como_aprobacion"
    descripcion := "La denuncia de un tratado del art. 94 sigue la vía de su \
      aprobación."
    articulos := [art 96 2, art 94 1, art 94 2]
    vale := fun r =>
      r.viaDenuncia ⟨false, [.politico], false⟩ == r.via ⟨false, [.politico], false⟩ &&
      r.viaDenuncia ⟨false, [], false⟩ == r.via ⟨false, [], false⟩ }
]

/-- El texto vigente cumple todos los invariantes del Capítulo. -/
theorem invariantes_vigente : invariantes.all (·.vale vigente) = true := by decide

/-! ## Cobertura -/

def cobertura : List Cobertura := [
  ⟨art 93, .formalizado [``Reglas.normaCesion, ``Reglas.via, ``Reglas.normaAutorizacion,
    ``Reglas.autorizado, ``Reglas.esGarante]⟩,
  ⟨art 94 1, .formalizado [``Reglas.exigeAutorizacion, ``Reglas.viaArt94,
    ``Reglas.organoAutorizacion, ``Reglas.autorizado]⟩,
  ⟨art 94 2, .formalizado [``Reglas.aInformar, ``Reglas.informeValido,
    ``Reglas.informacionCumplida]⟩,
  ⟨art 95 1, .formalizado [``Reglas.salvaConstitucion, ``Reglas.puedeConsentir]⟩,
  ⟨art 95 2, .formalizado [``Reglas.puedeRequerir, ``Reglas.organoDeclaracion]⟩,
  ⟨art 96 1, .formalizado [``Reglas.publicacionValida, ``Reglas.formaParteDelOrdenamiento,
    ``Reglas.alteracionValida]⟩,
  ⟨art 96 2, .formalizado [``Reglas.viaDenuncia]⟩
]

#guard coberturaCompleta (articulos 93 96) cobertura

end CE78.TituloIII.Tratados
