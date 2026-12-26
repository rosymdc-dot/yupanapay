# Registro de cambios

Cada modificación del proyecto, de la más reciente a la más antigua.
Claude agrega una entrada aquí cada vez que cambia algo. El detalle exacto
de cada cambio también queda en el historial de GitHub (pestaña "Commits").

## 2026-12-25 · Repaso de las tarjetas 24, 25, 27 y 28: fallos corregidos

**Pagos repetidos (UPCH-24)**
- Lo escrito en la notificación ya no se borra al llegar el correo o el Yape del mismo pago.
- Plata propia que llega de otro banco ya no se junta con otro pago del mismo monto (antes el
  gasto se perdía).
- Un envío al propio Yape queda "entre mis cuentas" aunque ya se haya revisado.
- Corregir un monto no hace que la otra copia del pago cree un gasto nuevo, y si hay duda
  pregunta "¿Es el mismo pago?".

**Notificación (UPCH-27)**
- Escribir "18.50 almuerzo" corrige el monto.
- Al responder sale una confirmación con la categoría, "Te quedan S/ X por día" y "Corregir".
- Bloqueado dice solo "Anotado"; sin el acceso a notificaciones no sale en la pantalla bloqueada.
- Revisar o borrar en la app quita su aviso.

**Clasificador (UPCH-25)**
- Los ingresos ya no confunden lo aprendido de los gastos, "papá" ya no es "papa", el nombre del
  negocio sugiere categoría y "comida con Ana" se entiende. Tres pagos seguidos: un solo resumen.

**Mensajes que no entendí (UPCH-28)**
- Solo se preguntan avisos con un monto claro, o que hablen de saldo o comisión. "No es" no vuelve
  a preguntar. Al abrir la app se releen los pendientes.

**Probado:** `flutter analyze` sin errores ni advertencias, `flutter test` 701 pasan, APK arm64
compila.
**No probado:** en el celular.

## 2026-12-25 · Los pagos se anotan con la app cerrada, con o sin correo

- Un Yape o un SMS del banco que llega con la app cerrada ahora se anota (y pregunta) aunque
  no haya correo conectado, su interruptor esté apagado o Gmail haya rechazado la contraseña.
  Antes esperaba a que abrieras la app.
- Responder un botón con la app cerrada ya no conecta a Gmail si ese interruptor está apagado.
- Lo que llega mientras la app ya está revisando se atiende en otra vuelta.
- Si el acceso a notificaciones vuelve con el celular bloqueado, se tapan los montos.
- Textos corregidos: sin ese acceso el correo se revisa cada 30 minutos, y el interruptor de la
  pregunta sigue visible para poder apagarlo.

**Probado:** `flutter analyze` sin errores ni advertencias, `flutter test` 641 pasan.
**No probado:** en el celular.

## 2026-12-25 · La app ya no deja de abrir tras instalar una versión vieja encima

Si se instalaba una versión anterior sobre la actual y luego otra vez la actual, salía "No
pudimos abrir tus datos": la app intentaba agregar columnas que ya estaban. Ahora cada columna
se agrega solo si falta. Los datos nunca se borraban.

**Probado:** `flutter analyze` sin errores ni advertencias, `flutter test` 631 pasan. En un
HONOR, con una app aparte y datos inventados: instalar la base 6 encima de la 5 conserva los
gastos (UPCH-14); el fallo se reprodujo y la corrección instalada encima los devolvió.
**No probado:** nada más de este cambio.

## 2026-12-25 · "Mensajes que no entendí": números tapados y sin montos dudosos

Dos cosas que pedía UPCH-28 y faltaban:

- "Copiar" tapa con X los números largos (cuentas, tarjetas, DNI, celulares). Montos, fechas y
  horas quedan igual.
- La lista ya no dice "Encontré S/ …" si el mensaje trae más de un monto posible. Al anotarlo, la
  pantalla de agregar sigue avisando que se revise el monto.

**Probado:** `flutter analyze` sin errores ni advertencias, `flutter test` 630 pasan.
**No probado:** copiar un mensaje en el celular.

## 2026-12-25 · Al desbloquear vuelven los botones del aviso

- **Probado en el HONOR:** con el celular bloqueado el aviso dice solo "Tienes un pago por
  revisar", con un pago real y con uno de ejemplo.
- **Fallaba la vuelta:** al desbloquear, el aviso seguía genérico porque la app esperaba la señal
  de "desbloqueado" de Android y no llegó a tiempo. Ahora, mientras haya un detalle escondido,
  mira el candado cada segundo (con la pantalla apagada el procesador duerme y no corre).

**Probado:** `flutter analyze` sin errores ni advertencias, `flutter test` 628 pasan. En el HONOR,
con un aviso de ejemplo: al desbloquear, los botones volvieron en el mismo segundo, y tocar uno no
abrió la app. **No probado:** esto mismo con un pago real, y responder con la app cerrada.

## 2026-12-23 · Corrección de una medida

Decía "Yape recibido: 3 segundos". Lo medido fue la pregunta por un pago pendiente que la app
encontró al avisar Yape. Por un dinero recibido no sale ninguna pregunta, así que no sirve para
probar el aviso: hace falta un pago. Solo documentos.

## 2026-12-23 · Con el celular bloqueado el aviso no deja leer el detalle

- **En el HONOR la pregunta no salía en la pantalla bloqueada:** HONOR da ese permiso app por app.
  Con "Pantalla de bloqueo" activado para YupanaPay, sale (probado). La indicación de Registro
  automático ahora lo menciona.
- **Antes se habría leído todo:** Android usa la versión sin datos solo si el celular está puesto
  para ocultar contenido. Ahora, al apagar la pantalla, el aviso cambia a "Tienes un pago por
  revisar", sin botones; al desbloquear vuelven el monto, el nombre y los botones. Lo que llega
  estando bloqueado entra ya así.
- Sin "acceso a notificaciones", lo que entra estando bloqueado se queda genérico; al tocarlo abre
  la app. Sin permisos nuevos.

**Probado:** `flutter analyze` sin errores ni advertencias, `flutter test` 628 pasan, compila y se
instala en el HONOR. **No probado:** en el celular, el texto genérico al bloquear y la vuelta de los
botones (al instalar se borran los avisos: hace falta un pago nuevo).

## 2026-12-23 · Pruebas en el HONOR con pagos reales

Celular: HONOR ELP-NX9, Android 17. Copia de prueba. Sin montos ni nombres.

| Punto | Resultado |
|---|---|
| La pregunta salta en pantalla con sus botones | Funcionó |
| Tocar una categoría deja el movimiento confirmado | Funcionó |
| "Escribir…" clasifica y deja "por revisar" | Funcionó |
| Pregunta también de noche | Funcionó |
| Un Yape recibido se anota como ingreso | Funcionó |
| Un pago con Yape aparece sin abrir la app, cuando Gmail avisa | Funcionó |
| Al abrir la app lee el correo aunque lo haya leído hace poco | Funcionó |
| Con la pantalla encendida revisa cada minuto sin abrir la app | Funcionó (falta ver un pago que llegue solo por esta vía) |
| Con la pantalla bloqueada no se ven montos ni nombres | No se pudo probar |
| Responder con la app cerrada | No se pudo probar |
| Botón "Revisar cómo salen los avisos" abre los ajustes de Android | Funcionó |
| Sin internet no gasta batería reintentando | No se pudo probar |
| Inicio abre y muestra el saldo del día | Funcionó |
| Anotar un gasto a mano, verlo en "Hoy gastaste" y borrarlo | Funcionó |
| Batería en un día completo | No se pudo probar |

Medido:

- Pago con Yape y aviso de Gmail: 31 segundos desde salir de Yape hasta la pregunta (25 hasta que
  llegó el correo y Gmail avisó; 6 de la app).
- Aviso de Yape → pregunta por un pago que faltaba (se lee el correo): 3 segundos. Por un dinero
  recibido no se pregunta: se anota como ingreso.
- Una revisión con la app cerrada: unos 3 segundos.
- Datos: 76 KB en 6 minutos con la pantalla encendida y la app sin abrir (unos 10 KB por conexión):
  cerca de 0.75 MB por hora de pantalla encendida. Con 4 horas de pantalla al día serían unos 90 MB
  al mes (cálculo a partir de la medida). La prueba del pago, con un correo nuevo, usó 61 KB.
- La revisión de cada minuto se cumplió seis veces seguidas, con 60 segundos entre una y otra.

Para que sea rápido hace falta que Gmail avise de todos los correos (Gmail > la cuenta >
Notificaciones > Todos). Así avisó en la última prueba; en las dos anteriores no avisó.

## 2026-12-23 · Con la pantalla encendida revisa cada minuto

- En una prueba seguida desde la PC, pasaron 5 minutos de un pago con Yape sin que Gmail avisara,
  con el correo ya recibido y Gmail en "Todos". La app no tenía cómo enterarse.
- Decidido por Patrick: mientras la pantalla esté encendida, la app mira el correo cada minuto. Sin
  permisos nuevos ni aviso fijo. No lo hace con el ahorro de batería puesto, sin internet, ni con
  "Revisar con la app cerrada" apagado. Lo pone en marcha `ServicioNotificaciones`.
- La pantalla de correo lo explica en el texto de batería y datos.
- Gasto: cada revisión con la app cerrada dura unos 3 segundos en la versión de prueba. Los datos se
  midieron después (entrada de arriba). Falta la batería en un día entero.
- Probado: 628 pruebas, `flutter analyze` sin errores ni avisos. En el HONOR, sin abrir la app, se
  conectó al correo dos veces con un minuto exacto de diferencia. **No probado:** un pago real que
  termine en la pregunta, ni el comportamiento con el ahorro de batería.

## 2026-12-23 · Al abrir la app se lee el correo

- En una prueba seguida desde la PC, el correo de Yape llegó, Gmail no avisó, y al abrir la app tres
  minutos después no salió nada: al abrirse solo leía si habían pasado 5 minutos. Ahora son 20
  segundos.
- Probado: prueba nueva (volver a la app a los 4 minutos lee otra vez; fallaba antes), la suite
  completa y `flutter analyze` sin errores ni avisos. En el HONOR: abrir la app, salir y volver a
  abrirla 25 segundos después se conecta al correo las dos veces.
  **No probado:** un pago real después de este cambio.

## 2026-12-23 · Menos espera al llegar el correo

- Medido en el HONOR: tras un aviso de Yape, la pregunta salió en 3 segundos. La demora de los pagos
  propios era otra: **Gmail no avisó ningún correo de Yape** en toda la noche, así que la app no
  tenía cómo enterarse. Se pide cambiarlo en Gmail (avisar de todos los correos).
- Tras un aviso de Gmail se revisa en 1 segundo (antes 5) y se repasa a los 20. Entre una revisión y
  otra pueden pasar 15 segundos (antes 60).
- Probado: la suite completa, `flutter analyze` sin errores ni avisos, instalada en el HONOR.
  **No probado:** la demora con los avisos de Gmail activados.

## 2026-12-22 · Sin tope de preguntas por hora

- En la prueba, un pago se anotó y no preguntó: ya iban 4 preguntas en la última hora, que
  era el tope. Decidido por Patrick: se quita. La regla sigue en `antifatiga.dart`, apagada.
- Siguen igual: nada por menos de S/ 5 y varios pagos en 2 minutos en un solo aviso.
- Probado: prueba nueva con 6 pagos en una hora (fallaba antes); la suite completa;
  `flutter analyze` sin errores ni avisos; instalada en el HONOR.
  **No probado:** un pago real después de este cambio.

## 2026-12-22 · Con la app atrás, el correo del pago ya no espera 5 minutos

- En la prueba, el correo de un pago con Yape llegó a las 23:25 y la app no lo leyó hasta que se
  abrió. Con la app viva en segundo plano, lo que pedía un aviso respetaba la espera de 5 minutos
  pensada para la pantalla y se descartaba: también el reintento de los 3 minutos. Ahora no espera.
- Registro automático: botón "Revisar cómo salen los avisos" y la indicación para HONOR (marcar
  "Banners" y "Pantalla de bloqueo").
- Correo: se pide dejar activados los avisos de Gmail.
- Probado: 625 pruebas (una nueva que fallaba antes de la corrección), `flutter analyze` sin
  errores ni avisos, instalada en el HONOR. En el celular: la pregunta saltó con sus botones y
  "Escribir…" clasificó y dejó "por revisar". **No probado:** la demora con la app atrás después de
  esta corrección, el botón nuevo y la pantalla bloqueada.

## 2026-12-22 · La pregunta salta en pantalla y también pregunta de noche

- En la prueba con Yape en el HONOR, las preguntas se crearon pero no se vieron: el canal tenía
  importancia normal (suena y queda en la barra, sin saltar). Ahora es un canal nuevo de
  importancia alta, que sale como aviso emergente.
- Decidido por Patrick: se quita el silencio de 11 p. m. a 7 a. m., porque los pagos de noche son
  comunes. La regla sigue en `antifatiga.dart`, apagada de fábrica.
