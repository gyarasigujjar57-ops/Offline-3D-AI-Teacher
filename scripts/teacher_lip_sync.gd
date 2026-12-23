extends Node
class_name TeacherLipSync

# Viseme timeline driver for the verified viseme_* morph targets in teacher.glb.
# A speech engine can supply timestamped viseme events. Audio amplitude remains
# a fallback only when no authored timeline is active.

const VISEME_ALIASES := {
	"sil": "sil", "silence": "sil", "rest": "sil",
	"pp": "PP", "p": "PP", "b": "PP", "m": "PP",
	"ff": "FF", "f": "FF", "v": "FF",
	"th": "TH",
	"dd": "DD", "t": "DD", "d": "DD",
	"kk": "kk", "k": "kk", "g": "kk",
	"ch": "CH", "jh": "CH",
	"ss": "SS", "s": "SS", "z": "SS", "sh": "SS",
	"nn": "nn", "n": "nn", "l": "nn",
	"rr": "RR", "r": "RR",
	"aa": "aa", "a": "aa",
	"e": "E", "eh": "E",
	"i": "I", "ee": "I",
	"o": "O", "oh": "O",
	"u": "U", "oo": "U"
}

var audio_player: AudioStreamPlayer
var spectrum: AudioEffectSpectrumAnalyzerInstance
var _viseme_entries: Array[Dictionary] = []
var _timeline: Array[Dictionary] = []
var _timeline_time := 0.0
var _timeline_active := false
var _timeline_mode := false
var _external_clock := false
var _manual_viseme := "sil"
var _manual_weight := 0.0
var _current_jaw := 0.0
var attack_speed := 24.0
var release_speed := 16.0
var gain := 7.5
var noise_gate := 0.012

func setup(model_root: Node3D, player: AudioStreamPlayer = null) -> bool:
	if model_root == null:
		push_warning("TeacherLipSync: model is missing.")
		return false
	audio_player = player
	_find_viseme_targets(model_root)
	if audio_player != null:
		var bus_index := _ensure_voice_bus()
		audio_player.bus = AudioServer.get_bus_name(bus_index)
		var analyzer := AudioEffectSpectrumAnalyzer.new()
		analyzer.buffer_length = 0.1
		analyzer.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
		AudioServer.add_bus_effect(bus_index, analyzer)
		spectrum = AudioServer.get_bus_effect_instance(bus_index, 0) as AudioEffectSpectrumAnalyzerInstance
	return not _viseme_entries.is_empty()

func _ensure_voice_bus() -> int:
	var index := AudioServer.get_bus_index("TeacherVoice")
	if index >= 0:
		return index
	AudioServer.add_bus()
	index = AudioServer.get_bus_count() - 1
	AudioServer.set_bus_name(index, "TeacherVoice")
	AudioServer.set_bus_send(index, "Master")
	return index

func _normalize_name(value: String) -> String:
	return value.to_lower().replace("_", "").replace("-", "").replace(" ", "")

func _find_viseme_targets(root: Node) -> void:
	_viseme_entries.clear()
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		for index in range(mesh_node.mesh.get_blend_shape_count()):
			var shape_name := str(mesh_node.mesh.get_blend_shape_name(index))
			var normalized := _normalize_name(shape_name)
			if normalized.begins_with("viseme"):
				normalized = normalized.trim_prefix("viseme")
			var canonical := ""
			for alias_name in VISEME_ALIASES:
				if alias_name == normalized:
					canonical = str(VISEME_ALIASES[alias_name])
					break
			if not canonical.is_empty() and canonical != "sil":
				_viseme_entries.append({
					"mesh": mesh_node,
					"index": index,
					"viseme": canonical,
					"current": 0.0
				})

func get_supported_visemes() -> PackedStringArray:
	var result := PackedStringArray(["sil"])
	for entry in _viseme_entries:
		var name := str(entry["viseme"])
		if not result.has(name):
			result.append(name)
	return result

func set_viseme(name: String, weight: float = 1.0) -> bool:
	var normalized := _normalize_name(name)
	if normalized.begins_with("viseme"):
		normalized = normalized.trim_prefix("viseme")
	if not VISEME_ALIASES.has(normalized):
		return false
	_timeline_active = false
	_timeline_mode = false
	_external_clock = false
	_manual_viseme = str(VISEME_ALIASES[normalized])
	_manual_weight = clampf(weight, 0.0, 1.0)
	_update_viseme_targets(_manual_viseme, _manual_weight)
	return true

# Events must be sorted by start time. Each dictionary:
# {"at": seconds, "duration": seconds, "viseme": "PP", "weight": 0.0..1.0}
# Set external_clock=true when audio playback position drives synchronization.
func start_viseme_timeline(events: Array, external_clock: bool = false) -> bool:
	var checked: Array[Dictionary] = []
	var previous_start := -1.0
	for event in events:
		if not event is Dictionary:
			return false
		var start := float(event.get("at", -1.0))
		var duration := float(event.get("duration", 0.0))
		var viseme_name := _normalize_name(str(event.get("viseme", "")))
		if start < 0.0 or duration <= 0.0 or start < previous_start or not VISEME_ALIASES.has(viseme_name):
			return false
		checked.append({
			"at": start,
			"duration": duration,
			"viseme": str(VISEME_ALIASES[viseme_name]),
			"weight": clampf(float(event.get("weight", 1.0)), 0.0, 1.0)
		})
		previous_start = start
	_timeline = checked
	_timeline_time = 0.0
	_timeline_active = not checked.is_empty()
	_timeline_mode = _timeline_active
	_external_clock = external_clock
	_manual_viseme = "sil"
	_manual_weight = 0.0
	return _timeline_active

func set_timeline_time(seconds: float) -> void:
	if _timeline_active and _external_clock:
		_timeline_time = maxf(0.0, seconds)

func stop() -> void:
	_timeline_active = false
	_timeline_mode = false
	_external_clock = false
	_timeline.clear()
	_manual_viseme = "sil"
	_manual_weight = 0.0
	_current_jaw = 0.0
	_update_viseme_targets("sil", 0.0)

func _process(delta: float) -> void:
	var active_name := "sil"
	var active_weight := 0.0
	if _timeline_mode:
		if _timeline_active:
			if not _external_clock:
				_timeline_time += delta
			var last_end := 0.0
			for event in _timeline:
				var start := float(event["at"])
				var end := start + float(event["duration"])
				last_end = maxf(last_end, end)
				if _timeline_time >= start and _timeline_time < end:
					active_name = str(event["viseme"])
					active_weight = float(event["weight"])
			if _timeline_time >= last_end:
				_timeline_active = false
	else:
		active_name = _manual_viseme
		active_weight = _manual_weight
		if audio_player != null and spectrum != null and audio_player.playing:
			var band := spectrum.get_magnitude_for_frequency_range(120.0, 3600.0)
			_current_jaw = clampf((band.length() - noise_gate) * gain, 0.0, 0.55)
			active_name = "aa" if _current_jaw > 0.04 else "sil"
			active_weight = _current_jaw
	_update_viseme_targets(active_name, active_weight, delta)

func _update_viseme_targets(active_name: String, weight: float, delta: float = 0.05) -> void:
	for entry in _viseme_entries:
		var wanted := weight if str(entry["viseme"]) == active_name else 0.0
		var current := move_toward(float(entry["current"]), wanted, (attack_speed if wanted > float(entry["current"]) else release_speed) * delta)
		entry["current"] = current
		var mesh_node := entry["mesh"] as MeshInstance3D
		if is_instance_valid(mesh_node):
			mesh_node.set_blend_shape_value(int(entry["index"]), current)
