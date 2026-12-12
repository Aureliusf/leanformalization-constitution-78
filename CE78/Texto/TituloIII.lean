-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Modelo

namespace CE78.Texto.TituloIII

/-- Art. 66.1 [a66, BOE-A-1978-31229]

1. Las Cortes Generales representan al pueblo español y están formadas por el Congreso de los Diputados y el Senado. -/
def a66_1 : Apartado := ⟨"66", "66.1", .formalizado [``CE78.Cortes.Camara, ``CE78.Cortes.titular]⟩

/-- Art. 66.2 [a66, BOE-A-1978-31229]

2. Las Cortes Generales ejercen la potestad legislativa del Estado, aprueban sus Presupuestos, controlan la acción del Gobierno y tienen las demás competencias que les atribuya la Constitución. -/
def a66_2 : Apartado := ⟨"66", "66.2", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 66.3 [a66, BOE-A-1978-31229]

3. Las Cortes Generales son inviolables. -/
def a66_3 : Apartado := ⟨"66", "66.3", .formalizado [``CE78.Cortes.Reglas.inviolabilidadCortes]⟩

/-- Art. 67.1 [a67, BOE-A-1978-31229]

1. Nadie podrá ser miembro de las dos Cámaras simultáneamente, ni acumular el acta de una Asamblea de Comunidad Autónoma con la de Diputado al Congreso. -/
def a67_1 : Apartado := ⟨"67", "67.1", .formalizado [``CE78.Cortes.mandatoValido]⟩

/-- Art. 67.2 [a67, BOE-A-1978-31229]

2. Los miembros de las Cortes Generales no estarán ligados por mandato imperativo. -/
def a67_2 : Apartado := ⟨"67", "67.2", .formalizado [``CE78.Cortes.mandatoValido]⟩

/-- Art. 67.3 [a67, BOE-A-1978-31229]

3. Las reuniones de Parlamentarios que se celebren sin convocatoria reglamentaria no vincularán a las Cámaras, y no podrán ejercer sus funciones ni ostentar sus privilegios. -/
def a67_3 : Apartado := ⟨"67", "67.3", .formalizado [``CE78.Cortes.quorum, ``CE78.Cortes.Garantias.reunion]⟩

/-- Art. 68.1 [a68, BOE-A-1978-31229]

1. El Congreso se compone de un mínimo de 300 y un máximo de 400 Diputados, elegidos por sufragio universal, libre, igual, directo y secreto, en los términos que establezca la ley. -/
def a68_1 : Apartado := ⟨"68", "68.1", .formalizado [``CE78.Cortes.congresoValido, ``CE78.Cortes.sufragio]⟩

/-- Art. 68.2 [a68, BOE-A-1978-31229]

2. La circunscripción electoral es la provincia. Las poblaciones de Ceuta y Melilla estarán representadas cada una de ellas por un Diputado. La ley distribuirá el número total de Diputados, asignando una representación mínima inicial a cada circunscripción y distribuyendo los demás en proporción a la población. -/
def a68_2 : Apartado := ⟨"68", "68.2", .formalizado [``CE78.Cortes.repartoCongreso]⟩

/-- Art. 68.3 [a68, BOE-A-1978-31229]

3. La elección se verificará en cada circunscripción atendiendo a criterios de representación proporcional. -/
def a68_3 : Apartado := ⟨"68", "68.3", .formalizado [``CE78.Cortes.repartoCongreso]⟩

/-- Art. 68.4 [a68, BOE-A-1978-31229]

4. El Congreso es elegido por cuatro años. El mandato de los Diputados termina cuatro años después de su elección o el día de la disolución de la Cámara. -/
def a68_4 : Apartado := ⟨"68", "68.4", .formalizado [``CE78.Cortes.mandatoTerminado]⟩

/-- Art. 68.5 [a68, BOE-A-1978-31229]

5. Son electores y elegibles todos los españoles que estén en pleno uso de sus derechos políticos.
La ley reconocerá y el Estado facilitará el ejercicio del derecho de sufragio a los españoles que se encuentren fuera del territorio de España. -/
def a68_5 : Apartado := ⟨"68", "68.5", .formalizado [``CE78.Cortes.elector, ``CE78.Cortes.Garantias.votoExterior]⟩

/-- Art. 68.6 [a68, BOE-A-1978-31229]

6. Las elecciones tendrán lugar entre los treinta días y sesenta días desde la terminación del mandato. El Congreso electo deberá ser convocado dentro de los veinticinco días siguientes a la celebración de las elecciones. -/
def a68_6 : Apartado := ⟨"68", "68.6", .formalizado [``CE78.Cortes.calendarioCongreso]⟩

/-- Art. 69.1 [a69, BOE-A-2026-10881]