- Siguen igual: nada por menos de S/ 5, máximo 4 por hora y varios seguidos en un solo aviso.
- Probado: 624 pruebas; `flutter analyze` sin errores ni avisos; instalada en el HONOR con la escucha
  conectada. En la versión anterior las preguntas sí se crearon tras los pagos con Yape.
  **No probado:** que ahora salte en pantalla, los botones, "Escribir…" y la pantalla bloqueada.

## 2026-12-20 · Tarea 22: "¿En qué fue?" en una notificación con botones

- Tras un pago detectado, la app pregunta en una notificación con las 2 categorías más probables y
  "Escribir…". Se responde con un toque, sin abrir la app, aunque esté cerrada.
- Usa las reglas antifatiga que ya existían: no pregunta por menos de S/ 5, de 11 de la noche a 7 de
  la mañana ni más de 4 veces por hora; varios pagos seguidos van en un solo aviso; si el
  clasificador está seguro, anota solo y avisa sin sonido.
- Regla de Patrick para lo escrito: se clasifica siempre ("cine" → Ocio), pero el gasto queda
  "por revisar" y lo escrito va a la nota, para confirmarlo al abrir la app. La app aprende de eso.
  Si no hay ninguna pista, no adivina: solo guarda la nota.
- Con bloqueo seguro, en la pantalla bloqueada solo se ve "Tienes un pago por revisar".
  "Escribir…" pide desbloquear.
- Permiso nuevo `POST_NOTIFICATIONS`, aceptado por el equipo el 20 dic (cambia la decisión del
  16 nov de no tener avisos con la app cerrada). Interruptor en Registro automático, apagado de
  entrada.
- Archivos nuevos: `PreguntaEnNotificacion.kt`, `proveedores_preguntas.dart`,
  `respuesta_escrita.dart`, `ic_notificacion.xml` y `pregunta_en_notificacion_test.dart`.
- Probado: 13 pruebas nuevas y la suite completa; `flutter analyze` sin errores ni avisos; el APK
  compila. Revisado con DeepSeek (se corrigieron 6 de 7 hallazgos). **No probado en el celular.**

## 2026-12-20 · El repositorio de GitHub es de Rosa

- `CLAUDE.md` decía solo que el dueño es Ismael. Ismael es el dueño de la app; el repositorio
  `rosymdc-dot/yupanapay` es de Rosa. `main` no tiene candado de pull request: el equipo confía en
  que cada quien sube solo a su rama. Solo documentos, en la rama de Patrick.

## 2026-12-20 · Una rama por persona y pruebas QA en el celular

- Desde hoy cada quien trabaja en su rama, creada desde `main`: `Ismael-bancos-y-lectores`,
  `Rosa-app-cerrada-y-pantallas` y `Patrick-pagos-reales-y-notificacion`.
- Cada tarea se prueba en el celular de quien la hizo (QA) y entra a `main` por pull request con ese
  resultado. Los pasos de la QA están en `docs/TAREAS_POR_CLAUDE.md`.
- Solo documentos: `CLAUDE.md`, `docs/TAREAS_POR_CLAUDE.md`.

## 2026-12-20 · Reparto de tareas entre Ismael, Rosa y Patrick

- **Ismael:** catálogo de bancos (8), "Buscar mis bancos" (9), lectores de BCP/BBVA/Lemon (12) y revisión
  de seguridad. **Rosa:** registrar con la app cerrada sin correo (10), voucher (14), chat (15), limpieza
  (16), widget (17) y peso. **Patrick:** lo suyo más el correo con la app cerrada (11, hecha), los
  mensajes reales (24) y la prueba final.
- La 10 ya no depende de la 8 y su guía dice lo que de verdad falta. Las guías 8, 9 y 12 ahora le
  hablan al Claude de Ismael. Los mismos cambios están en las tarjetas de Jira (título con el turno y
  etiquetas `ismael-turno-N` y `rosa-turno-N`).
- Solo documentos: no cambió código.

## 2026-12-20 · El correo se revisa solo, en el momento en que pasa algo

- **Por qué:** en HONOR la revisión cada 30 minutos no corrió en más de una hora: una regla propia del
  sistema (`HN_USER_EXPERIENCE`) la atrasa mientras se usa el celular.
- **Ahora revisa también (UPCH-29), con la app cerrada:** 5 segundos después de un aviso de Gmail (de
  Gmail solo se mira que avisó, nunca el texto); al llegar un Yape o un SMS del banco, al instante y otra
  vez 3 minutos después con una alarma de Android; y al desbloquear, si la última fue hace más de 15
  minutos. La revisión cada 30 minutos queda de respaldo. Solo con el interruptor encendido.
- **Batería:** pedidos cercanos se juntan en uno (como mínimo 1 minuto entre revisiones) y el celular
  queda despierto como mucho unos 80 segundos. Permiso nuevo `WAKE_LOCK`, que Android da sin preguntar.
- **Correo:** la pantalla explica cuándo revisa y qué activar en HONOR y Huawei.
- Con la app cerrada, un Yape o SMS nuevo también se registra al instante si el interruptor está
  encendido. Eso adelanta la tarea 10 (UPCH-26) para ese caso.
- **Probado:** `flutter test` completo y `flutter analyze` sin errores ni advertencias. En un HONOR con
  Android 17, después de reiniciar y sin abrir la app, la "Última revisión" quedó en la hora del
  desbloqueo: la revisión corrió sola (pudo ser por el desbloqueo o por el reinicio). **No probado:** el
  texto nuevo de la pantalla (se cortó la conexión con el celular), el aviso de Gmail y la alarma de 3 minutos con un pago real, y la
  batería en un día. En HONOR, tras reinstalar, el servicio de avisos no volvió a conectarse hasta
  reiniciar.
- Revisado con DeepSeek: un solo candado de "no dormir" que se suelta al terminar, y la espera larga
  pasó a una alarma de Android para no dejar el celular despierto.

## 2026-12-20 · Correo con la app cerrada y pantalla de Correo guiada

- **Conectar el correo:** tres pasos con su botón. Dos abren la página exacta de Google (verificación en
  dos pasos y contraseñas de aplicación) y el tercero pega las 16 letras. Explica la contraseña aparte
  como una copia de la llave que se puede anular.
- **Revisar con la app cerrada (UPCH-29):** interruptor en Correo, apagado de fábrica. Usa el
  programador propio de Android (`JobScheduler`), sin descargar nada: cada 30 minutos o más, solo con
  internet y sin batería baja. Sigue después de reiniciar. Muestra la hora de la última revisión.
- **Un solo turno con la base de datos:** si la app sigue viva detrás de otra, revisa ella misma. Si está
  cerrada, `MotorSinPantalla.kt` enciende la parte en Dart sin pantalla, máximo 60 segundos, y la apaga.
  Si la persona abre la app en ese momento, el motor cierra la base de datos antes de que la app la abra.
- **Sin insistir:** si Gmail rechaza la contraseña, la tarea se apaga sola hasta reconectar.
- **Parte de la tarea 10 (UPCH-26):** el motor sin pantalla también anota los avisos en espera. Falta
  encenderlo apenas llega una notificación.
- Solo en la versión de prueba, el motor deja `ultima_revision_sin_pantalla.txt` con la hora, cuánto tardó
  y si terminó bien. No lleva datos del correo.
- **Probado:** `flutter test` completo (3 pruebas nuevas) y `flutter analyze` sin errores ni advertencias.
  En el celular: la pantalla nueva, encender el interruptor (Android programa la tarea y la conserva al
  reinstalar) y una vuelta con la app viva detrás. **No probado aún:** una vuelta con la app cerrada,
  porque HONOR no deja forzarla por adb y hay que esperar su turno; y el gasto de batería en un día.
- Revisado con DeepSeek: se corrigieron el motor que no arranca y el aviso doble de "terminé".

## 2026-12-20 · Primer SMS real del banco

- **Probado por Patrick en un HONOR con Android 17:** una transferencia real desde el Banco de la Nación,
  con el permiso de SMS activo, quedó anotada una sola vez y con el monto correcto (UPCH-23).
- No cambió código. **Falta:** un Yape real, el correo, y que SMS y correo del mismo pago queden en uno.

## 2026-12-20 · Anotar un mensaje pegado de otro banco, y pruebas en el celular

- **Probar lector de mensajes:** si la app no reconoce lo que pegaste, ahora ofrece **Gasté** y
  **Recibí**. Antes solo decía que no lo conocía y no había cómo anotarlo.
- **Probado en un HONOR con Android 17, con datos inventados:** confirmar un depósito, depósito
  adelantado que cruza de mes, deshacer el pago de una reserva, cambiar la fecha, la fila de Ajustes,
  anotar un mensaje pegado, la categoría propuesta y la pantalla del permiso de SMS.
- **Pruebas automáticas:** `flutter test` completo y `flutter analyze` sin errores ni advertencias.
- **No probado en el celular:** un SMS, una notificación o un correo reales; "¿Es el mismo pago?"; y la
  lista "Mensajes que no entendí" con un mensaje dentro.

## 2026-12-20 · "¿Gasté, recibí o no es?" y categoría propuesta

- **Mensajes que no entendí (UPCH-28):** cada mensaje pregunta "¿Qué fue?" con **Gasté**, **Recibí** y
  **No es un pago**. Si trae un monto, "Agregar" se abre con el monto, la fecha y el banco ya puestos, y
  con el mensaje a la vista. Nada se anota sin tocar Guardar. Sirve para cualquier banco sin lector.
- **Categoría propuesta (UPCH-27, primera parte):** "Agregar" propone una categoría por lo que escribes o
  por a quién se pagó, y dice por qué. Se cambia con un toque.
- **Aprende solo de lo que tocas:** después de elegir tres veces seguidas lo mismo para un nombre o una
  palabra, lo propone. Aceptar una propuesta sin tocarla no cuenta. Todo queda cifrado en el celular, sin
  internet ni inteligencia artificial, y se borra con su movimiento.
- **Probado:** `flutter test` completo y `flutter analyze` sin errores ni advertencias. **No probado en el
  celular.** La pregunta en la notificación espera la tarea 10.
- **Límite:** de un mensaje sin lector no se sabe a quién se pagó; solo se aprende si escribes una nota.

## 2026-12-20 · Recibir el SMS del banco cuando llega (variante aparte)

Desde Android 15 el celular oculta el texto de algunos avisos del banco, y la app no podía leer las
transferencias del Banco de la Nación (UPCH-23, aceptado por Ismael).

- **La app normal no cambia y no lleva el permiso.** Para armar la variante que sí lo lleva se agrega
  `yupanapay.leerSms=true` en `android/local.properties`, que no se sube a GitHub.
- **Viene apagado.** Se activa en Ajustes > Registro automático, donde se explica qué lee y qué no.
- **Solo el mensaje que llega**, nunca los que ya están guardados. Primero se mira quién lo envió: si no es
  el 20705, se descarta sin leer el texto.
- **No se anota dos veces:** con este permiso se ignora la notificación del mismo SMS. Un SMS largo que
  llega en partes se une antes de leerlo.
- **Textos:** la bienvenida y Registro automático ya no dicen que la app nunca pide ese permiso.
- **Probado:** `flutter test` completo, `flutter analyze` sin errores ni advertencias, las dos variantes
  compiladas (solo una contiene el permiso) y la lógica en Kotlin con textos inventados. **No probado:**
  un SMS real del banco en el celular.
- **Límite:** si se apaga "Banco de la Nación" pero el permiso sigue dado, el SMS espera cifrado hasta
  abrir la app y ahí se descarta. Solo se conoce el número del Banco de la Nación.

## 2026-12-20 · Reparto nuevo y herramientas para los tres Claude

- **Reparto:** Rosa hace también las tareas que eran de Ismael, empezando por la 8 y la 10. Leer el SMS
  del banco (tarea 13) pasa a Patrick; Ismael aceptó ese permiso, con límites que están en `CLAUDE.md`.
- **Nueva carpeta `docs/tareas/`:** una guía por cada tarea de Rosa, con archivos, pasos, errores comunes
  y el mensaje para pegar en su Claude.
- **Herramientas opcionales en `.claude/`:** PonyTail (escribir menos código), Graphify (mapa del código) y
  un revisor con DeepSeek. No van dentro de la app ni cambian lo que ve quien la usa.
- **Probado:** el mapa de Graphify con todo el código, sin enviar nada afuera, y el revisor. **No se
  cambió código de la app.**

## 2026-12-20 · Un pago que avisa por varios lados se cuenta una sola vez

Un mismo pago puede llegar por la app, por SMS y por correo (UPCH-24 y UPCH-15).

- **Cuándo son el mismo:** si los dos avisos traen número de operación, ese número decide. Si no,
  tienen que coincidir banco, monto y tipo, venir por caminos distintos y tener la hora del pago a 5
  minutos o menos. Un correo que llega horas después se une igual, porque se mira la hora escrita en
  el mensaje. Vale en cualquier orden, también de mi banco a mi Yape.
