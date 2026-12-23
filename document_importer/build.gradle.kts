plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "org.offline3d.teacher.documentimporter"
    compileSdk = 35

    defaultConfig {
        minSdk = 23
        consumerProguardFiles("consumer-rules.pro")
        manifestPlaceholders["godotPluginName"] = "DocumentImporter"
        manifestPlaceholders["godotPluginPackageName"] = "org.offline3d.teacher.documentimporter"
        buildConfigField("String", "GODOT_PLUGIN_NAME", "\"DocumentImporter\"")
    }

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation("org.godotengine:godot:4.5.0.stable")
    // Bundled on-device models: OCR works without a first-run model download.
    implementation("com.google.mlkit:text-recognition:16.0.1")
    implementation("com.google.mlkit:text-recognition-devanagari:16.0.1")
    implementation("com.google.android.gms:play-services-tasks:18.3.0")
}