1. El Senado es la Cámara de representación territorial. -/
def a69_1 : Apartado := ⟨"69", "69.1", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 69.2 [a69, BOE-A-2026-10881]

2. En cada provincia se elegirán cuatro Senadores por sufragio universal, libre, igual, directo y secreto por los votantes de cada una de ellas, en los términos que señale una ley orgánica. -/
def a69_2 : Apartado := ⟨"69", "69.2", .formalizado [``CE78.Cortes.senado, ``CE78.Cortes.sufragio, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 69.3 [a69, BOE-A-2026-10881]

3. En las provincias insulares, cada isla con Cabildo o Consejo Insular constituirá una circunscripción a efectos de elección de Senadores, correspondiendo tres a cada una de las islas mayores −Gran Canaria, Mallorca y Tenerife− y uno a cada una de las siguientes islas: Ibiza, Formentera, Menorca, Fuerteventura, La Gomera, El Hierro, Lanzarote y La Palma. -/
def a69_3 : Apartado := ⟨"69", "69.3", .formalizado [``CE78.Cortes.senadoresIsla, ``CE78.Cortes.senado]⟩

/-- Art. 69.4 [a69, BOE-A-2026-10881]

4. Las poblaciones de Ceuta y Melilla elegirán cada una de ellas dos Senadores. -/
def a69_4 : Apartado := ⟨"69", "69.4", .formalizado [``CE78.Cortes.senado]⟩

/-- Art. 69.5 [a69, BOE-A-2026-10881]

5. Las Comunidades Autónomas designarán además un Senador y otro más por cada millón de habitantes de su respectivo territorio. La designación corresponderá a la Asamblea legislativa o, en su defecto, al órgano colegiado superior de la Comunidad Autónoma, de acuerdo con lo que establezcan los Estatutos, que asegurarán, en todo caso, la adecuada representación proporcional. -/
def a69_5 : Apartado := ⟨"69", "69.5", .formalizado [``CE78.Cortes.senadoresAutonomicos, ``CE78.Cortes.designacion, ``CE78.Cortes.senado]⟩

/-- Art. 69.6 [a69, BOE-A-2026-10881]

6. El Senado es elegido por cuatro años. El mandato de los Senadores termina cuatro años después de su elección o el día de la disolución de la Cámara. -/
def a69_6 : Apartado := ⟨"69", "69.6", .formalizado [``CE78.Cortes.mandatoTerminado]⟩

/-- Art. 70.1 [a70, BOE-A-1978-31229]

1. La ley electoral determinará las causas de inelegibilidad e incompatibilidad de los Diputados y Senadores, que comprenderán, en todo caso: -/
def a70_1 : Apartado := ⟨"70", "70.1", .formalizado [``CE78.Cortes.incompatible, ``CE78.Cortes.mandatoValido]⟩

/-- Art. 70.1.a [a70, BOE-A-1978-31229]

a) A los componentes del Tribunal Constitucional. -/
def a70_1_a : Apartado := ⟨"70", "70.1.a", .formalizado [``CE78.Cortes.Cargo.tribunalConstitucional, ``CE78.Cortes.incompatible, ``CE78.Cortes.mandatoValido]⟩

/-- Art. 70.1.b [a70, BOE-A-1978-31229]

b) A los altos cargos de la Administración del Estado que determine la ley, con la excepción de los miembros del Gobierno. -/
def a70_1_b : Apartado := ⟨"70", "70.1.b", .formalizado [``CE78.Cortes.Cargo.altoCargoDeterminado, ``CE78.Cortes.incompatible, ``CE78.Cortes.mandatoValido]⟩

/-- Art. 70.1.c [a70, BOE-A-1978-31229]

c) Al Defensor del Pueblo. -/
def a70_1_c : Apartado := ⟨"70", "70.1.c", .formalizado [``CE78.Cortes.Cargo.defensorPueblo, ``CE78.Cortes.incompatible, ``CE78.Cortes.mandatoValido]⟩

/-- Art. 70.1.d [a70, BOE-A-1978-31229]

d) A los Magistrados, Jueces y Fiscales en activo. -/
def a70_1_d : Apartado := ⟨"70", "70.1.d", .formalizado [``CE78.Cortes.Cargo.magistradoJuezFiscal, ``CE78.Cortes.incompatible, ``CE78.Cortes.mandatoValido]⟩

/-- Art. 70.1.e [a70, BOE-A-1978-31229]

e) A los militares profesionales y miembros de las Fuerzas y Cuerpos de Seguridad y Policía en activo. -/
def a70_1_e : Apartado := ⟨"70", "70.1.e", .formalizado [``CE78.Cortes.Cargo.militarProfesionalOSeguridad, ``CE78.Cortes.incompatible, ``CE78.Cortes.mandatoValido]⟩

