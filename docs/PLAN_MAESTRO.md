# Plan maestro de YupanaPay

Escrito el 16 nov 2026 por Claude (modelo Fable 5.2) a pedido de Ismael, después de revisar
todo el repositorio en el commit `a892fa6`. Es la guía para **cualquier versión de Claude**
(Opus, Sonnet u otra) que continúe el trabajo, en Claude Code o en el chat.

**Cómo usar este documento**

- Léelo completo una vez antes de tu primera tarea. Después basta con la sección 3 (orden de
  trabajo) y la sección 5 (errores probables).
- Manda `CLAUDE.md` (reglas) y `docs/PENDIENTES.md` (estado al día). Este plan explica el
  porqué, el orden y los riesgos. Si algo de aquí contradice lo que ves en el código, gana
  el código: corrige este documento en el mismo commit.
- Cuando termines un bloque de la sección 3, marca su casilla aquí y en `PENDIENTES.md`.
- Cómo hacer crecer la app (caminos para Play Store, formas de ganar dinero, imprevistos y
  sus salidas) está en `docs/ESTRATEGIA_DE_CRECIMIENTO.md`.
- Las cosas que dependen de reglas de Google tienen fecha de comprobación. Si pasaron más de
  dos meses desde esa fecha, vuelve a comprobarlas en la fuente oficial antes de actuar.

---

## 1. Qué quiere Ismael (no lo pierdas de vista)

1. Que la app **anote sola** sus ingresos y gastos (Yape, Banco de la Nación, Cuenta DNI),
   que él pueda corregir la categoría después, y que "Disponible por día" se mueva solo.
   Es la función más importante y la quiere "perfecta".
2. Que **otras personas puedan instalarla** y configurarla sin ayuda. Primero por archivo
   APK, después por Play Store.
3. Que más adelante el correo se conecte con un botón **"Iniciar sesión con Google"**, en
   vez de la contraseña de aplicación (pedido el 16 nov 2026).
4. **Aprender**: no sabe programar. Quiere entender qué se hace y poder modificar el código
   él mismo algún día.
5. Tener todo registrado en GitHub, con cada cambio explicado.

## 2. Dónde está el proyecto hoy (16 nov 2026)

### 2.1 Comprobado por mí en esta revisión

- `flutter test`: **216 pruebas pasan**. `flutter analyze`: 0 errores, 0 advertencias,
  51 avisos informativos (casi todos por `material.dart` marcado como antiguo en Flutter 3.50;
  no urge, ver bloque H).
- El código está ordenado y cumple las reglas: cada archivo tiene `// Qué hace:`, los
  lectores son estrictos, no hay permiso de SMS, el buzón se abre en solo lectura y la
  contraseña del correo va al almacén cifrado.
- La base de datos está en la versión 4, con migraciones que conservan los datos.

### 2.2 Lo hecho, por fase

| Fase | Estado | Confirmado por Ismael en el celular |
|---|---|---|
| 0 · Diseño y pantallas | Hecha | Sí |
| 1A–1E · Base cifrada, ajustes, PIN, huella, categorías, gráficos, Excel | Hecha | Sí |
| 1F · Foto del comprobante | **No hecha** (pospuesta por Ismael) | — |
| 2A–2C · Marcas, lectores y reglas | Hecha | Sí |
| 2D–2F · Leer notificaciones, que no se detenga, ajustes por banco | Hecha | **Solo en parte** (ver 2.3) |
| 3A–3C · Lectores de correo, reglas y conexión con Gmail | Hecha | **Solo la conexión** |
| 4 · Gastos fijos, presupuestos y metas | Hecha el 16 nov 2026 | Sí |
| 5 · Consejos, pregunta de categoría, pulido | No empezada | — |
| 6 · Extras | No empezada | — |

### 2.3 Deuda de pruebas en el celular (lo más importante de este documento)

Ismael pidió avanzar sin esperar cada prueba, así que se juntó deuda. **Nada de esto está
comprobado con un caso real.** Hasta cerrarla, las fases 2 y 3 no están terminadas, por
mucho que pasen las pruebas automáticas.

