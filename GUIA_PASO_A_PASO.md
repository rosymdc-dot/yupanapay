# YupanaPay · Guía paso a paso (Fase 0)

Esta guía está pensada para alguien que nunca ha programado. Sigue los pasos en orden.
Tu computadora (Windows de 64 bits, 16 GB de RAM y mucho espacio libre) es más que suficiente.

> **Qué vas a lograr:** ver YupanaPay funcionando en tu celular Android con datos de ejemplo
> y generar el archivo APK para instalarla.

**Tiempo aproximado:** 1 a 2 horas la primera vez (casi todo es esperar descargas).

---

## Antes de empezar: qué se va a descargar y por qué

Nada se descarga solo: tú decides cada descarga. Todas son gratuitas y de sus sitios oficiales.
Los tamaños son aproximados y pueden cambiar con cada versión.

| # | Programa | Para qué sirve | Tamaño aprox. | Sitio oficial |
|---|----------|----------------|---------------|---------------|
| 1 | **Git para Windows** | Flutter lo usa por dentro para bajar y actualizar sus piezas. Tú no lo usarás directamente. | 70 MB | git-scm.com |
| 2 | **Flutter SDK** | Es la "caja de herramientas" que convierte el código (Dart) en una app Android. | 1 GB (2 a 3 GB ya descomprimido) | docs.flutter.dev |
| 3 | **Android Studio** | Trae las piezas de Android (Android SDK) que Flutter necesita para fabricar el APK. | 1.3 GB + 4 a 6 GB de componentes | developer.android.com/studio |
| 4 | **Piezas del proyecto** (automático en el paso B y C) | Los paquetes que usa la app (gráficos, navegación, etc.) y Gradle, el "armador" de Android. | 0.5 a 1 GB | Se bajan solas al ejecutar los comandos |
| 5 | **Letra Nunito** (opcional) | Para que la app instalada use la letra Nunito sin internet. | 1 MB | fonts.google.com |

Ya tienes **VS Code**, que sirve para ver y editar el código. No necesitas instalar nada más.

---

## Parte A · Instalar los programas (una sola vez)

### A1. Git para Windows
1. Entra a **git-scm.com** y descarga la versión para Windows (64 bits).
2. Abre el instalador y pulsa **Next** en todas las pantallas (las opciones por defecto están bien).

**Cómo comprobar:** abre el menú Inicio, escribe `cmd`, abre "Símbolo del sistema" y escribe:
```
git --version
```
Debe responder algo como `git version 2.x`.

### A2. Flutter SDK
1. Entra a **docs.flutter.dev**, ve a "Get started" → "Install" → **Windows** → **Android**, y descarga el archivo ZIP de la versión **estable** (stable).
2. Crea la carpeta `C:\dev` y descomprime ahí el ZIP. Debe quedar `C:\dev\flutter`.
   - No lo pongas en "Archivos de programa" ni en carpetas con espacios o tildes.
3. Agrega Flutter al "Path" para que Windows lo encuentre:
   1. Menú Inicio → escribe **variables de entorno** → abre "Editar las variables de entorno de esta cuenta".
   2. En la lista de arriba, selecciona **Path** → **Editar** → **Nuevo**.
   3. Escribe `C:\dev\flutter\bin` → **Aceptar** en todas las ventanas.
4. Cierra todas las ventanas de "Símbolo del sistema" que tengas abiertas.

**Cómo comprobar:** abre un nuevo "Símbolo del sistema" y escribe:
```
flutter --version
```
Debe mostrar la versión de Flutter y de Dart. La primera vez tarda un poco.

### A3. Android Studio
1. Entra a **developer.android.com/studio** y descarga Android Studio.
2. Instálalo con las opciones por defecto. Al abrirlo por primera vez, elige instalación **Standard** y deja que descargue los componentes (es la descarga grande: ten paciencia).
3. En la pantalla de bienvenida: **More Actions** → **SDK Manager** → pestaña **SDK Tools** → marca **Android SDK Command-line Tools (latest)** → **Apply** → **OK**.

### A4. Aceptar las licencias de Android
En el "Símbolo del sistema" escribe:
```
flutter doctor --android-licenses
```
Te hará varias preguntas: responde `y` y Enter a cada una.

### A5. Comprobación final
```
flutter doctor
```
Debes ver un check verde `[√]` en **Flutter** y en **Android toolchain**.
- Si aparece una advertencia en **Visual Studio** o en **Chrome**, ignórala: no se necesitan para Android.
- Si algo sale con `[X]` en Flutter o Android toolchain, copia el mensaje completo y pégamelo en el chat.

