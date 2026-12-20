// Qué hace: configura cómo se arma la app para Android (nombre interno, versión y firma).
//           La versión final se firma con la llave propia de YupanaPay, que se lee de
//           android/key.properties. Ese archivo y la llave NUNCA se suben a GitHub.
// Lenguaje: Kotlin (archivo de configuración de Gradle).
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Datos de la llave de firma. Si el archivo no existe (por ejemplo, en la computadora de
// otra persona), la versión final se firma con la llave de prueba y solo sirve para probar.
val datosDeLaLlave = Properties()
val archivoDeLaLlave = rootProject.file("key.properties")
val hayLlavePropia = archivoDeLaLlave.exists()
if (hayLlavePropia) {
    archivoDeLaLlave.inputStream().use { datosDeLaLlave.load(it) }
}

// Copia de prueba: instala la app AL LADO de la YupanaPay de verdad, como una app aparte con
// sus propios datos, para probar cambios sin arriesgar los movimientos reales. Se activa solo
// en la computadora que agregue esta línea a android/local.properties (no se sube a GitHub):
//   yupanapay.copiaDePrueba=true
// Sin esa línea, la app se arma como siempre.
val ajustesDeEstaPc = Properties()
val archivoDeAjustesDeEstaPc = rootProject.file("local.properties")
if (archivoDeAjustesDeEstaPc.exists()) {
    archivoDeAjustesDeEstaPc.inputStream().use { ajustesDeEstaPc.load(it) }
}
val esCopiaDePrueba = ajustesDeEstaPc.getProperty("yupanapay.copiaDePrueba") == "true"
if (esCopiaDePrueba && hayLlavePropia) {
    throw GradleException(
        "Esta computadora tiene la llave de firma definitiva y la copia de prueba activada. " +
            "Quita yupanapay.copiaDePrueba de android/local.properties para armar la app de verdad."
    )
}

// Leer el SMS del banco cuando llega: la app normal NO pide ese permiso. Para armar la variante
// que sí lo pide, se agrega esta línea a android/local.properties (no se sube a GitHub):
//   yupanapay.leerSms=true
val leeSms = ajustesDeEstaPc.getProperty("yupanapay.leerSms") == "true"

android {
    namespace = "pe.yupanapay.yupanapay"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Identificador definitivo, decidido por Ismael el 16 nov 2026. No cambiarlo nunca:
        // para Android, otro identificador es otra app.
        applicationId = "pe.yupanapay.yupanapay"
        if (esCopiaDePrueba) applicationIdSuffix = ".prueba"
        manifestPlaceholders["nombreDeLaApp"] = if (esCopiaDePrueba) "YupanaPay prueba" else "YupanaPay"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hayLlavePropia) {
            create("definitiva") {
                keyAlias = datosDeLaLlave.getProperty("keyAlias")
                keyPassword = datosDeLaLlave.getProperty("keyPassword")
                storeFile = file(datosDeLaLlave.getProperty("storeFile"))
                storePassword = datosDeLaLlave.getProperty("storePassword")
            }
        }
    }

    if (leeSms) {
        // Se suma un manifiesto con el permiso y el receptor. El de "debug" y "profile" solo
        // pide internet, que el principal ya pide: por eso se puede reemplazar.
        for (tipo in listOf("debug", "profile", "release")) {
            sourceSets.maybeCreate(tipo).manifest.srcFile("src/conSms/AndroidManifest.xml")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hayLlavePropia) "definitiva" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