| # | Qué falta ver funcionar | Por qué importa |
|---|---|---|
| D1 | Un Yape recibido **de otra persona** (formato con "cód. de seguridad") anotado solo | Android 15 y superiores esconden a las apps que leen notificaciones los avisos con códigos de un solo uso. Si Android trata ese texto como un código, el aviso llega vacío y cae en "Mensajes que no entendí". Es el formato más común de Yape. Ver riesgo R1. |
| D2 | Un SMS real del 20705 leído desde la notificación de Mensajes | No se ha visto ninguno pasar por el servicio. El código cubre las dos formas habituales, pero es una suposición. |
| D3 | Banco → Yape propio: debe quedar **un solo** movimiento "entre mis cuentas" | Es la regla más delicada (une hasta tres avisos). |
| D4 | Lo mismo con la app cerrada y después de reiniciar el celular | Samsung apaga servicios para ahorrar batería. |
| D5 | Apagar y encender Yape en Registro automático; botón "Pagué con Yape" | Parte 2F completa. |
| D6 | Un pago con Yape **nuevo** → correo → "Revisar el correo ahora" → gasto "por revisar" | Recorrido completo de la Fase 3. |
| D7 | Una transferencia del banco: SMS + correo = **un** movimiento con el nombre del beneficiario | No se ha visto llegar ningún correo real del banco por la app. |
| D8 | La huella sigue funcionando (cambió la ventana de Android en la 2D) | Podría haberse roto sin que las pruebas lo noten. |
| D9 | La bienvenida nueva, en una instalación desde cero | Solo aparece la primera vez. |
| D10 | Un celular con otra app de SMS (por ejemplo Samsung Mensajes) | El cambio del 16 nov no se probó. |

### 2.4 Problemas que encontré leyendo el código

Ninguno rompe la app hoy. Están ordenados por importancia. Son tareas del bloque B.

| # | Problema | Dónde | Qué hacer |
|---|---|---|---|
| P1 | **Pago con Yape anotado dos veces.** Si Ismael usa "Pagué con Yape" y luego llega el correo del mismo pago, quedan dos gastos. La búsqueda de "misma operación" solo mira movimientos que vinieron de notificación o correo, no los manuales. | `registrador_avisos.dart`, `_buscarMismaOperacion` | Al llegar un `correoYapePagoEnviado`, buscar también un gasto **manual**, método Yape, mismo monto y cercano en el tiempo (propón la ventana a Ismael; sugiero el mismo día). Si hay exactamente uno, juntarlos y conservar la categoría que él puso. Si hay más de uno, no adivinar: registrar "por revisar". Con pruebas para cada caso. |
| P2 | **La letra Nunito se baja de internet.** `assets/google_fonts/` solo tiene un LEEME. Antes la app no tenía permiso de internet y usaba la letra de Android; ahora que lo tiene, el paquete `google_fonts` descarga Nunito desde servidores de Google al abrir. Eso contradice "internet solo para el correo" y habría que declararlo en la política de privacidad. | `lib/core/tema/app_tema.dart`, `assets/google_fonts/` | Meter los cinco archivos `.ttf` de Nunito en `assets/google_fonts/` (licencia libre OFL; avisar a Ismael antes de descargar) y poner `GoogleFonts.config.allowRuntimeFetching = false` en `main.dart`. Comprobar en el celular **sin internet** que la letra es Nunito. |
| P3 | **El nombre completo no se pide en la bienvenida.** Sin él, la app no reconoce el dinero entre cuentas propias y lo cuenta como ingreso o gasto. Ismael lo puso a mano en Ajustes; otra persona no sabrá que existe. | `onboarding_pantalla.dart` | Pedirlo en la bienvenida, explicando para qué sirve, con opción de saltarlo. |
| P4 | **El correo se vuelve a bajar entero cada vez.** Cada revisión trae hasta 40 correos completos desde el día de conexión, aunque ya estén anotados. Con meses de uso gasta datos y tiempo. | `cliente_correo.dart`, `recogerCorreos` | Guardar el último correo visto (su número "UID" y el "UIDVALIDITY" del buzón) y pedir solo los posteriores. Mantener el descarte por identificador como segunda defensa. |
| P5 | **Montos de S/ 1,000 o más no se reconocen.** Es a propósito (no hay ejemplo real), pero un sueldo o un depósito grande caerá en "Mensajes que no entendí". | `lectores_mensajes.dart`, `_aCentimos` | No tocar hasta tener un mensaje real. Pedírselo a Ismael en cuanto ocurra. |
| P6 | **Documentos viejos.** `README.md` dice "Fase 0" y "sin internet". `GUIA_PASO_A_PASO.md` es de la Fase 0. `pubspec.yaml` dice versión 0.2.0 y "Fase 1"; Ajustes dice "Fase 2". | Raíz del proyecto | Actualizar README y la descripción. Subir la versión con cada entrega (ver bloque C). |
| P7 | **Avisos en espera sin cifrar.** La cola de Kotlin guarda el texto del aviso en un archivo privado de la app hasta que Dart lo recoge. Otras apps no pueden leerlo, pero no está cifrado como la base de datos. | `ColaDeAvisos.kt` | Riesgo bajo. Dejarlo anotado en la política de privacidad; cifrarlo solo si Ismael lo pide. |
| P8 | **Falta guiar el "ajuste restringido".** Quien instale por APK no podrá activar el acceso a notificaciones hasta permitir los ajustes restringidos. La app no lo explica. Ver R2. | `permisos_pantalla.dart`, bienvenida | Bloque C. |

