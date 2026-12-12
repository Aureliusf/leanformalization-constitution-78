import CE78.Constitucion
import CE78.Texto

/-!
# Título preliminar (arts. 1 a 9)

Se registran las instituciones y los principios que enumera el texto y se
comprueban las reglas de oficialidad, composición y uso de las banderas.
-/

namespace CE78.Reglas.Preliminar

open CE78 CE78.Texto

/-- Art. 1.3. Forma política del Estado español. -/
def formaPolitica : String := "Monarquía parlamentaria"

/-- Art. 2. Fundamento y garantías de la organización territorial. -/
inductive PrincipioTerritorial where
  | unidadIndisoluble
  | autonomiaDeNacionalidadesYRegiones
  | solidaridad
  deriving Repr, DecidableEq

/-- Art. 3.1. Lengua oficial del Estado que todos los españoles tienen el
deber de conocer y el derecho a usar. -/
def lenguaOficialEstado : String := "castellano"

/-- Arts. 3.1 y 3.2. Oficialidad de una lengua española en una comunidad.

INTERPRETACIÓN: la lista de las demás lenguas oficiales se toma del Estatuto
de la comunidad consultada. El reconocimiento en otra comunidad no basta. -/
def oficialEnComunidad (lengua : String) (oficialesDelEstatuto : List String) : Bool :=
  lengua == lenguaOficialEstado || oficialesDelEstatuto.contains lengua

/-- Art. 3.1. La oficialidad del castellano no depende del Estatuto. -/
theorem castellanoSiempreOficial (lenguas : List String) :
    oficialEnComunidad "castellano" lenguas = true := by
  simp [oficialEnComunidad, lenguaOficialEstado]

/-- Art. 3.2. Para las demás lenguas españolas rige el Estatuto respectivo. -/
theorem oficialidadEstatutaria {lengua : String} (h : lengua ≠ lenguaOficialEstado)
    (lenguas : List String) :
    oficialEnComunidad lengua lenguas = true ↔ lengua ∈ lenguas := by
  simp [oficialEnComunidad, h]

/-- Art. 4.1. Colores de las franjas de la bandera de España. -/
inductive Color where
  | rojo
  | amarillo
  deriving Repr, DecidableEq

/-- Art. 4.1. Franjas en orden, con sus anchuras en una misma unidad.

INTERPRETACIÓN: una franja debe tener anchura positiva. Se excluye la terna
de anchuras nulas aunque satisfaga las dos igualdades aritméticas. -/
def banderaValida (horizontales : Bool) : List (Color × Nat) → Prop
  | [(.rojo, superior), (.amarillo, central), (.rojo, inferior)] =>
    horizontales = true ∧ 0 < superior ∧ central = 2 * superior ∧ central = 2 * inferior
  | _ => False

instance (h : Bool) (franjas : List (Color × Nat)) : Decidable (banderaValida h franjas) := by
  unfold banderaValida
  split <;> infer_instance

/-- Art. 4.1. Toda escala positiva de la proporción constitucional es válida. -/
theorem banderaAEscala {n : Nat} (h : 0 < n) :
    banderaValida true [(.rojo, n), (.amarillo, 2 * n), (.rojo, n)] :=
  ⟨rfl, h, rfl, rfl⟩

/-- Art. 4.1. La doble anchura de la amarilla obliga a que las rojas sean iguales. -/
theorem rojasIguales {a b c : Nat}
    (h : banderaValida true [(.rojo, a), (.amarillo, b), (.rojo, c)]) : a = c := by
  simp [banderaValida] at h
  omega

/-- Art. 4.2. Uso conjunto exigido para la enseña propia de una comunidad.

INTERPRETACIÓN: la obligación se activa en cualquiera de los dos supuestos,
sin exigir que el acto oficial se celebre en un edificio público. -/
def exigeUsoConjunto (reconocidaPorEstatuto edificioPublico actoOficial : Bool) : Bool :=
  reconocidaPorEstatuto && (edificioPublico || actoOficial)

