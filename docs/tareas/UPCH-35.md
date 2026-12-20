# Tarea 16 · Limpieza automática (UPCH-35)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-35.md`. Soy Rosa y voy a hacer la
> tarea 16. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
Los mensajes que la app no entendió y los Excel exportados se quedan guardados para siempre. Ocupan espacio y son datos delicados.

## Qué vas a aprender
**El dato más seguro es el que ya no existe.** Guardar "por si acaso" tiene un costo. Se decide cuánto tiempo sirve algo y después se borra.

## Archivos
- **Nuevos:** `lib/datos/limpieza.dart`, `test/limpieza_test.dart`.
- **Cambian:** `lib/main.dart` (una llamada después de abrir la app).
- **No tocar:** `registrador_avisos.dart` ni la forma de las tablas (sus columnas). Vaciar un texto sí se puede.

## Pasos
1. Una función que, en la tabla `avisos`, deja vacío `textoOriginal` si `recibidoEn` tiene más de 30 días. La fila se queda, para no repetir ese aviso. Es lo mismo que hace `descartar()`.
2. Borrar los Excel de la carpeta temporal con más de un día. El nombre lo pone `repositorio_drift.dart`: borrar solo los que empiecen y terminen igual.
3. Llamarla al abrir, sin hacer esperar a la pantalla. Si falla, `registrarFalla` y seguir.

## Errores fáciles de cometer
- Nunca borrar movimientos ni filas de `avisos`.
- Recibir la fecha de hoy por parámetro: así la prueba "viaja" 31 días sin esperar.
- No borrar el Excel recién creado: la persona puede estar compartiéndolo.

## Está lista cuando
- [ ] Un aviso de 31 días no tiene texto y no vuelve a aparecer; uno de 29 sigue igual.
- [ ] No quedan Excel viejos y no se borra ningún otro archivo.

## Cómo se prueba
Pruebas automáticas con una base en memoria y una carpeta temporal.

## Depende de
Nada. **Se puede empezar ya.** Es la más corta.
