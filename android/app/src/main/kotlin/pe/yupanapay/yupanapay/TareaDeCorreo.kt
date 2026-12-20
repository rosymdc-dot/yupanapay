// Qué hace: revisa el correo cada cierto tiempo aunque la app esté cerrada. No se queda
//           encendida: Android la despierta cuando conviene (con internet y con batería),
//           trabaja unos segundos y se apaga. Usa el programador propio de Android.
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

class TareaDeCorreo : JobService() {

    companion object {
        private const val ID = 29

        /** Cada cuánto. Android puede tardar más para juntar tareas y cuidar la batería. */
        private const val CADA_MS = 30 * 60 * 1000L
        private const val LIMITE_MS = 60_000L

        /** Enciende o apaga la revisión. Si ya estaba encendida, no le cambia la hora. */
        fun programar(contexto: Context, activo: Boolean) {
            val programador = contexto.getSystemService(JOB_SCHEDULER_SERVICE) as JobScheduler
            if (!activo) return programador.cancel(ID)
            if (programador.getPendingJob(ID) != null) return
            val tarea = JobInfo.Builder(ID, ComponentName(contexto, TareaDeCorreo::class.java))
                .setPeriodic(CADA_MS)
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY) // sin internet, ni se despierta
                .setPersisted(true) // sigue después de reiniciar el celular
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) tarea.setRequiresBatteryNotLow(true)
            programador.schedule(tarea.build())
        }
    }

    private val reloj = Handler(Looper.getMainLooper())

    /** True cuando ya se cerró esta vuelta (o Android la detuvo): no se avisa dos veces. */
    private var termino = false

    override fun onStartJob(datos: JobParameters): Boolean {
        termino = false
        val terminar = {
            if (!termino) {
                termino = true
                reloj.removeCallbacksAndMessages(null)
                jobFinished(datos, false)
            }
        }
        val appAbierta = ActividadPrincipal.canalAbierto
        if (appAbierta == null) {
            MotorSinPantalla.trabajar(this, terminar)
        } else {
            // La app sigue viva detrás de otra: revisa ella misma, sin encender nada más.
            reloj.postDelayed(terminar, LIMITE_MS)
            appAbierta.invokeMethod("revisarTodo", null, object : MethodChannel.Result {
                override fun success(resultado: Any?) = terminar()
                override fun error(codigo: String, mensaje: String?, detalle: Any?) = terminar()
                override fun notImplemented() = terminar()
            })
        }
        return true
    }

    /** Android pide parar (por ejemplo, se fue el internet). La próxima vez sigue donde quedó. */
    override fun onStopJob(datos: JobParameters): Boolean {
        termino = true
        reloj.removeCallbacksAndMessages(null)
        MotorSinPantalla.parar {}
        return false
    }
}
