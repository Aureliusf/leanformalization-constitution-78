-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Modelo

namespace CE78.Texto.TituloI

/-- Art. 10.1 [a10, BOE-A-1978-31229]

1. La dignidad de la persona, los derechos inviolables que le son inherentes, el libre desarrollo de la personalidad, el respeto a la ley y a los derechos de los demás son fundamento del orden político y de la paz social. -/
def a10_1 : Apartado := ⟨"10", "10.1", .declarativo "Fundamento del orden político y la paz social. La dignidad carece aquí de una métrica de decisión."⟩

/-- Art. 10.2 [a10, BOE-A-1978-31229]

2. Las normas relativas a los derechos fundamentales y a las libertades que la Constitución reconoce se interpretarán de conformidad con la Declaración Universal de Derechos Humanos y los tratados y acuerdos internacionales sobre las mismas materias ratificados por España. -/
def a10_2 : Apartado := ⟨"10", "10.2", .formalizado [``CE78.Derechos.Remisiones.internacional]⟩

/-- Art. 11.1 [a11, BOE-A-1978-31229]

1. La nacionalidad española se adquiere, se conserva y se pierde de acuerdo con lo establecido por la ley. -/
def a11_1 : Apartado := ⟨"11", "11.1", .formalizado [``CE78.Derechos.Remisiones.ley, ``CE78.Derechos.cabePrivacion]⟩

/-- Art. 11.2 [a11, BOE-A-1978-31229]

2. Ningún español de origen podrá ser privado de su nacionalidad. -/
def a11_2 : Apartado := ⟨"11", "11.2", .formalizado [``CE78.Derechos.cabePrivacion]⟩

/-- Art. 11.3 [a11, BOE-A-1978-31229]

3. El Estado podrá concertar tratados de doble nacionalidad con los países iberoamericanos o con aquellos que hayan tenido o tengan una particular vinculación con España. En estos mismos países, aun cuando no reconozcan a sus ciudadanos un derecho recíproco, podrán naturalizarse los españoles sin perder su nacionalidad de origen. -/
def a11_3 : Apartado := ⟨"11", "11.3", .formalizado [``CE78.Derechos.paisDobleNacionalidad, ``CE78.Derechos.Remisiones.internacional]⟩

/-- Art. 12 [a12, BOE-A-1978-31229]

Los españoles son mayores de edad a los dieciocho años. -/
def a12 : Apartado := ⟨"12", "12", .formalizado [``CE78.Derechos.mayor]⟩

/-- Art. 13.1 [a13, BOE-A-1992-20403]

