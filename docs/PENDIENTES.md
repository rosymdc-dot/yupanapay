# Pendientes

Lo que falta por hacer. Ismael puede escribir aquí directamente (botón del lápiz
en GitHub) o crear un "Issue"; Claude lo revisa al empezar cada sesión de trabajo.

Marca: `[ ]` pendiente · `[x]` hecho.

## Ahora (pasar a Visual Studio Code y empezar la Fase 2)

- [ ] Ejecutar `conectar_con_github.bat` (Escritorio) para conectar la carpeta con GitHub.
- [ ] Abrir `Escritorio\YupanaPay` en Visual Studio Code e instalar las extensiones
      "Flutter" y "Claude Code".
- [ ] En el panel de Claude Code, pedirle que lea `CLAUDE.md` y `docs/PENDIENTES.md` y que
      proponga el plan de la Fase 2 en partes.
- [ ] Ismael entrega los mensajes reales que haya juntado (Yape, Banco de la Nación,
      Cuenta DNI), sin números de cuenta, DNI ni celular.

## Ideas y cosas que faltan (escribe aquí, Ismael)

- 

## Para que otras personas puedan instalarla (pedido de Ismael, 14 nov 2026)

Se tiene en cuenta desde ahora; se prepara cuando la app esté lista para compartir.

- [x] Nada en el código depende de Ismael: el nombre, los bancos y la moneda se eligen en
      la bienvenida, y cada celular crea su propia clave de cifrado.
- [ ] Ícono propio de la app (ahora usa el de Flutter).
- [ ] Versión final ("release") firmada con una llave propia. Hoy se instala la versión de
      prueba, más lenta y firmada con una llave de desarrollo.
- [ ] Decidir cómo se reparte: archivo APK directo (simple) o Google Play (cuenta de
      desarrollador de pago y revisión de Google).
- [ ] Ojo para la Fase 2: Google Play restringe mucho las apps que leen SMS. Repartirla
      por APK directo no tiene ese problema; por Google Play habría que revisarlo antes.
- [x] Forma de recuperar el PIN olvidado (parte 1B-2).

## Requisitos de la Fase 2 (acordados el 15 nov 2026)

- [ ] Los lectores de mensajes se escriben solo con mensajes reales de Ismael.
- [ ] Lo que se registre solo debe poder editarse después (para poner la categoría) y debe
      entrar en los totales y en "Disponible por día".
- [ ] Ismael quiere que esta fase quede muy bien: es la más importante para él.

## Pedidos de Ismael por ubicar en el plan

- [x] Apartar una parte del mes (hecho y confirmado).
- [ ] Soles y dólares a la vez: por ahora la app maneja una sola moneda. Ismael pidió
      dejarlo así y revisarlo más adelante.
- [ ] Ismael quiere poder modificar el código él mismo más adelante, con Visual Studio Code.
      Cuando empiece a hacerlo seguido, convertir la carpeta del Escritorio en una copia
      conectada a GitHub para que sus cambios y los de Claude no se pisen.

## Por decidir

- [x] "Ingreso mensual" y "día de pago" de la bienvenida: se dejan guardados sin usar en
      los cálculos; servirán para Presupuestos y Consejos (Fases 4 y 5).

- [ ] Unión con otro proyecto (sobre todo la interfaz): qué proyecto es, dónde está
      su código y qué partes se quieren combinar.

## Fases siguientes

- [x] **Fase 0:** diseño y pantallas con datos de ejemplo (confirmada el 14 nov 2026).
- [ ] **Fase 1**, en partes:
  - [x] 1A · Base de datos cifrada (confirmada el 14 nov 2026).
  - [x] 1B · Ajustes guardados, bienvenida solo la primera vez y PIN (confirmada el 15 nov 2026).
  - [x] 1B-2 · Huella y "olvidé mi PIN" con el bloqueo del celular (confirmada el 15 nov 2026).
  - [x] 1C · Categorías: crear, editar y eliminar desde Ajustes (confirmada el 15 nov 2026).
  - [x] 1D · Gráficos y totales con datos reales; moneda elegida en toda la app
        (confirmada el 15 nov 2026).
  - [x] Guardar una parte cada mes (confirmada el 15 nov 2026).
  - [x] 1E · Exportar a Excel de verdad (confirmada el 15 nov 2026).
  - [ ] 1F · Foto del comprobante. Pendiente: Ismael pidió pasar antes a la Fase 2.
- [ ] **Fase 2:** notificaciones y SMS con parsers del Banco de la Nación y Cuenta DNI
      (solo con mensajes reales que pegue Ismael).
- [ ] **Fase 3:** correo Gmail y Outlook.
- [ ] **Fase 4:** gastos fijos, presupuestos y metas.
- [ ] **Fase 5:** consejos, notificación de pregunta de categoría y pulido visual.
- [ ] **Fase 6:** extras opcionales.
