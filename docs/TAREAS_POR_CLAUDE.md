# Tareas repartidas entre los tres Claude

Lista de lo que falta para unir YupanaPay con el gestor de gastos del compañero, numerada y
repartida para que cada quien avance con su propio Claude **sin pisar a los demás**. El número
`UPCH-n` es el de la tarjeta en Jira. El reparto es una propuesta: se puede cambiar aquí mismo.

Marca: `[ ]` por hacer · `[~]` en curso · `[x]` hecha.

## Cómo empezar (pegar esto en tu Claude)

> Lee `CLAUDE.md` y `docs/TAREAS_POR_CLAUDE.md`. Soy **(Ismael / Rosa / Patrick)**. Haz `git pull`,
> toma la primera tarea de mi lista que esté "lista para empezar", márcala `[~]` y sube solo esa
> marca. Muéstrame tu plan antes de programar. Al terminar: pruebas completas, documentos al día,
> marca `[x]` y sube el cambio con el número de la tarjeta en el mensaje (`UPCH-19: ...`).

## Reglas para no chocar

1. **Una tarea a la vez por persona**, y solo se tocan los archivos de esa tarea.
2. **La base de datos la cambia una sola persona a la vez.** Hoy es Patrick (ya está en la versión 6).
   Si tu tarea necesita una tabla o columna nueva, pídela; no la agregues.
3. `lib/ui/estado/proveedores.dart` lo usan todos: cambios pequeños, y `git pull` antes y después.
   Para estado nuevo, crea un archivo aparte, como `proveedores_planes.dart`.
4. Nunca `git push --force`. Si hay un choque, detente y pregunta.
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

## Claude de Rosa

Desde el 20 dic 2026 Rosa hace también las tareas que eran de Ismael. **En este orden.** Cada una tiene su
guía con archivos, pasos y errores comunes: ábrela antes de empezar.

- [ ] **8.** UPCH-19 · [Catálogo único de bancos](tareas/UPCH-19.md). **Empezar por esta.** (antes de Ismael)
- [ ] **10.** UPCH-26 · [Registrar con la app cerrada](tareas/UPCH-26.md). *Después de la 8.* Patrick la
  espera para terminar la 22. **Ya existe el motor sin pantalla** (lo hizo Patrick con la 11): falta
  encenderlo al llegar una notificación. Lee la guía. (antes de Ismael)
- [ ] **9.** UPCH-22 · ["Buscar mis bancos" en el correo](tareas/UPCH-22.md). *Después de la 8.* (antes de Ismael)
- [x] **11.** UPCH-29 · Correo en segundo plano. **La hizo Patrick** el 20 dic 2026.
- [ ] **14.** UPCH-32 · [Compartir un voucher](tareas/UPCH-32.md). *Se puede empezar cuando sea.*
- [ ] **15.** UPCH-31 · [Pantalla del chat](tareas/UPCH-31.md). *Se puede empezar cuando sea.*
- [ ] **16.** UPCH-35 · [Limpieza automática](tareas/UPCH-35.md). *Se puede empezar cuando sea; es la más corta.*
- [ ] **17.** UPCH-33 · [Widget y botón "+ Gasto"](tareas/UPCH-33.md). *Después de la 14.*
- [ ] **12.** UPCH-21 · [Lectores de BCP, BBVA/Plin y Lemon](tareas/UPCH-21.md). *Después de la 8 y la 24.*
  (antes de Ismael)

Si una tarea te bloquea, pasa a la 14, la 15 o la 16: no dependen de nada.

## Claude de Patrick: saldo por ciclo y preguntas

- [x] **18.** UPCH-13 y 14 · Cálculo del ciclo y base versión 6, con su migración.
- [x] **19.** UPCH-16 · Saldo diario en Inicio, bienvenida y Ajustes. *Falta verlo en un celular.*
  Para leer el saldo desde otra pantalla: `resumenCicloProvider` (`proveedores_ciclo.dart`).
- [x] **20.** UPCH-15, 17 y 18 · Reservas, "¿Ya te depositaron?" y depósito adelantado.
- [x] **21.** UPCH-24 · No repetir un pago que llega por app, SMS y correo. *Falta verla con avisos
  reales. Al agregar un banco, indicar el canal de su formato en `lectores_mensajes.dart`.*
- [x] **13.** UPCH-23 · Leer el SMS del banco cuando llega. Ismael la aceptó el 20 dic 2026. En una variante
  aparte y apagado de fábrica.
- [~] **23.** UPCH-28 · Avisos con monto pero sin lector: "¿Gasté / Recibí / No es?".
- [~] **22.** UPCH-27 · Preguntar, responder y corregir en la notificación. *La notificación espera la 10.*

## De los tres (lo hacen las personas, no un Claude)

- [ ] **24.** UPCH-20 · Juntar mensajes reales de BCP, Plin y Lemon, con los datos cambiados por
  `XXXX` y el número o remitente desde el que llegan. **Se puede empezar ya.**
- [x] **25.** UPCH-12 · Vincular el celular de pruebas. *Patrick.*
- [ ] **26.** UPCH-34, 36 y 37 · Medir el peso (menos de 100 MB), revisión de seguridad y prueba de
  punta a punta. *Al final, con todo unido.*

## Quién espera a quién

8 → 10 → 11 y 22 · 8 → 9 · 8 y 24 → 12 · Todo → 26