/-- Art. 5. Capital del Estado. -/
def capital : String := "Madrid"

/-- Art. 5. La capital es Madrid. -/
theorem capitalMadrid : capital = "Madrid" := by decide

/-- Arts. 6 y 7. Organizaciones cuya estructura interna y funcionamiento
deben ser democráticos y cuya creación y actividad son libres dentro del
respeto a la Constitución y a la ley. -/
inductive OrganizacionDemocratica where
  | partidoPolitico
  | sindicatoDeTrabajadores
  | asociacionEmpresarial
  deriving Repr, DecidableEq

/-- Art. 8.1. Componentes de las Fuerzas Armadas. -/
inductive RamaFuerzasArmadas where
  | ejercitoDeTierra
  | armada
  | ejercitoDelAire
  deriving Repr, DecidableEq

/-- Art. 9.3. Principios garantizados por la Constitución. -/
inductive PrincipioJuridico where
  | legalidad
  | jerarquiaNormativa
  | publicidadDeLasNormas
  /-- Art. 9.3. Disposiciones sancionadoras no favorables o restrictivas de derechos individuales. -/
  | irretroactividad
  | seguridadJuridica
  | responsabilidad
  | interdiccionDeLaArbitrariedadDeLosPoderesPublicos
  deriving Repr, DecidableEq

/-- Art. 9.3. Ámbito de la garantía de irretroactividad.

INTERPRETACIÓN: la restricción de derechos individuales basta por sí sola,
sin que la disposición deba ser también sancionadora. -/
def exigeIrretroactividad (sancionadoraNoFavorable restrictivaDeDerechosIndividuales : Bool) : Bool :=
  sancionadoraNoFavorable || restrictivaDeDerechosIndividuales

/-- Arts. 1 a 9. Estado de cada apartado del título preliminar. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloPreliminar.a1_1.declarativo "valores superiores del Estado social y democrático de Derecho"
  , TituloPreliminar.a1_2.declarativo "fundamento de los poderes del Estado en la soberanía popular"
  , TituloPreliminar.a1_3.formalizado "CE78.Reglas.Preliminar.formaPolitica"
  , TituloPreliminar.a2.formalizado "CE78.Reglas.Preliminar.PrincipioTerritorial"
  , TituloPreliminar.a3_1.formalizado "CE78.Reglas.Preliminar.lenguaOficialEstado"
  , TituloPreliminar.a3_2.formalizado "CE78.Reglas.Preliminar.oficialEnComunidad"
  , TituloPreliminar.a3_3.declarativo "mandato abierto de respeto y protección del patrimonio lingüístico"
  , TituloPreliminar.a4_1.formalizado "CE78.Reglas.Preliminar.banderaValida"
  , TituloPreliminar.a4_2.formalizado "CE78.Reglas.Preliminar.exigeUsoConjunto"
  , TituloPreliminar.a5.formalizado "CE78.Reglas.Preliminar.capital"
  , TituloPreliminar.a6.formalizado "CE78.Reglas.Preliminar.OrganizacionDemocratica"
  , TituloPreliminar.a7.formalizado "CE78.Reglas.Preliminar.OrganizacionDemocratica"
  , TituloPreliminar.a8_1.formalizado "CE78.Reglas.Preliminar.RamaFuerzasArmadas"
  , TituloPreliminar.a8_2.declarativo "remisión a la ley orgánica de organización militar"
  , TituloPreliminar.a9_1.declarativo "principio general de sujeción al ordenamiento jurídico"
  , TituloPreliminar.a9_2.declarativo "mandato abierto de promoción de libertad, igualdad y participación"
  , TituloPreliminar.a9_3.formalizado "CE78.Reglas.Preliminar.PrincipioJuridico" ]

end CE78.Reglas.Preliminar
