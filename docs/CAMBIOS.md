# Registro de cambios

Cada modificación del proyecto, de la más reciente a la más antigua.
Claude agrega una entrada aquí cada vez que cambia algo. El detalle exacto
de cada cambio también queda en el historial de GitHub (pestaña "Commits").

## 2026-11-14 · Fase 1, parte 1B: ajustes guardados, bienvenida una sola vez y PIN

Estado: escrita y probada en el entorno de Claude. **Falta confirmarla en el celular.**

- **Parte 1A confirmada:** Ismael probó en su celular que los montos se guardan y se
  mantienen al cerrar la app.
- **Tu nombre y tus ajustes ya se guardan:** nombre, modo oscuro, moneda, ingreso mensual,
  día de pago, bancos y las ayudas "ⓘ" que ya leíste. Era lo que faltaba en la 1A.
- **La bienvenida aparece solo la primera vez.** Si la saltas, tampoco vuelve a salir; el
  nombre y el PIN se pueden poner después en Ajustes.
- **PIN real:** si creas un PIN (en la bienvenida o en Ajustes > PIN), la app lo pide al
  abrir y al volver después de 1 minuto fuera. Tiene su propio teclado de números. Tras 5
  intentos fallidos hay que esperar 30 segundos.
- **El PIN nunca se guarda:** se guarda solo su "huella matemática" (PBKDF2-HMAC-SHA256
  con sal al azar), dentro de la base de datos cifrada.
- **Pantalla nueva: Ajustes > PIN**, para crear, cambiar o quitar el PIN (pide el actual).
- **Si la base de datos no abre**, la app muestra una pantalla que lo explica en vez de
  quedarse en blanco.
- **Límite conocido:** si olvidas el PIN no hay forma de recuperarlo; habría que borrar los
  datos de la app. Se resolverá junto con la huella (parte 1B-2), usando el bloqueo del
  propio celular.
- **Todavía de muestra:** el interruptor "Usar mi huella" (aparece apagado) y los permisos.
- **Archivos nuevos:** `lib/dominio/seguridad.dart`, `lib/datos/repositorio_preferencias.dart`,
  `lib/ui/pantallas/bloqueo_pantalla.dart`, `lib/ui/pantallas/seguridad_pantalla.dart`,
  `test/ajustes_y_pin_test.dart`.
- **Archivos modificados:** `lib/main.dart` (lee los ajustes antes de abrir),
  `lib/app.dart`, `lib/ui/estado/proveedores.dart`, `lib/ui/navegacion/rutas.dart`,
  `lib/ui/pantallas/onboarding_pantalla.dart`, `lib/ui/pantallas/ajustes_pantalla.dart`,
  `pubspec.yaml` (paquete `crypto`), `test/pantallas_test.dart`.
- **Pruebas:** 44 pasan (antes 30). Las nuevas comprueban que los ajustes sobreviven al
  cerrar, que la bienvenida solo sale la primera vez, que el cálculo del PIN coincide con
  el estándar y que la pantalla de bloqueo solo abre con el PIN correcto.
- **Sin probar todavía:** todo esto en el celular real.

## 2026-11-14 · Fase 1, parte 1A: base de datos cifrada

Estado: **confirmada en el celular** por Ismael el 14 nov 2026.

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
