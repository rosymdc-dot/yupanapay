# YupanaPay

App Android de finanzas personales para Perú. Anota tus ingresos y gastos, y registra sola
los que llegan por avisos de Yape y del Banco de la Nación. Todo se guarda **solo en tu
celular, cifrado**: no hay servidor ni cuentas de usuario.

**Estado (noviembre de 2026):** versión 0.9.0, en prueba con familiares y amigos. Se reparte
como instalador (APK); todavía no está publicada en ninguna tienda. Si te pasaron el
instalador, sigue [docs/GUIA_INSTALACION.md](docs/GUIA_INSTALACION.md).

## Qué hace hoy

- Anotar gastos e ingresos a mano, con categorías que puedes editar.
- Registrar solos los avisos de Yape y los SMS del Banco de la Nación (leyendo las
  notificaciones; sin permiso de SMS). Quedan "por revisar" para ponerles categoría.
- Leer los correos de Yape y del Banco de la Nación desde Gmail (opcional, solo lectura).
- "Disponible por día": cuánto puedes gastar hoy según lo que te queda del mes.
- Gastos fijos, presupuestos por categoría y metas de ahorro.
- Estadísticas con gráficos y exportación a Excel.
- PIN de 6 números, huella y base de datos cifrada.

## Privacidad y seguridad

Lee [docs/SEGURIDAD.md](docs/SEGURIDAD.md): explica qué protege la app, qué no, y cómo
avisar de una falla.

## Con qué está hecha

| Lenguaje | Dónde | Para qué |
|---|---|---|
| Dart (Flutter) | `lib/`, `test/` | Toda la app y sus pruebas |
| Kotlin | `android/app/src/main/kotlin/` | Escuchar notificaciones en Android |
| YAML, XML, Gradle | `pubspec.yaml`, `android/` | Configuración |

Base de datos SQLite con Drift, cifrada con SQLite3MultipleCiphers. Estado con Riverpod,
navegación con go_router, gráficos con fl_chart.

## Cómo instalarla para probar (desde el código)

Esto es para quien quiera armar la app desde el código. Necesitas Flutter 3.50 (Dart 3.14) y un celular Android con la depuración por USB activada.

```
git clone <dirección del repositorio>
cd YupanaPay
flutter pub get
flutter run
```

Si Flutter dice "not authorized", acepta "Permitir depuración por USB" en el celular.
`GUIA_PASO_A_PASO.md` explica desde cero cómo instalar los programas (está escrita para la
primera fase; algunos pasos pueden haber cambiado).

## Cómo probarla

```
flutter analyze   # revisa el código: debe dar 0 errores y 0 advertencias
flutter test      # corre las pruebas automáticas: deben pasar todas
```

Las pruebas automáticas no reemplazan la prueba en un celular: el registro de avisos, la
huella y el correo solo se comprueban de verdad con el teléfono en la mano.

Si cambias `lib/datos/base_de_datos/base_de_datos.dart`, vuelve a generar el código con
`dart run build_runner build` y sube también el `base_de_datos.g.dart`.

## Dónde está cada cosa

- `lib/ui/pantallas/`: una pantalla por archivo.
- `lib/ui/componentes/`: piezas reutilizables.
- `lib/ui/estado/`: estado de la app (Riverpod) y ajustes guardados.
- `lib/dominio/`: modelos, cálculos, lectores de mensajes y seguridad del PIN.
- `lib/datos/`: base de datos, repositorios, correo, Excel.
- `android/app/src/main/kotlin/`: la parte nativa que escucha notificaciones.
- `test/`: pruebas.

Documentos:

- [docs/ARCHIVOS.md](docs/ARCHIVOS.md): qué hace cada archivo.
- [docs/CAMBIOS.md](docs/CAMBIOS.md): todo lo que se ha cambiado, de lo más nuevo a lo más viejo.
- [docs/PENDIENTES.md](docs/PENDIENTES.md): qué falta.
- [docs/PLAN_MAESTRO.md](docs/PLAN_MAESTRO.md): el plan general.
- [docs/SEGURIDAD.md](docs/SEGURIDAD.md): seguridad y privacidad.
- [docs/GUIA_INSTALACION.md](docs/GUIA_INSTALACION.md): cómo instalar el APK de prueba.
- [docs/ESTRATEGIA_DE_CRECIMIENTO.md](docs/ESTRATEGIA_DE_CRECIMIENTO.md): cómo se piensa publicar y crecer.

## Reglas para colaborar

- Nombres, comentarios y textos en **español**. Cada archivo de código empieza con
  `// Qué hace:` y `// Lenguaje:`.
- Los lectores de mensajes bancarios se escriben **solo con mensajes reales**, y los
  ejemplos de las pruebas llevan nombres inventados y `XXXX` en lugar de cuentas, DNI y
  celulares. Nunca subas un mensaje con datos reales.
- Nunca subas llaves de firma, contraseñas ni archivos `.env`.
- Cada cambio se anota en `docs/CAMBIOS.md` y `docs/PENDIENTES.md`.

## Avisar de un problema

- Un aviso que no se registró o se registró mal: usa la plantilla de "Issues" del
  repositorio, **sin pegar** números de cuenta, DNI ni celular.
- Una falla de seguridad: no la publiques; sigue los pasos de
  [docs/SEGURIDAD.md](docs/SEGURIDAD.md).

## Licencia

Todavía no se ha elegido una licencia. Mientras no la haya, el código es de su autor y no
se puede copiar ni reutilizar sin su permiso.
