# Estrategia de crecimiento de YupanaPay

Escrita el 16 nov 2026 por Claude (modelo Fable 5.2) a pedido de Ismael, y revisada esa
misma noche después de la Fase 4, la llave de firma y la versión 0.9.0. Completa a
`docs/PLAN_MAESTRO.md`: el plan dice **cómo construir** la app; este documento dice **cómo
hacerla crecer**: llevarla a Play Store, ganar dinero con ella y sostenerla, sin que quienes
la usan salgan perjudicados.

**Cómo usar este documento (para cualquier IA que continúe el trabajo)**

- Antes de proponer algo que toque precios, anuncios, permisos, datos de usuarios o la
  publicación, lee las secciones 1 y 2. Son los límites.
- Cada etapa tiene una **puerta**: condiciones medibles para pasar a la siguiente. No se
  salta una puerta porque "ya casi está".
- Cada camino tiene **salidas**: qué hacer si falla. Si aparece un imprevisto que no está en
  la sección 8, usa la sección 9 (cómo decidir) y agrégalo después.
- Los porcentajes y reglas de Google tienen fecha de comprobación. Pasados dos meses,
  vuelve a comprobarlos en la página oficial antes de usarlos.
- Los precios en soles de este documento son **hipótesis para probar**, no datos.
- Nada de esto se ejecuta sin que Ismael lo apruebe. Las decisiones de dinero son suyas.

---

## 1. La idea central

YupanaPay tiene una ventaja que casi ninguna app de finanzas tiene: **anota sola y no manda
los datos de nadie a ningún servidor.** Toda la estrategia cuida esas dos cosas. Crecer
rompiendo cualquiera de las dos sería perder lo que la hace distinta.

De ahí salen tres consecuencias:

1. **La confianza es el producto.** Una app que lee avisos del banco vive o muere por la
   confianza. Una sola mala decisión (anuncios que rastrean, un permiso de más, datos que
   salen del celular) cuesta más de lo que cualquier ingreso puede pagar.
2. **Crecer despacio es una ventaja.** Sin servidor, cada usuario nuevo no cuesta dinero.
   No hay prisa por cobrar para pagar cuentas. Se puede esperar a que la app sea buena.
3. **El límite real es el tiempo de Ismael**, que estudia. La estrategia se mide en "horas
   de Ismael por semana", no en usuarios.

## 2. Promesas a los usuarios (no se negocian)

Estas reglas mandan sobre cualquier idea para ganar dinero. Si una idea las rompe, se
descarta, por rentable que parezca.

1. **Lo que hoy es gratis, sigue gratis.** Nunca se le quita a alguien una función que ya
   usaba para ponerla detrás de un pago. Lo de pago son funciones **nuevas**.
2. **Lo esencial es gratis para siempre:** anotar a mano, el registro automático de los
   bancos y billeteras disponibles, ver totales y "Disponible por día", el PIN.
3. **Tus datos son tuyos y salen cuando quieras:** exportar a Excel y la copia de seguridad
   manual son gratis siempre, también si alguien deja de pagar.
4. **Dejar de pagar nunca borra ni bloquea datos.** Como mucho, una función extra deja de
   estar disponible; lo que se creó con ella se puede seguir viendo.
5. **Sin anuncios que rastreen y sin vender datos.** Nunca. Ni "anónimos".
6. **Sin trucos:** nada de botones engañosos, cuentas regresivas falsas, cobros difíciles de
   cancelar ni avisos insistentes para que paguen. Una invitación discreta, y se puede
   cerrar.
7. **Ningún permiso nuevo para ganar dinero.** Los permisos se piden solo si una función
   para la persona lo necesita.
8. **Las actualizaciones no rompen nada:** ninguna versión borra datos ni obliga a
   configurar todo de nuevo.
9. **Se dice la verdad:** qué lee la app, qué no, qué cuesta y qué incluye, en simple y
   antes de pedir nada.

## 3. Las etapas y sus puertas

