// Qué hace: ESCUCHA las notificaciones del celular (con el permiso "acceso a
//           notificaciones") y se queda SOLO con dos: las de la app Yape y los SMS del
//           Banco de la Nación (número 20705) que muestra la app de SMS del celular. Las demás
//           (WhatsApp, otros SMS…) se ignoran al instante: no se leen ni se guardan.
//           De Gmail solo se mira QUIÉN avisa (el nombre de la app), nunca el texto: si llegó
//           un correo, se pide revisar el correo, que ya filtra solo los de Yape y del banco.
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.app.Notification
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Telephony
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log

class ServicioNotificaciones : NotificationListenerService() {

    /** Con la pantalla encendida se mira el correo cada minuto; al desbloquear, además, se
     *  revisa enseguida si hace rato que no se hace. */
    private val alCambiarPantalla = object : BroadcastReceiver() {
        override fun onReceive(contexto: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_SCREEN_ON -> {
                    RevisionPorAviso.conPantalla(contexto, true)
                    // Sin bloqueo (o si aún no se bloqueó) no habrá USER_PRESENT.
                    if (PreguntaEnNotificacion.aLaVista(contexto)) PreguntaEnNotificacion.mostrarDetalles(contexto)
                }
                Intent.ACTION_SCREEN_OFF -> {
                    RevisionPorAviso.conPantalla(contexto, false)
                    PreguntaEnNotificacion.ocultarDetalles(contexto)
                }
                Intent.ACTION_USER_PRESENT -> {
                    RevisionPorAviso.alDesbloquear(contexto)
                    PreguntaEnNotificacion.mostrarDetalles(contexto)
                }
            }
        }
    }
    private var escuchandoPantalla = false

    companion object {
        // Datos comprobados en el celular de Ismael el 15 nov 2026 (no inventados):
        /** Nombre interno de la app Yape. */
        const val PAQUETE_YAPE = "com.bcp.innovacxion.yapeapp"

        /** Nombre interno de la app Mensajes de Google (la que muestra los SMS en ese
         *  celular). Solo se usa si Android no dice cuál es la app de SMS del teléfono. */
        const val PAQUETE_MENSAJES = "com.google.android.apps.messaging"

        /** Nombre interno de la app Gmail. De ella solo se usa saber que avisó. */
        const val PAQUETE_GMAIL = "com.google.android.gm"

        /** Tras un pago, cuánto se espera a que el banco mande también el correo. */
        const val CORREO_DESPUES_MS = 3 * 60 * 1000L

        /** Tras un aviso de Gmail el correo ya está en el servidor: se revisa casi al instante,
         *  y se repasa una vez más por si todavía no aparecía. */
        private const val TRAS_GMAIL_MS = 1_000L
        private const val REPASO_TRAS_GMAIL_MS = 20_000L

        /** Número desde el que el Banco de la Nación manda sus SMS. */
        const val REMITENTE_BANCO_NACION = "20705"

        /** Nombre con el que este servicio escribe en el registro técnico de Android. */
        private const val ETIQUETA = "YupanaPayAvisos"
    }

    /** Android llama aquí cuando el servicio se conecta (al dar el permiso o al encender el
     *  celular). Se revisan los avisos que ya están en la barra, por si llegaron antes. */
    override fun onListenerConnected() {
        Log.i(ETIQUETA, "Servicio conectado: escuchando avisos de Yape y del 20705")
        escucharPantalla(true)
        try {
            val enLaBarra = activeNotifications ?: emptyArray()
            enLaBarra.forEach { revisar(it) }
            // Un correo que llegó mientras el servicio estaba apagado también cuenta.
            if (enLaBarra.any { it.packageName == PAQUETE_GMAIL }) RevisionPorAviso.pedir(this, TRAS_GMAIL_MS)
        } catch (error: Exception) {
            // Si Android no deja leerlas en este momento, se sigue con las que lleguen después.
        }
        // Si la pantalla se bloqueó con el servicio apagado, nadie tapó los montos: se hace ahora.
        try {
            if (!PreguntaEnNotificacion.aLaVista(this)) PreguntaEnNotificacion.ocultarDetalles(this)
        } catch (error: Exception) {
            Log.w(ETIQUETA, "No se pudieron tapar los avisos: ${error.javaClass.simpleName}")
        }
    }

    /** Android llama aquí si desconecta el servicio (por ejemplo, para ahorrar batería).
     *  Se le pide que lo vuelva a conectar, para no dejar de escuchar. */
    override fun onListenerDisconnected() {
        Log.i(ETIQUETA, "Servicio desconectado: se pide volver a conectarlo")
        escucharPantalla(false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                requestRebind(ComponentName(this, ServicioNotificaciones::class.java))
            } catch (error: Exception) {
                // Si no se puede ahora, Android lo reconecta al reiniciar el celular.
            }
        }
    }

    override fun onDestroy() {
        escucharPantalla(false)
        super.onDestroy()
    }

    private fun escucharPantalla(si: Boolean) {
        if (si == escuchandoPantalla) return
        try {
            if (si) {
                val filtro = IntentFilter(Intent.ACTION_USER_PRESENT).apply {
                    addAction(Intent.ACTION_SCREEN_ON)
                    addAction(Intent.ACTION_SCREEN_OFF)
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    registerReceiver(alCambiarPantalla, filtro, Context.RECEIVER_NOT_EXPORTED)
                } else {
                    registerReceiver(alCambiarPantalla, filtro)
                }
                // Al conectarse, la pantalla puede estar ya encendida.
                val energia = getSystemService(Context.POWER_SERVICE) as PowerManager
                RevisionPorAviso.conPantalla(this, energia.isInteractive)
            } else {
                unregisterReceiver(alCambiarPantalla)
                RevisionPorAviso.conPantalla(this, false)
            }
            escuchandoPantalla = si
        } catch (error: Exception) {
            // Sin esto queda la revisión por aviso y la de cada 30 minutos.
        }
    }

    /** Android llama aquí cada vez que aparece una notificación de cualquier app. */
    override fun onNotificationPosted(notificacion: StatusBarNotification?) {
        if (notificacion == null) return
        // De Gmail solo importa que avisó: no se abre la notificación.
        if (notificacion.packageName == PAQUETE_GMAIL) {
            RevisionPorAviso.pedir(this, TRAS_GMAIL_MS)
            RevisionPorAviso.pedir(this, REPASO_TRAS_GMAIL_MS)
            return
        }
        revisar(notificacion)
    }

    private fun revisar(notificacion: StatusBarNotification) {
        val avisos = try {
            extraerAvisos(notificacion)
        } catch (error: Exception) {
            emptyList()
        }
        var hayNuevos = false
        for (aviso in avisos) {
            if (ColaDeAvisos.agregar(applicationContext, aviso)) {
                hayNuevos = true
                // En el registro técnico solo se anota de dónde vino, nunca lo que dice.
                Log.i(ETIQUETA, "Aviso nuevo en espera, de: ${aviso.fuente}")
            }
        }
        // Si la app está abierta, se le avisa para que los registre de inmediato.
        if (hayNuevos) {
            Handler(Looper.getMainLooper()).post { ActividadPrincipal.alLlegarAviso?.invoke() }
            // Con la app cerrada, se registra ya; y el correo del mismo pago (si la persona lo
            // encendió) se busca después.
            if (ActividadPrincipal.canalAbierto == null) RevisionPorAviso.pedirPorPago(this)
            RevisionPorAviso.pedir(this, CORREO_DESPUES_MS)
        }
    }

    /** Saca los avisos que nos interesan de una notificación. Lista vacía = se ignora. */
    private fun extraerAvisos(notificacion: StatusBarNotification): List<Aviso> {
        val paquete = notificacion.packageName
        // Cada celular puede tener una app de SMS distinta (Mensajes de Google, la de
        // Samsung…). Se le pregunta a Android cuál es la de ESTE teléfono; saberlo no
        // necesita ningún permiso ni deja leer los SMS.
        val appDeSms = try {
            Telephony.Sms.getDefaultSmsPackage(applicationContext)
        } catch (error: Exception) {
            null
        } ?: PAQUETE_MENSAJES
        // Lo primero: si no es Yape ni la app de SMS, no se mira nada más.
        if (paquete != PAQUETE_YAPE && paquete != appDeSms) return emptyList()
        // Con el permiso de SMS, el mensaje ya llega completo por ReceptorDeSms. Leerlo otra vez
        // desde la notificación lo anotaría dos veces.
        if (paquete != PAQUETE_YAPE && ReceptorDeSms.activo(applicationContext)) return emptyList()

        val datos = notificacion.notification ?: return emptyList()
        // Cuando hay varias notificaciones de una app, Android agrega un "resumen" del grupo
        // que no trae un aviso propio. Se salta para no registrar nada dos veces.
        if (datos.flags and Notification.FLAG_GROUP_SUMMARY != 0) return emptyList()

        val extras = datos.extras ?: return emptyList()
        val titulo = (extras.getCharSequence(Notification.EXTRA_TITLE) ?: "").toString().trim()
        // El texto largo (cuando la notificación se despliega) viene completo; el corto sirve
        // si no hay largo.
        val texto = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?: extras.getCharSequence(Notification.EXTRA_TEXT) ?: "").toString().trim()
        val idBase = "${notificacion.key}|${datos.`when`}"

        if (paquete == PAQUETE_YAPE) {
            if (texto.isEmpty()) return emptyList()
            return listOf(Aviso(idBase, "yape", titulo, texto, notificacion.postTime))
        }

        // App Mensajes: solo la conversación con el 20705. Cualquier otro SMS se ignora.
        val conversacion = (extras.getCharSequence(Notification.EXTRA_CONVERSATION_TITLE) ?: "").toString().trim()
        if (titulo != REMITENTE_BANCO_NACION && conversacion != REMITENTE_BANCO_NACION) return emptyList()

        // Si llegan varios SMS seguidos, Mensajes los junta en una sola notificación con la
        // lista de mensajes. Se toma cada uno por separado, con su propia hora.
        val mensajes = extras.getParcelableArray(Notification.EXTRA_MESSAGES)
        val avisos = mutableListOf<Aviso>()
        if (mensajes != null) {
            for (mensaje in mensajes) {
                val bolsa = mensaje as? Bundle ?: continue
                val cuerpo = (bolsa.getCharSequence("text") ?: "").toString().trim()
                val hora = bolsa.getLong("time", notificacion.postTime)
                if (cuerpo.isEmpty()) continue
                avisos.add(Aviso("sms|$REMITENTE_BANCO_NACION|$hora|${cuerpo.hashCode()}", "bancoNacion", titulo, cuerpo, hora))
            }
        }
        if (avisos.isEmpty() && texto.isNotEmpty()) {
            avisos.add(Aviso(idBase, "bancoNacion", titulo, texto, notificacion.postTime))
        }
        return avisos
    }
}
