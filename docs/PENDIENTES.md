# Pendientes

Lo que falta por hacer. Ismael puede escribir aquí directamente (botón del lápiz
en GitHub) o crear un "Issue"; Claude lo revisa al empezar cada sesión de trabajo.

Marca: `[ ]` pendiente · `[x]` hecho.

## Ahora (Fase 1, parte 1D: gráficos y totales con datos reales)

- [ ] Compilar en el celular con `paso3_probar_en_celular.bat`.
- [ ] Anotar varios gastos e ingresos reales (en distintas categorías y días) y revisar que
      los totales de Inicio y los gráficos de Estadísticas coincidan con lo anotado.
- [ ] En Ajustes > Moneda, cambiar a dólares y volver a soles: el símbolo debe cambiar en
      Inicio, Historial y Estadísticas.
- [ ] Ismael confirma que la parte 1D funciona.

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

## Por decidir

- [ ] ¿Para qué se usa el "ingreso mensual" y el "día de pago" de la bienvenida? Hoy se
      guardan pero no entran en ningún cálculo. Opciones: usarlos en "Te queda" y
      "Disponible por día", dejarlos para Presupuestos y Consejos (Fases 4 y 5), o quitarlos
      de la bienvenida.

- [ ] Unión con otro proyecto (sobre todo la interfaz): qué proyecto es, dónde está
      su código y qué partes se quieren combinar.

## Fases siguientes

- [x] **Fase 0:** diseño y pantallas con datos de ejemplo (confirmada el 14 nov 2026).
- [ ] **Fase 1**, en partes:
  - [x] 1A · Base de datos cifrada (confirmada el 14 nov 2026).
  - [x] 1B · Ajustes guardados, bienvenida solo la primera vez y PIN (confirmada el 15 nov 2026).
  - [x] 1B-2 · Huella y "olvidé mi PIN" con el bloqueo del celular (confirmada el 15 nov 2026).
  - [x] 1C · Categorías: crear, editar y eliminar desde Ajustes (confirmada el 15 nov 2026).
  - [ ] 1D · Gráficos y totales con datos reales; moneda elegida en toda la app (escrita,
        falta confirmar en el celular).
  - [ ] 1E · Exportar a Excel de verdad.
  - [ ] 1F · Foto del comprobante.
- [ ] **Fase 2:** notificaciones y SMS con parsers del Banco de la Nación y Cuenta DNI
      (solo con mensajes reales que pegue Ismael).
- [ ] **Fase 3:** correo Gmail y Outlook.
- [ ] **Fase 4:** gastos fijos, presupuestos y metas.
- [ ] **Fase 5:** consejos, notificación de pregunta de categoría y pulido visual.
- [ ] **Fase 6:** extras opcionales.