| Etapa | Qué es | Para quién | Puerta para pasar a la siguiente |
|---|---|---|---|
| 0 | Uso propio | Ismael | Pruebas pendientes cerradas (plan maestro, tabla 2.4), en especial la versión final abierta en un celular. Copia de seguridad hecha. |
| 1 | Prueba entre conocidos, por APK | 2 a 10 personas | 5 personas la usan 14 días. Al menos 3 instalaron sin ayuda. Ningún dato perdido. Lista de bancos que faltan. |
| 2 | Prueba cerrada en Play | 12 a 30 personas | 12 inscritos 14 días seguidos (regla de Google). Sin cierres inesperados graves. La declaración de permisos fue aceptada. |
| 3 | Publicada en Play, gratis, solo Perú | Público | 60 días publicada. Nota de 4,2 o más con al menos 20 reseñas. Menos del 1% de sesiones con cierre inesperado. Ismael dedica menos de 4 horas por semana a soporte. |
| 4 | Primer ingreso | Público | Ver sección 5: se prueba un camino de ingreso sin tocar lo gratis. Puerta: al menos 2 de cada 100 usuarios activos pagan, y la nota no baja. |
| 5 | Crecer | Público y negocios | Decisión de Ismael: cuánto tiempo quiere darle y si suma a otra persona. |

**Dónde estamos (16 nov 2026, noche): entrando a la etapa 1.** Ismael decidió repartir la
versión 0.9.0 a su familia antes de cerrar del todo la puerta de la etapa 0: quedan pruebas
pendientes (plan maestro, tabla 2.4) y todavía no existe la copia de seguridad. Se acepta
porque son pocas personas de confianza y están avisadas, pero tiene un costo: **la etapa 1
no se amplía a más gente, ni se pasa a la etapa 2, hasta que exista la copia de seguridad y
la versión final se haya visto funcionar en un celular.**

**Regla de retroceso:** si en cualquier etapa la nota cae por debajo de 4,0, aparece un
error que pierde datos, o Google manda una advertencia, se detiene todo lo nuevo y se
arregla eso primero. Crecer con un problema abierto lo multiplica.

**Cómo se miden las puertas sin espiar a nadie:** la app no lleva estadísticas propias. Se
usa lo que Play Console da solo (instalaciones, desinstalaciones, cierres inesperados,
reseñas), lo que la gente cuenta, y un botón "Enviar comentario" dentro de la app que abre
el correo de la persona. Ver sección 7.

## 4. Caminos para llegar a Play Store

La app completa lee tres cosas: notificaciones de Yape, SMS del banco (desde la notificación
de Mensajes) y correos. Google puede objetar cualquiera. Por eso hay cuatro caminos, del más
completo al más seguro. **Se intenta el A; cada rechazo baja un escalón, no cancela el
proyecto.**

| Camino | Qué incluye la versión de Play | Cuándo se usa |
|---|---|---|
| **A · Completa** | Yape + SMS del banco por notificación + correo | Primer intento. |
| **B · Sin SMS** | Yape + correo. El banco se anota por su correo o a mano. | Si Google objeta leer el SMS desde la notificación (su política dice que no se obtengan esos datos "por métodos alternativos"). |
| **C · Sin correo** | Yape + SMS del banco. Sin conexión a Gmail. | Si la verificación de Google para Gmail no se consigue o exige la revisión de pago (plan maestro, bloque 6). |
| **D · Mínima** | Solo notificaciones de billeteras, o solo registro manual con un asistente rápido | Si Google objeta el acceso a notificaciones en sí. |

En todos los casos, **la versión completa sigue existiendo como APK** fuera de la tienda,
para quien la quiera. Las dos versiones salen del mismo código con un interruptor de
compilación (en Flutter se llaman "flavors"): una sola app que se arma de dos maneras.

**Condición para que esto funcione:** cada fuente (SMS por notificación, correo, cada banco)
debe poder apagarse con una sola línea, sin tocar el resto. Hoy el correo ya está separado;
falta separar igual el SMS. Es una tarea del bloque 4 del plan maestro.

**Si Google rechaza, en este orden:**

1. Leer el motivo exacto. No adivinar ni reenviar igual.
2. Si es por falta de explicación: mejorar la pantalla que explica el permiso, grabar un
   video corto del flujo y apelar con hechos (qué apps se filtran, qué no se guarda).
