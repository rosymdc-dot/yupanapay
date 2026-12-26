# Qué es cada archivo

Lista de los archivos de código de YupanaPay y para qué sirve cada uno.
La descripción sale del comentario `// Qué hace:` que está al inicio de cada archivo.
Claude actualiza este documento cuando se agrega, quita o cambia el propósito de un archivo.

## Arranque

Carpeta: `lib/`

| Archivo | Qué hace |
|---|---|
| `app.dart` | Configura la app (tema claro/oscuro, idioma español, navegación y bloqueo con PIN). |
| `segundo_plano.dart` | Lo que la app hace SIN abrirse: anota los avisos en espera y lo respondido en las notificaciones; si está encendido, también los correos nuevos, cierra la base de datos y avisa que terminó. |
| `main.dart` | Punto de arranque de la app. Abre la base de datos cifrada, lee los ajustes guardados (nombre, modo oscuro, PIN, si ya viste la bienvenida) y recién entonces abre YupanaPay. |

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
| `registro.dart` | Escribe una línea en el registro técnico cuando algo falla: solo qué falló y la clase de error, nunca el contenido (por privacidad). |
| `formato.dart` | Da formato a montos ("S/ 25.50") y fechas en español ("Lunes 10 de noviembre"). |

## Datos

Carpeta: `lib/datos/`

| Archivo | Qué hace |
|---|---|
| `almacen_seguro.dart` | La ÚNICA forma de abrir el almacén seguro de Android, donde viven la clave de la base y la contraseña del correo. Apaga la opción que borraba todo ante un error de lectura. |
| `catalogo_iconos.dart` | Lista de ÍCONOS que puede tener una categoría. En la base de datos se guarda solo el nombre corto del ícono (por ejemplo "comida") y aquí se convierte en el dibujo. Así la app puede crecer sin romper los datos ya guardados. |
| `categorias_iniciales.dart` | Las CATEGORÍAS con las que empieza la app la primera vez que se abre. Se copian a la base de datos una sola vez; después el usuario manda. |
| `datos_ejemplo.dart` | Crea las categorías y unos 34 movimientos FICTICIOS para ver la app funcionando. Las fechas se calculan hacia atrás desde hoy, así siempre hay datos de dos meses. |
| `exportador_excel.dart` | Arma el archivo de EXCEL (.xlsx) con tus movimientos. Recibe los movimientos y las categorías y devuelve el archivo listo, con una hoja por cada tema: Movimientos, Resumen mensual, Comparación mensual y Por categoría. No dibuja nada ni toca la base de datos. |
| `cliente_correo.dart` | Se conecta al correo de Gmail (con la "contraseña de aplicación") y trae SOLO los correos de Yape y del Banco de la Nación. Abre el buzón en modo "solo lectura": no borra, no mueve ni marca nada como leído. Los trae por tandas y recuerda hasta cuál leyó. También guarda esa contraseña en el almacén cifrado del celular. |
| `puente_avisos.dart` | Es el PUENTE entre la app (Dart) y la parte nativa de Android (Kotlin) que escucha las notificaciones. Sirve para preguntar si el permiso está dado, abrir los ajustes del celular para darlo, recoger los avisos que llegaron, y mostrar la pregunta "¿En qué fue?" y leer lo que se respondió. |
| `registrador_avisos.dart` | REGISTRA un aviso. Recibe el texto de una notificación, lo pasa por los lectores y aplica las reglas: si está repetido no hace nada; si no se entiende lo guarda en "Mensajes que no entendí"; si se entiende crea el movimiento "por revisar" (marcado "entre mis cuentas" si el dinero viene del dueño), y si es la otra mitad de una operación ya registrada, los une en uno solo. También reconoce el correo de un pago con Yape que la persona ya había anotado a mano. |
| `repositorio_aprendizaje.dart` | Guarda y lee las categorías que la PERSONA eligió con su dedo, para que la app las proponga la próxima vez. |
| `texto_de_correo.dart` | Convierte un correo que viene "con diseño" (en HTML, el lenguaje de las páginas web) en texto simple, como el que se ve al leerlo. Los lectores de correos trabajan sobre ese texto simple. |
| `repositorio_ciclo.dart` | Guarda y lee el CICLO de depósito y sus RESERVAS (plata apartada). |
| `repositorio_copias.dart` | Guarda la respuesta a "¿Es el mismo pago?": junta los dos movimientos o los deja como dos. |
| `repositorio_drift.dart` | Versión REAL del repositorio. Lee y escribe los movimientos y las categorías en la base de datos cifrada del celular, así nada se pierde al cerrar la app. También guarda el archivo de Excel cuando se pide exportar. |
| `repositorio_ejemplo.dart` | Versión de MUESTRA del repositorio. Guarda todo en la memoria del celular mientras la app está abierta (al cerrarla, vuelve a los datos de ejemplo). |
| `repositorio_finanzas.dart` | Es el "contrato" de datos de la app. Las pantallas SOLO hablan con estas funciones; nunca saben si detrás hay datos de ejemplo o la base de datos real. |
| `repositorio_planes.dart` | Guarda y lee en la base de datos cifrada los GASTOS FIJOS, los PRESUPUESTOS y las METAS DE AHORRO (Fase 4). |
| `repositorio_preferencias.dart` | Guarda y lee los AJUSTES sueltos de la app (nombre, modo oscuro, si ya viste la bienvenida, la huella del PIN...) en la base de datos cifrada, como pares "clave = valor". |
| `servicio_biometria.dart` | Habla con el LECTOR DE HUELLA y con el bloqueo del propio celular (patrón, PIN o contraseña del teléfono). La app nunca ve tu huella: solo le pregunta a Android "¿es el dueño?" y recibe un sí o un no. |

