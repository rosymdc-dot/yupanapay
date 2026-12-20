# Seguridad de YupanaPay

Este documento explica, en simple, qué protege la app, qué no protege y cómo avisar si
encuentras una falla. Se actualiza cada vez que cambia algo de seguridad.

Última revisión: 16 de noviembre de 2026.

## La idea en una línea

YupanaPay no tiene servidor ni cuentas de usuario. Tus movimientos viven solo en tu celular,
cifrados. La app usa internet para una sola cosa, y solo si tú la activas: leer los correos
de Yape y del Banco de la Nación.

## Qué protege la app y cómo

| Qué | Cómo |
|---|---|
| **Tus movimientos** | La base de datos está cifrada (SQLite3MultipleCiphers). La llave se crea al azar en tu celular y se guarda en el almacén seguro de Android. Si la app no trae el motor de cifrado, se niega a abrir en vez de guardar sin cifrar. |
| **El PIN** | Tiene 6 números. Nunca se guarda: se guarda una "huella matemática" (PBKDF2-HMAC-SHA256 con sal, 30 000 vueltas) que no se puede revertir. |
| **Intentos de adivinar el PIN** | Cada 5 fallos seguidos hay que esperar: 30 segundos, luego 2 minutos, 10 minutos, 30 minutos y desde ahí 1 hora. La cuenta queda guardada: cerrar y abrir la app no la reinicia. |
| **PIN olvidado** | Se puede quitar solo confirmando con el bloqueo del propio celular (huella, patrón o clave). Los movimientos no se borran. |
| **La contraseña del correo** | Es una "contraseña de aplicación" de Gmail. Se guarda en el almacén seguro de Android, nunca en la base de datos ni en un archivo. Al desconectar el correo se borra. |
| **El acceso al correo** | Conexión siempre cifrada (puerto 993) y sin aceptar certificados inválidos. El buzón se abre en modo solo lectura: la app no puede borrar, mover ni marcar correos. Solo busca correos de los remitentes de Yape y del Banco de la Nación. |
| **Correos raros o enormes** | Un correo de más de 500 KB ni se descarga, y el texto que se analiza se recorta a 20 000 letras. |
| **Las notificaciones** | La app solo guarda las de Yape y las del número 20705. Las demás se descartan sin guardarse. |
| **Avisos en espera** | Mientras la app está cerrada, los avisos esperan en una lista cifrada con una llave del almacén de Android. Se borran apenas la app los registra. |
| **Conexiones** | Android tiene prohibido que la app haga conexiones sin cifrar. La letra (Nunito) va dentro de la app: no se descarga. |
| **Copias automáticas** | Las copias de seguridad de Android están apagadas para la app: tus datos no se van a la nube de nadie. |
| **Registros técnicos** | Cuando algo falla, la app anota qué falló y la clase de error, nunca el contenido de un aviso, un correo, un monto o un nombre. |
| **Capturas de pantalla** | Opción en Ajustes > PIN y huella: "Ocultar la app en capturas". Viene apagada; al encenderla nadie puede capturar la app y no se ve en la lista de apps abiertas. |
| **Excel** | Los textos se guardan como texto: algo que empiece con `=`, `+`, `-` o `@` no se convierte en fórmula. |
| **Lo que se escribe** | Los montos, descripciones y nombres tienen un largo máximo. Las consultas a la base nunca se arman pegando texto. |

## Qué NO protege

- **Un celular desbloqueado en otras manos, si la app no tiene PIN.** Sin PIN, cualquiera
  que abra la app ve todo. Ponle PIN.
- **El archivo de Excel exportado.** Sale sin cifrar: quien lo tenga puede abrirlo. La app
  lo avisa antes de exportar.
- **Un celular "rooteado" o con un programa malicioso con permisos especiales.** Si alguien
  controla el sistema del celular, puede llegar a las llaves.
- **Alguien que mira la pantalla** mientras usas la app (salvo que actives ocultar capturas,
  que solo evita capturas y la vista de apps recientes).
- **Mover el reloj del celular** puede acortar la espera tras fallar el PIN. Por eso el PIN
  tiene 6 números y la base está cifrada con una llave aparte.
