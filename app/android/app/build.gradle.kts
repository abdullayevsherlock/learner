import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The app's own key is only on the owner's Mac, never in this repo. The phone takes an update only if it
// is signed with the same key; with another one the app has to be removed first, and its cards with it.
val ownKey = File(System.getProperty("user.home"), ".android/learner/key.properties")

android {
    namespace = "com.abdullayevsherlock.learner"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.abdullayevsherlock.learner"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (ownKey.exists()) {
            create("own") {
                val secret = Properties().apply { ownKey.inputStream().use { load(it) } }.getProperty("password")
                storeFile = File(ownKey.parentFile, "learner.jks")
                storePassword = secret
                keyAlias = "learner"
                keyPassword = secret
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (ownKey.exists()) "own" else "debug")
        }
    }
}

flutter {
    source = "../.."
}
