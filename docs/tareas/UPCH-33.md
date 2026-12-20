# Tarea 17 · Widget del saldo y botón "+ Gasto" (UPCH-33)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-33.md`. Soy Rosa y voy a hacer la
> tarea 17. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Los Yapes chicos pueden no avisar por ningún canal. Un botón a un gesto de distancia es la forma realista de no perderlos.

## Qué vas a aprender
**No repetir la fórmula.** El widget vive en Kotlin y la cuenta en Dart. Dart deja lista una tabla con el saldo de cada día y el widget solo lee la fila de hoy.

## Archivos
- **Nuevos:** `lib/datos/puente_widget.dart`, `android/.../WidgetSaldo.kt`, `android/.../BotonGasto.kt`, sus archivos en `res/` y `test/puente_widget_test.dart`.
- **Cambian:** `AndroidManifest.xml`, `ActividadPrincipal.kt`, `ajustes_pantalla.dart`.
- **Reutilizar sin cambiar:** `resumirCiclo()` de `lib/dominio/ciclo.dart` y `resumenCicloProvider`.

## Pasos
1. En Dart, calcular el saldo de cada día hasta el depósito llamando a `resumirCiclo` con cada fecha en `ahora`.
2. Pasar a Kotlin solo fecha y monto, y guardarlos cifrados con `CifradoLocal.kt`.
3. Widget nativo simple (`AppWidgetProvider`): número grande, días que faltan y botón "+". Sin librerías nuevas.
4. Botón de ajustes rápidos (`TileService`) que abre "Agregar".
5. Actualizar al anotar un gasto y a medianoche.
6. Interruptor "Ocultar el monto en el widget".

## Errores fáciles de cometer
- **No escribir la fórmula en Kotlin.** Si cambia en Dart, quedarían dos respuestas distintas.
- El día es el de Lima, aunque el celular esté en otra zona.
- Con PIN, el botón "+" pasa primero por el bloqueo.

## Está lista cuando
- [ ] Un gasto nuevo se ve en 5 segundos o menos.
- [ ] A medianoche cambia solo.
- [ ] Sin ciclo, invita a configurarlo.

## Cómo se prueba
Prueba automática de la tabla de días, y en el celular con el widget puesto.

## Depende de
La 14, porque las dos tocan `ActividadPrincipal.kt`.