/-- Art. 70.1.f [a70, BOE-A-1978-31229]

f) A los miembros de las Juntas Electorales. -/
def a70_1_f : Apartado := ⟨"70", "70.1.f", .formalizado [``CE78.Cortes.Cargo.juntaElectoral, ``CE78.Cortes.incompatible, ``CE78.Cortes.mandatoValido]⟩

/-- Art. 70.2 [a70, BOE-A-1978-31229]

2. La validez de las actas y credenciales de los miembros de ambas Cámaras estará sometida al control judicial, en los términos que establezca la ley electoral. -/
def a70_2 : Apartado := ⟨"70", "70.2", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 71.1 [a71, BOE-A-1978-31229]

1. Los Diputados y Senadores gozarán de inviolabilidad por las opiniones manifestadas en el ejercicio de sus funciones. -/
def a71_1 : Apartado := ⟨"71", "71.1", .formalizado [``CE78.Cortes.permitido71]⟩

/-- Art. 71.2 [a71, BOE-A-1978-31229]

2. Durante el período de su mandato los Diputados y Senadores gozarán asimismo de inmunidad y sólo podrán ser detenidos en caso de flagrante delito. No podrán ser inculpados ni procesados sin la previa autorización de la Cámara respectiva. -/
def a71_2 : Apartado := ⟨"71", "71.2", .formalizado [``CE78.Cortes.permitido71]⟩

/-- Art. 71.3 [a71, BOE-A-1978-31229]

3. En las causas contra Diputados y Senadores será competente la Sala de lo Penal del Tribunal Supremo. -/
def a71_3 : Apartado := ⟨"71", "71.3", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 71.4 [a71, BOE-A-1978-31229]

4. Los Diputados y Senadores percibirán una asignación que será fijada por las respectivas Cámaras. -/
def a71_4 : Apartado := ⟨"71", "71.4", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 72.1 [a72, BOE-A-1978-31229]

1. Las Cámaras establecen sus propios Reglamentos, aprueban autónomamente sus presupuestos y, de común acuerdo, regulan el Estatuto del Personal de las Cortes Generales. Los Reglamentos y su reforma serán sometidos a una votación final sobre su totalidad, que requerirá la mayoría absoluta. -/
def a72_1 : Apartado := ⟨"72", "72.1", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.votacionFinal]⟩

/-- Art. 72.2 [a72, BOE-A-1978-31229]

2. Las Cámaras eligen sus respectivos Presidentes y los demás miembros de sus Mesas. Las sesiones conjuntas serán presididas por el Presidente del Congreso y se regirán por un Reglamento de las Cortes Generales aprobado por mayoría absoluta de cada Cámara. -/
def a72_2 : Apartado := ⟨"72", "72.2", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.reglamentoConjunto]⟩

/-- Art. 72.3 [a72, BOE-A-1978-31229]

3. Los Presidentes de las Cámaras ejercen en nombre de las mismas todos los poderes administrativos y facultades de policía en el interior de sus respectivas sedes. -/
def a72_3 : Apartado := ⟨"72", "72.3", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 73.1 [a73, BOE-A-1978-31229]

1. Las Cámaras se reunirán anualmente en dos períodos ordinarios de sesiones: el primero, de septiembre a diciembre, y el segundo, de febrero a junio. -/
def a73_1 : Apartado := ⟨"73", "73.1", .formalizado [``CE78.Cortes.sesionPermitida]⟩

/-- Art. 73.2 [a73, BOE-A-1978-31229]

2. Las Cámaras podrán reunirse en sesiones extraordinarias a petición del Gobierno, de la Diputación Permanente o de la mayoría absoluta de los miembros de cualquiera de las Cámaras. Las sesiones extraordinarias deberán convocarse sobre un orden del día determinado y serán clausuradas una vez que éste haya sido agotado. -/
def a73_2 : Apartado := ⟨"73", "73.2", .formalizado [``CE78.Cortes.sesionPermitida]⟩

/-- Art. 74.1 [a74, BOE-A-1978-31229]

1. Las Cámaras se reunirán en sesión conjunta para ejercer las competencias no legislativas que el Título II atribuye expresamente a las Cortes Generales. -/
def a74_1 : Apartado := ⟨"74", "74.1", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.Garantias.sesionConjunta]⟩

/-- Art. 74.2 [a74, BOE-A-1978-31229]

2. Las decisiones de las Cortes Generales previstas en los artículos 94, 1, 145, 2 y 158, 2, se adoptarán por mayoría de cada una de las Cámaras. En el primer caso, el procedimiento se iniciará por el Congreso, y en los otros dos, por el Senado. En ambos casos, si no hubiera acuerdo entre Senado y Congreso, se intentará obtener por una Comisión Mixta compuesta de igual número de Diputados y Senadores. La Comisión presentará un texto que será votado por ambas Cámaras. Si no se aprueba en la forma establecida, decidirá el Congreso por mayoría absoluta. -/
def a74_2 : Apartado := ⟨"74", "74.2", .formalizado [``CE78.Cortes.decisionAprobada]⟩

