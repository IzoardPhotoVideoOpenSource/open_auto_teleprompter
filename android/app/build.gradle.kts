import java.io.File
import java.security.KeyStore
import java.security.PrivateKey

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// Explicit, portable signing inputs. No credential is required to configure
// the project or to build a normal debug APK.
val releaseStorePath = providers.environmentVariable("OPEN_AUTOTELEPROMPTER_KEYSTORE")
val releaseStorePassword = providers.environmentVariable("OPEN_AUTOTELEPROMPTER_KEYSTORE_PASSWORD")
val releaseKeyAlias = providers.environmentVariable("OPEN_AUTOTELEPROMPTER_KEY_ALIAS")

android {
    namespace = "com.izoardphoto.openautoteleprompter"

    // permission_handler_android 14.1.1 requires API 37 at compile time.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.izoardphoto.openautoteleprompter"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeType = "PKCS12"
            storeFile = releaseStorePath.orNull
                ?.takeIf { it.isNotBlank() }
                ?.let { File(it) }
                ?.takeIf { it.isAbsolute }
            storePassword = releaseStorePassword.orNull
            keyAlias = releaseKeyAlias.orNull
            keyPassword = releaseStorePassword.orNull
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // Strip development-only Android logging during release optimisation.
            proguardFiles("proguard-rules.pro")
        }
    }
}

// An incomplete Android signing config can otherwise result in unsigned
// packaging. Require credentials on the release task graph, not on debug
// builds or IDE project sync. The check has no outputs and runs every time.
val validateReleaseSigningCredentials = tasks.register("validateReleaseSigningCredentials") {
    group = "verification"
    description = "Validate externally supplied PKCS12 release signing credentials."
    notCompatibleWithConfigurationCache("Release signing uses external credentials.")
    doLast {
        val path = System.getenv("OPEN_AUTOTELEPROMPTER_KEYSTORE")
        val password = System.getenv("OPEN_AUTOTELEPROMPTER_KEYSTORE_PASSWORD")
        val alias = System.getenv("OPEN_AUTOTELEPROMPTER_KEY_ALIAS")
        val missing = listOf(
            "OPEN_AUTOTELEPROMPTER_KEYSTORE" to path,
            "OPEN_AUTOTELEPROMPTER_KEYSTORE_PASSWORD" to password,
            "OPEN_AUTOTELEPROMPTER_KEY_ALIAS" to alias,
        ).filter { (_, value) -> value.isNullOrBlank() }.map { (name, _) -> name }
        if (missing.isNotEmpty()) {
            throw GradleException("Release signing requires: " + missing.joinToString(", "))
        }

        val keystore = File(requireNotNull(path))
        if (!keystore.isAbsolute || !keystore.isFile || !keystore.canRead()) {
            throw GradleException("Release signing requires an absolute path to a readable PKCS12 keystore.")
        }
        val passwordChars = requireNotNull(password).toCharArray()
        try {
            val store = KeyStore.getInstance("PKCS12")
            keystore.inputStream().use { store.load(it, passwordChars) }
            if (store.getKey(requireNotNull(alias), passwordChars) !is PrivateKey ||
                store.getCertificate(alias) == null
            ) {
                throw GradleException("Release signing requires a private key and certificate for the configured alias.")
            }
        } catch (error: GradleException) {
            throw error
        } catch (_: Exception) {
            // Do not include the password, local path or underlying exception.
            throw GradleException("Release signing could not open the PKCS12 keystore or private key. Check the signing credentials.")
        } finally {
            passwordChars.fill('\u0000')
        }
    }
}

tasks.configureEach {
    if (name in setOf(
            "preReleaseBuild",
            "validateSigningRelease",
            "packageRelease",
            "packageReleaseBundle",
            "signReleaseBundle",
        )
    ) {
        dependsOn(validateReleaseSigningCredentials)
    }
}

flutter {
    source = "../.."
}

// Report the exact location of deprecated Java API use in our native host.
tasks.withType<JavaCompile>().configureEach {
    options.compilerArgs.add("-Xlint:deprecation")
}
