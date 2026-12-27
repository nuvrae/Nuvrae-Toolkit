extends Node

# =========== SCRIPTS ================
var Animator: ToolkitAnimator
var AudioManager: ToolkitAudioManager
var Utilities: ToolkitUtilities
# ====================================

# ========== FUNCTIONS ============
# GENERAL FUNCTIONS:
func _ready():
	# Create new instances of the Toolkit's scripts
	Animator = ToolkitAnimator.new()
	AudioManager = ToolkitAudioManager.new()
	Utilities = ToolkitUtilities.new()
	
	# Just for aesthetics, we'll set their name
	Animator.name = "Animator"
	AudioManager.name = "AudioManager"
	Utilities.name = "Utilities"
	
	# Adding it to the scene tree so it's actually functional
	add_child(Animator)
	add_child(AudioManager)
	add_child(Utilities)
# =================================