/-- Art. 75.1 [a75, BOE-A-1978-31229]

1. Las Cámaras funcionarán en Pleno y por Comisiones. -/
def a75_1 : Apartado := ⟨"75", "75.1", .formalizado [``CE78.Cortes.enComisionPermanente]⟩

/-- Art. 75.2 [a75, BOE-A-1978-31229]

2. Las Cámaras podrán delegar en las Comisiones Legislativas Permanentes la aprobación de proyectos o proposiciones de ley. El Pleno podrá, no obstante, recabar en cualquier momento el debate y votación de cualquier proyecto o proposición de ley que haya sido objeto de esta delegación. -/
def a75_2 : Apartado := ⟨"75", "75.2", .formalizado [``CE78.Cortes.enComisionPermanente]⟩

/-- Art. 75.3 [a75, BOE-A-1978-31229]

3. Quedan exceptuados de lo dispuesto en el apartado anterior la reforma constitucional, las cuestiones internacionales, las leyes orgánicas y de bases y los Presupuestos Generales del Estado. -/
def a75_3 : Apartado := ⟨"75", "75.3", .formalizado [``CE78.Cortes.enComisionPermanente]⟩

/-- Art. 76.1 [a76, BOE-A-1978-31229]

1. El Congreso y el Senado, y, en su caso, ambas Cámaras conjuntamente, podrán nombrar Comisiones de investigación sobre cualquier asunto de interés público. Sus conclusiones no serán vinculantes para los Tribunales, ni afectarán a las resoluciones judiciales, sin perjuicio de que el resultado de la investigación sea comunicado al Ministerio Fiscal para el ejercicio, cuando proceda, de las acciones oportunas. -/
def a76_1 : Apartado := ⟨"76", "76.1", .formalizado [``CE78.Cortes.investigacion]⟩

/-- Art. 76.2 [a76, BOE-A-1978-31229]

2. Será obligatorio comparecer a requerimiento de las Cámaras. La ley regulará las sanciones que puedan imponerse por incumplimiento de esta obligación. -/
def a76_2 : Apartado := ⟨"76", "76.2", .formalizado [``CE78.Cortes.investigacion, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 77.1 [a77, BOE-A-1978-31229]

1. Las Cámaras pueden recibir peticiones individuales y colectivas, siempre por escrito, quedando prohibida la presentación directa por manifestaciones ciudadanas. -/
def a77_1 : Apartado := ⟨"77", "77.1", .formalizado [``CE78.Cortes.peticion]⟩

/-- Art. 77.2 [a77, BOE-A-1978-31229]

2. Las Cámaras pueden remitir al Gobierno las peticiones que reciban. El Gobierno está obligado a explicarse sobre su contenido, siempre que las Cámaras lo exijan. -/
def a77_2 : Apartado := ⟨"77", "77.2", .formalizado [``CE78.Cortes.peticion]⟩

/-- Art. 78.1 [a78, BOE-A-1978-31229]

1. En cada Cámara habrá una Diputación Permanente compuesta por un mínimo de veintiún miembros, que representarán a los grupos parlamentarios, en proporción a su importancia numérica. -/
def a78_1 : Apartado := ⟨"78", "78.1", .formalizado [``CE78.Cortes.permanenteValida]⟩

/-- Art. 78.2 [a78, BOE-A-1978-31229]

2. Las Diputaciones Permanentes estarán presididas por el Presidente de la Cámara respectiva y tendrán como funciones la prevista en el artículo 73, la de asumir las facultades que correspondan a las Cámaras, de acuerdo con los artículos 86 y 116, en caso de que éstas hubieren sido disueltas o hubiere expirado su mandato y la de velar por los poderes de las Cámaras cuando éstas no estén reunidas. -/
def a78_2 : Apartado := ⟨"78", "78.2", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.sesionPermitida, ``CE78.Cortes.sustitucion, ``CE78.Cortes.Garantias.custodiaPermanente]⟩

/-- Art. 78.3 [a78, BOE-A-1978-31229]

3. Expirado el mandato o en caso de disolución, las Diputaciones Permanentes seguirán ejerciendo sus funciones hasta la constitución de las nuevas Cortes Generales. -/
def a78_3 : Apartado := ⟨"78", "78.3", .formalizado [``CE78.Cortes.sustitucion]⟩

/-- Art. 78.4 [a78, BOE-A-1978-31229]