---

## Parte B · Preparar el proyecto (una sola vez)

1. Abre la carpeta **YupanaPay** (la del Escritorio, o la que salió al descomprimir el ZIP).
   Dentro debes ver `pubspec.yaml` y las carpetas `lib`, `test` y `assets`.
2. Haz clic en la barra de direcciones del Explorador de archivos, escribe `cmd` y pulsa Enter.
   Se abre una ventana negra ya ubicada en esa carpeta.
3. Crea la parte de Android del proyecto (no borra nada de lo que ya hay):
   ```
   flutter create --platforms=android --org pe.yupanapay --project-name yupanapay .
   ```
   Ojo: el comando termina con un espacio y un punto.
4. Descarga los paquetes que usa la app:
   ```
   flutter pub get
   ```
5. Ponle el nombre bonito a la app: abre con VS Code el archivo
   `android\app\src\main\AndroidManifest.xml`, busca `android:label="yupanapay"`
   y cámbialo por `android:label="YupanaPay"`. Guarda con Ctrl+S.

**Cómo comprobar:** ejecuta las pruebas automáticas:
```
flutter test
```
Al final debe decir **All tests passed!** (son pruebas de los cálculos de dinero y del formato "S/ 25.50").

---

## Parte C · Ver la app en tu celular

### C1. Preparar el celular (una sola vez)
1. En el celular: **Ajustes → Acerca del teléfono** → toca 7 veces **Número de compilación**
   (en Xiaomi es "Versión de MIUI/HyperOS"). Aparecerá "Ya eres desarrollador".
2. **Ajustes → Sistema (o Ajustes adicionales) → Opciones de desarrollador** → activa **Depuración USB**.
   - En Xiaomi activa también **Instalar vía USB**.
3. Conecta el celular a la computadora con un cable USB que transmita datos.
4. En el celular aparecerá "¿Permitir depuración USB?" → marca "Permitir siempre" → **Permitir**.

### C2. Ejecutar la app
En la ventana negra (dentro de la carpeta YupanaPay):
```
flutter devices
```
Debe aparecer tu celular en la lista. Luego:
```
flutter run
```
La primera vez tarda entre 5 y 15 minutos porque descarga Gradle y arma todo (necesita internet).
Cuando termine, la app se abre sola en tu celular.

- Mientras esté corriendo, si cambias algo del código puedes pulsar la tecla `r` para verlo al instante.
- Para detenerla, pulsa `q`.

**¿No tienes cable?** En Android Studio puedes crear un celular virtual: **More Actions → Virtual Device Manager → Create Device**. Con el emulador abierto, `flutter run` lo usa igual.

---

## Parte D · Generar el APK e instalarlo

1. En la ventana negra:
   ```
   flutter build apk --release
   ```
2. Cuando termine, el archivo estará en:
   ```
   build\app\outputs\flutter-apk\app-release.apk
   ```
3. Pásalo a tu celular (por cable USB, WhatsApp, Drive o correo).
4. En el celular, toca el archivo. Android pedirá permiso para "instalar apps desconocidas": acéptalo solo para la app desde donde lo abres (Archivos, WhatsApp, etc.).
5. Si Play Protect muestra una advertencia, elige **Instalar de todas formas**. Es normal en apps que no vienen de Play Store.

> Este APK va firmado con una clave de prueba, suficiente para uso personal.
> En una fase posterior crearemos tu propia clave de firma, para poder actualizar la app sin perder tus datos.

---

## Parte E (opcional) · Letra Nunito sin internet

Con `flutter run`, la app baja la letra Nunito de internet y se ve bien.
En el APK instalado, la app no usa internet, así que mostrará la letra normal de Android hasta que hagas esto:

