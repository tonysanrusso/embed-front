import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// La firma definitiva. `android/key.properties` (fuera de git) dice dónde está la clave y su
// contraseña; cómo se crea está en el README. Todas las versiones tienen que ir firmadas con
// la misma clave: Android no deja actualizar una app si cambia.
val releaseKeyFile = rootProject.file("key.properties")
val releaseKey = Properties().apply {
    if (releaseKeyFile.exists()) releaseKeyFile.inputStream().use { load(it) }
}

android {
    namespace = "com.embed.embed_staff"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.embed.app"
        // Esquema por el que el navegador devuelve el control a la app tras identificarse
        // en Keycloak. Coincide con la redirección del cliente `embed-app` en el realm y
        // con KeycloakIdentityProvider.
        manifestPlaceholders["oidcRedirectScheme"] = "com.embed.app"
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
        create("release") {
            // Un solo fichero de clave con una sola contraseña (PKCS12): vale para los dos.
            storeFile = releaseKey.getProperty("storeFile")?.let { file(it) }
            storePassword = releaseKey.getProperty("storePassword")
            keyAlias = releaseKey.getProperty("keyAlias")
            keyPassword = releaseKey.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

// Sin la clave no se compila la versión definitiva: mejor parar aquí que repartir una APK
// sin firmar o firmada con la clave de pruebas. La de depuración no la necesita.
gradle.taskGraph.whenReady {
    val buildsRelease = allTasks.any { it.project == project && it.name == "packageRelease" }
    if (buildsRelease && releaseKey.getProperty("storePassword").isNullOrBlank()) {
        throw GradleException(
            "Falta la clave de firma: rellena ${releaseKeyFile.path} (ver README, «La app de la tablet»).",
        )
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
