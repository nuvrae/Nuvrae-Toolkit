extends Control

# ======== CHILD NODES ============
@onready var color_rect: ColorRect = $ColorRect
# =================================

# ========== SHOWCASE SETTINGS ===============
enum ShowcaseMode {
	BUILDER,
	RAW_ARRAY
}
@export var showcase_mode: ShowcaseMode = ShowcaseMode.BUILDER
# ============================================

# ========== FUNCTIONS ===============
# GENERAL FUNCTIONS:
func _ready():
	# Determine which showcase to execute
	match showcase_mode:
		ShowcaseMode.BUILDER:
			builder_showcase()
		ShowcaseMode.RAW_ARRAY:
			raw_array_showcase()

# CUSTOM FUNCTIONS:
# Prints a message. The "emit" preset calls this from inside the timeline,
# so each message appears exactly when the animation reaches it.
func _announce(message: String):
	print("[Showcase] ", message)

# ---------- SHOWCASE 1: ANIMATION BUILDER ----------
func builder_showcase():
	var builder = Toolkit.Animator.Builder
	var start_position: Vector2 = color_rect.position
	
	# NOTE: Builder argument order differs between presets, so follow each call closely.
	# Keyframes that pass "null" as the target use the default_target given to
	# play_animation() at the bottom.
	#
	# NOTE: nudge, shake, wave, hold and curve remember the property's value from
	# when the timeline is BUILT. That is why the square returns "home" (and to
	# BASE_COLOR) before each of them.
	var timeline: Array = [
		# SLIDE: moves RELATIVE to where the node currently is
		builder.emit("sequential", _announce.bind("SLIDE: 200px to the right")),
		builder.slide("sequential", 0.8, null, 200.0, Vector2.RIGHT, Tween.TRANS_BACK, Tween.EASE_OUT),
		
		# MOVE: goes to an exact position
		builder.emit("sequential", _announce.bind("MOVE: back to the starting spot")),
		builder.move("sequential", 0.6, null, start_position, Tween.TRANS_SINE),
		
		# PARALLEL: rotate runs at the same time as the scale above it
		builder.emit("sequential", _announce.bind("SCALE + ROTATE: two keyframes in parallel")),
		builder.scale("sequential", 0.6, null, Vector2(2, 2), Tween.TRANS_ELASTIC, Tween.EASE_OUT),
		builder.rotate("parallel", 0.6, null, 180.0, "clockwise", Tween.TRANS_CUBIC),
		
		# DELAY: a pause that needs no preset and no target
		builder.emit("sequential", _announce.bind("DELAY: taking a short breather")),
		builder.delay(0.5),
		
		builder.emit("sequential", _announce.bind("RESET: back to normal size and angle")),
		builder.scale("sequential", 0.4, null, Vector2.ONE),
		builder.rotate("parallel", 0.4, null, 0.0),
		
		# NUDGE: push away, then return automatically
		builder.emit("sequential", _announce.bind("NUDGE: a quick hop")),
		builder.nudge("sequential", null, "position", Vector2(0, -80), 0.2, 0.5,
			Tween.TRANS_QUAD, Tween.EASE_OUT, Tween.TRANS_BOUNCE, Tween.EASE_OUT),
		
		# SHAKE: random offsets that fade out (duration x frequency is a whole number)
		builder.emit("sequential", _announce.bind("SHAKE: rattling sideways")),
		builder.shake("sequential", 0.8, "position:x", null, 20.0, 30.0),
		
		# WAVE: a smooth sine motion (2 full cycles, so it ends where it began)
		builder.emit("sequential", _announce.bind("WAVE: bobbing up and down")),
		builder.wave("sequential", 2.0, "position:y", null, 1.0, 50.0),
		
		# ORBIT: the center sits 80px to the left, so angle 0 is exactly "home".
		# The speed is in degrees PER SECOND: 240 x 1.5s = 360 degrees (one lap)
		builder.emit("sequential", _announce.bind("ORBIT: one full lap")),
		builder.orbit("sequential", 1.5, null, start_position - Vector2(80, 0), 80.0, 80.0, 0.0, 240.0),
		
		# HOLD: swap a value, keep it for a moment, then restore it
		builder.emit("sequential", _announce.bind("HOLD: flashing red for half a second")),
		builder.hold("sequential", null, "color", Color.RED, 0.5),
		
		# SNAP: instant change with no interpolation
		builder.emit("sequential", _announce.bind("SNAP: instantly yellow")),
		builder.snap("sequential", null, "color", Color.YELLOW),
		builder.delay(0.4),
		
		# CHANGE PROPERTY: smoothly interpolate any property
		builder.emit("sequential", _announce.bind("CHANGE PROPERTY: melting back to blue")),
		builder.change_property("sequential", 0.6, "color", null, Color("4cc9f0")),
		
		# FADE: opacity out, then in
		builder.emit("sequential", _announce.bind("FADE: out and back in")),
		builder.fade("sequential", 0.5, null, 0.0),
		builder.fade("sequential", 0.5, null, 1.0),
		
		builder.emit("sequential", _announce.bind("Builder showcase complete!")),
	]
	
	# Arguments: timeline, loops, playback_id, default_target
	Toolkit.Animator.play_animation(timeline, 1, "builder_showcase", color_rect)

