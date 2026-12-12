import CE78.Texto.Basico

/-!
# Título preliminar

Catálogo literal generado por `scripts/generar.py` a partir de
`source/BOE-A-1978-31229.xml`. No editar a mano.
-/

namespace CE78.Texto.TituloPreliminar

open CE78.Texto


/-! ## Artículo 1 -/

/-- `1.1` -/
def a1_1 : Apartado :=
  { id := 1, ref := "1.1",
    texto := "1. España se constituye en un Estado social y democrático de Derecho, que propugna como valores superiores de su ordenamiento jurídico la libertad, la justicia, la igualdad y el pluralismo político." }

/-- `1.2` -/
def a1_2 : Apartado :=
  { id := 2, ref := "1.2",
    texto := "2. La soberanía nacional reside en el pueblo español, del que emanan los poderes del Estado." }

/-- `1.3` -/
def a1_3 : Apartado :=
  { id := 3, ref := "1.3",
    texto := "3. La forma política del Estado español es la Monarquía parlamentaria." }

/-! ## Artículo 2 -/

/-- `2` -/
def a2 : Apartado :=
  { id := 4, ref := "2",
    texto := "La Constitución se fundamenta en la indisoluble unidad de la Nación española, patria común e indivisible de todos los españoles, y reconoce y garantiza el derecho a la autonomía de las nacionalidades y regiones que la integran y la solidaridad entre todas ellas." }

/-! ## Artículo 3 -/

/-- `3.1` -/
def a3_1 : Apartado :=
  { id := 5, ref := "3.1",
    texto := "1. El castellano es la lengua española oficial del Estado. Todos los españoles tienen el deber de conocerla y el derecho a usarla." }

/-- `3.2` -/
def a3_2 : Apartado :=
  { id := 6, ref := "3.2",
    texto := "2. Las demás lenguas españolas serán también oficiales en las respectivas Comunidades Autónomas de acuerdo con sus Estatutos." }

/-- `3.3` -/
def a3_3 : Apartado :=
  { id := 7, ref := "3.3",
    texto := "3. La riqueza de las distintas modalidades lingüísticas de España es un patrimonio cultural que será objeto de especial respeto y protección." }

/-! ## Artículo 4 -/

/-- `4.1` -/
def a4_1 : Apartado :=
  { id := 8, ref := "4.1",
    texto := "1. La bandera de España está formada por tres franjas horizontales, roja, amarilla y roja, siendo la amarilla de doble anchura que cada una de las rojas." }

/-- `4.2` -/
def a4_2 : Apartado :=
  { id := 9, ref := "4.2",
    texto := "2. Los Estatutos podrán reconocer banderas y enseñas propias de las Comunidades Autónomas. Estas se utilizarán junto a la bandera de España en sus edificios públicos y en sus actos oficiales." }

/-! ## Artículo 5 -/

/-- `5` -/
def a5 : Apartado :=
  { id := 10, ref := "5",
    texto := "La capital del Estado es la villa de Madrid." }

/-! ## Artículo 6 -/

/-- `6` -/
def a6 : Apartado :=
  { id := 11, ref := "6",
    texto := "Los partidos políticos expresan el pluralismo político, concurren a la formación y manifestación de la voluntad popular y son instrumento fundamental para la participación política. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos." }

/-! ## Artículo 7 -/

/-- `7` -/
def a7 : Apartado :=
  { id := 12, ref := "7",
    texto := "Los sindicatos de trabajadores y las asociaciones empresariales contribuyen a la defensa y promoción de los intereses económicos y sociales que les son propios. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos." }

/-! ## Artículo 8 -/

/-- `8.1` -/
def a8_1 : Apartado :=
  { id := 13, ref := "8.1",
    texto := "1. Las Fuerzas Armadas, constituidas por el Ejército de Tierra, la Armada y el Ejército del Aire, tienen como misión garantizar la soberanía e independencia de España, defender su integridad territorial y el ordenamiento constitucional." }

/-- `8.2` -/
def a8_2 : Apartado :=
  { id := 14, ref := "8.2",
    texto := "2. Una ley orgánica regulará las bases de la organización militar conforme a los principios de la presente Constitución." }

/-! ## Artículo 9 -/

/-- `9.1` -/
def a9_1 : Apartado :=
  { id := 15, ref := "9.1",
    texto := "1. Los ciudadanos y los poderes públicos están sujetos a la Constitución y al resto del ordenamiento jurídico." }

/-- `9.2` -/
def a9_2 : Apartado :=
  { id := 16, ref := "9.2",
    texto := "2. Corresponde a los poderes públicos promover las condiciones para que la libertad y la igualdad del individuo y de los grupos en que se integra sean reales y efectivas; remover los obstáculos que impidan o dificulten su plenitud y facilitar la participación de todos los ciudadanos en la vida política, económica, cultural y social." }

/-- `9.3` -/
def a9_3 : Apartado :=
  { id := 17, ref := "9.3",
    texto := "3. La Constitución garantiza el principio de legalidad, la jerarquía normativa, la publicidad de las normas, la irretroactividad de las disposiciones sancionadoras no favorables o restrictivas de derechos individuales, la seguridad jurídica, la responsabilidad y la interdicción de la arbitrariedad de los poderes públicos." }

/-- Todos los apartados de este módulo. -/
def apartados : List Apartado := [
  a1_1, a1_2, a1_3, a2, a3_1, a3_2, a3_3, a4_1, a4_2, a5, a6, a7, a8_1, a8_2, a9_1, a9_2, a9_3
]

end CE78.Texto.TituloPreliminar