- **Un PIN de 6 números no resiste a alguien que ya copió los archivos de la app y la llave
  del celular.** El PIN es una puerta para personas, no la protección principal: esa es el
  cifrado con la llave del almacén de Android.
- **Perder el celular o desinstalar la app borra los datos.** No hay copia en la nube.
  (Está pendiente una copia de seguridad manual protegida con contraseña.)
- **Los correos mismos.** Siguen en tu cuenta de Gmail, protegidos por Google y por tu
  contraseña de Google, no por YupanaPay.

## Consejos de seguridad web que hoy no aplican

Estos consejos son para apps con servidor. YupanaPay no tiene servidor ni cuentas, así que
hoy no aplican. **Si algún día se agrega un servidor, todos pasan a ser obligatorios.**

| Consejo | Qué es, en una línea | Por qué hoy no aplica |
|---|---|---|
| Clave pública de base de datos | No exponer en la app una clave que dé acceso a una base en la nube. | No hay base en la nube; la base está en el celular. |
| RLS (seguridad por filas) | Que cada usuario solo pueda leer sus propias filas en una base compartida. | No hay base compartida: cada celular tiene la suya. |
| Autenticación en servidor | Comprobar en el servidor quién es cada persona, no en la app. | No hay cuentas ni servidor; el PIN es local. |
| Restringir registros | Limitar quién puede crear cuentas. | No existen cuentas. |
| Manipulación de campos | Que nadie cambie desde su app datos que solo el servidor debe decidir (precio, rol). | No hay un servidor que decida nada; los datos son solo tuyos. |
| Cookies de sesión | Proteger la "pulsera" que mantiene una sesión abierta en una web. | No hay sesiones web. |
| Protección contra bots | Evitar que programas automáticos abusen de un formulario público. | No hay formularios públicos en internet. |
| Límites de API | Limitar cuántas veces por minuto se puede llamar a un servicio. | La app no ofrece ningún servicio en internet. |
| Encabezados de seguridad | Instrucciones que una web le da al navegador para protegerse. | No hay página web de la app. |

## Qué permisos pide y para qué

- **Internet:** solo para leer el correo, si lo conectas.
- **Acceso a notificaciones:** para registrar solos los avisos de Yape y del 20705. Lo
  activas tú en los ajustes del celular y lo puedes quitar cuando quieras.
- **Huella:** para entrar sin escribir el PIN, si lo eliges.
- **SMS que llegan (solo en una variante aparte):** la app normal no lleva este permiso. La
  variante lo trae apagado; si lo activas, recibe el SMS en el momento en que llega y descarta
  sin leer todo lo que no venga del 20705. No puede ver los SMS que ya tienes guardados.
- La app **no** pide permiso para leer tus SMS guardados, contactos, ubicación, cámara ni archivos.

## Cómo avisar de una falla de seguridad

1. **No la publiques** en un "Issue" abierto ni en redes: primero hay que corregirla.
2. En la página del proyecto en GitHub, entra a **Security > Report a vulnerability**
   (reporte privado). Si esa opción no aparece, escríbele en privado al dueño del
   repositorio (`ismaelherrera2026`).
3. Cuenta qué encontraste, en qué versión y cómo repetirlo. **No pegues** datos reales:
   ni avisos, ni correos, ni números de cuenta, DNI o celular.
4. Recibirás respuesta en cuanto se pueda. Cuando esté corregida, se anota en
   `docs/CAMBIOS.md`.

## Para quien modifique el código

- Nunca subas a GitHub llaves de firma (`*.jks`, `key.properties`), contraseñas ni `.env`.
- Nunca escribas en registros (`debugPrint`, `Log`) el contenido de avisos, correos, montos
  o nombres. Usa `registrarFalla` (`lib/core/utilidades/registro.dart`).
- Los ejemplos de mensajes bancarios en las pruebas llevan nombres inventados y `XXXX` en
  lugar de cuentas, DNI y celulares.
- La futura importación de copias y la foto del comprobante deben limitar el tipo y el
  tamaño de archivo que aceptan.
