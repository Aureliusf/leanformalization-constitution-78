import CE78.Instituciones
import CE78.Derechos
import CE78.Cortes
import CE78.Gobierno
import CE78.Control
import CE78.Territorio
import CE78.Disposiciones
import CE78.Reforma

/-!
# Constitución como dato

`Constitucion` reúne todas las reglas. Los procedimientos reciben este valor o
uno de sus componentes, por lo que una `Enmienda` no deja parámetros ocultos en
funciones globales.
-/

namespace CE78

/-- Texto constitucional ejecutable, dividido por materias para evitar ciclos
de importación entre los módulos de cada Título. -/
structure Constitucion where
  preliminar : ReglasPreliminar
  derechos : ReglasDerechos
  corona : ReglasCorona
  cortes : ReglasCortes
  gobierno : ReglasGobierno
  judicatura : ReglasJudicatura
  economia : ReglasEconomia
  territorio : ReglasTerritorio
  tribunalConstitucional : ReglasTribunalConstitucional
  reforma : ReglasReforma
  disposiciones : ReglasDisposiciones

/-- Constitución española de 1978 en la redacción consolidada del BOE. -/
def vigente : Constitucion where
  preliminar := vigentePreliminar
  derechos := vigenteDerechos
  corona := vigenteCorona
  cortes := vigenteCortes
  gobierno := vigenteGobierno
  judicatura := vigenteJudicatura
  economia := vigenteEconomia
  territorio := vigenteTerritorio
  tribunalConstitucional := vigenteTribunalConstitucional
  reforma := vigenteReforma
  disposiciones := vigenteDisposiciones

/-- Propiedad booleana que puede comprobarse antes y después de una reforma. -/
structure Invariante where
  nombre : String
  evaluar : Constitucion → Bool

/-- Campo o grupo de campos registrado para detectar efectos no declarados por
la enmienda. `fuentes` contiene identificadores de bloque del BOE. -/
structure Campo where
  nombre : String
  fuentes : List String
  igual : Constitucion → Constitucion → Bool
  reflexiva : ∀ c, igual c c = true

/-- Edición nominal de la Constitución. `aplicar` calcula el texto posterior;
`alcance` declara los preceptos que la propuesta toca. -/
structure Enmienda where
  nombre : String
  alcance : Reforma.Alcance
  aplicar : Constitucion → Constitucion

end CE78