4. Reunida la Cámara correspondiente, la Diputación Permanente dará cuenta de los asuntos tratados y de sus decisiones. -/
def a78_4 : Apartado := ⟨"78", "78.4", .formalizado [``CE78.Cortes.permanenteValida]⟩

/-- Art. 79.1 [a79, BOE-A-1978-31229]

1. Para adoptar acuerdos, las Cámaras deben estar reunidas reglamentariamente y con asistencia de la mayoría de sus miembros. -/
def a79_1 : Apartado := ⟨"79", "79.1", .formalizado [``CE78.Cortes.quorum]⟩

/-- Art. 79.2 [a79, BOE-A-1978-31229]

2. Dichos acuerdos, para ser válidos, deberán ser aprobados por la mayoría de los miembros presentes, sin perjuicio de las mayorías especiales que establezcan la Constitución o las leyes orgánicas y las que para elección de personas establezcan los Reglamentos de las Cámaras. -/
def a79_2 : Apartado := ⟨"79", "79.2", .formalizado [``CE78.Cortes.acuerdo]⟩

/-- Art. 79.3 [a79, BOE-A-1978-31229]

3. El voto de Senadores y Diputados es personal e indelegable. -/
def a79_3 : Apartado := ⟨"79", "79.3", .formalizado [``CE78.Cortes.quorum]⟩

/-- Art. 80 [a80, BOE-A-1978-31229]

Las sesiones plenarias de las Cámaras serán públicas, salvo acuerdo en contrario de cada Cámara, adoptado por mayoría absoluta o con arreglo al Reglamento. -/
def a80 : Apartado := ⟨"80", "80", .formalizado [``CE78.Cortes.plenoPublico]⟩

/-- Art. 81.1 [a81, BOE-A-1978-31229]

1. Son leyes orgánicas las relativas al desarrollo de los derechos fundamentales y de las libertades públicas, las que aprueben los Estatutos de Autonomía y el régimen electoral general y las demás previstas en la Constitución. -/
def a81_1 : Apartado := ⟨"81", "81.1", .formalizado [``CE78.Cortes.reservaOrganica]⟩

/-- Art. 81.2 [a81, BOE-A-1978-31229]

2. La aprobación, modificación o derogación de las leyes orgánicas exigirá mayoría absoluta del Congreso, en una votación final sobre el conjunto del proyecto. -/
def a81_2 : Apartado := ⟨"81", "81.2", .formalizado [``CE78.Cortes.votacionFinal]⟩

/-- Art. 82.1 [a82, BOE-A-1978-31229]

1. Las Cortes Generales podrán delegar en el Gobierno la potestad de dictar normas con rango de ley sobre materias determinadas no incluidas en el artículo anterior. -/
def a82_1 : Apartado := ⟨"82", "82.1", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 82.2 [a82, BOE-A-1978-31229]

2. La delegación legislativa deberá otorgarse mediante una ley de bases cuando su objeto sea la formación de textos articulados o por una ley ordinaria cuando se trate de refundir varios textos legales en uno solo. -/
def a82_2 : Apartado := ⟨"82", "82.2", .formalizado [``CE78.Cortes.Delegacion, ``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 82.3 [a82, BOE-A-1978-31229]

3. La delegación legislativa habrá de otorgarse al Gobierno de forma expresa para materia concreta y con fijación del plazo para su ejercicio. La delegación se agota por el uso que de ella haga el Gobierno mediante la publicación de la norma correspondiente. No podrá entenderse concedida de modo implícito o por tiempo indeterminado. Tampoco podrá permitir la subdelegación a autoridades distintas del propio Gobierno. -/
def a82_3 : Apartado := ⟨"82", "82.3", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 82.4 [a82, BOE-A-1978-31229]

4. Las leyes de bases delimitarán con precisión el objeto y alcance de la delegación legislativa y los principios y criterios que han de seguirse en su ejercicio. -/
def a82_4 : Apartado := ⟨"82", "82.4", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 82.5 [a82, BOE-A-1978-31229]

5. La autorización para refundir textos legales determinará el ámbito normativo a que se refiere el contenido de la delegación, especificando si se circunscribe a la mera formulación de un texto único o si se incluye la de regularizar, aclarar y armonizar los textos legales que han de ser refundidos. -/
def a82_5 : Apartado := ⟨"82", "82.5", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 82.6 [a82, BOE-A-1978-31229]

6. Sin perjuicio de la competencia propia de los Tribunales, las leyes de delegación podrán establecer en cada caso fórmulas adicionales de control. -/
def a82_6 : Apartado := ⟨"82", "82.6", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 83 [a83, BOE-A-1978-31229]

Las leyes de bases no podrán en ningún caso: -/
def a83 : Apartado := ⟨"83", "83", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 83.a [a83, BOE-A-1978-31229]

a) Autorizar la modificación de la propia ley de bases. -/
def a83_a : Apartado := ⟨"83", "83.a", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 83.b [a83, BOE-A-1978-31229]