---

## 3. Orden de trabajo

Regla de oro: **un bloque a la vez, en partes pequeñas, y no se pasa al siguiente sin que
Ismael lo confirme en su celular.** Si él pide saltarse una prueba, se puede, pero la deuda
se anota en la tabla 2.3 el mismo día.

### Bloque A · Cerrar la deuda de pruebas (primero, sin escribir código nuevo)

- [ ] Preparar para Ismael una **lista de pruebas** de una página, en simple, con D1 a D9:
      qué hacer, qué debe ver y dónde mirarlo. Que la marque y cuente lo que no salió.
- [ ] Empezar por **D1**. Si el Yape con código llega vacío o como "contenido oculto",
      detenerse y aplicar el plan del riesgo R1 antes de seguir.
- [ ] Cada aviso que caiga en "Mensajes que no entendí" es un **formato nuevo**: pedirle el
      texto (sin celular, cuenta ni DNI), escribir su lector y su prueba. No aflojar un
      lector existente para que "pase".
- [ ] Al terminar: marcar 2D, 2E, 2F y la Fase 3 como confirmadas en `PENDIENTES.md`.

Mientras Ismael prueba, se puede avanzar el bloque B, que no cambia lo que él está probando
salvo P1 (avísale cuando P1 esté instalado).

### Bloque B · Corregir lo encontrado

- [x] P2 (letra Nunito dentro de la app). Hecho el 16 nov 2026; falta verla sin internet.
- [x] P1 (pago con Yape duplicado). Hecho el 16 nov 2026 (regla: mismo monto, mismo día,
      exactamente uno); falta probarlo con un pago real.
- [ ] P3 (nombre completo en la bienvenida).
- [ ] P6 (README, guía y versión al día).
- [ ] P4 (no volver a bajar correos ya vistos).

### Bloque C · Versión para compartir por APK (primera meta de "que otros la instalen")

Objetivo: un archivo `yupanapay-1.0.0.apk` que un amigo de Ismael instale y configure solo.

- [x] **Identificador definitivo** (16 nov 2026: Ismael decidió dejar `pe.yupanapay.yupanapay`).
      Texto original: Hoy es `pe.yupanapay.yupanapay`. Una vez publicada, no
      se puede cambiar nunca. Preguntarle a Ismael si se queda así o pasa a `pe.yupanapay.app`
      (cambiarlo ahora obliga a reinstalar y se pierden los datos del celular de prueba:
      exportar a Excel antes).
- [ ] **Ícono propio** (hoy es el de Flutter) y pantalla de arranque. Pedirle a Ismael una
      idea o proponerle tres. El paquete `flutter_launcher_icons` lo genera; es una descarga
      nueva, avisar antes.
