// Qué hace: revisa el correo (y los avisos en espera) EN EL MOMENTO en que pasa algo que lo
//           justifica, aunque la app esté cerrada: llega un correo a Gmail, llega un aviso de
//           Yape o un SMS del banco, o la persona desbloquea el celular. Además, con la pantalla
//           encendida mira cada minuto. Así no depende solo de la revisión cada 30 minutos, que
//           algunos celulares (HONOR, Huawei) atrasan, ni de que Gmail avise.
//           El correo se revisa solo si "Revisar con la app cerrada" está encendido. Un aviso de
//           pago (Yape o SMS) se anota siempre: para eso no hace falta tener correo.
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.job.JobScheduler
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import io.flutter.plugin.common.MethodChannel
import java.util.TreeSet

/** Todo aquí corre en el hilo principal de Android: por eso no hacen falta candados. */
object RevisionPorAviso {
    /** Entre una revisión y la siguiente, como mínimo. Diez correos seguidos = una revisión. */
    private const val ENTRE_REVISIONES_MS = 15_000L

    /** Al desbloquear el celular solo se revisa si la última fue hace más que esto. */
    private const val AL_DESBLOQUEAR_MS = 15 * 60 * 1000L

    /** Con la pantalla encendida se mira el correo cada tanto: un Yape que uno paga no avisa, y
     *  no siempre avisa Gmail. Decidido por Patrick el 23 dic 2026. */
    private const val CADA_CON_PANTALLA_MS = 60_000L

    /** Lo máximo que el celular se mantiene despierto por una revisión. */
    private const val DESPIERTO_MAX_MS = 75_000L

    /** Desde cuánto una espera se le encarga a la alarma de Android y no a este proceso:
     *  así sobrevive si Android cierra la app, y el celular no queda despierto esperando. */
    private const val CON_ALARMA_DESDE_MS = 30_000L

    private val reloj = Handler(Looper.getMainLooper())

    /** Aparte de [reloj], que se vacía cada vez que se reprograma un pedido. */
    private val latido = Handler(Looper.getMainLooper())

    /** Momentos pedidos (en el reloj de Android que no cuenta el sueño), sin repetir. */
    private val pedidos = TreeSet<Long>()
    private var ultima = 0L
    private var trabajando = false

    /** True si la parte en Dart vio apagados Yape y el banco en Registro automático: un aviso no
     *  tendría nada que anotar y no vale la pena encender el motor. Solo en memoria: esos
     *  interruptores se mueven dentro de la app, y al abrirla se olvida. */
    private var nadaQueAnotar = false
    private var despierto: PowerManager.WakeLock? = null

    /** True si la persona encendió "Revisar con la app cerrada" (la tarea está programada). */
    fun encendida(contexto: Context): Boolean = try {
        val programador = contexto.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
        programador.getPendingJob(TareaDeCorreo.ID) != null
    } catch (error: Exception) {
        false
    }

    /** La llama el motor sin pantalla. Si la app ya se está abriendo, manda ella. */
    fun anotarQueNoHayNada() {
        nadaQueAnotar = ActividadPrincipal.canalAbierto == null
    }

    /** Se llama al abrir la app: ahí se pueden mover los interruptores. */
    fun alAbrirLaApp() {
        nadaQueAnotar = false
    }

    /** Pide revisar el CORREO dentro de [enMs]: no hace nada si la persona no lo encendió. */
    fun pedir(contexto: Context, enMs: Long = 0L) {
        if (encendida(contexto)) programar(contexto.applicationContext, enMs)
    }

    /** Pide anotar YA un aviso de pago que está en espera, tenga o no correo la persona. Si el
     *  correo está apagado, la parte en Dart no lo toca (ver segundo_plano.dart). */
    fun pedirPorPago(contexto: Context) {
        if (!nadaQueAnotar) programar(contexto.applicationContext, 0L)
    }

    /** Varias peticiones cercanas se juntan en una. */
    private fun programar(app: Context, enMs: Long) {
        if (enMs >= CON_ALARMA_DESDE_MS) return programarAlarma(app, enMs)
        // Espera corta: el procesador sigue despierto hasta que termine (o como mucho esto).
        despertar(app, enMs + DESPIERTO_MAX_MS)
        pedidos += SystemClock.elapsedRealtime() + enMs
        programarSiguiente(app)
    }

    /** Al desbloquear: solo si hace rato que no se revisa. */
    fun alDesbloquear(contexto: Context) {
        if (ultima == 0L || SystemClock.elapsedRealtime() - ultima > AL_DESBLOQUEAR_MS) pedir(contexto)
    }

