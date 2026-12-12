-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Modelo

namespace CE78.Texto.TituloIV

/-- Art. 97 [a97, BOE-A-1978-31229]

El Gobierno dirige la política interior y exterior, la Administración civil y militar y la defensa del Estado. Ejerce la función ejecutiva y la potestad reglamentaria de acuerdo con la Constitución y las leyes. -/
def a97 : Apartado := ⟨"97", "97", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 98.1 [a98, BOE-A-1978-31229]

1. El Gobierno se compone del Presidente, de los Vicepresidentes, en su caso, de los Ministros y de los demás miembros que establezca la ley. -/
def a98_1 : Apartado := ⟨"98", "98.1", .formalizado [``CE78.Cortes.composicionGobierno]⟩

/-- Art. 98.2 [a98, BOE-A-1978-31229]

2. El Presidente dirige la acción del Gobierno y coordina las funciones de los demás miembros del mismo, sin perjuicio de la competencia y responsabilidad directa de éstos en su gestión. -/
def a98_2 : Apartado := ⟨"98", "98.2", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 98.3 [a98, BOE-A-1978-31229]

3. Los miembros del Gobierno no podrán ejercer otras funciones representativas que las propias del mandato parlamentario, ni cualquier otra función pública que no derive de su cargo, ni actividad profesional o mercantil alguna. -/
def a98_3 : Apartado := ⟨"98", "98.3", .formalizado [``CE78.Cortes.actividadCompatible]⟩

/-- Art. 98.4 [a98, BOE-A-1978-31229]

4. La ley regulará el estatuto e incompatibilidades de los miembros del Gobierno. -/
def a98_4 : Apartado := ⟨"98", "98.4", .formalizado [``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 99.1 [a99, BOE-A-1978-31229]

1. Después de cada renovación del Congreso de los Diputados, y en los demás supuestos constitucionales en que así proceda, el Rey, previa consulta con los representantes designados por los Grupos políticos con representación parlamentaria, y a través del Presidente del Congreso, propondrá un candidato a la Presidencia del Gobierno. -/
def a99_1 : Apartado := ⟨"99", "99.1", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.candidatura]⟩

/-- Art. 99.2 [a99, BOE-A-1978-31229]

2. El candidato propuesto conforme a lo previsto en el apartado anterior expondrá ante el Congreso de los Diputados el programa político del Gobierno que pretenda formar y solicitará la confianza de la Cámara. -/
def a99_2 : Apartado := ⟨"99", "99.2", .formalizado [``CE78.Cortes.candidatura]⟩

/-- Art. 99.3 [a99, BOE-A-1978-31229]

3. Si el Congreso de los Diputados, por el voto de la mayoría absoluta de sus miembros, otorgare su confianza a dicho candidato, el Rey le nombrará Presidente. De no alcanzarse dicha mayoría, se someterá la misma propuesta a nueva votación cuarenta y ocho horas después de la anterior, y la confianza se entenderá otorgada si obtuviere la mayoría simple. -/
def a99_3 : Apartado := ⟨"99", "99.3", .formalizado [``CE78.Cortes.investidura, ``CE78.Cortes.titular]⟩

/-- Art. 99.4 [a99, BOE-A-1978-31229]

4. Si efectuadas las citadas votaciones no se otorgase la confianza para la investidura, se tramitarán sucesivas propuestas en la forma prevista en los apartados anteriores. -/
def a99_4 : Apartado := ⟨"99", "99.4", .formalizado [``CE78.Cortes.investidura, ``CE78.Cortes.procesoInvestidura]⟩

/-- Art. 99.5 [a99, BOE-A-1978-31229]

5. Si transcurrido el plazo de dos meses, a partir de la primera votación de investidura, ningún candidato hubiere obtenido la confianza del Congreso, el Rey disolverá ambas Cámaras y convocará nuevas elecciones con el refrendo del Presidente del Congreso. -/
def a99_5 : Apartado := ⟨"99", "99.5", .formalizado [``CE78.Cortes.resolverInvestidura, ``CE78.Cortes.puedeDisolver, ``CE78.Cortes.titular, ``CE78.Cortes.procesoInvestidura]⟩

/-- Art. 100 [a100, BOE-A-1978-31229]

Los demás miembros del Gobierno serán nombrados y separados por el Rey, a propuesta de su Presidente. -/
def a100 : Apartado := ⟨"100", "100", .formalizado [``CE78.Cortes.cambioMinistro, ``CE78.Cortes.titular]⟩

/-- Art. 101.1 [a101, BOE-A-1978-31229]

1. El Gobierno cesa tras la celebración de elecciones generales, en los casos de pérdida de la confianza parlamentaria previstos en la Constitución, o por dimisión o fallecimiento de su Presidente. -/
def a101_1 : Apartado := ⟨"101", "101.1", .formalizado [``CE78.Cortes.enFunciones]⟩

/-- Art. 101.2 [a101, BOE-A-1978-31229]

2. El Gobierno cesante continuará en funciones hasta la toma de posesión del nuevo Gobierno. -/
def a101_2 : Apartado := ⟨"101", "101.2", .formalizado [``CE78.Cortes.enFunciones]⟩

/-- Art. 102.1 [a102, BOE-A-1978-31229]

1. La responsabilidad criminal del Presidente y los demás miembros del Gobierno será exigible, en su caso, ante la Sala de lo Penal del Tribunal Supremo. -/
def a102_1 : Apartado := ⟨"102", "102.1", .formalizado [``CE78.Cortes.causaGobierno, ``CE78.Cortes.titular]⟩

