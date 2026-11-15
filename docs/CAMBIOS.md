# Registro de cambios

Cada modificación del proyecto, de la más reciente a la más antigua.
Claude agrega una entrada aquí cada vez que cambia algo. El detalle exacto
de cada cambio también queda en el historial de GitHub (pestaña "Commits").

## 2026-11-14 · Proyecto subido a GitHub

- Se creó el repositorio privado `ismaelherrera2026/yupanapay` con todo el código.
- Se agregaron `docs/ARCHIVOS.md`, `docs/CAMBIOS.md` y `docs/PENDIENTES.md`.

## 2026-11-13 · Primera compilación en el celular (Fase 0)

- **Choque de nombres corregido:** la clase `Radio` (radios de las esquinas, en
  `lib/core/tema/app_medidas.dart`) se llamaba igual que una clase de Flutter y la app
  no compilaba. Se renombró a `Radios` en 15 archivos.
- **Nombre de la app:** `android:label` pasó de "yupanapay" a "YupanaPay" en
  `android/app/src/main/AndroidManifest.xml`.
- **Inicio:** la etiqueta "Puedes gastar por día" se cortaba con "...". Ahora dice
  "Disponible por día" y las etiquetas de las mini tarjetas se achican en vez de
  cortarse (`lib/ui/pantallas/inicio_pantalla.dart`). Falta confirmarlo en el celular.
- Se generó la carpeta `android/` con `flutter create`.
- Resultado: 0 errores en `flutter analyze`, 16 pruebas pasan, la app se instaló y
  abrió en el celular (Samsung SM S731B, Android 17).

## 2026-11-13 · Fase 0 escrita

- Diseño y pantallas con datos de ejemplo: 35 archivos Dart, `pubspec.yaml`,
  `README.md` y `GUIA_PASO_A_PASO.md`.
