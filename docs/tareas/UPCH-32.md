# Tarea 14 · Compartir un voucher a la app (UPCH-32)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-32.md`. Soy Rosa y voy a hacer la
> tarea 14. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Ya tienes la captura del Yape. Tocar "Compartir" y elegir YupanaPay debería bastar.

## Qué vas a aprender
**Procesar en el propio celular.** Un voucher trae el nombre de otra persona: si la imagen nunca sale de tu teléfono, no hay nada que filtrar.

## Archivos
- **Nuevos:** `android/.../LectorDeVoucher.kt`, `test/voucher_test.dart`.
- **Cambian:** `AndroidManifest.xml`, `ActividadPrincipal.kt`, `android/app/build.gradle.kts`, `lib/ui/pantallas/agregar_movimiento_pantalla.dart`, `lib/ui/navegacion/rutas.dart`.
- **Reutilizar sin cambiar:** `leerMontoDeVoucher()` de `lib/dominio/extractor_monto.dart`.

## Pasos
1. Pedir permiso al equipo para agregar `com.google.mlkit:text-recognition`, el modelo que va dentro de la app. Es una descarga nueva y suma peso: medir el APK antes y después.
2. Aparecer en el menú Compartir para imágenes (`ACTION_SEND`, `image/*`), con un tope de 10 MB.
3. Leer el texto en el celular y pasarlo a Dart por un canal nuevo, `pe.yupanapay/voucher`.
4. Con `montoSeguro`, abrir "Agregar" con ese monto. Si es null, mostrar los `candidatos` para elegir.
5. Quitar del manifiesto los componentes de envío de datos de Google (`com.google.android.datatransport`) con `tools:node="remove"`.

## Errores fáciles de cometer
- En la app anterior el monto se leía y **se perdía** antes de llegar a la pantalla. Prueba el camino completo.
- Con PIN puesto, primero el bloqueo y después "Agregar".
- No guardar la imagen ni escribir su texto en el registro técnico.

## Está lista cuando
- [ ] Funciona en modo avión.
- [ ] El monto llega a la pantalla y nada se guarda sin confirmar.
- [ ] No queda copia de la imagen.

## Cómo se prueba
En el celular, con vouchers propios. Nunca subir un voucher real a GitHub.

## Depende de
Nada. **Se puede empezar ya.**
