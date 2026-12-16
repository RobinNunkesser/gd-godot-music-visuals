extends Node3D

const TIMELINE_PATH := "res://assets/audio/astral_resonance_timeline.json"
const AUDIO_PATH := "res://assets/audio/astral_resonance.ogg"
const SKY_SHADER_PATH := "res://entries/astral_resonance/shaders/astral_sky.gdshader"
const CORE_SHADER_PATH := "res://entries/astral_resonance/shaders/crystal_core.gdshader"
const FLOOR_SHADER_PATH := "res://entries/astral_resonance/shaders/horizon_grid.gdshader"

const SHARD_COUNT := 180

var _timeline: Dictionary = {}
var _duration_sec: float = 60.9524
var _fps: float = 60.0
var _rms: Array = []
var _low: Array = []
var _mid: Array = []
var _high: Array = []
var _kicks: Array = []
var _events: Array = []
var _sections: Array = []
var _bell_times: Array = []

var _time: float = 0.0
var _audio: AudioStreamPlayer = null
var _camera: Camera3D = null
var _core_mesh: MeshInstance3D = null
var _ring_outer: MeshInstance3D = null
var _ring_inner: MeshInstance3D = null
var _core_light: OmniLight3D = null
var _shards: MultiMeshInstance3D = null

var _sky_mat: ShaderMaterial = null
var _core_mat: ShaderMaterial = null
var _floor_mat: ShaderMaterial = null
var _shard_mat: StandardMaterial3D = null

var _title_label: Label = null
var _section_label: Label = null
var _progress_bar: ProgressBar = null

var _shard_base_angles: PackedFloat32Array = PackedFloat32Array()
var _shard_radii: PackedFloat32Array = PackedFloat32Array()
var _shard_heights: PackedFloat32Array = PackedFloat32Array()
var _shard_speeds: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	_load_timeline()
	_build_environment()
	_build_scene()
	_build_hud()
	_start_audio()
	_apply_frame(0.0)


