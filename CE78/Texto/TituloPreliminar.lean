-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Modelo

namespace CE78.Texto.TituloPreliminar

/-- Art. 1.1 [a1, BOE-A-1978-31229]

1. España se constituye en un Estado social y democrático de Derecho, que propugna como valores superiores de su ordenamiento jurídico la libertad, la justicia, la igualdad y el pluralismo político. -/
def a1_1 : Apartado := ⟨"1", "1.1", .declarativo "Valores y caracterización del Estado sin presupuesto institucional cuantificable."⟩

/-- Art. 1.2 [a1, BOE-A-1978-31229]

2. La soberanía nacional reside en el pueblo español, del que emanan los poderes del Estado. -/
def a1_2 : Apartado := ⟨"1", "1.2", .formalizado [``CE78.Derechos.Estado.soberania]⟩

/-- Art. 1.3 [a1, BOE-A-1978-31229]

3. La forma política del Estado español es la Monarquía parlamentaria. -/
def a1_3 : Apartado := ⟨"1", "1.3", .formalizado [``CE78.Derechos.Estado.monarquiaParlamentaria]⟩

/-- Art. 2 [a2, BOE-A-1978-31229]

La Constitución se fundamenta en la indisoluble unidad de la Nación española, patria común e indivisible de todos los españoles, y reconoce y garantiza el derecho a la autonomía de las nacionalidades y regiones que la integran y la solidaridad entre todas ellas. -/
def a2 : Apartado := ⟨"2", "2", .declarativo "Unidad, autonomía y solidaridad como principios. La organización territorial se concreta en el Título VIII."⟩

/-- Art. 3.1 [a3, BOE-A-1978-31229]

1. El castellano es la lengua española oficial del Estado. Todos los españoles tienen el deber de conocerla y el derecho a usarla. -/
def a3_1 : Apartado := ⟨"3", "3.1", .formalizado [``CE78.Derechos.Estado.lenguaOficial, ``CE78.Derechos.Estado.deberConocimiento, ``CE78.Derechos.Estado.derechoUso, ``CE78.Derechos.oficial]⟩

/-- Art. 3.2 [a3, BOE-A-1978-31229]

2. Las demás lenguas españolas serán también oficiales en las respectivas Comunidades Autónomas de acuerdo con sus Estatutos. -/
def a3_2 : Apartado := ⟨"3", "3.2", .formalizado [``CE78.Derechos.oficial]⟩

/-- Art. 3.3 [a3, BOE-A-1978-31229]

3. La riqueza de las distintas modalidades lingüísticas de España es un patrimonio cultural que será objeto de especial respeto y protección. -/
def a3_3 : Apartado := ⟨"3", "3.3", .declarativo "El respeto y la protección del patrimonio lingüístico son mandatos abiertos."⟩

/-- Art. 4.1 [a4, BOE-A-1978-31229]

1. La bandera de España está formada por tres franjas horizontales, roja, amarilla y roja, siendo la amarilla de doble anchura que cada una de las rojas. -/
def a4_1 : Apartado := ⟨"4", "4.1", .formalizado [``CE78.Derechos.Estado.banderaHorizontal]⟩

/-- Art. 4.2 [a4, BOE-A-1978-31229]

2. Los Estatutos podrán reconocer banderas y enseñas propias de las Comunidades Autónomas. Estas se utilizarán junto a la bandera de España en sus edificios públicos y en sus actos oficiales. -/
def a4_2 : Apartado := ⟨"4", "4.2", .formalizado [``CE78.Derechos.exigeAmbasBanderas]⟩

/-- Art. 5 [a5, BOE-A-1978-31229]

La capital del Estado es la villa de Madrid. -/
def a5 : Apartado := ⟨"5", "5", .formalizado [``CE78.Derechos.Estado.capital]⟩

/-- Art. 6 [a6, BOE-A-1978-31229]

Los partidos políticos expresan el pluralismo político, concurren a la formación y manifestación de la voluntad popular y son instrumento fundamental para la participación política. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos. -/
def a6 : Apartado := ⟨"6", "6", .formalizado [``CE78.Derechos.cumpleDemocracia]⟩

/-- Art. 7 [a7, BOE-A-1978-31229]

Los sindicatos de trabajadores y las asociaciones empresariales contribuyen a la defensa y promoción de los intereses económicos y sociales que les son propios. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos. -/
def a7 : Apartado := ⟨"7", "7", .formalizado [``CE78.Derechos.cumpleDemocracia]⟩

/-- Art. 8.1 [a8, BOE-A-1978-31229]

1. Las Fuerzas Armadas, constituidas por el Ejército de Tierra, la Armada y el Ejército del Aire, tienen como misión garantizar la soberanía e independencia de España, defender su integridad territorial y el ordenamiento constitucional. -/
def a8_1 : Apartado := ⟨"8", "8.1", .formalizado [``CE78.Derechos.Estado.fuerzasArmadas]⟩

/-- Art. 8.2 [a8, BOE-A-1978-31229]

2. Una ley orgánica regulará las bases de la organización militar conforme a los principios de la presente Constitución. -/
def a8_2 : Apartado := ⟨"8", "8.2", .formalizado [``CE78.Derechos.Estado.basesMilitaresOrganicas]⟩

/-- Art. 9.1 [a9, BOE-A-1978-31229]

1. Los ciudadanos y los poderes públicos están sujetos a la Constitución y al resto del ordenamiento jurídico. -/
def a9_1 : Apartado := ⟨"9", "9.1", .declarativo "Sujeción general al ordenamiento sin procedimiento específico."⟩

/-- Art. 9.2 [a9, BOE-A-1978-31229]

2. Corresponde a los poderes públicos promover las condiciones para que la libertad y la igualdad del individuo y de los grupos en que se integra sean reales y efectivas; remover los obstáculos que impidan o dificulten su plenitud y facilitar la participación de todos los ciudadanos en la vida política, económica, cultural y social. -/
def a9_2 : Apartado := ⟨"9", "9.2", .declarativo "Mandato de promoción de la igualdad, libertad y participación."⟩

/-- Art. 9.3 [a9, BOE-A-1978-31229]

3. La Constitución garantiza el principio de legalidad, la jerarquía normativa, la publicidad de las normas, la irretroactividad de las disposiciones sancionadoras no favorables o restrictivas de derechos individuales, la seguridad jurídica, la responsabilidad y la interdicción de la arbitrariedad de los poderes públicos. -/
def a9_3 : Apartado := ⟨"9", "9.3", .formalizado [``CE78.Derechos.prohibeRetroactividad]⟩

def apartados : List Apartado :=
  [a1_1, a1_2, a1_3, a2, a3_1, a3_2, a3_3, a4_1, a4_2,
   a5, a6, a7, a8_1, a8_2, a9_1, a9_2, a9_3]

end CE78.Texto.TituloPreliminar
