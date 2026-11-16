// Qué hace: CIFRA y descifra textos que la parte nativa guarda en el celular (hoy, la lista de
//           espera de avisos). La llave vive en el "almacén de llaves" de Android: nunca sale
//           del celular y ninguna otra app puede usarla. Sin esa llave el texto guardado no
//           se puede leer.
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

object CifradoLocal {
    private const val ALMACEN = "AndroidKeyStore"
    private const val NOMBRE_DE_LA_LLAVE = "yupanapay_cola_de_avisos"
    private const val METODO = "AES/GCM/NoPadding"

    /** Marca al inicio de un texto cifrado, para distinguirlo de uno guardado antes sin cifrar. */
    const val MARCA = "c1:"

    /** Tamaño, en bytes, del número al azar que acompaña a cada texto cifrado. */
    private const val TAMANO_DEL_INICIO = 12

    /** Devuelve la llave; la crea la primera vez. */
    private fun llave(): SecretKey {
        val almacen = KeyStore.getInstance(ALMACEN).apply { load(null) }
        (almacen.getKey(NOMBRE_DE_LA_LLAVE, null) as? SecretKey)?.let { return it }
        val generador = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ALMACEN)
        generador.init(
            KeyGenParameterSpec.Builder(
                NOMBRE_DE_LA_LLAVE,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return generador.generateKey()
    }

    /** Cifra [texto]. El resultado empieza con [MARCA]. */
    fun cifrar(texto: String): String {
        val cifrador = Cipher.getInstance(METODO)
        cifrador.init(Cipher.ENCRYPT_MODE, llave())
        val cifrado = cifrador.doFinal(texto.toByteArray(Charsets.UTF_8))
        return MARCA + Base64.encodeToString(cifrador.iv + cifrado, Base64.NO_WRAP)
    }

    /** Descifra lo que devolvió [cifrar]. Devuelve null si no se puede (llave perdida o texto dañado). */
    fun descifrar(guardado: String): String? {
        if (!guardado.startsWith(MARCA)) return null
        return try {
            val bytes = Base64.decode(guardado.substring(MARCA.length), Base64.NO_WRAP)
            val cifrador = Cipher.getInstance(METODO)
            cifrador.init(
                Cipher.DECRYPT_MODE,
                llave(),
                GCMParameterSpec(128, bytes, 0, TAMANO_DEL_INICIO),
            )
            String(cifrador.doFinal(bytes, TAMANO_DEL_INICIO, bytes.size - TAMANO_DEL_INICIO), Charsets.UTF_8)
        } catch (error: Exception) {
            null
        }
    }
}
