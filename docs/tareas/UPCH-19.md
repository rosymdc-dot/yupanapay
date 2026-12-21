# Tarea 8 · Catálogo único de bancos y billeteras (UPCH-19)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-19.md`. Soy Ismael y voy a hacer la
> tarea 8. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Hoy "Yape" y "Banco de la Nación" están escritos a mano en 6 archivos. Con esta tarea, agregar un banco será agregar una fila. **Es la primera: la 9, la 10 y la 12 la necesitan.**

## Qué vas a aprender
**Una sola fuente de verdad.** Es tener los contactos en una agenda y no en papelitos: si cambia un número, lo corriges una vez.

## Archivos
- **Nuevos:** `lib/dominio/fuentes.dart`, `android/.../Fuentes.kt`, `test/fuentes_test.dart`.
- **Cambian:** `lib/dominio/lectores_mensajes.dart` (`FuenteAviso`), `lib/datos/cliente_correo.dart` (`remitentesDeCorreo`), `lib/ui/estado/proveedores.dart` (`leerYape`, `leerBancoNacion`, `cambiarLeerFuente`), `lib/ui/pantallas/permisos_pantalla.dart`, `ServicioNotificaciones.kt`.
- **No tocar:** la base de datos ni los archivos de SMS (tarea 13, Patrick).

## Pasos
1. Agregar a `FuenteAviso`: `bcp`, `bbva` y `lemon`. No cambies los nombres `yape` ni `bancoNacion`: están guardados en la base.
2. En `fuentes.dart`, por cada fuente: nombre, aplicaciones de Android, remitentes de correo, números de SMS, método de pago y si nace encendida.
3. Datos comprobados en un celular real:
   - Yape `com.bcp.innovacxion.yapeapp`, correo `notificaciones@yape.pe`.
   - Banco de la Nación `pe.com.bn.app.bancodelanacion`, SMS `20705`, correo `bancamovil_bn@bn.com.pe`.
   - BCP `com.bcp.bank.bcp`. BBVA `com.bbva.nxt_peru` (aquí llega Plin). Lemon `com.applemoncash`.
   - `com.lemon.lvoverseas` **no** es Lemon, es otra app. Interbank y Scotiabank quedan fuera hasta comprobar su nombre.
4. `remitentesDeCorreo` sale del catálogo. El método de BCP, BBVA y Lemon es `MetodoPago.otro`, y el nombre va en `banco`.
5. Reemplazar los dos interruptores por uno por fuente. Yape y Banco de la Nación respetan lo que la persona ya eligió; las nuevas nacen **apagadas**.
6. `Fuentes.kt` lleva la lista de aplicaciones. `ServicioNotificaciones.kt` descarta lo que no esté ahí **antes** de leer el texto.
7. La prueba lee `Fuentes.kt` como texto y compara con `fuentes.dart`.

## Errores fáciles de cometer
- Al encender una fuente hay que borrar `correoMarca`, como ya hace `cambiarLeerFuente`, o no se leen sus correos anteriores.
- BCP, BBVA y Lemon aún no tienen lector: sus avisos caen en "Mensajes que no entendí". Es lo esperado; Patrick hace la pregunta sobre ellos (tarea 23).

## Está lista cuando
- [ ] Agregar una fuente toca el catálogo, la lista de Kotlin y su lector.
- [ ] Quien ya usa la app conserva sus interruptores.
- [ ] Una app fuera de la lista se descarta sin leer su texto.
- [ ] Las pruebas que ya existían siguen pasando.

## Cómo se prueba
Pruebas automáticas, y en el celular ver los interruptores en Registro automático.

## Depende de
Nada. **Se puede empezar ya.**