1. Los extranjeros gozarán en España de las libertades públicas que garantiza el presente Título en los términos que establezcan los tratados y la ley. -/
def a13_1 : Apartado := ⟨"13", "13.1", .formalizado [``CE78.Derechos.Remisiones.internacional, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 13.2 [a13, BOE-A-1992-20403]

2. Solamente los españoles serán titulares de los derechos reconocidos en el artículo 23, salvo lo que, atendiendo a criterios de reciprocidad, pueda establecerse por tratado o ley para el derecho de sufragio activo y pasivo en las elecciones municipales. -/
def a13_2 : Apartado := ⟨"13", "13.2", .formalizado [``CE78.Derechos.titular23]⟩

/-- Art. 13.3 [a13, BOE-A-1992-20403]

3. La extradición sólo se concederá en cumplimiento de un tratado o de la ley, atendiendo al principio de reciprocidad. Quedan excluidos de la extradición los delitos políticos, no considerándose como tales los actos de terrorismo. -/
def a13_3 : Apartado := ⟨"13", "13.3", .formalizado [``CE78.Derechos.cabeExtradicion]⟩

/-- Art. 13.4 [a13, BOE-A-1992-20403]

4. La ley establecerá los términos en que los ciudadanos de otros países y los apátridas podrán gozar del derecho de asilo en España. -/
def a13_4 : Apartado := ⟨"13", "13.4", .formalizado [``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 14 [a14, BOE-A-1978-31229]

Los españoles son iguales ante la ley, sin que pueda prevalecer discriminación alguna por razón de nacimiento, raza, sexo, religión, opinión o cualquier otra condición o circunstancia personal o social. -/
def a14 : Apartado := ⟨"14", "14", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 15 [a15, BOE-A-1978-31229]

Todos tienen derecho a la vida y a la integridad física y moral, sin que, en ningún caso, puedan ser sometidos a tortura ni a penas o tratos inhumanos o degradantes. Queda abolida la pena de muerte, salvo lo que puedan disponer las leyes penales militares para tiempos de guerra. -/
def a15 : Apartado := ⟨"15", "15", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.excepcionAbolicion, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 16.1 [a16, BOE-A-1978-31229]

1. Se garantiza la libertad ideológica, religiosa y de culto de los individuos y las comunidades sin más limitación, en sus manifestaciones, que la necesaria para el mantenimiento del orden público protegido por la ley. -/
def a16_1 : Apartado := ⟨"16", "16.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 16.2 [a16, BOE-A-1978-31229]

2. Nadie podrá ser obligado a declarar sobre su ideología, religión o creencias. -/
def a16_2 : Apartado := ⟨"16", "16.2", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 16.3 [a16, BOE-A-1978-31229]

3. Ninguna confesión tendrá carácter estatal. Los poderes públicos tendrán en cuenta las creencias religiosas de la sociedad española y mantendrán las consiguientes relaciones de cooperación con la Iglesia Católica y las demás confesiones. -/
def a16_3 : Apartado := ⟨"16", "16.3", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 17.1 [a17, BOE-A-1978-31229]

1. Toda persona tiene derecho a la libertad y a la seguridad. Nadie puede ser privado de su libertad, sino con la observancia de lo establecido en este artículo y en los casos y en la forma previstos en la ley. -/
def a17_1 : Apartado := ⟨"17", "17.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 17.2 [a17, BOE-A-1978-31229]

2. La detención preventiva no podrá durar más del tiempo estrictamente necesario para la realización de las averiguaciones tendentes al esclarecimiento de los hechos, y, en todo caso, en el plazo máximo de setenta y dos horas, el detenido deberá ser puesto en libertad o a disposición de la autoridad judicial. -/
def a17_2 : Apartado := ⟨"17", "17.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.detencionEnPlazo, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.suspensionIndividual]⟩

/-- Art. 17.3 [a17, BOE-A-1978-31229]

3. Toda persona detenida debe ser informada de forma inmediata, y de modo que le sea comprensible, de sus derechos y de las razones de su detención, no pudiendo ser obligada a declarar. Se garantiza la asistencia de abogado al detenido en las diligencias policiales y judiciales, en los términos que la ley establezca. -/
def a17_3 : Apartado := ⟨"17", "17.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 17.4 [a17, BOE-A-1978-31229]

4. La ley regulará un procedimiento de «habeas corpus» para producir la inmediata puesta a disposición judicial de toda persona detenida ilegalmente. Asimismo, por ley se determinará el plazo máximo de duración de la prisión provisional. -/
def a17_4 : Apartado := ⟨"17", "17.4", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 18.1 [a18, BOE-A-1978-31229]

1. Se garantiza el derecho al honor, a la intimidad personal y familiar y a la propia imagen. -/
def a18_1 : Apartado := ⟨"18", "18.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 18.2 [a18, BOE-A-1978-31229]

2. El domicilio es inviolable. Ninguna entrada o registro podrá hacerse en él sin consentimiento del titular o resolución judicial, salvo en caso de flagrante delito. -/
def a18_2 : Apartado := ⟨"18", "18.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.suspensionIndividual, ``CE78.Derechos.cumpleControlJudicial]⟩

/-- Art. 18.3 [a18, BOE-A-1978-31229]

3. Se garantiza el secreto de las comunicaciones y, en especial, de las postales, telegráficas y telefónicas, salvo resolución judicial. -/
def a18_3 : Apartado := ⟨"18", "18.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.suspensionIndividual, ``CE78.Derechos.cumpleControlJudicial]⟩

/-- Art. 18.4 [a18, BOE-A-1978-31229]

4. La ley limitará el uso de la informática para garantizar el honor y la intimidad personal y familiar de los ciudadanos y el pleno ejercicio de sus derechos. -/
def a18_4 : Apartado := ⟨"18", "18.4", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 19 [a19, BOE-A-1978-31229]

Los españoles tienen derecho a elegir libremente su residencia y a circular por el territorio nacional.
Asimismo, tienen derecho a entrar y salir libremente de España en los términos que la ley establezca. Este derecho no podrá ser limitado por motivos políticos o ideológicos. -/
def a19 : Apartado := ⟨"19", "19", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.1 [a20, BOE-A-1978-31229]

1. Se reconocen y protegen los derechos: -/
def a20_1 : Apartado := ⟨"20", "20.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.1.a [a20, BOE-A-1978-31229]

a) A expresar y difundir libremente los pensamientos, ideas y opiniones mediante la palabra, el escrito o cualquier otro medio de reproducción. -/
def a20_1_a : Apartado := ⟨"20", "20.1.a", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.1.b [a20, BOE-A-1978-31229]

b) A la producción y creación literaria, artística, científica y técnica. -/
def a20_1_b : Apartado := ⟨"20", "20.1.b", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.1.c [a20, BOE-A-1978-31229]

c) A la libertad de cátedra. -/
def a20_1_c : Apartado := ⟨"20", "20.1.c", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.1.d [a20, BOE-A-1978-31229]

d) A comunicar o recibir libremente información veraz por cualquier medio de difusión. La ley regulará el derecho a la cláusula de conciencia y al secreto profesional en el ejercicio de estas libertades. -/
def a20_1_d : Apartado := ⟨"20", "20.1.d", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.2 [a20, BOE-A-1978-31229]