func _load_timeline() -> void:
	if not FileAccess.file_exists(TIMELINE_PATH):
		push_warning("Missing timeline at " + TIMELINE_PATH)
		return
	var txt := FileAccess.get_file_as_string(TIMELINE_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		_timeline = parsed
		_duration_sec = float(_timeline.get("loop_duration", 60.9524))
		var bands: Dictionary = _timeline.get("bands", {})
		_fps = float(bands.get("fps", 60.0))
		_rms = bands.get("rms", [])
		_low = bands.get("low", [])
		_mid = bands.get("mid", [])
		_high = bands.get("high", [])
		_kicks = _timeline.get("kicks", [])
		_events = _timeline.get("events", [])
		_sections = _timeline.get("sections", [])
		var tracks: Dictionary = _timeline.get("tracks", {})
		var bells: Variant = tracks.get("astral_bells", [])
		if bells is Array:
			for b in bells:
				if b is Dictionary and b.has("time"):
					_bell_times.append(float(b["time"]))
				elif b is float or b is int:
					_bell_times.append(float(b))


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky_mat = ShaderMaterial.new()
	_sky_mat.shader = load(SKY_SHADER_PATH)
	sky.sky_material = _sky_mat
	env.sky = sky

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.22
	env.glow_hdr_threshold = 1.15

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	add_child(we)

	var dir_light := DirectionalLight3D.new()
	dir_light.name = "KeyLight"
	dir_light.rotation_degrees = Vector3(-42.0, 32.0, 0.0)
	dir_light.light_energy = 1.4
	add_child(dir_light)

	_core_light = OmniLight3D.new()
	_core_light.name = "CoreLight"
	_core_light.position = Vector3(0.0, 3.2, 0.0)
	_core_light.omni_range = 32.0
	_core_light.light_energy = 4.0
	add_child(_core_light)


func _build_scene() -> void:
	_camera = Camera3D.new()
	_camera.name = "MainCamera"
	_camera.fov = 64.0
	_camera.near = 0.1
	_camera.far = 250.0
	add_child(_camera)

	# Horizon grid floor
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = "HorizonGrid"
	var plane := PlaneMesh.new()
	plane.size = Vector2(180.0, 180.0)
	plane.subdivide_width = 1
	plane.subdivide_depth = 1
	floor_mesh.mesh = plane
	_floor_mat = ShaderMaterial.new()
	_floor_mat.shader = load(FLOOR_SHADER_PATH)
	floor_mesh.material_override = _floor_mat
	add_child(floor_mesh)

	# Central displaced crystal core
	_core_mesh = MeshInstance3D.new()
	_core_mesh.name = "CrystalCore"
	var sphere := SphereMesh.new()
	sphere.radius = 2.4
	sphere.height = 4.8
	sphere.radial_segments = 64
	sphere.rings = 32
	_core_mesh.mesh = sphere
	_core_mesh.position = Vector3(0.0, 3.4, 0.0)
	_core_mat = ShaderMaterial.new()
	_core_mat.shader = load(CORE_SHADER_PATH)
	_core_mesh.material_override = _core_mat
	add_child(_core_mesh)

	# Orbital kinetic rings
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.15, 0.25, 0.4)
	ring_mat.metallic = 0.9
	ring_mat.roughness = 0.15
	ring_mat.emission_enabled = true
	ring_mat.emission = Color(0.25, 0.78, 1.0)
	ring_mat.emission_energy_multiplier = 2.2

	_ring_outer = MeshInstance3D.new()
	_ring_outer.name = "OuterRing"
	var t_outer := TorusMesh.new()
	t_outer.inner_radius = 4.6
	t_outer.outer_radius = 4.85
	t_outer.rings = 64
	t_outer.ring_segments = 24
	_ring_outer.mesh = t_outer
	_ring_outer.position = Vector3(0.0, 3.4, 0.0)
	_ring_outer.material_override = ring_mat
	add_child(_ring_outer)

	_ring_inner = MeshInstance3D.new()
	_ring_inner.name = "InnerRing"
	var t_inner := TorusMesh.new()
	t_inner.inner_radius = 3.5
	t_inner.outer_radius = 3.68
	t_inner.rings = 64
	t_inner.ring_segments = 24
	_ring_inner.mesh = t_inner
	_ring_inner.position = Vector3(0.0, 3.4, 0.0)
	_ring_inner.material_override = ring_mat
	add_child(_ring_inner)

	# MultiMesh crystal shards
	_shards = MultiMeshInstance3D.new()
	_shards.name = "CrystalShards"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = SHARD_COUNT
	var prism := PrismMesh.new()
	prism.size = Vector3(0.28, 1.1, 0.28)
	mm.mesh = prism
	_shard_mat = StandardMaterial3D.new()
	_shard_mat.albedo_color = Color(0.2, 0.6, 0.95)
	_shard_mat.metallic = 0.8
	_shard_mat.roughness = 0.2
	_shard_mat.emission_enabled = true
	_shard_mat.emission = Color(0.3, 0.82, 1.0)
	_shard_mat.emission_energy_multiplier = 1.8
	_shards.material_override = _shard_mat
	_shards.multimesh = mm
	add_child(_shards)

	var golden_angle := 2.39996323
	for i in range(SHARD_COUNT):
		var fi := float(i) / float(SHARD_COUNT)
		_shard_base_angles.append(float(i) * golden_angle)
		_shard_radii.append(6.0 + fi * 18.0)
		_shard_heights.append(1.2 + sin(float(i) * 1.37) * 2.4 + fi * 3.5)
		_shard_speeds.append(0.18 + (1.0 - fi) * 0.35)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_right", 28)
	layer.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	_title_label = Label.new()
	_title_label.text = "ASTRAL RESONANCE  //  AGENTIC MUSIC VISUALS"
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0, 0.9))
	vbox.add_child(_title_label)

	_section_label = Label.new()
	_section_label.text = "I · VOID SIGNAL"
	_section_label.add_theme_font_size_override("font_size", 14)
	_section_label.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0, 0.85))
	vbox.add_child(_section_label)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = _duration_sec
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(280, 4)
	_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	vbox.add_child(_progress_bar)


func _start_audio() -> void:
	_audio = AudioStreamPlayer.new()
	_audio.name = "MusicPlayer"
	var abs_path := ProjectSettings.globalize_path(AUDIO_PATH)
	if FileAccess.file_exists(abs_path):
		var stream := AudioStreamOggVorbis.load_from_file(abs_path)
		if stream:
			_audio.stream = stream
	elif ResourceLoader.exists(AUDIO_PATH):
		_audio.stream = load(AUDIO_PATH)
	add_child(_audio)
	if _audio.stream:
		_audio.play()


