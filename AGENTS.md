# YupanaPay · Instrucciones para cualquier asistente de IA

Este archivo existe porque varias herramientas de IA buscan un `AGENTS.md` al abrir un
proyecto. Las instrucciones completas están en otros archivos; léelos antes de hacer nada.

1. **`CLAUDE.md`**: reglas de trabajo, comandos y decisiones tomadas. Valen para cualquier
   IA, aunque el archivo lleve ese nombre.
2. **`docs/PLAN_MAESTRO.md`**: estado del proyecto, orden de trabajo, errores probables y
   qué hacer cuando algo falla. Léelo completo en tu primera sesión.
3. **`docs/PENDIENTES.md`**: lo que falta, al día. Y las cinco entradas de arriba de
   `docs/CAMBIOS.md`.

Lo esencial, por si no llegas a leer lo demás:

- El dueño es Ismael. No sabe programar y quiere aprender: explícale todo en simple y dile
  qué archivo tocas y por qué.
- Empieza con `git pull`. Trabaja por partes pequeñas y espera su confirmación en el
  celular antes de seguir.
- No inventes formatos de mensajes bancarios: solo con mensajes reales que él pegue.
- Solo Dart, Kotlin y archivos de configuración. Avisa antes de cualquier descarga.
- Lo trabajan Ismael, Rosa y Patrick, cada quien con su IA. Las tareas están en
  `docs/TAREAS_POR_CLAUDE.md` y el detalle de cada una en `docs/tareas/`. Una a la vez.
- SMS: solo el mensaje que llega, nunca el historial, y solo en la variante que lleva el permiso
  (ver `CLAUDE.md`).
- Nunca: leer el historial de SMS, anuncios, estadísticas, servidor, llaves o datos personales en
  GitHub, `git push --force`, borrar la base de datos, ni cambiar una tabla sin migración
  (ya hay otras personas con datos en la app).
- Cada cambio: `flutter analyze` sin errores ni advertencias, `flutter test` completo, una
  entrada en `docs/CAMBIOS.md`, `docs/PENDIENTES.md` al día, commit en español y `git push` **a la rama
  de la persona** (ver `CLAUDE.md`). A `main` solo por pull request, con la prueba QA en su celular.
- Di siempre qué probaste y qué no.
- Si algo falla: detente, no adivines, no borres nada, y pregunta.
