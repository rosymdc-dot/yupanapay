# Tarea 10 · Registrar con la app cerrada (UPCH-26)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-26.md`. Soy Rosa y voy a hacer la
> tarea 10. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Hoy los avisos esperan en una cola hasta que abres la app. Para preguntar en el momento, la app debe trabajar unos segundos sin abrirse. **Patrick espera esta tarea para terminar la 22.**

## Qué vas a aprender
**Trabajo en segundo plano.** Es un vigilante nocturno: enciende una luz, anota quién tocó la puerta y la apaga. **Turnos:** si la tienda abre mientras anota, no pueden escribir los dos en el mismo cuaderno.

## Archivos
- **Nuevos:** `lib/datos/recolector.dart`, `lib/segundo_plano.dart`, `android/.../MotorSinPantalla.kt`, `test/recolector_test.dart`.
- **Cambian:** `lib/ui/estado/proveedores.dart` (`AccionesAvisos`), `ServicioNotificaciones.kt`, `ActividadPrincipal.kt`.
- **No tocar:** `registrador_avisos.dart` (reglas de Patrick) ni las tablas.

## Pasos (súbelos en dos partes)
**Parte A, sin cambiar nada visible**
1. Mover a `recolector.dart` la lógica de `recogerAvisosDelCelular` y `recogerCorreos`. Recibe por parámetro el registrador, el puente, el cliente de correo y los ajustes; no conoce pantallas ni Riverpod.
2. `AccionesAvisos` solo la llama y refresca las pantallas. Todas las pruebas deben pasar igual. Subir.

**Parte B, la app cerrada**

3. En `segundo_plano.dart`, una función con `@pragma('vm:entry-point')` que abre la base, recoge los avisos, cierra la base y avisa que terminó.
4. En Kotlin, un `FlutterEngine` que ejecuta esa función. Necesita el mismo canal `pe.yupanapay/avisos` con `leerAvisos` y `quitarAvisos`: sacar esos dos casos de `ActividadPrincipal.kt` a una función compartida.
5. `ServicioNotificaciones.kt`: con la app abierta, todo sigue igual (`alLlegarAviso`). Con la app cerrada, enciende el motor.
6. Un solo turno a la vez, con un máximo de 30 segundos. Si la app se abre mientras el motor trabaja, espera a que termine.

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
La parte A, con pruebas automáticas. La B necesita un celular y un aviso real. Si no puedes probarla, súbela con la nota "No probado en el celular" y Patrick la prueba.

## Depende de
La 8.