    /** Se llama al encender y apagar la pantalla: empieza o deja de mirar cada minuto. No mira
     *  con el ahorro de batería puesto (la persona pidió gastar menos) ni sin internet (la
     *  revisión solo gastaría batería para fallar). */
    fun conPantalla(contexto: Context, encendida: Boolean) {
        latido.removeCallbacksAndMessages(null)
        if (!encendida) return
        val app = contexto.applicationContext
        val cadaTanto = object : Runnable {
            override fun run() {
                val energia = app.getSystemService(Context.POWER_SERVICE) as PowerManager
                if (!energia.isInteractive) return
                if (!energia.isPowerSaveMode && hayInternet(app)) pedir(app)
                latido.postDelayed(this, CADA_CON_PANTALLA_MS)
            }
        }
        latido.postDelayed(cadaTanto, CADA_CON_PANTALLA_MS)
    }

    private fun hayInternet(app: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        return try {
            val redes = app.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
            val red = redes.activeNetwork ?: return false
            redes.getNetworkCapabilities(red)?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) == true
        } catch (error: Exception) {
            true // ante la duda, se revisa
        }
    }

    private fun programarSiguiente(app: Context) {
        if (trabajando) return // al terminar se mira lo que quedó pendiente
        val primero = pedidos.firstOrNull() ?: return soltar()
        val cuando = maxOf(primero, ultima + ENTRE_REVISIONES_MS)
        reloj.removeCallbacksAndMessages(null)
        reloj.postDelayed({ revisar(app) }, maxOf(0L, cuando - SystemClock.elapsedRealtime()))
    }

    private fun revisar(app: Context) {
        val ahora = SystemClock.elapsedRealtime()
        // Todo lo pedido hasta ahora queda cubierto por esta revisión.
        pedidos.headSet(ahora, true).clear()
        trabajando = true
        ultima = ahora
        // Pudo esperar a que terminara otra: se renueva el tiempo despierto, siempre con tope.
        despertar(app, DESPIERTO_MAX_MS)
        val listo = {
            trabajando = false
            programarSiguiente(app)
        }
        val appAbierta = ActividadPrincipal.canalAbierto
        if (appAbierta == null) {
            MotorSinPantalla.trabajar(app, listo)
            return
        }
        // La app sigue viva: revisa ella misma, sin encender otro motor.
        var termino = false
        val terminar = {
            if (!termino) {
                termino = true
                listo()
            }
        }
        reloj.postDelayed(terminar, DESPIERTO_MAX_MS)
        appAbierta.invokeMethod("revisarTodo", null, object : MethodChannel.Result {
            override fun success(resultado: Any?) = terminar()
            override fun error(codigo: String, mensaje: String?, detalle: Any?) = terminar()
            override fun notImplemented() = terminar()
        })
    }

    /** Un solo candado de "no dormir" para todo: pedir otra vez solo le renueva el tiempo. */
    private fun despertar(app: Context, ms: Long) {
        try {
            val candado = despierto ?: (app.getSystemService(Context.POWER_SERVICE) as PowerManager)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "YupanaPay:revisarCorreo")
                .apply { setReferenceCounted(false) }
                .also { despierto = it }
            candado.acquire(ms)
        } catch (error: Exception) {
            // Sin esto la revisión igual ocurre, solo que quizá cuando el celular despierte.
        }
    }

    /** Sin nada pendiente, el celular puede volver a dormir de inmediato. */
    private fun soltar() {
        try {
            despierto?.takeIf { it.isHeld }?.release()
        } catch (error: Exception) {
            // Ya se había soltado por tiempo.
        }
    }

    /** Una sola alarma: si llega otro pago antes, la nueva reemplaza a la anterior. */
    private fun programarAlarma(app: Context, enMs: Long) {
        try {
            val alarmas = app.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val cuando = SystemClock.elapsedRealtime() + enMs
            val accion = PendingIntent.getBroadcast(
                app, 0, Intent(app, AlarmaDeRevision::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmas.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, cuando, accion)
            } else {
                alarmas.set(AlarmManager.ELAPSED_REALTIME_WAKEUP, cuando, accion)
            }
        } catch (error: Exception) {
            // Queda la revisión de cada 30 minutos.
        }
    }
}

/** Android la llama cuando suena la alarma de [RevisionPorAviso]: revisa en ese momento. */
class AlarmaDeRevision : BroadcastReceiver() {
    override fun onReceive(contexto: Context, intent: Intent) {
        RevisionPorAviso.pedir(contexto)
    }
}