## Base de datos cifrada

Carpeta: `lib/datos/base_de_datos/`

| Archivo | Qué hace |
|---|---|
| `base_de_datos.dart` | Define la BASE DE DATOS de la app (sus tablas) con Drift. Aquí se decide qué columnas tiene cada tabla. El archivo base_de_datos.g.dart lo genera Drift solo a partir de este; no se edita a mano. |
| `base_de_datos.g.dart` | Código que Drift genera solo a partir de `base_de_datos.dart`. No se edita a mano. |
| `clave_de_la_base.dart` | Las reglas de la CLAVE de la base: se crea solo en la primera instalación, y si ya hay datos y no aparece, la app se detiene en vez de crear otra. |
| `conexion_cifrada.dart` | ABRE la base de datos CIFRADA. Crea (la primera vez) una clave secreta al azar, la guarda en el almacén seguro de Android (Keystore) y la usa para cifrar el archivo donde viven tus datos. Sin esa clave, el archivo es ilegible. |

## Dominio (modelos, cálculos y seguridad)

Carpeta: `lib/dominio/`

| Archivo | Qué hace |
|---|---|
| `calendario_ciclo.dart` | Las FECHAS del ciclo: qué día es en Lima, cuándo cae el próximo depósito y cuántos días faltan. |
| `ciclo.dart` | Calcula el SALDO DIARIO de un depósito al siguiente, con reservas, gastos fijos y ahorro. |
| `antifatiga.dart` | Decide si vale la pena PREGUNTAR por un pago o dejarlo por revisar: monto mínimo, máximo de preguntas por hora y silencio de noche (los dos apagados de fábrica), y pagos seguidos agrupados. |
| `extractor_monto.dart` | Busca el MONTO en el texto leído de un voucher. Si duda, devuelve varios candidatos en vez de elegir. |
| `respuesta_escrita.dart` | Entiende lo que la persona ESCRIBIÓ en la notificación ("cine") y dice a qué categoría va: primero por el nombre de la categoría, luego por palabras. |
| `intenciones.dart` | Entiende FRASES como "18.50 almuerzo" o "¿cuánto gasté hoy?". Si no está claro, dice por qué y no anota nada. |
| `clasificador/normalizador.dart` | Limpia los textos (tildes, mayúsculas, plurales) para poder compararlos. |
| `clasificador/reglas_iniciales.dart` | Las palabras que ya vienen con categoría ("menú" es Comida). |
| `clasificador/memoria.dart` | Lo que la app APRENDE de las categorías que elige la persona: tres veces seguidas lo mismo. |
| `clasificador/clasificador.dart` | PROPONE la categoría de un movimiento y dice por qué. |
| `calculos.dart` | Todos los CÁLCULOS financieros (totales, por categoría, comparación de meses, tendencia). No dibuja nada: solo recibe movimientos y devuelve números. Tiene pruebas en test/calculos_test.dart. |
| `planes.dart` | Define los tres "planes" de la Fase 4 y sus cálculos: GASTOS FIJOS (pagos de todos los meses), PRESUPUESTOS (un límite de gasto al mes por categoría) y METAS DE AHORRO. No dibuja nada ni toca la base de datos. |
| `lectores_mensajes.dart` | Los LECTORES de mensajes. Reciben el texto de un aviso (una notificación de Yape, un SMS del Banco de la Nación o uno de sus correos) y sacan los datos: si es ingreso o gasto, el monto, la persona y la fecha. Si el texto no calza EXACTO con un formato conocido, no adivinan: devuelven "no lo reconozco". |
| `reglas_avisos.dart` | Las REGLAS para registrar un aviso ya leído: saber si el nombre del aviso es el del dueño de la app (dinero entre sus cuentas), armar la "seña" que permite notar un aviso repetido, y escribir la nota del movimiento. No guarda nada: solo decide. |
| `misma_operacion.dart` | Decide si dos avisos hablan del mismo pago: seguro, con duda o distintos. No guarda nada. |
| `modelos.dart` | Define QUÉ ES un movimiento y una categoría (los "moldes" de los datos). |
| `seguridad.dart` | Protege el PIN. El PIN nunca se guarda tal cual: se guarda una "huella matemática" (hash) que no se puede revertir. Para comprobar un PIN se calcula su huella y se compara con la guardada. |

