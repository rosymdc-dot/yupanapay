# Registro de cambios

Cada modificación del proyecto, de la más reciente a la más antigua.
Claude agrega una entrada aquí cada vez que cambia algo. El detalle exacto
de cada cambio también queda en el historial de GitHub (pestaña "Commits").

## 2026-11-14 · Fase 1, parte 1A: base de datos cifrada

Estado: escrita y probada en el entorno de Claude. **Falta confirmarla en el celular.**

- **Fase 0 cerrada:** Ismael confirmó que las pantallas funcionan y que "Disponible por día"
  se lee completo.
- **Tus datos ya se guardan:** la app dejó de usar los 34 movimientos de ejemplo. Ahora lee
  y escribe en una base de datos dentro del celular, así que lo que anotes sigue ahí al
  cerrar y volver a abrir. La app empieza vacía, solo con las 11 categorías iniciales.
- **Cifrado:** el archivo de la base de datos está cifrado. La clave se crea al azar la
  primera vez y se guarda en el almacén seguro de Android (Keystore).
- **Cambio técnico respecto a lo planeado:** el plan decía "SQLCipher". El paquete que lo
  traía a Flutter (`sqlcipher_flutter_libs`) fue dado de baja en 2026, y la documentación
  de Drift ahora indica usar **SQLite3MultipleCiphers**. Cumple el mismo objetivo (archivo
  cifrado) y es el camino con soporte.
- **Copia de seguridad de Android desactivada** (`allowBackup="false"`): la clave no se
  puede restaurar en otro celular, así que una copia automática de Google sería ilegible.
  La forma de llevarse los datos será exportar a Excel (parte 1E).
- **Archivos nuevos:** `lib/datos/repositorio_drift.dart`, `lib/datos/catalogo_iconos.dart`,
  `lib/datos/categorias_iniciales.dart`, `lib/datos/base_de_datos/` (3 archivos),
  `test/repositorio_drift_test.dart`, `test/pantallas_test.dart`.
- **Archivos modificados:** `pubspec.yaml` (paquetes drift, path_provider, path,
  flutter_secure_storage; versión 0.2.0), `lib/ui/estado/proveedores.dart` (la app usa la
  base de datos real), `lib/core/tema/app_tema.dart` (opción para pruebas sin internet),
  textos de Ajustes, bienvenida y Excel que decían "versión de muestra".
- **Pruebas:** 30 pasan (antes 16). Las nuevas comprueban guardar, editar, borrar, que los
  datos sobreviven al cerrar, que el archivo no se puede leer sin la clave, y que Inicio,
  Historial, Estadísticas y Ajustes se dibujan con la base vacía y con datos.
- **Sin probar todavía:** la compilación para Android y el almacén seguro del celular.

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
