extends Node

# ========== TABLE OF CONTENTS =============
## 1. OVERVIEW
## 2. USAGE
## 3. REGISTRY
## 4. ACTIVE ANIMATIONS
## 5. PRESET FUNCTIONS
## 6. ANIMATION PLAYBACK
## 7. HELPERS
# ==========================================

# ========== OVERVIEW ================
## ANIMATION SYSTEM:
## - The Animation System is an autoload that serves as the Toolkit's centralized animation playback
## manager, designed to simplify animation execution through data-driven definitions,
## eliminating the need for individual systems to manage their own animation logic.
## - It manages animation execution, sequencing, and playback internally.
# ====================================

# ========= USAGE ============
## USAGE:
# - The Animation System is designed to be accessed globally through the Toolkit.
# - Animation playback is managed through data-driven timelines, consisting
# of keyframes that define execution types, animation presets, and their associated parameters.
# - Animations can be executed using either an AnimationData resource or a raw
# animation timeline through `play_animation()`.
# - Each active animation is assigned a unique playback ID, allowing individual
# animations to be tracked and controlled independently.
# - The Animation System internally handles target resolution, property tracking,
# animation sequencing, looping, and playback management.

## BASIC EXAMPLE:
## - Play an animation using a raw animation timeline:
# AnimationSystem.play_animation(animation_timeline)
## - Play an animation using an AnimationData resource:
# AnimationSystem.play_animation(preload("res://animations/example.tres"))
## - Assign a unique playback ID to an animation:
# AnimationSystem.play_animation(animation_timeline, "intro_animation")
## - Play an animation a specified number of times:
# AnimationSystem.play_animation(animation_timeline, "loop_animation", 3)
## - Play an animation indefinitely:
# AnimationSystem.play_animation(animation_timeline, "idle_animation", -1)
## - Assign a default target node to the animation:
# AnimationSystem.play_animation(animation_timeline, "ui_animation", 1, $Control)

## ANIMATION TIMELINE STRUCTURE:
## - An animation timeline consists of an Array of Dictionaries, with each
## keyframe representing an individual animation instruction.
## - Each keyframe follows the following structure:
# {
#     "type": "sequential",
#     "preset": "move",
#     "params": {
#         "target_node": $Control,
#         "target_position": Vector2(500, 300),
#         "duration": 1.0,
#         "trans": Tween.TRANS_CUBIC,
#         "ease": Tween.EASE_OUT
#     }
# }
## - The `type` determines how the keyframe is scheduled within the animation timeline.
## - The `preset` determines which registered animation operation is executed.
## - The `params` dictionary contains the parameters required by the specified preset.
## - Each preset has its own required parameters and may have additional optional parameters.
## Ensure all required parameters are provided before playback.

## ANIMATION TYPES:
## - `sequential`: Appends the next animation operation after the previous one finishes.
## - `parallel`: Executes the next animation operation alongside the current parallel operation.
## - `delay`: Inserts a time interval into the animation timeline without executing a preset.
## - Animation types are translated into their corresponding Tween operations internally.
## - A delay keyframe only requires a `params` dictionary containing its duration.
## - The duration defaults to `0.0` if it isn't specified.

## TARGET RESOLUTION:
## - Animation targets can be assigned individually through each keyframe's
## `params["target_node"]` parameter.
## - If a keyframe doesn't specify its own target node, the `default_target`
## provided through `play_animation()` is used instead.
## - This allows a single animation timeline to operate on multiple nodes
## without requiring a separate animation instance for each target.
## - Keyframe-specific targets take priority over the default target.
## - The resolved target must be a valid, existing Node instance.
## - Presets registered as independent operations don't require a target node
## and can execute without either a keyframe target or a default target.

## TARGET PROPERTY HANDLING:
## - Each registered preset defines its target property behavior through
## the `target_property` field in the preset registry.
## - Presets with a predefined target property automatically retrieve that
## property's original value from the target node before executing.
## - Presets registered with `"dynamic"` retrieve their target property directly
## from `params["target_property"]` instead.
## - This allows operations such as `nudge`, `shake`, and `change_property`
## to animate different properties without requiring separate preset definitions.
## - Dynamic target properties use Godot's indexed property access, allowing
## nested properties to be addressed through NodePath values.
## - Presets registered with `"independent"` do not require a target node
## or a target property, as their operations are not bound to a node property.

## ANIMATION PRESETS:
## - Supported presets include `move`, `slide`, `nudge`, `scale`, `rotate`,
## `fade`, `orbit`, `shake`, `wave`, `follow_path`, `change_property`, and `emit`.
## - Every preset defines its own operation and required parameters.
## - Presets are resolved through the preset registry, allowing their
## implementations and target property behaviors to be managed centrally.

## PLAYBACK ID MANAGEMENT:
## - Every animation receives a unique playback ID upon execution.
## - A playback ID can be explicitly assigned through `play_animation()`.
## - If no playback ID is provided, the system automatically generates one.
## - Explicit playback IDs must not already be assigned to another active animation.
## - Playback IDs allow multiple animations to run independently while
## retaining the ability to control each one individually.
## - Once an animation finishes or is stopped, its playback ID is released
## and can be reused by another animation.