## Estado

Carpeta: `lib/ui/estado/`

| Archivo | Qué hace |
|---|---|
| `proveedores_ciclo.dart` | Guarda el ESTADO del ciclo (saldo diario y reservas) y lo que se puede hacer con él. |
| `proveedores_preguntas.dart` | Tras anotar pagos detectados, pregunta "¿En qué fue?" en una notificación (con las reglas antifatiga) y anota lo que la persona respondió ahí, sin abrir la app. |
| `proveedores_planes.dart` | Guarda el ESTADO de la Fase 4 (gastos fijos, presupuestos y metas de ahorro) y avisa a las pantallas cuando algo cambia para que se redibujen. |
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
| `exportar_excel.dart` | Hoja para "Exportar a Excel": deja elegir el rango de fechas y qué hojas incluir, crea el archivo y abre "Compartir" para guardarlo o enviarlo. |
| `planes_widgets.dart` | Piezas que comparten las pantallas de Gastos fijos, Presupuestos y Metas: el campo para escribir un monto, la barra que se va llenando, el círculo con ícono, la fila para elegir una opción y la pregunta antes de eliminar. |
| `movimiento_widgets.dart` | Ícono de categoría (con fondo suave) y la fila de un movimiento en las listas, con sus marcas "Por revisar" y "Entre mis cuentas". |
| `tarjeta_ciclo.dart` | La tarjeta "Hoy puedes gastar" de Inicio y la pregunta "¿Ya te depositaron?". |
| `tarjeta_copia.dart` | La pregunta "¿Es el mismo pago?" de Inicio. |
| `vigilante_avisos.dart` | Pieza invisible que envuelve la app y RECOGE los avisos del celular (los de Yape y del banco que guardó la parte nativa, y los correos) en tres momentos: al abrir la app, al volver a ella, y en el instante en que llega uno con la app abierta. |
| `tarjeta.dart` | Tarjeta base (esquinas de 16 px, borde suave y sombra muy ligera) y el marco que centra el contenido en pantallas grandes. |

