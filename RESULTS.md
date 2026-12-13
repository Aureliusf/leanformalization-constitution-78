# Índice de resultados · Results index

[English overview](README.md) · [Resumen en español](README.es.md) · [Run the tests / Ejecutar las pruebas](#verification)

The entries below keep each run's Spanish terminology and open the exact revision tested. The same legal question can show up in several runs. A checked quotation, a concrete counterexample and a proof over all valid inputs support different claims, and none of them settles what courts would decide.

Cada enlace abre la revisión exacta analizada. Una cita verificada acredita que unas palabras figuran en el texto. Un contraejemplo muestra un caso concreto. Un teorema general demuestra qué se sigue de sus hipótesis. Las listas se solapan y no deben sumarse como defectos jurídicos independientes ni leerse como una clasificación de modelos.

[GPT-6.3-Astra](#astra) · [Fable 5.2](#fable) · [Savant 1.4](#savant) · [Kimi K3.1 Pro](#kimi) · [DeepSeek V4.1 Flash 1017](#deepseek)

## Astra

Cada uno de los 15 resultados de `lake exe ce78 tensiones` incluye un enunciado y una demostración. La tabla resume en qué condiciones se cumple cada uno. [Contexto y límites de los ejemplos](#contexto).

| Artículos | Resultado del modelo | Prueba |
|---|---|---|
| 99.5 y 116.5 | El modelo reproduce un [debate previo][lopez]. Si la disolución debe ejecutarse al vencer el plazo, choca con la prohibición durante el estado excepcional. Aplazarla evita el choque. | [`conflicto99`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L65) |
| 116.5, 168.1 y 169 | Si se admite aprobar el principio de revisión durante un estado declarado tras la iniciativa, no cabe cumplir simultáneamente el mandato y la prohibición de disolver. | [`conflicto168`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L116) |
| 115.3 y 168.1 | Sin estado excepcional, la disolución antes del año plantea un conflicto si la limitación anual se aplica también a la revisión constitucional. | [`conflicto_anual_iff`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L130) |
| 99.1 a 99.5 | El plazo que comienza con la primera votación no limita por sí solo la espera desde la renovación del Congreso. | [`sin_cota_desde_renovacion`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L190) |
| 99.3 a 99.5 | La prueba supone que quedan 47 horas y exige esperar 48. Queda por demostrar si una secuencia de actos válidos permite llegar a ese punto. | [`ultimas_horas`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L201) |
| 116.2 y 116.3 | Si la prórroga autorizada de la alarma no hereda el límite inicial, el modelo admite prórrogas de duración arbitraria. | [`alarma_sin_cota`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L216) |
| 68.1, 122.3 y 159.1 | Si todos los demás votan a favor, un bloque superior a dos quintos impide alcanzar los tres quintos para las propuestas judiciales. | [`bloqueo_judicial_iff`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L94) |
| 69.2 y 69.3 | Los 17 escaños insulares no son un múltiplo de cuatro. El problema surge al exigir que el reparto insular conserve la cuota provincial. | [`islas_no_reparten_cupo`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L21) |
| 79.2 y 99.3 | Con 149 votos a favor, 148 en contra y tres abstenciones hay mayoría simple sin mayoría de los presentes. | [`simple_sin_mayoria_presentes`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L71) |
| 81.2 y 90.2 | Si se identifica el levantamiento del veto con la votación final de una ley orgánica, la mayoría simple puede resultar insuficiente. | [`veto_y_ley_organica`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L84) |
| 14 y 57.1 | En igualdad de línea y grado, el sexo puede alterar el orden sucesorio. La prueba deja abierta la interpretación del principio de igualdad. | [`preferencia_por_sexo`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L48) |
| 56.3, 64.1 y 65 | La lectura literal del refrendo distingue la distribución de la dotación y el nombramiento del personal de la Casa del Rey. | [`dos_actos_libres`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L57) |
| 14, 30.2, 53.2 y 168.1 | La igualdad y la objeción de conciencia cuentan con amparo sin que su reforma aislada active la vía agravada. | [`amparo_sin_blindaje`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L174) |
| 5, 167 y 168 | En el supuesto de prueba, dos pasos ordinarios permiten un cambio que exigiría la vía agravada si se tramitase de una vez. | [`dos_etapas`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L154) |
| 167 y 168.1 | Si solo se considera la afección directa, retirar la lista de protección abre la vía ordinaria para cada artículo antes protegido. La revisión total sigue la vía agravada. | [`alcance_doble_reforma`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L164) |

El [recuento de escenarios](https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Tensiones.lean#L44) cruza normalidad, alarma, excepción y sitio con tres intervalos desde la última disolución y dos lecturas del artículo 115.3. En 19 de las 24 combinaciones ninguna acción cumple ambas reglas. Ese recuento solo enumera casos del modelo y no mide probabilidades.

## Fable

El catálogo reúne 63 observaciones y comprueba la literalidad de 207 citas. En 44 casos el apoyo figura como "lectura". De los 19 marcados como Lean, 10 se apoyan en "citas" y 9 remiten a "teoremas" adicionales. Los títulos conservan la redacción de la rama, y cada enlace abre la objeción contra esa lectura. Son notas para revisión jurídica. Para consultar una ficha concreta, ejecuta `lake exe ce78 hallazgos <nombre>`.

### Contradicción

| Observación del catálogo | Apoyo |
|---|---|
| [El art. 116.5 prohíbe la disolución que los arts. 99.5 y 168.1 ordenan](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Contradicciones.lean#L15) | teoremas |
| [El art. 115.3 solo exceptúa el art. 99.5. La disolución del art. 168.1 queda vedada](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Contradicciones.lean#L37) | teoremas |
| [Una ley orgánica puede quedar fijada por mayoría simple tras las enmiendas del Senado](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Contradicciones.lean#L56) | teoremas |
| [El amparo es de cualquier ciudadano (art. 53.2) y de toda persona (art. 162.1 b)](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Contradicciones.lean#L75) | lectura |
| [Dos vías de control de un reglamento autonómico (arts. 153 c y 161.2)](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Contradicciones.lean#L93) | lectura |
| [Un tratado autorizado por mayoría simple puede modificar una ley orgánica](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Contradicciones.lean#L111) | lectura |
| [La libre circulación se suspende por el art. 55.1 y el art. 139.2 no admite obstáculos](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Contradicciones.lean#L129) | lectura |

### Remisión

| Observación del catálogo | Apoyo |
|---|---|
| [El art. 45.3 sanciona a quien viole el apartado que solo obliga a los poderes públicos](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Remisiones.lean#L14) | lectura |
| [La D.T. 3.ª atribuye al art. 143.2 una iniciativa de miembros que este no contiene](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Remisiones.lean#L31) | lectura |
| [La D.T. 2.ª remite a territorios sin Estatuto a la reforma prevista en el art. 148.2](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Remisiones.lean#L47) | lectura |
| [La D.T. 8.ª.3 aplica lo dispuesto sobre la edad para el voto, y nada lo dispone](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Remisiones.lean#L70) | lectura |
| [El art. 157.3 remite a competencias enumeradas donde el 157.1 enumera recursos](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Remisiones.lean#L89) | lectura |
| [El art. 59.2 remite al 59.1 y llama a los padres del Rey inhabilitado, no del heredero](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Remisiones.lean#L106) | lectura |
| [El art. 153 b) controla funciones delegadas. El art. 150.2 habla de transferir o delegar](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Remisiones.lean#L123) | lectura |

### Laguna

| Observación del catálogo | Apoyo |
|---|---|
| [El plazo de dos meses del art. 99.5 no empieza si no hay primera votación](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L15) | teoremas |
| [El art. 59.1 llama a la Regencia al padre o la madre sin orden entre ellos](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L34) | teoremas |
| [Los cinco años del art. 148.2 y los tres de la D.T. 7.ª c) no dicen desde cuándo](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L55) | lectura |
| [El art. 161.2 da cinco meses al Tribunal y no dice qué pasa si vencen en silencio](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L73) | lectura |
| [Disuelto el Senado, ningún órgano puede aprobar las medidas del art. 155](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L89) | teoremas |
| [El art. 155.1 presupone un Presidente que el texto solo exige a los Estatutos del 151](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L137) | lectura |
| [Ni el Consejo General del Poder Judicial ni el Tribunal Constitucional tienen prórroga](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L113) | lectura |
| [La Regencia por inhabilitación del Rey empieza por las Cortes y no tiene final](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L156) | lectura |
| [La tutela tras una abdicación en el supuesto del art. 60.1](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L173) | lectura |
| [La sesión conjunta del art. 74.1 no dice si vota como un cuerpo o por Cámaras](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L195) | lectura |
| [El Consejo de Ministros decide en seis preceptos y ninguno dice quién lo forma](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L221) | lectura |
| [El Gobierno cesa tras elecciones generales. La investidura se abre al renovar el Congreso](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L245) | lectura |
| [El art. 69.3 define la circunscripción por criterio abierto y reparte por lista cerrada](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L263) | lectura |
| [Las comisiones paritarias de los arts. 74.2 y 167.1 no tienen regla de decisión](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L283) | lectura |
| [El mandato de los Senadores cuenta desde su elección. Los del art. 69.5 son designados](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L302) | lectura |
| [El heredero jura al alcanzar la mayoría de edad. Quien hereda ya mayor no tiene momento](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L320) | lectura |
| [La moción de censura tiene espera mínima, no máxima, y mientras tanto impide disolver](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Lagunas.lean#L336) | lectura |

### Aritmética

| Observación del catálogo | Apoyo |
|---|---|
| [Cuatro Senadores en cada provincia (art. 69.2) y diecisiete en las islas (art. 69.3)](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Aritmetica.lean#L20) | teoremas |
| [Nueve años por miembro y renovación por tercios cada tres solo casan sin vacantes](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Aritmetica.lean#L39) | lectura |
| [Se pide representación proporcional donde solo hay un escaño que repartir](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Aritmetica.lean#L55) | lectura |

### Agotado

| Observación del catálogo | Apoyo |
|---|---|
| [La D.T. 8.ª.1 habilita a las Cámaras constituyentes hasta el 15 de junio de 1981](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Agotado.lean#L17) | lectura |
| [La D.T. 8.ª.2 da treinta días desde la promulgación al actual Presidente del Gobierno](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Agotado.lean#L33) | lectura |
| [La D.T. 9.ª regula las dos primeras renovaciones del Tribunal y anuncia su propio fin](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Agotado.lean#L48) | lectura |
| [La D.T. 3.ª difiere la iniciativa autonómica hasta las primeras elecciones locales](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Agotado.lean#L64) | lectura |
| [La D.T. 8.ª.3 no lleva fecha y cita un art. 69.3 que la reforma de 2026 reescribió](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Agotado.lean#L79) | lectura |
| [Tres transitorias y la D.A. 3.ª regulan órganos provisionales que la D.T. 7.ª disuelve](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Agotado.lean#L98) | lectura |

### Errata

| Observación del catálogo | Apoyo |
|---|---|
| [El art. 151 llama a sus divisiones apartado, número y párrafo, con los nombres cruzados](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L15) | citas |
| [El art. 136.1 dice gestión económica de Estado, sin artículo](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L33) | citas |
| [El art. 37.2 dice la ley que regule y las limitaciones que puedan establecer](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L62) | citas |
| [Concordancia de sujeto singular y verbo plural en el art. 116.6](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L47) | citas |
| [El art. 74.2 enumera tres casos y sigue con en ambos casos](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L131) | lectura |
| [El art. 168.2 pide dos tercios de ambas Cámaras donde el 168.1 dice de cada Cámara](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L92) | citas |
| [El art. 144 a) escribe comunidad autónoma en minúscula, única vez en el texto](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L113) | teoremas |
| [El art. 116.5 veda disolver con algunos estados declarados. El art. 169 dice alguno](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L77) | citas |
| [El art. 95.1 exige revisión constitucional, palabra que solo usa el art. 168.1](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L151) | lectura |
| [Derechos fundamentales designa un Capítulo en el art. 25.2 y un Título en el 94.1 c)](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L170) | lectura |
| [La regla general es mayoría de los presentes. Mayoría simple se usa y no se define](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L193) | lectura |
| [Régimen electoral general (art. 81.1) y Derecho electoral general (art. 86.1)](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L212) | citas |
| [La D.A. 1.ª dice dicho régimen foral sin haber mencionado ninguno](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L231) | lectura |
| [El art. 94.1 a) dice Tratados. Las letras b) a e) dicen Tratados o convenios](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L247) | lectura |
| [El art. 86.2 cuenta desde la promulgación del decreto-ley. Solo las leyes se promulgan](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L263) | lectura |
| [El órgano preautonómico recibe cinco nombres en cuatro disposiciones](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L280) | citas |
| [Asamblea legislativa y Asamblea Legislativa. Estatutos de autonomía y de Autonomía](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L300) | citas |
| [Concordancia de sujeto plural y pronombre singular en el art. 111.1](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Erratas.lean#L317) | citas |

### Asimetría

| Observación del catálogo | Apoyo |
|---|---|
| [El Congreso tiene plazo para elegirse y para ser convocado. El Senado, ninguno](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Asimetrias.lean#L14) | teoremas |
| [El art. 56.3 solo exceptúa del refrendo el art. 65.2. El 65.1 dice también libremente](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Asimetrias.lean#L35) | lectura |
| [El art. 168 blinda la Sección primera y no los artículos que la suspenden o garantizan](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Asimetrias.lean#L55) | lectura |
| [El trabajo remunerado del preso tiene amparo y art. 168. El derecho al trabajo, no](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Asimetrias.lean#L75) | lectura |
| [El tutor testamentario ha de ser español de nacimiento. Al Regente le basta ser español](https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Asimetrias.lean#L96) | lectura |

## Savant

El archivo de coherencia reúne 108 declaraciones de teoremas en 13 secciones, con consecuencias aritméticas, ejemplos y casos donde la tensión se resuelve. Cada enlace abre la sección completa.

| Sección | Teoremas | Ejemplo de lo que se comprueba |
|---|---:|---|
| [A. Aritmética institucional](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L20) | 12 | `tribunal_constitucional_cuadra` |
| [B. Mayorías](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L86) | 4 | `dos_tercios_implica_tres_quintos` |
| [C. Ambigüedades](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L110) | 2 | `lecturas_senado_difieren` |
| [D. Conflictos de deberes](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L125) | 4 | `no_se_obedece_a_los_dos` |
| [E. Conflictos aparentes](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L191) | 6 | `indulto_no_en_102` |
| [F. Igualdad y plazos](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L233) | 4 | `art14_57_incompatibles` |
| [G. Doble reforma](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L265) | 1 | `doble_reforma_paradoja` |
| [H. Asimetrías](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L275) | 5 | `senado_sin_techo` |
| [I. Cruces entre preceptos](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L325) | 14 | `diputado_senador_prohibido` |
| [J. Primera revisión](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L547) | 24 | `minoria_puede_decidir` |
| [K. Lecturas alternativas](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L852) | 9 | `catorce_amparo_sin_proteccion` |
| [L. Segunda revisión](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L953) | 15 | `garantias_fuera_de_168` |
| [M. Tercera revisión](https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L1101) | 8 | `sin_control_de_la_reforma` |

## Kimi

Para el artículo 99.5, Kimi evalúa fechas y votaciones concretas. Para el 168.1, parte del supuesto de que el estado excepcional comienza después de iniciarse la reforma. La tabla incluye también las pruebas sobre los requisitos de cada procedimiento.

| Resultado | Prueba |
|---|---|
| La investidura fallida y el veto a la disolución coinciden en la misma fecha. | [`conflicto_99_5_116_5`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L2795) |
| La revisión agravada exige la disolución durante un estado excepcional sobrevenido. | [`tension_art168_1_art116_5`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Conflictos.lean#L40) |
| Sin primera votación la investidura sigue pendiente. | [`investidura_sin_votacion_pendiente`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1173) |
| La primera votación válida es la cronológicamente más temprana. | [`primera_votacion_minima`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1270) |
| Con entradas válidas el modelo produce un resultado al vencer el plazo. | [`investiduraEn_resuelta`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1293) |
| El modelo rechaza una secuencia de intentos desordenada. | [`investiduraEn_desordenados`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1301) |
| El modelo detecta una votación indebida. | [`investiduraEn_votacion_indebida`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1312) |
| El Gobierno continúa en funciones en el supuesto del art. 101.2. | [`continuidad_gobierno`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1374) |
| La censura constructiva garantiza un candidato. | [`censura_constructiva`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1882) |
| Comprueba el plazo de presentación de mociones alternativas. | [`alternativa_tardia`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L1863) |
| Comprueba el intervalo entre disoluciones a propuesta del presidente. | [`disoluciones_separadas`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L2049) |
| Acota la duración del estado de excepción. | [`excepcion_vigente_acotada`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L2515) |
| Comprueba la autorización para prorrogar la alarma. | [`alarma_prorroga_autorizada`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L2524) |
| Comprueba los requisitos del estado de sitio. | [`sitio_vigente`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L2540) |

## DeepSeek

Los 22 controles registrados pasan sobre el texto modelado. La [prueba conjunta](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L206) cubre solo esos controles. Comprobar las mayorías de investidura, por ejemplo, no determina si cabe disolver el Congreso durante un estado de alarma.

| Control | Propiedad comprobada |
|---|---|
| [`suspension_55_excepcion`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L131) | Art. 55.1 · en excepción solo se suspenden los artículos enumerados. |
| [`suspension_55_sitio`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L134) | Art. 55.1 · en sitio solo se suspenden los artículos enumerados. |
| [`suspension_55_alarma`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L137) | Art. 55.1 · la alarma no suspende ningún derecho. |
| [`seccion_primera_amparo`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L140) | Arts. 15 a 29 y 53.2 · todos los derechos de la Sección 1.ª tienen amparo. |
| [`principios_sin_amparo`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L143) | Arts. 39 a 52 y 53.3 · los principios rectores no abren amparo. |
| [`amparo_solo_fundamentales`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L146) | Art. 53.2 · el amparo se limita a los fundamentales y al art. 30. |
| [`reserva_organica`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L149) | Art. 81.1 · la reserva de ley orgánica coincide con los fundamentales. |
| [`proteccion_168`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L152) | Art. 168.1 · las partes protegidas son exactamente 1 a 9, 15 a 29 y 56 a 65. |
| [`edades`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L155) | Arts. 12 y 68.5 · mayoría de edad y edad de voto coinciden. |
| [`tc_compone`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L158) | Art. 159.1 · los cupos del Tribunal Constitucional suman sus miembros. |
| [`cgpj_compone`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L161) | Art. 122.3 · los cupos del CGPJ suman sus vocales. |
| [`mayorias_en_orden`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L164) | Arts. 167 y 168 · el procedimiento agravado no es más débil. |
| [`investidura_en_orden`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L167) | Art. 99.3 · la segunda votación no exige más que la primera. |
| [`prorroga_excepcion`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L170) | Art. 116.3 · la prórroga de la excepción es de igual plazo. |
| [`senado_ceuta_melilla`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L173) | Art. 69.4 · Ceuta y Melilla eligen cuatro Senadores en total. |
| [`confianza_y_censura`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L176) | Arts. 112 y 113.1 · la censura exige más que la confianza. |
| [`ley_organica`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L179) | Art. 81.2 · la ley orgánica exige mayoría absoluta del Congreso. |
| [`veto_senado`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L182) | Art. 90.2 · el veto del Senado exige mayoría absoluta. |
| [`reglamentos`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L185) | Art. 72.1 · los Reglamentos se aprueban por mayoría absoluta. |
| [`mayorias_reforma_texto`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L188) | Arts. 167.1 y 168.1 · tres quintos y dos tercios. |
| [`mayorias_investidura_texto`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L191) | Art. 99.3 · absoluta en primera votación y simple en la segunda. |
| [`reforma_y_estados`](https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L194) | Art. 169 · la reforma se bloquea con un estado excepcional. |

## Verification

[English comparison](README.md#five-implementations) · [Comparación en español](README.es.md#cinco-implementaciones)

The first pair in each output gives the number of invariants that hold on the unedited model (`vigente`) and the size of its top-level invariant list. These synthetic edits test the checkers and propose no constitutional change. Run each block against its own revision after `lake build`. Save the block as `Probe.lean` in that checkout and run `lake env lean Probe.lean`. To reproduce the last column, append the shared axiom audit to the same file.

El primer par de cada salida indica cuántos invariantes se cumplen en el modelo sin cambios (`vigente`) y cuántos contiene la lista principal. Estas pruebas usan datos ficticios para evaluar los programas y no proponen ningún cambio constitucional. Tras compilar la revisión indicada, guarda su bloque en `Probe.lean` y ejecuta `lake env lean Probe.lean`. Para reproducir la última columna, añade al mismo archivo la auditoría común de axiomas que figura al final.

| Run | Named theorems · Teoremas | Examples · Ejemplos | Audited declarations · Declaraciones auditadas |
|---|---:|---:|---:|
| GPT-6.3-Astra | 83 | 40 | 1,014 |
| Fable 5.2 | 842 | 213 | 3,400 |
| Kimi K3.1 Pro | 374 | 112 | 1,900 |
| Savant 1.4 | 422 | 1 | 823 |
| DeepSeek V4.1 Flash 1017 | 237 | 0 | 1,027 |

The source count covers `theorem` declarations, including private helpers, and `example` blocks in `CE78/` outside `Texto*`. The audit checks every non-internal theorem declaration in the imported `CE78` namespace, including compiler-generated results. Every dependency stayed within `propext`, `Quot.sound` and `Classical.choice`. These counts do not measure legal completeness.

El recuento de código incluye los teoremas, también los privados, y los ejemplos de `CE78/` salvo los módulos `Texto*`. La auditoría revisa todas las declaraciones de teoremas no internas del espacio de nombres `CE78` importado, incluidas las que genera el compilador. Ninguna necesitó axiomas fuera de `propext`, `Quot.sound` y `Classical.choice`. Estas cifras no miden la exhaustividad jurídica.

<details>
<summary>Astra · a269dfd</summary>

```lean
import CE78
import Lean

open CE78

#eval ((invariantes.filter (fun i => i.cumple vigente)).length, invariantes.length)

def sucesion (n : Nat) : Enmienda :=
  ⟨"sucesion", .parcial [n], fun c => { c with derechos.corona.preferenciaVaron := false }⟩
def plazo (n : Nat) : Enmienda :=
  ⟨"plazo", .parcial [n], fun c => { c with derechos.derechos.horasDetencion := 96 }⟩
def imposible : Enmienda :=
  ⟨"congreso", .parcial [68], fun c => { c with cortes.minDiputados := 500, cortes.maxDiputados := 100 }⟩
def resumen (e : Enmienda) :=
  let r := comprobar vigente e
  (e.nombre, e.alcance, r.procedimiento, r.modifica168Por167, (r.propiedades.filter (·.resultado == .pierde)).map (·.nombre), r.contradicciones.map (·.nombre))
#eval (invariantes.length, coherencia.length, Enmiendas.catalogo.length)
#eval [sucesion 57, sucesion 69, plazo 17, plazo 69, imposible, Enmiendas.tribunalIncompleto, Enmiendas.proteger14, Enmiendas.total, Enmiendas.dobleReforma].map resumen
```

</details>

<details>
<summary>Fable · f3abe61</summary>

```lean
import Lean
import CE78

open CE78

#eval ((invariantes.filter (fun i => i.vale vigente)).length, invariantes.length)

def prueba (nombre : String) (n : Nat) : Enmienda :=
  { Enmiendas.sucesionSinPreferencia with nombre, alcance := .parcial [.art n] }
#eval IO.print (comprobar vigente (prueba "sucesion" 57)).toString
#eval IO.print (comprobar vigente (prueba "sucesion" 69)).toString
#eval IO.print (comprobar vigente { Enmiendas.congreso40 with aplica := fun c => { c with camaras.minDiputados := 500, camaras.maxDiputados := 100 } }).toString
#eval IO.print (comprobar vigente Enmiendas.art14Protegido).toString
#eval IO.print (comprobar vigente Enmiendas.tribunalTrece).toString
#eval (Hallazgos.hallazgos.filter fun h => h.prueba == .lean && h.teoremas.isEmpty).length
#eval (Hallazgos.hallazgos.filter fun h => h.prueba == .lean && h.clase == .errata).length
#eval (Hallazgos.hallazgos.filter fun h => h.prueba == .lean && h.clase == .contradiccion).length
#eval (Hallazgos.hallazgos.filter fun h => h.clase == .contradiccion).length
def cambioPlazo (n : Nat) : Enmienda :=
 { (prueba "plazo" n) with aplica := fun c => { c with tituloI.plazoDetencion.cantidad := 96 }}
#eval IO.print (comprobar vigente (cambioPlazo 17)).toString
#eval IO.print (comprobar vigente (cambioPlazo 69)).toString
```

</details>

<details>
<summary>Kimi · d3a1fec</summary>

```lean
import Lean
import CE78
import CE78.Enmiendas

open CE78

#eval ((invariantes.filter (fun i => i.evaluar vigente)).length, invariantes.length)

#eval campos.length
#eval Enmiendas.registradas.length
def sucesionPrueba (n : Nat) : Enmienda where
  nombre := "prueba"
  alcance := .parcial [n]
  aplicar c := {c with corona.preferencia := [.mayorAntesQueMenor]}
#eval comprobarVigente (sucesionPrueba 57) campos invariantes
#eval comprobarVigente (sucesionPrueba 69) campos invariantes
#eval comprobarVigente {Enmiendas.congresoContradictorio with alcance := .parcial [69]} campos invariantes
#eval comprobarVigente {Enmiendas.congresoContradictorio with aplicar := fun c => {c with cortes.diputadosMinimo := 500, cortes.diputadosMaximo := 100}} campos invariantes
#eval comprobarVigente {Enmiendas.congresoContradictorio with alcance := .parcial [159], aplicar := fun c => {c with tribunalConstitucional.miembros := 13}} campos invariantes
def cambioPlazo (n : Nat) : Enmienda :=
  { Enmiendas.congresoContradictorio with nombre := "plazo", alcance := .parcial [n], aplicar := fun c => { c with derechos.plazoDetencion.horas := 96 }}
#eval comprobarVigente (cambioPlazo 17) campos invariantes
#eval comprobarVigente (cambioPlazo 69) campos invariantes
#eval (vigente.derechos.plazoDetencion.horas, ((cambioPlazo 69).aplicar vigente).derechos.plazoDetencion.horas)
```

</details>

<details>
<summary>Savant · 6c9b16d</summary>

```lean
import Lean
import CE78

open CE78

#eval ((invariantes.filter (fun i => i.cumple vigente)).length, invariantes.length)

#eval enmiendas.length
#eval (Enmienda.mk "sucesion" [.varonPreferido false]).informe
#eval (Enmienda.mk "congreso" [.congresoMinimo 500, .congresoMaximo 100]).informe
#eval (Enmienda.mk "tc" [.tribunalConstitucionalTotal 13]).informe
```

</details>

<details>
<summary>DeepSeek · 00eedc4</summary>

```lean
import Lean
import CE78
import CE78.Enmiendas

open CE78

#eval ((invariantes.filter (fun i => i.cumple vigente)).length, invariantes.length)

def sucesionPrueba (n : Nat) : Reforma.Enmienda where
  nombre := "sucesion"
  descripcion := "Prueba de regresión"
  articulos := [n]
  edita c := {c with corona.preferenciaVaron := false}
#eval IO.println (Checker.comprobar (sucesionPrueba 57)).render
#eval IO.println (Checker.comprobar (sucesionPrueba 69)).render
#eval IO.println (Checker.comprobar { (sucesionPrueba 159) with nombre := "tc", edita := fun c => {c with constitucional.miembros := 13} }).render
#eval IO.println (Checker.comprobar { (sucesionPrueba 68) with nombre := "congreso", edita := fun c => {c with cortes.diputadosMin := 500, cortes.diputadosMax := 100} }).render
```

</details>

<details>
<summary>Shared axiom audit · Auditoría común de axiomas</summary>

```lean
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let permitidos := [``propext, ``Quot.sound, ``Classical.choice]
  let mut total := 0
  let mut malos : Array (Name × List Name) := #[]
  for (n, ci) in env.constants.toList do
    if (`CE78).isPrefixOf n && ci matches .thmInfo _ && !n.isInternal then
      total := total + 1
      let axs ← liftCoreM (collectAxioms n)
      let extra := axs.toList.filter (!permitidos.contains ·)
      if !extra.isEmpty then malos := malos.push (n, extra)
  for (n, extra) in malos do
    logError m!"{n} depende de {extra}"
  if malos.isEmpty then
    logInfo m!"{total} teoremas, solo axiomas estándar"
```

</details>

## Contexto

The [47-hour example][late] assumes a starting state. The proof checks the arithmetic from there. Establishing reachability would require a sequence of permitted steps from the initial state. For Articles 99.5 and 116.5, [López Basaguren (2021)][lopez] reviews the earlier debate, including Cruz Villalón (1984) and Bar Cendón (1989). The models let us compare assumptions about when dissolution must happen.

El [ejemplo de las 47 horas][late] parte de un estado supuesto. Para demostrar que se puede llegar a él habría que construir una secuencia de actuaciones válidas desde el estado inicial. Sobre los artículos 99.5 y 116.5, [López Basaguren (2021)][lopez] recoge el debate entre las lecturas de Cruz Villalón (1984) y Bar Cendón (1989). Los modelos permiten comparar distintos supuestos sobre el momento de la disolución.

<details>
<summary>Model assumptions and diagrams · Supuestos y diagramas</summary>

[Article 99][art99] and [Article 116][art116] · [Calendar example][dated] · [Immediate dissolution][now] · [Deferred dissolution][later]

[Plazo de investidura][clock] · [Revisión durante un estado excepcional][emergency] · [Artículo 115.3](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229#a115) y [plazo de un año][year] · [Votos de bloqueo][threshold] · [Cómputo de mayorías][pooled]

[Timeline in English](assets/results/deadline.png) · [Dissolution in English](assets/results/dissolution.png) · [Plazo en español](assets/results/plazo.png) · [Disolución en español](assets/results/disolucion.png)

</details>

[lopez]: https://legal.legebiltzarra.eus/es/article/download/4104/4586
[art99]: https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229#a99
[art116]: https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229#a116
[late]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Contrastes.lean#L201
[dated]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Gobierno.lean#L2795
[now]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L65
[later]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L76
[clock]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Pruebas.lean#L139
[emergency]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L116
[year]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L130
[threshold]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Tensiones.lean#L50
[pooled]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L587
