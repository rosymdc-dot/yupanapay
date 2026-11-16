// Qué hace: es la "ventana" de la app en Android. Además de mostrar la app (como antes),
//           abre un canal para que la parte en Dart pueda preguntar si tiene el permiso de
//           notificaciones, abrir los ajustes para darlo, y recoger los avisos en espera.
//           También puede ocultar el contenido de la app en capturas y en "apps recientes".
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Sigue siendo una FlutterFragmentActivity: la huella (local_auth) lo necesita.
class ActividadPrincipal : FlutterFragmentActivity() {

    companion object {
        /** Lo que hay que hacer cuando llega un aviso y la app está abierta. Null si está cerrada. */
        @Volatile
        var alLlegarAviso: (() -> Unit)? = null

        private const val CANAL = "pe.yupanapay/avisos"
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
                "sinRestriccionDeBateria" -> {
                    // True si Android NO le aplica el ahorro de batería a esta app.
                    val energia = getSystemService(POWER_SERVICE) as PowerManager
                    resultado.success(energia.isIgnoringBatteryOptimizations(packageName))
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
                "leerAvisos" -> resultado.success(ColaDeAvisos.leer(applicationContext))
                "quitarAvisos" -> {
                    val ids = llamada.argument<List<String>>("ids") ?: emptyList()
                    ColaDeAvisos.quitar(applicationContext, ids)
                    resultado.success(null)
                }
                else -> resultado.notImplemented()
            }
        }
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
        super.onDestroy()
    }
}
