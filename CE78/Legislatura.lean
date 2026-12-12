import CE78.Modelo

/-!
# Datos de una legislatura

La Constitución no fija el número exacto de Diputados ni la población de las
Comunidades Autónomas. `Legislatura` separa esos hechos de las reglas del
texto y comprueba la composición antes de evaluar una votación.
-/

namespace CE78

/-- Composición de las Cámaras y datos territoriales que la determinan.
`provinciasNoInsulares` excluye las provincias donde el art. 69.3 sustituye
la circunscripción provincial por la insular. -/
structure Legislatura where
  composicion : ComposicionCamaras
  provinciasNoInsulares : Nat
  poblacionesAutonomias : List Nat
  deriving Repr, DecidableEq

namespace Legislatura

/-- Toma del texto vigente los límites y el quórum de una composición, sin
duplicarlos en la situación. -/
def conReglas (c : Constitucion) (l : Legislatura) : ComposicionCamaras :=
  { l.composicion with
    diputadosMinimo := c.cortes.diputadosMinimo
    diputadosMaximo := c.cortes.diputadosMaximo
    senadoresMinimo := c.cortes.senadoMinimo
    diputacionMinima := c.cortes.diputacionPermanenteMinimo
    quorumNumerador := c.cortes.quorum.numerador
    quorumDenominador := c.cortes.quorum.denominador
    quorumEstricto := c.cortes.quorum.estricto }

/-- Arts. 68.1 y 69: Congreso dentro del intervalo vigente y Senado igual al
resultado de las reglas vigentes para las circunscripciones y poblaciones. -/
def valida (c : Constitucion) (l : Legislatura) : Bool :=
  (conReglas c l).legal &&
    l.composicion.senadores ==
      c.cortes.senadoTotal l.provinciasNoInsulares l.poblacionesAutonomias

/-- Arts. 68, 69 y 79: votación válida de una Cámara de esta legislatura. -/
def votacionValida (c : Constitucion) (l : Legislatura)
    (camara : Camara) (v : Votacion) : Bool :=
  l.valida c && (conReglas c l).votacionValida camara v

/-- Ejemplo sin Comunidades Autónomas: las circunscripciones del Senado dan 209
miembros bajo el texto de 2026 y 47 provincias no insulares. -/
def ejemplo : Legislatura :=
  { composicion := { diputados := 350, senadores := 209 }
    provinciasNoInsulares := 47, poblacionesAutonomias := [] }

/-- El ejemplo admite 176 votos coherentes de un Congreso de 350, no de tres. -/
example : ejemplo.votacionValida vigente .congreso
    { miembros := 350, presentes := 350, aFavor := 176, enContra := 174 } = true := by decide

/-- Tres Diputados no constituyen una composición legal para una votación
orgánica, aunque dos superen la mayoría absoluta dentro de ese recuento. -/
example : (Legislatura.ejemplo.composicion.votacionValida .congreso
    { miembros := 3, aFavor := 2 } = false) ∧
    ({ ejemplo with composicion := { diputados := 3, senadores := 209 } }.valida vigente = false) := by decide

end Legislatura
end CE78
