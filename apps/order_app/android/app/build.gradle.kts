plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.practise.order_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.practise.order_app"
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

    // Every build combines one CLIENT (who) with one ENVIRONMENT (where), e.g.
    // `--flavor mamaPilauDev`. The client sets the app ID and name; the
    // environment adds a suffix to both, so all variants install side by side.
    // "client" is listed first, so it also comes first in the variant name.
    // The Dart half (colours, tenant, features) comes from
    // clients/<client>/client.json: always pass the file of the SAME client.
    flavorDimensions += listOf("client", "env")
    productFlavors {
        // Built-in demo client: plain `flutter run`, no client.json.
        create("demo") {
            dimension = "client"
            applicationId = "com.practise.order_app"
            manifestPlaceholders["clientName"] = "Order"
        }
        create("mamaPilau") {
            dimension = "client"
            applicationId = "com.practise.mamapilau"
            manifestPlaceholders["clientName"] = "Mama Pilau"
        }
        create("coastGrill") {
            dimension = "client"
            applicationId = "com.practise.coastgrill"
            manifestPlaceholders["clientName"] = "Coast Grill"
        }

        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            manifestPlaceholders["envLabel"] = " DEV"
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".stg"
            manifestPlaceholders["envLabel"] = " STG"
        }
        create("prod") {
            dimension = "env"
            manifestPlaceholders["envLabel"] = ""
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
