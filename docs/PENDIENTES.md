# Pendientes

Lo que falta por hacer. Ismael puede escribir aquí directamente (botón del lápiz
en GitHub) o crear un "Issue"; Claude lo revisa al empezar cada sesión de trabajo.

Marca: `[ ]` pendiente · `[x]` hecho.

## Ahora (Fase 1, parte 1B-2: huella y PIN olvidado)

- [ ] Compilar en el celular con `paso3_probar_en_celular.bat`.
- [ ] Crear un PIN y activar "Entrar también con mi huella" en Ajustes > PIN y huella.
- [ ] Cerrar la app del todo y abrirla: debe pedir la huella. Probar cancelar y entrar con el PIN.
- [ ] En la pantalla de bloqueo, tocar "¿Olvidaste tu PIN?" y quitar el PIN con el bloqueo
      del celular. Los movimientos deben seguir ahí.
- [ ] Ismael confirma que la parte 1B-2 funciona.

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
- [ ] Forma de recuperar el PIN olvidado (escrita en 1B-2, falta confirmar).

## Por decidir

- [ ] Unión con otro proyecto (sobre todo la interfaz): qué proyecto es, dónde está
      su código y qué partes se quieren combinar.

## Fases siguientes

- [x] **Fase 0:** diseño y pantallas con datos de ejemplo (confirmada el 14 nov 2026).
- [ ] **Fase 1**, en partes:
  - [x] 1A · Base de datos cifrada (confirmada el 14 nov 2026).
  - [x] 1B · Ajustes guardados, bienvenida solo la primera vez y PIN (confirmada el 15 nov 2026).
  - [ ] 1B-2 · Huella y "olvidé mi PIN" con el bloqueo del celular (escrita, falta
        confirmar en el celular).
  - [ ] 1C · Categorías: crear, editar y eliminar desde Ajustes.
  - [ ] 1D · Gráficos con datos reales: revisar Estadísticas con datos propios.
  - [ ] 1E · Exportar a Excel de verdad.
  - [ ] 1F · Foto del comprobante.
- [ ] **Fase 2:** notificaciones y SMS con parsers del Banco de la Nación y Cuenta DNI
      (solo con mensajes reales que pegue Ismael).
- [ ] **Fase 3:** correo Gmail y Outlook.
- [ ] **Fase 4:** gastos fijos, presupuestos y metas.
- [ ] **Fase 5:** consejos, notificación de pregunta de categoría y pulido visual.
- [ ] **Fase 6:** extras opcionales.