# ---------- SHOWCASE 2: RAW ARRAYS ----------
func raw_array_showcase():
	var start_position: Vector2 = color_rect.position
	
	# A custom easing curve for the "curve" preset: slow start, slow finish
	var smooth_curve := Curve.new()
	smooth_curve.add_point(Vector2(0.0, 0.0))
	smooth_curve.add_point(Vector2(1.0, 1.0))
	
	# A closed diamond for "follow_path". The path only supplies the SHAPE of the
	# movement, so the square starts from wherever it already is.
	var path := Path2D.new()
	path.curve = Curve2D.new()
	for point in [Vector2(0, 0), Vector2(120, -100), Vector2(240, 0), Vector2(120, 100), Vector2(0, 0)]:
		path.curve.add_point(point)
	add_child(path)
	
	# Each keyframe is a Dictionary with "type", "preset" and "params".
	# No "target_node" is given, so all of them use default_target.
	var timeline: Array = [
		# FADE: start invisible, then appear
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("FADE: making an entrance")}},
		{"type": "sequential", "preset": "snap", "params": {
			"target_property": "modulate:a", "target_value": 0.0}},
		{"type": "sequential", "preset": "fade", "params": {
			"target_opacity": 1.0, "duration": 0.8}},
		
		# CURVE: interpolation shaped by our own Curve resource
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("CURVE: shifting to pink with a custom curve")}},
		{"type": "sequential", "preset": "curve", "params": {
			"target_property": "color", "target_value": Color("f72585"),
			"duration": 1.0, "custom_interpolation": smooth_curve}},
		
		# FOLLOW PATH: travel along the diamond
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("FOLLOW PATH: tracing a diamond")}},
		{"type": "sequential", "preset": "follow_path", "params": {
			"path": path, "start_progress": 0.0, "end_progress": 1.0, "duration": 2.0}},
		
		# PARALLEL: spin while growing
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("ROTATE + SCALE: spinning while growing")}},
		{"type": "sequential", "preset": "rotate", "params": {
			"target_angle": 360.0, "rotation_direction": "clockwise", "duration": 0.8,
			"trans": Tween.TRANS_QUART, "ease": Tween.EASE_IN_OUT}},
		{"type": "parallel", "preset": "scale", "params": {
			"target_scale": Vector2(2.5, 2.5), "duration": 0.8,
			"trans": Tween.TRANS_BACK, "ease": Tween.EASE_OUT}},
		
		# DELAY: no preset needed
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("DELAY: pausing")}},
		{"type": "delay", "params": {"duration": 0.5}},
		
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("SCALE: shrinking back")}},
		{"type": "sequential", "preset": "scale", "params": {
			"target_scale": Vector2.ONE, "duration": 0.4}},
		
		# MOVE and SLIDE: exact destination vs. relative distance
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("MOVE: up to an exact position")}},
		{"type": "sequential", "preset": "move", "params": {
			"target_position": start_position + Vector2(0, -150), "duration": 0.6}},
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("SLIDE: dropping 150px")}},
		{"type": "sequential", "preset": "slide", "params": {
			"distance": 150.0, "direction": Vector2.DOWN, "duration": 0.8,
			"trans": Tween.TRANS_BOUNCE, "ease": Tween.EASE_OUT}},
		
		{"type": "sequential", "preset": "emit", "params": {
			"target_callable": _announce.bind("Raw array showcase complete!")}},
	]
	
	# Arguments: timeline, loops, playback_id, default_target
	Toolkit.Animator.play_animation(timeline, 1, "raw_array_showcase", color_rect)
# ====================================
