// Qué hace: RECIBE el SMS en el momento en que llega y, si es de un banco, lo deja en la lista de
//           espera cifrada. Hace falta porque Android 15 o más nuevo oculta el texto de algunos
//           avisos del banco. No puede leer los SMS anteriores: ese permiso no se pide.
//           Solo funciona en la variante con permiso de SMS (src/conSms/AndroidManifest.xml).
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.provider.Telephony
import android.util.Log

class ReceptorDeSms : BroadcastReceiver() {

    companion object {
        /** True si esta app se armó con el permiso de SMS (la normal no lo lleva). */
        fun disponible(contexto: Context): Boolean = try {
            contexto.packageManager
                .getPackageInfo(contexto.packageName, PackageManager.GET_PERMISSIONS)
                .requestedPermissions?.contains(Manifest.permission.RECEIVE_SMS) == true
        } catch (error: PackageManager.NameNotFoundException) {
            false
        }

        /** True si la persona dio el permiso. Ese permiso es el interruptor: no hay otro. */
        fun activo(contexto: Context): Boolean =
            contexto.checkSelfPermission(Manifest.permission.RECEIVE_SMS) == PackageManager.PERMISSION_GRANTED
    }

    /** Con la app cerrada, lo registra ya; y revisa el correo (si está encendido) cuando ya
     *  debió llegar. */
    private fun avisarRevision(contexto: Context) {
        if (ActividadPrincipal.canalAbierto == null) RevisionPorAviso.pedirPorPago(contexto)
        RevisionPorAviso.pedir(contexto, ServicioNotificaciones.CORREO_DESPUES_MS)
    }

    override fun onReceive(contexto: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        try {
            val partes = Telephony.Sms.Intents.getMessagesFromIntent(intent)
            val primera = partes?.firstOrNull() ?: return
            val aviso = SmsEntrante.aviso(primera.originatingAddress, primera.timestampMillis) {
                partes.map { it?.displayMessageBody }
            } ?: return
            if (ColaDeAvisos.agregar(contexto.applicationContext, aviso)) {
                ActividadPrincipal.alLlegarAviso?.invoke()
                avisarRevision(contexto)
            }
        } catch (error: Exception) {
            // Se anota que falló, nunca lo que decía el mensaje.
            Log.w("YupanaPayAvisos", "No se pudo recibir un SMS del banco: ${error.javaClass.simpleName}")
        }
    }
}
