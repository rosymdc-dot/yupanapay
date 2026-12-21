# YupanaPay · Instrucciones para Claude y para cualquier otra IA

Este archivo lo lee Claude Code al abrir el proyecto. Resume cómo se trabaja aquí. **Vale
igual para cualquier otra inteligencia artificial** que continúe el trabajo: Ismael puede
usar una distinta en cada sesión, y ninguna recuerda lo que hizo la anterior.
Antes de hacer cualquier cosa, lee también `docs/PENDIENTES.md` (qué falta y qué sigue) y
las primeras entradas de `docs/CAMBIOS.md` (qué se hizo último).

**Si es tu primera sesión en este proyecto, lee completo `docs/PLAN_MAESTRO.md`:** tiene el
estado revisado, el orden de trabajo, los errores que es fácil cometer y el plan para que
otras personas puedan instalar la app, y qué hacer cuando algo falla (sección 6). Empieza
cada sesión con `git pull`. El mensaje para arrancar una sesión con una IA nueva está en
`docs/PROMPT_PARA_CONTINUAR.md`.

**Ya hay otras personas usando la app** (la familia de Ismael, versión 0.9.0). Un cambio de
tabla sin su migración, o un instalador firmado con otra llave, les hace perder sus datos.

Antes de proponer algo sobre precios, anuncios, permisos, datos de usuarios o la publicación
en tiendas, lee `docs/ESTRATEGIA_DE_CRECIMIENTO.md`: sus secciones 1 y 2 son límites que no
se negocian.

## Qué es

App Android de finanzas personales para Perú. Flutter/Dart para toda la app; Kotlin solo
para la capa nativa (notificaciones, SMS, WorkManager). Sin servidor propio: los datos se
guardan solo en el celular. Usa internet únicamente para leer el correo, si se conecta.
Base de datos SQLite con Drift, cifrada. El dueño de la app es Ismael (GitHub `ismaelherrera2026`); el repositorio
de GitHub (`rosymdc-dot/yupanapay`) es de Rosa. Ismael quiere que más adelante otras personas también puedan instalarla.

Lo más importante para él es la **Fase 2**: que la app registre sola ingresos y gastos a
partir de las notificaciones y SMS (Yape, Banco de la Nación, Cuenta DNI), que después pueda
editar ese registro para ponerle categoría, y que "Disponible por día" se actualice solo.

## Equipo y tareas

Trabajan tres personas, cada una con su Claude y **su propia rama** (desde el 20 dic 2026). **Pregunta
quién eres ayudando** si no te lo dijeron, y trabaja solo en su rama. Nadie programa directo en `main`.

| Persona | Su rama |
|---|---|
| Ismael | `Ismael-bancos-y-lectores` |
| Rosa | `Rosa-app-cerrada-y-pantallas` |
| Patrick | `Patrick-pagos-reales-y-notificacion` |

Cómo se trabaja en la rama (el detalle está en `docs/TAREAS_POR_CLAUDE.md`):

- Antes de empezar cada día: `git checkout <su rama>` y `git pull`, y después `git merge origin/main`
  para traer lo que otros ya unieron. Si hay un choque, detente y pregunta.
- Cada tarea se termina en la rama y se prueba **en el celular de quien la hizo** (pruebas QA).
- Con la QA aprobada, se abre un pull request de la rama hacia `main` con el resultado de la QA. Si cambia
  permisos, la base de datos o la firma, lo aprueba Ismael antes de unirlo.
- La rama no se borra al unirla: se sigue usando para la siguiente tarea.

| Persona | Parte |
|---|---|
| Ismael | Dueño del proyecto y de la llave de firma. Decide sobre permisos, precios y tiendas. Tareas: catálogo de bancos, "Buscar mis bancos", lectores de BCP/BBVA/Lemon y revisión de seguridad |
| Rosa | Registrar con la app cerrada sin correo, voucher, chat, limpieza, widget y peso |
| Patrick | Saldo por ciclo, no repetir pagos, SMS, correo con la app cerrada, preguntas en la notificación, base de datos, mensajes reales y prueba final |

1. La lista, el orden y las reglas para no chocar: `docs/TAREAS_POR_CLAUDE.md`.
2. El detalle de cada tarea de Rosa e Ismael: `docs/tareas/UPCH-n.md` (archivos, pasos, errores comunes y cuándo
   está lista). Son las mismas tarjetas del tablero de Jira; no hace falta abrir Jira.
3. Haz una tarea a la vez y toca solo los archivos que nombra. Si necesitas otro, pregunta.
4. Las tablas y columnas de la base de datos (hoy versión 6) las cambia solo Patrick.
5. Donde más abajo dice que Ismael confirma una parte, en cada tarea confirma quien la hace. Permisos nuevos, precios y la firma los decide siempre Ismael.

## Herramientas de IA del proyecto (opcionales)

