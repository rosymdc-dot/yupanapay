// Qué hace: muestra la pregunta "¿En qué fue?" en una NOTIFICACIÓN con botones de categoría y
//           un "Escribir…", recibe la respuesta sin abrir la app y la confirma en el mismo lugar,
//           con un botón "Corregir". Con el celular bloqueado no muestra montos ni nombres,
//           aunque Android esté en "mostrar todo el contenido": ahí solo dice que hay un pago (o
//           nada, si la app no puede enterarse del bloqueo). Las respuestas esperan cifradas
//           hasta que la parte en Dart las anota con sus reglas (Kotlin no toca la base de datos).
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.Manifest
import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.RemoteInput
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import org.json.JSONArray
import org.json.JSONObject

object PreguntaEnNotificacion {
    private const val CANAL_PREGUNTAS = "preguntas_emergentes"
    /** El primer canal no saltaba en pantalla. Android no deja subirle la importancia: se borra. */
    private const val CANAL_PREGUNTAS_ANTERIOR = "preguntas"
    private const val CANAL_ANOTADOS = "anotados"

    /** Las notificaciones de esta app se distinguen por su etiqueta (el id del movimiento). */
    private const val NUMERO = 22

    /** Avisos completos (con monto y nombre) que esperan el desbloqueo, por id de movimiento.
     *  Solo en memoria: no se escriben en el disco. */
    private val completas = mutableMapOf<String, Notification>()

    private val reloj = Handler(Looper.getMainLooper())
    private const val MIRAR_CANDADO_MS = 1_000L

    const val EXTRA_MOVIMIENTO = "movimiento"
    const val EXTRA_CATEGORIA = "categoria"
    const val EXTRA_CORREGIR = "corregir"
    const val CLAVE_TEXTO = "texto"

    // Lista de respuestas en espera: privada, cifrada (CifradoLocal) y fuera de las copias.
    private const val ARCHIVO = "respuestas_pendientes"
    private const val CLAVE = "lista"
    private const val MAXIMO = 100