2. El ejercicio de estos derechos no puede restringirse mediante ningún tipo de censura previa. -/
def a20_2 : Apartado := ⟨"20", "20.2", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 20.3 [a20, BOE-A-1978-31229]

3. La ley regulará la organización y el control parlamentario de los medios de comunicación social dependientes del Estado o de cualquier ente público y garantizará el acceso a dichos medios de los grupos sociales y políticos significativos, respetando el pluralismo de la sociedad y de las diversas lenguas de España. -/
def a20_3 : Apartado := ⟨"20", "20.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.4 [a20, BOE-A-1978-31229]

4. Estas libertades tienen su límite en el respeto a los derechos reconocidos en este Título, en los preceptos de las leyes que lo desarrollen y, especialmente, en el derecho al honor, a la intimidad, a la propia imagen y a la protección de la juventud y de la infancia. -/
def a20_4 : Apartado := ⟨"20", "20.4", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 20.5 [a20, BOE-A-1978-31229]

5. Sólo podrá acordarse el secuestro de publicaciones, grabaciones y otros medios de información en virtud de resolución judicial. -/
def a20_5 : Apartado := ⟨"20", "20.5", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.cumpleControlJudicial]⟩

/-- Art. 21.1 [a21, BOE-A-1978-31229]

1. Se reconoce el derecho de reunión pacífica y sin armas. El ejercicio de este derecho no necesitará autorización previa. -/
def a21_1 : Apartado := ⟨"21", "21.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral]⟩

/-- Art. 21.2 [a21, BOE-A-1978-31229]

2. En los casos de reuniones en lugares de tránsito público y manifestaciones se dará comunicación previa a la autoridad, que sólo podrá prohibirlas cuando existan razones fundadas de alteración del orden público, con peligro para personas o bienes. -/
def a21_2 : Apartado := ⟨"21", "21.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.exigeComunicacion]⟩

/-- Art. 22.1 [a22, BOE-A-1978-31229]

1. Se reconoce el derecho de asociación. -/
def a22_1 : Apartado := ⟨"22", "22.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 22.2 [a22, BOE-A-1978-31229]

2. Las asociaciones que persigan fines o utilicen medios tipificados como delito son ilegales. -/
def a22_2 : Apartado := ⟨"22", "22.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.aplicableAFundaciones]⟩

/-- Art. 22.3 [a22, BOE-A-1978-31229]

3. Las asociaciones constituidas al amparo de este artículo deberán inscribirse en un registro a los solos efectos de publicidad. -/
def a22_3 : Apartado := ⟨"22", "22.3", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 22.4 [a22, BOE-A-1978-31229]

4. Las asociaciones sólo podrán ser disueltas o suspendidas en sus actividades en virtud de resolución judicial motivada. -/
def a22_4 : Apartado := ⟨"22", "22.4", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.aplicableAFundaciones, ``CE78.Derechos.cumpleControlJudicial]⟩

/-- Art. 22.5 [a22, BOE-A-1978-31229]

5. Se prohíben las asociaciones secretas y las de carácter paramilitar. -/
def a22_5 : Apartado := ⟨"22", "22.5", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 23.1 [a23, BOE-A-1978-31229]

1. Los ciudadanos tienen el derecho a participar en los asuntos públicos, directamente o por medio de representantes, libremente elegidos en elecciones periódicas por sufragio universal. -/
def a23_1 : Apartado := ⟨"23", "23.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.titular23]⟩

/-- Art. 23.2 [a23, BOE-A-1978-31229]

2. Asimismo, tienen derecho a acceder en condiciones de igualdad a las funciones y cargos públicos, con los requisitos que señalen las leyes. -/
def a23_2 : Apartado := ⟨"23", "23.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.titular23]⟩

/-- Art. 24.1 [a24, BOE-A-1978-31229]

1. Todas las personas tienen derecho a obtener la tutela efectiva de los jueces y tribunales en el ejercicio de sus derechos e intereses legítimos, sin que, en ningún caso, pueda producirse indefensión. -/
def a24_1 : Apartado := ⟨"24", "24.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 24.2 [a24, BOE-A-1978-31229]

2. Asimismo, todos tienen derecho al Juez ordinario predeterminado por la ley, a la defensa y a la asistencia de letrado, a ser informados de la acusación formulada contra ellos, a un proceso público sin dilaciones indebidas y con todas las garantías, a utilizar los medios de prueba pertinentes para su defensa, a no declarar contra sí mismos, a no confesarse culpables y a la presunción de inocencia.
La ley regulará los casos en que, por razón de parentesco o de secreto profesional, no se estará obligado a declarar sobre hechos presuntamente delictivos. -/
def a24_2 : Apartado := ⟨"24", "24.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 25.1 [a25, BOE-A-1978-31229]

1. Nadie puede ser condenado o sancionado por acciones u omisiones que en el momento de producirse no constituyan delito, falta o infracción administrativa, según la legislación vigente en aquel momento. -/
def a25_1 : Apartado := ⟨"25", "25.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 25.2 [a25, BOE-A-1978-31229]

