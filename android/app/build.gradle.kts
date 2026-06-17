plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "id.mbgtrack.mbgtrack"
    compileSdk = flutter.compileSdkVersion
    // Pinned to satisfy every Firebase / connectivity / etc. plugin we use
    // (architecture §3 stack). Bump along with the Flutter SDK as needed.
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        // Required by flutter_local_notifications (and other plugins that
        // use Java 8+ APIs on minSdk < 26).
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "id.mbgtrack.mbgtrack"
        // Firebase Auth requires minSdk 23+; bumping a touch above the
        // Flutter default lets Firebase + secure-storage work without
        // multidex gymnastics.
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Required by `isCoreLibraryDesugaringEnabled = true` above.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
