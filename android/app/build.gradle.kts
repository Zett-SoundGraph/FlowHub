import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing key (android/key.properties + this app's .jks, gitignored).
// Same setup as FlowUpdater.
val keystorePropertiesFile = rootProject.file("key.properties")
if (!keystorePropertiesFile.exists()) {
    throw GradleException(
        "Missing ${keystorePropertiesFile.path}: add key.properties and its .jks; the signing key is required.",
    )
}
val keystoreProperties = Properties().apply {
    keystorePropertiesFile.inputStream().use { load(it) }
}

android {
    namespace = "com.soundgraph.flow.hub"
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    sourceSets {
        getByName("main") {
            jniLibs.srcDirs("src/main/jniLibs")
        }
    }

    defaultConfig {
        applicationId = "com.soundgraph.flow.hub"
        // Org-wide standard value — 23 covers the oldest device in the
        // fleet (Android 6 FrameTV); the 160T unit runs Android 16, so the
        // whole fleet's range is 23-36.
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appName"] = "Cafe Beta FlowHub"
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            // No versionNameSuffix: the ".dev" applicationId already tells the
            // flavors apart, and FlowUpdater DEV only tracks ".dev" apps, so
            // the version name stays the plain A.BC.YYMMDD it reports.
            // versionNameSuffix = "-dev"
            manifestPlaceholders["appName"] = "Cafe Beta FlowHub Dev"
        }
        create("prod") {
            dimension = "env"
            manifestPlaceholders["appName"] = "Cafe Beta FlowHub"
        }
    }

    signingConfigs {
        create("release") {
            // storeFile is relative to this module (android/app), per Flutter's convention.
            storeFile = file(keystoreProperties.getProperty("storeFile"))
            storePassword = keystoreProperties.getProperty("storePassword")
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
        }
    }

    buildTypes {
        // Debug uses the same key so it installs over a release build on devices.
        getByName("debug") {
            signingConfig = signingConfigs.getByName("release")
        }
        release {
            signingConfig = signingConfigs.getByName("release")
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    // Renames the output APK from Flutter's default (app-dev-release.apk /
    // app-prod-release.apk) to
    // CafeBeta_FlowHub_<flavor>_<versionName>.<versionCode>.apk
    // — e.g. pubspec.yaml's `version: 0.10.261027+26102701` on the prod
    // flavor produces CafeBeta_FlowHub_prod_0.10.261027.26102701.apk.
    // Fleet-wide versioning convention: versionName is A.BC.YYMMDD (A=major/
    // store-open status, BC=shared Cafe Beta protocol+feature generation,
    // YYMMDD=build date) and versionCode is YYMMDDNN (same date, NN=that
    // day's build count starting at 01) — bump both by hand before each
    // build, and never let versionCode go back down across days either
    // (Android rejects an update whose versionCode isn't strictly greater
    // than what's already installed). `variant.flavorName` ("dev"/"prod")
    // matches CafeBeta-Kiosk's filename convention for fleet-wide
    // consistency. Uses `flutter.versionName` (the raw pubspec.yaml value),
    // which equals `variant.versionName` now that the dev flavor has no
    // versionNameSuffix (see productFlavors above). Uses the
    // older applicationVariants API (not androidComponents.onVariants) —
    // the newer Variant API's `output.outputFileName` didn't resolve
    // against this project's AGP version.
    applicationVariants.all {
        val variant = this
        variant.outputs.all {
            val output = this as com.android.build.gradle.internal.api.BaseVariantOutputImpl
            output.outputFileName =
                "CafeBeta_FlowHub_${variant.flavorName}_${flutter.versionName}.${variant.versionCode}.apk"
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation(fileTree(mapOf("dir" to "libs", "include" to listOf("*.jar", "*.aar"))))
    implementation("org.jetbrains.kotlin:kotlin-stdlib")
}
