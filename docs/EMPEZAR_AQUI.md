# Empezar aquí · instalar el proyecto en una computadora nueva

Guía para dejar YupanaPay funcionando desde cero, aunque no tengas nada instalado. Está
escrita en simple: no hace falta saber programar para seguirla.

Al terminar vas a tener: Git, Flutter, el código del proyecto y sus paquetes, y la app
corriendo en un celular Android.

Tiempo aproximado: entre 40 minutos y 2 horas, casi todo son descargas.

> **Importante:** los paquetes del proyecto (las piezas de código hechas por otros que la app
> usa) **no están en el repositorio** a propósito: son cientos de archivos y se bajan solos
> con un comando. Por eso, después de clonar, siempre hay que ejecutar `flutter pub get`.

---

## Lo que vas a instalar

| Programa | Para qué | Tamaño aproximado |
|---|---|---|
| Git | Bajar el código y guardar los cambios | 60 MB |
| Flutter 3.50 (trae Dart 3.14) | Construir y correr la app | 2 GB |
| Android Studio | El SDK de Android, el NDK y los controladores del celular | 3 a 6 GB |
| Visual Studio Code | Escribir el código (opcional pero recomendado) | 100 MB |

---

## Windows

### 1. Instalar Git

**Opción rápida.** Abre PowerShell (botón de inicio → escribe "PowerShell") y pega:

```powershell
winget install --id Git.Git -e --source winget
```

**Opción manual.** Descarga el instalador de <https://git-scm.com/download/win> y dale
"Siguiente" a todo; las opciones por defecto están bien.

**Cierra PowerShell y ábrelo de nuevo** (si no, no reconoce el comando). Comprueba:

```powershell
git --version
```

Debe responder algo como `git version 2.x`. Si dice que no reconoce el comando, reinicia la
computadora y vuelve a probar.

### 2. Configurar tu nombre en Git

Solo se hace una vez. Es lo que aparecerá firmando tus cambios:

```powershell
git config --global user.name "Tu Nombre"
git config --global user.email "tucorreo@ejemplo.com"
```

Usa el mismo correo de tu cuenta de GitHub, para que los cambios se te atribuyan.

### 3. Instalar Flutter

El proyecto usa **Flutter 3.50 estable (Dart 3.14)**. Con otra versión puede no compilar.

1. Descarga Flutter de <https://docs.flutter.dev/get-started/install/windows>.
2. Descomprime la carpeta en `C:\dev\flutter`.
   **No la pongas en "Archivos de programa"**: esa carpeta pide permisos de administrador y
   Flutter falla.
3. Agrega `C:\dev\flutter\bin` al PATH (la lista de carpetas donde Windows busca programas):
   - Botón de inicio → escribe "variables de entorno" → "Editar las variables de entorno de
     esta cuenta".
   - Selecciona `Path` → "Editar" → "Nuevo" → escribe `C:\dev\flutter\bin` → Aceptar.
4. Cierra y abre PowerShell. Comprueba:

```powershell
flutter --version
```

### 4. Instalar Android Studio

1. Descarga de <https://developer.android.com/studio> e instala con las opciones por defecto.
2. Ábrelo una vez y deja que termine de bajar el SDK.
3. Ve a **More Actions → SDK Manager → SDK Tools** y marca:
   - **Android SDK Command-line Tools**
   - **NDK (Side by side)**
   - **CMake**
4. Aplica y espera a que descargue.
5. Acepta las licencias desde PowerShell:

```powershell
flutter doctor --android-licenses
```

Responde `y` a todo.

### 5. Comprobar que no falta nada

```powershell
flutter doctor
```

Todo lo de Android debe salir con ✓. Si marca algo en rojo, el propio mensaje dice qué
falta. Lo de Visual Studio (C++) y Chrome no hace falta para este proyecto.

### 6. Bajar el proyecto e instalar sus paquetes

```powershell
cd $HOME\Desktop
git clone https://github.com/ismaelherrera2026/yupanapay.git
cd yupanapay
flutter pub get
```

