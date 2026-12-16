import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.isFile) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

val requireReleaseSigning =
    "true".equals(System.getenv("REQUIRE_RELEASE_SIGNING"), ignoreCase = true)
val hasReleaseSigning = keystorePropertiesFile.isFile
val signingProperties = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")

if (hasReleaseSigning) {
    val missingProperties = signingProperties.filter {
        keystoreProperties.getProperty(it).isNullOrBlank()
    }
    check(missingProperties.isEmpty()) {
        "android/key.properties is missing: ${missingProperties.joinToString(", ")}"
    }

    val configuredStoreFile = file(keystoreProperties.getProperty("storeFile"))
    check(configuredStoreFile.isFile) {
        "Android release keystore does not exist: ${configuredStoreFile.absolutePath}"
    }
}

check(!requireReleaseSigning || hasReleaseSigning) {
    "REQUIRE_RELEASE_SIGNING=true requires android/key.properties"
}

android {
    namespace = "com.shukebeta.newwords"
    compileSdk = project.findProperty("COMPILE_SDK")?.toString()?.toInt() ?: flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.shukebeta.newwords"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = project.findProperty("MIN_SDK")?.toString()?.toInt() ?: flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Keep existing local/legacy APK releases usable until the mobile
            // store workflow supplies an upload keystore.
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