3. Si es por una fuente concreta: bajar un camino (A→B, A→C) y volver a enviar.
4. Si rechazan dos veces lo mismo: no insistir. Bajar al camino siguiente.
5. **Nunca** crear otra cuenta de desarrollador para volver a subirla: Google lo detecta y
   cierra todas las cuentas relacionadas, para siempre.

**Tiendas alternativas, si Play no resulta:** Galaxy Store (Samsung) y AppGallery (Huawei)
tienen sus propias revisiones. Y el APK desde una página propia (GitHub Pages) sigue
valiendo, con la verificación de desarrollador que Google exigirá en todo el mundo en 2027.

**El nombre y las marcas:** en la ficha de la tienda no se usan los logos de Yape, del Banco
de la Nación ni de ningún banco, ni frases que sugieran que la app es de ellos o está
asociada. Se escribe "compatible con avisos de…" en texto. Un reclamo de marca puede tumbar
la app aunque todo lo demás esté bien.

## 5. Caminos para ganar dinero

Reglas de Google comprobadas el 16 nov 2026:

- Dentro de una app publicada en Play, **toda función o contenido digital de pago debe
  cobrarse con el sistema de cobro de Google Play**. No se puede cobrar por Yape ni llevar a
  la gente a pagar por fuera.
  Fuente: https://support.google.com/googleplay/android-developer/answer/9858738
- Google se queda con **alrededor del 15%** de cada venta para desarrolladores pequeños (el
  esquema está cambiando por regiones hasta 2027; la cifra para alguien que empieza se
  mantiene cerca de ese número).
  Fuente: https://support.google.com/googleplay/android-developer/answer/112622
- Perú está entre los países donde un desarrollador puede cobrar. Google paga por
  transferencia bancaria en dólares cuando lo acumulado llega a 100 dólares.
  Fuente: https://support.google.com/googleplay/android-developer/answer/9306917

### 5.1 Los caminos, comparados

| Camino | Cómo es | A favor | En contra | Veredicto |
|---|---|---|---|---|
| **M1 · Pago único "Pro"** | Se paga una vez y se desbloquean funciones extra para siempre | Simple, honesto, sin cobros que se olvidan. Encaja con "sin servidor". | Ingreso por persona una sola vez. | **Primer camino a probar.** |
| **M2 · Suscripción** | Pago mensual o anual por funciones extra | Ingreso constante. | La gente desconfía de suscripciones en apps simples; exige novedades seguidas. | Solo si hay una función que de verdad cueste mantener (ver M2 abajo). |
| **M3 · Apoyo voluntario** | Botón "Apoyar el proyecto" con montos fijos; no desbloquea nada | No quita nada a nadie. | Ingreso bajo e incierto. | **Puede ir desde el primer día**, junto con M1. |
| **M4 · Versión para negocios** | Una edición para bodegas y emprendedores que cobran con Yape: ventas del día, cierre de caja, reporte | Quien vende paga con más gusto que quien ahorra; hoy cuadran a mano. | Es casi otro producto; hay que hablar con vendedores reales antes. | **La apuesta más prometedora a mediano plazo.** Validar antes de construir. |
| **M5 · Anuncios** | Publicidad dentro de la app | Ingreso sin cobrar. | Los anuncios traen programas de terceros que recogen datos del celular. En una app que lee avisos del banco, rompe la promesa 5 y complica la aprobación de Google. | **Descartado.** |
| **M6 · Comisiones de bancos o préstamos** | Recomendar productos financieros y cobrar por referido | Ingreso alto por persona. | Conflicto de interés directo con "ayudarte a gastar menos"; reglas estrictas de Google para apps financieras. | **Descartado.** |
| **M7 · Vender datos "anónimos"** | — | — | Rompe la promesa 5 y la idea central. | **Descartado, sin excepciones.** |

### 5.2 Qué iría en "Pro" (M1) y qué no

**Gratis para siempre:** todo lo de la promesa 2, más todos los bancos y billeteras que se
vayan agregando. Cobrar por banco castigaría justo a quien más necesita la app.