2. Las penas privativas de libertad y las medidas de seguridad estarán orientadas hacia la reeducación y reinserción social y no podrán consistir en trabajos forzados. El condenado a pena de prisión que estuviere cumpliendo la misma gozará de los derechos fundamentales de este Capítulo, a excepción de los que se vean expresamente limitados por el contenido del fallo condenatorio, el sentido de la pena y la ley penitenciaria. En todo caso, tendrá derecho a un trabajo remunerado y a los beneficios correspondientes de la Seguridad Social, así como al acceso a la cultura y al desarrollo integral de su personalidad. -/
def a25_2 : Apartado := ⟨"25", "25.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 25.3 [a25, BOE-A-1978-31229]

3. La Administración civil no podrá imponer sanciones que, directa o subsidiariamente, impliquen privación de libertad. -/
def a25_3 : Apartado := ⟨"25", "25.3", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 26 [a26, BOE-A-1978-31229]

Se prohíben los Tribunales de Honor en el ámbito de la Administración civil y de las organizaciones profesionales. -/
def a26 : Apartado := ⟨"26", "26", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.1 [a27, BOE-A-1978-31229]

1. Todos tienen el derecho a la educación. Se reconoce la libertad de enseñanza. -/
def a27_1 : Apartado := ⟨"27", "27.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.2 [a27, BOE-A-1978-31229]

2. La educación tendrá por objeto el pleno desarrollo de la personalidad humana en el respeto a los principios democráticos de convivencia y a los derechos y libertades fundamentales. -/
def a27_2 : Apartado := ⟨"27", "27.2", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.3 [a27, BOE-A-1978-31229]

3. Los poderes públicos garantizan el derecho que asiste a los padres para que sus hijos reciban la formación religiosa y moral que esté de acuerdo con sus propias convicciones. -/
def a27_3 : Apartado := ⟨"27", "27.3", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.4 [a27, BOE-A-1978-31229]

4. La enseñanza básica es obligatoria y gratuita. -/
def a27_4 : Apartado := ⟨"27", "27.4", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.5 [a27, BOE-A-1978-31229]

5. Los poderes públicos garantizan el derecho de todos a la educación, mediante una programación general de la enseñanza, con participación efectiva de todos los sectores afectados y la creación de centros docentes. -/
def a27_5 : Apartado := ⟨"27", "27.5", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.6 [a27, BOE-A-1978-31229]

6. Se reconoce a las personas físicas y jurídicas la libertad de creación de centros docentes, dentro del respeto a los principios constitucionales. -/
def a27_6 : Apartado := ⟨"27", "27.6", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.7 [a27, BOE-A-1978-31229]

7. Los profesores, los padres y, en su caso, los alumnos intervendrán en el control y gestión de todos los centros sostenidos por la Administración con fondos públicos, en los términos que la ley establezca. -/
def a27_7 : Apartado := ⟨"27", "27.7", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 27.8 [a27, BOE-A-1978-31229]

8. Los poderes públicos inspeccionarán y homologarán el sistema educativo para garantizar el cumplimiento de las leyes. -/
def a27_8 : Apartado := ⟨"27", "27.8", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 27.9 [a27, BOE-A-1978-31229]

9. Los poderes públicos ayudarán a los centros docentes que reúnan los requisitos que la ley establezca. -/
def a27_9 : Apartado := ⟨"27", "27.9", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 27.10 [a27, BOE-A-1978-31229]

10. Se reconoce la autonomía de las Universidades, en los términos que la ley establezca. -/
def a27_10 : Apartado := ⟨"27", "27.10", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 28.1 [a28, BOE-A-1978-31229]

1. Todos tienen derecho a sindicarse libremente. La ley podrá limitar o exceptuar el ejercicio de este derecho a las Fuerzas o Institutos armados o a los demás Cuerpos sometidos a disciplina militar y regulará las peculiaridades de su ejercicio para los funcionarios públicos. La libertad sindical comprende el derecho a fundar sindicatos y a afiliarse al de su elección, así como el derecho de los sindicatos a formar confederaciones y a fundar organizaciones sindicales internacionales o a afiliarse a las mismas. Nadie podrá ser obligado a afiliarse a un sindicato. -/
def a28_1 : Apartado := ⟨"28", "28.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 28.2 [a28, BOE-A-1978-31229]

2. Se reconoce el derecho a la huelga de los trabajadores para la defensa de sus intereses. La ley que regule el ejercicio de este derecho establecerá las garantías precisas para asegurar el mantenimiento de los servicios esenciales de la comunidad. -/
def a28_2 : Apartado := ⟨"28", "28.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 29.1 [a29, BOE-A-1978-31229]

1. Todos los españoles tendrán el derecho de petición individual y colectiva, por escrito, en la forma y con los efectos que determine la ley. -/
def a29_1 : Apartado := ⟨"29", "29.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.formaPeticion, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 29.2 [a29, BOE-A-1978-31229]

