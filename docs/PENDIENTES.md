# Pendientes

Lo que falta por hacer. Ismael puede escribir aquí directamente (botón del lápiz
en GitHub) o crear un "Issue"; Claude lo revisa al empezar cada sesión de trabajo.

Marca: `[ ]` pendiente · `[x]` hecho.

## Dónde estamos (16 nov 2026): pausa de desarrollo, Ismael prueba unos días

Ismael cerró la etapa de desarrollo por ahora. Va a usar la app unos días y después se
decide qué agregar. **Al volver, empezar por aquí:** preguntarle qué encontró y revisar la
sección "Avisos que no se registraron o se registraron mal".

Qué quedó instalado en su celular: la versión de prueba ("debug") con todo lo hecho hasta el
commit del refuerzo de seguridad. El instalador para repartir está fuera del repositorio, en
`C:\Users\ASUS\Desktop\YupanaPay-APK\YupanaPay-0.9.0.apk` (versión final, firmada con la
llave propia), junto con `Como-instalar.md`.

**Prueba con la familia (versión 0.9.0, firmada con la llave propia):**

- [ ] **Ismael: guardar dos copias de la carpeta `C:\Users\ASUS\yupanapay-llave\`** (un USB
      y otro lugar seguro, nunca GitHub ni WhatsApp). Sin esa llave no se puede actualizar
      la app de nadie. **Avance (16 nov 2026): Ismael ya la copió a un USB.** Falta la
      segunda copia en otro lugar.
- [ ] Primera instalación en el celular de un familiar, con Ismael al lado y siguiendo
      `docs/GUIA_INSTALACION.md`. Anotar dónde se trabó (sobre todo el "ajuste restringido").
      **Avance (28 nov 2026):** instalada por cable en un Redmi 13C (Android 15, HyperOS 2)
      del compañero de proyecto; abre sin errores. Desde WhatsApp **no instala**: Play
      Protect la rechaza (`INSTALL_FAILED_VERIFICATION_FAILURE`) por la "protección mejorada
      contra fraudes" (app de WhatsApp/navegador + permiso de leer notificaciones). El
      archivo llegó completo (mismo MD5). La guía ya explica las dos salidas.
- [ ] Probar en ese Redmi: ~~permiso de notificaciones~~ (dado y comprobado por cable el
      28 nov, junto con batería "Sin restricciones" e inicio automático), un Yape real y que siga anotando con la app cerrada (Xiaomi suele cortar apps en
      segundo plano: "Ahorro de batería > Sin restricciones" y "Inicio automático").
- [ ] Averiguar si una **actualización** enviada por WhatsApp también la bloquea Play
      Protect (hoy solo se comprobó la primera instalación).
- [ ] **Decisión de Ismael:** como "al menos 3 instalaron sin ayuda" (etapa 1 de la
      estrategia) es difícil con este bloqueo, considerar la prueba interna de Play Store
      (hasta 100 personas invitadas; pago único de 25 USD; ver estrategia, sección 4).
- [ ] Anotar marca, modelo y app de SMS de cada celular que la pruebe. Hoy los SMS del banco
      solo se leen desde Mensajes de Google y Samsung Mensajes.
- [ ] El celular de Ismael sigue con la versión de prueba ("debug"): no puede instalar la
      0.9.0 encima. Pasará a la definitiva cuando exista "Exportar/Importar copia".
- [ ] Para enviar una actualización a la familia: subir el número después del `+` en
      `pubspec.yaml`, `flutter build apk --release` y que la instalen encima (sin desinstalar).
- [ ] Urgente antes de que anoten mucho: copia de seguridad (bloque C), porque quien
      desinstale o cambie de celular lo pierde todo.

Lista de lo que conviene que pruebe en estos días (el detalle está más abajo, por sección):

- [ ] PIN: crear el de 6 números si el suyo era más corto; fallar 5 veces y ver la espera.
- [ ] Recibir un Yape con la app cerrada y con la app abierta.
- [ ] Hacer un pago con Yape, anotarlo con "Pagué con Yape", esperar el correo y tocar
      Ajustes > Correo > "Revisar el correo ahora": debe quedar un solo gasto.
- [ ] Transferencia del Banco de la Nación: SMS y correo deben quedar como un movimiento.
- [ ] Reiniciar el celular y comprobar que sigue registrando.
- [ ] Gastos fijos, presupuestos, metas y "Disponible por día" con datos de verdad.
- [ ] Letra Nunito con el celular sin internet.
- [ ] Exportar a Excel.
- [ ] Anotar cualquier aviso que caiga en "Mensajes que no entendí" (sin celular, cuenta ni
      DNI) para escribir su lector.

Lo que queda por hacer después, en orden sugerido: P3 (nombre completo en la bienvenida),
P4 (no volver a bajar correos ya vistos), bloque C (llave de firma, copia de seguridad, guía
de instalación), y las decisiones de Ismael anotadas en "Refuerzo de seguridad".

## Unión con el gestor de gastos del compañero (19 dic 2026)

Se trae a YupanaPay el saldo diario por ciclo de depósito, las reservas, el clasificador, el
chat, el voucher y el widget. Los números `UPCH-n` son tarjetas del tablero de Jira.

- [x] UPCH-8, 9, 10 y 11 · Proteger la clave, montos con coma, correo con marca y copia de prueba.
- [x] UPCH-25 y 30 · Clasificador, antifatiga, frases y montos de voucher (todavía sin pantalla).
- [ ] Ver en un celular lo anterior, y el correo con una cuenta real de Gmail.
- [x] UPCH-13, 14, 16, 17 y 18 · Saldo por ciclo, reservas y "¿Ya te depositaron?".
- [x] Recorrer en un celular el saldo por ciclo: empezar, apartar y pagar (HONOR, 20 dic 2026).
- [x] En el celular: confirmar un depósito (también adelantado), deshacer el pago de una reserva y cambiar la fecha.
- [ ] En el celular, con avisos reales: un pago que llegue por SMS y correo queda una sola vez, y la
      pregunta "¿Es el mismo pago?" (UPCH-24). También que corregir el monto antes del correo no duplique.
- [ ] Idea, por decidir (UPCH-24): anotar a mano después del correo puede duplicar; sin nombre
      completo, un envío al propio Yape queda como gasto e ingreso.
- [x] UPCH-15 · Depósito adelantado que cruza de mes.
- [ ] UPCH-20 · Conseguir mensajes reales de BCP, Plin y Lemon, con los datos tapados.
- [x] **Decisión de Ismael:** aceptó leer el SMS que llega del banco, en una variante aparte (UPCH-23).
- [x] UPCH-23 · Programado, en la variante con `yupanapay.leerSms=true`.
- [x] UPCH-28 · "¿Gasté, recibí o no es?" dentro de la app, y categoría propuesta (primera parte de UPCH-27).
- [~] UPCH-27 · La pregunta en la notificación. 23 dic, probada en el HONOR con pagos reales: botones,
      "Escribir…" y de noche. En la pantalla bloqueada sale con el permiso "Pantalla de bloqueo" de
      HONOR activado y dice solo "Tienes un pago por revisar"; al desbloquear vuelven los botones
      (25 dic). Falta ver en el celular la confirmación con "Corregir", que bloqueado diga solo
      "Anotado" y responder con la app cerrada.
- [ ] UPCH-27 · Si Android cierra la app con el celular bloqueado, los botones no vuelven al
      desbloquear (el pago queda por revisar).
- [ ] UPCH-25 · En el celular: tres pagos en 2 minutos dejan un solo resumen.
- [x] La pregunta de un Yape que yo pago tardaba minutos. 23 dic: 31 segundos con Gmail avisando de
      todos los correos.
- [~] UPCH-29 · En el HONOR la tarea del correo solo corre con internet (25 dic). Falta un pago
      que llegue solo por la revisión de cada minuto (sin que Gmail avise) y la batería de un día.
- [ ] UPCH-29 · Con el correo apagado y la app cerrada, un Yape o SMS se anota y pregunta.
- [x] Anotar un gasto a mano, borrarlo y abrir los ajustes de avisos desde la app (HONOR, 23 dic).
- [ ] Idea, por decidir: aviso al instante sin depender de Gmail (conexión abierta con el correo).
      Pide una notificación fija, más batería y un permiso nuevo.
- [x] UPCH-27 · Ver la categoría propuesta en el celular.
- [~] UPCH-28 · Patrick revisó la lista en el HONOR (25 dic). Falta copiar un mensaje y ver que
      salga con los números largos tapados.
- [x] UPCH-23 · En el celular: activar el permiso y recibir un SMS real del 20705.
- [ ] Tareas de Rosa, en orden: `docs/TAREAS_POR_CLAUDE.md`.

## Plan maestro (segunda versión, 16 nov 2026 por la noche)

El plan se reescribió después de la Fase 4, el refuerzo de seguridad y la versión 0.9.0:
**`docs/PLAN_MAESTRO.md`**. Está pensado para cualquier IA, porque Ismael puede cambiar de
una sesión a otra. El mensaje para arrancar una sesión nueva está en
**`docs/PROMPT_PARA_CONTINUAR.md`**. Lo que sigue, en este orden:

- [ ] **Bloque 1 · Recoger lo que encontraron Ismael y su familia.** Confirmar que la versión
      final 0.9.0 abre y funciona en un celular (nadie la ha abierto todavía). Repasar la
      tabla de pruebas pendientes (2.4 del plan). Hacer que la compilación final no use la
      llave de prueba sin avisar.
- [ ] **Bloque 2 · Copia de seguridad (exportar e importar).** Lo más urgente de programar:
      hoy quien desinstala o cambia de celular lo pierde todo. Después, pasar el celular de
      Ismael a la versión final.
- [ ] **Bloque 3 · Pulir lo que ya usan otras personas:** nombre completo en la bienvenida,
      guiar el "ajuste restringido" dentro de la app, "Ya lo pagué" sin duplicar, no volver a
      bajar correos ya vistos, botones "Enviar comentario" y "Compartir este mensaje", ayuda.
- [ ] **Bloque 4 · Más formatos y más bancos**, solo con mensajes reales. Antes del tercer
      banco, ordenar el código por "fuentes".
- [ ] **Bloque 5 · Play Store.** **Bloque 6 · "Iniciar sesión con Google".**
      **Bloque 7 · Fase 5, foto del comprobante y mantenimiento.**

**Ojo con Dependabot:** GitHub abrió 8 propuestas de actualización de paquetes (pestaña
"Pull requests"). Varias son versiones mayores que rompen el código. No aceptarlas a ciegas:
ver el error E19 del plan.

Preguntas abiertas para Ismael: sección 10 del plan.

## Estrategia de crecimiento (16 nov 2026)

Cómo llevar la app a Play Store y ganar dinero con ella sin perjudicar a quien la usa:
**`docs/ESTRATEGIA_DE_CRECIMIENTO.md`**. Tareas que salen de ahí:

- [ ] Separar "SMS por notificación" para poder apagarlo con una línea, y preparar las dos
      formas de armar la app (tienda y APK). Va con el bloque C.
- [ ] Botón "Enviar comentario" y botón "Compartir este mensaje" (números tapados y vista
      previa de lo que se envía). Va con el bloque C.
- [ ] Antes de la prueba cerrada en Play: página del proyecto con política de privacidad y
      términos de uso; correo del proyecto.
- [ ] Antes de publicar: activar "Play App Signing"; ayuda dentro de la app.
- [ ] Antes de cobrar: Ismael consulta impuestos y cuenta de cobro; elegir funciones "Pro"
      preguntando a usuarios reales.
- [ ] Ismael: decidir las cinco preguntas de la sección 11 de la estrategia.
- [ ] Ismael (cuando quiera): conversar con 10 personas que cobran con Yape, para validar la
      versión para negocios.

## Ahora

- [x] Permiso activado y primer aviso real de Yape leído (comprobado por USB el 15 nov 2026).
- [ ] Ismael confirma cómo quedó anotado ese aviso en Inicio o Historial.
- [ ] **Probar las partes 2D y 2E con avisos de verdad:** recibir un Yape, enviar del Banco
      de la Nación a Yape (debe quedar un solo movimiento "entre mis cuentas"), y repetirlo
      con la app cerrada y después de reiniciar el celular.
- [ ] **Probar la parte 2F:** apagar y encender Yape en Registro automático, y anotar un
      pago con el botón "Pagué con Yape" de Inicio.
- [ ] Con eso confirmado, la Fase 2 queda cerrada y se decide qué sigue (ver "Fases
      siguientes").
- [ ] Por comprobar con un SMS real del 20705: cómo entrega la app Mensajes ese aviso. El
      código está preparado para las dos formas habituales, pero no se ha visto ninguno.
- [ ] Para repartir la app como APK: Android trata el "acceso a notificaciones" como
      ajuste restringido en apps instaladas fuera de la tienda. Habrá que explicar el paso
      extra (Información de la app > menú > "Permitir ajustes restringidos").
- [ ] Otros celulares pueden usar otra app de SMS (por ejemplo Samsung Mensajes). Hoy solo
      se escucha Mensajes de Google, que es la de Ismael.

## Refuerzo de seguridad (pedido de Ismael, 16 nov 2026)

Se hace por partes y cada una espera el visto bueno de Ismael. Regla fija: nunca escribir en
la conversación, el código o los documentos el contenido de avisos, correos, contraseñas o
llaves.

- [x] Partes 0 a 6 hechas el 16 nov 2026 (ver `docs/CAMBIOS.md` y `docs/SEGURIDAD.md`).

**Lo que tiene que hacer Ismael en GitHub** (Claude no puede cambiar ajustes de su cuenta):

- [ ] En el repositorio: Settings > Advanced Security (o "Code security"). Activar
      "Dependabot alerts" y "Dependabot security updates".
- [ ] En esa misma página: "Secret Protection" / "Secret scanning" y "Push protection". En
      un repositorio privado gratuito pueden no estar disponibles; sí lo están si se hace
      público.
- [ ] En esa misma página: "Private vulnerability reporting" (para que avisen de fallas en
      privado, como dice `docs/SEGURIDAD.md`).
- [ ] En su cuenta: Settings > Password and authentication > activar la verificación en dos
      pasos, si no la tiene.

**Lo que tiene que probar Ismael en el celular:**

- [ ] Si su PIN tiene 4 o 5 números: entrar y crear el de 6 cuando lo pida.
- [ ] Fallar el PIN 5 veces: debe pedir esperar 30 segundos; cerrar y abrir la app y ver que
      la espera sigue.
- [ ] Recibir un Yape con la app cerrada y ver que se registra (la lista de espera ahora va
      cifrada).
- [ ] Exportar a Excel y leer el aviso nuevo.
- [ ] Decidir si enciende "Ocultar la app en capturas" (Ajustes > PIN y huella).

**Decisiones de Ismael:**

- [ ] Licencia del código (hoy no hay ninguna; ver las opciones que explicó Claude).
- [ ] Si hace público el repositorio, y cuándo.
- [ ] Actualizar paquetes a versiones mayores (`flutter_riverpod` 3, `go_router` 18,
      `fl_chart` 1, `google_fonts` 9): son cambios grandes, cada uno con pruebas.

**Anotado para más adelante:**

- [ ] La futura importación de copias de seguridad y la foto del comprobante (1F) deben
      limitar el tipo y el tamaño de archivo que aceptan, y no confiar en su contenido.
- [ ] Borrar los Excel viejos de la carpeta temporal de la app después de compartirlos.
- [ ] Quien entra solo con huella y tiene un PIN antiguo de 4 o 5 números no recibe el
      pedido de crear uno de 6 hasta que escriba su PIN. Se podría recordar en Ajustes.
- [ ] Subir las vueltas del hash del PIN si algún día el cálculo se pasa a código nativo
      (más rápido). Ya se guarda el número con cada PIN.
- [ ] Probar la versión final ("release") completa en el celular (bloque C del plan).

## Bloque B del plan maestro (corregir lo encontrado)

- [x] P2 · Letra Nunito dentro de la app (16 nov). **Falta que Ismael la vea sin internet.**
- [x] P1 · Pago con Yape duplicado (16 nov). **Falta probarlo con un pago real:** anotar un
      pago con "Pagué con Yape", esperar el correo, tocar "Revisar el correo ahora" y ver que
      queda un solo gasto con la categoría que se le puso.
- [ ] P3 · Pedir el nombre completo en la bienvenida.
- [ ] P6 · Guía paso a paso y número de versión al día (el README ya se actualizó el 16 nov).
- [x] P4 · No volver a bajar correos ya vistos (19 dic 2026, UPCH-10). Falta verlo con una cuenta real.
- [ ] Mejora: mostrar el texto de la licencia de Nunito en "Acerca de" (Flutter tiene una
      pantalla de licencias lista).

## Fase 4 (gastos fijos, presupuestos y metas): hecha y probada por Ismael

- [x] Ismael probó el ícono nuevo y las tres pantallas: "todo funciona excelente" (16 nov).
- [x] Decidido por Ismael (16 nov): "Disponible por día" descuenta los gastos fijos que
      faltan pagar este mes. Hecho.
- [x] Ismael probó el "Disponible por día" nuevo: "todo excelente" (16 nov).
- [x] Decidido por Ismael (16 nov): **sin recordatorios con la app cerrada.** No se agrega el
      paquete de notificaciones ni el permiso. Los avisos de gastos fijos se ven al abrir la app.
      *Cambiado el 20 dic: el equipo aceptó `POST_NOTIFICATIONS` para la pregunta "¿En qué fue?"
      (tarea 22). Sin paquete nuevo: se usa lo que trae Android.*
- [ ] Mejora posible: que "Ya lo pagué" reconozca un pago que la app ya anotó sola, para no
      contarlo dos veces.
- [ ] Mejora posible: que la app proponga gastos fijos mirando los pagos que se repiten.
- [ ] Mejora posible: incluir gastos fijos, presupuestos y metas en el Excel.

## Fase 3 (correos): conectada al Gmail real; falta verla anotar un correo nuevo

- [x] Ismael conectó su Gmail (16 nov 2026). Comprobado por USB: la app entra, busca y el
      lector entiende el correo real de Yape.
- [ ] **Probar de principio a fin:** hacer un pago con Yape, esperar el correo, abrir la app
      y tocar Ajustes > Correo > "Revisar el correo ahora". Debe aparecer el gasto "por
      revisar".
- [ ] Lo mismo con una transferencia del Banco de la Nación: debe quedar UN movimiento (el
      SMS y el correo juntos), con el nombre del beneficiario.
- [x] 3A · Lectores de los dos correos.
- [x] 3B · Reglas: juntar el correo con el SMS y la notificación de la misma operación.
- [x] 3C · Conexión con Gmail por contraseña de aplicación (decidido por Ismael; no usa
      Outlook).
- [x] Revisar el correo también con la app cerrada (UPCH-29, 20 dic): al llegar un correo, un Yape o
      un SMS del banco, al desbloquear y cada 30 minutos. Visto en un HONOR después de reiniciar.
- [ ] Medir batería durante un día con la revisión encendida (UPCH-29). Los datos por revisión ya
      se midieron (ver `CAMBIOS.md`, 23 dic). Desde el 23 dic mira cada minuto con la pantalla
      encendida: es lo que más puede gastar.
- [ ] En HONOR, al reinstalar la app Android no volvió a conectar el servicio de avisos (ni quitando
      y dando el permiso); volvió al reiniciar. Ver si pasa también al actualizar desde la tienda.

## Para publicar en Play Store y que sea fácil para cualquiera (pedido de Ismael, 16 nov 2026)

Lo que ya está pensado para eso:

- [x] No se pide permiso de SMS (Google casi nunca lo aprueba).
- [x] Nada depende del celular de Ismael: la app de SMS se detecta en cada teléfono, y el
      nombre, los bancos y la moneda se eligen en la bienvenida.
- [x] La bienvenida lleva a activar el registro automático con un botón.

(Las reglas de Google cambian: antes de publicar hay que revisar las vigentes en ese momento.)

Los dos obstáculos reales, por resolver antes de publicar:

- [ ] **Permiso de notificaciones.** Google lo permite, pero pide declarar para qué se usa y
      mostrarle a la persona una explicación clara antes de pedirlo (la pantalla "Registro
      automático" ya cumple esa función). Hay que llenar esa declaración al subir la app, y
      Google puede rechazarla o pedir cambios.
- [ ] **Correo.** La "contraseña de aplicación" funciona, pero es difícil para la mayoría.
      Para que sea fácil haría falta el botón "Iniciar sesión con Google", y para leer
      correos Google exige verificar la app y una revisión de seguridad anual hecha por una
      empresa externa, que es de pago. Opciones: (a) publicar con el correo como función
      "avanzada" tal como está; (b) publicar sin correo; (c) hacer el trámite con Google. El
      código ya separa "cómo llega el correo" de "cómo se lee", así que cambiar de método no
      obliga a rehacer los lectores ni las reglas.

Otras cosas que faltan para publicar:

- [x] Ícono propio de la app (16 nov 2026). Para la ficha de Play Store conviene conseguir
      la imagen original en mayor tamaño (1024 píxeles o más); la copia actual sale de una
      imagen de unos 680.
- [ ] Versión final ("release") firmada con una llave propia, y guardar esa llave en un
      lugar seguro (si se pierde, no se puede actualizar la app en Play Store).
- [ ] Política de privacidad publicada en una página web (Google la exige para apps que
      leen notificaciones o correos).
- [ ] Cuenta de desarrollador de Google Play (pago único) y las pruebas cerradas que Google
      exige a las cuentas nuevas antes de publicar.
- [ ] Probar en otros celulares (otra marca, otra app de SMS, Android más antiguo).
- [ ] Más bancos y billeteras: cada uno necesita mensajes reales de ejemplo para escribir su
      lector.

## Plan de la Fase 2 (aprobado por Ismael el 15 nov 2026)

- [x] **2A · Marcas "por revisar" y "entre mis cuentas"** (confirmada el 15 nov 2026).
- [x] **2B · Los cuatro lectores:** Yape al recibir (formatos A y B), Banco de la Nación
      transferencia recibida y transferencia enviada. Con pantalla para pegar un mensaje y
      ver qué entendió (confirmada el 15 nov 2026). Más adelante se agregarán más variantes.
- [x] **2C · Las reglas** (confirmada el 15 nov 2026):
  - Mis propias cuentas: Ismael escribe su nombre completo en Ajustes; si el aviso viene de
    alguien con su nombre, queda "entre mis cuentas".
  - Transferencia enviada (el SMS no dice a quién): se registra como gasto "por revisar". Si
    en un par de minutos llega un aviso de Yape con su nombre y el mismo monto, se juntan en
    un solo movimiento "entre mis cuentas".
  - Duplicados: el mismo aviso dos veces se registra una vez. Si hay duda de si son dos
    operaciones distintas, se registran las dos "por revisar".
  - No reconocidos: no se registran; van a una lista "Mensajes que no entendí" con aviso en
    Inicio.
- [ ] **2D · Leer notificaciones** (hecha; falta confirmarla en el celular): solo las de Yape y las del 20705 en la
      app "Mensajes". **Sin permiso de SMS** (Ismael quiere poder publicar en Play Store).
- [ ] **2E · Que no falle** (hecha; falta confirmarla en el celular): app cerrada, reinicio
      del celular, ahorro de batería de Samsung.
- [ ] **2F · Ajustes y registro rápido** (hecha; falta confirmarla en el celular): encender
      o apagar por banco, botón "Pagué con Yape" y quitar lo temporal.

Pendiente dentro de la Fase 2, sin fecha:

- [ ] Pagos hechos con Yape: Yape no manda notificación al pagar, solo un correo que no
      genera notificación. Por ahora se anotan a mano. Buscar otra forma.
- [ ] Correo del Banco de la Nación: sí genera notificación de Gmail. Falta una captura de
      cómo se ve esa notificación en el celular.
- [ ] Falta un ejemplo real de un monto de S/ 1,000 o más (para saber si lo escriben con
      coma). Hasta entonces, esos mensajes no se reconocen.
- [ ] Faltan ejemplos reales de: retiro, compra con tarjeta, Cuenta DNI y otros ingresos al
      Banco de la Nación que no sean transferencia. No inventar esos formatos.

## Antes de empezar la Fase 2 (hecho)

- [x] Conectar la carpeta con GitHub y abrirla en Visual Studio Code con Claude Code.
- [x] Proponer el plan de la Fase 2 en partes.
- [x] Ismael entregó sus mensajes reales de Yape y Banco de la Nación (15 nov 2026).

## Avisos que no se registraron o se registraron mal (escribe aquí, Ismael)

Si un Yape o un SMS del banco no se anota solo, se anota mal o cae en "Mensajes que no
entendí", déjalo aquí (botón del lápiz en GitHub) o crea un "Issue" con la plantilla
"Un aviso no se registró". Claude lo revisa al empezar cada sesión y lo corrige.

Qué poner: el texto del aviso tal como llegó (cópialo desde Ajustes > Mensajes que no
entendí), cuándo llegó y qué hizo la app. **Antes de pegarlo, cambia por XXXX los números de
cuenta, DNI y celular.**

- 

## Ideas y cosas que faltan (escribe aquí, Ismael)

- 

## Para que otras personas puedan instalarla (pedido de Ismael, 14 nov 2026)

(La lista completa y actualizada está más arriba, en "Para publicar en Play Store y que sea
fácil para cualquiera". Esta sección queda como historial.)

Se tiene en cuenta desde ahora; se prepara cuando la app esté lista para compartir.

- [x] Nada en el código depende de Ismael: el nombre, los bancos y la moneda se eligen en
      la bienvenida, y cada celular crea su propia clave de cifrado.
- [ ] Ícono propio de la app (ahora usa el de Flutter).
- [ ] Versión final ("release") firmada con una llave propia. Hoy se instala la versión de
      prueba, más lenta y firmada con una llave de desarrollo.
- [ ] Decidir cómo se reparte: archivo APK directo (simple) o Google Play (cuenta de
      desarrollador de pago y revisión de Google).
- [ ] Ojo para la Fase 2: Google Play restringe mucho las apps que leen SMS. Repartirla
      por APK directo no tiene ese problema; por Google Play habría que revisarlo antes.
- [x] Forma de recuperar el PIN olvidado (parte 1B-2).

## Requisitos de la Fase 2 (acordados el 15 nov 2026)

- [ ] Los lectores de mensajes se escriben solo con mensajes reales de Ismael.
- [ ] Lo que se registre solo debe poder editarse después (para poner la categoría) y debe
      entrar en los totales y en "Disponible por día".
- [ ] Ismael quiere que esta fase quede muy bien: es la más importante para él.

## Pedidos de Ismael por ubicar en el plan

- [x] Apartar una parte del mes (hecho y confirmado).
- [ ] Soles y dólares a la vez: por ahora la app maneja una sola moneda. Ismael pidió
      dejarlo así y revisarlo más adelante.
- [ ] Ismael quiere poder modificar el código él mismo más adelante, con Visual Studio Code.
      Cuando empiece a hacerlo seguido, convertir la carpeta del Escritorio en una copia
      conectada a GitHub para que sus cambios y los de Claude no se pisen.

## Por decidir

- [x] "Ingreso mensual" y "día de pago" de la bienvenida: se dejan guardados sin usar en
      los cálculos; servirán para Presupuestos y Consejos (Fases 4 y 5).

- [ ] Unión con otro proyecto (sobre todo la interfaz): qué proyecto es, dónde está
      su código y qué partes se quieren combinar.

## Fases siguientes

- [x] **Fase 0:** diseño y pantallas con datos de ejemplo (confirmada el 14 nov 2026).
- [ ] **Fase 1**, en partes:
  - [x] 1A · Base de datos cifrada (confirmada el 14 nov 2026).
  - [x] 1B · Ajustes guardados, bienvenida solo la primera vez y PIN (confirmada el 15 nov 2026).
  - [x] 1B-2 · Huella y "olvidé mi PIN" con el bloqueo del celular (confirmada el 15 nov 2026).
  - [x] 1C · Categorías: crear, editar y eliminar desde Ajustes (confirmada el 15 nov 2026).
  - [x] 1D · Gráficos y totales con datos reales; moneda elegida en toda la app
        (confirmada el 15 nov 2026).
  - [x] Guardar una parte cada mes (confirmada el 15 nov 2026).
  - [x] 1E · Exportar a Excel de verdad (confirmada el 15 nov 2026).
  - [ ] 1F · Foto del comprobante. Pendiente: Ismael pidió pasar antes a la Fase 2.
- [ ] **Fase 2:** notificaciones y SMS con parsers del Banco de la Nación y Cuenta DNI
      (solo con mensajes reales que pegue Ismael).
- [ ] **Fase 3:** correo Gmail y Outlook.
- [ ] **Fase 4:** gastos fijos, presupuestos y metas (hecha el 16 nov 2026; falta confirmarla
      en el celular).
- [ ] **Fase 5:** consejos, notificación de pregunta de categoría y pulido visual.
- [ ] **Fase 6:** extras opcionales.