/-- Art. 102.2 [a102, BOE-A-1978-31229]

2. Si la acusación fuere por traición o por cualquier delito contra la seguridad del Estado en el ejercicio de sus funciones, sólo podrá ser planteada por iniciativa de la cuarta parte de los miembros del Congreso, y con la aprobación de la mayoría absoluta del mismo. -/
def a102_2 : Apartado := ⟨"102", "102.2", .formalizado [``CE78.Cortes.causaGobierno]⟩

/-- Art. 102.3 [a102, BOE-A-1978-31229]

3. La prerrogativa real de gracia no será aplicable a ninguno de los supuestos del presente artículo. -/
def a102_3 : Apartado := ⟨"102", "102.3", .formalizado [``CE78.Cortes.causaGobierno]⟩

/-- Art. 103.1 [a103, BOE-A-1978-31229]

1. La Administración Pública sirve con objetividad los intereses generales y actúa de acuerdo con los principios de eficacia, jerarquía, descentralización, desconcentración y coordinación, con sometimiento pleno a la ley y al Derecho. -/
def a103_1 : Apartado := ⟨"103", "103.1", .declarativo "Principios de actuación administrativa sin procedimiento o umbral determinado."⟩

/-- Art. 103.2 [a103, BOE-A-1978-31229]

2. Los órganos de la Administración del Estado son creados, regidos y coordinados de acuerdo con la ley. -/
def a103_2 : Apartado := ⟨"103", "103.2", .formalizado [``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 103.3 [a103, BOE-A-1978-31229]

3. La ley regulará el estatuto de los funcionarios públicos, el acceso a la función pública de acuerdo con los principios de mérito y capacidad, las peculiaridades del ejercicio de su derecho a sindicación, el sistema de incompatibilidades y las garantías para la imparcialidad en el ejercicio de sus funciones. -/
def a103_3 : Apartado := ⟨"103", "103.3", .formalizado [``CE78.Cortes.accesoFuncionPublica, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 104.1 [a104, BOE-A-1978-31229]

1. Las Fuerzas y Cuerpos de seguridad, bajo la dependencia del Gobierno, tendrán como misión proteger el libre ejercicio de los derechos y libertades y garantizar la seguridad ciudadana. -/
def a104_1 : Apartado := ⟨"104", "104.1", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 104.2 [a104, BOE-A-1978-31229]

2. Una ley orgánica determinará las funciones, principios básicos de actuación y estatutos de las Fuerzas y Cuerpos de seguridad. -/
def a104_2 : Apartado := ⟨"104", "104.2", .formalizado [``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 105 [a105, BOE-A-1978-31229]

La ley regulará: -/
def a105 : Apartado := ⟨"105", "105", .formalizado [``CE78.Cortes.audiencia, ``CE78.Cortes.accesoArchivos, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 105.a [a105, BOE-A-1978-31229]

a) La audiencia de los ciudadanos, directamente o a través de las organizaciones y asociaciones reconocidas por la ley, en el procedimiento de elaboración de las disposiciones administrativas que les afecten. -/
def a105_a : Apartado := ⟨"105", "105.a", .formalizado [``CE78.Cortes.audiencia, ``CE78.Cortes.accesoArchivos, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 105.b [a105, BOE-A-1978-31229]

b) El acceso de los ciudadanos a los archivos y registros administrativos, salvo en lo que afecte a la seguridad y defensa del Estado, la averiguación de los delitos y la intimidad de las personas. -/
def a105_b : Apartado := ⟨"105", "105.b", .formalizado [``CE78.Cortes.audiencia, ``CE78.Cortes.accesoArchivos, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 105.c [a105, BOE-A-1978-31229]

c) El procedimiento a través del cual deben producirse los actos administrativos, garantizando, cuando proceda, la audiencia del interesado. -/
def a105_c : Apartado := ⟨"105", "105.c", .formalizado [``CE78.Cortes.audiencia, ``CE78.Cortes.accesoArchivos, ``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 106.1 [a106, BOE-A-1978-31229]

1. Los Tribunales controlan la potestad reglamentaria y la legalidad de la actuación administrativa, así como el sometimiento de ésta a los fines que la justifican. -/
def a106_1 : Apartado := ⟨"106", "106.1", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 106.2 [a106, BOE-A-1978-31229]

2. Los particulares, en los términos establecidos por la ley, tendrán derecho a ser indemnizados por toda lesión que sufran en cualquiera de sus bienes y derechos, salvo en los casos de fuerza mayor, siempre que la lesión sea consecuencia del funcionamiento de los servicios públicos. -/
def a106_2 : Apartado := ⟨"106", "106.2", .formalizado [``CE78.Cortes.indemnizacion]⟩

/-- Art. 107 [a107, BOE-A-1978-31229]

El Consejo de Estado es el supremo órgano consultivo del Gobierno. Una ley orgánica regulará su composición y competencia. -/
def a107 : Apartado := ⟨"107", "107", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.Reglas.reserva]⟩

def apartados : List Apartado :=
  [a97, a98_1, a98_2, a98_3, a98_4, a99_1, a99_2, a99_3, a99_4,
   a99_5, a100, a101_1, a101_2, a102_1, a102_2, a102_3, a103_1, a103_2,
   a103_3, a104_1, a104_2, a105, a105_a, a105_b, a105_c, a106_1, a106_2,
   a107]

end CE78.Texto.TituloIV
