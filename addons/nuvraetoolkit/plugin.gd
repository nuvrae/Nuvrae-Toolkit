@tool
extends EditorPlugin

# =========== FUNCTIONS ===============
# GENERAL FUNCTIONS:
func _enable_plugin():
	# Ensure that the Toolkit autoload hasn't actually been registered
	if ProjectSettings.has_setting("autoload/Toolkit"):
		return
	
	# Add the Toolkit autoload
	add_autoload_singleton("Toolkit", "res://addons/nuvraetoolkit/toolkit.gd")
func _disable_plugin():
	# Ensure that the Toolkit autoload is actually registered
	if not ProjectSettings.has_setting("autoload/Toolkit"):
		return
	
	# Remove the Toolkit autoload
	remove_autoload_singleton("Toolkit")
# =====================================
