plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.dohome.pos.pos_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.dohome.pos"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        resValues = true
    }

    // iMin POS is mostly Android 11, often 32-bit. Uncompressed .so files in
    // this Flutter build are 64KB-aligned, and those devices reject the APK
    // with INSTALL_FAILED_INVALID_APK (failed to extract native libraries).
    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    flavorDimensions += "default"

    productFlavors {
        create("dev") {
            dimension = "default"
            applicationId = "com.dohome.pos.dev"
            resValue(type = "string", name = "app_name", value = "POS Dev")
        }
        create("stg") {
            dimension = "default"
            applicationId = "com.dohome.pos.stg"
            resValue(type = "string", name = "app_name", value = "POS Stg")
        }
        create("prd") {
            dimension = "default"
            applicationId = "com.dohome.pos"
            resValue(type = "string", name = "app_name", value = "POS")
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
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