b) Facultar para dictar normas con carácter retroactivo. -/
def a83_b : Apartado := ⟨"83", "83.b", .formalizado [``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 84 [a84, BOE-A-1978-31229]

Cuando una proposición de ley o una enmienda fuere contraria a una delegación legislativa en vigor, el Gobierno está facultado para oponerse a su tramitación. En tal supuesto, podrá presentarse una proposición de ley para la derogación total o parcial de la ley de delegación. -/
def a84 : Apartado := ⟨"84", "84", .formalizado [``CE78.Cortes.oposicionDelegacion]⟩

/-- Art. 85 [a85, BOE-A-1978-31229]

Las disposiciones del Gobierno que contengan legislación delegada recibirán el título de Decretos Legislativos. -/
def a85 : Apartado := ⟨"85", "85", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.puedeDictarDecretoLegislativo]⟩

/-- Art. 86.1 [a86, BOE-A-1978-31229]

1. En caso de extraordinaria y urgente necesidad, el Gobierno podrá dictar disposiciones legislativas provisionales que tomarán la forma de Decretos-leyes y que no podrán afectar al ordenamiento de las instituciones básicas del Estado, a los derechos, deberes y libertades de los ciudadanos regulados en el Título I, al régimen de las Comunidades Autónomas ni al Derecho electoral general. -/
def a86_1 : Apartado := ⟨"86", "86.1", .formalizado [``CE78.Cortes.cabeDecretoLey]⟩

/-- Art. 86.2 [a86, BOE-A-1978-31229]

2. Los Decretos-leyes deberán ser inmediatamente sometidos a debate y votación de totalidad al Congreso de los Diputados, convocado al efecto si no estuviere reunido, en el plazo de los treinta días siguientes a su promulgación. El Congreso habrá de pronunciarse expresamente dentro de dicho plazo sobre su convalidación o derogación, para lo cual el Reglamento establecerá un procedimiento especial y sumario. -/
def a86_2 : Apartado := ⟨"86", "86.2", .formalizado [``CE78.Cortes.controlDecretoLey]⟩

/-- Art. 86.3 [a86, BOE-A-1978-31229]

3. Durante el plazo establecido en el apartado anterior, las Cortes podrán tramitarlos como proyectos de ley por el procedimiento de urgencia. -/
def a86_3 : Apartado := ⟨"86", "86.3", .formalizado [``CE78.Cortes.proyectoUrgente]⟩

/-- Art. 87.1 [a87, BOE-A-1978-31229]

1. La iniciativa legislativa corresponde al Gobierno, al Congreso y al Senado, de acuerdo con la Constitución y los Reglamentos de las Cámaras. -/
def a87_1 : Apartado := ⟨"87", "87.1", .formalizado [``CE78.Cortes.iniciativaInstitucional]⟩

/-- Art. 87.2 [a87, BOE-A-1978-31229]

2. Las Asambleas de las Comunidades Autónomas podrán solicitar del Gobierno la adopción de un proyecto de ley o remitir a la Mesa del Congreso una proposición de ley, delegando ante dicha Cámara un máximo de tres miembros de la Asamblea encargados de su defensa. -/
def a87_2 : Apartado := ⟨"87", "87.2", .formalizado [``CE78.Cortes.iniciativaInstitucional]⟩

/-- Art. 87.3 [a87, BOE-A-1978-31229]

3. Una ley orgánica regulará las formas de ejercicio y requisitos de la iniciativa popular para la presentación de proposiciones de ley. En todo caso se exigirán no menos de 500.000 firmas acreditadas. No procederá dicha iniciativa en materias propias de ley orgánica, tributarias o de carácter internacional, ni en lo relativo a la prerrogativa de gracia. -/
def a87_3 : Apartado := ⟨"87", "87.3", .formalizado [``CE78.Cortes.iniciativaLegislativa, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 88 [a88, BOE-A-1978-31229]

Los proyectos de ley serán aprobados en Consejo de Ministros, que los someterá al Congreso, acompañados de una exposición de motivos y de los antecedentes necesarios para pronunciarse sobre ellos. -/
def a88 : Apartado := ⟨"88", "88", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.tramite]⟩

/-- Art. 89.1 [a89, BOE-A-1978-31229]

1. La tramitación de las proposiciones de ley se regulará por los Reglamentos de las Cámaras, sin que la prioridad debida a los proyectos de ley impida el ejercicio de la iniciativa legislativa en los términos regulados por el artículo 87. -/
def a89_1 : Apartado := ⟨"89", "89.1", .formalizado [``CE78.Cortes.tramite]⟩

