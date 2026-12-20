// Qué hace: DECIDE qué hacer con un SMS que acaba de llegar. Mira primero quién lo envió: si no
//           es un banco de la lista, se descarta sin leer el texto. Si lo es, une sus partes
//           (un SMS largo llega cortado) y arma el aviso. No usa Android, para poder probarlo.
// Lenguaje: Kotlin.
package pe.yupanapay.yupanapay

object SmsEntrante {
    /** Números que mandan SMS de bancos y el nombre de la fuente que usa la parte en Dart.
     *  Solo números comprobados con un mensaje real, nunca supuestos. */
    private val BANCOS = mapOf("20705" to "bancoNacion")

    /** El número sin espacios ni guiones: algunos celulares lo muestran separado. */
    private fun limpio(remitente: String?) = remitente?.filter { !it.isWhitespace() && it != '-' } ?: ""

    /** De qué banco es este número, o null si no interesa. Se compara el número COMPLETO: uno
     *  que solo contenga "20705" no es el banco. */
    fun fuenteDe(remitente: String?): String? = BANCOS[limpio(remitente)]

    /**
     * El aviso listo para la lista de espera, o null si hay que ignorar el mensaje.
     * - [partes]: se pide recién después de aceptar el remitente; por eso es una función.
     * - [cuando]: la hora que puso la red, no la de llegada. Si Android entrega dos veces el
     *   mismo SMS, el identificador sale igual y no se registra otra vez.
     */
    fun aviso(remitente: String?, cuando: Long, partes: () -> List<String?>): Aviso? {
        val fuente = fuenteDe(remitente) ?: return null
        // Sin separador: el banco ya puso sus espacios, y uno de más haría fallar al lector.
        val texto = partes().filterNotNull().joinToString("")
        if (texto.isBlank()) return null
        val numero = limpio(remitente)
        return Aviso("smsDirecto|$numero|$cuando|${texto.hashCode()}", fuente, numero, texto, cuando)
    }
}
