plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Upload signing is supplied out of band; never ship a debug-signed release.
val uploadStore = providers.environmentVariable("MERGE_ANDROID_KEYSTORE").orNull
val uploadStorePassword = providers.environmentVariable("MERGE_ANDROID_STORE_PASSWORD").orNull
val uploadAlias = providers.environmentVariable("MERGE_ANDROID_KEY_ALIAS").orNull
val uploadKeyPassword = providers.environmentVariable("MERGE_ANDROID_KEY_PASSWORD").orNull
val hasUploadSigning = listOf(uploadStore, uploadStorePassword, uploadAlias, uploadKeyPassword)
    .all { !it.isNullOrBlank() }
if (gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) } &&
    !hasUploadSigning) {
    throw GradleException("Android release requires the MERGE_ANDROID_* upload-signing environment variables. Debug builds do not require these.")
}

android {
    namespace = "com.gamedevplayable.ttte"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        buildConfig = true
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.gamedevplayable.ttte"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(24, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "proappic_app_id", providers.environmentVariable("PROAPPIC_APP_ID").orElse("").get())
        resValue("string", "proappic_sdk_key", providers.environmentVariable("PROAPPIC_SDK_KEY").orElse("").get())
    }

    signingConfigs {
        if (hasUploadSigning) {
            create("upload") {
                storeFile = file(uploadStore!!)
                storePassword = uploadStorePassword
                keyAlias = uploadAlias
                keyPassword = uploadKeyPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasUploadSigning) signingConfigs.getByName("upload") else null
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

dependencies { implementation(project(":proappic")) }
