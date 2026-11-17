# Plan maestro de YupanaPay (segunda versión)

Reescrito el 16 nov 2026 (noche) por Claude (modelo Fable 5.2) a pedido de Ismael, después de
revisar todo el repositorio en el commit `348c782`. Reemplaza al plan del mismo día por la
mañana: desde entonces se hicieron la Fase 4, el ícono, el refuerzo de seguridad, la llave de
firma y la versión 0.9.0.

**Este plan está escrito para cualquier inteligencia artificial que continúe el trabajo**
(Claude, ChatGPT, Gemini, Copilot u otra), no solo para Claude. A partir de ahora Ismael
puede usar una IA distinta en cada sesión, y ninguna recuerda lo que hizo la anterior. Lo
único que todas comparten es este repositorio.

**Cómo usarlo**

- Primera sesión: lee completo este documento y `CLAUDE.md` (son las reglas, valen para
  cualquier IA aunque el archivo lleve ese nombre). Después basta con las secciones 3
  (orden de trabajo), 5 (errores probables) y 6 (qué hacer cuando algo falla).
- `docs/PENDIENTES.md` es el estado al día: se actualiza en cada entrega. Este plan explica
  el porqué, el orden y los riesgos.
- Si algo de aquí contradice lo que ves en el código, **gana el código**. Corrige este
  documento en el mismo commit.
- Lo que depende de reglas de Google lleva la fecha en que se comprobó. Pasados dos meses,
  vuelve a comprobarlo en la página oficial antes de actuar.
- Cómo hacer crecer la app (Play Store, dinero, imprevistos) está en
  `docs/ESTRATEGIA_DE_CRECIMIENTO.md`. Sus secciones 1 y 2 son límites.
- El mensaje para arrancar una sesión con una IA nueva está en
  `docs/PROMPT_PARA_CONTINUAR.md`.

---

## 1. Qué quiere Ismael

1. Que la app **anote sola** sus ingresos y gastos, que él pueda corregir la categoría, y
   que "Disponible por día" se mueva solo. Es lo más importante y lo quiere "perfecto".
2. Que **otras personas la instalen** y configuren sin ayuda. Ya empezó: su familia va a
   probar la versión 0.9.0. Meta final: **Play Store**.