## Pantallas

Carpeta: `lib/ui/pantallas/`

| Archivo | Qué hace |
|---|---|
| `agregar_movimiento_pantalla.dart` | Pantalla para AGREGAR (o editar) un gasto o un ingreso: monto grande, categoría en cuadrícula, fecha, método de pago y nota. |
| `ajustes_pantalla.dart` | Pantalla de AJUSTES: tu nombre, categorías, fuentes de datos y permisos, seguridad, exportar a Excel, respaldo, modo oscuro, tutorial e información. |
| `bloqueo_pantalla.dart` | BLOQUEO con PIN. Si la persona creó un PIN, esta pantalla tapa toda la app al abrirla (y al volver después de un rato) hasta que escriba el PIN correcto o ponga su huella. Si olvidó el PIN, puede quitarlo demostrando que es el dueño del celular (con el bloqueo del propio teléfono). |
| `categorias_pantalla.dart` | Pantalla de CATEGORÍAS (se abre desde Ajustes). Muestra las categorías de gastos y de ingresos, y permite crear una nueva, cambiarle el nombre, el ícono y el color, o eliminarla (sus movimientos pasan a "Otros", no se borran). |
| `ciclo_pantalla.dart` | Pantalla "HASTA MI PRÓXIMO DEPÓSITO": de dónde sale el saldo diario y la plata apartada. |
| `deposito_hoja.dart` | Hoja para confirmar un depósito y empezar el ciclo siguiente. |
| `correo_pantalla.dart` | Pantalla "CORREO" (se abre desde Ajustes). Permite conectar una cuenta de Gmail con una "contraseña de aplicación" para que la app lea SOLO los correos de Yape y del Banco de la Nación. Explica qué hace y qué no, muestra si está conectado, y deja revisar ahora o desconectar. |
| `estadisticas_pantalla.dart` | Pantalla de ESTADÍSTICAS: selector Semana/Mes/Año, dona por categoría, barras con tendencia, comparación de los dos últimos meses, calendario de calor, resumen por método de pago y banco, y tarjetas con datos clave. |
| `graficos.dart` | Los GRÁFICOS interactivos de Estadísticas: dona por categoría, barras con línea de tendencia, comparación de los dos últimos meses y calendario de calor. |
| `historial_pantalla.dart` | Pantalla de HISTORIAL: lista de movimientos agrupada por día, con buscador, filtros, total del período, detalle para editar o eliminar y exportar a Excel. |
| `gastos_fijos_pantalla.dart` | Pantalla de GASTOS FIJOS. Es la lista de los pagos que se repiten todos los meses (alquiler, luz, internet...). Muestra cuáles ya se pagaron este mes y cuáles vencen pronto, y con un botón anota el pago como un gasto de hoy. |
| `inicio_pantalla.dart` | Pantalla de INICIO: saludo, tarjeta con lo gastado en el mes, mini resumen, accesos rápidos y los últimos 5 movimientos. |
| `mensajes_no_entendidos_pantalla.dart` | Pantalla "MENSAJES QUE NO ENTENDÍ". Lista los avisos de Yape o del banco que la app no supo leer, para que la persona los anote a mano, copie el texto (y así pedir que se agregue ese formato) o los descarte. |
| `onboarding_pantalla.dart` | BIENVENIDA de primer ingreso, en 5 pasos: nombre, moneda e ingreso, bancos, PIN y huella, y explicación de permisos. Al terminar abre el tutorial. |
| `metas_pantalla.dart` | Pantalla de METAS DE AHORRO. Cada meta dice para qué se quiere ahorrar, cuánto y (si se quiere) para cuándo. Muestra una barra con lo que se lleva juntado y calcula cuánto apartar cada mes para llegar a tiempo. |
| `permisos_pantalla.dart` | Pantalla "REGISTRO AUTOMÁTICO" (se abre desde Ajustes). Explica el permiso de "acceso a notificaciones": para qué sirve, qué lee la app y qué no. Muestra si está activado y lleva a los ajustes del celular para activarlo o quitarlo. También tiene el interruptor de la pregunta "¿En qué fue?". |
| `probar_lector_pantalla.dart` | Pantalla para PROBAR LOS LECTORES de mensajes. Pegas el texto de un aviso de Yape o del Banco de la Nación y muestra qué datos entendió la app. No guarda nada: ni el mensaje ni un movimiento. |
| `presupuestos_pantalla.dart` | Pantalla de PRESUPUESTOS. Un presupuesto es un límite de gasto al mes para una categoría (por ejemplo, "Comida: S/ 300"). Muestra una barra que se va llenando con lo gastado este mes y avisa al llegar al 80% y al pasar el 100%. |
| `proximamente_pantalla.dart` | Pantalla "Próximamente" para las secciones que se construyen en fases siguientes. Explica qué hará cada una y en qué fase llega. |
| `seguridad_pantalla.dart` | Pantalla de SEGURIDAD (se abre desde Ajustes). Permite crear un PIN, cambiarlo o quitarlo (pide el actual) y elegir si también se entra con huella. |
| `sistema_diseno_pantalla.dart` | Muestra el SISTEMA DE DISEÑO de YupanaPay en una sola pantalla: colores, tipografía, espaciado y componentes base. Se abre desde Ajustes. |
| `tutorial_pantalla.dart` | TUTORIAL de 4 diapositivas deslizables (qué hace la app, cómo agregar un movimiento, cómo ver estadísticas y cómo exportar a Excel). |

