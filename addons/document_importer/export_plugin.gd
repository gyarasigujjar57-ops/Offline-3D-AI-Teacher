@tool
extends EditorPlugin

var export_plugin: AndroidExportPlugin

func _enter_tree() -> void:
    export_plugin = AndroidExportPlugin.new()
    add_export_plugin(export_plugin)

func _exit_tree() -> void:
    if export_plugin != null:
        remove_export_plugin(export_plugin)
        export_plugin = null

class AndroidExportPlugin extends EditorExportPlugin:
    const PLUGIN_NAME := "DocumentImporter"
    const ADDON_DIRECTORY := "document_importer"

    func _supports_platform(platform: EditorExportPlatform) -> bool:
        return platform is EditorExportPlatformAndroid

    func _get_android_libraries(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
        var build_type := "debug" if debug else "release"
        return PackedStringArray([
            ADDON_DIRECTORY + "/bin/" + build_type + "/DocumentImporter-" + build_type + ".aar"
        ])

    func _get_android_dependencies(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
        # AARs declare these as Gradle implementation dependencies; Godot's
        # export pipeline must resolve them explicitly when assembling the APK.
        return PackedStringArray([
            "com.google.mlkit:text-recognition:16.0.1",
            "com.google.mlkit:text-recognition-devanagari:16.0.1",
            "com.google.android.gms:play-services-tasks:18.3.0"
        ])

    func _get_name() -> String:
        return PLUGIN_NAME
