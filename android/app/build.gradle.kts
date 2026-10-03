plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (upload key) comes only from the environment; see docs/release.md.
// ANDROID_KEYSTORE_PATH points to a keystore restored from GitHub Secrets on the
// runner. Without it, release builds fail unless ALLOW_DEBUG_SIGNED_RELEASE=true
// (CI smoke build only; never published).
val releaseKeystorePath: String? = System.getenv("ANDROID_KEYSTORE_PATH")?.takeIf { it.isNotBlank() }
val allowDebugSignedRelease = System.getenv("ALLOW_DEBUG_SIGNED_RELEASE") == "true"

fun requiredEnv(name: String): String =
    System.getenv(name)?.takeIf { it.isNotEmpty() }
        ?: throw GradleException("$name is not set (required with ANDROID_KEYSTORE_PATH)")

android {
    namespace = "com.company.eduquest"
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
        applicationId = "com.company.eduquest"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appName"] = "EduQuest"
    }

    // One flavor per product. V1 is ads-free: no admobAppId placeholder.
    // NOTE: unverified locally (no Android SDK on the build machine).
    flavorDimensions += "product"
    productFlavors {
        create("history") {
            dimension = "product"
            applicationId = "id.siapdigital.jelajahnusantara"
            manifestPlaceholders["appName"] = "Jelajah Nusantara"
        }
    }

    signingConfigs {
        releaseKeystorePath?.let { path ->
            create("release") {
                storeFile = file(path)
                storePassword = requiredEnv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = requiredEnv("ANDROID_KEY_ALIAS")
                keyPassword = requiredEnv("ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = when {
                releaseKeystorePath != null -> signingConfigs.getByName("release")
                allowDebugSignedRelease -> signingConfigs.getByName("debug")
                else -> null
            }
        }
    }
}

// Fail before any work instead of silently producing unsigned/debug-signed release output.
gradle.taskGraph.whenReady {
    val releaseOutput = Regex("^(assemble|bundle|package)\\w*Release$")
    if (releaseKeystorePath == null && !allowDebugSignedRelease &&
        allTasks.any { it.project == project && releaseOutput.matches(it.name) }
    ) {
        throw GradleException(
            "Release signing not configured: set ANDROID_KEYSTORE_PATH, ANDROID_KEYSTORE_PASSWORD, " +
                "ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD (or ALLOW_DEBUG_SIGNED_RELEASE=true for unpublished smoke builds)."
        )
    }
}

flutter {
    source = "../.."
}