## Pruebas

Carpeta: `test/`

| Archivo | Qué hace |
|---|---|
| `antifatiga_test.dart` | PRUEBAS de cuándo preguntar y cuándo no. |
| `calendario_ciclo_test.dart` | PRUEBAS de las fechas del ciclo. |
| `pregunta_en_notificacion_test.dart` | PRUEBAS de la pregunta en la notificación: cuándo se pregunta y cómo se anota la respuesta. |
| `respuesta_escrita_test.dart` | PRUEBAS de lo que se escribe al responder la notificación: categoría y corrección del monto. |
| `ciclo_test.dart` | PRUEBAS del cálculo del saldo diario. |
| `ciclo_pantallas_test.dart` | PRUEBAS de las pantallas del ciclo, con la fecha congelada. |
| `repositorio_ciclo_test.dart` | PRUEBAS de guardar el ciclo y las reservas. |
| `migracion_v6_test.dart` | PRUEBAS de que actualizar la base no pierde nada, desde cualquier versión. |
| `clasificador_test.dart` | PRUEBAS del clasificador: reglas, empates, lo que aprende y lo que olvida. |
| `clave_de_la_base_test.dart` | PRUEBAS de la clave de la base: que nunca se reemplace si ya hay datos. |
| `cliente_correo_test.dart` | PRUEBAS de la búsqueda, las tandas y la marca del correo, con un servidor de mentira. |
| `extractor_monto_test.dart` | PRUEBAS del monto de un voucher, con textos simulados. |
| `intenciones_test.dart` | PRUEBAS de las frases del chat. |
| `ajustes_y_pin_test.dart` | PRUEBAS de los ajustes guardados y del PIN. Comprueban que el nombre y demás ajustes sobreviven al cerrar la app, que la bienvenida solo sale la primera vez, que el PIN nunca se guarda en claro, que la pantalla de bloqueo solo abre con el PIN correcto o la huella, y que el PIN olvidado se puede quitar con el bloqueo del celular. |
| `avisos_del_celular_test.dart` | PRUEBAS de la parte 2D, con un celular "de mentira". Comprueban que los avisos que guarda la parte nativa se recogen y se registran, que no se registran dos veces aunque el celular los entregue de nuevo, que se borran de la espera, y que la pantalla del permiso muestra bien si está activado o no. |
| `anotar_y_aprender_test.dart` | PRUEBAS de "Gasté / Recibí / No es un pago" y de que la app propone la categoría y aprende solo de lo que se toca. |
| `calculos_test.dart` | Pruebas automáticas de los cálculos financieros (totales, categorías, comparación de meses, disponible por día y tendencia). |
| `categorias_test.dart` | PRUEBAS de las categorías. Comprueban que se pueden crear, editar y eliminar, que al eliminar una sus movimientos pasan a "Otros" (no se borran), que no se aceptan nombres vacíos o repetidos, y que la pantalla de Categorías funciona. |
| `correos_test.dart` | PRUEBAS de las partes 3B y 3C, con un correo "de mentira". Comprueban que un correo con diseño (HTML) se convierte a texto y se lee, que el correo del banco se junta con su SMS (un solo movimiento), que no se registra dos veces, que la publicidad se ignora, que solo cuentan los correos posteriores a conectar, y que la pantalla de Correo conecta, avisa de una contraseña mala y desconecta. |
| `datos_reales_test.dart` | PRUEBAS con datos "de la vida real". Comprueban que Inicio, Historial y Estadísticas no fallan ni se desbordan con pocos datos, con solo ingresos, con gastos solo del mes pasado, con montos enormes, en un celular pequeño y con la letra agrandada; y que la moneda elegida se usa en toda la app. |
| `marcas_fase2_test.dart` | PRUEBAS de la parte 2A. Comprueban las dos marcas nuevas de un movimiento: "por revisar" (lo registró la app sola; sí cuenta en los totales) y "entre mis cuentas" (no cuenta como gasto ni ingreso). También que una base de datos de la versión anterior se actualiza sin perder nada. |
| `excel_test.dart` | PRUEBAS de la exportación a Excel. Comprueban que el archivo se crea, que trae las hojas pedidas con los montos correctos, que los textos raros (&, <, emojis) no lo rompen, y que solo entran los movimientos de las fechas elegidas. |
| `lectores_correos_test.dart` | PRUEBAS de los lectores de CORREOS (Fase 3). Usan los dos correos reales que pegó Ismael (mismo formato exacto; nombres y números cambiados por inventados): el de Yape "¡Acabas de yapear exitosamente!" y la constancia del Banco de la Nación. Comprueban monto, fecha, beneficiario y número de operación, y que un correo distinto NO se reconoce. |
| `lectores_mensajes_test.dart` | PRUEBAS de los lectores de mensajes. Usan los mensajes reales que pegó Ismael (mismo formato exacto; solo se cambiaron los nombres de personas por inventados) y comprueban que se lee bien el monto, el tipo, la persona y la fecha, y que un mensaje desconocido o apenas distinto NO se reconoce. |
| `planes_test.dart` | PRUEBAS de la Fase 4 (gastos fijos, presupuestos y metas de ahorro). Comprueban los cálculos (vencimientos, avance del presupuesto, cuánto apartar por mes), que todo se guarda en la base de datos, que eliminar una categoría no deja datos sueltos, y que las tres pantallas crean, muestran y marcan como pagado. También que "Disponible por día" descuenta los gastos fijos sin pagar. |
| `pantallas_test.dart` | PRUEBAS de las pantallas principales. Comprueban que Inicio, Historial, Estadísticas, Ajustes, Seguridad y la Bienvenida se dibujan sin errores tanto con la base de datos VACÍA (app recién instalada) como con movimientos guardados. |
| `probar_lector_test.dart` | PRUEBAS de la pantalla "Probar lector de mensajes". Comprueban que al pegar un mensaje conocido muestra los datos leídos, que con uno desconocido avisa que no lo reconoce, y que no se desborda en un celular pequeño con letra grande. También la pantalla "Mensajes que no entendí" y su aviso en Inicio. |
| `reglas_avisos_test.dart` | PRUEBAS de las reglas de la parte 2C: reconocer el nombre del dueño de la app, no registrar dos veces el mismo aviso, unir el SMS del banco con la notificación de Yape de un mismo envío, y guardar aparte lo que no se entiende. Los mensajes tienen el formato real; los nombres son inventados. |
| `misma_operacion_test.dart` | PRUEBAS de que un pago que avisa por app, SMS y correo quede una sola vez, y de la pregunta cuando hay duda. |
| `repositorio_drift_test.dart` | PRUEBAS de la base de datos. Comprueban que guardar, editar, borrar y leer funcionan, que los datos siguen ahí al cerrar y volver a abrir, y que el archivo queda cifrado (ilegible sin la clave). |
| `widget_test.dart` | Pruebas automáticas del formato de montos y fechas. (Se llama widget_test.dart para reemplazar la prueba de ejemplo de Flutter.) |

