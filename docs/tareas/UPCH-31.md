# Tarea 15 · Pantalla del chat (UPCH-31)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-31.md`. Soy Rosa y voy a hacer la
> tarea 15. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Escribir "pasaje 2.50" es más rápido que llenar un formulario, y todos sabemos usar un chat.

## Qué vas a aprender
**Separar cerebro y cara.** La pantalla dibuja y pasa el texto; quien entiende ya está programado. Así cambias el diseño sin romper lo que entiende.

## Archivos
- **Nuevos:** `lib/ui/pantallas/chat_pantalla.dart`, `lib/ui/estado/proveedores_chat.dart`, `test/chat_test.dart`.
- **Cambian:** `lib/ui/navegacion/rutas.dart` (ruta `/chat`) y `inicio_pantalla.dart` (un acceso).
- **Reutilizar sin cambiar:** `entenderFrase()` de `intenciones.dart`, `Clasificador` de `lib/dominio/clasificador/`, `resumenCicloProvider`, `movimientosProvider` y `calculos.dart`.

## Pasos
1. `entenderFrase(texto, categorias: …)` devuelve una `Intencion`. Es una clase `sealed`: un `switch` te obliga a cubrir los 9 casos.
2. `RegistrarGasto`: guardar con `movimientosProvider` y responder con la categoría y el saldo, más un botón Deshacer.
3. `ConsultarGasto`, `VerSaldo` y `PuedoGastar`: responder con las cuentas que ya existen. Sin ciclo, usar el disponible del mes.
4. `NoEntendida`: preguntar. Nunca anotar adivinando.
5. Sugerencias tocables: "¿Cuánto puedo gastar?", "Comida esta semana".

## Errores fáciles de cometer
- Montos en céntimos enteros: 18.50 es 1850. Usar `formatoMonto()` para mostrarlos.
- Los movimientos "entre mis cuentas" no son gasto: las funciones de `calculos.dart` ya lo saben.
- El tono informa, no regaña. La ayuda dice claro que no es inteligencia artificial.

## Está lista cuando
- [ ] Anotar, corregir y deshacer desde el chat se refleja en Inicio.
- [ ] Sin ciclo también responde.
- [ ] El teclado no tapa el campo y se ve bien con letra grande.

## Cómo se prueba
Pruebas de pantalla (mira `ciclo_pantallas_test.dart`) y en el celular en modo avión.

## Depende de
Nada. **Se puede empezar ya.**
