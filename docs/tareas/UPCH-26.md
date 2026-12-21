# Tarea 10 · Registrar con la app cerrada (UPCH-26)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-26.md`. Soy Rosa y voy a hacer la
> tarea 10. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Hoy los avisos esperan en una cola hasta que abres la app. Para preguntar en el momento, la app debe trabajar unos segundos sin abrirse. **Patrick espera esta tarea para terminar la 22.**

## Qué vas a aprender
**Trabajo en segundo plano.** Es un vigilante nocturno: enciende una luz, anota quién tocó la puerta y la apaga. **Turnos:** si la tienda abre mientras anota, no pueden escribir los dos en el mismo cuaderno.

## Lo que ya existe (lo hizo Patrick con la tarea 11, el 20 dic 2026)
- `android/.../MotorSinPantalla.kt`: `MotorSinPantalla.trabajar(contexto) { }` enciende Dart sin pantalla, anota
  los avisos en espera y los correos, y se apaga. Ya tiene el turno, el límite de 60 segundos y el
  "ceder la base" cuando se abre la app.
- `lib/segundo_plano.dart`: la función que corre sin pantalla (`revisarSinPantalla`).
- `ActividadPrincipal.canalAbierto`: no es null mientras la app está viva.
- `android/.../RevisionPorAviso.kt` (20 dic, noche): `ServicioNotificaciones.kt` y `ReceptorDeSms.kt` ya
  llaman a `RevisionPorAviso.pedir()` al llegar un Yape o un SMS con la app cerrada, y eso enciende el
  motor. **Pero solo si "Revisar con la app cerrada" del correo está encendido** (`encendida()`).

## Archivos
- **Cambia:** `RevisionPorAviso.kt` y quizá `segundo_plano.dart`.
- **No tocar:** `registrador_avisos.dart` (reglas de Patrick), las tablas, `ServicioNotificaciones.kt` (Ismael lo
  cambia en la 8) ni `MotorSinPantalla.kt` sin hablarlo.

## Pasos
1. Lee `RevisionPorAviso.kt` completo: ya junta pedidos y mantiene despierto el celular lo justo.
2. Haz que un aviso nuevo encienda el motor **aunque el correo no esté conectado**. Con el correo apagado,
   el motor solo debe anotar los avisos, sin conectarse a internet (en Dart, `revisarTodo` ya salta el
   correo si no hay cuenta: compruébalo).
3. El desbloqueo y la alarma de 3 minutos siguen solo con el correo encendido: son para el correo.
4. Prueba en el celular con la app cerrada y el correo desconectado: el Yape se anota una sola vez.

## Errores fáciles de cometer
- El segundo plano **nunca** crea la clave de la base. Si no la encuentra, se detiene y no toca nada (ver `conexion_cifrada.dart`).
- Un aviso se quita de la cola **después** de guardarse, nunca antes.
- Siempre cerrar la base y destruir el motor, también si hubo un error.
- El registro técnico no lleva montos, nombres ni textos: usar `registrarFalla`.

## Está lista cuando
- [ ] Con la app cerrada, el movimiento se anota una sola vez.
- [ ] Abrir la app en ese instante no duplica ni bloquea.
- [ ] Funciona tras reiniciar el celular.
- [ ] El motor se apaga al terminar.

## Cómo se prueba
Necesita un celular y un aviso real. Si no puedes probarla, súbela con la nota "No probado en el celular" y Patrick la prueba.

## Depende de
Nada. **Se puede empezar ya.** (Antes dependía de la 8; ya no.)
