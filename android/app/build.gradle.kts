import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val mapsKey = Properties().apply {
    val file = rootProject.file("../maps_key.xcconfig")
    if (file.exists()) file.inputStream().use(::load)
}

android {
    namespace = "com.dicoding.story_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.dicoding.story_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["MAPS_API_KEY"] = mapsKey.getProperty("MAPS_API_KEY", "")
    }

    flavorDimensions += "plan"
    productFlavors {
        create("free") {
            dimension = "plan"
            applicationIdSuffix = ".free"
            manifestPlaceholders["appName"] = "Story App Free"
        }
        create("paid") {
            dimension = "plan"
            manifestPlaceholders["appName"] = "Story App"
        }
    }

    buildTypes {
        release {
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
