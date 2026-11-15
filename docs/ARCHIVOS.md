# Qué es cada archivo

Lista de los archivos de código de YupanaPay y para qué sirve cada uno.
La descripción sale del comentario `// Qué hace:` que está al inicio de cada archivo.
Claude actualiza este documento cuando se agrega, quita o cambia el propósito de un archivo.

## Arranque

Carpeta: `lib/`

| Archivo | Qué hace |
|---|---|
| `app.dart` | Configura la app (tema claro/oscuro, idioma español y navegación). |
| `main.dart` | Punto de arranque de la app. Enciende Riverpod y abre YupanaPay. |

## Tema y medidas (colores, tipografía, espacios)

Carpeta: `lib/core/tema/`

| Archivo | Qué hace |
|---|---|
| `app_colores.dart` | Define los TOKENS DE COLOR de YupanaPay (modo claro y modo oscuro). Todas las pantallas leen los colores desde aquí con `context.colores`. |
| `app_medidas.dart` | Define los TOKENS DE ESPACIADO, radios y tamaños mínimos de la app. |
| `app_tema.dart` | Arma el TEMA de Flutter (Material 3) con la paleta, la tipografía Nunito y el estilo de los botones. Sirve para modo claro y modo oscuro. |

## Utilidades

Carpeta: `lib/core/utilidades/`

| Archivo | Qué hace |
|---|---|
| `formato.dart` | Da formato a montos ("S/ 25.50") y fechas en español ("Lunes 10 de noviembre"). |

## Datos

Carpeta: `lib/datos/`

| Archivo | Qué hace |
|---|---|
| `datos_ejemplo.dart` | Crea las categorías y unos 34 movimientos FICTICIOS para ver la app funcionando. Las fechas se calculan hacia atrás desde hoy, así siempre hay datos de dos meses. |
| `repositorio_ejemplo.dart` | Versión de MUESTRA del repositorio. Guarda todo en la memoria del celular mientras la app está abierta (al cerrarla, vuelve a los datos de ejemplo). |
| `repositorio_finanzas.dart` | Es el "contrato" de datos de la app. Las pantallas SOLO hablan con estas funciones; nunca saben si detrás hay datos de ejemplo o la base de datos real. |

## Dominio (modelos y cálculos)

Carpeta: `lib/dominio/`

| Archivo | Qué hace |
|---|---|
| `calculos.dart` | Todos los CÁLCULOS financieros (totales, por categoría, comparación de meses, tendencia). No dibuja nada: solo recibe movimientos y devuelve números. Tiene pruebas en test/calculos_test.dart. |
| `modelos.dart` | Define QUÉ ES un movimiento y una categoría (los "moldes" de los datos). |

## Estado

Carpeta: `lib/ui/estado/`

| Archivo | Qué hace |
|---|---|
| `proveedores.dart` | Guarda el ESTADO de la app con Riverpod (movimientos, categorías y ajustes) y avisa a las pantallas cuando algo cambia para que se redibujen. |

## Navegación

Carpeta: `lib/ui/navegacion/`

| Archivo | Qué hace |
|---|---|
| `rutas.dart` | Define las RUTAS (qué pantalla se abre con cada dirección) usando go_router y el "armazón" que mantiene fija la barra inferior. |

## Componentes reutilizables

Carpeta: `lib/ui/componentes/`

| Archivo | Qué hace |
|---|---|
| `avisos.dart` | Avisos cortos en la parte baja de la pantalla (toasts), el check verde animado al guardar y el diálogo de confirmación antes de eliminar. |
| `barra_navegacion.dart` | Barra inferior fija (estilo Yape) con Inicio, Historial, el botón central "+" para agregar un movimiento, Estadísticas y Ajustes. |
| `botones.dart` | Botones base de la app (principal y secundario), grandes y con una pequeña animación al tocarlos. |
| `campo_texto.dart` | Campo de texto base (input) con etiqueta, pista y mensaje de error. |
| `chips.dart` | Chip (pastilla) para elegir opciones y filtros, y una hoja inferior para escoger una opción de una lista. |
| `didacticos.dart` | Piezas DIDÁCTICAS: estado vacío con ilustración, explicación de primera vez, botón "ⓘ" de ayuda y la tarjeta de "dato didáctico". |
| `esqueleto.dart` | "skeletons": bloques grises que laten mientras cargan los datos, para que se entienda qué va a aparecer (en vez de solo un círculo girando). |
| `exportar_excel.dart` | Hoja para "Exportar a Excel": deja elegir el rango de fechas y qué hojas incluir. En la Fase 0 muestra las opciones pero todavía no crea el archivo. |
| `movimiento_widgets.dart` | Ícono de categoría (con fondo suave) y la fila de un movimiento en las listas. |
| `tarjeta.dart` | Tarjeta base (esquinas de 16 px, borde suave y sombra muy ligera) y el marco que centra el contenido en pantallas grandes. |