Llegan con `git pull`, en `.claude/`. Sin ellas se trabaja igual. **Si alguna choca con este archivo,
manda este archivo.**

- **PonyTail** (skill `ponytail`): úsala al programar. Busca el cambio más pequeño que resuelva toda la
  tarea y reutiliza lo que ya existe. No quita las pruebas, los comentarios `// Qué hace:`, los documentos
  ni la seguridad. Los atajos se anotan en español: `// atajo: <límite>, <cuándo mejorarlo>`.
- **Graphify** (skill `graphify`): un mapa para ubicarse sin leer todo el código. Instalarlo, una sola vez
  y con permiso de la persona (unos 41 MB): `py -m pip install --user uv` y después
  `py -m uv tool install graphifyy==0.9.131`. Siempre con `--code-only`.
- **DeepSeek** (agente `deepseek-revisor`): segunda revisión antes de subir. Cada quien usa su propia
  clave, se paga por uso y va en la variable de Windows `DEEPSEEK_API_KEY`, nunca en un archivo.

## Reglas de trabajo (no negociables)

1. **Ismael no tiene experiencia programando y quiere aprender.** Explica todo en simple,
   sin jerga, y di qué archivo tocas y por qué. Nada de dar por hecho que entiende un
   término técnico.
2. **Por fases y por partes.** No avances a la siguiente parte hasta que Ismael confirme
   que la anterior funciona en su celular. Entrega partes pequeñas.
3. **No inventes formatos de mensajes bancarios.** Los lectores (parsers) se escriben solo
   con mensajes reales que Ismael pegue, sin números de cuenta, DNI ni celular. Si falta un
   ejemplo, pídelo.
4. **Lenguajes:** solo Dart, Kotlin y archivos de configuración. Cualquier otro, con su
   aprobación. La única excepción es `.claude/scripts/`, que ayuda a programar y no va en la app.
5. **Avisa antes de cualquier descarga** (paquetes nuevos, herramientas) y explica qué es.
6. **Di siempre qué probaste y qué no.** Las pruebas automáticas no reemplazan la prueba en
   el celular; dilo así.
7. **Cada cambio se registra:** agrega una entrada en `docs/CAMBIOS.md`, actualiza
   `docs/PENDIENTES.md`, mantén `docs/ARCHIVOS.md` al día, haz commit con un mensaje en
   español que explique el cambio, y súbelo a GitHub **a la rama de la persona**, nunca directo a
   `main`. A `main` llega solo por pull request, con la QA en el celular aprobada.
8. **Cada archivo de código empieza con un comentario** `// Qué hace:` (en simple) y
   `// Lenguaje:`. `docs/ARCHIVOS.md` se arma con esos comentarios.
9. Nombres de archivos, clases, variables, comentarios y textos de la app: **en español**.

## Comandos (Windows)

Flutter está en `C:\dev\flutter\bin` (versión estable 3.50.0 o 3.50.3, Dart 3.14).

- Revisar el código: `flutter analyze` (debe dar 0 errores y 0 advertencias).
- Pruebas: `flutter test` (deben pasar todas antes de entregar).
- Probar en el celular (conectado por USB, con depuración activada): `flutter run`.
- Si cambias `lib/datos/base_de_datos/base_de_datos.dart`: `dart run build_runner build`
  y sube también el `base_de_datos.g.dart` generado.

Celular de prueba: Samsung SM S731B, Android 17. Si Flutter dice "not authorized", hay que
aceptar "Permitir depuración por USB" en el celular.

## Cómo está organizado el código

- `lib/ui/pantallas/`: una pantalla por archivo.
- `lib/ui/componentes/`: piezas reutilizables (botones, tarjetas, campos).
- `lib/ui/estado/proveedores.dart`: estado con Riverpod y ajustes guardados.
- `lib/ui/navegacion/rutas.dart`: rutas con go_router.
- `lib/dominio/`: modelos, cálculos y seguridad del PIN. Sin Flutter ni base de datos.
- `lib/datos/`: base de datos (Drift), repositorios, Excel, huella.
- `lib/core/`: tema, medidas y formato de montos y fechas.
- `test/`: pruebas. Las de pantallas usan una letra real (Roboto) y prueban datos escasos,
  extremos, pantalla pequeña y letra agrandada.
- `android/`: proyecto Android. El Kotlin de la Fase 2 va en `android/app/src/main/kotlin/`.

El detalle archivo por archivo está en `docs/ARCHIVOS.md`.

## Decisiones ya tomadas (no cambiarlas sin preguntar)

