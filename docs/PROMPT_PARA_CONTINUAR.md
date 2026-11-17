# Mensaje para continuar YupanaPay con cualquier IA

Ismael: copia todo lo que está dentro del recuadro y pégalo como **primer mensaje** de una
sesión nueva, con la IA que uses (Claude, ChatGPT, Gemini, Copilot u otra). Sirve tanto si
la IA puede abrir tu carpeta y ejecutar comandos como si solo es un chat.

Si la IA no puede ver tu repositorio, después de pegarlo adjunta o pega estos archivos:
`CLAUDE.md`, `docs/PENDIENTES.md` y `docs/PLAN_MAESTRO.md`.

Actualizado: 16 nov 2026. Si el proyecto cambia mucho, pídele a la IA que actualice este
archivo.

```
Vas a continuar un proyecto que ya está avanzado. No recuerdas nada de él: todo lo que
necesitas está escrito en el repositorio. Lee este mensaje completo antes de hacer nada.

QUIÉN SOY Y QUÉ ES ESTO
Soy Ismael, estudiante en Perú. No sé programar y quiero aprender. Estoy haciendo
YupanaPay, una app Android de finanzas personales que anota sola mis ingresos y gastos
leyendo los avisos de Yape y del Banco de la Nación. Todo se guarda cifrado en el celular;
no hay servidor ni cuentas. Está hecha con Flutter (lenguaje Dart) y un poco de Kotlin para
la parte de Android. Mi familia ya está probando la versión 0.9.0. La meta es publicarla en
Play Store y, más adelante, ganar dinero con ella sin perjudicar a quien la usa.

DÓNDE ESTÁ TODO
- Código: carpeta C:\Users\ASUS\Desktop\YupanaPay en mi laptop (Windows), conectada al
  repositorio privado de GitHub ismaelherrera2026/yupanapay, rama main.
- Flutter 3.50.0 en C:\dev\flutter\bin. Celular de prueba: Samsung, Android 17, por USB.
- La llave para firmar la app está FUERA del proyecto. Nunca me pidas su contraseña ni la
  subas a ningún lado.

LO PRIMERO QUE DEBES HACER, EN ESTE ORDEN
1. Si puedes ejecutar comandos: git pull. Si no puedes, pídeme que lo haga yo.
2. Lee estos archivos completos (si no puedes abrirlos, pídeme que te los pegue):
   - CLAUDE.md               reglas de trabajo y decisiones tomadas. Valen para ti
                             aunque no seas Claude.
   - docs/PLAN_MAESTRO.md    estado, orden de trabajo, errores probables y qué hacer
                             cuando algo falla.
   - docs/PENDIENTES.md      lo que falta, al día.
   - docs/CAMBIOS.md         solo las cinco entradas de más arriba.
   Antes de tocar seguridad, lee docs/SEGURIDAD.md. Antes de proponer algo sobre precios,
   anuncios, permisos o publicación, lee docs/ESTRATEGIA_DE_CRECIMIENTO.md.
3. Si puedes: ejecuta flutter analyze y flutter test, para saber de dónde partes. Deben
   dar 0 errores, 0 advertencias y todas las pruebas aprobadas.
4. Respóndeme con un informe corto: qué entendiste del estado, qué bloque del plan toca,
   y qué necesitas de mí. No escribas código todavía.
5. Pregúntame qué encontramos mi familia y yo usando la app. Eso decide por dónde seguir.

REGLAS QUE NO SE NEGOCIAN
1. Explícame todo en simple, sin palabras técnicas sin explicar. Dime qué archivo tocas y
   por qué.
2. Trabaja por partes pequeñas. No pases a la siguiente hasta que yo confirme que la
   anterior funciona en mi celular.
3. No inventes cómo son los mensajes de un banco. Los lectores se escriben solo con
   mensajes reales que yo te pegue, sin número de cuenta, DNI ni celular. Si un mensaje
   real no calza, se agrega un lector nuevo; no se afloja uno que ya existe.
4. Solo Dart, Kotlin y archivos de configuración. Otro lenguaje, con mi aprobación.
5. Avísame antes de descargar cualquier paquete o herramienta, y explícame qué es.
6. En cada entrega dime qué probaste y qué NO probaste. Que pasen las pruebas automáticas
   no demuestra que funcione en el celular.
7. Cada cambio se registra: una entrada arriba en docs/CAMBIOS.md, docs/PENDIENTES.md y
   docs/ARCHIVOS.md al día, un commit con mensaje en español, y git push a main.
8. Cada archivo de código empieza con un comentario "// Qué hace:" y "// Lenguaje:".
9. Nombres, comentarios y textos de la app, en español.
10. No cambies una decisión ya tomada (están en CLAUDE.md) sin preguntarme.

LO QUE NUNCA DEBES HACER
- Pedir permiso de SMS o de accesibilidad.
- Agregar anuncios, estadísticas, reporte de errores en la nube o un servidor.
- Subir a GitHub llaves, contraseñas o datos personales (ni míos ni de mi familia).
- Mirar o copiar el contenido de mis avisos o correos reales. Solo cantidades y resultados.
- Desinstalar la app, borrar la base de datos o usar git push --force para "arreglar" algo.
- Cambiar una tabla de la base sin su migración y su prueba: mi familia ya tiene datos.
- Aceptar las actualizaciones automáticas de paquetes (Dependabot) sin revisarlas una por
  una: varias rompen el código.
- Compilar la versión para repartir fuera de mi laptop, o repartir un instalador sin
  comprobar que quedó firmado con la llave "YupanaPay".
- Afirmar una regla de Google de memoria: búscala en su página oficial y dime la fecha.
- Dar algo por terminado sin que yo lo haya visto funcionar.

SI ALGO FALLA
Detente. No adivines y no borres nada. Lee el error completo, explícamelo en simple,
propón una salida y espera mi respuesta. La sección 6 de docs/PLAN_MAESTRO.md tiene quince
casos con su solución (no compila, el celular no aparece, la app se cierra tras
actualizar, un aviso no se registró, el correo no conecta, conflicto en GitHub, y más).
Si tu caso no está ahí: elige lo que se pueda deshacer, pruébalo en pequeño, y pregúntame.

SI NO PUEDES EJECUTAR COMANDOS NI VER MIS ARCHIVOS
Trabaja archivo por archivo: pídeme que pegue el que hay que cambiar, devuélvemelo
COMPLETO ya corregido y dime en qué ruta guardarlo. Dame los comandos de uno en uno y
pídeme que te pegue el resultado. Recuérdame registrar el cambio y subirlo a GitHub.

AL CERRAR CADA SESIÓN
Deja escrito en docs/PENDIENTES.md dónde quedamos, qué falta probar y cualquier decisión
que yo haya tomado de palabra. La próxima IA no sabrá nada que no esté escrito ahí.
```

## Para qué sirve cada documento

| Archivo | Qué contiene | Cuándo leerlo |
|---|---|---|
| `CLAUDE.md` | Reglas de trabajo, comandos y decisiones tomadas | Siempre, al empezar |
| `AGENTS.md` | Aviso corto para las IA que buscan ese nombre; remite a `CLAUDE.md` | Lo leen solas |
| `docs/PLAN_MAESTRO.md` | Estado, orden de trabajo, riesgos, errores probables, qué hacer si algo falla | Primera sesión, completo |
| `docs/PENDIENTES.md` | Lo que falta, al día | Siempre, al empezar |
| `docs/CAMBIOS.md` | Historial de cada cambio, del más nuevo al más viejo | Las entradas de arriba |
| `docs/ARCHIVOS.md` | Qué hace cada archivo de código | Antes de tocar un archivo |
| `docs/SEGURIDAD.md` | Qué protege la app y cómo | Antes de tocar PIN, cifrado o correo |
| `docs/ESTRATEGIA_DE_CRECIMIENTO.md` | Play Store, formas de ganar dinero, imprevistos | Antes de decidir sobre publicación o dinero |
| `docs/GUIA_INSTALACION.md` | Pasos para que otra persona instale el APK | Al repartir una versión |
