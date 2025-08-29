plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle plugin must come after Android + Kotlin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.startup_ideas_app"  // ✅ must match AndroidManifest.xml
    compileSdk = 34

   

    defaultConfig {
        applicationId = "com.example.startup_ideas_app"
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            // signing config optional for debug builds
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }
}

flutter {
    source = "../.."
}