2. Los miembros de las Fuerzas o Institutos armados o de los Cuerpos sometidos a disciplina militar podrán ejercer este derecho sólo individualmente y con arreglo a lo dispuesto en su legislación específica. -/
def a29_2 : Apartado := ⟨"29", "29.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.formaPeticion, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 30.1 [a30, BOE-A-1978-31229]

1. Los españoles tienen el derecho y el deber de defender a España. -/
def a30_1 : Apartado := ⟨"30", "30.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 30.2 [a30, BOE-A-1978-31229]

2. La ley fijará las obligaciones militares de los españoles y regulará, con las debidas garantías, la objeción de conciencia, así como las demás causas de exención del servicio militar obligatorio, pudiendo imponer, en su caso, una prestación social sustitutoria. -/
def a30_2 : Apartado := ⟨"30", "30.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.objecion, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 30.3 [a30, BOE-A-1978-31229]

3. Podrá establecerse un servicio civil para el cumplimiento de fines de interés general. -/
def a30_3 : Apartado := ⟨"30", "30.3", .formalizado [``CE78.Derechos.cabeServicioCivil]⟩

/-- Art. 30.4 [a30, BOE-A-1978-31229]

4. Mediante ley podrán regularse los deberes de los ciudadanos en los casos de grave riesgo, catástrofe o calamidad pública. -/
def a30_4 : Apartado := ⟨"30", "30.4", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 31.1 [a31, BOE-A-1978-31229]

1. Todos contribuirán al sostenimiento de los gastos públicos de acuerdo con su capacidad económica mediante un sistema tributario justo inspirado en los principios de igualdad y progresividad que, en ningún caso, tendrá alcance confiscatorio. -/
def a31_1 : Apartado := ⟨"31", "31.1", .declarativo "Principios de contribución y justicia tributaria sin tipo ni umbral numérico."⟩

/-- Art. 31.2 [a31, BOE-A-1978-31229]

2. El gasto público realizará una asignación equitativa de los recursos públicos, y su programación y ejecución responderán a los criterios de eficiencia y economía. -/
def a31_2 : Apartado := ⟨"31", "31.2", .declarativo "Criterios de equidad, eficiencia y economía del gasto sin baremo constitucional."⟩

/-- Art. 31.3 [a31, BOE-A-1978-31229]