`flutter pub get` es el paso que **instala los paquetes del proyecto**. Tarda unos minutos
la primera vez.

### 7. Comprobar que todo quedó bien

```powershell
flutter analyze
flutter test
```

- `flutter analyze` debe dar **0 errores y 0 advertencias** (los avisos en gris, de tipo
  `info`, son normales).
- `flutter test` debe pasar **todas** las pruebas.

Si ambos salen bien, el proyecto está correctamente instalado.

---

## macOS y Linux

Los mismos pasos, cambiando las instalaciones:

```bash
# macOS (con Homebrew)
brew install git
brew install --cask flutter android-studio

# Ubuntu / Debian
sudo apt update && sudo apt install git
# Flutter: descargar de docs.flutter.dev y agregar flutter/bin al PATH
```

Después:

```bash
git clone https://github.com/ismaelherrera2026/yupanapay.git
cd yupanapay
flutter pub get && flutter analyze && flutter test
```

En Linux hace falta además `sudo apt install clang cmake ninja-build libgtk-3-dev` si
quieres compilar para escritorio. Para Android solo no es necesario.

---

## Correr la app en un celular

1. En el celular: **Ajustes → Acerca del teléfono** y toca 7 veces "Número de compilación".
   Eso activa las opciones de desarrollador.
2. **Ajustes → Opciones de desarrollador → Depuración por USB**: actívala.
3. Conecta el celular por cable y acepta el aviso **"¿Permitir depuración por USB?"**.
4. Comprueba que lo ve:

```bash
flutter devices
```

5. Corre la app:

```bash
flutter run
```

La primera compilación tarda varios minutos. Las siguientes son rápidas, y mientras corre
puedes guardar un archivo y el cambio aparece al instante en el celular.

**Si dice `not authorized`:** el celular no tiene aceptada la depuración. Desconecta, vuelve
a conectar y acepta el aviso en la pantalla del teléfono.

**Si dice `DDS shut down` o `Lost connection to device`:** casi siempre es el cable que se
movió, no un error del código.

---

## Cambios en la base de datos

Si tocas `lib/datos/base_de_datos/base_de_datos.dart`, hay que volver a generar el código:

```bash
dart run build_runner build
```

Y subir también el archivo `base_de_datos.g.dart` que se genera. **Cualquier cambio en una
tabla necesita además su migración y su prueba**: ya hay personas con datos en la app y un
error ahí se los borra. Está explicado en [PLAN_MAESTRO.md](PLAN_MAESTRO.md), error E9.

---

## Problemas frecuentes

| Qué ves | Qué hacer |
|---|---|
| `git` o `flutter` no se reconocen como comando | Falta agregarlos al PATH, o no cerraste y abriste la terminal |
| `flutter pub get` falla | Revisa tu conexión; si sigue, borra la carpeta `.dart_tool` y repite |
| No compila para Android | `flutter clean` y luego `flutter pub get` |
| El celular no aparece en `flutter devices` | Otro cable o puerto; algunos cables son solo de carga |
| Play Protect bloquea el APK | Ver [GUIA_INSTALACION.md](GUIA_INSTALACION.md) |

Si algo falla y no está en esta tabla, la sección 6 de [PLAN_MAESTRO.md](PLAN_MAESTRO.md)
tiene quince casos más con su solución.

---

## Antes de subir cambios

1. `flutter analyze` sin errores ni advertencias.
2. `flutter test` con todas las pruebas pasando.
3. Probado en un celular de verdad, si tocaste Kotlin, permisos, correo o base de datos.
4. Anota lo que hiciste arriba de [CAMBIOS.md](CAMBIOS.md) y actualiza
   [PENDIENTES.md](PENDIENTES.md).
5. Commit con un mensaje en español que explique el cambio, y `git push`.

**Nunca subas:** llaves de firma (`.jks`, `key.properties`), contraseñas, archivos `.env`,
ni mensajes de banco con datos reales (números de cuenta, DNI o celular). Los ejemplos de
las pruebas llevan nombres inventados y `XXXX` en lugar de los números.
