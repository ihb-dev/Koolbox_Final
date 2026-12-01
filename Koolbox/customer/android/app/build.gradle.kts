import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Debug must use the existing user key; never silently create a replacement.
// On Windows this is %USERPROFILE%\.android\debug.keystore.
val userHome = if (System.getProperty("os.name").startsWith("Windows", ignoreCase = true)) {
    System.getenv("USERPROFILE") ?: System.getProperty("user.home")
} else {
    System.getProperty("user.home")
}
val existingDebugKeystore = file("$userHome/.android/debug.keystore")

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
val requiredSigningProperties = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
val hasReleaseSigning = requiredSigningProperties.all {
    !keystoreProperties.getProperty(it).isNullOrBlank()
}

gradle.taskGraph.whenReady {
    // Check before any task executes, including AGP's ValidateSigning task,
    // which otherwise creates a missing default debug keystore.
    val buildingDebug = allTasks.any {
        it.path.startsWith(":app:") && it.name.contains("debug", ignoreCase = true)
    }
    if (buildingDebug && !existingDebugKeystore.isFile) {
        throw GradleException("Existing debug keystore not found at the user .android/debug.keystore path. No replacement will be generated.")
    }
    val buildingRelease = allTasks.any {
        it.path == ":app:assembleRelease" || it.path == ":app:bundleRelease"
    }
    if (buildingRelease && !hasReleaseSigning) {
        throw GradleException("Release signing is not configured. Supply android/key.properties with the original keystore; see CUSTOMER_RELEASE_GUIDE.md.")
    }
}

android {
    namespace = "com.koolbox.customer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }


    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.koolbox.customer"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    signingConfigs {
        // Keep Android's standard debug alias/password defaults; select only
        // the existing user's keystore rather than changing release signing.
        getByName("debug") {
            storeFile = existingDebugKeystore
        }
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
//        debug {
//            isMinifyEnabled = false
//            isShrinkResources = false
//            isDebuggable = true
//        }
        release {
            if (hasReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
            isMinifyEnabled = false
            isShrinkResources = false
//            isDebuggable = false
//            // Enable ProGuard for release builds
//            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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
    implementation("androidx.multidex:multidex:2.0.1")
    implementation(platform("com.google.firebase:firebase-bom:34.11.0"))
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.android.gms:play-services-auth:21.5.1")
}