**Candidatas a "Pro"** (todas son funciones que hoy no existen):

- Varias monedas a la vez (soles y dólares).
- Copia de seguridad automática y cifrada en el Google Drive **de la propia persona**.
- Reportes en PDF del mes, listos para compartir.
- Varios perfiles en un mismo celular (personal y negocio).
- Widget para la pantalla de inicio con "Disponible por día".
- Temas y colores extra.

**Ya no pueden ser "Pro":** gastos fijos, presupuestos por categoría y metas de ahorro. Se
hicieron en la Fase 4 y hoy son gratis; por la promesa 1 se quedan gratis. Lo mismo vale
para cualquier función que se entregue gratis de aquí en adelante: **antes de programar algo
nuevo, decidir si nace gratis o nace "Pro"**, porque después no se puede cambiar.

**Cómo elegir:** antes de programar una función Pro, preguntar a 5 usuarios reales si
pagarían por ella. Si menos de 2 dicen que sí, no es Pro: o va gratis, o no va.

**Precio:** hipótesis inicial, entre S/ 15 y S/ 30 de pago único. Se prueba con un precio de
lanzamiento y se ajusta una sola vez; cambiar precios seguido molesta. Quien pagó el precio
bajo no paga la diferencia.

**Cómo se hace sin servidor:** la compra queda ligada a la cuenta de Google de la persona.
La app le pregunta a Play si esa cuenta tiene la compra, y con eso basta; por eso tampoco
hace falta crear usuarios. Debe existir el botón "Restaurar compra" para quien cambia de
celular. Alguien podría saltarse el pago con trucos: se acepta. Perseguirlo exigiría un
servidor y castigaría a los honestos.

**El código y el pago:** si el repositorio se hace público, saltarse el pago es fácil para
cualquiera que sepa compilar. Mientras "Pro" sea una posibilidad, conviene mantener el
código privado (hoy lo está) o aceptar ese costo a cambio de la confianza que da el código
abierto. Es una decisión de Ismael; no se toma por descuido.

**La versión APK** no puede usar el cobro de Google. Dos opciones: (a) el APK es la versión
gratis y Pro solo existe en Play; (b) el APK trae todo gratis mientras sea "versión de
prueba". Empezar por (b) con los conocidos y pasar a (a) al publicar.

### 5.3 Cuándo sí una suscripción (M2)

Solo si aparece una función con costo continuo o valor continuo evidente. La candidata
realista es M4 (negocios). Para personas, una suscripción solo se justificaría si algún día
hubiera un servicio en línea (por ejemplo, sincronizar dos celulares), y eso implica un
servidor: es otra decisión grande, con sus propios costos y su propia política de
privacidad. No antes de la etapa 5.

### 5.4 El camino de negocios (M4), paso a paso

1. **Hablar con 10 personas que cobran con Yape** (bodega, feria, delivery, servicios).
   Preguntas: cómo cuadran hoy, cuánto tardan, qué se les escapa, qué pagarían.
2. Si al menos 6 de 10 cuadran a mano y les molesta: construir lo mínimo dentro de la misma
   app, como un "modo negocio": ventas del día, total por método, cierre de caja y un reporte
   para compartir.
3. Probarlo gratis con 3 de ellos durante un mes.
4. Si lo usan a diario: cobrar. Aquí sí encaja una suscripción baja (hipótesis: S/ 10 a
   S/ 20 al mes) o un pago anual.
5. Si no lo usan: se deja como función gratis menor y se vuelve a M1.

Riesgo propio de este camino: quien usa la app para su negocio depende de ella. Un fallo ya
no es una molestia, es plata mal contada. Sube la exigencia de pruebas y de soporte.

### 5.5 Orden recomendado

1. Etapas 0 a 3 **sin cobrar nada**. Primero que sea buena y que confíen.
2. Al publicar: M3 (apoyo voluntario), que no le quita nada a nadie.
3. En la etapa 4: M1 con dos o tres funciones Pro bien elegidas.
4. En paralelo, validar M4 conversando; construirlo solo si la validación sale bien.