3. Sólo podrán establecerse prestaciones personales o patrimoniales de carácter público con arreglo a la ley. -/
def a31_3 : Apartado := ⟨"31", "31.3", .formalizado [``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 32.1 [a32, BOE-A-1978-31229]

1. El hombre y la mujer tienen derecho a contraer matrimonio con plena igualdad jurídica. -/
def a32_1 : Apartado := ⟨"32", "32.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 32.2 [a32, BOE-A-1978-31229]

2. La ley regulará las formas de matrimonio, la edad y capacidad para contraerlo, los derechos y deberes de los cónyuges, las causas de separación y disolución y sus efectos. -/
def a32_2 : Apartado := ⟨"32", "32.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 33.1 [a33, BOE-A-1978-31229]

1. Se reconoce el derecho a la propiedad privada y a la herencia. -/
def a33_1 : Apartado := ⟨"33", "33.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 33.2 [a33, BOE-A-1978-31229]

2. La función social de estos derechos delimitará su contenido, de acuerdo con las leyes. -/
def a33_2 : Apartado := ⟨"33", "33.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 33.3 [a33, BOE-A-1978-31229]

3. Nadie podrá ser privado de sus bienes y derechos sino por causa justificada de utilidad pública o interés social, mediante la correspondiente indemnización y de conformidad con lo dispuesto por las leyes. -/
def a33_3 : Apartado := ⟨"33", "33.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 34.1 [a34, BOE-A-1978-31229]

1. Se reconoce el derecho de fundación para fines de interés general, con arreglo a la ley. -/
def a34_1 : Apartado := ⟨"34", "34.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 34.2 [a34, BOE-A-1978-31229]

2. Regirá también para las fundaciones lo dispuesto en los apartados 2 y 4 del artículo 22. -/
def a34_2 : Apartado := ⟨"34", "34.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.aplicableAFundaciones, ``CE78.Derechos.cumpleControlJudicial]⟩

/-- Art. 35.1 [a35, BOE-A-1978-31229]

1. Todos los españoles tienen el deber de trabajar y el derecho al trabajo, a la libre elección de profesión u oficio, a la promoción a través del trabajo y a una remuneración suficiente para satisfacer sus necesidades y las de su familia, sin que en ningún caso pueda hacerse discriminación por razón de sexo. -/
def a35_1 : Apartado := ⟨"35", "35.1", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 35.2 [a35, BOE-A-1978-31229]

2. La ley regulará un estatuto de los trabajadores. -/
def a35_2 : Apartado := ⟨"35", "35.2", .formalizado [``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 36 [a36, BOE-A-1978-31229]

La ley regulará las peculiaridades propias del régimen jurídico de los Colegios Profesionales y el ejercicio de las profesiones tituladas. La estructura interna y el funcionamiento de los Colegios deberán ser democráticos. -/
def a36 : Apartado := ⟨"36", "36", .formalizado [``CE78.Derechos.cumpleDemocracia, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 37.1 [a37, BOE-A-1978-31229]

1. La ley garantizará el derecho a la negociación colectiva laboral entre los representantes de los trabajadores y empresarios, así como la fuerza vinculante de los convenios. -/
def a37_1 : Apartado := ⟨"37", "37.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 37.2 [a37, BOE-A-1978-31229]

2. Se reconoce el derecho de los trabajadores y empresarios a adoptar medidas de conflicto colectivo. La ley que regule el ejercicio de este derecho, sin perjuicio de las limitaciones que puedan establecer, incluirá las garantías precisas para asegurar el funcionamiento de los servicios esenciales de la comunidad. -/
def a37_2 : Apartado := ⟨"37", "37.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.suspensionGeneral, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 38 [a38, BOE-A-1978-31229]

Se reconoce la libertad de empresa en el marco de la economía de mercado. Los poderes públicos garantizan y protegen su ejercicio y la defensa de la productividad, de acuerdo con las exigencias de la economía general y, en su caso, de la planificación. -/
def a38 : Apartado := ⟨"38", "38", .formalizado [``CE78.Derechos.regimen]⟩

/-- Art. 39.1 [a39, BOE-A-1978-31229]

1. Los poderes públicos aseguran la protección social, económica y jurídica de la familia. -/
def a39_1 : Apartado := ⟨"39", "39.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 39.2 [a39, BOE-A-1978-31229]

2. Los poderes públicos aseguran, asimismo, la protección integral de los hijos, iguales éstos ante la ley con independencia de su filiación, y de las madres, cualquiera que sea su estado civil. La ley posibilitará la investigación de la paternidad. -/
def a39_2 : Apartado := ⟨"39", "39.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 39.3 [a39, BOE-A-1978-31229]

3. Los padres deben prestar asistencia de todo orden a los hijos habidos dentro o fuera del matrimonio, durante su minoría de edad y en los demás casos en que legalmente proceda. -/
def a39_3 : Apartado := ⟨"39", "39.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.asistenciaExigible]⟩

/-- Art. 39.4 [a39, BOE-A-1978-31229]

4. Los niños gozarán de la protección prevista en los acuerdos internacionales que velan por sus derechos. -/
def a39_4 : Apartado := ⟨"39", "39.4", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.internacional]⟩

/-- Art. 40.1 [a40, BOE-A-1978-31229]

1. Los poderes públicos promoverán las condiciones favorables para el progreso social y económico y para una distribución de la renta regional y personal más equitativa, en el marco de una política de estabilidad económica. De manera especial realizarán una política orientada al pleno empleo. -/
def a40_1 : Apartado := ⟨"40", "40.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 40.2 [a40, BOE-A-1978-31229]

2. Asimismo, los poderes públicos fomentarán una política que garantice la formación y readaptación profesionales; velarán por la seguridad e higiene en el trabajo y garantizarán el descanso necesario, mediante la limitación de la jornada laboral, las vacaciones periódicas retribuidas y la promoción de centros adecuados. -/
def a40_2 : Apartado := ⟨"40", "40.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 41 [a41, BOE-A-1978-31229]

Los poderes públicos mantendrán un régimen público de Seguridad Social para todos los ciudadanos, que garantice la asistencia y prestaciones sociales suficientes ante situaciones de necesidad, especialmente en caso de desempleo. La asistencia y prestaciones complementarias serán libres. -/
def a41 : Apartado := ⟨"41", "41", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 42 [a42, BOE-A-1978-31229]

El Estado velará especialmente por la salvaguardia de los derechos económicos y sociales de los trabajadores españoles en el extranjero y orientará su política hacia su retorno. -/
def a42 : Apartado := ⟨"42", "42", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 43.1 [a43, BOE-A-1978-31229]

1. Se reconoce el derecho a la protección de la salud. -/
def a43_1 : Apartado := ⟨"43", "43.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 43.2 [a43, BOE-A-1978-31229]

2. Compete a los poderes públicos organizar y tutelar la salud pública a través de medidas preventivas y de las prestaciones y servicios necesarios. La ley establecerá los derechos y deberes de todos al respecto. -/
def a43_2 : Apartado := ⟨"43", "43.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 43.3 [a43, BOE-A-1978-31229]

3. Los poderes públicos fomentarán la educación sanitaria, la educación física y el deporte. Asimismo facilitarán la adecuada utilización del ocio. -/
def a43_3 : Apartado := ⟨"43", "43.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 44.1 [a44, BOE-A-1978-31229]

1. Los poderes públicos promoverán y tutelarán el acceso a la cultura, a la que todos tienen derecho. -/
def a44_1 : Apartado := ⟨"44", "44.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 44.2 [a44, BOE-A-1978-31229]

2. Los poderes públicos promoverán la ciencia y la investigación científica y técnica en beneficio del interés general. -/
def a44_2 : Apartado := ⟨"44", "44.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 45.1 [a45, BOE-A-1978-31229]

1. Todos tienen el derecho a disfrutar de un medio ambiente adecuado para el desarrollo de la persona, así como el deber de conservarlo. -/
def a45_1 : Apartado := ⟨"45", "45.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 45.2 [a45, BOE-A-1978-31229]

2. Los poderes públicos velarán por la utilización racional de todos los recursos naturales, con el fin de proteger y mejorar la calidad de la vida y defender y restaurar el medio ambiente, apoyándose en la indispensable solidaridad colectiva. -/
def a45_2 : Apartado := ⟨"45", "45.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 45.3 [a45, BOE-A-1978-31229]

3. Para quienes violen lo dispuesto en el apartado anterior, en los términos que la ley fije se establecerán sanciones penales o, en su caso, administrativas, así como la obligación de reparar el daño causado. -/
def a45_3 : Apartado := ⟨"45", "45.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 46 [a46, BOE-A-1978-31229]

Los poderes públicos garantizarán la conservación y promoverán el enriquecimiento del patrimonio histórico, cultural y artístico de los pueblos de España y de los bienes que lo integran, cualquiera que sea su régimen jurídico y su titularidad. La ley penal sancionará los atentados contra este patrimonio. -/
def a46 : Apartado := ⟨"46", "46", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 47 [a47, BOE-A-1978-31229]

Todos los españoles tienen derecho a disfrutar de una vivienda digna y adecuada. Los poderes públicos promoverán las condiciones necesarias y establecerán las normas pertinentes para hacer efectivo este derecho, regulando la utilización del suelo de acuerdo con el interés general para impedir la especulación. La comunidad participará en las plusvalías que genere la acción urbanística de los entes públicos. -/
def a47 : Apartado := ⟨"47", "47", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 48 [a48, BOE-A-1978-31229]

Los poderes públicos promoverán las condiciones para la participación libre y eficaz de la juventud en el desarrollo político, social, económico y cultural. -/
def a48 : Apartado := ⟨"48", "48", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 49.1 [a49, BOE-A-2024-3099]

1. Las personas con discapacidad ejercen los derechos previstos en este Título en condiciones de libertad e igualdad reales y efectivas. Se regulará por ley la protección especial que sea necesaria para dicho ejercicio. -/
def a49_1 : Apartado := ⟨"49", "49.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 49.2 [a49, BOE-A-2024-3099]

2. Los poderes públicos impulsarán las políticas que garanticen la plena autonomía personal y la inclusión social de las personas con discapacidad, en entornos universalmente accesibles. Asimismo, fomentarán la participación de sus organizaciones, en los términos que la ley establezca. Se atenderán particularmente las necesidades específicas de las mujeres y los menores con discapacidad. -/
def a49_2 : Apartado := ⟨"49", "49.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.atencionParticular, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 50 [a50, BOE-A-1978-31229]

Los poderes públicos garantizarán, mediante pensiones adecuadas y periódicamente actualizadas, la suficiencia económica a los ciudadanos durante la tercera edad. Asimismo, y con independencia de las obligaciones familiares, promoverán su bienestar mediante un sistema de servicios sociales que atenderán sus problemas específicos de salud, vivienda, cultura y ocio. -/
def a50 : Apartado := ⟨"50", "50", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 51.1 [a51, BOE-A-1978-31229]

1. Los poderes públicos garantizarán la defensa de los consumidores y usuarios, protegiendo, mediante procedimientos eficaces, la seguridad, la salud y los legítimos intereses económicos de los mismos. -/
def a51_1 : Apartado := ⟨"51", "51.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 51.2 [a51, BOE-A-1978-31229]

2. Los poderes públicos promoverán la información y la educación de los consumidores y usuarios, fomentarán sus organizaciones y oirán a éstas en las cuestiones que puedan afectar a aquéllos, en los términos que la ley establezca. -/
def a51_2 : Apartado := ⟨"51", "51.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 51.3 [a51, BOE-A-1978-31229]

3. En el marco de lo dispuesto por los apartados anteriores, la ley regulará el comercio interior y el régimen de autorización de productos comerciales. -/
def a51_3 : Apartado := ⟨"51", "51.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 52 [a52, BOE-A-1978-31229]

La ley regulará las organizaciones profesionales que contribuyan a la defensa de los intereses económicos que les sean propios. Su estructura interna y funcionamiento deberán ser democráticos. -/
def a52 : Apartado := ⟨"52", "52", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.cumpleDemocracia, ``CE78.Derechos.Remisiones.ley]⟩

/-- Art. 53.1 [a53, BOE-A-1978-31229]

1. Los derechos y libertades reconocidos en el Capítulo segundo del presente Título vinculan a todos los poderes públicos. Sólo por ley, que en todo caso deberá respetar su contenido esencial, podrá regularse el ejercicio de tales derechos y libertades, que se tutelarán de acuerdo con lo previsto en el artículo 161, 1, a). -/
def a53_1 : Apartado := ⟨"53", "53.1", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.cumpleReserva]⟩

