import CE78.Preliminar
import CE78.TituloI
import CE78.TituloII
import CE78.TituloIII.Camaras
import CE78.TituloIII.Leyes
import CE78.TituloIII.Tratados
import CE78.TituloIV
import CE78.TituloV
import CE78.TituloVI
import CE78.TituloVII
import CE78.TituloVIII.Organizacion
import CE78.TituloVIII.Competencias
import CE78.TituloIX
import CE78.TituloX
import CE78.Disposiciones

/-!
# La Constitución como dato

`Constitucion` reúne las `Reglas` de todos los módulos; `vigente` es el texto
en vigor. Una enmienda es una función `Constitucion → Constitucion`.
-/

namespace CE78

/-- Todas las reglas formalizadas, un campo por módulo. -/
structure Constitucion where
  /-- Título preliminar, arts. 1-9. -/
  preliminar : Preliminar.Reglas
  /-- Título I, arts. 10-55. -/
  tituloI : TituloI.Reglas
  /-- Título II, arts. 56-65. -/
  tituloII : TituloII.Reglas
  /-- Título III, Capítulo primero, arts. 66-80. -/
  camaras : TituloIII.Camaras.Reglas
  /-- Título III, Capítulo segundo, arts. 81-92. -/
  leyes : TituloIII.Leyes.Reglas
  /-- Título III, Capítulo tercero, arts. 93-96. -/
  tratados : TituloIII.Tratados.Reglas
  /-- Título IV, arts. 97-107. -/
  tituloIV : TituloIV.Reglas
  /-- Título V, arts. 108-116. -/
  tituloV : TituloV.Reglas
  /-- Título VI, arts. 117-127. -/
  tituloVI : TituloVI.Reglas
  /-- Título VII, arts. 128-136. -/
  tituloVII : TituloVII.Reglas
  /-- Título VIII, arts. 137-147. -/
  organizacion : TituloVIII.Organizacion.Reglas
  /-- Título VIII, arts. 148-158. -/
  competencias : TituloVIII.Competencias.Reglas
  /-- Título IX, arts. 159-165. -/
  tituloIX : TituloIX.Reglas
  /-- Título X, arts. 166-169. -/
  tituloX : TituloX.Reglas
  /-- Preámbulo y disposiciones adicionales, transitorias, derogatoria y final. -/
  disposiciones : Disposiciones.Reglas

/-- El texto en vigor. -/
def vigente : Constitucion where
  preliminar := Preliminar.vigente
  tituloI := TituloI.vigente
  tituloII := TituloII.vigente
  camaras := TituloIII.Camaras.vigente
  leyes := TituloIII.Leyes.vigente
  tratados := TituloIII.Tratados.vigente
  tituloIV := TituloIV.vigente
  tituloV := TituloV.vigente
  tituloVI := TituloVI.vigente
  tituloVII := TituloVII.vigente
  organizacion := TituloVIII.Organizacion.vigente
  competencias := TituloVIII.Competencias.vigente
  tituloIX := TituloIX.vigente
  tituloX := TituloX.vigente
  disposiciones := Disposiciones.vigente

/-! ## Cobertura -/

/-- El estado de todos los apartados del texto vigente. -/
def cobertura : List Cobertura :=
  Disposiciones.cobertura ++ Preliminar.cobertura ++ TituloI.cobertura ++
  TituloII.cobertura ++ TituloIII.Camaras.cobertura ++ TituloIII.Leyes.cobertura ++
  TituloIII.Tratados.cobertura ++ TituloIV.cobertura ++ TituloV.cobertura ++
  TituloVI.cobertura ++ TituloVII.cobertura ++ TituloVIII.Organizacion.cobertura ++
  TituloVIII.Competencias.cobertura ++ TituloIX.cobertura ++ TituloX.cobertura

-- Objetivo de cobertura de SCOPE.md: todo apartado del texto vigente está
-- formalizado o marcado declarativo, sin repeticiones ni entradas ajenas.
#guard coberturaCompleta (fun _ => true) cobertura

/-! ## Invariantes de cada Título -/

/-- Lleva los invariantes de un módulo a la Constitución entera, con el
módulo como prefijo del nombre. -/
def deTitulo {α : Type} (pre : String) (f : Constitucion → α)
    (l : List (Invariante α)) : List (Invariante Constitucion) :=
  l.map fun i => { i.levanta f with nombre := pre ++ "." ++ i.nombre }

theorem deTitulo_all {α : Type} (pre : String) (f : Constitucion → α)
    (l : List (Invariante α)) (c : Constitucion) :
    (deTitulo pre f l).all (·.vale c) = l.all (·.vale (f c)) := by
  simp [deTitulo, List.all_map, Invariante.levanta, Function.comp_def]

/-- Los invariantes de todos los módulos. -/
def invariantesDeTitulos : List (Invariante Constitucion) :=
  deTitulo "preliminar" (·.preliminar) Preliminar.invariantes ++
  deTitulo "tituloI" (·.tituloI) TituloI.invariantes ++
  deTitulo "tituloII" (·.tituloII) TituloII.invariantes ++
  deTitulo "camaras" (·.camaras) TituloIII.Camaras.invariantes ++
  deTitulo "leyes" (·.leyes) TituloIII.Leyes.invariantes ++
  deTitulo "tratados" (·.tratados) TituloIII.Tratados.invariantes ++
  deTitulo "tituloIV" (·.tituloIV) TituloIV.invariantes ++
  deTitulo "tituloV" (·.tituloV) TituloV.invariantes ++
  deTitulo "tituloVI" (·.tituloVI) TituloVI.invariantes ++
  deTitulo "tituloVII" (·.tituloVII) TituloVII.invariantes ++
  deTitulo "organizacion" (·.organizacion) TituloVIII.Organizacion.invariantes ++
  deTitulo "competencias" (·.competencias) TituloVIII.Competencias.invariantes ++
  deTitulo "tituloIX" (·.tituloIX) TituloIX.invariantes ++
  deTitulo "tituloX" (·.tituloX) TituloX.invariantes ++
  deTitulo "disposiciones" (·.disposiciones) Disposiciones.invariantes

/-- El texto vigente cumple los invariantes de todos los Títulos. -/
theorem invariantesDeTitulos_vigente :
    invariantesDeTitulos.all (·.vale vigente) = true := by
  simp only [invariantesDeTitulos, List.all_append, deTitulo_all, Bool.and_eq_true]
  refine ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩
  · exact Preliminar.invariantes_vigente
  · exact TituloI.invariantes_vigente
  · exact TituloII.invariantes_vigente
  · exact TituloIII.Camaras.invariantes_vigente
  · exact TituloIII.Leyes.invariantes_vigente
  · exact TituloIII.Tratados.invariantes_vigente
  · exact TituloIV.invariantes_vigente
  · exact TituloV.invariantes_vigente
  · exact TituloVI.invariantes_vigente
  · exact TituloVII.invariantes_vigente
  · exact TituloVIII.Organizacion.invariantes_vigente
  · exact TituloVIII.Competencias.invariantes_vigente
  · exact TituloIX.invariantes_vigente
  · exact TituloX.invariantes_vigente
  · exact Disposiciones.invariantes_vigente

end CE78