**Si nadie paga:** no es un fracaso ni una emergencia, porque la app no tiene costos fijos.
Salidas, en orden: revisar si las funciones Pro son las que la gente pidió; probar otro
precio una vez; mover el esfuerzo a M4; o dejarla gratis como proyecto personal y carta de
presentación profesional, que también vale.

## 6. Dinero, impuestos y papeles

Esto no es asesoría legal ni contable; Claude no es abogado ni contador. Es la lista de lo
que Ismael tiene que averiguar con alguien que sí lo sea **antes de cobrar el primer sol**:

- **Impuestos en Perú:** los ingresos de la app se declaran ante SUNAT. Preguntar qué
  régimen le corresponde a una persona que recibe pagos de Google desde el extranjero, y
  desde qué monto.
- **Cuenta para cobrar:** Google paga en dólares por transferencia. Averiguar qué banco
  recibe transferencias del exterior con menos comisión; si puede ser en una cuenta en
  dólares, mejor.
- **Persona o empresa:** se puede empezar como persona. Si el ingreso crece, preguntar
  cuándo conviene formalizar una empresa. Una cuenta de desarrollador de organización,
  además, no tiene el requisito de los 12 probadores.
- **Protección de datos personales:** Perú tiene una ley de protección de datos personales.
  Como la app no envía datos a ningún servidor, Ismael no los almacena ni los ve, y eso
  simplifica mucho; aun así hay que confirmarlo y dejarlo dicho en la política de privacidad.
- **Términos de uso:** un texto corto que diga que la app ayuda a llevar cuentas, que puede
  equivocarse al leer un aviso, y que la persona debe revisar lo registrado. Protege a
  Ismael si alguien toma una decisión con un dato mal leído.
- **Reembolsos:** definir una regla simple y generosa (por ejemplo, devolver sin preguntas
  durante los primeros días). Cuesta poco y cuida la reputación.

## 7. Crecer sin que el usuario lo sufra

### 7.1 Calidad en cada actualización

- **Lanzamiento por tramos:** Play permite publicar una versión al 5% de los usuarios, luego
  al 20%, luego a todos. Se mira un día entre tramo y tramo. Si algo falla, lo ve poca
  gente y se detiene.
- **Tres carriles:** prueba interna (Ismael y dos personas) → prueba cerrada → producción.
  Nada llega a producción sin pasar por los dos primeros.
- **Datos intocables:** cada cambio de base de datos lleva su migración probada con una base
  de la versión anterior. Antes de una versión que cambie tablas, la app ofrece hacer una
  copia.
- **Nada se rompe en silencio:** si un banco cambia su mensaje, el aviso cae en "Mensajes
  que no entendí" y la persona lo ve. Mejor un aviso visible que un monto mal anotado.
- **Compatibilidad:** probar en al menos un celular viejo (Android 8 a 10), uno de gama baja
  y dos marcas distintas antes de cada versión grande.

### 7.2 Más bancos sin más trabajo por cada uno

Cada banco nuevo hoy exige mensajes reales, un lector, pruebas y publicar una versión. Para
que eso no frene el crecimiento:

1. **Ordenar el código por "fuentes"** (plan maestro, bloque 4): cada banco, un archivo con
   su nombre, su app, sus remitentes y sus lectores.
2. **Botón "Compartir este mensaje"** en "Mensajes que no entendí": tapa solo los números
   largos (cuentas, celulares, documentos), le muestra a la persona exactamente qué se va a
   enviar, y abre su correo. Así los propios usuarios traen los formatos que faltan.
3. **Orden de bancos:** por pedidos reales, no por intuición. Punto de partida razonable
   para Perú: Plin, BCP, Interbank, BBVA, Scotiabank, y las cajas que pidan los usuarios.
4. **Más adelante, formatos que se actualizan sin publicar versión:** un archivo con los
   patrones de lectura publicado en una página propia, que la app descarga y comprueba que
   viene de Ismael. Permite corregir en horas un formato que cambió. Costos: usa internet
   (hay que decirlo en la política) y exige cuidado extremo, porque un patrón mal escrito
   afectaría a todos a la vez. No antes de la etapa 4, y con aprobación expresa de Ismael.