/-- Art. 53.2 [a53, BOE-A-1978-31229]

2. Cualquier ciudadano podrá recabar la tutela de las libertades y derechos reconocidos en el artículo 14 y la Sección primera del Capítulo segundo ante los Tribunales ordinarios por un procedimiento basado en los principios de preferencia y sumariedad y, en su caso, a través del recurso de amparo ante el Tribunal Constitucional. Este último recurso será aplicable a la objeción de conciencia reconocida en el artículo 30. -/
def a53_2 : Apartado := ⟨"53", "53.2", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.objecion]⟩

/-- Art. 53.3 [a53, BOE-A-1978-31229]

3. El reconocimiento, el respeto y la protección de los principios reconocidos en el Capítulo tercero informarán la legislación positiva, la práctica judicial y la actuación de los poderes públicos. Sólo podrán ser alegados ante la Jurisdicción ordinaria de acuerdo con lo que dispongan las leyes que los desarrollen. -/
def a53_3 : Apartado := ⟨"53", "53.3", .formalizado [``CE78.Derechos.regimen, ``CE78.Derechos.alegableComoPrincipio]⟩

/-- Art. 54 [a54, BOE-A-1978-31229]

Una ley orgánica regulará la institución del Defensor del Pueblo, como alto comisionado de las Cortes Generales, designado por éstas para la defensa de los derechos comprendidos en este Título, a cuyo efecto podrá supervisar la actividad de la Administración, dando cuenta a las Cortes Generales. -/
def a54 : Apartado := ⟨"54", "54", .formalizado [``CE78.Derechos.supervisionDefensor, ``CE78.Derechos.Remisiones.leyOrganica]⟩

