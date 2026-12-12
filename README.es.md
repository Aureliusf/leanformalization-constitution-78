# La Constitución española en Lean 4

[English](README.md) · [Hallazgos y pruebas](RESULTS.md) · [Cinco implementaciones](#cinco-implementaciones) · [Reproducir los resultados](#reproducir-los-resultados)

**¿Qué pasa si el Congreso debe esperar 48 horas para volver a votar y solo quedan 47 de plazo?**

Hemos formalizado reglas de la [Constitución española de 1978](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229) en Lean 4, un asistente de demostración. Queríamos saber en qué casos cumplir un artículo puede impedir que se cumpla otro. Cinco modelos de IA partieron del mismo [texto consolidado del BOE](source/README.md) y del mismo [proyecto inicial de Lean][base].

## Dos preguntas sobre un mismo plazo

<p align="center">
  <a href="assets/results/plazo.png"><img src="assets/results/plazo.png" width="390" alt="Un nuevo candidato no logra la mayoría absoluta cuando quedan 47 horas del plazo de dos meses. La segunda votación debe celebrarse 48 horas después, una hora fuera de plazo."></a>
  <a href="assets/results/disolucion.png"><img src="assets/results/disolucion.png" width="390" alt="Si el plazo de dos meses vence durante un estado de alarma y hay que disolver las Cortes de inmediato, el artículo 99.5 choca con el 116.5. Si la disolución puede esperar a que acabe la alarma, se cumplen ambos artículos."></a>
</p>

**¿Se puede convocar una votación tan tarde?** Según el [artículo 99][art99], el plazo de dos meses empieza con la primera votación de investidura. El plazo no vuelve a empezar cuando cambia el candidato. Supongamos que el siguiente candidato no logra la mayoría absoluta en su primera votación y solo quedan 47 horas. El artículo 99.3 exige volver a votar 48 horas después. [La segunda votación llegaría una hora tarde aunque todos votaran a favor][late]. Otra cuestión es si el Congreso puede convocar la primera votación de ese candidato tan cerca del límite.

**¿Puede esperar la disolución?** Si pasan dos meses sin que ningún candidato obtenga la confianza del Congreso, el artículo 99.5 obliga al rey a disolver ambas Cámaras y convocar elecciones. El [artículo 116.5][art116] prohíbe disolver el Congreso durante un estado de alarma. En [este ejemplo][dated], el plazo vence en pleno estado de alarma. Si el rey [debe actuar de inmediato][now], no puede cumplir ambos preceptos. Si [puede esperar a que termine la alarma][later], el conflicto desaparece.

Lean comprueba qué se deduce de las reglas y los supuestos del modelo. Una excepción omitida, un error de programación o una norma ajena al [alcance del proyecto](SCOPE.md) pueden cambiar el resultado. Los tribunales resuelven las disputas sobre la interpretación de la Constitución.

## Otros resultados

| Preceptos | Resultado y alcance |
|---|---|
| 99.5 | [Sin primera votación][clock] no empieza el plazo de dos meses. Por sí solo, ese plazo no limita la espera tras las elecciones. |
| 116.5, 168.1 y 169 | El artículo 169 prohíbe iniciar una reforma durante un estado de alarma, excepción o sitio. Supongamos que la revisión total ya está en marcha y que las Cámaras pueden aprobar el principio de revisión durante ese estado. Entonces [la disolución inmediata del artículo 168.1][emergency] choca con la prohibición del 116.5. |
| 115.3 y 168.1 | El [artículo 115.3](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229#a115) exige que pase un año entre disoluciones, salvo en el supuesto del artículo 99.5. Si ese plazo también se aplica a la revisión constitucional, [puede chocar con el artículo 168.1][year]. Si solo afecta a la disolución a propuesta del presidente del Gobierno, el conflicto desaparece. |
| 122.3 y 159.1 | Para alcanzar los tres quintos en un Congreso de 350 diputados hacen falta 210 votos. Aunque el resto vote a favor, [141 diputados pueden bloquear un nombramiento y 140 no][threshold]. |
| 168.2 | [Calcular los dos tercios en cada Cámara por separado o sumando ambas][pooled] puede cambiar el resultado. La prueba usa dos Cámaras de ejemplo para distinguir las dos lecturas. |

**¿Cómo puede ayudar a quien redacta una norma?** Se añade el borrador al modelo, se coteja el código con el texto y se repiten las pruebas. ¿Puede el Congreso cumplir todos los plazos? ¿Prohíbe otro artículo un trámite que la nueva norma exige? Un calendario como el del ejemplo puede revelar un conflicto que pasa inadvertido al revisar cada disposición por separado.

## Cinco implementaciones

Las cinco revisiones compilaron con Lean 4.36.0 y [superaron la auditoría de axiomas](RESULTS.md#verification). El nombre de cada modelo abre el código exacto que se comprobó. El [índice de resultados](RESULTS.md) reúne los hallazgos, los controles y las pruebas.

| Modelo | Resultados | Entradas marcadas como formalizadas | Invariantes | Reformas de prueba |
|---|---|---:|---:|---:|
| [GPT-6.3-Astra][astra] · [#7][p7] | [15 hallazgos](RESULTS.md#astra), entre ellos tres conflictos condicionados | 526 / 543 | 59 | 8 |
| [Fable 5.2][fable] · [#4][p4] | [63 observaciones](RESULTS.md#fable), objeciones y 207 citas verificadas | 343 / 426 | 324 | 20 |
| [Kimi K3.1 Pro][kimi] · [#6][p6] | [Cálculo de plazos y dos casos de disolución](RESULTS.md#kimi) | 554 / 568 | 19 | 12 |
| [Savant 1.4][savant] · [#3][p3] | [Lecturas alternativas y comprobaciones aritméticas](RESULTS.md#savant) en 13 secciones | 356 / 551 | 17 | 9 |
| [DeepSeek V4.1 Flash 1017][deepseek] · [#5][p5] | [22 controles entre artículos](RESULTS.md#deepseek), todos superados en el modelo vigente | 414 / 570 | 28 | 7 |

Cada proyecto dividió el texto de forma distinta, así que las cifras no permiten clasificar los modelos. Una entrada "formalizada" puede clasificar un derecho o describir un procedimiento completo. Un solo invariante puede agrupar varias comprobaciones. Los hallazgos se solapan y verificar una cita no aclara su alcance jurídico. Como también variaron la ayuda recibida y el número de revisiones, no sabemos si una ventana de contexto mayor supuso una ventaja.

<details>
<summary>Pruebas comunes de los programas</summary>

Usamos cambios ficticios para poner a prueba los programas. Los cinco detectaron que el Congreso no puede tener un mínimo de 500 escaños y un máximo de 100. Al subir de 12 a 13 el número de magistrados del Tribunal Constitucional sin ajustar el reparto de plazas, los programas detectaron entre uno y tres problemas distintos.

| Modelo | Problemas detectados en el TC | Etiqueta incorrecta en el art. 57 | Etiqueta incorrecta en el art. 17.2 |
|---|---:|---|---|
| GPT-6.3-Astra | 3 | Sin aviso | Detectó el límite y eligió la vía ordinaria |
| Fable 5.2 | 3 | Sin aviso | Sin aviso |
| Kimi K3.1 Pro | 1 | Detectó el error y mantuvo la vía agravada | Sin aviso |
| Savant 1.4 | 1 | [Deduce el artículo del cambio][typed] | Sin campo equivalente |
| DeepSeek V4.1 Flash 1017 | 2 | Sin aviso | Sin campo equivalente |

Las dos pruebas de etiqueta suprimían la preferencia sucesoria del artículo 57 o subían de 72 a 96 horas el plazo de detención del artículo 17.2. El cambio de fondo era idéntico en cada par. Donde la interfaz lo permitía, solo se cambió el artículo declarado al 69. "Sin aviso" indica que el programa pasó a la vía ordinaria sin advertir del fallo. En el Tribunal Constitucional se agrupan los avisos sobre un mismo problema. [Ver las pruebas en Lean y el recuento de declaraciones](RESULTS.md#verification).

</details>

## Reproducir los resultados

La rama `main` guarda el [modelo inicial de los artículos 167 y 168](CE78/Reforma.lean), el texto fuente del BOE y esta comparación. Cada una de las cinco implementaciones define su propia interfaz en Lean. Ejecuta estos comandos desde un clon completo con [la versión fijada de Lean](lean-toolchain) y Lake disponibles, o entra en el [entorno Nix](shell.nix) con `nix-shell`.

```sh
lake build
scripts/texto 99 116 168 169

# Extraer la revisión de Astra sin cambiar de rama.
run=$(mktemp -d)
git archive a269dfd | tar -x -C "$run"
(cd "$run" && lake build && lake exe ce78 tensiones)
```

| Revisión | Comando tras compilar esa revisión |
|---|---|
| `a269dfd` · Astra | `lake exe ce78 tensiones` |
| `f3abe61` · Fable | `lake exe ce78 hallazgos` |
| `d3a1fec` · Kimi | `lake env lean CE78/Conflictos.lean` y `lake env lean CE78/Gobierno.lean` |
| `6c9b16d` · Savant | `lake env lean CE78/Coherencia.lean` |
| `00eedc4` · DeepSeek | `lake exe ce78 consistencia` |

Los comandos `lake env lean` verifican los archivos indicados y pueden terminar sin mostrar ningún mensaje. Para compilar en remoto, ejecuta [`scripts/boat`](scripts/boat) desde la revisión que quieras comprobar.

[base]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/fb1cffba6ff56b86224af5a21fdf80690e09a45b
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
[typed]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Enmiendas/Base.lean#L82
[savant]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/6c9b16d5ca4126f95e20ea67158cae5c5a54958d
[p3]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/3
[fable]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/f3abe61de3ea25caed2a169400e94a37cb18a17c
[p4]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/4
[deepseek]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa
[p5]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/5
[kimi]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7
[p6]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/6
[astra]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/a269dfdacb91331ebb07dfaab5dfbdfd81f83705
[p7]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/7
