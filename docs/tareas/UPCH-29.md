# Tarea 11 · Revisar el correo en segundo plano (UPCH-29)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-29.md`. Soy Rosa y voy a hacer la
> tarea 11. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Cuando pagas con Yape no llega notificación, solo un correo. Si se revisa únicamente al abrir la app, la pregunta nunca llega a tiempo.

## Qué vas a aprender
**Dejar que Android elija el momento.** Se le pide "cuando puedas, con internet". Así junta tareas y cuida la batería, como hacer todos los mandados en una sola salida.

## Archivos
- **Nuevo:** `android/.../TareaDeCorreo.kt`.
- **Cambian:** `lib/datos/recolector.dart`, `lib/segundo_plano.dart`, `MotorSinPantalla.kt` (tarea 10), `android/app/build.gradle.kts` (WorkManager), `correo_pantalla.dart` (interruptor).

## Pasos
1. Pedir permiso al equipo para agregar `androidx.work:work-runtime-ktx`: es una descarga nueva.
2. Una tarea periódica de 15 minutos, el mínimo de Android, solo con internet. Puede tardar más.
3. La tarea enciende el motor de la tarea 10 y llama a la lectura de correo del recolector.
4. Se programa al conectar el correo y se cancela al desconectarlo.
5. Un interruptor en Correo para apagarla.

## Errores fáciles de cometer
- Con `correoClaveRechazada` encendido **no se insiste**: Gmail puede bloquear la cuenta. Avisar una sola vez.
- No crear otro motor: usar el de la tarea 10, con su turno y su límite de tiempo.

## Está lista cuando
- [ ] Un pago con Yape aparece sin abrir la app.
- [ ] Sin internet no gasta batería reintentando.
- [ ] Desconectar el correo detiene la tarea.

## Cómo se prueba
En el celular, durante un día de uso normal, mirando la batería.

## Depende de
La 10.