/-- Art. 55.1 [a55, BOE-A-1978-31229]

1. Los derechos reconocidos en los artículos 17, 18, apartados 2 y 3, artículos 19, 20, apartados 1, a) y d), y 5, artículos 21, 28, apartado 2, y artículo 37, apartado 2, podrán ser suspendidos cuando se acuerde la declaración del estado de excepción o de sitio en los términos previstos en la Constitución. Se exceptúa de lo establecido anteriormente el apartado 3 del artículo 17 para el supuesto de declaración de estado de excepción. -/
def a55_1 : Apartado := ⟨"55", "55.1", .formalizado [``CE78.Derechos.suspensionGeneral]⟩

/-- Art. 55.2 [a55, BOE-A-1978-31229]

2. Una ley orgánica podrá determinar la forma y los casos en los que, de forma individual y con la necesaria intervención judicial y el adecuado control parlamentario, los derechos reconocidos en los artículos 17, apartado 2, y 18, apartados 2 y 3, pueden ser suspendidos para personas determinadas, en relación con las investigaciones correspondientes a la actuación de bandas armadas o elementos terroristas.
La utilización injustificada o abusiva de las facultades reconocidas en dicha ley orgánica producirá responsabilidad penal, como violación de los derechos y libertades reconocidos por las leyes. -/
def a55_2 : Apartado := ⟨"55", "55.2", .formalizado [``CE78.Derechos.suspensionIndividual, ``CE78.Derechos.responsabilidadPenal, ``CE78.Derechos.Remisiones.leyOrganica]⟩

def apartados : List Apartado :=
  [a10_1, a10_2, a11_1, a11_2, a11_3, a12, a13_1, a13_2, a13_3,
   a13_4, a14, a15, a16_1, a16_2, a16_3, a17_1, a17_2, a17_3,
   a17_4, a18_1, a18_2, a18_3, a18_4, a19, a20_1, a20_1_a, a20_1_b,
   a20_1_c, a20_1_d, a20_2, a20_3, a20_4, a20_5, a21_1, a21_2, a22_1,
   a22_2, a22_3, a22_4, a22_5, a23_1, a23_2, a24_1, a24_2, a25_1,
   a25_2, a25_3, a26, a27_1, a27_2, a27_3, a27_4, a27_5, a27_6,
   a27_7, a27_8, a27_9, a27_10, a28_1, a28_2, a29_1, a29_2, a30_1,
   a30_2, a30_3, a30_4, a31_1, a31_2, a31_3, a32_1, a32_2, a33_1,
   a33_2, a33_3, a34_1, a34_2, a35_1, a35_2, a36, a37_1, a37_2,
   a38, a39_1, a39_2, a39_3, a39_4, a40_1, a40_2, a41, a42,
   a43_1, a43_2, a43_3, a44_1, a44_2, a45_1, a45_2, a45_3, a46,
   a47, a48, a49_1, a49_2, a50, a51_1, a51_2, a51_3, a52,
   a53_1, a53_2, a53_3, a54, a55_1, a55_2]

end CE78.Texto.TituloI