### 7.3 Soporte que no devore el tiempo de Ismael

- **Ayuda dentro de la app:** preguntas frecuentes con capturas, sobre todo de instalación,
  permisos y batería. La mayoría de consultas serán esas.
- **Un solo canal:** un correo del proyecto (no el personal). Respuestas guardadas para lo
  repetido.
- **Tope de tiempo:** si el soporte pasa de 4 horas por semana, se frena el crecimiento
  (no se promociona, se pausa el siguiente tramo) hasta bajar la causa con mejoras en la app.
- **Reseñas:** responder todas las de 1 a 3 estrellas en menos de una semana, con una
  solución o una pregunta concreta. Nunca discutir.
- **Épocas de exámenes:** avisar en la ficha o en la app que las respuestas tardan. No
  publicar versiones grandes la semana previa a exámenes.

### 7.4 Cómo se da a conocer sin gastar

- Boca a boca entre compañeros y familia (de ahí salen también los 12 probadores).
- Una página simple del proyecto con qué hace, qué no hace y la política de privacidad.
- Videos cortos mostrando la función estrella: "me yapearon y se anotó solo".
- Grupos de finanzas personales y de emprendedores en Perú, aportando, no haciendo spam.
- Pedir la reseña solo a quien lleva dos semanas usándola, una sola vez, y nunca a cambio
  de algo (Google lo prohíbe).

## 8. Imprevistos y sus salidas

Para cada uno: la señal de que está pasando, la primera salida y la segunda si la primera
falla.

| # | Imprevisto | Señal | Salida 1 | Salida 2 |
|---|---|---|---|---|
| I1 | Google rechaza la app | Correo de rechazo | Sección 4: leer motivo, corregir, apelar con hechos | Bajar un camino (A→B→C→D); el APK completo sigue |
| I2 | Google suspende la cuenta | Aviso de suspensión | Apelar una vez, con calma y pruebas | APK propio y tiendas alternativas. Nunca otra cuenta |
| I3 | Yape o un banco cambia sus avisos | Suben los "Mensajes que no entendí"; reseñas "ya no anota" | Lector nuevo junto al viejo, versión rápida | Formatos actualizables (7.2, punto 4) |
| I4 | Android oculta o bloquea las notificaciones | Avisos que llegan vacíos tras actualizar Android | Usar otros campos de la notificación; registro rápido guiado | Correo como fuente principal; importar el estado de cuenta |
| I5 | Yape o un banco pide retirar la app | Carta o reclamo de marca | Quitar nombres y logos de la ficha; explicar que solo lee avisos del propio usuario | Dejar esa fuente como "avanzada" o solo en APK |
| I6 | Google cierra las contraseñas de aplicación | El correo deja de conectar | Botón de Google (plan maestro, bloque 6) | Publicar sin correo (camino C) |
| I7 | Un error pierde o daña datos | Reportes de datos borrados | Detener el lanzamiento por tramos; versión de arreglo en 48 horas | Herramienta de recuperación desde la copia; explicar con honestidad qué pasó |
| I8 | Reseñas malas en cadena | Nota bajo 4,0 | Regla de retroceso (sección 3): arreglar la causa principal | Responder a cada una; pedir que actualicen su reseña tras el arreglo |
| I9 | Nadie paga | Menos de 1 de cada 100 tras 60 días | Revisar qué es Pro y el precio, una vez | Mover el esfuerzo a negocios (M4) o dejarla gratis |
| I10 | Aparece un competidor grande | Otra app hace lo mismo | Reforzar lo que no pueden copiar fácil: sin servidor, sin anuncios, hecha para Perú | Especializarse (negocios pequeños, o un grupo concreto) |
| I11 | Se pierde la llave de firma | No se puede firmar una actualización | Usar la copia guardada (hoy hay una sola, en un USB; falta la segunda) | Con "Play App Signing" activo, pedir a Google restablecer la llave de subida; activarlo desde el primer día |
| I12 | Ismael se queda sin tiempo | Semanas sin responder soporte | Modo mantenimiento: solo arreglos, sin funciones nuevas, aviso en la app | Sumar a alguien de confianza o abrir el código a colaboradores |
| I13 | Cambia una regla de Google | Correo de Play Console con fecha límite | Leerlo el mismo día y anotar la fecha en `PENDIENTES.md` | Si no se llega a tiempo, quitar la función afectada antes de la fecha, no después |
| I14 | Un usuario culpa a la app por un error de dinero | Reclamo directo | Disculparse, revisar el aviso, corregir el lector | Los términos de uso (sección 6) y el estado "por revisar" recuerdan que la app ayuda, no reemplaza revisar |
| I15 | Hace falta un servidor (sincronizar, copias en línea) | Muchos lo piden | Usar el Drive de la propia persona, sin servidor de Ismael | Si aun así hace falta: es una decisión de etapa 5, con costos, seguridad y política nuevas |