- **Si hay duda, la app pregunta** "¿Es el mismo pago?" en Inicio. Mientras tanto quedan los dos y
  los dos cuentan. Nunca une un caso dudoso sin un toque, y conserva la categoría que puso la persona.
- **Lo anotado a mano también se compara** con el aviso del banco, incluido el pago de una reserva.
- **Depósito adelantado (UPCH-15):** si llega unos días antes, aunque sea en el mes anterior, el
  ciclo nuevo va hasta el depósito siguiente y ya no sale de pocos días.
- **Inicio:** con el saldo por ciclo encendido se oculta "Te queda / Te pasaste por" del mes, porque
  contradecía al saldo del ciclo. En la pantalla del ciclo los montos quedan alineados.
- La base de datos no cambia de versión: usa columnas que ya estaban en la 6.
- **Probado:** `flutter test` completo y `flutter analyze` sin errores ni advertencias. En un HONOR
  con Android 17: bienvenida, saldo del ciclo, apartar y pagar una reserva, e instalar encima sin
  perder datos. **No probado en el celular:** la pregunta "¿Es el mismo pago?", confirmar un depósito,
  deshacer el pago de una reserva, ni avisos reales del banco.
- **Límite:** por ahora solo hay lectores de Yape y Banco de la Nación. Si un aviso se parece a
  varios movimientos a la vez, se pregunta por el más cercano.

## 2026-12-19 · Saldo diario hasta el próximo depósito y plata apartada

Para quien recibe su dinero una vez al mes (becarios, por ejemplo): la app dice cuánto puede gastar
**hoy** para llegar al siguiente depósito (UPCH-13, 14, 16, 17 y 18).

- **Viene apagado.** Quien ya usa la app ve Inicio igual que antes, hasta que lo encienda en
  Ajustes > "Hasta mi próximo depósito". En la bienvenida se puede encender con un dato opcional.
- **Inicio** muestra "Hoy puedes gastar". Con esto encendido se oculta el "Disponible por día" del
  mes, para no dar dos números a la misma pregunta.
- **Plata apartada (reservas):** lo que ya se sabe que se va a pagar no cuenta como libre. También se
  descuentan los gastos fijos que vencen antes del depósito, aunque caigan en el mes siguiente, y lo
  que la persona quiere guardar.
- **"¿Ya te depositaron?"** aparece el día esperado. Si la app ya había anotado ese ingreso sola, se
  elige y no se cuenta dos veces. Sumar lo que sobró es opcional y viene apagado.
- **Base de datos versión 6:** tablas `ciclos`, `reservas`, `reglas` y `correcciones`, y columnas
  nuevas en `movimientos` y `avisos` para lo que sigue. Solo agrega, no borra nada.
- **Probado:** `flutter test` completo (572) y `flutter analyze` sin errores ni advertencias. La
  actualización se probó desde las versiones 1 a 5. La copia de prueba se instaló en un HONOR con
  Android 17. **No probado:** recorrer estas pantallas en el celular.
- **Falta (UPCH-15):** si el depósito se adelanta y cae en el mes anterior (cobrar el 29 lo del día
  1), el ciclo nuevo sale de pocos días. Mientras tanto se corrige con "Cambiar la fecha".

## 2026-12-19 · Tareas repartidas entre los tres Claude

- **Nuevo `docs/TAREAS_POR_CLAUDE.md`:** lo que falta de la unión con el gestor de gastos, numerado
  y repartido entre Ismael, Rosa y Patrick, con los archivos de cada tarea, de cuál depende, las
  reglas para no chocar y el mensaje para pegar en cada Claude. **No se cambió código.**

## 2026-12-19 · Bloque 0 de la unión con el gestor de gastos: proteger los datos

Primer paso para traer a YupanaPay el saldo diario por ciclo de depósito, las reservas y lo
demás que ya funciona en el gestor de gastos (app Kotlin) del compañero de proyecto. Antes de
agregar nada se taparon fallos que podían costar datos. Tareas 0.2 a 0.5 del tablero.

- **La base de datos ya no se puede perder por una falla de la clave (UPCH-8).** Había dos
  caminos al desastre:
  - Si Android no entregaba la clave, la app creaba otra y la guardaba encima: los datos
    seguían ahí, pero nadie podía volver a abrirlos.
  - El paquete del almacén seguro trae de fábrica `resetOnError: true`: ante un error de
    lectura **borra** lo guardado y responde "no hay nada". Además comparte un solo almacén
    entre todos y se queda con la configuración del primero que lo usa, así que la
    contraseña del correo y la clave de la base tienen que abrirlo igual.

  Ahora hay una sola forma de abrirlo (`lib/datos/almacen_seguro.dart`, con esa opción
  apagada) y las reglas están en `lib/datos/base_de_datos/clave_de_la_base.dart`: la clave se
  crea solo en la primera instalación; si ya hay datos y no aparece, la app se detiene y
  muestra "No pudimos abrir tus datos", sin escribir nada.
- **Se leen los montos de mil soles o más (UPCH-9).** "S/ 1,000.00" se rechazaba a propósito
  porque faltaba un mensaje real; ya lo hay, del Banco de la Nación. La coma se acepta solo
  como separador de miles bien puesto: "10,50" o "1,000" se siguen rechazando.