1. Entra a **fonts.google.com**, busca **Nunito** y pulsa **Get font → Download all**.
2. Descomprime el ZIP y entra a la carpeta `static`.
3. Copia estos 5 archivos a `YupanaPay\assets\google_fonts\`:
   `Nunito-Regular.ttf`, `Nunito-Medium.ttf`, `Nunito-SemiBold.ttf`, `Nunito-Bold.ttf`, `Nunito-ExtraBold.ttf`
4. Vuelve a generar el APK (Parte D).

---

## Parte F · Cómo probar que la Fase 0 funciona

Marca cada punto. Si alguno falla, dime cuál y qué viste.

**Bienvenida y tutorial**
- [ ] Al abrir, aparece la bienvenida en 5 pasos con la barra "Paso X de 5".
- [ ] Si dejas el nombre vacío y tocas "Continuar", sale un mensaje amable y no avanza.
- [ ] En el paso de bancos, Banco de la Nación y Cuenta DNI ya vienen marcados.
- [ ] Los permisos se pueden "Permitir" u omitir con "Ahora no" sin que la app se bloquee.
- [ ] Luego aparece el tutorial de 4 diapositivas con puntos, "Siguiente" y "Saltar".

**Inicio**
- [ ] Te saluda con tu nombre ("¡Hola, …! 👋").
- [ ] La tarjeta morada muestra lo gastado en el mes, los ingresos y lo que te queda.
- [ ] Se ven los últimos 5 movimientos; "Ver todo" lleva al Historial.
- [ ] Los accesos rápidos abren pantallas de "Próximamente".

**Agregar movimiento (botón "+")**
- [ ] "Guardar" está apagado hasta escribir un monto y elegir categoría.
- [ ] Si escribes 0, aparece "Ingresa un monto mayor a 0".
- [ ] Al guardar aparece el check verde animado y el aviso "¡Gasto guardado!".
- [ ] El movimiento nuevo aparece en Inicio y en Historial.

**Historial**
- [ ] Los movimientos están agrupados por día ("Hoy", "Ayer", …).
- [ ] El buscador y los filtros funcionan, y el total de arriba cambia con ellos.
- [ ] Al tocar un movimiento se abre el detalle con "Editar" y "Eliminar", y dice de dónde vino el dato.
- [ ] Deslizar a la izquierda ofrece eliminar, con pregunta de confirmación.
- [ ] "Exportar a Excel" abre las opciones de fechas y hojas (el archivo real llega en la Fase 1).

**Estadísticas**
- [ ] El selector Semana / Mes / Año cambia los gráficos.
- [ ] Al tocar un pedazo de la dona se ve su detalle en el centro.
- [ ] Al tocar una barra se ve el monto de ese día.
- [ ] "Este mes vs. el anterior" muestra los dos meses, la diferencia en S/ y en %, y el aviso de comparación parcial con su interruptor.
- [ ] El calendario de calor responde al tocar un día.
- [ ] Debajo de cada gráfico hay una frase amarilla que lo explica.

**Ajustes**
- [ ] Puedes cambiar tu nombre y se actualiza el saludo de Inicio.
- [ ] El modo oscuro se activa y toda la app cambia de color.
- [ ] "Ver el tutorial otra vez" funciona.
- [ ] "Sistema de diseño" muestra colores, letras y componentes.

---

## Qué es real y qué es de muestra en la Fase 0

| Parte | Estado en la Fase 0 |
|-------|---------------------|
| Diseño, navegación, gráficos, filtros, validaciones | Funcionan de verdad |
| Movimientos | Son 34 de ejemplo. Lo que agregues se pierde al cerrar la app |
| Bienvenida | Aparece cada vez que abres la app (aún no se guarda nada) |
| PIN, huella y permisos | Solo se muestran; no se activan ni se pide ningún permiso al celular |
| Exportar a Excel | Se ven las opciones; el archivo se crea desde la Fase 1 |
| Foto del comprobante | Botón visible; se activa en la Fase 1 |
| Consejos, Gastos fijos, Presupuestos, Metas | Pantallas "Próximamente" |

---

## Problemas frecuentes

| Lo que ves | Qué hacer |
|------------|-----------|
| `'flutter' no se reconoce como un comando` | Revisa el paso A2 (Path) y abre una ventana negra nueva. |
| `flutter devices` no muestra tu celular | Cambia de cable o de puerto USB, revisa que la Depuración USB esté activa y acepta el aviso en el celular. |
| `Android license status unknown` | Repite el paso A4. |
| `cmdline-tools component is missing` | Repite el punto 3 del paso A3. |
| El primer `flutter run` parece detenido en "Running Gradle task" | Es normal la primera vez: está descargando. Espera hasta 15 minutos. |
| Error rojo con mucho texto al compilar | Copia desde la primera línea que diga `Error` y pégamelo en el chat. Lo corrijo. |
| En Xiaomi dice "Instalación cancelada por el usuario" | Activa "Instalar vía USB" en Opciones de desarrollador. |

**Importante:** este código se escribió sin poder compilarlo antes de entregártelo. Es posible que la
primera compilación muestre algún error; no es culpa tuya. Pégame el mensaje y te doy la corrección.
