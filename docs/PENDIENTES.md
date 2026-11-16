# Pendientes

Lo que falta por hacer. Ismael puede escribir aquí directamente (botón del lápiz
en GitHub) o crear un "Issue"; Claude lo revisa al empezar cada sesión de trabajo.

Marca: `[ ]` pendiente · `[x]` hecho.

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

## Fase 3 (correos): en curso

- [ ] **3A · Lectores de los dos correos** (hecha; falta confirmarla en el celular): correo
      de Yape "¡Acabas de yapear!" y constancia del Banco de la Nación. Se prueban pegando el
      correo en Ajustes > Probar lector de mensajes.
- [ ] **POR DECIDIR (Ismael): cómo llega el correo a la app.** Opciones:
  1. Conectar Gmail con una "contraseña de aplicación" (IMAP). Automático y gratis. Pide
     activar la verificación en dos pasos de Google y crear esa contraseña. La app pasaría a
     usar internet (solo para leer el correo) y habría que descargar un paquete.
  2. Conectar Gmail con el botón "Iniciar sesión con Google". Es la forma que Google
     recomienda, pero hay que crear un proyecto en Google Cloud, y para repartir la app a
     mucha gente Google exige una revisión de seguridad de pago.
  3. Sin conexión: compartir o pegar el correo en la app. No pide permisos ni internet,
     pero no es automático.
  - Outlook: solo se puede con inicio de sesión de Microsoft (como la opción 2). Falta saber
    si Ismael usa Outlook.
- [ ] **3B · Reglas para correos:** unir el correo con el SMS o la notificación de la misma
      operación (por ejemplo, la constancia del banco con su SMS "Efectuaste…"), para que no
      se registre dos veces y el movimiento gane el nombre del beneficiario.
- [ ] **3C · Conexión con el correo**, según lo que se decida.
- [ ] Falta comprobar que el texto del correo llega igual cuando la app lo lee sola.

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
- [ ] **Fase 4:** gastos fijos, presupuestos y metas.
- [ ] **Fase 5:** consejos, notificación de pregunta de categoría y pulido visual.
- [ ] **Fase 6:** extras opcionales.