## Pantallas

Carpeta: `lib/ui/pantallas/`

| Archivo | Qué hace |
|---|---|
| `agregar_movimiento_pantalla.dart` | Pantalla para AGREGAR (o editar) un gasto o un ingreso: monto grande, categoría en cuadrícula, fecha, método de pago y nota. |
| `ajustes_pantalla.dart` | Pantalla de AJUSTES: tu nombre, categorías, fuentes de datos y permisos, seguridad, exportar a Excel, respaldo, modo oscuro, tutorial e información. |
| `estadisticas_pantalla.dart` | Pantalla de ESTADÍSTICAS: selector Semana/Mes/Año, dona por categoría, barras con tendencia, comparación de los dos últimos meses, calendario de calor, resumen por método de pago y banco, y tarjetas con datos clave. |
| `graficos.dart` | Los GRÁFICOS interactivos de Estadísticas: dona por categoría, barras con línea de tendencia, comparación de los dos últimos meses y calendario de calor. |
| `historial_pantalla.dart` | Pantalla de HISTORIAL: lista de movimientos agrupada por día, con buscador, filtros, total del período, detalle para editar o eliminar y exportar a Excel. |
| `inicio_pantalla.dart` | Pantalla de INICIO: saludo, tarjeta con lo gastado en el mes, mini resumen, accesos rápidos y los últimos 5 movimientos. |
| `onboarding_pantalla.dart` | BIENVENIDA de primer ingreso, en 5 pasos: nombre, moneda e ingreso, bancos, PIN y huella, y explicación de permisos. Al terminar abre el tutorial. |
| `proximamente_pantalla.dart` | Pantalla "Próximamente" para las secciones que se construyen en fases siguientes. Explica qué hará cada una y en qué fase llega. |
| `sistema_diseno_pantalla.dart` | Muestra el SISTEMA DE DISEÑO de YupanaPay en una sola pantalla: colores, tipografía, espaciado y componentes base. Se abre desde Ajustes. |
| `tutorial_pantalla.dart` | TUTORIAL de 4 diapositivas deslizables (qué hace la app, cómo agregar un movimiento, cómo ver estadísticas y cómo exportar a Excel). |

## Pruebas

Carpeta: `test/`

| Archivo | Qué hace |
|---|---|
| `calculos_test.dart` | Pruebas automáticas de los cálculos financieros (totales, categorías, comparación de meses, disponible por día y tendencia). |
| `widget_test.dart` | Pruebas automáticas del formato de montos y fechas. (Se llama widget_test.dart para reemplazar la prueba de ejemplo de Flutter.) |

## Otros archivos

| Archivo o carpeta | Qué es |
|---|---|
| `pubspec.yaml` | Lista de paquetes que usa la app y su versión. |
| `pubspec.lock` | Versiones exactas de los paquetes instalados (lo genera Flutter). |
| `analysis_options.yaml` | Reglas de revisión del código (lo genera Flutter). |
| `android/` | Proyecto Android generado por Flutter. Aquí irá el código Kotlin desde la Fase 2. |
| `assets/google_fonts/` | Lugar opcional para los archivos de la tipografía Nunito. |
| `README.md` | Presentación del proyecto. |
| `GUIA_PASO_A_PASO.md` | Guía de instalación y lista de revisión de la Fase 0 (Parte F). |
| `docs/CAMBIOS.md` | Registro de cada modificación. |
| `docs/PENDIENTES.md` | Lo que falta, por fases. |