- [x] **Llave de firma** (creada el 16 nov 2026 en `C:\Users\ASUS\yupanapay-llave\`, fuera
      del repositorio; falta que Ismael guarde dos copias). Texto original: Crear un archivo de llave propio y configurar la firma de la
      versión final en `android/app/build.gradle.kts` leyendo `android/key.properties`.
      Ver el error E7: la llave y sus contraseñas **nunca** van a GitHub, y perderla impide
      actualizar la app para siempre. Ismael debe guardar dos copias fuera de la laptop.
- [ ] **Versión final** con `flutter build apk --release`. Revisar el tamaño y probar esa
      versión (no la de prueba) en el celular: PIN, huella, base cifrada, avisos, correo,
      Excel. La versión final se comporta distinto que la de prueba (ver E8).
- [ ] **Guía de instalación para otra persona**, dentro de la app y en una hoja aparte:
      permitir instalar el APK, permitir "ajustes restringidos", activar el acceso a
      notificaciones, quitar el ahorro de batería. Con capturas de un Samsung y, si se
      consigue, de otra marca.
- [ ] **Numeración de versiones:** `versión+número` en `pubspec.yaml` (por ejemplo
      `1.0.0+10`). El número después del `+` sube en cada entrega y nunca se repite.
- [ ] **Copia de seguridad.** La base está cifrada con una clave que vive solo en ese
      celular y `allowBackup` está apagado: si alguien cambia de teléfono o desinstala,
      **pierde todo**. Antes de repartir hace falta "Exportar copia" e "Importar copia"
      (un archivo protegido con una contraseña que elige la persona). El Excel no sirve para
      esto: no se puede volver a importar.
- [ ] **Prueba con otra persona:** que alguien que no sea Ismael la instale siguiendo solo
      la guía, en otro celular. Anotar dónde se trabó y arreglarlo.
- [ ] **Verificación de desarrollador de Android** (ver R3): antes de 2027 Ismael tendrá
      que registrarse como desarrollador verificado incluso para repartir por APK.

### Bloque D · Fase 4 (gastos fijos, presupuestos y metas)

Se puede intercalar con el bloque C si Ismael prefiere ver funciones nuevas. Antes de
escribir código: proponerle el plan en partes y acordar qué significa cada cosa. Ya hay dos
datos guardados sin usar que sirven aquí: "ingreso mensual" y "día de pago" de la bienvenida.
Cuidado con la fórmula de "Disponible por día": es una decisión tomada; cualquier cambio
se le pregunta antes. El 16 nov 2026 Ismael decidió que también reste los gastos fijos que
faltan pagar ese mes (ya está hecho).

### Bloque E · Más formatos y más bancos

- [ ] Banco de la Nación: retiro, compra con tarjeta, pago de servicios, depósito en
      ventanilla o agente, montos con miles. Cuenta DNI. Solo con mensajes reales.
- [ ] Yape: pago a comercio con QR, recarga, y el correo de esos casos.
- [ ] Para otras personas: **Plin, BCP, Interbank, BBVA, Scotiabank**. Cada uno necesita su
      nombre interno de app (comprobado en un celular real), sus textos reales y sus pruebas.
      Hace falta un modo para que un usuario **comparta un mensaje no entendido** con Ismael
      quitando antes sus datos (hoy solo existe "copiar").
- [ ] Preparar el código para varias fuentes: `FuenteAviso` hoy tiene dos valores y hay
      `switch` que dependen de eso en varios archivos. Antes del tercer banco, convertirlo en
      una lista de "fuentes" con sus datos (nombre, app, remitentes, lectores), para que
      agregar un banco sea agregar un archivo y no tocar diez.

### Bloque F · Play Store

Requisitos comprobados el 16 nov 2026 (volver a comprobarlos al llegar aquí):

- [ ] **Cuenta de desarrollador**: pago único de 25 dólares y verificación de identidad.
      Lo hace Ismael con sus datos; Claude no crea cuentas ni paga.
- [ ] **Prueba cerrada obligatoria**: las cuentas personales nuevas deben tener una prueba
      cerrada con al menos **12 personas inscritas durante 14 días seguidos** antes de pedir
      el acceso a producción. Ismael tiene que conseguir a esas 12 personas (compañeros,
      familia) con cuenta de Google y celular Android. Empezar a juntarlas desde el bloque C.
      Fuente: https://support.google.com/googleplay/android-developer/answer/14151465
- [ ] **Política de privacidad** en una página pública (sirve GitHub Pages, gratis). Debe
      decir, en simple: qué lee la app (solo avisos de bancos y billeteras elegidos, y solo
      correos de esos remitentes), que todo queda en el celular, que no hay servidor, qué
      conexiones a internet hace, y cómo borrar todo.
- [ ] **Formulario "Seguridad de los datos"** de Play Console, coherente con esa política.
- [ ] **Declaración de funciones financieras** (Play la pide a todas las apps).
- [ ] **Acceso a notificaciones**: explicar dentro de la app, antes de pedirlo, qué se lee y
      para qué (la pantalla "Registro automático" ya lo hace). Preparar un video corto que lo
      muestre, por si Google lo pide. Google puede rechazar o pedir cambios: responder con
      hechos (qué apps se filtran, qué no se guarda).
- [ ] **Sin permiso de SMS, nunca.** Play exige ser la app de SMS predeterminada para
      pedirlo. Tampoco intentar leer SMS por otra vía dentro de la tienda sin antes confirmar
      que leerlos desde la notificación es aceptable (ver R4).
- [ ] Ficha de la tienda: nombre, descripción corta y larga, ícono 512×512, imagen de
      portada, al menos 4 capturas, clasificación de contenido, país (Perú).
- [ ] Subir el formato **AAB** (`flutter build appbundle`), no el APK, con la misma llave.

### Bloque G · "Iniciar sesión con Google" para el correo

Pedido explícito de Ismael. Es lo más difícil del plan por las reglas de Google, no por el
código. Comprobado el 16 nov 2026:

- Leer correos de Gmail usa un permiso que Google clasifica como **"restringido"**. Toda app
  que lo pida necesita la **verificación de app** de Google (página web, política de
  privacidad, video de demostración y justificación).
- Además, Google exige una **revisión de seguridad anual de pago** (se llama CASA) a las
  apps que pueden enviar esos datos a un servidor. YupanaPay no tiene servidor: todo queda
  en el celular. La documentación oficial liga la revisión a tener esa capacidad de servidor,
  pero hay respuestas recientes en foros de Google que dicen que ser "solo local" ya no
  libra automáticamente. **No está claro, y no hay que prometerle nada a Ismael** hasta que
  Google responda en el propio trámite.
  Fuente: https://developers.google.com/identity/protocols/oauth2/production-readiness/restricted-scope-verification
- Sin verificación, una app puede funcionar con **hasta 100 usuarios**, que ven una pantalla
  de advertencia de "app no verificada".

Camino recomendado, por etapas:

1. **Ahora:** dejar la contraseña de aplicación como está, presentada como función avanzada.
2. **Con el APK entre conocidos:** agregar el botón de Google en modo "no verificada" (tope
   de 100 personas, con advertencia). Sirve para probar el flujo de verdad.
3. **Antes de Play Store:** pedir la verificación. Si Google confirma que una app sin
   servidor no necesita la revisión de pago, seguir. Si la exige, decidir con Ismael entre
   pagarla cada año, publicar con el correo solo como función avanzada, o publicar sin correo.

Cómo hacerlo en el código cuando toque:

- Pedir solo el permiso de **lectura** (`gmail.readonly`), nunca el de acceso total.
- Crear `ClienteCorreoGoogle` que cumpla la misma interfaz `ClienteCorreo`. Los lectores, las
  reglas y `RegistradorAvisos` no se tocan: ya están separados para esto.
- Buscar igual que hoy: solo los remitentes conocidos y solo desde el día de conexión.
- Guardar el permiso (el "token") en `flutter_secure_storage`. Nunca en `preferencias`.
- Mantener la opción de contraseña de aplicación para quien la prefiera.
- La cuenta de Google Cloud donde se registra la app es de Ismael; él hace los pasos que
  piden su identidad.

### Bloque H · Mantenimiento (cuando haya un hueco)

- [ ] Los 51 avisos de `flutter analyze` por `material.dart` antiguo: migrar cuando Flutter
      lo exija. Es un cambio en todos los archivos de pantallas; hacerlo solo, en un commit
      aparte, sin mezclarlo con funciones.
- [ ] 1F · Foto del comprobante (pedirá permiso de cámara o de fotos: explicarlo).
- [ ] Revisar el correo con la app cerrada (WorkManager). Solo si Ismael lo pide: gasta
      batería y complica la aprobación en Play.
- [ ] Soles y dólares a la vez (pospuesto por Ismael).
- [ ] Fases 5 y 6.

---

## 4. Riesgos grandes y qué hacer si ocurren

**R1 · Android esconde el Yape con "cód. de seguridad".**
Desde Android 15, los avisos que el sistema detecta como códigos de un solo uso llegan
vacíos a las apps que leen notificaciones. El celular de Ismael tiene Android 17.
Cómo saberlo: prueba D1. Mirar por USB si el texto llega vacío o como "contenido oculto".
Si ocurre: (1) no intentar saltarse la protección; (2) revisar si el título u otros campos
de la notificación traen el monto y el nombre; (3) si no hay nada utilizable, mostrar en la
app "Recibiste un Yape, pero tu celular oculta el detalle" con un botón para anotarlo
rápido, en vez de dejarlo perdido en "Mensajes que no entendí"; (4) comprobar si pasa igual
instalando desde Play (prueba interna), porque Android puede tratar distinto a las apps de
tienda. Contarle a Ismael el resultado tal cual.

**R2 · "Ajustes restringidos" al instalar por APK.**
Desde Android 13, una app instalada desde un archivo no puede activar el acceso a
notificaciones hasta que la persona entra a Información de la app > menú de tres puntos >
"Permitir ajustes restringidos", y esa opción solo aparece después de haber intentado
activar el permiso una vez. **Ismael nunca lo vio** porque su app se instala por cable, que
no tiene esa restricción. Por eso hay que probarlo instalando el APK de verdad (bloque C).

**R3 · Verificación de desarrollador para instalar fuera de la tienda.**
Google ya exige en Brasil, Indonesia, Singapur y Tailandia que toda app, también las
instaladas por APK, pertenezca a un desarrollador verificado, y anunció que en **2027** lo
extenderá al resto del mundo, Perú incluido. Hay un tipo de cuenta de "distribución
limitada" para estudiantes y aficionados. Conclusión: repartir por APK no evita registrarse
con Google; conviene que Ismael abra su cuenta de desarrollador con tiempo.
Fuente: https://android-developers.googleblog.com/2026/03/android-developer-verification-rolling-out-to-all-developers.html

**R4 · Google rechaza la app por leer los SMS desde la notificación.**
La política de SMS dice que no se debe obtener esos datos "por métodos alternativos" cuando
no se es la app de SMS. Leer la notificación de Mensajes podría interpretarse así. Si lo
objetan: publicar en la tienda con solo Yape y correo, y dejar el SMS del banco para la
versión APK, con un interruptor de compilación. Diseñar desde ya para que apagar la fuente
"SMS por notificación" sea una sola línea.

**R5 · Yape o el banco cambian el texto de sus avisos.**
Pasará. Los lectores estrictos hacen que el fallo sea visible ("Mensajes que no entendí")
y no silencioso. Respuesta: pedir el texto nuevo, agregar un lector **nuevo** junto al
anterior (no reemplazarlo: puede haber celulares con la versión vieja de la app del banco)
y su prueba.

**R6 · Se pierde la llave de firma.** No hay arreglo: habría que publicar una app nueva y
todos reinstalar. Prevención en el bloque C.

**R7 · Google cierra las contraseñas de aplicación o el acceso por IMAP.** Entonces el
bloque G deja de ser opcional. Por eso `ClienteCorreo` es una interfaz.

---

## 5. Errores que es probable que cometas, y cómo evitarlos

Escrito pensando en un modelo que llega sin contexto. Cada uno ya pasó o estuvo cerca.

**E1 · Dar algo por terminado porque pasan las pruebas.**
Las 216 pruebas usan un celular y un Gmail "de mentira". No demuestran que Android entregue
la notificación ni que el correo real calce. Regla: en cada entrega escribe dos listas,
"Probado" y "No probado", y no marques una parte como confirmada hasta que Ismael lo diga.

**E2 · Inventar o aflojar un formato de mensaje.**
Tentación típica: "seguro el retiro dice algo parecido" o "acepto cualquier texto antes del
monto para que pase". No. Sin mensaje real pegado por Ismael no hay lector. Si un mensaje
real no calza, se agrega un lector nuevo con ese ejemplo exacto como prueba.

**E3 · Subir datos personales a GitHub.**
Los ejemplos de las pruebas llevan nombres inventados con el mismo formato. Antes de cada
commit busca en el cambio: el nombre real de Ismael, celulares de 9 dígitos, números de
cuenta, correos y contraseñas. Los registros técnicos (`Log`, `debugPrint`) solo llevan
cantidades y de dónde vino el aviso, nunca el texto. En la versión final `debugPrint` sigue
escribiendo en el registro del celular: no lo uses para contenido.

**E4 · Avanzar varias partes de golpe.**
Ismael a veces dice "sigue con todo". Se puede, pero entonces: partes pequeñas, un commit
por parte, y la deuda de pruebas anotada. No empieces una fase nueva con la deuda de la
anterior sin decírselo claramente.

**E5 · Hablarle en difícil.**
Nada de "parser", "regex", "provider", "IMAP" o "OAuth" sin explicarlo en la misma frase.
Di siempre qué archivo tocas y por qué. Si necesitas una palabra técnica, enséñasela.

**E6 · Cambiar una decisión tomada sin preguntar.**
Las de `CLAUDE.md` (céntimos, una sola moneda, fórmula del disponible, sin permiso de SMS,
bloqueo sin Navigator, versiones de paquetes). Si crees que una está mal, explícale por qué
y espera su respuesta.

**E7 · Subir la llave de firma o `key.properties`.**
`android/.gitignore` ya los excluye. Antes del commit de la firma, ejecuta `git status` y
comprueba que no aparecen. Nunca escribas las contraseñas de la llave en un archivo del
repositorio ni en `CAMBIOS.md`.

**E8 · Probar solo la versión de prueba.**
La versión final quita código que cree que no se usa y no trae permisos que la de prueba
agrega sola. Cosas que pueden fallar solo en la final: el servicio de Kotlin, el cifrado, la
huella, la conexión al correo. Antes de entregar un APK, instala **ese** APK y recorre todo.

**E9 · Romper la base de datos de quien ya tiene datos.**
Si cambias una tabla: sube `schemaVersion`, escribe el paso en `onUpgrade`, ejecuta
`dart run build_runner build`, sube el `.g.dart` y agrega una prueba que abra una base de
la versión anterior. Nunca borres y recrees tablas. Cuando la app esté en manos de otros,
un error aquí les borra todo.

**E10 · Agregar un paquete sin avisar, o uno que rompe la privacidad.**
Avisa antes y explica qué es. Desconfía de paquetes de anuncios, estadísticas o reporte de
errores en la nube: mandan datos fuera del celular y contradicen lo que la app promete.

**E11 · Pedir permisos de más.**
Cada permiso nuevo se explica a Ismael, se pide solo cuando hace falta y se anota para la
política de privacidad. Nunca `READ_SMS`, `RECEIVE_SMS` ni accesibilidad.

**E12 · Juntar o separar mal dos movimientos.**
Las reglas de "misma operación" son lo más frágil. Ante la duda, la regla del proyecto es
**registrar los dos "por revisar"**; un duplicado visible se corrige en dos toques, un
movimiento perdido no se nota. Cada cambio en `registrador_avisos.dart` o
`reglas_avisos.dart` lleva pruebas de los casos en que **no** se debe unir.

**E13 · Sumar mal el dinero entre cuentas propias.**
Un movimiento "entre mis cuentas" no cuenta en totales ni en "Disponible por día"
(`cuentaEnTotales` en `modelos.dart`). Si agregas un cálculo nuevo (presupuestos, metas,
gráficos), usa esa misma condición.

**E14 · Usar `TextField` o diálogos en la pantalla de bloqueo.**
Está fuera del navegador de la app a propósito y tiene su propio teclado. Si los usas,
falla.

**E15 · Confiar en una regla de Google de memoria.**
Cambian varias veces al año. Antes de afirmar algo sobre Play Store, Gmail o Android,
búscalo en la página oficial y pon la fecha en la que lo comprobaste.

**E16 · Trabajar sobre una copia vieja.**
Empieza cada sesión con `git pull`. Ismael también habla con Claude en el chat, y desde ahí
pueden llegar cambios en `docs/`. Si hay conflicto, no lo resuelvas a ciegas: muéstraselo.

**E17 · Probar con el Gmail o las notificaciones reales mirando el contenido.**
Para comprobar por cable, mira solo cantidades y resultados ("1 correo de Yape, entendido").
No copies el texto de avisos o correos reales a la conversación ni a archivos.

**E18 · Tocar muchas cosas en un commit.**
Un commit = una idea, con mensaje en español que la explique. Así Ismael puede seguir el
historial y deshacer una sola cosa si hace falta.

---

## 6. Lista antes de entregar cada parte

1. `git pull` al empezar.
2. `flutter analyze`: 0 errores y 0 advertencias.
3. `flutter test`: todas pasan, y hay pruebas nuevas para lo nuevo.
4. Probado en el celular por cable, si la parte toca Kotlin, permisos, correo o base de datos.
5. Revisado el cambio en busca de datos personales (E3) y de archivos de llave (E7).
6. `docs/CAMBIOS.md` con "Probado" y "No probado"; `docs/PENDIENTES.md` y
   `docs/ARCHIVOS.md` al día; este plan, si cambió algo de él.
7. Commit en español y `git push` a `main`.
8. Mensaje a Ismael en simple: qué cambió, qué archivo, qué tiene que probar él y cómo.

## 7. Cómo debe quedar la app para que cualquiera la instale

Recorrido que debe funcionar sin ayuda de nadie:

1. La persona recibe un enlace (Play Store, o el APK con su guía de una página).
2. Instala. Si es por APK, la guía le explica los dos permisos de instalación.
3. **Bienvenida**: nombre, nombre completo (para sus propias cuentas), bancos y billeteras
   que usa, moneda, y si quiere guardar una parte cada mes.
4. **Registro automático**: una pantalla que dice qué lee la app y qué no, con el botón
   "Activar ahora". Si el celular bloquea el ajuste, la app le muestra los pasos exactos.
5. **Batería**: la app detecta si el celular puede dormirla y guía el cambio.
6. **Correo (opcional)**: botón de Google cuando exista; mientras tanto, contraseña de
   aplicación como opción avanzada.
7. **PIN y huella (opcional)**.
8. Desde ahí, la app anota sola. Lo que no entiende lo muestra y deja compartirlo, sin datos
   personales, para que se agregue ese formato.
9. Puede **exportar una copia** y recuperarla en otro celular.
10. Puede **borrar todo** desde Ajustes.

Qué falta para llegar ahí, en orden: bloques A, B, C (APK), E (más bancos, al menos Plin y
BCP para que le sirva a más gente), F (Play Store) y G (botón de Google).

## 8. Qué puede hacer Claude y qué tiene que hacer Ismael

**Solo Ismael:** probar en su celular; pegar mensajes reales; crear y pagar la cuenta de
desarrollador; verificar su identidad con Google; guardar la llave de firma y sus
contraseñas; conseguir a las 12 personas de la prueba cerrada; aceptar condiciones legales;
decidir cada cambio de rumbo.

**Claude:** todo el código, las pruebas, los documentos, la política de privacidad en
borrador, los textos de la tienda, las guías, y explicarle cada paso de los trámites.

## 9. Preguntas abiertas para Ismael

1. ¿El Yape que ya se anotó solo fue de otra persona (con "cód. de seguridad") o fue uno
   tuyo desde el banco? (Decide si el riesgo R1 es real en tu celular.)
2. ¿El identificador de la app se queda como `pe.yupanapay.yupanapay`?
3. ¿Qué bancos y billeteras usan las personas a las que quieres dársela primero?
4. ¿Tienes una idea para el ícono?
5. ¿Tienes 12 personas con Android para la prueba cerrada de Play Store?
6. ¿Qué sigue después de cerrar las pruebas: el APK para compartir (bloque C) o la Fase 4?
