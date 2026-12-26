// Qué hace: es la "ventana" de la app en Android. Además de mostrar la app (como antes),
//           abre un canal para que la parte en Dart pueda preguntar si tiene el permiso de
//           notificaciones, abrir los ajustes para darlo, y recoger los avisos en espera.
//           También pide el permiso de SMS (solo en la variante que lo lleva) y puede ocultar el contenido de la app en capturas y en "apps recientes".
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.Manifest
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Sigue siendo una FlutterFragmentActivity: la huella (local_auth) lo necesita.
class ActividadPrincipal : FlutterFragmentActivity() {

    companion object {
        /** Lo que hay que hacer cuando llega un aviso y la app está abierta. Null si está cerrada. */
        @Volatile
        var alLlegarAviso: (() -> Unit)? = null

        /** Por dónde hablarle a la app abierta. Null si está cerrada. */
        var canalAbierto: MethodChannel? = null
            private set

        const val CANAL = "pe.yupanapay/avisos"

        /** Las únicas páginas de internet que la app puede abrir (en el navegador). */
        private val PAGINAS = mapOf(
            "verificacionEnDosPasos" to "https://myaccount.google.com/signinoptions/twosv",
            "contrasenasDeAplicacion" to "https://myaccount.google.com/apppasswords",
        )
    }

    /** Quién espera la respuesta de la persona al permiso de SMS. */
    private var alResponderSms: MethodChannel.Result? = null
    private val pedirSms = registerForActivityResult(ActivityResultContracts.RequestPermission()) { dado ->
        alResponderSms?.success(dado)
        alResponderSms = null
    }

    /** Quién espera la respuesta al permiso de mostrar notificaciones (Android 13 o más). */
    private var alResponderNotificar: MethodChannel.Result? = null
    private val pedirNotificar = registerForActivityResult(ActivityResultContracts.RequestPermission()) {
        alResponderNotificar?.success(PreguntaEnNotificacion.puedeNotificar(this))
        alResponderNotificar = null
    }

    private fun componenteDelServicio() = ComponentName(this, ServicioNotificaciones::class.java)

    /** True si la persona le dio a YupanaPay el "acceso a notificaciones". */
    private fun tienePermiso(): Boolean {
        val activos = Settings.Secure.getString(contentResolver, "enabled_notification_listeners") ?: return false
        val nuestro = componenteDelServicio()
        return activos.split(":").any { ComponentName.unflattenFromString(it) == nuestro }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val canal = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL)
        canal.setMethodCallHandler { llamada, resultado ->
            when (llamada.method) {
                "tienePermiso" -> resultado.success(tienePermiso())
                "abrirAjustesDelPermiso" -> {
                    // Abre la pantalla de Android donde se activa o desactiva el permiso.
                    startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                    resultado.success(null)
                }
                "lecturaDeSms" -> resultado.success(
                    when {
                        !ReceptorDeSms.disponible(this) -> "noDisponible"
                        ReceptorDeSms.activo(this) -> "activa"
                        else -> "apagada"
                    },
                )
                "pedirPermisoDeNotificar" -> when {
                    PreguntaEnNotificacion.puedeNotificar(this) -> resultado.success(true)
                    // Antes de Android 13 no hay pregunta: se activan en los ajustes de la app.
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || alResponderNotificar != null ->
                        resultado.success(false)
                    else -> {
                        alResponderNotificar = resultado
                        pedirNotificar.launch(Manifest.permission.POST_NOTIFICATIONS)
                    }
                }
                "pedirPermisoDeSms" -> {
                    // Si ya hay una pregunta abierta, la segunda se responde con "no".
                    if (alResponderSms != null || !ReceptorDeSms.disponible(this)) {
                        resultado.success(false)
                    } else {
                        alResponderSms = resultado
                        pedirSms.launch(Manifest.permission.RECEIVE_SMS)
                    }
                }
                "sinRestriccionDeBateria" -> {
                    // True si Android NO le aplica el ahorro de batería a esta app.
                    val energia = getSystemService(POWER_SERVICE) as PowerManager
                    resultado.success(energia.isIgnoringBatteryOptimizations(packageName))
                }
                "abrirAjustesDeNotificaciones" -> {
                    // Los tipos de aviso de la app (en HONOR: banners y pantalla de bloqueo). Se
                    // crean antes, para que aparezcan aunque todavía no haya llegado ninguno.
                    PreguntaEnNotificacion.crearCanales(this)
                    startActivity(
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        } else {
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
                        },
                    )
                    resultado.success(null)
                }
                "abrirAjustesDeLaApp" -> {
                    // Abre "Información de la aplicación" de YupanaPay (ahí está "Batería").
                    startActivity(
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")),
                    )
                    resultado.success(null)
                }
                "ocultarContenido" -> {
                    // Con esta marca, Android no deja hacer capturas de la app y la muestra
                    // en blanco en la vista de apps recientes.
                    if (llamada.argument<Boolean>("activo") == true) {
                        window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    resultado.success(null)
                }
                "abrirPagina" -> {
                    val direccion = PAGINAS[llamada.argument<String>("pagina")]
                    resultado.success(
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(direccion!!)))
                            true
                        } catch (error: Exception) {
                            false // no hay navegador, o la página no es de la lista
                        },
                    )
                }
                // Si justo se estaba revisando el correo sin pantalla, espera a que suelte la
                // base de datos.
                "esperarTurno" -> MotorSinPantalla.parar { resultado.success(null) }
                else -> if (!atenderSinPantalla(applicationContext, llamada, resultado)) resultado.notImplemented()
            }
        }
        canalAbierto = canal
        RevisionPorAviso.alAbrirLaApp()
        alLlegarAviso = { canal.invokeMethod("avisosNuevos", null) }
        ColaDeAvisos.protegerLoGuardado(applicationContext)

        // Después de reinstalar la app, Android a veces no vuelve a conectar el servicio
        // aunque el permiso siga dado. Con esto se le pide que lo conecte.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && tienePermiso()) {
            try {
                NotificationListenerService.requestRebind(componenteDelServicio())
            } catch (error: Exception) {
                // No es grave: el servicio se conecta solo al reiniciar el celular.
            }
        }
    }

    override fun onDestroy() {
        alLlegarAviso = null
        canalAbierto = null
        super.onDestroy()
    }
}
