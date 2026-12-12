# La Constitución española en Lean 4

[English](README.md) · [Hallazgos y pruebas](RESULTS.md) · [Cinco implementaciones](#cinco-implementaciones) · [Reproducir los resultados](#reproducir-los-resultados)

**¿Qué pasa si la segunda votación debe celebrarse 48 horas después de la primera y solo quedan 47 horas de plazo?**

Formalizamos en Lean, un asistente de demostración, reglas de la [Constitución española de 1978](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229). Queríamos encontrar casos en los que un plazo, una excepción o una obligación de un artículo condiciona el cumplimiento de otro. Las cinco implementaciones partieron del mismo [texto consolidado del BOE](source/README.md) y del mismo [proyecto de Lean][base].

## Dos preguntas sobre un mismo plazo

<p align="center">
  <a href="assets/results/plazo.png"><img src="assets/results/plazo.png" width="390" alt="Un nuevo candidato pierde su primera votación cuando quedan 47 horas. La segunda tocaría una hora después de vencer el plazo."></a>
  <a href="assets/results/disolucion.png"><img src="assets/results/disolucion.png" width="390" alt="Si hay que disolver las Cortes de inmediato durante la alarma, las dos reglas chocan. Si se puede esperar, es posible cumplir ambas."></a>
</p>

**¿Se puede convocar tan tarde la primera votación de otro candidato?** El [artículo 99][art99] cuenta los dos meses desde la primera votación de investidura. Si un candidato posterior no logra la mayoría absoluta en su primer intento, comienza otra espera de 48 horas. Si solo quedan 47, [la segunda votación llega tarde incluso por unanimidad][late]. La prueba establece qué ocurre con los plazos. La admisibilidad de ese calendario es una cuestión jurídica aparte.

**¿Puede esperar la disolución?** Si transcurren dos meses sin que ningún candidato obtenga la confianza del Congreso, el artículo 99.5 manda disolver ambas Cámaras. El [116.5][art116] prohíbe disolver el Congreso durante el estado de alarma. Un [ejemplo con fechas concretas][dated] hace coincidir ambos supuestos. Si se exige [actuar al vencer el plazo][now], ninguna opción satisface las dos reglas. Si se permite [esperar al fin de la alarma][later], desaparece el conflicto.

Lean comprueba qué se deduce de las reglas y los supuestos que se han formalizado. Si hay litigio, la interpretación jurídica corresponde a los tribunales. Una excepción omitida, un error al pasar el texto a código o una norma ajena al [alcance del proyecto](SCOPE.md) pueden cambiar el resultado.

## Otros resultados

| Preceptos | Resultado y alcance |
|---|---|
| 99.5 | [Sin primera votación][clock] no empieza el cómputo de los dos meses. Por sí solo, ese plazo no limita la espera desde las elecciones. |
| 116.5, 168.1 y 169 | El artículo 169 prohíbe iniciar una reforma durante un estado excepcional. Si una revisión total ya está en marcha y se puede aprobar su principio durante ese estado, [la disolución inmediata choca con la prohibición][emergency]. |
| 115.3 y 168.1 | [El límite de un año][year] plantea un conflicto si se aplica a la revisión constitucional. Si solo afecta a la disolución a propuesta del presidente del Gobierno, el conflicto desaparece. |
| 122.3 y 159.1 | En una Cámara de 350 miembros, si el resto vota a favor, [141 pueden impedir que una propuesta de nombramiento alcance los tres quintos y 140 no][threshold]. La prueba determina el umbral de bloqueo. |
| 168.2 | [Computar los dos tercios por separado o conjuntamente][pooled] puede cambiar el resultado. La prueba usa dos Cámaras hipotéticas para distinguir las lecturas. |

**Una aplicación para quien redacta normas.** Se incorpora una disposición al modelo y se repiten las comprobaciones. ¿Sigue dando tiempo a completar todos los trámites? ¿Puede un artículo obligar a hacer algo que otro prohíbe? Un ejemplo concreto permite revisar la interacción incluso cuando las dos reglas están muy alejadas en el texto. Para ello hay que traducir la disposición a Lean y cotejar esa traducción con el texto original.

## Cinco implementaciones

Las cinco revisiones compilaron con Lean 4.36.0 y [superaron la auditoría de axiomas](RESULTS.md#verification). El nombre de cada modelo enlaza al código exacto que se comprobó. El [índice de resultados](RESULTS.md) permite consultar los hallazgos, los controles y las pruebas.

| Modelo | Resultados | Entradas marcadas como formalizadas | Invariantes | Reformas de prueba |
|---|---|---:|---:|---:|
| [GPT-6.3-Astra][astra] · [#7][p7] | [15 hallazgos](RESULTS.md#astra), entre ellos tres conflictos condicionados | 526 / 543 | 59 | 8 |
| [Fable 5.2][fable] · [#4][p4] | [63 observaciones](RESULTS.md#fable), objeciones y 207 citas verificadas | 343 / 426 | 324 | 20 |
| [Kimi K3.1 Pro][kimi] · [#6][p6] | [Cálculo de plazos y dos casos de disolución](RESULTS.md#kimi) | 554 / 568 | 19 | 12 |
| [Savant 1.4][savant] · [#3][p3] | [Lecturas alternativas y comprobaciones aritméticas](RESULTS.md#savant) en 13 secciones | 356 / 551 | 17 | 9 |
| [DeepSeek V4.1 Flash 1017][deepseek] · [#5][p5] | [22 controles entre artículos](RESULTS.md#deepseek), todos superados en el modelo vigente | 414 / 570 | 28 | 7 |

Cada proyecto divide el texto de forma distinta. Una entrada formalizada puede remitir al régimen general de un derecho o implementar un procedimiento entero. Un invariante puede agrupar varios controles. Los hallazgos se solapan y verificar la literalidad de una cita no determina sus efectos jurídicos. También variaron la ayuda y las rondas de revisión, por lo que no se puede aislar el efecto del tamaño de la ventana de contexto.

<details>
<summary>Pruebas comunes de los programas</summary>

Son datos ficticios para probar el software. Los cinco programas detectaron que no se puede exigir un mínimo de 500 diputados y un máximo de 100. Cambiar de 12 a 13 el número de magistrados del Tribunal Constitucional sin adaptar el reparto puso de manifiesto diferencias entre los controles.

| Modelo | Problemas detectados en el TC | Etiqueta incorrecta en el art. 57 | Etiqueta incorrecta en el art. 17.2 |
|---|---:|---|---|
| GPT-6.3-Astra | 3 | Sin aviso | Detectó el límite y eligió la vía ordinaria |
| Fable 5.2 | 3 | Sin aviso | Sin aviso |
| Kimi K3.1 Pro | 1 | Detectó el error y mantuvo la vía agravada | Sin aviso |
| Savant 1.4 | 1 | [Deduce el artículo del cambio][typed] | Sin campo equivalente |
| DeepSeek V4.1 Flash 1017 | 2 | Sin aviso | Sin campo equivalente |

Las entradas de prueba suprimían una preferencia sucesoria (art. 57) o cambiaban un plazo de detención de 72 a 96 horas (art. 17.2). En cada par solo se sustituyó el artículo declarado por el 69, cuando la interfaz lo permitió. «Sin aviso» indica que el programa pasó a la vía ordinaria sin advertir del error. En el caso del Tribunal Constitucional se agrupan los avisos sobre un mismo problema. [Ver las pruebas en Lean y el recuento de declaraciones](RESULTS.md#verification).

</details>

## Reproducir los resultados

La rama `main` contiene el [modelo inicial de los artículos 167 y 168](CE78/Reforma.lean), la fuente y esta comparación. Cada implementación tiene su propia interfaz. Estos comandos se ejecutan desde un clon completo con [la versión fijada de Lean](lean-toolchain) y Lake disponibles. Ejecuta `nix-shell` para entrar en el [entorno Nix](shell.nix).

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

Los comandos `lake env lean` verifican los archivos y pueden terminar sin imprimir nada. Para compilar en remoto, ejecuta [`scripts/boat`](scripts/boat) desde la revisión que quieras comprobar.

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