3. Más adelante, **ganar dinero** con ella sin perjudicar a quien la usa.
4. Más adelante, conectar el correo con el botón **"Iniciar sesión con Google"**.
5. **Aprender**: no sabe programar. Quiere entender qué se hace y modificar el código algún
   día. Tiene una guía de estudio en su cuenta de Claude ("YupanaPay: qué estudiar para
   hacerlo tú mismo"); si la pide, se puede rehacer a partir de `docs/ARCHIVOS.md`.
6. Que **todo quede en GitHub**, con cada cambio explicado.
7. Que sus compañeros puedan ver el código más adelante. Por ahora el repositorio se queda
   **privado y en su cuenta personal**; no quiere moverlo a una organización.

## 2. Dónde está el proyecto (16 nov 2026, noche)

### 2.1 Comprobado en esta revisión

- Commit `348c782`. Versión `0.9.0+10`. Base de datos en la versión 5.
- `flutter test`: **257 pruebas pasan**. `flutter analyze`: 0 errores, 0 advertencias y
  57 avisos informativos (casi todos por `material.dart` marcado como antiguo en Flutter 3.50).
- No hay llaves, contraseñas ni archivos de firma en el repositorio.
- Permisos que declara la app: internet (solo para el correo) y huella. Además, el acceso a
  notificaciones, que la persona activa a mano. Sin permiso de SMS.

### 2.2 Lo hecho, por fase

| Fase | Estado | ¿Confirmado por Ismael en su celular? |
|---|---|---|
| 0 · Diseño y pantallas | Hecha | Sí |
| 1A–1E · Base cifrada, ajustes, PIN, huella, categorías, gráficos, Excel | Hecha | Sí |
| 1F · Foto del comprobante | No hecha (pospuesta) | — |
| 2A–2C · Marcas, lectores y reglas | Hecha | Sí |
| 2D–2F · Leer notificaciones, que no se detenga, ajustes por banco | Hecha | **Solo en parte** |
| 3 · Correos de Yape y del banco (Gmail, contraseña de aplicación) | Hecha | **Solo la conexión** |
| 4 · Gastos fijos, presupuestos y metas | Hecha | Sí |
| Refuerzo de seguridad (PIN de 6, bloqueo por intentos, cola cifrada, límites) | Hecho | **No** |
| Ícono propio, llave de firma, versión 0.9.0, guía de instalación | Hecho | **La 0.9.0 no se abrió en ningún celular** |
| 5 · Consejos, pregunta de categoría, pulido | No empezada | — |
| 6 · Extras | No empezada | — |

### 2.3 Qué cambió de fondo: ya hay otras personas

Hasta ayer el único usuario era Ismael, con una versión de prueba que se podía borrar y
reinstalar. Con la 0.9.0 en manos de su familia, cambian tres cosas para siempre:

1. **Los datos de otros dependen de las migraciones.** Un error al cambiar una tabla ya no
   se arregla reinstalando: le borra sus cuentas a alguien.
2. **La llave de firma es irreemplazable.** Está en `C:\Users\ASUS\yupanapay-llave\`, fuera
   del repositorio. Sin ella no se puede actualizar la app de nadie.
3. **No hay copia de seguridad.** Quien desinstale o cambie de celular lo pierde todo. Es
   la función más urgente (bloque 2).

Además, hay **dos instalaciones distintas**:

- El celular de Ismael tiene la versión **de prueba** ("debug"), firmada con la llave de
  prueba de su laptop. No puede instalar la 0.9.0 encima: tendría que desinstalar y perdería
  sus datos. Se queda así hasta que exista la copia de seguridad.
- La familia tendrá la versión **final** ("release") 0.9.0, firmada con la llave propia.

### 2.4 Deuda de pruebas en el celular

Nada de esta tabla se ha visto funcionar con un caso real. Las 257 pruebas automáticas usan
un celular y un correo de mentira; no lo reemplazan.

| # | Qué falta ver funcionar | Por qué importa |
|---|---|---|
| T1 | **La versión final 0.9.0 instalada y abierta en un celular**: bienvenida, anotar, PIN, huella, permiso de notificaciones, un Yape real, Excel | La versión final quita código que cree que no se usa. Puede fallar donde la de prueba funciona. Es la que tiene la familia. |
| T2 | Un Yape recibido **de otra persona** (con "cód. de seguridad") anotado solo | Android 15 y superiores esconden a las apps los avisos que detectan como códigos de un solo uso. Riesgo R1. |
| T3 | Un SMS real del 20705 leído desde la notificación de la app de mensajes | No se ha visto ninguno pasar por el servicio. |
| T4 | Banco → Yape propio: **un solo** movimiento "entre mis cuentas" | Es la regla más delicada. |
| T5 | Lo mismo con la app cerrada y después de reiniciar el celular | Samsung apaga servicios para ahorrar batería. La lista de espera ahora va cifrada. |
| T6 | Pago con Yape → "Pagué con Yape" → correo → "Revisar el correo ahora": **un** gasto | Arreglo del duplicado, sin probar con un pago real. |
| T7 | Transferencia del banco: SMS + correo = **un** movimiento con el nombre | No se ha visto llegar un correo real del banco por la app. |
| T8 | PIN: pasar de 4 o 5 números a 6; fallar 5 veces; cerrar y abrir y que la espera siga | Refuerzo de seguridad sin probar a mano. |
| T9 | La huella sigue funcionando | Cambió la ventana de Android y el bloqueo. |
| T10 | Letra Nunito con el celular sin internet | Para confirmar que ya no se descarga. |
| T11 | Instalación por APK de punta a punta por otra persona, con el "ajuste restringido" | Ismael nunca lo vio: él instala por cable. |
| T12 | Un celular con otra app de SMS y otro con Android antiguo (8 a 10) | El código pregunta a Android cuál es la app de SMS; sin probar. |

### 2.5 Problemas abiertos conocidos

| # | Problema | Dónde | Qué hacer |
|---|---|---|---|
| A1 | **Sin copia de seguridad.** | — | Bloque 2. |
| A2 | **La 0.9.0 se entregó sin abrirla en un celular.** | — | T1, antes de que la familia anote mucho. |
| A3 | **Si falta `android/key.properties`, la versión final se firma con la llave de prueba sin avisar.** Un APK así no puede actualizar la app de la familia. | `android/app/build.gradle.kts` | Antes de repartir cualquier APK, comprobar la firma (sección 6, F8). Mejor: hacer que la compilación final **falle** si no encuentra la llave, salvo que se pida lo contrario a propósito. |
| A4 | **Dependabot abrió 8 propuestas de actualización** (ramas `dependabot/...`): Riverpod 3, go_router 18, fl_chart 1, google_fonts 9, flutter_lints 6, Kotlin, Gradle y el plugin de Android. Varias son versiones mayores que rompen código. | GitHub > Pull requests | **No aceptarlas a ciegas.** Ver sección 5, E19. |
| A5 | El nombre completo no se pide en la bienvenida. La guía de instalación lo cubre a mano. | `onboarding_pantalla.dart` | Bloque 3. |
| A6 | El correo se vuelve a bajar en cada revisión. | `cliente_correo.dart` | Bloque 3. |
| A7 | Montos de S/ 1,000 o más no se reconocen (falta un mensaje real). | `lectores_mensajes.dart` | No tocar sin ejemplo real. |
| A8 | "Ya lo pagué" en un gasto fijo que la app ya anotó sola queda dos veces. La pantalla lo advierte. | `gastos_fijos_pantalla.dart` | Bloque 3, misma idea que el arreglo de Yape. |
| A9 | Quien entra solo con huella y tiene un PIN viejo de 4 o 5 números no recibe el pedido de crear uno de 6. | `bloqueo_pantalla.dart` | Recordarlo en Ajustes. |
| A10 | La app no explica el "ajuste restringido"; solo lo hace la guía. | `permisos_pantalla.dart` | Bloque 3. |
| A11 | Los Excel exportados quedan en la carpeta temporal de la app. | `exportar_excel.dart` | Borrarlos después de compartir. |
| A12 | Segunda copia de la llave de firma: solo hay una, en un USB. | — | Ismael. |

---

## 3. Orden de trabajo

Regla de oro: **un bloque a la vez, en partes pequeñas, y no se pasa al siguiente sin que
Ismael lo confirme en su celular.** Si pide saltarse una prueba, se puede, pero la deuda se
anota en la tabla 2.4 ese mismo día.

### Bloque 1 · Recoger lo que encontraron Ismael y su familia (primero, casi sin código)

Ismael está en pausa de desarrollo, usando la app. Al volver:

- [ ] Preguntarle qué encontró él y qué encontró su familia. Revisar en `PENDIENTES.md` la
      sección "Avisos que no se registraron o se registraron mal".
- [ ] Confirmar **T1** (la 0.9.0 abre y funciona en un celular). Si nadie la instaló aún,
      hacerlo con Ismael al lado antes que cualquier otra cosa.
- [ ] Repasar con él la tabla 2.4 y marcar lo que ya vio funcionar.
- [ ] Cada aviso en "Mensajes que no entendí" es un formato nuevo: pedir el texto (sin
      celular, cuenta ni DNI), escribir un lector **nuevo** y su prueba. Nunca aflojar uno
      existente para que "pase".
- [ ] Arreglar A3 (que la compilación final no use la llave de prueba en silencio).

### Bloque 2 · Copia de seguridad: exportar e importar (lo más urgente de programar)

Sin esto, cada persona que use la app puede perderlo todo, e Ismael no puede pasar su propio
celular a la versión final. Es delicado: hay que proponerle el diseño y esperar su visto
bueno. Puntos que el diseño debe resolver:

- **Qué se guarda:** todas las tablas (movimientos, categorías, preferencias, gastos fijos,
  presupuestos, metas, avisos) y el número de versión de la base. **No** se guardan la clave
  de cifrado del celular, la contraseña del correo ni el PIN.
- **Formato:** un solo archivo, cifrado con una contraseña que elige la persona. La app
  avisa claro que si olvida esa contraseña no hay forma de recuperar la copia.
- **Cifrado:** usar un paquete conocido y mantenido; **no inventar el cifrado**. Es una
  descarga nueva: avisar y explicar antes.
- **Importar:** comprobar que el archivo es una copia de YupanaPay; rechazar copias de una
  versión de base **más nueva** que la app; convertir las más viejas con las mismas
  migraciones; tope de tamaño; no confiar en el contenido (validar cada dato).
- **Reemplazar, no mezclar** (más simple y predecible). Antes de reemplazar, la app guarda
  sola una copia de lo actual, por si la persona se arrepiente.
- **Todo o nada:** si algo falla a mitad, los datos quedan como estaban.
- **Pruebas:** ida y vuelta completa, contraseña incorrecta, archivo dañado, archivo que no
  es una copia, copia de la versión 4 de la base.
- **Después:** pasar el celular de Ismael a la versión final: exportar en la de prueba,
  desinstalar, instalar la 0.9.x, importar. Hacerlo con él, paso a paso, y solo después de
  comprobar que la copia se puede leer.

### Bloque 3 · Pulir lo que ya usan otras personas

- [ ] A5 · Pedir el nombre completo en la bienvenida, explicando para qué.
- [ ] A10 · Guiar el "ajuste restringido" dentro de la app cuando el celular bloquee el permiso.
- [ ] A8 · "Ya lo pagué" sin duplicar un pago que la app ya anotó.
- [ ] A6 · No volver a bajar correos ya vistos.
- [ ] A9 y A11.
- [ ] Botón **"Enviar comentario"** y botón **"Compartir este mensaje"** en "Mensajes que no
      entendí" (tapa los números largos y muestra lo que se va a enviar antes de enviarlo).
- [ ] Ayuda dentro de la app: instalación, permisos, batería, PIN olvidado.
- [ ] Mostrar las licencias de los paquetes en "Acerca de" (Flutter trae esa pantalla).

### Bloque 4 · Más formatos y más bancos

- [ ] Banco de la Nación: retiro, compra con tarjeta, pago de servicios, depósito en
      ventanilla o agente, montos con miles. Cuenta DNI. Solo con mensajes reales.
- [ ] Yape: pago a comercio con QR, recarga, y sus correos.
- [ ] Los que pida la familia y luego los conocidos. Punto de partida para Perú: Plin, BCP,
      Interbank, BBVA, Scotiabank. Cada uno necesita el nombre interno de su app (comprobado
      en un celular real, no supuesto), sus textos reales y sus pruebas.
- [ ] **Antes del tercer banco:** ordenar el código por "fuentes". Hoy hay dos valores fijos
      (Yape y Banco de la Nación) repartidos en varios archivos. Convertirlo en una lista
      donde agregar un banco sea agregar un archivo.
- [ ] Separar "SMS leído desde la notificación" para poder apagarlo con una sola línea (lo
      pide la estrategia para Play Store).

### Bloque 5 · Play Store

Requisitos comprobados el 16 nov 2026. **Volver a comprobarlos al llegar aquí.**

- [ ] **Cuenta de desarrollador:** pago único de 25 dólares y verificación de identidad. Lo
      hace Ismael; ninguna IA crea cuentas ni paga.
- [ ] **Prueba cerrada obligatoria** para cuentas personales nuevas: al menos 12 personas
      inscritas durante 14 días seguidos antes de pedir el pase a producción. La familia y
      los compañeros que ya prueban el APK son los candidatos.
      Fuente: https://support.google.com/googleplay/android-developer/answer/14151465
- [ ] **Activar "Play App Signing"** desde el primer día: Google guarda la llave definitiva y
      se puede recuperar la de subida si se pierde.
- [ ] **Política de privacidad y términos de uso** en una página pública (sirve GitHub Pages,
      gratis). `docs/SEGURIDAD.md` es la base.
- [ ] Formulario **"Seguridad de los datos"** y **declaración de funciones financieras**.
- [ ] **Acceso a notificaciones:** la app ya explica qué lee antes de pedirlo. Preparar un
      video corto del flujo por si Google lo pide.
- [ ] Ficha de la tienda: descripción, ícono de 512 (hay uno en `docs/icono/`, sacado de una
      imagen de unos 680 píxeles: conseguir la original más grande), portada, 4 capturas.
- [ ] Sin logos ni nombres de bancos que sugieran que la app es de ellos.
- [ ] Subir el formato **AAB** (`flutter build appbundle`), con la misma llave.
- [ ] Si Google rechaza: seguir los cuatro caminos de la estrategia (sección 4 de
      `ESTRATEGIA_DE_CRECIMIENTO.md`). Nunca abrir otra cuenta.

### Bloque 6 · "Iniciar sesión con Google" para el correo

Pedido explícito de Ismael. Lo difícil son las reglas de Google, no el código. Comprobado el
16 nov 2026:

- Leer Gmail usa un permiso "restringido": exige la **verificación de app** de Google
  (página web, política de privacidad, video y justificación).
- Google exige además una **revisión de seguridad anual de pago** a las apps que pueden
  acceder a esos datos desde un servidor o a través de uno. YupanaPay no tiene servidor,
  pero **no está claro** que eso la libre: lo dirá Google en el trámite. No prometerle nada
  a Ismael antes.
  Fuente: https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification
- Sin verificación funciona con hasta 100 usuarios, con una pantalla de advertencia.

Etapas: (1) hoy, contraseña de aplicación como función avanzada; (2) con el APK entre
conocidos, botón de Google en modo "no verificada"; (3) antes de Play Store, pedir la
verificación y decidir con Ismael según lo que responda Google.

En el código: pedir solo lectura (`gmail.readonly`); crear un `ClienteCorreoGoogle` que
cumpla la interfaz `ClienteCorreo` que ya existe (los lectores y las reglas no se tocan);
guardar el permiso en `flutter_secure_storage`; mantener la contraseña de aplicación como
alternativa.

### Bloque 7 · Lo demás, cuando haya un hueco

- [ ] Fase 5 (consejos, pregunta de categoría, pulido) y Fase 6.
- [ ] 1F · Foto del comprobante (pedirá cámara o fotos; limitar tipo y tamaño).
- [ ] Pasar de `material.dart` a `material_ui` cuando Flutter lo exija: solo, en un commit
      aparte.
- [ ] Actualizaciones mayores de paquetes (A4): una por una.
- [ ] Soles y dólares a la vez (pospuesto por Ismael).
- [ ] Ingresos: ver la estrategia, sección 5. Nada antes de publicar.

---

## 4. Riesgos grandes

**R1 · Android esconde el Yape con "cód. de seguridad".** Desde Android 15 los avisos que el
sistema detecta como códigos de un solo uso llegan vacíos a las apps que leen notificaciones.
Cómo saberlo: T2. Si ocurre: no intentar saltarse la protección; mirar si otros campos de la
notificación traen el monto; si no, mostrar "Recibiste un Yape, pero tu celular oculta el
detalle" con un botón para anotarlo; comprobar si pasa igual instalando desde Play (prueba
interna).

**R2 · "Ajustes restringidos" al instalar por APK** (Android 13 en adelante). Ya está en la
guía; falta dentro de la app (A10).

**R3 · Verificación de desarrollador fuera de la tienda.** Google la exigirá en todo el mundo
en 2027, también para apps instaladas por APK. Conviene abrir la cuenta con tiempo.
Fuente: https://android-developers.googleblog.com/2026/03/android-developer-verification-rolling-out-to-all-developers.html

**R4 · Google objeta leer el SMS desde la notificación.** Su política dice que no se obtengan
esos datos "por métodos alternativos". Salida: versión de tienda sin esa fuente; por eso hay
que poder apagarla con una línea (bloque 4).

**R5 · Yape o el banco cambian sus textos.** Pasará. Lector nuevo junto al viejo, nunca
reemplazarlo.

**R6 · Se pierde la llave de firma.** Sin arreglo para quienes instalaron por APK: tendrían
que desinstalar (y perder datos, salvo que exista la copia de seguridad) e instalar una app
firmada con otra llave. Prevención: dos copias fuera de la laptop, y Play App Signing.

**R7 · Google cierra las contraseñas de aplicación.** Entonces el bloque 6 deja de ser opcional.

**R8 · Una actualización daña los datos de la familia.** Ver E9 y F4. Prevención: prueba de
migración en cada cambio de tabla, y probar la actualización **encima** de una instalación
con datos antes de repartirla.

**R9 · Se pierde el hilo al cambiar de IA.** Cada IA empieza de cero. Prevención: todo queda
escrito en `CAMBIOS.md` y `PENDIENTES.md` antes de cerrar cada sesión, incluidas las
decisiones tomadas de palabra.

---

## 5. Errores que es probable que cometas

Escrito para una IA que llega sin contexto. Cada uno ya pasó o estuvo cerca.

**E1 · Dar algo por terminado porque pasan las pruebas.** No demuestran que funcione en un
celular. En cada entrega escribe "Probado" y "No probado".

**E2 · Inventar o aflojar un formato de mensaje.** Sin mensaje real pegado por Ismael no hay
lector. Si uno real no calza, lector nuevo con ese ejemplo exacto como prueba.

**E3 · Subir datos personales.** Los ejemplos llevan nombres inventados con el mismo formato.
Antes de cada commit busca en el cambio nombres reales, celulares, cuentas, correos y
contraseñas. Los registros técnicos solo llevan cantidades y la clase de error.

**E4 · Avanzar varias partes de golpe.** Partes pequeñas, un commit por parte, deuda anotada.

**E5 · Hablarle en difícil.** Nada de "parser", "regex", "provider", "IMAP", "OAuth",
"release" o "commit" sin explicarlo en la misma frase. Di qué archivo tocas y por qué.

**E6 · Cambiar una decisión tomada sin preguntar.** Están en `CLAUDE.md`. Si crees que una
está mal, explícaselo y espera.

**E7 · Subir la llave o `key.properties`, o pedirle a Ismael sus contraseñas.** Nunca. La IA
no necesita ver la contraseña de la llave: el archivo `key.properties` se lee solo al compilar.

**E8 · Probar solo la versión de prueba.** Antes de repartir un APK, instalar **ese** APK y
recorrerlo entero.

**E9 · Romper la base de quien ya tiene datos.** Si cambias una tabla: subir `schemaVersion`,
escribir el paso en `onUpgrade`, ejecutar `dart run build_runner build`, subir el `.g.dart`
y agregar una prueba que abra una base de la versión anterior. Nunca borrar y recrear tablas.

**E10 · Agregar un paquete sin avisar, o uno que saque datos del celular.** Nada de anuncios,
estadísticas ni reporte de errores en la nube.

**E11 · Pedir permisos de más.** Nunca SMS ni accesibilidad.

**E12 · Juntar o separar mal dos movimientos.** Ante la duda, registrar los dos "por
revisar". Cada cambio en `registrador_avisos.dart` o `reglas_avisos.dart` lleva pruebas de
los casos en que **no** se debe unir.

**E13 · Sumar mal.** Un movimiento "entre mis cuentas" no cuenta en totales, presupuestos ni
"Disponible por día" (`cuentaEnTotales` en `modelos.dart`). La fórmula del disponible ya
resta los gastos fijos sin pagar: no los restes otra vez.

**E14 · Usar `TextField` o diálogos en la pantalla de bloqueo.** Está fuera del navegador de
la app a propósito y tiene su propio teclado.

**E15 · Afirmar una regla de Google de memoria.** Búscala en la página oficial y pon la fecha.

**E16 · Trabajar sobre una copia vieja.** Empieza cada sesión con `git pull`. Si no puedes
ejecutar comandos, pídele a Ismael que lo haga y que te pegue `docs/PENDIENTES.md`.

**E17 · Mirar el contenido de avisos o correos reales.** Para comprobar por cable, solo
cantidades y resultados.

**E18 · Mezclar muchas cosas en un commit.** Un commit, una idea, mensaje en español.

**E19 · Aceptar las actualizaciones de Dependabot sin más.** Riverpod 3, go_router 18,
fl_chart 1 y google_fonts 9 cambian cómo se escribe el código; el plugin de Android, Gradle y
Kotlin deben ser compatibles con Flutter 3.50. Regla: una actualización por vez, en su propia
rama, con todas las pruebas y probada en el celular. Las que solo corrigen una falla de
seguridad van primero. Las mayores son una tarea aparte que decide Ismael. Cerrar una
propuesta no rompe nada.

**E20 · Creer que recuerdas el proyecto.** No lo recuerdas: lees lo que está escrito. Si algo
no está en el repositorio, pregúntale a Ismael y anótalo.

**E21 · Reescribir documentos enteros "para ordenar".** `CAMBIOS.md` es un historial: solo se
le agrega arriba. En `PENDIENTES.md` se marcan casillas y se agregan líneas; no se borra lo
que escribió Ismael.

**E22 · Subir de versión sin criterio o repartir sin subirla.** El número después del `+` en
`pubspec.yaml` sube en **cada** APK que sale de la laptop y nunca se repite. Android no
instala encima un número menor.

**E23 · Compilar la versión final en otra computadora.** Sin `key.properties` y la llave, el
APK no sirve para actualizar (A3). Solo se compila para repartir en la laptop de Ismael.

**E24 · Proponer algo que rompa las promesas a los usuarios.** Anuncios, cobrar por lo que
ya es gratis, un servidor, estadísticas: lee antes la estrategia, secciones 1, 2 y 10.

---

## 6. Qué hacer cuando algo falla

Regla general: **detente, no adivines, no borres nada.** Lee el mensaje completo, explícaselo
a Ismael en simple, propón una salida y espera. Nunca "arregles" algo desinstalando la app,
borrando la base o forzando un cambio en GitHub.

**F1 · `flutter analyze` o `flutter test` fallan después de tu cambio.** El cambio no está
terminado. Lee el primer error (los demás suelen ser consecuencia). Si la prueba que falla
ya existía, lo más probable es que tu cambio rompió algo: no edites la prueba para que pase
salvo que la regla haya cambiado **por decisión de Ismael**.

**F2 · No compila para Android.** Mira si cambiaste paquetes, Gradle o Kotlin. Prueba
`flutter clean` y `flutter pub get`. Si viene de una actualización de Dependabot, deshazla.
No subas versiones de herramientas para "ver si pasa".

**F3 · El celular no aparece.** "not authorized": aceptar "Permitir depuración por USB" en
el celular. Si no aparece: otro cable o puerto, y revisar que la depuración siga activa.
"DDS shut down" o "Lost connection" suele ser el cable que se movió, no un error del código.

**F4 · La app se cierra al abrir después de una actualización.** Casi siempre es la base de
datos. **No desinstalar: se pierden los datos.** Leer el error por cable, corregir la
migración, y sacar otra versión con el número subido que se instale encima.

**F5 · Un aviso no se registró.** En orden: ¿el permiso de notificaciones sigue activo?
¿Esa fuente está encendida en Registro automático? ¿Cayó en "Mensajes que no entendí"
(formato nuevo)? ¿El celular durmió la app (batería)? ¿Llegó vacío (R1)? Solo con la
respuesta se decide qué tocar.

**F6 · Un movimiento salió duplicado o mal unido.** Pedir los dos avisos (sin datos
personales) y sus horas. Reproducirlo en una prueba **antes** de cambiar la regla.

**F7 · El correo no conecta.** Clave de aplicación mal copiada o revocada; verificación en
dos pasos apagada; sin internet. Si de pronto falla para todos, ver R7.

**F8 · No estás seguro de con qué llave se firmó un APK.** Compruébalo antes de repartirlo
(con `apksigner verify --print-certs`, del SDK de Android, o `keytool -printcert -jarfile`).
El certificado debe decir "YupanaPay". Si dice "Android Debug", no se reparte.

**F9 · `git push` es rechazado o hay conflicto.** Alguien subió algo antes (otra sesión, o
Ismael desde GitHub). `git pull`, y si hay conflicto, mostrárselo a Ismael. **Nunca
`git push --force`.**

**F10 · Subiste algo que no debía subirse** (una clave, un dato personal). Avisar a Ismael
de inmediato. Cambiar esa clave ya (lo subido se considera expuesto aunque se borre).
Limpiar el historial es un paso aparte y delicado: explicarlo y esperar su decisión.

**F11 · La llave de firma no aparece.** Buscar la copia del USB. No crear una llave nueva
"para seguir": un APK firmado con otra llave no actualiza a nadie. Ver R6.

**F12 · Google rechaza o advierte.** Leer el motivo exacto, anotar la fecha límite en
`PENDIENTES.md`, y seguir la sección 4 de la estrategia.

**F13 · Un familiar perdió sus datos.** Averiguar qué hizo (¿desinstaló?, ¿borró datos?,
¿actualizó?). Si fue una actualización, es un error grave de migración: detener el reparto
de esa versión. Decirle la verdad. Acelerar el bloque 2.

**F14 · No entiendes una parte del código o del pedido.** Dilo. Pregunta a Ismael o lee
`docs/ARCHIVOS.md` y el archivo entero antes de tocarlo. Un cambio a ciegas en reglas,
base de datos o Kotlin es peor que una pregunta.

**F15 · No puedes ejecutar comandos ni ver el repositorio** (eres una IA de chat). Trabaja
por archivos: pide a Ismael que pegue el archivo que hay que cambiar, devuélvele el archivo
**completo** corregido y dile en qué ruta guardarlo. Dale los comandos uno por uno
(`flutter analyze`, `flutter test`) y pídele que pegue el resultado. Recuérdale registrar el
cambio y subirlo.

---

## 7. Lista antes de entregar cada parte

1. `git pull` al empezar.
2. `flutter analyze`: 0 errores y 0 advertencias.
3. `flutter test`: todas pasan, y hay pruebas nuevas para lo nuevo.
4. Probado en el celular por cable si la parte toca Kotlin, permisos, correo o base de datos.
5. Si cambió una tabla: migración, `.g.dart` y prueba con la versión anterior (E9).
6. Revisado el cambio en busca de datos personales y de archivos de llave.
7. `docs/CAMBIOS.md` (arriba, con "Probado" y "No probado"), `docs/PENDIENTES.md` y
   `docs/ARCHIVOS.md` al día; este plan, si cambió algo de él.
8. Commit en español y `git push` a `main`.
9. Mensaje a Ismael en simple: qué cambió, en qué archivo, qué tiene que probar y cómo.

**Si además sale un APK para repartir:** número después del `+` subido; compilado en la
laptop de Ismael; firma comprobada (F8); instalado **encima** de una versión anterior con
datos y recorrido entero; anotado en `CAMBIOS.md` qué versión se repartió y a quién.

## 8. Cómo debe quedar la app para que cualquiera la instale

1. Recibe un enlace (Play Store, o el APK con su guía).
2. Instala. Si es por APK, la guía explica los permisos de instalación.
3. **Bienvenida:** nombre, nombre completo, bancos y billeteras, moneda, cuánto guardar.
4. **Registro automático:** qué lee la app y qué no, botón "Activar ahora" y, si el celular
   lo bloquea, los pasos exactos en pantalla.
5. **Batería:** la app detecta si el celular puede dormirla y guía el cambio.
6. **Correo (opcional):** botón de Google cuando exista; mientras, función avanzada.
7. **PIN de 6 números y huella (opcional).**
8. La app anota sola. Lo que no entiende lo muestra y deja compartirlo sin datos personales.
9. Puede **exportar una copia** y recuperarla en otro celular.
10. Puede **borrar todo** desde Ajustes.

Falta para llegar ahí: 3 (nombre completo), 4 (pasos en pantalla), 8 (compartir), 9 y 10.

## 9. Quién hace qué

**Solo Ismael:** probar en su celular; pegar mensajes reales; guardar la llave de firma y
sus copias; crear y pagar cuentas; verificar su identidad; conseguir a los probadores;
activar ajustes de su GitHub; aceptar condiciones legales; decidir cada cambio de rumbo.

**La IA:** código, pruebas, documentos, borradores de política de privacidad y de textos de
la tienda, guías, y explicarle cada paso de los trámites.

## 10. Preguntas abiertas para Ismael

1. ¿Qué encontraron tú y tu familia en estos días de prueba?
2. ¿El Yape que se anotó solo fue de otra persona (con "cód. de seguridad") o uno tuyo desde
   el banco? Decide si el riesgo R1 es real en tu celular.
3. ¿Qué bancos y billeteras usa tu familia? Fija el orden del bloque 4.
4. ¿Ya guardaste la segunda copia de la llave de firma?
5. ¿Activaste en GitHub las alertas de Dependabot y la verificación en dos pasos?
6. ¿Licencia del código, y si algún día lo haces público? (Si vas a cobrar por funciones,
   conviene mantenerlo privado: con el código a la vista es fácil saltarse el pago.)
7. ¿Tienes 12 personas con Android para la prueba cerrada de Play Store?
