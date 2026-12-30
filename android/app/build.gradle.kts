plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.safesoft.safe_data_connect_flutter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.safesoft.safe_data_connect_flutter"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Le plugin Gradle Flutter definit normalement ce placeholder.
        // On le fixe explicitement (valeur = defaut Flutter) pour que le
        // manifest merger ne casse pas (AGP 8.11.1 + Gradle 9).
        manifestPlaceholders["applicationName"] = "android.app.Application"
    }

    buildTypes {
        release {
            // TODO: remplacer par une vraie configuration de signature.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
