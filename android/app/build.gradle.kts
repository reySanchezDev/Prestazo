plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties

android {
    namespace = "com.prestamos.prestamos_app"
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
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.prestamos.prestamos_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            val keystoreFile = project.rootProject.file("key.properties")
            if (!keystoreFile.exists()) {
                throw GradleException(
                    "Missing android/key.properties. Run " +
                        "tools/configure_release_signing.ps1 before building a release."
                )
            }

            val props = Properties()
            keystoreFile.inputStream().use { stream ->
                props.load(stream)
            }

            val storePath = props.getProperty("storeFile")?.trim().orEmpty()
            val storePasswordValue = props.getProperty("storePassword")?.trim().orEmpty()
            val aliasValue = props.getProperty("keyAlias")?.trim().orEmpty()
            val keyPasswordValue = props.getProperty("keyPassword")?.trim().orEmpty()

            if (storePath.isEmpty() || storePasswordValue.isEmpty() ||
                aliasValue.isEmpty() || keyPasswordValue.isEmpty()
            ) {
                throw GradleException(
                    "android/key.properties is incomplete. Configure the release " +
                        "keystore locally; do not use the debug signing key."
                )
            }

            val store = file(storePath)
            if (!store.exists()) {
                throw GradleException("Release keystore not found at the configured local path.")
            }

            storeFile = store
            storePassword = storePasswordValue
            keyAlias = aliasValue
            keyPassword = keyPasswordValue
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }
}

flutter {
    source = "../.."
}