## LOOPING BEHAVIOR:
## - The `loops` parameter determines how many times the animation is played.
## - Positive values specify the number of playback iterations.
## - Negative values enable infinite looping.
## - A value of zero falls back to normal playback and produces a warning.
## - Looping is handled internally through Godot's Tween looping functionality.
## - Presets that capture and restore their original property values are designed
## to begin each iteration from their initially captured state.
## - However, not every preset restores its target's original state.
## - `wave` does not automatically reset its phase to zero after playback.
## Consequently, a non-zero starting phase may leave the target property at a
## different value than its original state.
## - `follow_path` applies positional changes incrementally and does not
## automatically restore the target's original transform.
## - `emit` executes its callable without modifying a target property.

## ANIMATION PLAYBACK CONTROL:
## - Stop an active animation using its playback ID:
# AnimationSystem.stop_animation("intro_animation")
## - Toggle an active animation between playing and paused:
# var playback_state = AnimationSystem.toggle_playback("idle_animation")
## - The returned playback state indicates the resulting state of the animation:
# ("playing" or "paused")
## - Playback IDs can be used to independently control multiple active animations.
## - Pausing an animation preserves its current playback progress, allowing
## it to resume from where it was paused.
## - Stopping an animation immediately terminates its associated Tween instance.
## - Stopping an animation does not restore its target nodes' properties
## to their original values or restart the animation from the beginning.
## - Stopping also triggers the animation's cleanup process, releasing its playback ID.

## EXECUTION AND DATA ISOLATION:
## - Animation timelines are treated as source data and are not directly
## modified during playback.
## - Before executing a keyframe, the system creates an independent deep copy
## of its Dictionary through `duplicate(true)`.
## - Runtime modifications, including the injection of resolved target nodes,
## are therefore applied to the execution copy rather than the original keyframe.
## - This allows the same animation timeline or AnimationData resource
## to be reused across multiple playback instances without modifying its
## original keyframe dictionaries.
## - The Animation System manages animation execution internally through
## Godot's Tween system, including sequencing, parallel execution,
## delays, looping, and playback state.

## IMPORTANT:
# - All animation keyframes must contain a valid `type` and a `params` Dictionary.
# - Keyframes that aren't delay operations must also specify a valid `preset`.
# - A delay keyframe does not require a preset.
# - The first keyframe must be a `sequential` for it to fire.
# - Required preset parameters are validated when their respective operations execute.
# - The system validates timeline structure and registered animation types and presets
# before attempting playback, but this does not guarantee that every preset parameter
# or property value is valid.
# - Dynamic target properties must exist on their assigned target node.
# - Presets that use dynamically specified properties may have additional
# data-type requirements. For example, `shake` only accepts numeric properties.
# - `nudge` requires the target property's value and its specified offset
# to use the same data type.
# - `wave` follows a linear phase progression, so transition types and
# easing modes cannot be directly applied to its oscillation behavior.
# - `follow_path` requires a valid Path2D node and creates a temporary
# duplicated path instance for its calculations.
# - The temporary path instance is automatically freed when its animation
# Tween finishes. It is not automatically removed merely because the animation
# is paused or stopped.
# - `follow_path` applies positional changes incrementally rather than snapping
# the target node directly onto the path.
# - `emit` is an independent preset that executes a specified Callable
# at its scheduled position in the timeline.
# - Independent presets do not require a target node.
# - Animation properties are captured when their respective keyframes are initialized,
# ensuring their original values are preserved before animation playback begins.
# ==============================================

# ========== REGISTRY ===============
## The preset registry serves as the central reference for all registered
## animation presets, their associated callable functions, and their target
## property behavior.
var preset_registry: Dictionary = {
	"move": {
		"callable": _preset_move,
		"target_property": "position"
	},
	"slide": {
		"callable": _preset_slide,
		"target_property": "position"
	},
	"nudge": {
		"callable": _preset_nudge,
		"target_property": "dynamic"
	},
	"scale": {
		"callable": _preset_scale,
		"target_property": "scale"
	},
	"rotate": {
		"callable": _preset_rotate,
		"target_property": "rotation_degrees"
	},
	"fade": {
		"callable": _preset_fade,
		"target_property": "modulate:a"
	},
	"orbit": {
		"callable": _preset_orbit,
		"target_property": "position"
	},
	"shake": {
		"callable": _preset_shake,
		"target_property": "dynamic"
	},
	"wave": {
		"callable": _preset_wave,
		"target_property": "dynamic"
	},
	"follow_path": {
		"callable": _preset_follow_path,
		"target_property": "global_position"
	},
	"change_property": {
		"callable": _preset_change_property,
		"target_property": "dynamic"
	},
	"emit": {
		"callable": _preset_emit,
		"target_property": "independent"
	}
}
## The type registry defines the supported animation types and their
## corresponding tween operations
var type_registry: Dictionary = {
	"sequential": func(tween: Tween): return tween.chain,
	"parallel": func(tween: Tween): return tween.parallel,
	"delay": func(tween: Tween): return tween.tween_interval
}
# ==========================================

# ========= ACTIVE ANIMATIONS =============
## Tracks all active animations and their associated playback ID and tween instance
var active_animations: Dictionary = {}
# =========================================

