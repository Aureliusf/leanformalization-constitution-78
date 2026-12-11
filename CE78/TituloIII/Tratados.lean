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

/-- Vía por la que un tratado llega al consentimiento del Estado. -/
inductive Via where
  /-- Art. 93: autorización mediante ley orgánica. -/
  | leyOrganica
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
  contrarioExigeRevision := true
  requirentes := [.gobierno, .congreso, .senado]
  organoDeclaracion := .tribunalConstitucional
  exigePublicacion := true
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
  if t.cedeCompetencias then .leyOrganica else r.viaArt94 t

/-- Arts. 93 y 94.1: clase de norma o acto que autoriza la celebración.
`none` cuando no hace falta autorización. -/
def Reglas.normaAutorizacion (r : Reglas) (t : Tratado) : Option Norma :=
  match r.via t with
  | .leyOrganica => some r.normaCesion
  | _ => none

/-- Art. 93: ¿garantiza este órgano el cumplimiento de los tratados de
cesión? -/
def Reglas.esGarante (r : Reglas) (o : Organo) : Bool := r.garantes.contains o

/-! ## Consentimiento (arts. 94 y 95) -/

/-- Lo que ha ocurrido antes de que el Estado preste su consentimiento. -/
structure Celebracion where
  tratado : Tratado
  /-- Vía de autorización que se ha seguido, si alguna. -/
  autorizadoPor : Option Via
  /-- La autorización es anterior a la prestación del consentimiento. -/
  autorizacionAnterior : Bool
  /-- Se ha hecho antes la revisión constitucional que salva la
  contradicción. -/
  revisionPrevia : Bool
  deriving Repr

/-- Arts. 93 y 94.1: la autorización obtenida es la que corresponde al
tratado. La vía de información no pide autorización.

INTERPRETACIÓN: cada vía se satisface solo con su propia autorización, o con
la de ley orgánica cuando bastaba la de las Cortes, porque la ley orgánica es
un acto de las Cortes Generales. Se rechaza que la autorización simple del
art. 94.1 sirva para un tratado del art. 93. -/
def Reglas.autorizado (r : Reglas) (c : Celebracion) : Bool :=
  match r.via c.tratado with
  | .leyOrganica => c.autorizadoPor == some .leyOrganica &&
      (!r.autorizacionPrevia || c.autorizacionAnterior)
  | .autorizacionCortes =>
      (c.autorizadoPor == some .autorizacionCortes || c.autorizadoPor == some .leyOrganica) &&
      (!r.autorizacionPrevia || c.autorizacionAnterior)
  | .informacion => true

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

/-- Art. 94.2: se ha informado a todos los que había que informar. -/
def Reglas.informacionCumplida (r : Reglas) (t : Tratado) (informadosYa : List Organo) : Bool :=
  (r.aInformar t).all informadosYa.contains

/-- Art. 95.2: ¿puede este órgano requerir al Tribunal Constitucional? -/
def Reglas.puedeRequerir (r : Reglas) (o : Organo) : Bool := r.requirentes.contains o

/-! ## Efectos y denuncia (art. 96) -/

/-- Art. 96.1: el tratado forma parte del ordenamiento interno. -/
def Reglas.formaParteDelOrdenamiento (r : Reglas)
    (validamenteCelebrado publicadoOficialmente : Bool) : Bool :=
  validamenteCelebrado && (!r.exigePublicacion || publicadoOficialmente)

/-- Art. 96.1: ¿cabe esta operación sobre las disposiciones del tratado por
esta forma? -/
def Reglas.alteracionValida (r : Reglas) (a : Alteracion) (f : FormaAlteracion) : Bool :=
  !r.alteracionesLimitadas.contains a || r.formasAlteracion.contains f

/-- Art. 96.2: vía que sigue la denuncia del tratado.

INTERPRETACIÓN: "el mismo procedimiento previsto para su aprobación en el
artículo 94" remite solo al art. 94. La denuncia de un tratado celebrado por
el art. 93 se clasifica por sus caracteres del art. 94 y no exige ley
orgánica. Se rechaza extender la remisión al art. 93, que el apartado no
cita. -/
def Reglas.viaDenuncia (r : Reglas) (t : Tratado) : Via :=
  if r.denunciaSegunArt94 then r.viaArt94 t else .informacion

/-! ## Consecuencias -/

/-- La clasificación es total y excluyente: todo tratado va por una vía, y
cada vía se caracteriza por los datos del tratado, con cualesquiera reglas. -/
theorem via_total (r : Reglas) (t : Tratado) :
    (r.via t = .leyOrganica ↔ t.cedeCompetencias = true) ∧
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
    vigente.informacionCumplida ⟨false, [], false⟩ [.senado, .congreso] = true ∧
    vigente.informacionCumplida ⟨false, [], false⟩ [.congreso] = false := by decide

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