func _sample_band(arr: Array, t: float) -> float:
	if arr.is_empty():
		return 0.0
	var f := clampf(t * _fps, 0.0, float(arr.size() - 1))
	var i0 := int(floor(f))
	var i1 := mini(i0 + 1, arr.size() - 1)
	var frac := f - float(i0)
	return lerpf(float(arr[i0]), float(arr[i1]), frac)


func _pulse_envelope(times: Array, t: float, decay: float) -> float:
	var best := 0.0
	for k in times:
		var dt := t - float(k)
		if dt >= 0.0 and dt < 0.8:
			var env := exp(-dt * decay)
			if env > best:
				best = env
	return best


func _current_section(t: float) -> Dictionary:
	var idx := 0
	var name := "I · VOID SIGNAL"
	for i in range(_sections.size()):
		var s: Dictionary = _sections[i]
		if t >= float(s.get("start", 0.0)):
			idx = i
			name = str(s.get("name", name))
	return {"index": idx, "name": name}


func _act_palette(sec_idx: int) -> Dictionary:
	match sec_idx:
		0:  # Intro: deep indigo / cyan
			return {
				"sky_a": Vector3(0.02, 0.04, 0.12),
				"sky_b": Vector3(0.10, 0.14, 0.36),
				"accent": Vector3(0.18, 0.72, 0.95),
				"rim": Vector3(0.35, 0.85, 1.0),
			}
		1:  # Pulse: cobalt / violet
			return {
				"sky_a": Vector3(0.03, 0.05, 0.16),
				"sky_b": Vector3(0.22, 0.12, 0.45),
				"accent": Vector3(0.32, 0.78, 1.0),
				"rim": Vector3(0.68, 0.35, 0.98),
			}
		2:  # Kinetic Ascent: electric cyan / magenta
			return {
				"sky_a": Vector3(0.04, 0.05, 0.18),
				"sky_b": Vector3(0.32, 0.10, 0.52),
				"accent": Vector3(0.25, 0.88, 1.0),
				"rim": Vector3(0.95, 0.28, 0.78),
			}
		3:  # Astral Resonance Climax: radiant gold / magenta / cyan
			return {
				"sky_a": Vector3(0.06, 0.04, 0.18),
				"sky_b": Vector3(0.42, 0.12, 0.48),
				"accent": Vector3(1.0, 0.65, 0.25),
				"rim": Vector3(0.98, 0.32, 0.82),
			}
		_:  # Horizon Drift: serene twilight teal / violet
			return {
				"sky_a": Vector3(0.02, 0.04, 0.11),
				"sky_b": Vector3(0.14, 0.12, 0.34),
				"accent": Vector3(0.30, 0.75, 0.88),
				"rim": Vector3(0.55, 0.45, 0.92),
			}


func _process(delta: float) -> void:
	_time += delta
	_apply_frame(_time)


