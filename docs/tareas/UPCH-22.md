# Tarea 9 · "Buscar mis bancos" en el correo (UPCH-22)

> **Mensaje para pegar en tu Claude:** Lee `CLAUDE.md` y `docs/tareas/UPCH-22.md`. Soy Ismael y voy a hacer la
> tarea 9. Haz `git pull`, márcala `[~]` en `docs/TAREAS_POR_CLAUDE.md` y sube esa marca. Muéstrame tu
> plan en simple antes de programar.

## Para qué
No sabemos desde qué dirección escribe cada banco, y puede cambiar. Es más seguro que la persona lo vea y lo elija que adivinarlo en el código.

## Qué vas a aprender
**Mínimo acceso.** La contraseña abre todo el buzón, pero la app se obliga a mirar solo lo necesario. Es como un gasfitero: tiene la llave de la casa, pero entra a la cocina y nada más.

## Archivos
- **Cambian:** `lib/datos/cliente_correo.dart`, `lib/ui/pantallas/correo_pantalla.dart`, `lib/dominio/fuentes.dart` (de la tarea 8).
- **Nuevo:** `test/buscar_bancos_test.dart`.
- **No tocar:** `registrador_avisos.dart` ni la forma de guardar la contraseña.

## Pasos
1. Agregar al catálogo el dominio de correo de cada banco (por ejemplo `bn.com.pe`). Si no lo has visto en un correo real, déjalo marcado "por comprobar".
2. En el cliente de correo, una búsqueda por dominio de los últimos 90 días que traiga **solo el remitente**, nunca el asunto ni el contenido.
3. Botón "Buscar mis bancos" en Correo. Muestra cada dirección completa, cuántos correos tiene y un interruptor **apagado**.
4. Guardar las elegidas en los ajustes (clave y valor), unidas a su fuente, y sumarlas a `remitentesDeCorreo`.

## Errores fáciles de cometer
- Al agregar un remitente, borrar `correoMarca`; si no, sus correos anteriores no se leen.
- Comparar el dominio completo: `bn.com.pe.otro.com` no es el banco. Usar también `esDireccionSegura()`.
- Las pruebas usan un buzón de mentira (ver `cliente_correo_test.dart`), nunca una cuenta real.

## Está lista cuando
- [ ] Un remitente no elegido no se lee nunca.
- [ ] Se puede quitar un remitente en cualquier momento.
- [ ] Una dirección que imita a un banco se ve completa y no viene encendida.

## Cómo se prueba
Pruebas automáticas, y una cuenta real conectada por su dueño.

## Depende de
La 8.
