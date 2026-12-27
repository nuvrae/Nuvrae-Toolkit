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
func builder_showcase():
	pass
func raw_array_showcase():
	pass
# ====================================
