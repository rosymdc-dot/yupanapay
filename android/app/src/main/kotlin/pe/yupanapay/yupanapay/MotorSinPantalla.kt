// Qué hace: enciende la parte en Dart de la app SIN abrir la pantalla, para que revise lo que
//           llegó con la app cerrada, y la apaga apenas termina. Trabaja uno solo a la vez (lo
//           que se pida mientras tanto se hace en otra vuelta), y si la persona abre la app,
//           cede el turno.
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Todo aquí corre en el hilo principal de Android: por eso no hacen falta candados. */
object MotorSinPantalla {
    /** Más que esto y se apaga: así una conexión lenta no gasta batería. */
    private const val LIMITE_MS = 60_000L

    /** Cuánto se espera a que cierre la base de datos cuando se le pide parar. */
    private const val PARA_CERRAR_MS = 3_000L

    private val reloj = Handler(Looper.getMainLooper())
    private var motor: FlutterEngine? = null
    private var canal: MethodChannel? = null
    private val alTerminar = mutableListOf<() -> Unit>()

    /** Los que pidieron trabajo con el motor ya encendido. Lo suyo pudo llegar después de que se
     *  leyera la lista de espera, así que necesitan otra vuelta. Todos juntos hacen una sola. */
    private val paraOtraVuelta = mutableListOf<() -> Unit>()
    private var app: Context? = null
    private var inicio = 0L
    private var dartTermino = false

    /** Hace una revisión completa y llama a [listo] al terminar. Si ya hay una en marcha, hace
     *  otra después de esa. */
    fun trabajar(contexto: Context, listo: () -> Unit) {
        if (motor != null) {
            paraOtraVuelta += listo
            return
        }
        alTerminar += listo
        val app = contexto.applicationContext
        this.app = app
        inicio = System.currentTimeMillis()
        dartTermino = false
        val nuevo = try {
            FlutterEngine(app)
        } catch (error: Exception) {
            return apagar() // sin motor no hay nada que hacer; la tarea igual se cierra
        }
        motor = nuevo
        canal = MethodChannel(nuevo.dartExecutor.binaryMessenger, ActividadPrincipal.CANAL).apply {
            setMethodCallHandler { llamada, resultado ->
                if (llamada.method == "termine") {
                    dartTermino = true
                    resultado.success(null)
                    reloj.post(::apagar)
                } else if (llamada.method == "nadaQueAnotar") {
                    RevisionPorAviso.anotarQueNoHayNada()
                    resultado.success(null)
                } else if (!atenderSinPantalla(app, llamada, resultado)) {
                    resultado.notImplemented()
                }
            }
        }
        try {
            nuevo.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(
                    FlutterInjector.instance().flutterLoader().findAppBundlePath(),
                    "package:yupanapay/segundo_plano.dart",
                    "revisarSinPantalla",
                ),
            )
        } catch (error: Exception) {
            return apagar()
        }
        reloj.postDelayed(::pararPorTiempo, LIMITE_MS)
    }

    /** Pide que pare y llama a [listo] cuando la base de datos ya quedó libre. */
    fun parar(listo: () -> Unit) {
        if (motor == null) return listo()
        alTerminar += listo
        canal?.invokeMethod("para", null)
        reloj.postDelayed(::apagar, PARA_CERRAR_MS)
    }

    private fun pararPorTiempo() = parar {}

    /** Solo en la versión de prueba: cuándo trabajó, cuánto tardó y si terminó bien. Sin datos. */
    private fun anotarParaPruebas() {
        val contexto = app ?: return
        if (contexto.applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE == 0) return
        val ms = System.currentTimeMillis() - inicio
        java.io.File(contexto.filesDir, "ultima_revision_sin_pantalla.txt")
            .writeText("$inicio ${ms}ms ${if (dartTermino) "termino" else "detenido"}\n")
    }

    private fun apagar() {
        reloj.removeCallbacksAndMessages(null)
        if (motor != null) {
            try {
                anotarParaPruebas()
            } catch (error: Exception) {
                // Es solo para las pruebas: no debe impedir que el motor se apague.
            }
        }
        motor?.destroy()
        motor = null
        canal = null
        val pendientes = alTerminar.toList()
        alTerminar.clear()
        val siguientes = paraOtraVuelta.toList()
        paraOtraVuelta.clear()
        pendientes.forEach { it() }
        if (siguientes.isEmpty()) return
        // La otra vuelta usa un motor nuevo, con su propio límite de tiempo. No se repite sola:
        // hace falta que alguien vuelva a pedir. Si la persona abrió la app, lo hace la app.
        val avisar = { siguientes.forEach { it() } }
        val contexto = app
        if (contexto == null || ActividadPrincipal.canalAbierto != null) avisar() else trabajar(contexto, avisar)
    }
}

/**
 * Los pedidos de Dart que no necesitan una pantalla. Los usan la app abierta y el motor sin
 * pantalla. Devuelve false si el pedido no es de estos.
 */
fun atenderSinPantalla(contexto: Context, llamada: MethodCall, resultado: MethodChannel.Result): Boolean {
    when (llamada.method) {
        "leerAvisos" -> resultado.success(ColaDeAvisos.leer(contexto))
        "quitarAvisos" -> {
            ColaDeAvisos.quitar(contexto, llamada.argument<List<String>>("ids") ?: emptyList())
            resultado.success(null)
        }
        "puedeNotificar" -> resultado.success(PreguntaEnNotificacion.puedeNotificar(contexto))
        "mostrarPregunta" -> {
            PreguntaEnNotificacion.mostrar(contexto, llamada.arguments as? Map<*, *> ?: emptyMap<Any, Any>())
            resultado.success(null)
        }
        "quitarPregunta" -> {
            llamada.argument<String>("id")?.let { PreguntaEnNotificacion.quitar(contexto, it) }
            resultado.success(null)
        }
        "leerRespuestas" -> resultado.success(PreguntaEnNotificacion.leerRespuestas(contexto))
        "quitarRespuestas" -> {
            PreguntaEnNotificacion.quitarRespuestas(contexto, llamada.argument<List<String>>("ids") ?: emptyList())
            resultado.success(null)
        }
        "programarCorreo" -> {
            TareaDeCorreo.programar(contexto, llamada.argument<Boolean>("activo") == true)
            resultado.success(null)
        }
        else -> return false
    }
    return true
}