## Otros archivos

| Archivo o carpeta | Qué es |
|---|---|
| `pubspec.yaml` | Lista de paquetes que usa la app y su versión. |
| `pubspec.lock` | Versiones exactas de los paquetes instalados (lo genera Flutter). |
| `analysis_options.yaml` | Reglas de revisión del código (lo genera Flutter). |
| `android/` | Proyecto Android generado por Flutter. El código Kotlin está en `android/app/src/main/kotlin/pe/yupanapay/yupanapay/` (ver abajo). |
| `assets/google_fonts/` | Los cinco archivos de la tipografía Nunito, guardados dentro de la app para que no se bajen de internet. |
| `README.md` | Presentación del proyecto. |
| `GUIA_PASO_A_PASO.md` | Guía de instalación y lista de revisión de la Fase 0 (Parte F). |
| `.github/ISSUE_TEMPLATE/` | Plantilla para avisar en GitHub que un aviso no se registró o se registró mal. |
| `docs/CAMBIOS.md` | Registro de cada modificación. |
| `docs/TAREAS_POR_CLAUDE.md` | Tareas numeradas y repartidas entre los Claude de Ismael, Rosa y Patrick, con las reglas para no chocar. |
| `docs/PENDIENTES.md` | Lo que falta, por fases. |
| `docs/ESTRATEGIA_DE_CRECIMIENTO.md` | Cómo hacer crecer la app: promesas a los usuarios, etapas, caminos para Play Store, formas de ganar dinero e imprevistos con sus salidas. |
| `AGENTS.md` | Aviso corto para las IA que buscan ese nombre al abrir el proyecto; remite a `CLAUDE.md` y al plan. |
| `docs/PROMPT_PARA_CONTINUAR.md` | Mensaje que Ismael pega al empezar una sesión con una IA nueva. |
| `docs/PLAN_MAESTRO.md` | Plan general: estado revisado, orden de trabajo, riesgos, errores probables y cómo llegar a que otros instalen la app. |
| `docs/SEGURIDAD.md` | Qué protege la app, qué no, qué consejos de seguridad web no aplican (y cuándo aplicarían) y cómo avisar de una falla. |
| `docs/EMPEZAR_AQUI.md` | Instalar Git, Flutter y el proyecto desde cero en una computadora nueva, y bajar sus paquetes. |
| `docs/GUIA_INSTALACION.md` | Pasos, en simple, para que otra persona instale el APK de prueba y active el registro automático. |
| `android/app/build.gradle.kts` | Configura cómo se arma la app para Android: identificador, versión y firma con la llave propia (leída de `android/key.properties`). |
| `.github/dependabot.yml` | Le pide a GitHub que revise cada semana los paquetes de Dart y de Android y avise si alguno tiene una falla conocida. |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` y `ic_launcher_foreground.png` | El ÍCONO de la app (la llama), en los 5 tamaños que pide Android. El primero es el ícono clásico; el segundo, la capa del dibujo del ícono "adaptable". |
| `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` | Ícono "adaptable" (Android 8 en adelante): junta un fondo morado liso con el dibujo de la llama; cada celular lo recorta con su forma. |
| `android/app/src/main/res/values/colors.xml` | Guarda el color morado que va de fondo en el ícono de la app. |
| `docs/icono/icono_play_store_512.png` | Copia del ícono de 512 x 512 para la ficha de Play Store. |

## Parte nativa de Android (Kotlin)

Carpeta: `android/app/src/main/kotlin/pe/yupanapay/yupanapay/`

| Archivo | Qué hace |
|---|---|
| `ActividadPrincipal.kt` | Es la "ventana" de la app en Android. Además de mostrar la app, abre un canal para que la parte en Dart pueda preguntar si tiene el permiso de notificaciones, abrir los ajustes para darlo, y recoger los avisos en espera. |
| `MotorSinPantalla.kt` | Enciende la parte en Dart sin abrir la pantalla, máximo 60 segundos, y la apaga. Uno solo a la vez (lo pedido mientras tanto va en otra vuelta); si la persona abre la app, le cede la base de datos. |
| `PreguntaEnNotificacion.kt` | Muestra "¿En qué fue?" con botones y "Escribir…". Guarda cifrada la respuesta y despierta a la parte en Dart para anotarla. Incluye `RespuestaDeNotificacion`. Con el celular bloqueado solo dice que hay un pago, aunque Android muestre todo el contenido; el detalle y los botones vuelven al desbloquear. |
| `RevisionPorAviso.kt` | Anota sin abrir la app los pagos que llegan y revisa el correo (si está encendido) en el momento justo: al llegar un aviso de Gmail (solo mira que avisó), un Yape o un SMS del banco, al desbloquear, y cada minuto con la pantalla encendida. Junta pedidos cercanos y deja el celular despierto como mucho unos 80 segundos. Incluye `AlarmaDeRevision`. |
| `TareaDeCorreo.kt` | Revisa el correo cada 30 minutos o más con la app cerrada, si la persona lo activó. Usa el programador de Android y solo corre con internet y batería. |
| `ColaDeAvisos.kt` | Guarda en el celular, en una lista de espera, los avisos de Yape y del Banco de la Nación que van llegando, hasta que la app (la parte en Dart) los recoge y los registra. Así no se pierde ninguno aunque la app esté cerrada. |
| `CifradoLocal.kt` | CIFRA y descifra lo que la parte nativa guarda en el celular (la lista de espera de avisos), con una llave del almacén de llaves de Android. |
| `ServicioNotificaciones.kt` | ESCUCHA las notificaciones del celular (con el permiso "acceso a notificaciones") y se queda SOLO con dos: las de la app Yape y los SMS del Banco de la Nación (número 20705) que muestra la app Mensajes. Todas las demás se ignoran al instante: no se leen ni se guardan. |
| `SmsEntrante.kt` | DECIDE qué hacer con un SMS que llega: mira primero quién lo envió y, si es un banco de la lista, une sus partes y arma el aviso. |
| `ReceptorDeSms.kt` | RECIBE el SMS del banco y lo deja en la lista de espera. Solo funciona en la variante con permiso de SMS. |

`android/app/src/conSms/AndroidManifest.xml` agrega el permiso de SMS y su receptor. Solo se usa si
`android/local.properties` dice `yupanapay.leerSms=true`.

`android/app/src/main/AndroidManifest.xml` declara la ventana de la app, el servicio que
escucha notificaciones y los permisos.
