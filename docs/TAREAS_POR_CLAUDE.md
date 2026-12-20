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

## Claude de Ismael: bancos, correo y segundo plano

- [ ] **8.** UPCH-19 · **Catálogo único de fuentes. Lista para empezar.**
  Hoy Yape y el Banco de la Nación están escritos en varios sitios. Juntarlos en
  `lib/dominio/fuentes.dart`: aplicación, remitentes de correo y método de pago de cada fuente.
  *Archivos:* `fuentes.dart` (nuevo), `lectores_mensajes.dart`, `cliente_correo.dart`,
  `ServicioNotificaciones.kt`. *Lista cuando:* agregar un banco es tocar un solo archivo de Dart, y
  una prueba compara esa lista con la de Kotlin.
- [ ] **9.** UPCH-22 · "Buscar mis bancos" en el correo. *Después de la 8.*
  Un botón muestra los remitentes de bancos hallados y la persona elige cuáles leer.
  *Archivos:* `cliente_correo.dart`, `correo_pantalla.dart`. *Ojo:* al agregar un remitente hay que
  borrar la marca de avance (`correoMarca`), o sus correos anteriores no se leerán.
- [ ] **10.** UPCH-26 · Registrar con la app cerrada. *Después de la 8.*
  Hoy los avisos esperan en una cola hasta abrir la app. Sacar esa lógica de `proveedores.dart` a
  `lib/datos/recolector.dart` y ejecutarla con un motor de Flutter sin pantalla. Un turno único en
  Kotlin evita que dos procesos escriban a la vez.
- [ ] **11.** UPCH-29 · Revisar el correo en segundo plano, cada 15 minutos como mínimo. *Después de la 10.*
- [ ] **12.** UPCH-21 · Lectores de BCP, Plin y Lemon. *Después de la 8 y la 24. No inventar formatos.*
- [ ] **13.** UPCH-23 · Leer SMS del banco. **Bloqueada: la regla del proyecto dice "nunca".**
  Ismael decide si se permite en una variante aparte de la app (la de la tienda seguiría sin SMS).

## Claude de Rosa: pantallas y extras

- [ ] **14.** UPCH-32 · **Compartir un voucher a la app. Lista para empezar.**
  Desde Yape o la galería: Compartir > YupanaPay; se lee el monto en el celular y se abre "Agregar"
  ya lleno. Usar `leerMontoDeVoucher()` de `extractor_monto.dart`: si `montoSeguro` es null, mostrar
  los `candidatos`. *Archivos:* pantalla nueva, `AndroidManifest.xml`, `ActividadPrincipal.kt`.
  *Ojo:* la imagen no se guarda ni sale del celular, y se quitan los permisos de internet y la
  telemetría que trae ML Kit.
- [ ] **15.** UPCH-31 · Pantalla del chat ("18.50 almuerzo", "¿cuánto gasté hoy?").
  **Lista para empezar.** El saldo diario se lee con `resumenCicloProvider`.
  Usar `entenderFrase()` de `intenciones.dart`. *Archivos:* pantalla y proveedores nuevos,
  `rutas.dart`. *Ojo:* si la frase no está clara, la app pregunta; no anota adivinando.
- [ ] **16.** UPCH-35 · Limpieza automática: textos no entendidos a los 30 días y Excel temporales.
  **Se puede empezar.** *Archivos:* `lib/datos/limpieza.dart` (nuevo) y su llamada al abrir.
- [ ] **17.** UPCH-33 · Widget del saldo y botón "+ Gasto". **Lista para empezar.**

## Claude de Patrick: saldo por ciclo y preguntas

- [x] **18.** UPCH-13 y 14 · Cálculo del ciclo y base versión 6, con su migración.
- [x] **19.** UPCH-16 · Saldo diario en Inicio, bienvenida y Ajustes. *Falta verlo en un celular.*
  Para leer el saldo desde otra pantalla: `resumenCicloProvider` (`proveedores_ciclo.dart`).
- [x] **20.** UPCH-15, 17 y 18 · Reservas, "¿Ya te depositaron?" y depósito adelantado.
- [x] **21.** UPCH-24 · No repetir un pago que llega por app, SMS y correo. *Falta verla con avisos
  reales. Al agregar un banco, indicar el canal de su formato en `lectores_mensajes.dart`.*
- [ ] **22.** UPCH-27 · Preguntar, responder y corregir en la notificación. *Después de la 10 y la 21.*
- [ ] **23.** UPCH-28 · Avisos con monto pero sin lector: "¿Gasté / Recibí / No es?". *Después de la 22.*

## De los tres (lo hacen las personas, no un Claude)

- [ ] **24.** UPCH-20 · Juntar mensajes reales de BCP, Plin y Lemon, con los datos cambiados por
  `XXXX` y el número o remitente desde el que llegan. **Se puede empezar ya.**
- [x] **25.** UPCH-12 · Vincular el celular de pruebas. *Patrick.*
- [ ] **26.** UPCH-34, 36 y 37 · Medir el peso (menos de 100 MB), revisión de seguridad y prueba de
  punta a punta. *Al final, con todo unido.*

## Orden sugerido

| Vuelta | Ismael | Rosa | Patrick |
|---|---|---|---|
| 1 | 8 | 14 | 18 (hecha) |
| 2 | 9 y 10 | 15 y 16 | 19 (hecha) y 20 |
| 3 | 11 y 12 | 17 | 21, 22 y 23 |
| 4 | 24 y 26, entre los tres | | |