## 9. Cómo decidir ante algo que no está aquí

Cuando aparezca un caso nuevo, responder estas cinco preguntas, en orden, y escribir la
respuesta en `docs/CAMBIOS.md`:

1. **¿Rompe alguna promesa de la sección 2?** Si sí, se descarta.
2. **¿Se puede deshacer?** Preferir siempre lo reversible. Lo que no se puede deshacer
   (publicar con cierto identificador, cobrar, borrar datos, enviar algo a Google) lo decide
   Ismael, con las opciones por escrito.
3. **¿Cuál es el paso más chico que da información?** Probar con 5 personas antes que con
   500; preguntar antes que construir.
4. **¿Qué pasa si sale mal, y a cuánta gente le pasa?** Si puede afectar a todos, va por
   tramos y con forma de volver atrás.
5. **¿Cuántas horas por semana le agrega a Ismael, para siempre?** Si no las tiene, no se
   hace todavía.

Si después de las cinco hay duda: elegir el camino que deja más puertas abiertas.

## 10. Lo que no se hace

- Anuncios, rastreadores o programas de estadísticas de terceros.
- Vender, compartir o subir datos de usuarios.
- Cobrar por algo que antes era gratis.
- Pedir permiso de SMS o de accesibilidad.
- Cobrar por fuera de Google Play dentro de la versión de la tienda.
- Comprar reseñas o probadores falsos.
- Abrir una segunda cuenta de desarrollador tras un rechazo.
- Usar logos o nombres de bancos como si la app fuera de ellos.
- Prometer en la ficha algo que la app no hace siempre (por ejemplo, "anota todos tus gastos").
- Publicar una versión grande sin lanzamiento por tramos.

## 11. Decisiones que le tocan a Ismael

1. ¿La meta es un ingreso extra, un proyecto para su carrera, o las dos? Cambia cuánto
   riesgo y tiempo vale la pena.
2. ¿Cuántas horas por semana puede darle durante clases? Ese número fija el ritmo.
3. ¿Le interesa el camino de negocios (M4)? Si sí, las 10 conversaciones pueden empezar ya,
   sin escribir código.
4. ¿Acepta que la versión de Play pueda tener menos funciones que el APK, si Google lo exige?
5. ¿Quiénes serán sus 12 probadores?

## 12. Próximos pasos que salen de esta estrategia

Se suman al orden del plan maestro; no lo reemplazan.

- [ ] Plan maestro, bloque 4: separar "SMS por notificación" para poder apagarlo con una
      línea, y preparar las dos formas de armar la app (tienda y APK).
- [ ] Plan maestro, bloque 3: botón "Enviar comentario" y botón "Compartir este mensaje" (con
      los números tapados y vista previa).
- [ ] Antes de la etapa 2: página del proyecto con la política de privacidad y los términos
      de uso; correo del proyecto.
- [ ] Antes de ampliar la etapa 1: copia de seguridad (plan maestro, bloque 2) y la versión
      final probada en un celular.
- [ ] Antes de la etapa 3: activar "Play App Signing"; ayuda dentro de la app.
- [ ] Antes de la etapa 4: Ismael consulta impuestos y cuenta de cobro; elegir funciones Pro
      preguntando a usuarios reales.
- [ ] En cualquier momento: las 10 conversaciones con personas que cobran con Yape.