/-- La denuncia nunca exige ley orgánica, con cualesquiera reglas. -/
theorem denuncia_sin_ley_organica (r : Reglas) (t : Tratado) :
    r.viaDenuncia t ≠ .leyOrganica := by
  simp only [Reglas.viaDenuncia, Reglas.viaArt94]
  repeat' split
  all_goals simp

/-- Consecuencia de la lectura literal del art. 96.2: un tratado de cesión
sin caracteres del art. 94.1 entra por ley orgánica y su denuncia solo pide
informar a las Cámaras. -/
example :
    vigente.via ⟨true, [], false⟩ = .leyOrganica ∧
    vigente.viaDenuncia ⟨true, [], false⟩ = .informacion := by decide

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
    c.autorizadoPor = some .leyOrganica ∧ c.autorizacionAnterior = true := by
  simp only [Reglas.puedeConsentir, Reglas.autorizado, Reglas.via, ht, ite_true,
    Bool.and_eq_true] at h
  simpa [vigente] using h.1

/-- Casos de consentimiento: la autorización simple no sirve para una cesión,
la ley orgánica sí sirve para un tratado político, la autorización posterior
no vale y un tratado sin supuestos no necesita ninguna. -/
theorem consentimiento_ejemplos :
    vigente.puedeConsentir ⟨⟨true, [.politico], false⟩, some .autorizacionCortes, true, false⟩
      = false ∧
    vigente.puedeConsentir ⟨⟨true, [.politico], false⟩, some .leyOrganica, true, false⟩
      = true ∧
    vigente.puedeConsentir ⟨⟨false, [.politico], false⟩, some .leyOrganica, true, false⟩
      = true ∧
    vigente.puedeConsentir ⟨⟨false, [.militar], false⟩, some .autorizacionCortes, false, false⟩
      = false ∧
    vigente.puedeConsentir ⟨⟨false, [.militar], false⟩, none, false, false⟩ = false ∧
    vigente.puedeConsentir ⟨⟨false, [], false⟩, none, false, false⟩ = true ∧
    vigente.puedeConsentir ⟨⟨false, [], true⟩, none, false, true⟩ = true := by decide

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

/-- Sin publicación oficial, el tratado válidamente celebrado no forma parte
del ordenamiento interno; sin celebración válida, tampoco con ella. -/
theorem publicacion_necesaria :
    vigente.formaParteDelOrdenamiento true true = true ∧
    vigente.formaParteDelOrdenamiento true false = false ∧
    vigente.formaParteDelOrdenamiento false true = false := by decide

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
      !r.puedeConsentir ⟨⟨false, [.politico], false⟩, some .autorizacionCortes, false, false⟩ &&
      r.puedeConsentir ⟨⟨false, [.politico], false⟩, some .autorizacionCortes, true, false⟩ },
  { nombre := "restantes_informados"
    descripcion := "De los tratados sin autorización se informa al Congreso y al Senado."
    articulos := [art 94 2]
    vale := fun r => r.via ⟨false, [], false⟩ == .informacion &&
      [Organo.congreso, .senado].all (r.aInformar ⟨false, [], false⟩).contains },
  { nombre := "tratado_bajo_la_constitucion"
    descripcion := "No se celebra un tratado contrario a la Constitución sin revisarla \
      antes."
    articulos := [art 95 1]
    vale := fun r => !r.puedeConsentir ⟨⟨false, [], true⟩, none, false, false⟩ &&
      r.puedeConsentir ⟨⟨false, [], true⟩, none, false, true⟩ },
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
    descripcion := "El tratado no publicado no forma parte del ordenamiento interno."
    articulos := [art 96 1]
    vale := fun r => !r.formaParteDelOrdenamiento true false &&
      r.formaParteDelOrdenamiento true true },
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
    ``Reglas.esGarante]⟩,
  ⟨art 94 1, .formalizado [``Reglas.exigeAutorizacion, ``Reglas.viaArt94,
    ``Reglas.autorizado]⟩,
  ⟨art 94 2, .formalizado [``Reglas.aInformar, ``Reglas.informacionCumplida]⟩,
  ⟨art 95 1, .formalizado [``Reglas.salvaConstitucion, ``Reglas.puedeConsentir]⟩,
  ⟨art 95 2, .formalizado [``Reglas.puedeRequerir, ``Reglas.organoDeclaracion]⟩,
  ⟨art 96 1, .formalizado [``Reglas.formaParteDelOrdenamiento, ``Reglas.alteracionValida]⟩,
  ⟨art 96 2, .formalizado [``Reglas.viaDenuncia]⟩
]

#guard coberturaCompleta (articulos 93 96) cobertura

end CE78.TituloIII.Tratados