/-- Art. 89.2 [a89, BOE-A-1978-31229]

2. Las proposiciones de ley que, de acuerdo con el artículo 87, tome en consideración el Senado, se remitirán al Congreso para su trámite en éste como tal proposición. -/
def a89_2 : Apartado := ⟨"89", "89.2", .formalizado [``CE78.Cortes.tramite]⟩

/-- Art. 90.1 [a90, BOE-A-1978-31229]

1. Aprobado un proyecto de ley ordinaria u orgánica por el Congreso de los Diputados, su Presidente dará inmediata cuenta del mismo al Presidente del Senado, el cual lo someterá a la deliberación de éste. -/
def a90_1 : Apartado := ⟨"90", "90.1", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.paraSancion]⟩

/-- Art. 90.2 [a90, BOE-A-1978-31229]

2. El Senado en el plazo de dos meses, a partir del día de la recepción del texto, puede, mediante mensaje motivado, oponer su veto o introducir enmiendas al mismo. El veto deberá ser aprobado por mayoría absoluta. El proyecto no podrá ser sometido al Rey para sanción sin que el Congreso ratifique por mayoría absoluta, en caso de veto, el texto inicial, o por mayoría simple, una vez transcurridos dos meses desde la interposición del mismo, o se pronuncie sobre las enmiendas, aceptándolas o no por mayoría simple. -/
def a90_2 : Apartado := ⟨"90", "90.2", .formalizado [``CE78.Cortes.enPlazoSenado, ``CE78.Cortes.levantaVeto, ``CE78.Cortes.paraSancion]⟩

/-- Art. 90.3 [a90, BOE-A-1978-31229]

3. El plazo de dos meses de que el Senado dispone para vetar o enmendar el proyecto se reducirá al de veinte días naturales en los proyectos declarados urgentes por el Gobierno o por el Congreso de los Diputados. -/
def a90_3 : Apartado := ⟨"90", "90.3", .formalizado [``CE78.Cortes.enPlazoSenado]⟩

/-- Art. 91 [a91, BOE-A-1978-31229]

El Rey sancionará en el plazo de quince días las leyes aprobadas por las Cortes Generales, y las promulgará y ordenará su inmediata publicación. -/
def a91 : Apartado := ⟨"91", "91", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.sancion]⟩

/-- Art. 92.1 [a92, BOE-A-1978-31229]

1. Las decisiones políticas de especial trascendencia podrán ser sometidas a referéndum consultivo de todos los ciudadanos. -/
def a92_1 : Apartado := ⟨"92", "92.1", .formalizado [``CE78.Cortes.consulta]⟩

/-- Art. 92.2 [a92, BOE-A-1978-31229]

2. El referéndum será convocado por el Rey, mediante propuesta del Presidente del Gobierno, previamente autorizada por el Congreso de los Diputados. -/
def a92_2 : Apartado := ⟨"92", "92.2", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.consulta]⟩

/-- Art. 92.3 [a92, BOE-A-1978-31229]

3. Una ley orgánica regulará las condiciones y el procedimiento de las distintas modalidades de referéndum previstas en esta Constitución. -/
def a92_3 : Apartado := ⟨"92", "92.3", .formalizado [``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 93 [a93, BOE-A-1978-31229]

Mediante ley orgánica se podrá autorizar la celebración de tratados por los que se atribuya a una organización o institución internacional el ejercicio de competencias derivadas de la Constitución. Corresponde a las Cortes Generales o al Gobierno, según los casos, la garantía del cumplimiento de estos tratados y de las resoluciones emanadas de los organismos internacionales o supranacionales titulares de la cesión. -/
def a93 : Apartado := ⟨"93", "93", .formalizado [``CE78.Cortes.celebrarTratado, ``CE78.Cortes.intervencionTratado, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 94.1 [a94, BOE-A-1978-31229]

1. La prestación del consentimiento del Estado para obligarse por medio de tratados o convenios requerirá la previa autorización de las Cortes Generales, en los siguientes casos: -/
def a94_1 : Apartado := ⟨"94", "94.1", .formalizado [``CE78.Cortes.viaTratado, ``CE78.Cortes.decisionAprobada]⟩

/-- Art. 94.1.a [a94, BOE-A-1978-31229]

a) Tratados de carácter político. -/
def a94_1_a : Apartado := ⟨"94", "94.1.a", .formalizado [``CE78.Cortes.Tratado.politico, ``CE78.Cortes.viaTratado, ``CE78.Cortes.decisionAprobada]⟩

/-- Art. 94.1.b [a94, BOE-A-1978-31229]

b) Tratados o convenios de carácter militar. -/
def a94_1_b : Apartado := ⟨"94", "94.1.b", .formalizado [``CE78.Cortes.Tratado.militar, ``CE78.Cortes.viaTratado, ``CE78.Cortes.decisionAprobada]⟩