    /** True si Android deja que la app muestre sus notificaciones. */
    fun puedeNotificar(contexto: Context): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            contexto.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        return administrador(contexto).areNotificationsEnabled()
    }

    private fun administrador(contexto: Context) =
        contexto.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun crearCanales(contexto: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val canales = listOf(
            // Importancia alta: la pregunta salta en pantalla (banner), no solo queda en la barra.
            NotificationChannel(CANAL_PREGUNTAS, "Preguntas de tus pagos", NotificationManager.IMPORTANCE_HIGH)
                .apply { description = "\"¿En qué fue?\" después de un pago. Se responde con un toque." },
            NotificationChannel(CANAL_ANOTADOS, "Pagos que la app anotó sola", NotificationManager.IMPORTANCE_LOW)
                .apply { description = "Avisos sin sonido de lo que ya se sabía en qué fue." },
        )
        canales.forEach { it.lockscreenVisibility = Notification.VISIBILITY_PRIVATE }
        administrador(contexto).createNotificationChannels(canales)
        administrador(contexto).deleteNotificationChannel(CANAL_PREGUNTAS_ANTERIOR)
    }

    /**
     * Muestra una notificación. [datos] viene de Dart: `id` (del movimiento), `titulo`, `texto`,
     * `silenciosa`, `escribir` (si lleva "Escribir…"), `botones` (lista de {id, nombre}) y
     * `confirmacion` (cómo quedó lo respondido: lleva "Corregir").
     */
    fun mostrar(contexto: Context, datos: Map<*, *>) {
        if (!puedeNotificar(contexto)) return
        val app = contexto.applicationContext
        crearCanales(app)
        val id = datos["id"] as? String ?: return
        val silenciosa = datos["silenciosa"] == true
        val confirmacion = datos["confirmacion"] == true
        val pregunta = datos["escribir"] == true
        val seTapaAlBloquear = lectorActivo(app)
        val texto = datos["texto"] as? String ?: ""
        val canal = if (silenciosa) CANAL_ANOTADOS else CANAL_PREGUNTAS
        val abrirApp = app.packageManager.getLaunchIntentForPackage(app.packageName)?.let {
            PendingIntent.getActivity(app, 0, it, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }
        // Lo que se ve con el celular bloqueado: sin monto, sin nombres, sin botones. El texto es
        // fijo a propósito: nada de lo que manda Dart llega a la pantalla bloqueada.
        val generica = constructor(app, canal)
            .setSmallIcon(R.drawable.ic_notificacion)
            .setContentTitle("YupanaPay")
            .setContentText(
                when {
                    confirmacion -> "Anotado"
                    silenciosa && !pregunta -> "Se anotó un pago"
                    else -> "Tienes un pago por revisar"
                },
            )
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(abrirApp)
            .setAutoCancel(true)
            .setOnlyAlertOnce(true)
        sonidoSinCanales(generica, silenciosa)
        val publica = generica.build()
        val notificacion = constructor(app, canal)
            .setSmallIcon(R.drawable.ic_notificacion)
            .setContentTitle(datos["titulo"] as? String ?: "")
            .setContentText(texto)
            .setStyle(Notification.BigTextStyle().bigText(texto))
            // Sin el lector nadie la taparía al bloquear: entonces no sale en la pantalla bloqueada.
            .setVisibility(if (seTapaAlBloquear) Notification.VISIBILITY_PRIVATE else Notification.VISIBILITY_SECRET)
            .setPublicVersion(publica)
            .setContentIntent(abrirApp)
            .setAutoCancel(true)
            .setOnlyAlertOnce(true)
        sonidoSinCanales(notificacion, silenciosa)
        for (boton in datos["botones"] as? List<*> ?: emptyList<Any>()) {
            val mapa = boton as? Map<*, *> ?: continue
            val categoria = mapa["id"] as? String ?: continue
            // La dirección hace único a cada botón: Android no distingue intents solo por sus datos extra.
            val intento = Intent(app, RespuestaDeNotificacion::class.java)
                .setData(Uri.parse("yupanapay://respuesta/" + Uri.encode(id) + "/" + Uri.encode(categoria)))
                .putExtra(EXTRA_MOVIMIENTO, id)
                .putExtra(EXTRA_CATEGORIA, categoria)
            val alTocar = PendingIntent.getBroadcast(
                app, 0, intento,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            notificacion.addAction(Notification.Action.Builder(null as Icon?, mapa["nombre"] as? String ?: "", alTocar).build())
        }
        if (pregunta) notificacion.addAction(accionEscribir(app, id))
        if (confirmacion) notificacion.addAction(accionCorregir(app, id))
        val completa = notificacion.build()
        if (!seTapaAlBloquear || aLaVista(app)) {
            completas.remove(id)
            administrador(app).notify(id, NUMERO, completa)
        } else {
            // Bloqueado o apagado: entra el texto genérico y el detalle espera el desbloqueo.
            completas[id] = completa
            administrador(app).notify(id, NUMERO, publica)
            esperarDesbloqueo(app)
        }
    }

    /** Antes de Android 8 no hay canales: con o sin sonido se pide en cada aviso. */
    private fun sonidoSinCanales(aviso: Notification.Builder, silenciosa: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) return
        if (silenciosa) {
            @Suppress("DEPRECATION")
            aviso.setPriority(Notification.PRIORITY_LOW).setSound(null).setVibrate(null)
        } else {
            @Suppress("DEPRECATION")
            aviso.setPriority(Notification.PRIORITY_HIGH).setDefaults(Notification.DEFAULT_ALL)
        }
    }

    /** "Escribir…": responde con texto. Pide desbloquear antes, para no escribir en la pantalla bloqueada. */
    private fun accionEscribir(app: Context, id: String): Notification.Action {
        val intento = Intent(app, RespuestaDeNotificacion::class.java)
            .setData(Uri.parse("yupanapay://escribir/" + Uri.encode(id)))
            .putExtra(EXTRA_MOVIMIENTO, id)
        // Debe poder cambiarse (MUTABLE): Android le agrega lo que la persona escribió.
        val bandera = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        val alEscribir = PendingIntent.getBroadcast(app, 0, intento, bandera or PendingIntent.FLAG_UPDATE_CURRENT)
        val campo = RemoteInput.Builder(CLAVE_TEXTO).setLabel("Ej.: almuerzo, pasaje").build()
        val accion = Notification.Action.Builder(null as Icon?, "Escribir…", alEscribir).addRemoteInput(campo)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) accion.setAuthenticationRequired(true)
        return accion.build()
    }

    /** "Corregir": el pago vuelve a "por revisar" y se pregunta otra vez. */
    private fun accionCorregir(app: Context, id: String): Notification.Action {
        val intento = Intent(app, RespuestaDeNotificacion::class.java)
            .setData(Uri.parse("yupanapay://corregir/" + Uri.encode(id)))
            .putExtra(EXTRA_MOVIMIENTO, id)
            .putExtra(EXTRA_CORREGIR, true)
        val alTocar = PendingIntent.getBroadcast(
            app, 0, intento,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return Notification.Action.Builder(null as Icon?, "Corregir", alTocar).build()
    }

    /**
     * Mientras Dart anota la respuesta: sin botones, para que un segundo toque no mande otra. La
     * confirmación la reemplaza en el mismo lugar, y por eso tampoco vuelve a sonar.
     */
    fun mostrarAnotando(contexto: Context, id: String) = mostrar(
        contexto,
        mapOf("id" to id, "titulo" to "Respuesta recibida", "texto" to "Se está anotando…", "silenciosa" to true),
    )

    /** True si la persona dio el "acceso a notificaciones". Con él, ServicioNotificaciones se
     *  entera de que la pantalla se apagó y tapa los detalles. */
    private fun lectorActivo(app: Context): Boolean {
        val activos = Settings.Secure.getString(app.contentResolver, "enabled_notification_listeners") ?: return false
        val nuestro = ComponentName(app, ServicioNotificaciones::class.java)
        return activos.split(":").any { ComponentName.unflattenFromString(it) == nuestro }
    }

    private fun constructor(app: Context, canal: String): Notification.Builder =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) Notification.Builder(app, canal) else Notification.Builder(app)

    fun quitar(contexto: Context, id: String) {
        completas.remove(id)
        administrador(contexto).cancel(id, NUMERO)
    }

    // ── Con el celular bloqueado ──

    /** True con la pantalla encendida y sin bloqueo: solo entonces se muestra el detalle. */
    fun aLaVista(contexto: Context): Boolean {
        val energia = contexto.getSystemService(Context.POWER_SERVICE) as PowerManager
        val candado = contexto.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        return energia.isInteractive && !candado.isKeyguardLocked
    }

    /** Al apagar la pantalla: lo que siga en la barra pasa a decir solo que hay un pago. */
    fun ocultarDetalles(contexto: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        val barra = administrador(contexto)
        for (aviso in barra.activeNotifications) {
            if (aviso.id != NUMERO) continue
            val id = aviso.tag ?: continue
            val generica = aviso.notification.publicVersion ?: continue // ya es la genérica
            completas[id] = aviso.notification
            barra.notify(id, NUMERO, generica)
        }
        esperarDesbloqueo(contexto.applicationContext)
    }

    /**
     * Mientras haya un detalle escondido, mira el candado cada segundo. No basta con esperar el
     * aviso de "desbloqueado" de Android: en el HONOR llegó tarde o no llegó, y los botones no
     * volvían. Con la pantalla apagada el procesador duerme y esto no corre.
     */
    private fun esperarDesbloqueo(app: Context) {
        reloj.removeCallbacksAndMessages(null)
        if (completas.isEmpty() || Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        reloj.postDelayed(
            { if (aLaVista(app)) mostrarDetalles(app) else esperarDesbloqueo(app) },
            MIRAR_CANDADO_MS,
        )
    }

    /** Al desbloquear: vuelven el detalle y los botones a lo que no se haya descartado. */
    fun mostrarDetalles(contexto: Context) {
        if (completas.isEmpty() || Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        val barra = administrador(contexto)
        val siguen = barra.activeNotifications.filter { it.id == NUMERO }.map { it.tag }
        for ((id, completa) in completas) if (id in siguen) barra.notify(id, NUMERO, completa)
        completas.clear()
    }

    // ── Respuestas en espera ──

    @Synchronized
    fun guardarRespuesta(
        contexto: Context,
        movimiento: String,
        categoria: String?,
        texto: String?,
        corregir: Boolean,
    ) {
        val lista = leerJson(contexto)
        lista.put(
            JSONObject()
                .put("id", "r${System.nanoTime()}")
                .put("movimiento", movimiento)
                .put("categoria", categoria ?: "")
                .put("texto", texto ?: "")
                .put("corregir", if (corregir) "1" else ""),
        )
        while (lista.length() > MAXIMO) lista.remove(0)
        guardarJson(contexto, lista)
    }

    @Synchronized
    fun leerRespuestas(contexto: Context): List<Map<String, String>> {
        val lista = leerJson(contexto)
        return (0 until lista.length()).mapNotNull { i ->
            val r = lista.optJSONObject(i) ?: return@mapNotNull null
            mapOf(
                "id" to r.optString("id"),
                "movimiento" to r.optString("movimiento"),
                "categoria" to r.optString("categoria"),
                "texto" to r.optString("texto"),
                "corregir" to r.optString("corregir"),
            )
        }
    }

    @Synchronized
    fun quitarRespuestas(contexto: Context, ids: List<String>) {
        val lista = leerJson(contexto)
        val quedan = JSONArray()
        for (i in 0 until lista.length()) {
            val r = lista.optJSONObject(i) ?: continue
            if (r.optString("id") !in ids) quedan.put(r)
        }
        guardarJson(contexto, quedan)
    }

    private fun leerJson(contexto: Context): JSONArray {
        val guardado = contexto.getSharedPreferences(ARCHIVO, Context.MODE_PRIVATE).getString(CLAVE, null)
            ?: return JSONArray()
        return try {
            JSONArray(CifradoLocal.descifrar(guardado) ?: "[]")
        } catch (error: Exception) {
            JSONArray()
        }
    }

    private fun guardarJson(contexto: Context, lista: JSONArray) {
        val preferencias = contexto.getSharedPreferences(ARCHIVO, Context.MODE_PRIVATE).edit()
        if (lista.length() == 0) return preferencias.remove(CLAVE).apply()
        try {
            preferencias.putString(CLAVE, CifradoLocal.cifrar(lista.toString())).apply()
        } catch (error: Exception) {
            // Sin cifrado no se guarda: la persona puede elegir la categoría en la app.
            preferencias.remove(CLAVE).apply()
        }
    }
}

/** Android la llama cuando la persona toca un botón o escribe en la notificación. */
class RespuestaDeNotificacion : BroadcastReceiver() {
    override fun onReceive(contexto: Context, intent: Intent) {
        val movimiento = intent.getStringExtra(PreguntaEnNotificacion.EXTRA_MOVIMIENTO) ?: return
        val categoria = intent.getStringExtra(PreguntaEnNotificacion.EXTRA_CATEGORIA)
        val texto = RemoteInput.getResultsFromIntent(intent)
            ?.getCharSequence(PreguntaEnNotificacion.CLAVE_TEXTO)?.toString()?.trim()?.take(200)
        val corregir = intent.getBooleanExtra(PreguntaEnNotificacion.EXTRA_CORREGIR, false)
        if (!corregir && categoria.isNullOrEmpty() && texto.isNullOrEmpty()) return
        val app = contexto.applicationContext
        PreguntaEnNotificacion.guardarRespuesta(app, movimiento, categoria, texto, corregir)
        // Si no se pudo guardar (falló el cifrado), nadie la va a confirmar.
        val guardada = PreguntaEnNotificacion.leerRespuestas(app).any { it["movimiento"] == movimiento }
        if (guardada) PreguntaEnNotificacion.mostrarAnotando(app, movimiento) else PreguntaEnNotificacion.quitar(app, movimiento)
        // La parte en Dart la anota: la app viva lo hace ella misma; si no, el motor sin pantalla.
        val appAbierta = ActividadPrincipal.canalAbierto
        if (appAbierta != null) {
            appAbierta.invokeMethod("revisarTodo", null)
        } else {
            MotorSinPantalla.trabajar(app) {
                // Si el motor ya estaba terminando otra revisión, esta respuesta no la vio: va otra
                // vuelta, una sola.
                val falta = PreguntaEnNotificacion.leerRespuestas(app).isNotEmpty()
                if (falta && ActividadPrincipal.canalAbierto == null) MotorSinPantalla.trabajar(app) {}
            }
        }
    }
}
