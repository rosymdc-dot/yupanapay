# Tareas repartidas entre los tres Claude

Lista de lo que falta para unir YupanaPay con el gestor de gastos del compañero, numerada y
repartida para que cada quien avance con su propio Claude **sin pisar a los demás**. El número
`UPCH-n` es el de la tarjeta en Jira. El reparto es una propuesta: se puede cambiar aquí mismo.

Marca: `[ ]` por hacer · `[~]` en curso · `[x]` hecha.

## Cómo empezar (pegar esto en tu Claude)

> Lee `CLAUDE.md` y `docs/TAREAS_POR_CLAUDE.md`. Soy **(Ismael / Rosa / Patrick)**. Cámbiate a mi rama,
> haz `git pull` y trae lo nuevo de `main` (`git merge origin/main`). Toma la primera tarea de mi lista
> que esté "lista para empezar", márcala `[~]` y sube esa marca a mi rama. Muéstrame tu plan antes de
> programar. Al terminar: pruebas completas, documentos al día, instálala en mi celular y guíame en la
> prueba QA. Si pasa, marca `[x]`, súbelo a mi rama con el número de la tarjeta (`UPCH-19: ...`) y abre
> el pull request hacia `main` con el resultado de la QA.

## Una rama por persona

| Persona | Rama |
|---|---|
| Ismael | `Ismael-bancos-y-lectores` |
| Rosa | `Rosa-app-cerrada-y-pantallas` |
| Patrick | `Patrick-pagos-reales-y-notificacion` |

Todas salen de `main` del 20 dic 2026. Cada quien sube **solo a su rama**; `main` recibe los cambios por
pull request. La rama se sigue usando después de cada pull request.

## Pruebas QA en tu celular (antes de cada pull request)

1. `flutter analyze` sin errores ni advertencias y `flutter test` completo.
2. Instalar en **tu** celular la copia de prueba (se instala al lado de la app normal):
   `flutter build apk --debug` y `adb install -r build\app\outputs\flutter-apk\app-debug.apk`.
3. Hacer cada punto de "Está lista cuando" de la guía de la tarea, en el celular, y anotar si funcionó.
4. Revisar que lo de antes siga bien: abrir Inicio, anotar un gasto a mano y ver el saldo del día.
5. Copiar al pull request: modelo del celular y versión de Android, qué se probó y el resultado de
   cada punto (Funcionó / Falló / No se pudo probar). Si algo falló, no se une: se corrige en la rama.

Con datos inventados siempre que se pueda. Si la prueba necesita un pago real, lo hace el dueño del
celular con un monto pequeño, y en el pull request no van montos, nombres ni capturas con datos.

## Reglas para no chocar

1. **Una tarea a la vez por persona**, y solo se tocan los archivos de esa tarea.
2. **La base de datos la cambia una sola persona a la vez.** Hoy es Patrick (ya está en la versión 6).
   Si tu tarea necesita una tabla o columna nueva, pídela; no la agregues.
3. `lib/ui/estado/proveedores.dart` lo usan todos: cambios pequeños, y `git pull` antes y después.
   Para estado nuevo, crea un archivo aparte, como `proveedores_planes.dart`.
4. Nunca `git push --force`, y nunca subas a la rama de otra persona ni directo a `main`. Si hay un
   choque al traer `main`, detente y pregunta.
5. Mensajes de banco solo reales, con nombres, cuentas, DNI y celulares cambiados. Nada personal
   en GitHub: el repositorio es público.
6. Una tarea está hecha con `flutter analyze` sin errores, `flutter test` completo **y** vista en
   un celular. Si falta el celular, anótalo en `docs/PENDIENTES.md`.

## Hecho

- [x] **1.** UPCH-7 · Instalar y confirmar las pruebas originales.
- [x] **2.** UPCH-8 · La base no se pierde si falla la clave. *Falta verlo en un celular.*
- [x] **3.** UPCH-9 · Montos con coma y transferencia interbancaria.
- [x] **4.** UPCH-10 · Correo por tandas y aviso de contraseña anulada. *Falta probar con Gmail real.*
- [x] **5.** UPCH-11 · Copia de prueba que se instala al lado.
- [x] **6.** UPCH-25 · Clasificador y reglas para no cansar con preguntas.
- [x] **7.** UPCH-30 · Entender frases y montos de voucher.

