import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The upload key for release builds: android/key.properties (storeFile, storePassword, keyAlias, keyPassword)
// and the keystore it names. Both are git-ignored and must never be committed. Without them (a fresh clone, CI)
// a release build is signed with the debug key so it still runs on a phone, but Play will not accept it.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasUploadKey = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    .all { !keystoreProperties.getProperty(it).isNullOrBlank() }

// A release made without the settings file talks to http://localhost:8000: every sign-in and save fails with
// "Check your connection", and Google sign-in and the paid plan are off. It has happened twice (7 and 10 Dec
// 2026), so a release build now stops unless it was given a real server address.
// Flutter hands the --dart-define values to Gradle as base64 "NAME=value" items.
val dartDefines: Map<String, String> = ((project.findProperty("dart-defines") as String?) ?: "")
    .split(",")
    .mapNotNull { runCatching { String(Base64.getDecoder().decode(it)) }.getOrNull() }
    .mapNotNull { val i = it.indexOf('='); if (i > 0) it.substring(0, i) to it.substring(i + 1) else null }
    .toMap()
gradle.taskGraph.whenReady {
    val release = allTasks.any {
        it.project == project && Regex("^(assemble|bundle|package)Release").containsMatchIn(it.name)
    }
    if (release && dartDefines["API_URL"]?.startsWith("https://") != true) {
        throw GradleException(
            "Release build without its settings: API_URL is not set to an https address.\n" +
                "Build with scripts/build_android.sh, or add --dart-define-from-file=dart_defines.json",
        )
    }
}

android {
    namespace = "com.zeebahealth.app"
    // flutter_local_notifications 23 needs compileSdk 37 (Flutter's default is 36).
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications uses java.time on older Android through core library desugaring.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Same id as the RN/Expo app (app.config.ts android.package), so this build updates it.
        applicationId = "com.zeebahealth.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasUploadKey) {
            create("release") {
                // storeFile is relative to android/app (the Flutter convention), e.g. ../key1.jks.
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            if (hasUploadKey) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                logger.warn("android/key.properties not found or incomplete: release is signed with the DEBUG key.")
                signingConfig = signingConfigs.getByName("debug")
            }
            // Classes reached only by name must be kept from the shrinker (see the file for why).
            proguardFiles("proguard-rules.pro")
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
