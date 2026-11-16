// Qué hace: guarda en el celular, en una lista de espera, los avisos de Yape y del Banco de
//           la Nación que van llegando, hasta que la app (la parte en Dart) los recoge y los
//           registra. Así no se pierde ninguno aunque la app esté cerrada. La lista se
//           guarda CIFRADA (ver CifradoLocal.kt).
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/** Un aviso tal como llegó: de quién es, qué dice y cuándo llegó. */
data class Aviso(
    /** Identificador único de este aviso, para no registrarlo dos veces. */
    val id: String,
    /** "yape" o "bancoNacion" (los mismos nombres que usa la parte en Dart). */
    val fuente: String,
    val titulo: String,
    val texto: String,
    /** Momento en que llegó, en milisegundos. */
    val cuando: Long,
)

object ColaDeAvisos {
    // Archivo privado de la app: otras apps no pueden leerlo, y no entra en copias de
    // seguridad (allowBackup="false"). Además va cifrado con una llave que solo tiene este
    // celular. Cada aviso se borra apenas la app lo registra.
    private const val ARCHIVO = "avisos_pendientes"
    private const val CLAVE = "cola"

    /** Si la app no se abre en mucho tiempo, se conservan solo los últimos. */
    private const val MAXIMO = 300

    private fun leerJson(contexto: Context): JSONArray {
        val guardado = contexto.getSharedPreferences(ARCHIVO, Context.MODE_PRIVATE).getString(CLAVE, null)
            ?: return JSONArray()
        return try {
            if (guardado.startsWith(CifradoLocal.MARCA)) {
                // Si no se puede descifrar (por ejemplo, se perdió la llave), se empieza de cero.
                JSONArray(CifradoLocal.descifrar(guardado) ?: "[]")
            } else {
                // Lista guardada por una versión anterior, sin cifrar: se lee una última vez
                // y queda cifrada apenas se vuelva a guardar.
                JSONArray(guardado)
            }
        } catch (error: Exception) {
            JSONArray()
        }
    }

    private fun guardarJson(contexto: Context, cola: JSONArray) {
        val preferencias = contexto.getSharedPreferences(ARCHIVO, Context.MODE_PRIVATE).edit()
        if (cola.length() == 0) {
            // Sin avisos en espera no se guarda nada.
            preferencias.remove(CLAVE).apply()
            return
        }
        try {
            preferencias.putString(CLAVE, CifradoLocal.cifrar(cola.toString())).apply()
        } catch (error: Exception) {
            // Si el celular no puede cifrar, es preferible perder el aviso (la persona lo
            // puede anotar a mano) que dejar su texto guardado sin proteger.
            preferencias.remove(CLAVE).apply()
        }
    }

    /** Vuelve a guardar, ya cifrada, una lista que una versión anterior dejó sin cifrar. */
    @Synchronized
    fun protegerLoGuardado(contexto: Context) {
        val guardado = contexto.getSharedPreferences(ARCHIVO, Context.MODE_PRIVATE).getString(CLAVE, null) ?: return
        if (!guardado.startsWith(CifradoLocal.MARCA)) guardarJson(contexto, leerJson(contexto))
    }

    /** Agrega un aviso. Devuelve false si ya estaba en la cola (no lo repite). */
    @Synchronized
    fun agregar(contexto: Context, aviso: Aviso): Boolean {
        val cola = leerJson(contexto)
        for (i in 0 until cola.length()) {
            if (cola.getJSONObject(i).optString("id") == aviso.id) return false
        }
        cola.put(
            JSONObject()
                .put("id", aviso.id)
                .put("fuente", aviso.fuente)
                .put("titulo", aviso.titulo)
                .put("texto", aviso.texto)
                .put("cuando", aviso.cuando),
        )
        // Si se pasó del máximo, se quitan los más antiguos.
        val recortada = JSONArray()
        val desde = maxOf(0, cola.length() - MAXIMO)
        for (i in desde until cola.length()) recortada.put(cola.getJSONObject(i))
        guardarJson(contexto, recortada)
        return true
    }

    /** Devuelve los avisos en espera, sin borrarlos. */
    @Synchronized
    fun leer(contexto: Context): List<Map<String, Any>> {
        val cola = leerJson(contexto)
        val lista = mutableListOf<Map<String, Any>>()
        for (i in 0 until cola.length()) {
            val a = cola.getJSONObject(i)
            lista.add(
                mapOf(
                    "id" to a.optString("id"),
                    "fuente" to a.optString("fuente"),
                    "titulo" to a.optString("titulo"),
                    "texto" to a.optString("texto"),
                    "cuando" to a.optLong("cuando"),
                ),
            )
        }
        return lista
    }

    /** Borra de la cola los avisos que la app ya registró. */
    @Synchronized
    fun quitar(contexto: Context, ids: List<String>) {
        val cola = leerJson(contexto)
        val quedan = JSONArray()
        for (i in 0 until cola.length()) {
            val a = cola.getJSONObject(i)
            if (!ids.contains(a.optString("id"))) quedan.put(a)
        }
        guardarJson(contexto, quedan)
    }
}
