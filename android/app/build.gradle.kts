import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing is read from android/key.properties, which is never committed.
// docs/android-release.md explains how to make the key.
val keyFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyFile.exists()) keyFile.inputStream().use { load(it) }
}
val missingFromKey = listOf("storeFile", "storePassword", "keyAlias", "keyPassword").filter { keyProperties.getProperty(it).isNullOrBlank() }

// For trying a release build on your own device: flutter build apk -P local-test=true
val localTest = providers.gradleProperty("local-test").orNull == "true"

// Stops at once, before minutes of compiling, instead of handing out a build
// that is signed with the public debug key.
gradle.taskGraph.whenReady {
    val release = allTasks.any { it.project == project && it.name.contains("Release") && Regex("^(assemble|bundle|package|sign).*").matches(it.name) }
    if (!release || localTest) return@whenReady
    val problem = when {
        !keyFile.exists() -> "android/key.properties does not exist."
        missingFromKey.isNotEmpty() -> "android/key.properties lacks: ${missingFromKey.joinToString()}."
        !file(keyProperties.getProperty("storeFile")).exists() -> "The key store named in android/key.properties does not exist."
        else -> return@whenReady
    }
    throw GradleException(
        "This release build cannot be signed. $problem\n" +
            "See docs/android-release.md for setting up the key. To try a release build on your own device,\n" +
            "signed with the debug key and not fit for publishing, add: -P local-test=true",
    )
}

android {
    namespace = "io.github.obstinix.rubrium"
    // Pinned, so that a Flutter update cannot change them unnoticed.
    compileSdk = 36
    // The engine is built with the same one: packages/rubrium_engine/hook/build.dart.
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.obstinix.rubrium"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyFile.exists() && missingFromKey.isEmpty()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (localTest) signingConfigs.getByName("debug") else signingConfigs.findByName("release")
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
