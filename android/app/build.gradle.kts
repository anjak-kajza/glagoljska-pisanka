plugins {
    id("com.android.application")
    // Flutterov Gradle dodatak mora se primijeniti nakon Android i Kotlin dodataka.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "hr.glagoljska.pisanka"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Jedinstveni identifikator aplikacije (applicationId).
        applicationId = "hr.glagoljska.pisanka"
        // Sljedeće vrijednosti možete prilagoditi potrebama aplikacije.
        // Više informacija: https://docs.flutter.dev/deployment/android
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: dodati vlastitu konfiguraciju potpisivanja za izdanje.
            // Zasad se potpisuje debug ključevima da bi `flutter run --release` radio.
            signingConfig = signingConfigs.getByName("debug")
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