- **Se lee la transferencia inmediata a otro banco** del Banco de la Nación ("Transf. Interb.
  Inm"), también con un mensaje real.
- **Copia de prueba (UPCH-11):** con `yupanapay.copiaDePrueba=true` en
  `android/local.properties` (no se sube a GitHub) la app se instala al lado de la verdadera,
  con otro nombre y sus propios datos. Sin esa línea todo se arma igual que antes, y si la
  computadora tiene la llave de firma definitiva, se niega a armarla para no confundirlas.
- **El correo ya no se salta ni vuelve a bajar nada (UPCH-10, era la mejora P4).** Antes miraba
  solo los 40 últimos y los bajaba otra vez en cada revisión. Ahora los trae por tandas de 20,
  del más antiguo al más nuevo, y recuerda hasta cuál leyó. La marca se guarda **después** de
  registrar cada tanda: si se corta a la mitad, se repite solo esa tanda y los repetidos se
  ignoran. También acepta cualquier cantidad de remitentes.
- **Avisa si Gmail anuló la contraseña (UPCH-10).** Antes seguía diciendo "Conectado". Ahora lo
  dicen la pantalla Correo (con un botón "Reconectar") y Ajustes, y la app deja de insistir sola.
  La falta de internet no se confunde con una contraseña rechazada.
- **Piezas nuevas que todavía no se ven en pantalla**, cada una con sus pruebas:
  - Clasificador que propone la categoría y aprende de lo que la persona corrige (UPCH-25). Son
    reglas y repeticiones, sin inteligencia artificial ni internet.
  - Reglas para no cansar con preguntas: monto mínimo, máximo por hora y silencio de noche (UPCH-25).
  - Entender frases como "18.50 almuerzo" y hallar el monto en el texto de un voucher (UPCH-30).
- **Probado:** `flutter analyze` sin errores ni advertencias y `flutter test` completo. Hubo una
  segunda revisión del código del correo y de la clave.
  **No probado:** nada en un celular; el correo con una cuenta real de Gmail; vouchers reales.
- **Al actualizar:** la primera revisión del correo repasa todo desde el día en que se conectó. No
  duplica, pero gasta más datos esa vez y pueden aparecer "por revisar" pagos que se habían perdido.

## 2026-12-19 · Guía para instalar desde cero y README para quien clone el proyecto

Preparación para abrir el repositorio a otras personas. **No se cambió código.**

- **Nuevo `docs/EMPEZAR_AQUI.md`:** instalar Git, Flutter y Android Studio desde cero en una
  computadora nueva (Windows, macOS y Linux), clonar el proyecto, bajar sus paquetes con
  `flutter pub get`, correr la app en un celular, y una tabla de problemas frecuentes.
  Los paquetes no están en el repositorio a propósito: se bajan con ese comando.
- **`README.md`:** sección nueva al inicio con los primeros pasos para quien clona, las
  instrucciones para una IA que continúe el trabajo, y una tabla con el mapa de todos los
  documentos `.md` y cuándo leer cada uno.
- **`docs/ARCHIVOS.md`:** agregado el documento nuevo.
- **Revisión previa a abrir el repositorio:** se buscó en los archivos y en todo el historial
  de Git nombres completos, celulares, números de cuenta, correos reales, contraseñas y
  archivos de firma. No se encontró ninguno: las pruebas usan nombres inventados y `XXXX`.
- **Probado:** la revisión del repositorio y del historial. **No probado:** nada en un
  celular; no se tocó código.

## 2026-11-16 · Plan maestro reescrito y mensaje para continuar con cualquier IA

Hecho desde el chat de Claude (modelo Fable 5.2), a pedido de Ismael, que desde ahora puede
usar otras IA. **No se cambió código.**

- **`docs/PLAN_MAESTRO.md` reescrito entero** (segunda versión), con el estado real después
  de la Fase 4, el refuerzo de seguridad, la llave de firma y la versión 0.9.0. Novedades:
  - Está escrito para cualquier IA, no solo para Claude.
  - Explica qué cambió de fondo: ya hay otras personas con datos en la app.
  - Tabla nueva de pruebas pendientes (T1 a T12) y de problemas abiertos (A1 a A12).
  - Orden de trabajo en siete bloques. Primero recoger lo que encontró la familia y probar
    la versión final; después, la copia de seguridad, con los puntos que su diseño debe
    resolver.
  - **Sección nueva, "Qué hacer cuando algo falla":** quince casos con su salida.
  - Veinticuatro errores probables, con seis nuevos (Dependabot, creer que se recuerda el
    proyecto, reescribir documentos, numeración de versiones, compilar fuera de la laptop,
    romper las promesas a los usuarios).
- **Nuevo `docs/PROMPT_PARA_CONTINUAR.md`:** el mensaje que Ismael pega al empezar con una IA
  nueva. Sirve aunque la IA no pueda ejecutar comandos ni ver el repositorio.
- **Nuevo `AGENTS.md`** en la raíz: aviso corto para las herramientas que buscan ese nombre;
  remite a `CLAUDE.md` y al plan.
- **`docs/ESTRATEGIA_DE_CRECIMIENTO.md` ajustada:** dónde estamos (entrando a la etapa 1 con
  una excepción anotada); gastos fijos, presupuestos y metas ya no pueden ser funciones de
  pago porque se entregaron gratis; nota sobre código público y pago; referencias al plan nuevo.
- **`CLAUDE.md`:** aclara que vale para cualquier IA y que ya hay otras personas usando la app.
- **Encontrado en la revisión (sin corregir, está en el plan):**
  - Si falta `android/key.properties`, la versión final se firma con la llave de prueba sin
    avisar; un instalador así no puede actualizar la app de la familia.
  - GitHub (Dependabot) abrió 8 propuestas de actualización; varias rompen el código si se
    aceptan sin revisar.
  - La versión 0.9.0 se entregó sin abrirla en ningún celular.
- **Probado:** en una copia limpia del commit `348c782`, `flutter test` pasa las 257 pruebas
  y `flutter analyze` da 0 errores y 0 advertencias (57 avisos informativos).
  **No probado:** nada en un celular.
- **Archivos nuevos:** `docs/PROMPT_PARA_CONTINUAR.md`, `AGENTS.md`.
- **Archivos modificados:** `docs/PLAN_MAESTRO.md`, `docs/ESTRATEGIA_DE_CRECIMIENTO.md`,
  `CLAUDE.md`, `docs/PENDIENTES.md`, `docs/ARCHIVOS.md`.

## 2026-11-28 · Primera instalación en otro celular: Play Protect bloquea el APK

Solo documentos; no se tocó código.

- El compañero de proyecto de Ismael no pudo instalar el APK desde WhatsApp en su Redmi
  13C (Android 15, HyperOS 2). Leyendo el registro del celular: el archivo llegó completo
  (mismo MD5 que el original), Play Protect lo analizó como sano, pero lo **rechazó** por
  la "protección mejorada contra fraudes" de Google: bloquea apps que llegan por WhatsApp,
  navegador o archivos y piden leer notificaciones. Le pasará a cualquier Android, no solo
  a Xiaomi.
- Se instaló por cable desde la computadora de Ismael (Google no aplica ese bloqueo ahí).
  En Xiaomi hizo falta además activar "Instalar vía USB". La app abre sin errores.
- `docs/GUIA_INSTALACION.md`: nueva sección con las dos salidas (instalar por cable o
  apagar Play Protect un momento y volver a encenderlo).
- `docs/PENDIENTES.md`: lo que falta probar en ese celular y la decisión sobre Play Store.
- **Probado:** instalación por cable y que la app abre. **No probado:** bienvenida, permiso
  de notificaciones, un Yape real ni el funcionamiento con la app cerrada en ese celular.

## 2026-11-16 · Documentos al día antes de repartir la app

Solo documentos, sin tocar código (no hizo falta volver a correr las pruebas).

- `README.md`: el estado ahora dice "versión 0.9.0, en prueba con familiares y amigos" y
  enlaza `docs/GUIA_INSTALACION.md`; se aclara que los pasos con `flutter run` son para
  quien arma la app desde el código.
- `docs/PENDIENTES.md`: dónde está el instalador que se reparte, y que Ismael ya copió la
  llave de firma a un USB (falta la segunda copia).

## 2026-11-16 · Llave de firma propia y versión 0.9.0 para la familia de Ismael

Estado: **el instalador nuevo no se probó en ningún celular** (el de Ismael ya no estaba
conectado, y además no puede instalarlo sin desinstalar su versión de prueba).

Ismael quiere que su familia instale la app para probarla con él. Decidió: que Claude cree la
llave, dejar el identificador `pe.yupanapay.yupanapay` como definitivo, y que su propio
celular siga con la versión de prueba hasta que exista la copia de seguridad.

- **Llave de firma propia.** Se creó fuera del proyecto, en
  `C:\Users\ASUS\yupanapay-llave\` (archivo `yupanapay-llave.jks` y `key.properties` con su
  contraseña, generada al azar). Nada de eso está en GitHub ni en la conversación.
  **Si se pierde, nunca más se podrá actualizar la app de quienes la instalaron.**
- `android/app/build.gradle.kts`: la versión final se firma con esa llave, leyendo
  `android/key.properties`. Si el archivo no existe, usa la llave de prueba.
- Versión `0.9.0+10` en `pubspec.yaml` y en Ajustes > Acerca de.
- Nueva `docs/GUIA_INSTALACION.md`: pasos para que otra persona instale el APK, dé el
  permiso de notificaciones (incluido el "ajuste restringido") y escriba su nombre completo.
- Se comprobó que el instalador quedó firmado con la llave nueva (certificado "YupanaPay").
- **Probado:** las 257 pruebas automáticas, `flutter analyze` y la firma del instalador.
  **No probado:** instalarlo y abrirlo en un celular. La primera instalación conviene
  hacerla con Ismael al lado.

## 2026-11-16 · Pausa de desarrollo: Ismael prueba la app unos días

No cambió código. Se dejó escrito en `docs/PENDIENTES.md` (sección "Dónde estamos") qué
quedó instalado, qué conviene probar y qué sigue después. Se le entregó a Ismael el
instalador de la versión final para su propio celular (firmado con la llave de prueba; no
sirve para repartir).

## 2026-11-16 · Refuerzo de seguridad (partes 1 a 7 del plan de Ismael)

Estado: **falta que Ismael lo pruebe en su celular.** Está instalado; la app abre sin errores.
Ismael pidió hacer todo lo posible de una vez; lo que requiere su decisión quedó en
`docs/PENDIENTES.md`.

**Parte 1 · Secretos y GitHub**

- Se revisó todo el historial de Git: no hay contraseñas, llaves ni archivos de firma. Los
  correos, números de operación y nombres de las pruebas son inventados.
- `.gitignore` ahora excluye también en la raíz `key.properties`, `*.jks`, `*.keystore`,
  `.env` y `local.properties`.
- Nuevo `.github/dependabot.yml`: GitHub revisa cada semana los paquetes de Dart y de Android.
- `flutter pub outdated`: hay versiones mayores nuevas de `fl_chart`, `flutter_riverpod`,
  `go_router`, `google_fonts` y `flutter_lints`. No se actualizó nada (son decisiones tomadas
  y cambios grandes); ninguna es una corrección de seguridad urgente conocida.

**Parte 2 · PIN de 6 números y bloqueo por intentos** (cambia una decisión de `CLAUDE.md`,
aprobada por Ismael)

- El PIN nuevo tiene exactamente 6 números (bienvenida, Ajustes y pantalla de bloqueo).
- Quien tenga un PIN de 4 o 5 números entra con él una vez y la pantalla de bloqueo le pide
  crear uno de 6, con su mismo teclado propio (sin `TextField` ni diálogos). Si cierra la
  app antes de crearlo, su PIN antiguo sigue sirviendo. No se pierde ningún dato.
- Bloqueo por intentos: cada 5 fallos seguidos la espera crece (30 segundos, 2 minutos,
  10 minutos, 30 minutos y luego 1 hora). Los fallos y la espera se guardan en la base:
  cerrar y abrir la app no reinicia la cuenta. Entrar bien (con PIN o huella) la borra.
- Hash del PIN: medido en el celular de Ismael, 30 000 vueltas tardan 0,47 s; 100 000,
  1,5 s; 200 000, 3,2 s. Se dejó en 30 000 (en un celular modesto ya serían 1 a 2 segundos)
  y ahora se guarda con cuántas vueltas se calculó cada PIN, para poder subirlo después sin
  dejar a nadie fuera. Un PIN guardado antes sigue funcionando.

**Parte 3 · Datos guardados**

- Base cifrada: comprobado en el celular que el archivo no empieza como un SQLite normal
  (está cifrado), y que la versión final ("release") incluye el motor de cifrado.
- La lista de espera de avisos (`ColaDeAvisos.kt`) ahora se guarda cifrada con una llave del
  almacén de Android (nuevo `CifradoLocal.kt`). Una lista vieja sin cifrar se cifra al abrir.
- Registros técnicos: nuevo `lib/core/utilidades/registro.dart`. Solo anota qué falló y la
  clase de error, nunca el mensaje (que podría traer parte de un aviso o correo).
- Excel: antes de exportar se avisa que el archivo sale sin protección.
- Nueva opción en Ajustes > PIN y huella: "Ocultar la app en capturas". **Apagada de
  fábrica**; la enciende Ismael si quiere.

**Parte 4 · Lo que entra a la app**

- Confirmado: ninguna consulta se arma pegando texto de la persona.
- Descripción y nombre de a quién se pagó: tope de 120 letras y sin saltos de línea, también
  para lo que llega desde un aviso o un correo. Monto: hasta 7 cifras. Categoría: 20 letras.
- Excel: prueba nueva de que un texto que empieza con `=`, `+`, `-` o `@` queda como texto.
- Correos: no se descargan los de más de 500 KB; el texto se recorta a 20 000 letras.
  Pruebas con un correo de 5 MB y con correos mal formados: no cuelgan la app.

**Parte 5 · Conexiones**

- `android:usesCleartextTraffic="false"`: Android prohíbe conexiones sin cifrar.
- El correo se conecta cifrado y el paquete rechaza certificados inválidos (revisado en su
  código: la app no le pasa ninguna excepción).
- La letra Nunito ya no se descarga (hecho en la entrada anterior).

**Parte 6 y 7 · Documentos**

- Nuevo `docs/SEGURIDAD.md` y `README.md` reescrito (decía "Fase 0" y "sin internet").

**Probado:** las 257 pruebas automáticas (36 nuevas o adaptadas), `flutter analyze`, la app
instalada abre sin errores, la base está cifrada en el celular y la versión final trae el
cifrado. **No probado:** que la versión final abra los datos en pantalla (el celular estaba
bloqueado), el PIN nuevo y la espera usados a mano, la cola cifrada con un aviso real, la
opción de ocultar capturas, y un certificado inválido de verdad contra el correo.

## 2026-11-16 · La letra Nunito va dentro de la app y el pago con Yape ya no se duplica

Estado: **falta que Ismael lo pruebe en su celular.** Está instalado; la app abre sin errores.

Son los puntos P2 y P1 del plan maestro (bloque B). Ismael aprobó la descarga de la letra y
la regla de "el mismo día".

**P2 · Letra Nunito sin internet**

- Se descargaron cinco archivos de la letra Nunito (Regular, Medium, SemiBold, Bold y
  ExtraBold; unos 125 KB cada uno, licencia libre SIL OFL) a `assets/google_fonts/`. Vienen
  de la dirección oficial de Google Fonts y se comprobó la huella (SHA-256) de cada uno
  contra la que trae el paquete `google_fonts`.
- `lib/main.dart` ahora prohíbe bajar letras de internet
  (`GoogleFonts.config.allowRuntimeFetching = false`). Desde hoy la app solo usa internet
  para leer el correo, como dice la promesa.

**P1 · Pago con Yape anotado dos veces**

- Antes: si anotabas un pago con "Pagué con Yape" y después llegaba el correo de ese mismo
  pago, quedaban dos gastos.
- Ahora (`lib/datos/registrador_avisos.dart`): cuando llega el correo de un pago con Yape,
  la app busca un gasto anotado a mano, con método Yape, del mismo monto y del mismo día.
  Si hay **exactamente uno**, no crea otro: deja el tuyo con su categoría y solo completa
  a quién le pagaste si lo habías dejado vacío. Si hay más de uno, no adivina y registra el
  del correo "por revisar".
- 4 pruebas nuevas en `test/correos_test.dart`.

**Probado:** las 244 pruebas automáticas, `flutter analyze`, que los cinco archivos de letra
van dentro del instalador y que la app abre en el celular sin errores de letra.
**No probado:** ver la letra con el celular sin internet, y el caso real de anotar un pago
con Yape y recibir después su correo.

## 2026-11-16 · "Disponible por día" ahora descuenta los gastos fijos que faltan pagar

Estado: **falta que Ismael lo pruebe en su celular.** Está instalado.

Ismael probó el ícono y la Fase 4 ("todo lo demás funciona excelente") y decidió cambiar la
fórmula: los gastos fijos que todavía no se pagaron este mes ya son plata comprometida, así
que no deben repartirse entre los días.

- **Fórmula nueva:** (ingresos − gastos − lo que quiere guardar − gastos fijos sin pagar
  este mes) / días que faltan. Sigue sin ser nunca negativa.
- **Cuando marcas "Ya lo pagué", el número del día no cambia:** el monto deja de estar "por
  pagar" y pasa a ser un gasto anotado. Se cuenta una sola vez.
- **Inicio lo explica:** debajo del mini resumen aparece una nota, "Tu Disponible por día ya
  descuenta S/ X de gastos fijos que te faltan pagar este mes". Si lo que queda no alcanza
  para pagarlos, lo dice y el disponible queda en cero.
- Archivos: `lib/dominio/calculos.dart` (el cálculo), `lib/ui/pantallas/inicio_pantalla.dart`
  (lo usa y muestra la nota), `test/calculos_test.dart` y `test/planes_test.dart` (pruebas),
  `CLAUDE.md` (la fórmula escrita en "Decisiones ya tomadas").
- **Probado:** todas las pruebas automáticas y `flutter analyze`. **No probado:** verlo en el
  celular con gastos fijos reales.

## 2026-11-16 · Ícono propio (la llama) y Fase 4: gastos fijos, presupuestos y metas

Estado: **falta que Ismael lo pruebe en su celular.** Está instalado; la app abre sin errores.

**Ícono de la app**

- Ismael entregó la imagen (una llama con chullo y lentes, fondo morado). Ahora es el ícono
  de YupanaPay en lugar del de Flutter.
- Se recortó de la imagen y se generó en los 5 tamaños que pide Android, en dos formas: el
  ícono "adaptable" (Android 8 en adelante; cada celular lo recorta con su propia forma) y
  el clásico para Android más antiguo.
- También quedó una copia de 512 x 512 para la ficha de Play Store: `docs/icono/`.
- No se descargó nada: se hizo con una herramienta que ya trae Windows.
- **Por saber:** la imagen original mide unos 680 píxeles. Alcanza para el celular, pero para
  Play Store conviene tener la imagen original en mayor tamaño (1024 o más).

**Fase 4** (se abren desde Inicio > Accesos rápidos, o desde Estadísticas > Más herramientas)

- **Gastos fijos:** lista de los pagos de todos los meses (nombre, monto, día en que vence,
  categoría y con qué se paga). Muestra cuánto suman, cuánto falta pagar este mes y el
  estado de cada uno ("Vence en 3 días", "Vence hoy", "Venció ayer", "Pagado este mes").
  - El botón "Ya lo pagué" anota ese pago como un gasto de hoy (entra en los totales y en
    "Disponible por día"). "Deshacer" lo quita. Cada mes vuelven a estar pendientes.
  - Un gasto del día 31 vence el último día en los meses más cortos.
- **Presupuestos:** un límite de gasto al mes por categoría, con una barra que se llena con
  lo gastado. Verde si va bien, amarilla desde el 80% y roja desde el 100%; además lo dice
  con palabras ("Cuidado: solo te quedan...", "Te pasaste por...").
- **Metas de ahorro:** para qué, cuánto y (opcional) para cuándo. "Sumar ahorro" lleva la
  cuenta de lo juntado. Si tiene fecha, calcula cuánto apartar cada mes. La app solo lleva
  la cuenta: no mueve dinero ni cambia los totales.
- **Avisos en Inicio:** aparece una tarjeta si un gasto fijo vence en 3 días o menos (o ya
  venció), o si un presupuesto pasó el 80%. Como mucho tres a la vez.
- **Base de datos (versión 4 a 5):** tres tablas nuevas. Los datos anteriores se conservan.
- **Al eliminar una categoría:** sus gastos fijos pasan a "Otros" y su presupuesto se quita.
- **Lo que NO se hizo, a propósito:**
  - "Disponible por día" no cambió su fórmula: no descuenta los gastos fijos que faltan
    pagar ni lo de las metas. Es una decisión de Ismael (ver PENDIENTES).
  - La app no detecta sola los gastos fijos ni manda recordatorios con el celular bloqueado:
    los avisos se ven al abrir la app. Los recordatorios necesitarían descargar un paquete.
  - Si la app ya anotó sola un pago (por un aviso del banco) y además se toca "Ya lo pagué",
    queda dos veces. La pantalla lo advierte; hay que borrar uno en el Historial.
- **Probado:** 239 pruebas automáticas pasan (antes 216); `flutter analyze` sin errores ni
  advertencias; la app compila, se instaló por USB y abre sin errores en el registro técnico.
- **No probado:** ver el ícono y usar las tres pantallas en el celular (eso lo hace Ismael),
  y la actualización de la base de datos con sus datos reales más allá de que la app abre.
- **Archivos nuevos:** `lib/dominio/planes.dart`, `lib/datos/repositorio_planes.dart`,
  `lib/ui/estado/proveedores_planes.dart`, `lib/ui/componentes/planes_widgets.dart`,
  `lib/ui/pantallas/gastos_fijos_pantalla.dart`, `lib/ui/pantallas/presupuestos_pantalla.dart`,
  `lib/ui/pantallas/metas_pantalla.dart`, `test/planes_test.dart`,
  `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`,
  `android/app/src/main/res/values/colors.xml`, los `ic_launcher_foreground.png` y
  `docs/icono/icono_play_store_512.png`.
- **Archivos modificados:** `lib/datos/base_de_datos/base_de_datos.dart` (y su `.g.dart`),
  `lib/datos/repositorio_drift.dart`, `lib/ui/navegacion/rutas.dart`,
  `lib/ui/pantallas/inicio_pantalla.dart`, `lib/ui/pantallas/estadisticas_pantalla.dart`,
  `lib/ui/pantallas/proximamente_pantalla.dart` y los `ic_launcher.png`.
## 2026-11-16 · Estrategia de crecimiento

Hecho desde el chat de Claude (modelo Fable 5.2), a pedido de Ismael. **No se cambió código.**

- **Documento nuevo: `docs/ESTRATEGIA_DE_CRECIMIENTO.md`.** Cómo llevar la app a Play Store
  y ganar dinero con ella sin perjudicar a quien la usa. Contiene:
  - Nueve promesas a los usuarios que mandan sobre cualquier idea de ingreso (lo gratis
    sigue gratis, sin anuncios que rastreen, los datos siempre se pueden sacar).
  - Seis etapas, cada una con condiciones medibles para pasar a la siguiente.
  - Cuatro caminos para Play Store, del más completo al más seguro, y qué hacer ante cada
    rechazo. La versión completa sigue como APK.
  - Siete formas de ganar dinero comparadas: se recomiendan el pago único "Pro", el apoyo
    voluntario y una versión para negocios que cobran con Yape; se descartan anuncios,
    comisiones de bancos y venta de datos.
  - Quince imprevistos, cada uno con su señal y dos salidas.
  - Cinco preguntas para decidir ante un caso que no esté previsto.
- **Reglas de Google comprobadas hoy:** las funciones de pago dentro de una app de Play se
  cobran con el sistema de Google; la comisión para desarrolladores pequeños ronda el 15%;
  Perú admite cobrar, con pago por transferencia desde 100 dólares acumulados.
- **Sin comprobar (lo tiene que consultar Ismael):** impuestos en Perú y obligaciones de la
  ley de protección de datos. Los precios en soles son hipótesis.
- **Archivo nuevo:** `docs/ESTRATEGIA_DE_CRECIMIENTO.md`.
- **Archivos modificados:** `CLAUDE.md`, `docs/PLAN_MAESTRO.md`, `docs/PENDIENTES.md`,
  `docs/ARCHIVOS.md` (enlaces a la estrategia).

## 2026-11-16 · Revisión completa del proyecto y plan maestro

Hecho desde el chat de Claude (modelo Fable 5.2), a pedido de Ismael. **No se cambió código.**

- **Documento nuevo: `docs/PLAN_MAESTRO.md`.** Guía para cualquier versión de Claude que
  continúe: estado revisado, orden de trabajo por bloques, riesgos, errores probables con su
  prevención, cómo debe quedar la app para que otros la instalen, el camino a Play Store y a
  "Iniciar sesión con Google", y preguntas abiertas para Ismael.
- **Revisión:** se leyeron los lectores, las reglas, el registrador, la conexión con el
  correo, los tres archivos de Kotlin, el manifiesto y la configuración de Android.
- **Problemas encontrados (sin corregir todavía; son el bloque B del plan):**
  - Un pago con Yape puede quedar dos veces: una por el botón "Pagué con Yape" y otra por el
    correo del mismo pago.
  - La letra Nunito no está dentro de la app; ahora que hay permiso de internet, se descarga
    de servidores de Google al abrir.
  - El nombre completo (para reconocer las cuentas propias) no se pide en la bienvenida.
  - Cada revisión del correo vuelve a bajar los correos ya vistos.
  - `README.md`, la guía y el número de versión están atrasados.
- **Deuda de pruebas en el celular:** diez casos sin comprobar con avisos reales (tabla 2.3
  del plan). El más urgente: un Yape con "cód. de seguridad", porque Android 15 y superiores
  pueden ocultar ese texto a las apps que leen notificaciones.
- **Reglas de Google comprobadas hoy en sus páginas:** prueba cerrada con 12 personas
  durante 14 días para cuentas nuevas de Play; permiso "restringido" para leer Gmail; los
  "ajustes restringidos" al instalar por APK; y la verificación de desarrollador que Google
  extenderá a todo el mundo en 2027, también para apps instaladas fuera de la tienda.
- **Probado:** en una copia limpia del commit `a892fa6`, `flutter test` pasa las 216 pruebas
  y `flutter analyze` da 0 errores y 0 advertencias (51 avisos informativos).
  **No probado:** nada en el celular; los problemas se encontraron leyendo el código.
- **Archivo nuevo:** `docs/PLAN_MAESTRO.md`.
- **Archivos modificados:** `CLAUDE.md` (enlace al plan), `docs/PENDIENTES.md`,
  `docs/ARCHIVOS.md`.

## 2026-11-16 · Correo comprobado con el Gmail real; bienvenida y app de SMS para cualquiera

Estado: **falta que Ismael lo confirme usándolo** (un pago con Yape después de conectar).

- **Ismael conectó su Gmail.** Comprobado por el cable USB, mirando el registro técnico:
  - La app entra a Gmail con la contraseña de aplicación y busca sin errores.
  - Encontró 1 correo de Yape del día de conexión. Como llegó antes de conectar, no lo
    anotó (correcto).
  - **El lector entiende ese correo real tal como llega del servidor.** Era la duda más
    grande de la Fase 3. Falta ver lo mismo con un correo del Banco de la Nación.
- **Registro técnico del correo:** cada vez que revisa, la app anota un resumen con solo
  cantidades (cuántos correos, cuántos anotó, cuántos ignoró y si el lector los entiende).
  Nunca escribe el contenido de un correo.
- **Ismael recordó que la app debe poder publicarse en Play Store y ser fácil de configurar
  para cualquiera.** Dos cambios en esa dirección:
  - **Bienvenida:** el paso de permisos ya no es de muestra. Explica el registro automático
    y tiene un botón "Activar ahora" que abre los ajustes del celular; muestra "Activado"
    cuando ya está. Se quitó la opción de "leer SMS", porque la app no pide ese permiso.
    Avisa que el correo se conecta después, en Ajustes > Correo.
  - **App de SMS de cada celular:** antes se escuchaba solo "Mensajes de Google". Ahora la
    app le pregunta a Android cuál es la app de SMS del teléfono (no necesita permiso), así
    que también sirve en celulares que usan la de Samsung u otra. **No probado** en un
    celular con otra app de SMS.
- **Lo que falta para Play Store** quedó ordenado en `docs/PENDIENTES.md`, con los dos
  obstáculos reales: la declaración del permiso de notificaciones ante Google y que la
  contraseña de aplicación de Gmail es difícil para la mayoría.
- **Probado:** 216 pruebas automáticas pasan; la app compila y está instalada en el celular.
- **Archivos modificados:** `lib/ui/estado/proveedores.dart`,
  `lib/ui/pantallas/onboarding_pantalla.dart`, `ServicioNotificaciones.kt`.

## 2026-11-15 · Fase 3, partes 3B y 3C: conectar Gmail y registrar los correos

Estado: **conexión con Gmail comprobada el 16 nov 2026** (ver la entrada de arriba). Falta
confirmar un correo nuevo anotado de principio a fin.

- **Decisión de Ismael:** conectar Gmail con una "contraseña de aplicación". No usa Outlook.
- **Paquete nuevo (avisado antes de descargar): `enough_mail` 3.0.0.** Sabe hablar con
  servidores de correo y descifrar el formato de los correos. Trajo consigo 8 paquetes
  pequeños que necesita (cifrado y lectura de formatos).
- **Cambio en una decisión del proyecto:** la app ya no es "sin internet". Ahora tiene el
  permiso de internet y lo usa para una sola cosa, que se activa a mano: leer el correo. Los
  movimientos siguen guardados solo en el celular. `CLAUDE.md` quedó actualizado.
- **Pantalla nueva: Ajustes > Correo (pagos con Yape).** Explica qué hace la app con el
  correo, da los pasos para crear la contraseña de aplicación, y permite conectar, revisar
  ahora y desconectar.
- **Qué hace con el correo:**
  - Solo busca correos de `notificaciones@yape.pe` y `BancaMovil_BN@bn.com.pe`.
  - Abre el buzón en modo solo lectura: no borra, no mueve, no envía ni marca como leído.
  - Solo cuenta los correos que llegan después de conectar; los anteriores no se anotan.
  - Lo revisa al abrir la app o volver a ella, como mucho cada 5 minutos. Con la app cerrada
    no lo revisa.
- **La contraseña** se guarda en el almacén cifrado de Android (el mismo de la clave de la
  base de datos), nunca en los ajustes ni en la base de datos. Al desconectar se borra.
- **Reglas (3B):**
  - El correo del banco y su SMS "Efectuaste…" se juntan en un solo movimiento, llegue
    primero el que llegue. El movimiento gana el nombre del beneficiario, que el SMS no trae.
  - Si el beneficiario eres tú, queda "entre mis cuentas". Los tres avisos de un envío a tu
    propio Yape (SMS, notificación de Yape y correo) dan un solo movimiento.
  - Si ya revisaste el movimiento, el correo no le cambia nada.
  - Un correo no se registra dos veces (por su identificador y por el número de operación).
  - La publicidad se ignora. Un correo de operación que no se entiende va a "Mensajes que no
    entendí".
  - Los interruptores de Yape y Banco de la Nación de Registro automático también valen para
    los correos.
- **Correos "con diseño":** se convierten a texto simple antes de leerlos
  (`lib/datos/texto_de_correo.dart`). Si un correo trae dos versiones, se usa la que el
  lector entienda.
- **Base de datos (versión 3 a 4):** se anota el formato de cada aviso, para saber cuáles ya
  se juntaron. Los datos anteriores se conservan.
- **Probado:** 216 pruebas automáticas pasan (antes 194), con un Gmail de mentira; la app
  compila para Android.
- **No probado, y es lo importante:** entrar a un Gmail real, que el buscador de Gmail
  encuentre esos correos, y que el texto que llega del servidor calce con los lectores (se
  escribieron con el texto copiado desde Gmail). Es probable que haya que ajustar algo con el
  primer correo real.
- **Archivos nuevos:** `lib/datos/cliente_correo.dart`, `lib/datos/texto_de_correo.dart`,
  `lib/ui/pantallas/correo_pantalla.dart`, `test/correos_test.dart`.
- **Archivos modificados:** `pubspec.yaml`, `pubspec.lock`,
  `android/app/src/main/AndroidManifest.xml`, `lib/datos/base_de_datos/base_de_datos.dart`
  (y su `.g.dart`), `lib/datos/registrador_avisos.dart`, `lib/dominio/reglas_avisos.dart`,
  `lib/ui/estado/proveedores.dart`, `lib/ui/componentes/vigilante_avisos.dart`,
  `lib/ui/navegacion/rutas.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`, `CLAUDE.md`.

## 2026-11-15 · Fase 3, parte 3A: lectores de los dos correos

Estado: **falta que Ismael la pruebe en su celular.** Esta parte solo LEE el texto de un
correo pegado a mano; la app todavía no se conecta a ningún correo.

- **Ismael pidió empezar la Fase 3** (correos).
- **Dos lectores nuevos**, escritos con los dos correos reales que pegó Ismael:
  1. Correo de Yape "¡Acabas de yapear exitosamente!": un pago que hiciste. Saca monto,
     nombre del beneficiario, fecha y hora, y número de operación. Es justo lo que hoy se
     anota a mano, porque Yape no manda notificación al pagar.
  2. Correo del Banco de la Nación "Constancia de operación", para "Transferencia a
     Contacto". Saca el total cargado (con comisiones), beneficiario, banco de destino,
     fecha y hora, y número de operación.
- **Cómo leen:** un correo es una lista de "etiqueta: valor". Se busca cada etiqueta conocida
  y se toma lo que hay hasta la siguiente. Si falta un dato importante o tiene otra forma, el
  correo no se reconoce (no se adivina). Otro tipo de operación del banco tampoco se
  reconoce todavía.
- **Reconocer tu nombre, mejorado:** los correos lo escriben distinto. Ahora también vale
  una inicial ("ANA TORRES R.") y el último apellido cortado (el correo del banco corta el
  nombre a 30 letras). Sigue exigiendo que al menos una palabra calce entera.
- **Repetidos:** cada correo trae número de operación; con él se sabrá si ya se registró.
- **Pantalla "Probar lector de mensajes":** ahora también entiende un correo pegado, y
  muestra el banco de destino y el número de operación.
- **Lo que falta decidir (Ismael):** cómo llegará el correo a la app. Las opciones están en
  `docs/PENDIENTES.md`. Hasta decidirlo no se agrega ningún permiso ni paquete.
- **Probado:** 194 pruebas automáticas pasan (antes 178). **No probado:** en el celular; y
  falta ver si el texto llega igual cuando la app lea el correo sola (los lectores se
  hicieron con el texto copiado desde Gmail).
- **Archivo nuevo:** `test/lectores_correos_test.dart`.
- **Archivos modificados:** `lib/dominio/lectores_mensajes.dart`,
  `lib/dominio/reglas_avisos.dart`, `lib/ui/pantallas/probar_lector_pantalla.dart`.

## 2026-11-15 · Fase 2, parte 2F: encender por banco, "Pagué con Yape" y limpieza

Estado: **falta que Ismael la pruebe en su celular.** Con esto la Fase 2 queda completa en
el código; lo que sigue es usarla y corregir lo que aparezca.

- **Ismael confirmó que la app ya registra sola** sus avisos, y pidió seguir avanzando y
  tener dónde avisar si algo no se registra.
- **Dónde avisar de un problema:** sección nueva al inicio de `docs/PENDIENTES.md` ("Avisos
  que no se registraron o se registraron mal") y una plantilla de Issue en GitHub
  (`.github/ISSUE_TEMPLATE/aviso-no-registrado.md`). Claude los revisa al empezar cada sesión.
- **Encender o apagar por banco:** en Ajustes > Registro automático hay dos interruptores,
  Yape y Banco de la Nación. Si apagas uno, sus avisos se descartan: no se anotan ni se
  guardan. Empiezan encendidos.
- **"Pagué con Yape":** botón nuevo en Inicio. Yape no manda notificación cuando tú pagas,
  así que esos gastos se anotan a mano; el botón abre el formulario con "Yape/Plin" ya
  elegido, y solo falta el monto y la categoría.
- **Se quitó lo temporal:** la fila 'Prueba: crear un movimiento "por revisar"' de Ajustes y
  el botón "Registrar como si acabara de llegar" de la pantalla de prueba. "Probar lector de
  mensajes" vuelve a ser solo para mirar: no guarda nada.
- **Ajustes > Información de la app** ahora dice "Fase 2".
- **Probado:** 178 pruebas automáticas pasan (antes 179: se quitaron las 6 del botón
  temporal y se agregaron 5 nuevas) y la app compila para Android.
  **No probado:** nada de esta parte en el celular.
- **Archivos nuevos:** `.github/ISSUE_TEMPLATE/aviso-no-registrado.md`.
- **Archivos modificados:** `lib/ui/estado/proveedores.dart`, `lib/ui/navegacion/rutas.dart`,
  `lib/ui/pantallas/agregar_movimiento_pantalla.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `lib/ui/pantallas/inicio_pantalla.dart`, `lib/ui/pantallas/permisos_pantalla.dart`,
  `lib/ui/pantallas/probar_lector_pantalla.dart`, `test/avisos_del_celular_test.dart`,
  `test/marcas_fase2_test.dart`, `test/probar_lector_test.dart`, `docs/PENDIENTES.md`.

## 2026-11-15 · Fase 2, parte 2E: que la escucha de avisos no se detenga

Estado: **falta que Ismael la pruebe en su celular** (junto con la 2D).

- **Pedido de Ismael:** dejar hecha ya toda la función de leer mensajes, sin esperar uno o
  dos días a probar cada parte; las mejoras vendrán después. Por eso la 2E se hizo antes de
  confirmar la 2D.
- **El servicio se reconecta solo:** si Android lo desconecta (por ejemplo, para ahorrar
  batería), le pide que lo vuelva a conectar. Al reiniciar el celular, Android lo enciende
  solo: no hace falta abrir la app.
- **Con la app cerrada no se pierde nada:** los avisos quedan en espera y se anotan al
  abrirla (esto ya venía de la 2D).
- **Ahorro de batería:** en Ajustes > Registro automático hay una sección nueva, "Para que
  no deje de escuchar". Dice si el celular le aplica el ahorro de batería a YupanaPay y, si
  es así, explica cómo quitarlo y abre los ajustes de la app. La app no pide ese cambio
  sola: solo guía.
- **Registro técnico:** el servicio anota en el registro interno de Android cuándo se
  conecta y de qué app vino cada aviso (nunca lo que dice). Sirve para revisar por el cable
  USB si está funcionando.
- **Instalada en el celular de Ismael por USB y comprobada con un aviso real (15 nov 2026,
  21:42):** Ismael activó el permiso. Revisando por el cable se vio que el servicio se
  conectó, tomó el aviso de Yape que estaba en la barra de notificaciones, saltó el resumen
  del grupo y la app lo recogió de la espera (la cola quedó vacía, sin errores). Falta que
  Ismael confirme cómo quedó anotado en la app, y probar un Yape que llegue en vivo, un SMS
  del 20705, la app cerrada y un reinicio.
- **Probado:** la app compila e instala; 179 pruebas automáticas pasan (antes 177).
  **No probado:** nada de esto con notificaciones reales.
- **Archivos modificados:** `ServicioNotificaciones.kt`, `ActividadPrincipal.kt`,
  `lib/datos/puente_avisos.dart`, `lib/ui/estado/proveedores.dart`,
  `lib/ui/componentes/vigilante_avisos.dart`, `lib/ui/pantallas/permisos_pantalla.dart`,
  `test/avisos_del_celular_test.dart`.

## 2026-11-15 · Fase 2, parte 2D: leer las notificaciones del celular

Estado: **falta que Ismael la pruebe en su celular.** Es la parte que más depende de esa
prueba: el código que escucha notificaciones solo funciona en un celular de verdad.

- **Parte 2C confirmada** por Ismael.
- **Primer código en Kotlin** (la parte nativa de Android), en
  `android/app/src/main/kotlin/pe/yupanapay/yupanapay/`:
  - `ServicioNotificaciones.kt`: escucha las notificaciones y se queda solo con las de Yape y
    con los SMS del 20705 que muestra la app Mensajes. Lo demás se descarta al instante.
  - `ColaDeAvisos.kt`: guarda esos avisos en espera, en un archivo privado de la app, hasta
    que se registran. Así no se pierden si la app está cerrada.
  - `ActividadPrincipal.kt`: la ventana de la app; abre el canal por el que Dart pregunta por
    el permiso y recoge los avisos.
- **Permiso nuevo: "acceso a notificaciones".** No se pide solo: se activa desde la pantalla
  nueva **Ajustes > Registro automático**, que explica para qué sirve, qué lee la app y qué
  no, y lleva a los ajustes del celular. **No se pide permiso de SMS.**
- **Cuándo se registran los avisos:** al abrir la app, al volver a ella y, si está abierta,
  en el instante en que llegan. Pasan por los lectores y las reglas de las partes 2B y 2C.
- **Al activar el permiso**, la app también revisa los avisos de Yape y del 20705 que ya
  estén en la barra de notificaciones en ese momento.
- **Datos reales usados (comprobados en el celular de Ismael por USB, no inventados):** la
  app Yape se llama `com.bcp.innovacxion.yapeapp`; la app de SMS es Mensajes de Google
  (`com.google.android.apps.messaging`); el aviso de Yape llega con título "Confirmación de
  Pago" y el texto aparte; cuando hay varios, Android agrega un "resumen" de grupo, que se
  salta.
- **Cambio en una decisión anterior:** la ventana de Android ya no es
  `FlutterFragmentActivity` directa, sino `ActividadPrincipal`, que es una
  `FlutterFragmentActivity` con el canal agregado. La huella sigue funcionando igual en las
  pruebas; hay que confirmarlo en el celular. `CLAUDE.md` quedó actualizado.
- **Probado:** la app compila para Android con el Kotlin nuevo, y con pruebas automáticas
  (usando un celular de mentira) se comprobó recoger avisos, no duplicarlos, unir banco +
  Yape, mandar lo no entendido a su lista y la pantalla del permiso.
- **No probado (solo se puede en el celular):** que Android entregue de verdad las
  notificaciones al servicio; cómo llega el SMS del 20705 por la app Mensajes (no se ha
  visto ninguno); que la huella siga funcionando con la ventana nueva; y si Android oculta
  el texto del Yape que trae "cód. de seguridad" (Android 15 o superior oculta códigos de un
  solo uso a las apps que leen notificaciones; si pasa, ese aviso aparecerá en "Mensajes que
  no entendí").
- **Archivos nuevos:** los tres `.kt` de arriba, `lib/datos/puente_avisos.dart`,
  `lib/ui/componentes/vigilante_avisos.dart`, `lib/ui/pantallas/permisos_pantalla.dart`,
  `test/avisos_del_celular_test.dart`.
- **Archivos modificados:** `android/app/src/main/AndroidManifest.xml`, `lib/app.dart`,
  `lib/ui/estado/proveedores.dart`, `lib/ui/navegacion/rutas.dart`,
  `lib/ui/pantallas/ajustes_pantalla.dart`, `lib/ui/pantallas/proximamente_pantalla.dart`,
  `CLAUDE.md`.
- **Pruebas:** 177 pasan (antes 167).

## 2026-11-15 · Corrección: la pantalla de prueba no leía un mensaje pegado con texto de más

- **Qué pasó:** Ismael pegó en "Probar lector de mensajes" un aviso de Yape copiado desde
  una captura. Traía la hora ("8:57 p.m."), el título ("Confirmación de Pago") y el monto
  sin espacio ("S/4.00" en vez de "S/ 4.00"), y la app dijo "No reconozco este mensaje".
- **Arreglo 1:** los cuatro lectores aceptan el monto con o sin espacio después de "S/".
- **Arreglo 2:** la pantalla de prueba ahora ignora las líneas de más. Si el texto entero no
  calza, busca el aviso entre las líneas pegadas, lo lee y avisa qué parte usó.
- **Lo que NO cambió:** las notificaciones de verdad (parte 2D) siguen teniendo que calzar
  enteras. Ahí Android entrega el título y el texto por separado, así que no hay texto de
  más que ignorar.
- **Archivos modificados:** `lib/dominio/lectores_mensajes.dart`,
  `lib/ui/pantallas/probar_lector_pantalla.dart`, `test/lectores_mensajes_test.dart`,
  `test/probar_lector_test.dart`.
- **Pruebas:** 167 pasan (antes 161), incluida una con el texto exacto que falló.
  **No probado** en el celular todavía.

## 2026-11-15 · Fase 2, parte 2C: las reglas para registrar un aviso

Estado: **confirmada** por Ismael el 15 nov 2026.

- **Parte 2B confirmada** por Ismael. Pidió tener presente que más adelante se agregarán más
  variantes de mensajes: los lectores están en una lista (`_lectores`), así que sumar uno
  nuevo no toca a los demás.
- **Nuevo ajuste: Ajustes > Tu nombre completo.** Sirve para reconocer el dinero entre
  cuentas propias. Si un aviso dice que el dinero viene de alguien con ese nombre, el
  movimiento queda "entre mis cuentas" y no cuenta en los totales. Reconoce el nombre
  aunque venga más corto ("ANA TORRES"), en mayúsculas, sin tildes o cortado con asterisco
  ("Ana Tor*"). Regla: el aviso debe traer al menos dos palabras y todas deben estar en el
  nombre completo.
- **Del banco a mi Yape = un solo movimiento.** Esa operación genera dos avisos (el SMS del
  banco "enviaste" y la notificación de Yape "recibiste" con mi nombre). Si tienen el mismo
  monto y llegan con menos de 5 minutos de diferencia, quedan como un solo movimiento
  "entre mis cuentas", llegue primero el que llegue. Mientras no llega la pareja, la
  transferencia enviada cuenta como gasto "por revisar".
- **Repetidos:** la transferencia enviada trae fecha y hora exactas, así que otra igual
  nunca se registra dos veces. El Yape con código de seguridad no se repite dentro de una
  hora. Los otros dos formatos no traen hora ni código: dos avisos iguales pueden ser dos
  pagos distintos, así que se registran ambos "por revisar" (cuando la app lea las
  notificaciones, Android dirá si es la misma notificación repetida).
- **Mensajes que no entendí:** lo que ningún lector reconoce no se registra. Se guarda su
  texto en una lista nueva (Ajustes > Mensajes que no entendí), Inicio avisa cuántos hay, y
  cada uno se puede anotar a mano, copiar o descartar.
- **Privacidad:** de los avisos que sí se entienden no se guarda el texto, solo una seña
  corta para no repetirlos. El texto se guarda únicamente en los no entendidos, hasta que
  se descartan.
- **Botón TEMPORAL en "Probar lector de mensajes":** "Registrar como si acabara de llegar".
  Permite probar estas reglas pegando mensajes. Se quita en la 2F.
- **Cambio en la base de datos (versión 2 a 3):** tabla nueva `avisos`. Los datos
  anteriores se conservan.
- **Probado con pruebas automáticas:** reconocer el nombre, cada regla de arriba (incluidos
  los casos en que NO se deben unir dos avisos), la actualización de la base de datos (en
  memoria), el botón "Registrar", la lista de no entendidos y su aviso en Inicio.
  **No probado:** nada en el celular; el diálogo de "Tu nombre completo" solo se probó a
  mano de código, no tiene prueba automática.
- **Archivos nuevos:** `lib/dominio/reglas_avisos.dart`, `lib/datos/registrador_avisos.dart`,
  `lib/ui/pantallas/mensajes_no_entendidos_pantalla.dart`, `test/reglas_avisos_test.dart`.
- **Archivos modificados:** `lib/dominio/lectores_mensajes.dart`,
  `lib/datos/base_de_datos/base_de_datos.dart` (y su `.g.dart`),
  `lib/ui/estado/proveedores.dart`, `lib/ui/navegacion/rutas.dart`,
  `lib/ui/pantallas/ajustes_pantalla.dart`, `lib/ui/pantallas/inicio_pantalla.dart`,
  `lib/ui/pantallas/probar_lector_pantalla.dart`, `test/probar_lector_test.dart`.
- **Pruebas:** 161 pasan (antes 129).

## 2026-11-15 · Fase 2, parte 2B: los cuatro lectores de mensajes

Estado: **confirmada** por Ismael el 15 nov 2026.

- **Parte 2A confirmada:** Ismael la probó en su celular (sus datos de antes siguen ahí, y
  las marcas "por revisar" y "entre mis cuentas" funcionan).
- **Cuatro lectores**, escritos solo con los mensajes reales de Ismael. Cada uno recibe un
  texto y saca tipo, monto, persona y fecha:
  1. Yape, pago recibido con código de seguridad ("… te envió un pago por S/ 22.1. El cód.
     de seguridad es: …"). Entiende montos sin ceros fijos: "10", "22.1", "2.45".
  2. Yape, pago recibido desde un banco ("Yape! … te envió un pago por S/ 4.00").
  3. Banco de la Nación, transferencia recibida (saca también el banco de origen).
  4. Banco de la Nación, transferencia enviada (saca la fecha y hora; el mensaje no dice a
     quién se envió).
- **Son estrictos a propósito:** si un mensaje no calza exacto con uno de esos formatos, no
  se reconoce. Por ejemplo, todavía no se reconocen otras operaciones del banco (retiro,
  compra) ni montos con coma de miles ("1,500.00"), porque no hay un mensaje real de
  ejemplo. Cuando llegue uno, se agrega.
- **Pantalla nueva: Ajustes > Probar lector de mensajes.** Pegas un mensaje y muestra qué
  entendió, o avisa que no lo reconoce. No guarda nada. Reemplaza a la fila "Probar parser"
  que estaba como "próximamente".
- **Todavía no se registra nada solo:** esta parte solo lee. Las reglas (mis cuentas,
  duplicados, no reconocidos) son la 2C y leer las notificaciones del celular es la 2D.
- **Nombres en las pruebas:** por decisión de Ismael, los mensajes de las pruebas usan
  nombres inventados con el mismo formato exacto; no hay nombres reales en GitHub.
- **Probado con pruebas automáticas:** los ejemplos reales de cada formato, mensajes
  desconocidos o apenas distintos, y la pantalla (también en 320 de ancho con letra al
  130%). **No probado:** nada en el celular todavía; el botón "Pegar" solo se puede probar
  ahí.
- **Archivos nuevos:** `lib/dominio/lectores_mensajes.dart`,
  `lib/ui/pantallas/probar_lector_pantalla.dart`, `test/lectores_mensajes_test.dart`,
  `test/probar_lector_test.dart`.
- **Archivos modificados:** `lib/ui/navegacion/rutas.dart`,
  `lib/ui/pantallas/ajustes_pantalla.dart`, `lib/ui/pantallas/proximamente_pantalla.dart`.
- **Pruebas:** 129 pasan (antes 112).

## 2026-11-15 · Fase 2, parte 2A: marcas "por revisar" y "entre mis cuentas"

Estado: **confirmada en el celular** por Ismael el 15 nov 2026.

- **Plan de la Fase 2 aprobado por Ismael** (6 partes, 2A a 2F; está en `docs/PENDIENTES.md`).
  Ismael entregó sus mensajes reales de Yape y del Banco de la Nación.
- **Marca "por revisar":** para los movimientos que la app registre sola. Sí cuentan en los
  totales y en "Disponible por día". Se ven con la etiqueta "Por revisar" en las listas.
  Al abrir uno, editarlo y tocar "Guardar", la marca se quita.
- **Marca "entre mis cuentas":** para el dinero que pasas de una cuenta tuya a otra (por
  ejemplo, del banco a tu Yape). Se ve en el Historial en gris, pero **no cuenta** como gasto
  ni como ingreso: no cambia los totales, los gráficos ni el "Disponible por día". Se pone
  o se quita con un interruptor al agregar o editar un movimiento.
- **Inicio avisa** "Tienes N movimientos por revisar". Al tocarlo, abre el Historial
  mostrando solo esos. El Historial tiene un filtro nuevo "Por revisar" (aparece solo si
  hay alguno).
- **Excel:** en la hoja Movimientos, el tipo dice "Entre mis cuentas" cuando corresponde, y
  esos movimientos no entran en la hoja "Por categoría".
- **Cambio en la base de datos (versión 1 a 2):** se agregaron dos columnas a la tabla de
  movimientos. Al actualizar la app, los datos que ya tenías se conservan.
- **Botón TEMPORAL en Ajustes:** 'Prueba: crear un movimiento "por revisar"'. Crea un
  ingreso de prueba de S/ 10.00 como si lo hubiera registrado la app. Se quita en la 2F.
- **Todavía no se lee nada del celular:** eso llega en la parte 2D.
- **Probado con pruebas automáticas:** los cálculos, guardar y leer las marcas, actualizar
  una base de datos de la versión anterior (en memoria), el aviso de Inicio, el filtro del
  Historial (también en pantalla de 320 de ancho con letra al 130%) y que guardar quita la
  marca. **No probado:** nada en el celular todavía; en particular, la actualización de la
  base de datos cifrada real de Ismael.
- **Archivo nuevo:** `test/marcas_fase2_test.dart`.
- **Archivos modificados:** `lib/dominio/modelos.dart`, `lib/dominio/calculos.dart`,
  `lib/datos/base_de_datos/base_de_datos.dart` (y su `.g.dart` generado),
  `lib/datos/repositorio_drift.dart`, `lib/datos/exportador_excel.dart`,
  `lib/ui/estado/proveedores.dart`, `lib/ui/componentes/movimiento_widgets.dart`,
  `lib/ui/pantallas/agregar_movimiento_pantalla.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `lib/ui/pantallas/estadisticas_pantalla.dart`, `lib/ui/pantallas/historial_pantalla.dart`,
  `lib/ui/pantallas/inicio_pantalla.dart`.
- **Pruebas:** 112 pasan (antes 101).

## 2026-11-15 · Fase 1 cerrada; el trabajo pasa a Visual Studio Code

- **Confirmado por Ismael en su celular:** "Guardar cada mes" y la exportación a Excel
  (parte 1E).
- **La foto del comprobante (1F) queda pendiente:** Ismael pidió pasar ya a la Fase 2.
- **Fase 1 cerrada.** Resumen de lo que quedó funcionando: base de datos cifrada, ajustes
  guardados, bienvenida una sola vez, PIN y huella, categorías, totales y gráficos con datos
  reales, moneda, guardar cada mes y Excel.
- **Desde la Fase 2 se trabaja en Visual Studio Code**, en la laptop de Ismael, con la
  extensión Claude Code. Él quiere ver cada cambio y aprender a modificar el código.
- **Archivo nuevo: `CLAUDE.md`** (en la raíz). Son las instrucciones que Claude Code lee al
  abrir el proyecto: reglas de trabajo, comandos, organización del código y decisiones
  tomadas. Así no se pierde el contexto al cambiar de herramienta.
- La carpeta `Escritorio\YupanaPay` se conecta con GitHub usando
  `conectar_con_github.bat` (Escritorio), para que VS Code muestre el historial y los
  cambios se suban desde ahí.

## 2026-11-15 · Fase 1, parte 1E: exportar a Excel

Estado: **confirmada en el celular** por Ismael el 15 nov 2026.

- **Cambio de plan:** Ismael aclaró que quiere terminar el Excel y la foto del comprobante
  antes de la Fase 2 (opción B). Se retoman las partes 1E y 1F.
- **Exportar a Excel ya crea el archivo de verdad** (Ajustes > Exportar a Excel). Se eligen
  las fechas y las hojas, y se abre el menú "Compartir" del celular para guardarlo en
  Archivos o Drive, o enviarlo por WhatsApp o correo.
- **Hojas del archivo:**
  - Movimientos: fecha, hora, tipo, categoría, monto, método, banco, nota y origen.
  - Resumen mensual: ingresos, gastos y cuánto quedó en cada mes.
  - Comparación mensual: gasto por categoría del último mes contra el anterior.
  - Por categoría: total, cantidad de movimientos y porcentaje.
- Los montos van como números (se pueden sumar en Excel) y las fechas como fechas (se pueden
  ordenar). La primera fila queda fija al bajar.
- Si no hay movimientos en las fechas elegidas, avisa y no crea nada.
- **Se quitaron dos hojas de la lista** ("Gastos fijos" y "Metas y presupuestos"): esas
  funciones son de la Fase 4 y todavía no existen. Volverán cuando existan.
- **Cómo se hizo:** el archivo lo arma código propio (`lib/datos/exportador_excel.dart`) con
  el paquete `archive`, en vez del paquete `excel`, que no se actualiza desde 2024. Para
  compartir se usa el paquete `share_plus`.
- **Comprobado:** el archivo de prueba se abrió bien con dos programas distintos
  (openpyxl y LibreOffice). **No se ha probado en Microsoft Excel ni en Google Sheets.**
- **Archivos nuevos:** `lib/datos/exportador_excel.dart`, `test/excel_test.dart`.
- **Archivos modificados:** `lib/datos/repositorio_drift.dart`,
  `lib/datos/repositorio_finanzas.dart`, `lib/datos/repositorio_ejemplo.dart`,
  `lib/ui/componentes/exportar_excel.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `pubspec.yaml` (paquetes `archive` y `share_plus`).
- **Pruebas:** 101 pasan (antes 93).

## 2026-11-15 · Fase 1, cierre: guardar una parte cada mes

Estado: **confirmada en el celular** por Ismael el 15 nov 2026.

- **Parte 1D confirmada:** Ismael revisó en su celular los totales, los gráficos y el
  cambio de moneda.
- **Pedido de Ismael:** que al terminar el mes le quede una parte, y que el gasto diario
  baje por eso.
- **Nueva fila Ajustes > Guardar cada mes:** ahí se escribe cuánto se quiere que quede al
  terminar el mes. Vacío o 0 = no apartar nada.
- **"Disponible por día" ahora descuenta ese monto:** (lo que te queda - lo que quieres
  guardar) / días que faltan del mes. Ejemplo: te quedan S/ 600, quieres guardar S/ 200 y
  faltan 16 días: S/ 25 por día en vez de S/ 37.50.
- **Inicio lo explica** con una nota debajo de las tarjetas. Si lo que queda es menos de lo
  que se quiere guardar, el disponible por día es S/ 0.00 y la nota lo avisa.
- **Decisiones de Ismael (15 nov 2026):**
  - Lo de dólares se queda como está por ahora (una sola moneda, cambia solo el símbolo);
    se revisará más adelante.
  - El Excel (1E) y la foto del comprobante (1F) se dejan para después de la Fase 2.
  - Antes de empezar la Fase 2 hay que avisarle: desde ahí se trabajará con Visual Studio
    Code en su laptop.
- **Archivos modificados:** `lib/dominio/calculos.dart`, `lib/ui/estado/proveedores.dart`,
  `lib/ui/pantallas/inicio_pantalla.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `test/calculos_test.dart`, `test/ajustes_y_pin_test.dart`, `test/datos_reales_test.dart`.
- **Pruebas:** 93 pasan (antes 89).

## 2026-11-15 · Fase 1, parte 1D: gráficos y totales con datos reales

Estado: **confirmada en el celular** por Ismael el 15 nov 2026.

- **Parte 1C confirmada:** Ismael probó en su celular crear, editar y eliminar categorías.
- Los gráficos ya usaban tus datos desde la parte 1A. En esta parte se revisó que todo
  aguante datos reales, y se encontraron y corrigieron estos problemas:
- **La moneda elegida no se usaba.** En la bienvenida se podía elegir dólares, pero toda la
  app seguía mostrando "S/". Ahora la moneda elegida se usa en todos los montos, en el
  formulario de agregar y en la leyenda de los gráficos.
  - Nueva fila **Ajustes > Moneda** para cambiarla después.
  - La app maneja una sola moneda: cambiarla cambia el símbolo, no convierte los montos.
- **Montos muy largos se salían de la pantalla** en la lista de movimientos. Ahora el monto
  se achica para entrar.
- **Textos que se salían** con letra grande o pantalla angosta: la leyenda de los gráficos y
  las etiquetas del resumen de Historial ahora se recortan con "..." en vez de desbordarse.
- **Pruebas nuevas (27):** Inicio, Historial y Estadísticas, recorridas de arriba a abajo,
  con: un solo gasto, solo ingresos, gastos solo del mes pasado, montos enormes, una
  categoría que ya no existe, los 34 movimientos de ejemplo, un celular pequeño (320 de
  ancho) y la letra del celular agrandada al 130%. También la app completa: abre en la
  bienvenida la primera vez, abre en Inicio después, y cambia de moneda. Total: 89 pruebas.
- **Límite conocido:** con montos de cientos de millones en un celular de 320 de ancho, un
  texto dentro de los gráficos se sale unos 3 píxeles. No se corrigió por ser un caso irreal.
- **Archivos modificados:** `lib/core/utilidades/formato.dart`, `lib/app.dart`,
  `lib/ui/estado/proveedores.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `lib/ui/pantallas/agregar_movimiento_pantalla.dart`, `lib/ui/pantallas/graficos.dart`,
  `lib/ui/pantallas/historial_pantalla.dart`, `lib/ui/componentes/movimiento_widgets.dart`.
- **Archivo nuevo:** `test/datos_reales_test.dart`.
- **Sin cambiar (para decidir):** el "ingreso mensual" y el "día de pago" que se piden en la
  bienvenida se guardan pero todavía no se usan en ningún cálculo. "Te queda" es ingresos
  anotados menos gastos anotados.

## 2026-11-15 · Fase 1, parte 1C: categorías

Estado: **confirmada en el celular** por Ismael el 15 nov 2026.

- **Parte 1B-2 confirmada:** Ismael probó en su celular la huella y el PIN olvidado.
- **Pantalla nueva: Ajustes > Categorías.** Muestra las categorías de gastos y de ingresos.
  - **Crear:** nombre, ícono (24 para elegir) y color (12 para elegir).
  - **Editar:** tocar una categoría para cambiarle nombre, ícono o color.
  - **Eliminar:** pide confirmación y dice cuántos movimientos tiene. Esos movimientos no
    se borran: pasan a "Otros" (o a "Otros ingresos").
- **Reglas:** el nombre no puede quedar vacío, pasar de 20 letras ni repetirse dentro del
  mismo tipo. "Otros" y "Otros ingresos" se pueden editar pero no eliminar, porque reciben
  los movimientos de las categorías eliminadas.
- Las categorías nuevas aparecen al final de la lista y también al agregar un movimiento.
- **Archivos nuevos:** `lib/ui/pantallas/categorias_pantalla.dart`, `test/categorias_test.dart`.
- **Archivos modificados:** `lib/datos/repositorio_finanzas.dart`,
  `lib/datos/repositorio_drift.dart`, `lib/datos/repositorio_ejemplo.dart`,
  `lib/datos/categorias_iniciales.dart` (reglas y colores), `lib/ui/estado/proveedores.dart`,
  `lib/ui/navegacion/rutas.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `test/pantallas_test.dart`.
- **Pruebas:** 62 pasan (antes 50). Las nuevas comprueban crear, editar y eliminar en la
  base de datos, las reglas del nombre y el uso de la pantalla.

## 2026-11-15 · Fase 1, parte 1B-2: huella y PIN olvidado

Estado: **confirmada en el celular** por Ismael el 15 nov 2026.

- **Parte 1B confirmada:** Ismael probó en su celular el nombre guardado, la bienvenida una
  sola vez y el PIN.
- **Entrar con huella:** en Ajustes > PIN y huella (o en la bienvenida) se puede activar
  "Entrar también con mi huella". Al abrir la app se pide la huella; el PIN sigue
  funcionando como alternativa. Para activarla hay que poner la huella una vez.
- **La app nunca ve tu huella:** solo le pregunta a Android si eres tú y recibe sí o no.
- **PIN olvidado, resuelto:** en la pantalla de bloqueo, "¿Olvidaste tu PIN?" permite
  quitar el PIN confirmando que eres tú con el bloqueo del propio celular (huella, patrón o
  clave del teléfono). Los movimientos no se borran. Si el celular no tiene ningún bloqueo
  de pantalla, se explica que no hay forma de recuperarlo.
- **Cambios en la parte Android:**
  - `AndroidManifest.xml`: permiso `USE_BIOMETRIC` y la actividad principal pasa a ser
    `FlutterFragmentActivity` (lo exige el paquete de huella).
  - `res/values/styles.xml` y `res/values-night/styles.xml`: el tema de arranque pasa a
    `Theme.AppCompat.DayNight.NoActionBar` (evita cierres en Android 8 o anterior).
  - `MainActivity.kt` ya no se usa. En GitHub se eliminó; en la carpeta del Escritorio
    queda el archivo antiguo sin uso (no afecta), porque Claude no alcanza esa carpeta.
- **Archivos nuevos:** `lib/datos/servicio_biometria.dart`.
- **Archivos modificados:** `lib/ui/pantallas/bloqueo_pantalla.dart`,
  `lib/ui/pantallas/seguridad_pantalla.dart`, `lib/ui/pantallas/onboarding_pantalla.dart`,
  `lib/ui/pantallas/ajustes_pantalla.dart`, `lib/ui/estado/proveedores.dart`,
  `pubspec.yaml` (paquete `local_auth`), `test/ajustes_y_pin_test.dart`.
- **Pruebas:** 50 pasan (antes 44). Las nuevas usan un "celular de mentira" para comprobar
  la huella correcta e incorrecta y el flujo del PIN olvidado.

## 2026-11-14 · Fase 1, parte 1B: ajustes guardados, bienvenida una sola vez y PIN

Estado: **confirmada en el celular** por Ismael el 15 nov 2026.

- **Parte 1A confirmada:** Ismael probó en su celular que los montos se guardan y se
  mantienen al cerrar la app.
- **Tu nombre y tus ajustes ya se guardan:** nombre, modo oscuro, moneda, ingreso mensual,
  día de pago, bancos y las ayudas "ⓘ" que ya leíste. Era lo que faltaba en la 1A.
- **La bienvenida aparece solo la primera vez.** Si la saltas, tampoco vuelve a salir; el
  nombre y el PIN se pueden poner después en Ajustes.
- **PIN real:** si creas un PIN (en la bienvenida o en Ajustes > PIN), la app lo pide al
  abrir y al volver después de 1 minuto fuera. Tiene su propio teclado de números. Tras 5
  intentos fallidos hay que esperar 30 segundos.
- **El PIN nunca se guarda:** se guarda solo su "huella matemática" (PBKDF2-HMAC-SHA256
  con sal al azar), dentro de la base de datos cifrada.
- **Pantalla nueva: Ajustes > PIN**, para crear, cambiar o quitar el PIN (pide el actual).
- **Si la base de datos no abre**, la app muestra una pantalla que lo explica en vez de
  quedarse en blanco.
- **Límite conocido:** si olvidas el PIN no hay forma de recuperarlo; habría que borrar los
  datos de la app. Se resolverá junto con la huella (parte 1B-2), usando el bloqueo del
  propio celular.
- **Todavía de muestra:** el interruptor "Usar mi huella" (aparece apagado) y los permisos.
- **Archivos nuevos:** `lib/dominio/seguridad.dart`, `lib/datos/repositorio_preferencias.dart`,
  `lib/ui/pantallas/bloqueo_pantalla.dart`, `lib/ui/pantallas/seguridad_pantalla.dart`,
  `test/ajustes_y_pin_test.dart`.
- **Archivos modificados:** `lib/main.dart` (lee los ajustes antes de abrir),
  `lib/app.dart`, `lib/ui/estado/proveedores.dart`, `lib/ui/navegacion/rutas.dart`,
  `lib/ui/pantallas/onboarding_pantalla.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `pubspec.yaml` (paquete `crypto`), `test/pantallas_test.dart`.
- **Pruebas:** 44 pasan (antes 30). Las nuevas comprueban que los ajustes sobreviven al
  cerrar, que la bienvenida solo sale la primera vez, que el cálculo del PIN coincide con
  el estándar y que la pantalla de bloqueo solo abre con el PIN correcto.

## 2026-11-14 · Fase 1, parte 1A: base de datos cifrada

Estado: **confirmada en el celular** por Ismael el 14 nov 2026.

- **Fase 0 cerrada:** Ismael confirmó que las pantallas funcionan y que "Disponible por día"
  se lee completo.
- **Tus datos ya se guardan:** la app dejó de usar los 34 movimientos de ejemplo. Ahora lee
  y escribe en una base de datos dentro del celular, así que lo que anotes sigue ahí al
  cerrar y volver a abrir. La app empieza vacía, solo con las 11 categorías iniciales.
- **Cifrado:** el archivo de la base de datos está cifrado. La clave se crea al azar la
  primera vez y se guarda en el almacén seguro de Android (Keystore).
- **Cambio técnico respecto a lo planeado:** el plan decía "SQLCipher". El paquete que lo
  traía a Flutter (`sqlcipher_flutter_libs`) fue dado de baja en 2026, y la documentación
  de Drift ahora indica usar **SQLite3MultipleCiphers**. Cumple el mismo objetivo (archivo
  cifrado) y es el camino con soporte.
- **Copia de seguridad de Android desactivada** (`allowBackup="false"`): la clave no se
  puede restaurar en otro celular, así que una copia automática de Google sería ilegible.
  La forma de llevarse los datos será exportar a Excel (parte 1E).
- **Archivos nuevos:** `lib/datos/repositorio_drift.dart`, `lib/datos/catalogo_iconos.dart`,
  `lib/datos/categorias_iniciales.dart`, `lib/datos/base_de_datos/` (3 archivos),
  `test/repositorio_drift_test.dart`, `test/pantallas_test.dart`.
- **Archivos modificados:** `pubspec.yaml` (paquetes drift, path_provider, path,
  flutter_secure_storage; versión 0.2.0), `lib/ui/estado/proveedores.dart` (la app usa la
  base de datos real), `lib/core/tema/app_tema.dart` (opción para pruebas sin internet),
  textos de Ajustes, bienvenida y Excel que decían "versión de muestra".
- **Pruebas:** 30 pasan (antes 16). Las nuevas comprueban guardar, editar, borrar, que los
  datos sobreviven al cerrar, que el archivo no se puede leer sin la clave, y que Inicio,
  Historial, Estadísticas y Ajustes se dibujan con la base vacía y con datos.

## 2026-11-14 · Proyecto subido a GitHub

- Se creó el repositorio privado `ismaelherrera2026/yupanapay` con todo el código.
- Se agregaron `docs/ARCHIVOS.md`, `docs/CAMBIOS.md` y `docs/PENDIENTES.md`.

## 2026-11-13 · Primera compilación en el celular (Fase 0)

- **Choque de nombres corregido:** la clase `Radio` (radios de las esquinas, en
  `lib/core/tema/app_medidas.dart`) se llamaba igual que una clase de Flutter y la app
  no compilaba. Se renombró a `Radios` en 15 archivos.
- **Nombre de la app:** `android:label` pasó de "yupanapay" a "YupanaPay" en
  `android/app/src/main/AndroidManifest.xml`.
- **Inicio:** la etiqueta "Puedes gastar por día" se cortaba con "...". Ahora dice
  "Disponible por día" y las etiquetas de las mini tarjetas se achican en vez de
  cortarse (`lib/ui/pantallas/inicio_pantalla.dart`). Falta confirmarlo en el celular.
- Se generó la carpeta `android/` con `flutter create`.
- Resultado: 0 errores en `flutter analyze`, 16 pruebas pasan, la app se instaló y
  abrió en el celular (Samsung SM S731B, Android 17).

## 2026-11-13 · Fase 0 escrita

- Diseño y pantallas con datos de ejemplo: 35 archivos Dart, `pubspec.yaml`,
  `README.md` y `GUIA_PASO_A_PASO.md`.