func _apply_frame(t: float) -> void:
	var rms := _sample_band(_rms, t)
	var low := _sample_band(_low, t)
	var mid := _sample_band(_mid, t)
	var high := _sample_band(_high, t)
	var kick := _pulse_envelope(_kicks, t, 8.5)
	var bell := _pulse_envelope(_bell_times, t, 3.2)

	var impact_flash := 0.0
	for ev in _events:
		if ev is Dictionary and str(ev.get("voice", "")) in ["impact", "bell"]:
			var dt := t - float(ev.get("time", -10.0))
			if dt >= 0.0 and dt < 1.5:
				impact_flash = maxf(impact_flash, exp(-dt * 4.0))

	var flash := maxf(impact_flash, bell * 0.7)
	var sec := _current_section(t)
	var sec_idx := int(sec["index"])
	var pal := _act_palette(sec_idx)

	# Update HUD
	if _section_label:
		_section_label.text = str(sec["name"])
	if _progress_bar:
		_progress_bar.value = clampf(t, 0.0, _duration_sec)

	# Update shaders
	if _sky_mat:
		_sky_mat.set_shader_parameter("u_time", t)
		_sky_mat.set_shader_parameter("u_rms", rms)
		_sky_mat.set_shader_parameter("u_mid", mid)
		_sky_mat.set_shader_parameter("u_high", high)
		_sky_mat.set_shader_parameter("u_kick", kick)
		_sky_mat.set_shader_parameter("u_flash", flash)
		_sky_mat.set_shader_parameter("u_color_a", pal["sky_a"])
		_sky_mat.set_shader_parameter("u_color_b", pal["sky_b"])
		_sky_mat.set_shader_parameter("u_accent", pal["accent"])

	if _core_mat:
		_core_mat.set_shader_parameter("u_time", t)
		_core_mat.set_shader_parameter("u_low", low)
		_core_mat.set_shader_parameter("u_mid", mid)
		_core_mat.set_shader_parameter("u_high", high)
		_core_mat.set_shader_parameter("u_kick", kick)
		_core_mat.set_shader_parameter("u_flash", flash)
		_core_mat.set_shader_parameter("u_base_color", pal["accent"])
		_core_mat.set_shader_parameter("u_rim_color", pal["rim"])

	if _floor_mat:
		_floor_mat.set_shader_parameter("u_time", t)
		_floor_mat.set_shader_parameter("u_low", low)
		_floor_mat.set_shader_parameter("u_mid", mid)
		_floor_mat.set_shader_parameter("u_kick", kick)
		_floor_mat.set_shader_parameter("u_flash", flash)
		_floor_mat.set_shader_parameter("u_grid_color", pal["accent"])
		_floor_mat.set_shader_parameter("u_pulse_color", pal["rim"])

	# Animate core & rings
	if _core_mesh:
		var s := 1.0 + kick * 0.22 + low * 0.14
		_core_mesh.scale = Vector3(s, s, s)
		_core_mesh.rotation = Vector3(t * 0.28, t * 0.45, sin(t * 0.3) * 0.2)
		_core_mesh.position.y = 3.4 + sin(t * 1.1) * 0.25

	if _ring_outer:
		_ring_outer.rotation = Vector3(0.45 + sin(t * 0.5) * 0.25, t * 0.65, cos(t * 0.4) * 0.3)
		var rs := 1.0 + mid * 0.12 + kick * 0.08
		_ring_outer.scale = Vector3(rs, rs, rs)

	if _ring_inner:
		_ring_inner.rotation = Vector3(-0.6 + cos(t * 0.7) * 0.3, -t * 0.95, sin(t * 0.5) * 0.35)
		var rs2 := 1.0 + high * 0.15 + kick * 0.10
		_ring_inner.scale = Vector3(rs2, rs2, rs2)

	if _core_light:
		var ac: Vector3 = pal["accent"]
		_core_light.light_color = Color(ac.x, ac.y, ac.z)
		_core_light.light_energy = 2.5 + kick * 3.0 + flash * 3.0

	if _shard_mat:
		var rc: Vector3 = pal["rim"]
		_shard_mat.emission = Color(rc.x, rc.y, rc.z)
		_shard_mat.emission_energy_multiplier = 0.8 + mid * 1.1 + kick * 0.9 + flash * 1.2

	# Update MultiMesh shards
	if _shards and _shards.multimesh:
		var mm := _shards.multimesh
		for i in range(SHARD_COUNT):
			var ang := _shard_base_angles[i] + t * _shard_speeds[i]
			var rad := _shard_radii[i] + sin(t * 1.2 + float(i) * 0.3) * (0.4 + low * 1.2)
			var y := _shard_heights[i] + sin(t * 1.6 + float(i) * 0.5) * (0.4 + rms * 1.1) + kick * 0.6
			var pos := Vector3(cos(ang) * rad, y, sin(ang) * rad)
			var basis := Basis.from_euler(Vector3(t * 0.8 + float(i), ang, sin(t + float(i)) * 0.5))
			var sc := 0.7 + high * 0.9 + kick * 0.5
			basis = basis.scaled(Vector3(sc, sc * (1.0 + mid * 1.4), sc))
			mm.set_instance_transform(i, Transform3D(basis, pos))

	# Cinematic camera orbit
	if _camera:
		var orbit_speed := 0.18 if sec_idx < 2 else (0.32 if sec_idx == 2 else (0.40 if sec_idx == 3 else 0.15))
		var orbit_r := 14.5 - float(sec_idx) * 0.6 + sin(t * 0.25) * 2.2 - kick * 0.6
		var cam_angle := t * orbit_speed + 0.4
		var cam_y := 4.4 + sin(t * 0.35) * 1.8 + kick * 0.18
		_camera.position = Vector3(cos(cam_angle) * orbit_r, cam_y, sin(cam_angle) * orbit_r)
		_camera.look_at(Vector3(0.0, 3.2, 0.0), Vector3.UP)
		_camera.fov = 62.0 + kick * 4.0 + rms * 5.0
