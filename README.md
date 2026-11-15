# YupanaPay

App Android de finanzas personales: local, sin servidor y sin cuenta de usuario.
**Estado: Fase 0** (diseño y pantallas con datos de ejemplo).

Para instalar los programas, ver la app en tu celular y generar el APK, abre **GUIA_PASO_A_PASO.md**.

## Lenguajes

| Lenguaje | Dónde | Para qué |
|----------|-------|----------|
| Dart (Flutter) | `lib/`, `test/` | Toda la app en esta fase |
| YAML | `pubspec.yaml` | Configuración y paquetes |
| Kotlin | (desde la Fase 2) | Notificaciones, SMS y tareas en segundo plano |

La carpeta `android/` (Gradle y XML del manifiesto) la genera Flutter con el comando del paso B3 de la guía.

## Paquetes

- `flutter_riverpod`: estado de la app.
- `go_router`: navegación.
- `fl_chart`: gráficos interactivos.
- `google_fonts`: letra Nunito.
- `flutter_localizations`: calendario y textos del sistema en español.

## Estructura de carpetas

```
lib/
├── main.dart                      Arranque de la app
├── app.dart                       Tema, idioma y navegación
├── core/
│   ├── tema/                      SISTEMA DE DISEÑO
│   │   ├── app_colores.dart       Tokens de color (claro y oscuro)
│   │   ├── app_medidas.dart       Espaciado, radios y tamaños mínimos
│   │   └── app_tema.dart          Tema Material 3 y tipografía
│   └── utilidades/formato.dart    "S/ 25.50" y fechas en español
├── dominio/                       QUÉ son los datos y CÓMO se calculan
│   ├── modelos.dart               Movimiento, Categoría, métodos de pago
│   └── calculos.dart              Totales, comparación mensual, tendencia
├── datos/                         DE DÓNDE vienen los datos
│   ├── repositorio_finanzas.dart  Contrato: obtenerMovimientos(), guardarMovimiento()…
│   ├── repositorio_ejemplo.dart   Versión de muestra (en memoria)
│   └── datos_ejemplo.dart         34 movimientos ficticios en dos meses
└── ui/                            LO QUE SE VE
    ├── estado/proveedores.dart    Riverpod (aquí se cambia el repositorio en la Fase 1)
    ├── navegacion/rutas.dart      Rutas y barra inferior fija
    ├── componentes/               Botones, tarjetas, chips, inputs, toasts, skeletons…
    └── pantallas/                 Inicio, Agregar, Historial, Estadísticas, Ajustes,
                                   Onboarding, Tutorial, Sistema de diseño, Próximamente
test/
├── calculos_test.dart             Pruebas de los cálculos financieros
└── widget_test.dart               Pruebas del formato de montos y fechas
```

## Dónde se conecta la lógica real

Busca en el código el texto **PUNTO DE CONEXIÓN**. Los principales:

- `lib/datos/repositorio_finanzas.dart`: contrato que implementará la base de datos real (Drift + SQLCipher).
- `lib/ui/estado/proveedores.dart`: la única línea que cambia para pasar de datos de ejemplo a datos reales.
- `lib/ui/componentes/exportar_excel.dart`: donde se generará el archivo .xlsx.
- `lib/ui/pantallas/onboarding_pantalla.dart`: donde se guardarán nombre, PIN y permisos.

## Sistema de diseño

### Colores

| Token | Valor | Uso |
|-------|-------|-----|
| indigo | `#540D6E` | Principal: header, botón, títulos |
| watermelon | `#EE4266` | Gastos, alertas, errores |
| golden-pollen | `#FFD23F` | Acentos, insignias, datos didácticos (texto oscuro encima) |
| turquoise | `#3BCEAC` | Ahorro y metas |
| jungle-green | `#0EAD69` | Éxito e ingresos |
| fondo | `#FFFFFF` | Fondo de toda la app |
| texto | `#2B2B2B` | Texto principal |
| texto-secundario | `#8A8A8A` | Solo íconos y adornos (ver nota) |
| borde | `#ECECEC` | Bordes y separadores |

### Contraste WCAG AA (calculado)

El nivel AA pide 4.5:1 para texto normal y 3:1 para texto grande e íconos.

| Combinación | Contraste | Resultado |
|-------------|-----------|-----------|
| texto sobre fondo | 14.16 | Cumple |
| indigo sobre fondo / blanco sobre indigo | 12.65 | Cumple |
| texto sobre golden-pollen | 9.81 | Cumple |
| blanco sobre golden-pollen | 1.44 | No cumple: nunca se usa |
| watermelon `#EE4266` como texto sobre blanco | 3.75 | No cumple para texto normal |
| jungle-green `#0EAD69` como texto sobre blanco | 2.92 | No cumple |
| turquoise `#3BCEAC` como texto sobre blanco | 1.98 | No cumple |
| texto-secundario `#8A8A8A` sobre blanco | 3.45 | No cumple para texto normal |

Por eso, **solo para texto** se usan versiones más oscuras del mismo tono. Los rellenos, barras e íconos grandes conservan los colores originales.

| Token de texto | Valor | Contraste sobre blanco |
|----------------|-------|------------------------|
| watermelon-texto | `#C81E45` | 5.63 |
| jungle-green-texto | `#0A7A4B` | 5.39 |
| turquoise-texto | `#1B7F69` | 4.90 |
| texto-secundario (AA) | `#6B6B6B` | 5.33 |

Modo oscuro: fondo `#14101A`, tarjetas `#1F1826`, texto `#F3EEF6` (15.1:1), texto secundario `#B5ABBD` (7.8:1),
morado claro para títulos `#D9A6EE` (8.7:1), botón principal `#7A2B99` con texto blanco (8.0:1),
gastos `#FF6B88` (6.3:1), ingresos `#3DD68C` (9.2:1).

El color nunca va solo: gastos e ingresos llevan flecha y signo, los chips seleccionados llevan un check,
y la pestaña activa lleva una rayita y letra más gruesa.

### Tipografía (Nunito)

| Uso | Tamaño | Grosor |
|-----|--------|--------|
| Monto principal | 38 a 48 | Extra negrita |
| Título de pantalla | 24 | Extra negrita |
| Título de tarjeta | 20 | Extra negrita |
| Subtítulo | 18 | Negrita |
| Cuerpo | 16 | Normal |
| Texto de apoyo (mínimo) | 14 | Normal |

### Espaciado y formas

- Espacios: 4, 8, 12, 16, 20 y 28 px. Margen lateral de pantalla: 20 px.
- Tarjetas y botones: esquinas de 16 px. Chips: 24 px. Campos: 14 px.
- Botones: 52 px de alto. Chips: 44 px.
- En tablets el contenido se centra con un ancho máximo de 520 px.

Todo esto se puede ver dentro de la app en **Ajustes → Sistema de diseño**.

## Fases

0. Diseño y pantallas con datos de ejemplo (esta entrega).
1. Base de datos local cifrada, onboarding real con PIN, categorías y exportar a Excel.
2. Notificaciones y SMS con parsers del Banco de la Nación y Cuenta DNI.
3. Correo de Gmail y Outlook.
4. Gastos fijos, presupuestos y metas.
5. Consejos, pregunta de categoría por notificación y pulido visual.
6. Extras opcionales.
