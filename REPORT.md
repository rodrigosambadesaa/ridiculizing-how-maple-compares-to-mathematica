# Ridiculizando *How Maple Compares to Mathematica*

Informe técnico sobre el folleto comercial de Maplesoft y reimplementación idiomática de sus ejemplos de Mathematica.

## Tesis

El documento de Maplesoft no es una comparación neutral. Compara Maple 17/18 con Mathematica 9/10, selecciona ejemplos favorables a Maple y presenta traducciones literales de Mathematica como si fueran código profesional.

Eso no demuestra que Mathematica sea peor. En varios apartados demuestra, como mucho, que una traducción mecánica de Maple a Wolfram Language produce código poco idiomático.

Maple puede ser excelente en ecuaciones diferenciales, enseñanza y determinadas tareas de ingeniería. Pero Mathematica ofrece una plataforma general más potente para programación simbólica, composición funcional, visualización, datos, aprendizaje automático, documentación, reproducibilidad y despliegue.

## 1. Hailstone: la traducción de Maple no es código Mathematica profesional

Maplesoft muestra esta versión:

~~~wl
HailstoneFP[n_] :=
  Drop[
    FixedPointList[
      If[# != 1,
        Which[
          Mod[#, 2] == 0, #/2,
          True, 3 # + 1
        ],
        1
      ] &, n
    ], -1
  ]
~~~

Aunque puede funcionar, es una mala muestra del lenguaje:

- Which[..., True, ...] es innecesario con solo dos casos.
- Mod[x, 2] == 0 se expresa idiomáticamente como EvenQ[x].
- FixedPointList incluye el punto fijo final y obliga a usar Drop.
- No se valida la entrada.
- La división ordinaria oculta que se desea una operación entera.
- La regla y la generación de la secuencia aparecen mezcladas.

Una versión profesional es:

~~~wl
ClearAll[collatzStep, hailstoneSequence];

collatzStep[n_Integer?Positive] :=
  If[EvenQ[n], Quotient[n, 2], 3 n + 1];

hailstoneSequence[n_Integer?Positive] :=
  NestWhileList[collatzStep, n, # =!= 1 &];

hailstoneSequence[13]
(* {13, 40, 20, 10, 5, 16, 8, 4, 2, 1} *)
~~~

La función incorporada NestWhileList expresa exactamente la operación matemática: aplicar una transformación mientras una condición siga siendo cierta.

Una versión procedural equivalente, útil para quienes prefieren estado explícito, sería:

~~~wl
ClearAll[hailstoneProcedural];

hailstoneProcedural[n_Integer?Positive] := Module[
  {x = n, sequence = {n}},
  While[x =!= 1,
    x = collatzStep[x];
    AppendTo[sequence, x]
  ];
  sequence
];
~~~

La cuestión profesional no es imitar la sintaxis de C o Maple, sino elegir la representación que mejor expresa el problema.

## 2. MyModule: una traducción defectuosa presentada como Mathematica

Maplesoft muestra:

~~~wl
MyModule[N_] := Module[{},
  If[3 < n,
    Print[1],
    Print[2]
  ];
  Return[1];
]
~~~

El ejemplo contiene problemas de la traducción, no limitaciones de Mathematica:

1. N es una función incorporada para obtener aproximaciones numéricas y no es un nombre de parámetro sensato.
2. El parámetro se llama N, pero la condición utiliza n. Los símbolos distinguen mayúsculas y minúsculas.
3. Module[{}] no localiza ninguna variable.
4. Return[1] al final es innecesario: la última expresión se devuelve automáticamente.
5. Print produce un efecto lateral en vez de devolver un resultado útil.
6. No hay validación de la entrada.

Una implementación limpia sería:

~~~wl
ClearAll[myProcedure];

myProcedure[x_Integer] :=
  If[x > 3, 1, 2];

myProcedure[4]
(* 1 *)

myProcedure[2]
(* 2 *)
~~~

Si se desea imprimir además del resultado:

~~~wl
ClearAll[myProcedureWithMessage];

myProcedureWithMessage[x_Integer] := Module[{result},
  result = If[x > 3, 1, 2];
  Print[result];
  result
];
~~~

Y se puede definir un mensaje para entradas incorrectas:

~~~wl
myProcedure[x_] := (
  Message[myProcedure::arg, HoldForm[x]];
  $Failed
) /; ! IntegerQ[x];

myProcedure::arg = "Se esperaba un entero; se recibió un argumento incorrecto.";
~~~

La crítica de Maple no puede atribuir a Mathematica el comportamiento de un programa que está mal traducido y mal diseñado.

## 3. El argumento del punto y coma está exagerado

El folleto mezcla el punto y coma interactivo, la supresión de salida y la separación de expresiones. Una función correctamente estructurada no necesita Return ni terminadores innecesarios:

~~~wl
ClearAll[describeInteger];

describeInteger[x_Integer] := Module[{},
  If[x > 3,
    Print[1],
    Print[2]
  ];
  1
]
~~~

El punto y coma separa expresiones del Module; no es un terminador obligatorio al estilo de C. La protección real se obtiene con patrones, mensajes y pruebas:

~~~wl
VerificationTest[describeInteger[4], 1]
VerificationTest[describeInteger[2], 1]
~~~

La ausencia de un aviso de compilador no es un defecto peculiar de Mathematica. Wolfram Language es un lenguaje simbólico e interpretado: la robustez se obtiene expresando dominios, contratos y tests.

## 4. Mathematica sí tiene interactividad programática

Maplesoft presenta Explore y GUIKit como si Mathematica careciera de una interfaz moderna. La forma idiomática es Manipulate:

~~~wl
Manipulate[
  Plot[Sin[a x], {x, 0, 2 Pi},
    PlotRange -> {-1, 1},
    PlotLabel -> Row[{"a = ", NumberForm[a, {3, 2}]}]
  ],
  {{a, 1, "frecuencia"}, 0.1, 5,
    Appearance -> "Labeled"}
]
~~~

Para interfaces reutilizables se combinan DynamicModule, Dynamic, Grid, Button, PopupMenu, LocatorPane y EventHandler. Para servicios se pueden usar APIFunction, FormFunction y CloudDeploy.

Ejemplo:

~~~wl
ClearAll[plotExplorer];

plotExplorer[] := Manipulate[
  Plot[{Sin[x], Cos[k x]}, {x, 0, 2 Pi},
    PlotLegends -> {"sin(x)", "cos(k x)"},
    PlotRange -> {-1, 1},
    ImageSize -> Large
  ],
  {{k, 1, "k"}, 1, 10, 1,
    Appearance -> "Labeled"}
]
~~~

La diferencia no es que un sistema tenga interactividad y el otro no. Mathematica hace que la interfaz sea código reproducible, versionable y componible.

## 5. Una respuesta más general no es una respuesta incorrecta

La ausencia de supuestos no es un defecto: evita afirmar algo que no se sabe.

~~~wl
FullSimplify[Sqrt[x^2]]
(* Abs[x] *)

FullSimplify[Sqrt[x^2], x > 0]
(* x *)
~~~

El resultado Abs[x] es correcto para una variable real sin hipótesis adicionales. Si se sabe que x es positiva:

~~~wl
Assuming[Element[x, Reals] && x > 0,
  FullSimplify[Sqrt[x^2]]
]
(* x *)
~~~

Para álgebra lineal:

~~~wl
FullSimplify[
  Norm[{a, b, c}],
  Element[{a, b, c}, Reals]
]
(* Sqrt[a^2 + b^2 + c^2] *)
~~~

Mathematica conserva la generalidad y permite declarar explícitamente el dominio pertinente.

## 6. Aritmética numérica

El folleto presenta la aritmética de precisión de Mathematica como una caja negra, pero omite la distinción entre números exactos, números de máquina, precisión arbitraria y algoritmos inestables.

Mathematica permite mantener la definición exacta y aproximarla al final:

~~~wl
exactValue = 1/3;
N[exactValue, 50]
~~~

Para una recurrencia:

~~~wl
ClearAll[stableSequence];

stableSequence[n_Integer?NonNegative, p_Integer?Positive : 80] :=
  N[NestList[(1 + #)/2 &, 1/3, n], p];
~~~

La precisión no convierte automáticamente un algoritmo inestable en estable, pero la separación entre exactitud, precisión y aproximación permite controlar cuándo se introduce el error numérico.

## 7. Los benchmarks históricos no prueban una superioridad universal

Un benchmark válido debe publicar versiones, hardware, sistema operativo, código completo, opciones, calentamiento del kernel, repeticiones, memoria y criterio de igualdad.

La forma moderna de medir en Mathematica es, por ejemplo:

~~~wl
RepeatedTiming[Expand[(x + y + z)^20];]
~~~

Y las implementaciones equivalentes deben compararse con una prueba de igualdad:

~~~wl
SameQ[
  Simplify[mapleStyleResult - mathematicaStyleResult],
  0
]
~~~

Un resultado de Maple 18 frente a Mathematica 10 es una fotografía histórica, no una prueba sobre las versiones actuales.

## 8. Por qué Mathematica puede ser mejor que Maple

### Lenguaje simbólico uniforme

En Wolfram Language todo es una expresión: datos, código, ecuaciones, gráficos y documentos comparten una representación estructural. Las reglas permiten transformar programas como datos:

~~~wl
HoldComplete[1 + x + x^2] // FullForm
~~~

### Composición y abstracción

Map, Apply, Fold, Nest, NestWhile, Cases, Select, Replace, AssociationMap y Query permiten expresar algoritmos sin gestionar estado innecesario. Esto es especialmente potente con árboles de expresiones, datos heterogéneos y transformaciones simbólicas.

### Integración de dominios

Un mismo notebook puede combinar álgebra, cálculo, ecuaciones diferenciales, estadística, datos geográficos, imágenes, redes, machine learning y gráficos interactivos, sin traducir continuamente los resultados entre programas.

### Visualización reproducible

Manipulate, DynamicModule, Dataset, Graph, GeoGraphics, Image y TimeSeries convierten análisis en artefactos ejecutables y auditables, no solo en capturas de pantalla.

### Documentación y descubrimiento

La documentación de Wolfram Research incluye ejemplos ejecutables, búsqueda semántica y páginas de función interconectadas. El descubrimiento de funciones forma parte de la productividad.

### Exactitud por defecto

2/3, Sqrt[2] y Pi son exactos. El usuario puede resolver y simplificar antes de introducir aproximaciones numéricas.

### Despliegue

El mismo lenguaje puede producir notebooks, informes, APIs, formularios, servicios en la nube y componentes compilados. La frontera entre prototipo matemático y aplicación es corta.

Estas son razones para preferir Mathematica como entorno general. No prueban que cada algoritmo simbólico, curso o integración CAD sea mejor en Mathematica.

## 9. Lo que Maple sí puede hacer mejor

Una crítica seria debe reconocer que Maple puede ser preferible en:

- notación de entrada para determinados estudiantes;
- tutores pedagógicos;
- algunas ecuaciones diferenciales y factorizaciones;
- ciertas integraciones de ingeniería;
- inspección del código de algunas bibliotecas.

Lo que no demuestra el folleto es que esas ventajas conviertan automáticamente a Maple en el mejor sistema para todos los usuarios.

## Conclusión

Cuando se sustituyen los ejemplos por código Mathematica profesional:

- Hailstone se convierte en una función validada y legible con NestWhileList.
- MyModule se revela como una mala traducción: confunde N con n, crea un Module vacío y emplea Return sin necesidad.
- Manipulate demuestra que Mathematica sí ofrece interactividad programática.
- Assuming y FullSimplify demuestran que una respuesta general no es una respuesta errónea.
- Los benchmarks de Maple 17/18 frente a Mathematica 9/10 dejan de ser evidencia sobre el software actual.

Maple puede ser la elección correcta en un contexto concreto. Pero para la expresividad de un lenguaje simbólico general, la composición de matemáticas y programación, la reproducibilidad y la amplitud del ecosistema, Mathematica no necesita traducciones torpes para defenderse: su código idiomático es más claro, general y reutilizable.

## Fuentes

- Maplesoft, [How Maple Compares to Mathematica](https://www.maplesoft.com/products/maple/compare/HowMapleComparestoMathematica.pdf).
- [Wolfram Language Documentation](https://reference.wolfram.com/language/).
- [Manipulate](https://reference.wolfram.com/language/ref/Manipulate.html).
- [NestWhileList](https://reference.wolfram.com/language/ref/NestWhileList.html).
- [FullSimplify](https://reference.wolfram.com/language/ref/FullSimplify.html).
