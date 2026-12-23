plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "org.offline3d.teacher.documentimporter"
    compileSdk = 35

    defaultConfig {
        minSdk = 24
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
    // On-device text LLM runtime; model weights remain outside the APK.
    implementation("com.google.ai.edge.litertlm:litertlm-android:0.16.1")
}


// Godot's EditorExportPlugin expects the AAR files in the add-on's bin folders.
tasks.register<Copy>("copyDebugGodotPluginAar") {
    dependsOn("assembleDebug")
    from(layout.buildDirectory.file("outputs/aar/document_importer-debug.aar"))
    into("../addons/document_importer/bin/debug")
    rename { "DocumentImporter-debug.aar" }
}

tasks.register<Copy>("copyReleaseGodotPluginAar") {
    dependsOn("assembleRelease")
    from(layout.buildDirectory.file("outputs/aar/document_importer-release.aar"))
    into("../addons/document_importer/bin/release")
    rename { "DocumentImporter-release.aar" }
}

tasks.register("assembleGodotPlugin") {
    dependsOn("copyDebugGodotPluginAar", "copyReleaseGodotPluginAar")
}