- Identificador de Android `pe.yupanapay.yupanapay`: definitivo, no cambiarlo nunca. La
  versión final se firma con la llave propia (`android/key.properties`, que apunta a
  `C:\Users\ASUS\yupanapay-llave\`; nada de eso va a GitHub). El celular de Ismael usa la
  versión de prueba ("debug"), que tiene otra firma: no se le puede instalar la final encima.
- Paquete `yupanapay`, organización `pe.yupanapay`. Tipografía Nunito (google_fonts).
  flutter_riverpod 2.x, go_router 14.x, fl_chart 0.69.x.
- Montos en céntimos (enteros). Una sola moneda en toda la app (soles o dólares): cambiarla
  cambia el símbolo, no convierte montos. Ismael pidió dejarlo así por ahora.
- "Disponible por día" = (ingresos anotados − gastos anotados − lo que quiere guardar ese
  mes − gastos fijos que faltan pagar ese mes) / días que faltan. Nunca negativo.
- Saldo por ciclo: para quien cobra una vez al mes (becarios). Viene apagado; al encenderlo reemplaza a
  "Disponible por día". La única fórmula es `resumirCiclo()` en `lib/dominio/ciclo.dart`; para leerla
  desde una pantalla, `resumenCicloProvider`. No escribir otra.
- Un pago que avisa por app, SMS y correo se cuenta una vez: `lib/dominio/misma_operacion.dart`. Todo
  formato nuevo indica su `canal` y su `tipo` en `lectores_mensajes.dart`.
- Cifrado con SQLite3MultipleCiphers (`hooks: user_defines: sqlite3: source: sqlite3mc` en
  `pubspec.yaml`). La clave se guarda con flutter_secure_storage. `allowBackup="false"`.
- Ajustes en la tabla `preferencias` (clave = valor), leídos en `main.dart` antes de abrir.
- PIN de exactamente 6 números (un PIN antiguo de 4 o 5 entra una vez y se pide crear uno
  de 6). Tras 5 fallos seguidos hay que esperar, cada vez más, y la cuenta se guarda. Se
  guarda solo sal + PBKDF2-HMAC-SHA256 (30 000 vueltas, anotadas junto al PIN). La pantalla de bloqueo va
  en el `builder` de `MaterialApp.router`, sin Navigator ni Overlay (por eso tiene teclado
  propio y no usa `TextField` ni diálogos).
- Huella con local_auth; "olvidé mi PIN" quita el PIN tras confirmar con el bloqueo del
  celular. La actividad Android es `ActividadPrincipal` (Kotlin), que sigue siendo una
  `FlutterFragmentActivity` porque la huella lo necesita.
- Avisos (Fase 2): un `NotificationListenerService` en Kotlin filtra solo Yape y el 20705 y
  los deja en una cola; Dart los recoge por el canal `pe.yupanapay/avisos` y los registra con
  `RegistradorAvisos`. Los lectores son estrictos (no adivinan).
- SMS (aceptado por Ismael el 20 dic 2026, tarea 13 de Patrick): solo el mensaje que llega
  (`RECEIVE_SMS`), nunca el historial; solo de bancos que la persona encienda; apagado de fábrica; y en una
  variante aparte, porque Google Play casi nunca lo acepta. La variante normal no lleva el permiso; la otra
  se arma con `yupanapay.leerSms=true` en `android/local.properties`. El permiso es el único interruptor.
- Correos (Fase 3): Gmail por IMAP con "contraseña de aplicación" (paquete `enough_mail`),
  solo lectura y solo de los remitentes de Yape y del Banco de la Nación. La contraseña va en
  flutter_secure_storage, nunca en `preferencias`. Decidido por Ismael; no usa Outlook.
- Categorías: al eliminar una, sus movimientos pasan a `otros` / `otros_ingresos`, que se
  pueden editar pero no eliminar. Íconos guardados por nombre corto
  (`lib/datos/catalogo_iconos.dart`).
- Excel: lo arma `lib/datos/exportador_excel.dart` con el paquete `archive`.
- Seguridad: leer `docs/SEGURIDAD.md` antes de tocar el PIN, el cifrado, el correo o los
  registros. Los registros técnicos usan `registrarFalla` y nunca escriben contenido de
  avisos, correos, montos o nombres. La lista de espera de avisos (Kotlin) va cifrada.
- Contraste WCAG AA: usar las variantes "Texto" de los colores para texto pequeño.

## Para la Fase 2 (historial: esa fase ya está hecha; sus criterios siguen valiendo para cada banco nuevo)

- Pide a Ismael los mensajes reales que haya juntado (notificaciones de Yape al recibir y al
  pagar; SMS o avisos del Banco de la Nación por depósito, retiro y compra; Cuenta DNI).
- Propón el plan en partes pequeñas y espera su visto bueno.
- Lo que se registre solo debe quedar marcado "por revisar" para que le ponga categoría, y
  debe entrar en los totales y en "Disponible por día".
- Leer notificaciones y SMS son permisos delicados: explícale para qué sirve cada uno,
  pídelos solo cuando hagan falta y lee únicamente mensajes de bancos y billeteras.
- Google Play restringe mucho las apps que leen SMS; repartir la app como APK no tiene ese
  problema. Tenlo presente al diseñar.
