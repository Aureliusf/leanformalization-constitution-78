/-!
# Tipos compartidos

Tipos auxiliares para la formalización. Las reglas constitucionales viven en
los módulos de cada Título y se reúnen como datos en `CE78.Modelo`.
-/

namespace CE78

/-- Estado de cobertura de un apartado del texto consolidado. -/
inductive EstadoCobertura where
  | formalizado
  | declarativo
  | pendiente
  deriving Repr, DecidableEq

/-- Entrada del inventario de cobertura. `precepto` y `apartado` conservan los
identificadores del BOE; el texto literal se documenta en el módulo generado. -/
structure EntradaCobertura where
  precepto : String
  apartado : String
  estado : EstadoCobertura
  modulo : String
  deriving Repr, DecidableEq

/-- Votación en una Cámara. Los valores por defecto describen una votación con
todos los miembros presentes y sin abstenciones, útil para mayorías fijas.

INTERPRETACIÓN: las mayorías cualificadas se cuentan sobre los miembros de
derecho de la Cámara, no sobre los presentes ni los votos emitidos (arts.
79.2, 81.2, 99.3, 113.1, 116.4 y 167-168). -/
structure Votacion where
  miembros : Nat
  aFavor : Nat
  presentes : Nat := miembros
  enContra : Nat := presentes - aFavor
  deriving Repr

namespace Votacion

/-- Arts. 79.1 y 79.2: coherencia del recuento. El quórum se calcula con los
datos de la legislatura para que una enmienda del art. 79.1 pueda cambiarlo. -/
abbrev valida (v : Votacion) : Prop :=
  v.presentes ≤ v.miembros ∧ v.aFavor + v.enContra ≤ v.presentes

/-- Art. 79.2, mayoría de los miembros presentes. -/
abbrev mayoriaPresentes (v : Votacion) : Prop := 2 * v.aFavor > v.presentes

/-- Mayoría simple: más votos favorables que contrarios (arts. 90.2, 99.3 y
112). Las abstenciones no se computan como votos contrarios. -/
abbrev mayoriaSimple (v : Votacion) : Prop := v.aFavor > v.enContra

/-- Mayoría absoluta: más de la mitad de los miembros de derecho. -/
abbrev mayoriaAbsoluta (v : Votacion) : Prop := 2 * v.aFavor > v.miembros

/-- Mayoría de tres quintos de los miembros (art. 167.1). -/
abbrev tresQuintos (v : Votacion) : Prop := 5 * v.aFavor ≥ 3 * v.miembros

/-- Mayoría de dos tercios de los miembros (arts. 167.2 y 168). -/
abbrev dosTercios (v : Votacion) : Prop := 3 * v.aFavor ≥ 2 * v.miembros

/-- Fracción mínima de miembros, redondeada hacia arriba. Se usa para cuartas
y décimas partes en los arts. 87, 102.2, 113.2, 159.1 y 167.3. -/
abbrev alMenosFraccion (v : Votacion) (numerador denominador : Nat) : Prop :=
  denominador * v.aFavor ≥ numerador * v.miembros

theorem tresQuintos_of_dosTercios {v : Votacion} (h : v.dosTercios) : v.tresQuintos := by
  omega

theorem mayoriaAbsoluta_of_tresQuintos {v : Votacion} (hm : v.miembros > 0)
    (h : v.tresQuintos) : v.mayoriaAbsoluta := by
  omega

end Votacion

/-- Composición efectiva de las dos Cámaras en una legislatura. Los rangos
constitucionales se comprueban contra `ReglasCortes`, no se duplican aquí. -/
structure ComposicionCamaras where
  diputados : Nat
  senadores : Nat
  diputadosMinimo : Nat := 300
  diputadosMaximo : Nat := 400
  senadoresMinimo : Nat := 21
  diputacion : Nat := 21
  diputacionMinima : Nat := 21
  quorumNumerador : Nat := 1
  quorumDenominador : Nat := 2
  quorumEstricto : Bool := true
  deriving Repr, DecidableEq

/-- Cámara de las Cortes Generales (art. 66). -/
inductive Camara where
  | congreso
  | senado
  deriving Repr, DecidableEq

/-- Miembros de derecho de la Cámara seleccionada en una legislatura. -/
def ComposicionCamaras.miembros (c : ComposicionCamaras) : Camara → Nat
  | .congreso => c.diputados
  | .senado => c.senadores

/-- Arts. 68.1, 69.3-4 y 78.1: tamaños legalmente posibles de las tres
formaciones parlamentarias usadas por los procedimientos. -/
def ComposicionCamaras.legal (c : ComposicionCamaras) : Bool :=
  c.diputadosMinimo ≤ c.diputados && c.diputados ≤ c.diputadosMaximo &&
    c.senadoresMinimo ≤ c.senadores && c.diputacionMinima ≤ c.diputacion &&
    0 < c.quorumDenominador

/-- Art. 79.1: quórum sobre la composición legal de una Cámara. -/
def ComposicionCamaras.tieneQuorum (c : ComposicionCamaras) (v : Votacion) : Bool :=
  if c.quorumEstricto then c.quorumDenominador * v.presentes > c.quorumNumerador * v.miembros
  else c.quorumDenominador * v.presentes ≥ c.quorumNumerador * v.miembros

/-- Arts. 68, 69 y 79: el recuento es coherente, pertenece a una Cámara legal y
tiene el quórum configurable. -/
def ComposicionCamaras.votacionValida (c : ComposicionCamaras)
    (camara : Camara) (v : Votacion) : Bool :=
  c.legal && v.miembros == c.miembros camara && decide v.valida && c.tieneQuorum v

/-- Arts. 78.1 y 116.5: votación de la Diputación Permanente, contada sobre
sus propios miembros y con el quórum de la legislatura. -/
def ComposicionCamaras.votacionDiputacionValida (c : ComposicionCamaras)
    (v : Votacion) : Bool :=
  c.legal && v.miembros == c.diputacion && decide v.valida && c.tieneQuorum v

/-- Tipo de ley según la mayoría final exigida en el Congreso (art. 81). -/
inductive TipoLey where
  | ordinaria
  | organica
  deriving Repr, DecidableEq

/-- Estado territorial excepcional del art. 116.1. -/
inductive EstadoExcepcional where
  | alarma
  | excepcion
  | sitio
  deriving Repr, DecidableEq

end CE78