/-- Art. 94.1.c [a94, BOE-A-1978-31229]

c) Tratados o convenios que afecten a la integridad territorial del Estado o a los derechos y deberes fundamentales establecidos en el Título I. -/
def a94_1_c : Apartado := ⟨"94", "94.1.c", .formalizado [``CE78.Cortes.Tratado.integridadTerritorial, ``CE78.Cortes.Tratado.derechosDeberesTituloI, ``CE78.Cortes.viaTratado, ``CE78.Cortes.decisionAprobada]⟩

/-- Art. 94.1.d [a94, BOE-A-1978-31229]

d) Tratados o convenios que impliquen obligaciones financieras para la Hacienda Pública. -/
def a94_1_d : Apartado := ⟨"94", "94.1.d", .formalizado [``CE78.Cortes.Tratado.obligacionesFinancieras, ``CE78.Cortes.viaTratado, ``CE78.Cortes.decisionAprobada]⟩

/-- Art. 94.1.e [a94, BOE-A-1978-31229]

e) Tratados o convenios que supongan modificación o derogación de alguna ley o exijan medidas legislativas para su ejecución. -/
def a94_1_e : Apartado := ⟨"94", "94.1.e", .formalizado [``CE78.Cortes.Tratado.alteraLey, ``CE78.Cortes.Tratado.requiereLegislacion, ``CE78.Cortes.viaTratado, ``CE78.Cortes.decisionAprobada]⟩

/-- Art. 94.2 [a94, BOE-A-1978-31229]

2. El Congreso y el Senado serán inmediatamente informados de la conclusión de los restantes tratados o convenios. -/
def a94_2 : Apartado := ⟨"94", "94.2", .formalizado [``CE78.Cortes.viaTratado]⟩

/-- Art. 95.1 [a95, BOE-A-1978-31229]

1. La celebración de un tratado internacional que contenga estipulaciones contrarias a la Constitución exigirá la previa revisión constitucional. -/
def a95_1 : Apartado := ⟨"95", "95.1", .formalizado [``CE78.Cortes.celebrarTratado]⟩

/-- Art. 95.2 [a95, BOE-A-1978-31229]

2. El Gobierno o cualquiera de las Cámaras puede requerir al Tribunal Constitucional para que declare si existe o no esa contradicción. -/
def a95_2 : Apartado := ⟨"95", "95.2", .formalizado [``CE78.Cortes.intervencionTratado, ``CE78.Cortes.titular]⟩

/-- Art. 96.1 [a96, BOE-A-1978-31229]

1. Los tratados internacionales válidamente celebrados, una vez publicados oficialmente en España, formarán parte del ordenamiento interno. Sus disposiciones sólo podrán ser derogadas, modificadas o suspendidas en la forma prevista en los propios tratados o de acuerdo con las normas generales del Derecho internacional. -/
def a96_1 : Apartado := ⟨"96", "96.1", .formalizado [``CE78.Cortes.incorporado, ``CE78.Cortes.cambioTratado]⟩

/-- Art. 96.2 [a96, BOE-A-1978-31229]

2. Para la denuncia de los tratados y convenios internacionales se utilizará el mismo procedimiento previsto para su aprobación en el artículo 94. -/
def a96_2 : Apartado := ⟨"96", "96.2", .formalizado [``CE78.Cortes.viaTratado]⟩

def apartados : List Apartado :=
  [a66_1, a66_2, a66_3, a67_1, a67_2, a67_3, a68_1, a68_2, a68_3,
   a68_4, a68_5, a68_6, a69_1, a69_2, a69_3, a69_4, a69_5, a69_6,
   a70_1, a70_1_a, a70_1_b, a70_1_c, a70_1_d, a70_1_e, a70_1_f, a70_2, a71_1,
   a71_2, a71_3, a71_4, a72_1, a72_2, a72_3, a73_1, a73_2, a74_1,
   a74_2, a75_1, a75_2, a75_3, a76_1, a76_2, a77_1, a77_2, a78_1,
   a78_2, a78_3, a78_4, a79_1, a79_2, a79_3, a80, a81_1, a81_2,
   a82_1, a82_2, a82_3, a82_4, a82_5, a82_6, a83, a83_a, a83_b,
   a84, a85, a86_1, a86_2, a86_3, a87_1, a87_2, a87_3, a88,
   a89_1, a89_2, a90_1, a90_2, a90_3, a91, a92_1, a92_2, a92_3,
   a93, a94_1, a94_1_a, a94_1_b, a94_1_c, a94_1_d, a94_1_e, a94_2, a95_1,
   a95_2, a96_1, a96_2]

end CE78.Texto.TituloIII