## Claude de Ismael: bancos y seguridad

Desde el 20 dic 2026 (noche) las tareas se reparten entre los tres. **En este orden.** Cada una tiene su
guía con archivos, pasos y errores comunes: ábrela antes de empezar.

- [ ] **8.** UPCH-19 · [Catálogo único de bancos](tareas/UPCH-19.md). **Empezar por esta.** La 9 y la 12 la
  necesitan, y Patrick la espera para la notificación de la 22.
- [ ] **9.** UPCH-22 · ["Buscar mis bancos" en el correo](tareas/UPCH-22.md). *Después de la 8.*
- [ ] **12.** UPCH-21 · [Lectores de BCP, BBVA/Plin y Lemon](tareas/UPCH-21.md). *Después de la 8 y de los
  mensajes reales de la 24 (Patrick).*
- [ ] **26b.** UPCH-36 · Revisión de seguridad del cambio completo. *Al final.*

## Claude de Rosa: app cerrada y pantallas nuevas

- [ ] **10.** UPCH-26 · [Registrar con la app cerrada](tareas/UPCH-26.md). **Empezar por esta.** Ya no espera
  a la 8: el motor y los disparadores existen (`RevisionPorAviso.kt`). Falta que registren los avisos
  **también sin el correo conectado**. Patrick la espera para la 22.
- [ ] **14.** UPCH-32 · [Compartir un voucher](tareas/UPCH-32.md).
- [ ] **15.** UPCH-31 · [Pantalla del chat](tareas/UPCH-31.md).
- [ ] **16.** UPCH-35 · [Limpieza automática](tareas/UPCH-35.md). Es la más corta.
- [ ] **17.** UPCH-33 · [Widget y botón "+ Gasto"](tareas/UPCH-33.md). *Después de la 14.*
- [ ] **26a.** UPCH-34 · Medir y bajar el peso (menos de 100 MB). *Al final.*

Si una tarea te bloquea, pasa a la 14, la 15 o la 16: no dependen de nada.

## Claude de Patrick: saldo por ciclo, correo y preguntas

- [x] **18.** UPCH-13 y 14 · Cálculo del ciclo y base versión 6, con su migración.
- [x] **19.** UPCH-16 · Saldo diario en Inicio, bienvenida y Ajustes. Visto en el celular el 20 dic.
  Para leer el saldo desde otra pantalla: `resumenCicloProvider` (`proveedores_ciclo.dart`).
- [x] **20.** UPCH-15, 17 y 18 · Reservas, "¿Ya te depositaron?" y depósito adelantado.
- [x] **21.** UPCH-24 · No repetir un pago que llega por app, SMS y correo. *Falta verla con avisos
  reales. Al agregar un banco, indicar el canal de su formato en `lectores_mensajes.dart`.*
- [x] **13.** UPCH-23 · Leer el SMS del banco cuando llega. Ismael la aceptó el 20 dic 2026. En una variante
  aparte y apagado de fábrica.
- [x] **11.** UPCH-29 · Correo con la app cerrada: al llegar un correo, un pago o al desbloquear. *Falta medir
  la batería en un día.*
- [~] **23.** UPCH-28 · Avisos con monto pero sin lector: "¿Gasté / Recibí / No es?".
- [~] **22.** UPCH-27 · Preguntar, responder y corregir en la notificación. *Probada en el HONOR (23 dic). Sale en la pantalla bloqueada con el permiso de HONOR; falta ver que ahí no se lea el detalle y responder con la app cerrada.*

## Lo que hace Patrick con el celular (no un Claude)

- [ ] **24.** UPCH-20 · Juntar mensajes reales de BCP, Plin y Lemon, con los datos cambiados por
  `XXXX` y el número o remitente desde el que llegan. **Ismael los espera para la 12.**
- [x] **25.** UPCH-12 · Vincular el celular de pruebas.
- [ ] **26c.** UPCH-37 · Prueba de punta a punta con pagos reales. *Al final, con todo unido.*

## Quién espera a quién

8 (Ismael) y 10 (Rosa) → 22 (Patrick) · 8 → 9 · 8 y 24 (Patrick) → 12 · 14 → 17 · Todo → 26
