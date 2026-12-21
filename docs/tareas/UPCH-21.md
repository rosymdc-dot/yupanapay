# Tarea 12 · Lectores de BCP, BBVA/Plin y Lemon (UPCH-21)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-21.md`. Soy Ismael y voy a hacer la
> tarea 12. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Convertir el texto de cada banco en un movimiento: cuánto, a quién, cuándo y si entró o salió.

## Qué vas a aprender
**Expresiones regulares.** Son moldes de galleta para texto: describes la forma ("S/", luego números) y el molde recorta lo que calza.

## Archivos
- **Cambian:** `lib/dominio/lectores_mensajes.dart`, `test/lectores_mensajes_test.dart`, `test/lectores_correos_test.dart`.
- **No tocar:** los lectores que ya existen. Si un mensaje no calza, se agrega otro lector.

## Pasos
1. **No empezar sin mensajes reales.** Los consigue Patrick (tarea 24) con los datos cambiados por `XXXX`, y quedan en las pruebas.
2. Primero la prueba con el mensaje, después el lector.
3. Un valor nuevo en `FormatoAviso` por cada formato, indicando su `canal` y su `tipo`. Sin eso no funciona "no repetir pagos".
4. Guardar el número de operación y la hora si vienen: son la mejor señal para no repetir.
5. Agregar pruebas de mensajes que **no** son pagos: promociones, claves, avisos de seguridad.

## Errores fáciles de cometer
- Inventar un formato "parecido". Está prohibido.
- Lemon puede traer dólares u otras monedas: si no son soles, no leerlo.
- No cambiar los nombres que ya existen en `FormatoAviso`: están guardados en la base.

## Está lista cuando
- [ ] Cada mensaje real se lee con todos sus datos.
- [ ] Ninguna promoción se anota como gasto.
- [ ] Lo desconocido cae en "Mensajes que no entendí".

## Cómo se prueba
Cada mensaje real, con los datos cambiados, queda como prueba permanente.

## Depende de
La 8 y la 24.