# ========== PRESET FUNCTIONS ============
#region PRESET FUNCTIONS
## PRESET: MOVE
## Moves the target node into a specified position.
## 
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_position: The destination position (Vector2).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## 
## (Operation Function)
func _preset_move(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_position", "duration", "trans", "ease"]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!"
			% parameter)
			return
	
	# Execute the animation relative to the property's original value
	# (This ensures that each loop starts from the original value)
	tween.tween_property(
		params["target_node"], 
		"position", 
		params["target_position"], 
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).from(original_property_value)
## PRESET: SLIDE
## Slides the target node from its original position to a specified distance.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - distance: The positional offset applied to the target node (float).
## - direction: The direction which the node slides out to (Vector2).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
##
## (Operation Function)
func _preset_slide(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = ["distance", "direction", "duration", "trans", "ease"]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Calculate the positional offset based on the specified direction and distance
	var slide_offset: Vector2 = params["direction"] * params["distance"]
	
	# Determine the final position relative to the property's original value
	var final_position = original_property_value + slide_offset
	
	# Execute the animation relative to the property's original value
	# (This ensures that each loop starts from the original position)
	tween.tween_property(
		params["target_node"],
		"position",
		final_position,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).from(original_property_value)
## PRESET: NUDGE
## Temporarily offsets a target property's original value by a specified
## target value, before returning it to its original value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The property that will receive the nudge. (NodePath)
## - target_value: The value added to the property's original value to determine the final nudged value.
## - nudge_duration: How long the nudge animation takes.
## - return_duration: How long the return animation takes.
## - nudge_trans: The transition type used for the nudge animation. (Tween.TransitionType)
## - nudge_ease: The easing mode used for the nudge animation. (Tween.EasingType)
## - return_trans: The transition type used for the return animation. (Tween.TransitionType)
## - return_ease: The easing mode used for the return animation. (Tween.EasingType)
##
## (Operation Function)
func _preset_nudge(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "target_value", "nudge_duration", "return_duration",
		"nudge_trans", "nudge_ease", "return_trans", "return_ease"
	]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Retrieve the current value of the specified property to validate its data type
	var target_property = params["target_node"].get_indexed(params["target_property"])
	
	# Ensure that the target property and the target value uses the same value type
	if not typeof(target_property) == typeof(params["target_value"]):
		push_error("Whoops! It looks like the specified target value doesn't match 
		the type of the target property. 
		Make sure both values use the same type!")
		return
	
	# Calculate the final nudge value by applying the specified offset
	# to the property's original value
	var final_nudge_value = original_property_value + params["target_value"]
	
	# Execute the nudge animation by transitioning the target property
	# from its original value to the calculated destination value
	tween.tween_property(
		params["target_node"],
		params["target_property"],
		final_nudge_value,
		params["nudge_duration"]
	).set_trans(params["nudge_trans"]).set_ease(params["nudge_ease"]).from(original_property_value)
	
	# Execute the return animation by transitioning the target property
	# from the nudged value back to its original value
	tween.tween_property(
		params["target_node"],
		params["target_property"],
		original_property_value,
		params["return_duration"]
	).set_trans(params["return_trans"]).set_ease(params["return_ease"]).from(final_nudge_value)
## PRESET: SCALE
## Scales the target node towards a specified scale value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_scale: The destination scale (Vector2).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
##
## (Operation Function)
func _preset_scale(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_scale", "duration", "trans", "ease"]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Execute the animation relative to the property's original value
	# (This ensures that each loop starts from the original scale)
	tween.tween_property(
		params["target_node"],
		"scale",
		params["target_scale"],
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).from(original_property_value)
## PRESET: ROTATE
## Rotates the target node towards a specified angle.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_angle: The destination rotation angle in degrees (float).
## - rotation_direction: The direction of rotation (clockwise or counterclockwise).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
##
## (Operation Function)
func _preset_rotate(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_angle", "rotation_direction",
		"duration", "trans", "ease"
	]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Determine the final rotation angle based on the specified rotational direction
	var final_angle: float
	match params["rotation_direction"]:
		"clockwise":
			final_angle = params["target_angle"]
		"counterclockwise":
			final_angle = -params["target_angle"]
		_:
			push_error("It appears that an invalid rotation direction was provided!
			The only valid ones are 'clockwise' and 'counterclockwise'!
			Please use either one!")
			return
	
	# Execute the animation relative to the property's original value
	# (This ensures that each loop starts from the original rotation)
	tween.tween_property(
		params["target_node"],
		"rotation_degrees",
		final_angle,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).from(original_property_value)
## PRESET: FADE
## Gradually fade the target node's opacity into a specified opacity.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_opacity: The target opacity value (float, 0.0–1.0).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
##
## (Operation Function)
func _preset_fade(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_opacity", "duration", "trans", "ease"]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Execute the animation relative to the property's original value
	# (This ensures that each loop starts from the original opacity)
	tween.tween_property(
		params["target_node"],
		"modulate:a",
		params["target_opacity"],
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).from(original_property_value)
## PRESET: ORBIT
## Makes the target node revolve around a specified center point.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - center_point: The center position of the orbit (Vector2).
## - radius: The distance between the target node and the orbit center (float).
## - orbit_angle: The initial angle of the orbit in degrees (float).
## - rotation_speed_deg: The angular rotation speed in degrees per second (float).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
##
## (Operation Function)
func _preset_orbit(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"center_point", "radius", "orbit_angle",
		"rotation_speed_deg", "duration", "trans", "ease"
	]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Calculate the total angular distance the target node will travel based on its rotation speed and animation duration
	var rotation_distance = params["rotation_speed_deg"] * params["duration"]
	
	# Create a lambda function responsible for calculating and updating the target node's position throughout the orbit
	var update_orbit = func(angle_degrees: float):
		# Convert the current orbit angle from degrees into radians
		var angle_radians = deg_to_rad(angle_degrees)
	
		# Calculate the target node's positional offset relative to the orbit's center point
		var orbit_offset = Vector2(
			cos(angle_radians),
			sin(angle_radians)
		) * params["radius"]
	
		# Apply the calculated orbit position to the target node
		params["target_node"].position = params["center_point"] + orbit_offset
	
	# Animate the orbit angle from its initial value to the calculated final angle
	# (This ensures that each loop follows the same orbital path)
	tween.tween_method(
		update_orbit,
		params["orbit_angle"],
		params["orbit_angle"] + rotation_distance,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"])
## PRESET: SHAKE
## Applies a shaking animation by repeatedly offsetting the target node's target property value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The property that will receive the shaking effect. (NodePath)
## - intensity: The maximum offset applied during the shake (float, int).
## - frequency: How frequent the shake actually happens (float, Hz).
## - duration: The animation duration in seconds.
## - decay_trans: The transition type applied to the decay. (Tween.TransitionType)
## - decay_ease: The ease type applied to the decay. (Tween.EasingType)
##
## (Operation Function)
func _preset_shake(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "intensity", "frequency",
		"duration", "decay_trans", "decay_ease"
	]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Retrieve the current value of the specified property to validate its data type
	var target_property = params["target_node"].get_indexed(params["target_property"])
	
	# Ensure that the target property's value is numeric
	if not target_property is float and not target_property is int:
		push_error("Please ensure that the target property you specified for the shake preset
		contains a numeric value like a float or an integer! As the shake
		operation requires a number to calculate and apply randomized offsets. 
		Skipping operation for now.")
		return
	
	# Store the previous shake frequency index to determine when a new shake should occur
	var previous_shake_idx = {"value": -1}
	
	# Store the current decay progress to dynamically adjust the shake intensity
	var decay_progress = {"value": 0.0}
	# NOTE: Dictionaries allow their stored values to be modified inside lambda functions
	
	# Create a lambda function responsible for generating and applying randomized shake offsets
	# at the specified frequency intervals
	var do_shake = func(time: float):
		# Calculate the current shake index based on the elapsed playback time
		# and the specified frequency
		var shake_idx = floori(time * params["frequency"])
		
		# Calculate the remaining shake intensity based on the decay progress
		var current_intensity: float = lerp(
			params["intensity"],
			0.0,
			decay_progress["value"]
		)
		
		# Compare whether we reached a new shake threshold
		if shake_idx != previous_shake_idx["value"]:
			previous_shake_idx["value"] = shake_idx
			
			# Generate a randomized offset based on the specified shake intensity
			var shake_offset: float = randf_range(-1.0, 1.0) * current_intensity
			
			# Apply the generated randomized shake offsets to the target property
			params["target_node"].set_indexed(
				params["target_property"], 
				original_property_value + shake_offset
			)
	
	# Create another lambda function responsible for updating the shared decay progress
	var do_decay = func(progress):
		decay_progress["value"] = progress
	
	# Animate the decay progress alongside the shake animation using the specified transition and easing
	tween.tween_method(
		do_decay,
		0.0,
		1.0,
		params["duration"]
	).set_trans(params["decay_trans"]).set_ease(params["decay_ease"])
	
	# Animate the shake function alongside the decay animation over the specified duration
	tween.parallel().tween_method(
		do_shake,
		0.0,
		params["duration"],
		params["duration"]
	)
	
	# Restore the property's original value once the animation finishes
	# (This ensures that each loop starts from the original value of the property)
	tween.tween_callback(
		func():
			params["target_node"].set_indexed(
				params["target_property"],
				original_property_value
			)
	)
## PRESET: WAVE
## Applies a periodic, sine-shaped offset to a specified property of the target node
## (NOTE: The wave preset intentionally progresses linearly without easing and does not preserve
## the target property's original value. As a result, a non-zero start phase will
## not automatically return the sine output to 0.0 after playback.)
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The specified property that will receive the sine-shaped offset.
## - frequency: Controls the oscillation rate of the sine wave, measured in hertz.
## - amplitude: Determines the peak value of the sine-shaped offset.
## - start_phase: Defines the initial angular position of the sine wave, measured in degrees.
## - duration: Determines how long the sine wave runs.
##
## (Operation Function)
func _preset_wave(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "frequency", "amplitude", 
		"duration",
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"start_phase": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Retrieve the current value of the specified property to validate its data type
	var target_property = params["target_node"].get_indexed(params["target_property"])
	
	# Ensure that the target property's value is numeric
	if not target_property is float and not target_property is int:
		push_error("Please ensure that the target property you specified for the wave preset
		contains a numeric value like a float or an integer! As the wave
		operation requires a number to apply the sine-shaped offset value.
		Skipping operation for now.")
		return
	
	# Define a lambda function that calculates the sine-shaped offset
	# and applies it to the target property
	var do_wave = func(time: float):
		# Retrieve the specified starting phase
		var start_phase = deg_to_rad(params["start_phase"])
		# Calculate the current oscillation phase based on elapsed playback time
		var current_phase = start_phase + TAU * params["frequency"] * time
		
		# Calculate the sine-wave offset using the specified amplitude
		var sine_offset = params["amplitude"] * sin(current_phase)
		
		# Apply the calculated offset to the target property's original value
		params["target_node"].set_indexed(
			params["target_property"], 
			original_property_value + sine_offset
		)
	
	# Animate the sine wave across its full duration
	tween.tween_method(
		do_wave,
		0.0,
		params["duration"],
		params["duration"]
	)
## PRESET: FOLLOW PATH
## Moves a target node through a predefined path with a Path2D
## (NOTE: Follow Path does not restore or preserve's target node's original position
## as it only applies positional changes from a PathFollow2D)
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - path: The path that the target node will follow. (Path2D)
## - start_progress: Determines where the target node starts following along the path. (0.0-1.0)
## - end_progress: Determins where the target node stops following along the path. (0.0-1.0)
## - follow_rotation: Determines whether the target node should follow the rotation of the path. (bool)
## - wrap_around: Determines whether reaching the end of the path wraps the
## target node back to its beginning instead of stopping at the endpoint. (bool)
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
##
## (Operation Function)
func _preset_follow_path(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"path", "start_progress", "end_progress", 
		"duration", "trans", "ease"
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"follow_rotation": false,
		"wrap_around": false
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Ensure that the provided path is a valid path
	if not params["path"] is Path2D:
		push_error("Please actually provide a valid path for the follow path preset!
		It only takes in a Path2D node and a Path2D node only! Nothing in betweens.")
		return
	
	# Create an independent copy of the provided path to avoid modifying its original curve
	var path_instance: Path2D = Path2D.new()
	path_instance.curve = params["path"].curve.duplicate()
	
	# Match the temporary path's global transform to the original path
	# without this there might be some unwanted transform!
	path_instance.global_transform = params["path"].global_transform
	
	# Create a PathFollow2D to calculate positions along the duplicated path
	var path_follower = PathFollow2D.new()
	
	# Apply the specified path wrapping behavior
	path_follower.loop = params["wrap_around"]
	
	# Attach the path follower to its corresponding path instance
	path_instance.add_child(path_follower)
	
	# Add the path instance as a sibling of the target node
	# This ensures the path exists within the scene tree for position calculations
	if not params["target_node"] == get_tree().current_scene:
		# Though if the target node is the scene root, simply add the path instance as a child
		params["target_node"].add_sibling(path_instance)
	else:
		params["target_node"].add_child(path_instance)
	
	# Normalize the specified starting and ending progress
	var start_progress: float = clampf(params["start_progress"], 0.0, 1.0)
	var end_progress: float = clampf(params["end_progress"], 0.0, 1.0)
	
	# Initialize the instance at the specified starting position along the path
	path_follower.progress_ratio = start_progress
	
	# Create a variable that track's the path's previous position
	var path_previous_pos: Dictionary = {"value": path_follower.global_position}
	
	# Create a custom lambda function that applies the positional change of the path follower
	# without the target node snapping to the path's actual position.
	var follow_path = func(progress: float):
		# Update the progress ratio of the path follower
		path_follower.progress_ratio = progress
		
		# Calculate the change in position of the path follower
		var positional_change: Vector2 = path_follower.global_position - path_previous_pos["value"]
		
		# Apply the positional change to the target node
		params["target_node"].global_position += positional_change
		# Apply the path's follower rotation to the target node too if requested
		# (Why don't we calculate the rotational change instead? It's intentional for predictability!)
		if params["follow_rotation"]:
			params["target_node"].rotation_degrees = path_follower.rotation_degrees
		
		# Store the path follower's current position for the next positional update
		path_previous_pos["value"] = path_follower.global_position
	
	# Animate the path follower's progress over time, allowing its positional changes
	# to be continuously transferred to the target node.
	tween.tween_method(
		follow_path, 
		start_progress,
		end_progress,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"])
	
	# Reset the previous position tracker to the path's current starting position
	# This prevents the next loop from calculating its movement using the
	# previous loop's final position, avoiding unwanted positional offsets.
	tween.tween_callback(
		func():
			path_previous_pos = {"value": path_follower.global_position}
	)
	
	# Automatically remove the temporary path instance once the animation finishes
	await tween.finished
	path_instance.queue_free
## PRESET: CHANGE PROPERTY
## Gradually change the target node's specific property's value into a specified value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The property that will be modified (NodePath).
## - target_value: The target value (Variant).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
##
## (Operation Function)
func _preset_change_property(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "target_value",
		"duration", "trans", "ease"
	]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Execute the animation relative to the property's original value
	# (This ensures that each loop starts from the original property value)
	tween.tween_property(
		params["target_node"],
		params["target_property"],
		params["target_value"],
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).from(original_property_value)
## PRESET: EMIT
## Executes a specified callable when the animation timeline reaches this event.
##
## PARAMETERS:
## - target_callable: The callable to be executed.
##
## (Operation Function)
func _preset_emit(tween: Tween, params: Dictionary, original_property_value):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_callable"]
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error("It appears that a required parameter is missing!
			Please check if you've defined '%s' correctly!" % parameter)
			return
	
	# Schedule the execution of the specified callable in the animation timeline
	tween.tween_callback(
		params["target_callable"]
	)
#endregion
# ========================================

# ========== FUNCTIONS ===============
#region ANIMATION PLAYBACK
## ANIMATION PLAYBACK:
## Serves as the primary execution layer for animations, responsible for 
## managing the system's execution order.
## It accepts either an AnimationData resource or a raw array defining
## the animation timeline.
## (Main Function)
func play_animation(
	animation: Variant, # The animation to be executed (AnimationData or raw array)
	playback_id: String = "", # The unique identifier assigned to the animation for playback tracking and management
	loops: int = 1, # The number of times the animation should be played
	default_target: Variant = null, # The fallback target when a target node isn't specified
):
	# Check if the specified playback ID is valid
	if not _is_playback_id_valid(playback_id):
		return
	
	# Resolve the animation timeline based on the provided data type
	var timeline: Variant
	if animation is Array:
		timeline = animation
	elif animation is AnimationData:
		timeline = animation.timeline
	
	# Check whether the received animation is a valid animation timeline
	if not _is_animation_valid(timeline, playback_id):
		return
	
	# Generate a new playback ID if it isn't specified, otherwise just use the provided one
	playback_id = playback_id if not playback_id.is_empty() else _generate_playback_id()
	
	# Create a new tween instance that'll be responsible for executing the animation
	var tween = create_tween()
	
	# Apply looping if specified
	_apply_loops(tween, loops, playback_id)
	# Register the animation as active, assigning it with its 
	# corresponding playback ID and tween instance
	active_animations[playback_id] = {"tween": tween,}
	
	# Execute the animation by processing each keyframe in the animation timeline
	# and applying their corresponding animation instruction
	for keyframe_idx in range( timeline.size() ):
		# Retrieve the current keyframe's data from the animation timeline
		var keyframe: Dictionary = timeline[keyframe_idx]
		
		# Create an independent copy of the keyframe for execution
		# This allows the system to inject or modify runtime values, such as the resolved target node,
		# without affecting the original animation data
		var execution_keyframe = keyframe.duplicate(true) as Dictionary
		
		# Extract the keyframe's execution properties
		var type: String = execution_keyframe.get("type", "")
		var preset: String = execution_keyframe.get("preset", "")
		var params: Dictionary = execution_keyframe.get("params", {})
		
		# Select the appropriate tween method based on the keyframe's execution type
		var tween_method = type_registry[type].call(tween)
		
		# Handle delay keyframes separately, as they don't require preset execution
		if type == "delay":
			# Append a time interval to the tween, defaulting to zero if no duration is specified
			tween_method.call(params.get("duration", 0.0))
			# Skip further processing and move on to the next keyframe
			continue
		
		# Resolve the keyframe's target node
		var target_node = _get_resolved_target_node(
			keyframe_idx, playback_id, execution_keyframe, default_target)
		
		# Ensure a target node was resolved, unless the preset operates independently
		if target_node == null and not preset_registry[preset]["target_property"] == "independent":
			# Skip further processing and move on to the next keyframe
			continue
		
		# Assign the resolved target node to the keyframe's execution parameters
		params["target_node"] = target_node
		
		# Retrive the callable function registered for the specified preset
		var preset_callable = preset_registry[preset]["callable"]
		
		# Capture the original value of the target node's property before the preset modifies it
		var original_property_value: Variant = _get_original_property_value(
			keyframe_idx, playback_id, params, preset)
		
		# If it failed to capture anything, skip further execution and move on to the next keyframe
		if original_property_value == null:
			continue
		
		# Execute the preset operation using the selected tween method and its parameters
		preset_callable.call(tween_method.call(), params, original_property_value)
	
	# Wait for the animation to finish before triggering the animation's cleanup process
	await tween.finished
	active_animations.erase(playback_id)
## ANIMATION PLAYBACK:
## Stops an active animation by killing its associated tween instance
## (NOTE: STOPPING AN ANIMATION DOESN'T RESET ITS TARGET'S PROPERTIES
## TO THEIR ORIGINAL VALUES OR RESTART THE ANIMATION FROM THE BEGINNING!)
## (Operation Function)
func stop_animation(
	playback_id: String # The identifier used to identify the exact animation to stop
):
	# Verify that the requested playback ID exists in the active animations
	if not active_animations.has(playback_id):
		push_error("The animation you're trying to stop with the playback ID '%s'
			doesn't appear to exist! It may have already finished playing, been stopped, 
			or was never started in the first place.
			Please double-check the playback ID and try again!"
		% playback_id)
		return
	
	# Immediately terminate the tween associated with the requested playback ID
	active_animations[playback_id]["tween"].kill()
	# Emit the finished signal to force trigger the animation's cleanup process
	active_animations[playback_id]["tween"].finished.emit()
## ANIMATION PLAYBACK:
## Toggles the playback of an active animation.
## (Returns the resulting playback state: "playing" or "paused")
## (Operation Function)
func toggle_playback(
	playback_id: String # The identifier used to identify the exact animation to stop
) -> Variant:
	# Verify that the requested playback ID exists in the active animations
	if not active_animations.has(playback_id):
		push_error("The animation you're trying to toggle with the playback ID '%s'
			doesn't appear to exist or is no longer active!
			It may have already finished playing, been stopped, or was never started in the first place.
			Please double-check the playback ID and try again!"
		% playback_id)
		return null
	
	# Create a variable that tracks the animation's playback state
	var playback_state: String
	
	# Toggling the playback state of the animation
	if active_animations[playback_id]["tween"].is_running():
		# Pause the animation if its tween is currently running
		active_animations[playback_id]["tween"].pause()
		playback_state = "paused"
	else:
		# Resume the animation if its tween is currently paused
		active_animations[playback_id]["tween"].play()
		playback_state = "playing"
	
	# Return the updated playback state of the animation
	return playback_state
#endregion
# ====================================

# =========== HELPERS ==============
#region HELPERS
## HELPERS -> ANIMATION PLAYBACK:
## Checks whether a playback ID already exists
## (Helper Function)
func _is_playback_id_valid(playback_id: String) -> bool:
	if not playback_id.is_empty() and active_animations.has(playback_id):
		push_error("The playback ID '%s' is already assigned to another animation!
		Please choose a different one!" % playback_id)
		return false # Inform about the failed validation
	
	# Confirm that the playback ID is valid
	return true
## HELPERS -> ANIMATION PLAYBACK:
## Checks whether an animation represents a valid animation timeline
## (Core Function)
func _is_animation_valid(
	timeline: Variant, # The animation timeline to be validated
	playback_id: String # The unique identifier associated with the animation (Used for debugging in this function)
) -> bool:
	# Ensure that the animation timeline is actually an array
	if not timeline is Array:
		push_error("STOP RIGHT THERE!! The timeline you provided for animation '%s' 
		doesn't appear to be valid! It should be an array containing a collection of dictionaries. 
		Please double-check the format and try again!"
		% playback_id)
		return false
	
	# Ensure the animation timeline contains at least one keyframe
	if timeline.is_empty():
		push_error("The animation you provided with the playback ID '%s' doesn't seem to contain anything!
		Please provide a valid animation!" % playback_id)
		return false # Inform about the failed validation
	
	# Iterate through each keyframe to validate its structure and contents
	for keyframe_idx in range(timeline.size()):
		# Retrieve the keyframe data using its corresponding index
		var keyframe = timeline[keyframe_idx]
		
		# Ensure the keyframe follows the expected Dictionary structure
		if not keyframe is Dictionary:
			push_error("Keyframe %s inside the animation you provided with the playback ID '%s'
			doesn't appear to be a dictionary! Please follow the correct format for keyframes!"
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the keyframe contains the required animation data
		if keyframe.is_empty():
			push_error("Keyframe %s inside the animation you provided with the playback ID '%s'
			appears to be empty! Please follow the correct format for keyframes!"
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Retrieve the required keyframe properties for validation
		var type = keyframe.get("type", null)
		var preset = keyframe.get("preset", null)
		var params = keyframe.get("params", null)
		
		# Ensure the keyframe defines its animation type
		if type == null:
			push_error("Keyframe %s inside the animation you provided with the playback ID '%s'
			appears to be missing the 'type' value. Please follow the correct format for keyframes!"
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the animation type actually defines a supported type
		elif type not in type_registry.keys():
			push_error("The animation type specified in keyframe %s for playback ID '%s' is unsupported.
			Please check for any typos and ensure that the animation type matches one of the supported types!"
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Validate the preset requirement, allowing delay keyframes to omit it
		if preset == null:
			# Check whether the keyframe represents a delay operation
			if not type == "delay":
				push_error("Keyframe %s inside the animation you provided with the playback ID '%s'
				doesn't seem to contain a 'preset' value. Please follow the correct format for keyframes!"
				% [keyframe_idx, playback_id])
				return false # Inform about the failed validation
		
		# Ensure the preset value is actually a valid preset
		elif preset not in preset_registry.keys():
			push_error("The preset type specified in keyframe %s for playback ID '%s' isn't valid.
			Please check for any typos and use a valid preset type!"
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the keyframe defines its required animation parameters
		if params == null:
			push_error("Keyframe %s inside the animation you provided with the playback ID '%s'
			doesn't seem to contain the required animation parameters. 
			Please follow the correct format for keyframes!"
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the provided animation parameters follow the expected Dictionary structure
		elif not params is Dictionary:
			push_error("The provided animation parameters inside keyframe %s within the animation '%s'
			doesn't appear to be a dictionary. Please follow the correct format for keyframes!"
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
	
	# Confirm that the animation is valid
	return true
## HELPERS -> ANIMATION PLAYBACK:
## Generates a unique playback animation identifier
## (Core Function)
func _generate_playback_id() -> String:
	# Generate a random playback ID that is not already in use
	var playback_id: int = randi()
	while active_animations.has( str(playback_id) ):
		playback_id = randi()
	
	# Return the generated playback ID
	return str(playback_id)
## HELPERS -> ANIMATION PLAYBACK:
## Applies a specified amount of loops to a tween instance
## (Core Function)
func _apply_loops(
	tween: Tween, # The tween instance to apply the loops to
	loops: int, # The specified amount of loops
	playback_id: String # The unique identifier associated with the animation (Used for debugging in this function)
):
	# Apply the specified number of animation loops
	# If the specified number is in the negatives, loop infinitely
	if loops < 0:
		tween.set_loops()
	elif loops == 0:
		push_warning("You requested zero animation loops for an animation with the playback ID '%s'. 
		That's not quite how this works! 
		Please specify a positive number for a set number of loops, 
		or a negative number for infinite looping.
		For now, the animation will fall back to normal playback."
		% playback_id)
	else:
		tween.set_loops(loops)
## HELPERS -> ANIMATION PLAYBACK:
## Resolves the target node from a keyframe, using the default target as a fallback when necessary.
## (Core Function)
func _get_resolved_target_node(
	keyframe_idx: int, # The index of the keyframe being processed (Used for debugging in this function)
	playback_id: String, # The playback ID of the animation containing the keyframe (Used for debugging in this function)
	keyframe: Dictionary, # The keyframe's data containing its defined parameters
	default_target: Variant, # Fallback target node to use if the keyframe doesn't specify a target
) -> Variant:
	# Initialize an empty reference for the resolved target node
	var resolved_target: Variant
	
	# Exit early for presets that doesn't require a target node to execute
	if preset_registry[keyframe["preset"]]["target_property"] == "independent":
		return null
	
	# Check whether the keyframe parameters specify a target node
	if not keyframe["params"].has("target_node"):
		# Fall back to the provided default target if none was specified
		if default_target == null:
			# Abort resolution if neither a keyframe target nor a default target is available
			push_error("Failed to retrive the target node! It looks like you forgot to assign it!
			Keyframe %s doesn't specify a target, and no default target was provided 
			for the animation with playback ID '%s'.
			Please assign a target node and try again. 
			Aborting animation playback."
			% [keyframe_idx, playback_id])
			return null
		
		# Assign the default target as the resolved target node
		resolved_target = default_target
	
	# Otherwise, use the target node specified in the keyframe parameters
	else:
		# Ensure the specified target node isn't null before proceeding
		if keyframe["params"]["target_node"] == null:
			push_error("Looks like we couldn't find a suitable target node to work with in keyframe %s
			within the animation with playback ID '%s'. Please actually assign a target node!"
			% [keyframe_idx, playback_id])
			return null
		
		# Assign the specified target node as the resolved target
		resolved_target = keyframe["params"]["target_node"]
	
	# Ensure that the resolved node is valid 
	if not resolved_target is Node or not is_instance_valid(resolved_target):
		push_error("The target node specified in keyframe %s within the animation with playback ID '%s'
			doesn't appear to be valid!
			Please assign a valid target node and try again!"
			% [keyframe_idx, playback_id])
		return null
	
	# Return the resolved target node
	return resolved_target
## HELPERS -> ANIMATION PLAYBACK:
## Captures the original value of a property a preset targets before any modifications
## (Core Function)
func _get_original_property_value(
	keyframe_idx: int, # The index of the keyframe being processed (Used for debugging in this function)
	playback_id: String, # The playback ID of the animation containing the keyframe (Used for debugging in this function)
	params: Dictionary, # The keyframe's parameters
	preset: String # The specified preset operation
) -> Variant:
	# Handle presets with dynamically specified target properties
	if preset_registry[preset]["target_property"] == "dynamic":
		# Get the target property directly inside the keyframe's parameters
		var target_property = params.get("target_property", null)
		
		# Ensure that there's a defined target property
		if target_property == null:
			push_error("There's a missing target property in keyframe %s using the preset '%s' 
				within the animation with the playback ID '%s'! 
				The preset requires a target property to determine which node property to animate.
				Please assign a valid target property and try again!"
			% [keyframe_idx, preset, playback_id])
			return null
		
		# Retrieve and capture the target property's original value
		var original_property_value: Variant = params["target_node"].get_indexed(target_property)
		
		# Ensure that the target node actually has the specified target property
		if original_property_value == null:
			push_error("The specified target property '%s' in keyframe %s using the preset '%s'
				within the animation with playback ID '%s' doesn't exist on the target node!
				Please check the property name and ensure it belongs to the specified node."
			% [target_property, keyframe_idx, preset, playback_id])
			return null
		
		# Retrieve and return the captured original value
		return original_property_value
	
	# Handle presets that operate independently of a target property and doesn't modify anything
	elif preset_registry[preset]["target_property"] == "independent":
		return "I'M INDEPENDENT! I DONT NEED ANYBODY! I DON'T CARE ABOUT ANYBODY EITHER!!!!!! IOAUOIXYOUCA!"
	
	# Otherwise for the other presets use the defined target property in the preset registry
	# And retrieve its original value before returning it
	return params["target_node"].get_indexed(preset_registry[preset]["target_property"])
#endregion
# ====================================
