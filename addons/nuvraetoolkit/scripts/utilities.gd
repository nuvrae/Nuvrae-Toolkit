extends Node

# ========= TABLE OF CONTENTS ============
## 1. OVERVIEW
## 2. USAGE
## 3. UTILITIES
# ========================================

# ========= OVERVIEW ============
## UTILITIES:
## - The Utilities System serves as the Toolkit's centralized collection of
## reusable utility functions, designed to simplify common operations and
## eliminate repetitive logic across the game.
## - It provides commonly used operations for file management, data handling,
## resource loading, and other general-purpose tasks, allowing game systems
## to easily perform routine operations without repeatedly implementing
## the same functionality.
# ===============================

# ========= USAGE ============
## USAGE:
# - The Utilities System is designed to be accessed globally through the
# Toolkit, allowing any game system to use its functions.

## BASIC EXAMPLES:
## DIRECTORY MANAGEMENT:
## - Retrieve all files within a directory:
# var files = Utilities.get_files_on_dir("res://assets")
## - Retrieve all PNG files within a directory:
# var images = Utilities.get_files_on_dir("res://assets", ["png"])
## - Retrieve all files within a directory and its nested subdirectories:
# var files = Utilities.get_files_on_dir_recursive("res://assets")
## - Ensure that a directory exists, creating it if necessary:
# Utilities.ensure_dir_exists("user://saves")

## DATA HANDLING:
## - Load a JSON file and expect its contents to be a Dictionary:
# var data = Utilities.load_json("user://settings.json", TYPE_DICTIONARY)
## - Load a JSON file and expect its contents to be an Array:
# var data = Utilities.load_json("user://maps.json", TYPE_ARRAY)
## - Save a Dictionary as a JSON file:
# Utilities.save_json({"volume": 0.5, "fullscreen": true}, "user://settings.json")

## PROPERTY INSPECTION:
## - Check whether a node exposes a specified property:
# var has_modulate = Utilities.has_property(target_node, "modulate")

## RESOURCE LOADING:
## - Load an OGG audio file:
# var audio = Utilities.load_audio("res://audio/theme.ogg")
## - Load an audio file with built-in looping enabled:
# var audio = Utilities.load_audio("res://audio/theme.ogg", true)

## IMPORTANT:
# - Directory scanning functions return an empty Array if the specified
# directory cannot be opened or contains no matching files.
# - get_files_on_dir() only scans the specified directory's immediate
# contents. Use get_files_on_dir_recursive() to include nested subdirectories.
# - File extension whitelists are case-insensitive and can optionally include
# a leading period (e.g. ["png", ".ogg", "JPG"]).
# - ensure_dir_exists() creates missing directories and parent directories
# recursively. Existing directories are left unchanged.
# - load_json() returns null if the file cannot be opened, JSON parsing fails,
# or the parsed result does not match the expected Variant.Type.
# - save_json() creates a new file or overwrites the existing file's contents.
# - load_audio() currently supports MP3, OGG Vorbis, and WAV files. Unsupported
# formats or failed loading operations return null.
# - Audio looping is configured through the loaded AudioStream resource itself.
# - has_property() checks properties exposed through the target object's
# property list and returns false if no matching property is found.
# ============================

# ============= UTILITIES ==================
#region UTILITIES
## UTILITIES:
## Scans the specified directory and returns an array containing the
## paths of all files found within it.
## Optionally accepts a whitelist of file extensions, restricting the
## returned results to files matching the specified formats
## (NOTE: This function only scans the specified directory's immediate
## contents and does not traverse subdirectories. Use
## get_files_on_dir_recursive() to include files from nested directories.)
## (Utility Function)
func get_files_on_dir(dir_path: String, whitelist: Array = []) -> Array:
	# Initialize an array to store the paths of discovered files
	var dir_contents: Array = []
	
	# Opening the specified directory
	var dir = DirAccess.open(dir_path)
	
	# Scanning through the specified directory
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			# Construct the full path to the current file
			var file_path = dir_path.path_join(file_name)
			
			# Store the current file to our list of discovered files
			if not dir.current_is_dir():
				# Include all files if no whitelist is specified
				if whitelist.is_empty():
					dir_contents.append(file_path)
				# Otherwise only accept the specified file formats in the whitelist
				else:
					# Get the file format of the current file
					var file_extension = file_path.get_extension().trim_prefix(".").to_lower()
					
					if whitelist.any(
						func(format): return file_extension == format.trim_prefix(".").to_lower()
					):
						dir_contents.append(file_path)
			
			# Go to the next file in the directory
			file_name = dir.get_next()
		dir.list_dir_end()
	
	# After scanning, return all the discovered files
	return dir_contents
## UTILITIES:
## Recursively scans the specified directory and returns an array
## containing the paths of all files found within it, including those
## located in nested subdirectories.
## (Optionally accepts a whitelist of file extensions, restricting the
## returned results to files matching the specified formats)
## (Utility Function)
func get_files_on_dir_recursive(dir_path: String, whitelist: Array = []) -> Array:
	# Initialize an array to store the paths of discovered files
	var dir_contents: Array = []
	
	# Opening the specified directory
	var dir = DirAccess.open(dir_path)
	
	# Scanning through the specified directory
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			# Construct the full path to the current file
			var file_path = dir_path.path_join(file_name)
			
			# Check whether the current entry is a subdirectory
			if dir.current_is_dir():
				# Recursively retrieve all files within the subdirectory and its nested folders
				var subdir_contents: Array = get_files_on_dir_recursive(file_path, whitelist)
				
				# Append the discovered file paths to the current directory's results
				dir_contents.append_array(subdir_contents)
			
			# Store the current file to our list of discovered files
			else:
				# Include all files if no whitelist is specified
				if whitelist.is_empty():
					dir_contents.append(file_path)
				# Otherwise only accept the specified file formats in the whitelist
				else:
					# Get the file format of the current file
					var file_extension = file_path.get_extension().trim_prefix(".").to_lower()
					
					if whitelist.any(
						func(format): return file_extension == format.trim_prefix(".").to_lower()
					):
						dir_contents.append(file_path)
			
			# Go to the next file in the directory
			file_name = dir.get_next()
		dir.list_dir_end()
	
	# After scanning, return all the discovered files
	return dir_contents
## UTILITIES:
## Ensures that the specified directory exists, recursively creating
## any missing parent directories and nested subdirectories as needed.
## (Utility Function)
func ensure_dir_exists(dir_path: String):
	# Convert the supplied path into an absolute filesystem path
	var absolute_path = ProjectSettings.globalize_path(dir_path)
	
	# Skip directory creation if the target directory already exists
	if DirAccess.dir_exists_absolute(absolute_path):
		return
	
	# Recursively create the target directory and any missing parent directories
	DirAccess.make_dir_recursive_absolute(absolute_path)

## UTILITIES:
## Loads and parses a JSON file and returns the parsed content.
## (Returns null if the file cannot be opened, parsing fails, or the
## resulting data type does not match the expected type.)
## (Utility Function)
func load_json(json_path: String, expected_type: Variant.Type) -> Variant:
	# Open the specified JSON file for reading
	var file = FileAccess.open(json_path, FileAccess.READ)
	
	# Ensure the file was successfully opened
	if file:
		# Read the file contents as a string
		var json_string = file.get_as_text()
		
		# Parse the JSON string
		var parsed_json = JSON.parse_string(json_string)
		file.close()
		
		# Validate that the parsed data matches the expected type
		if typeof(parsed_json) != expected_type:
			return null
		
		# Return the validated JSON data
		return parsed_json
	
	return null
## UTILITIES:
## Saves the provided data as a JSON file and writes it to the specified file path.
## (Creates a new file if one does not exist, or overwrites it if it does)
## (Utility Function)
func save_json(data: Variant, save_path: String):
	# Open the specified file for writing, creating it if necessary
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		# Convert the provided data into a JSON string
		var json_string = JSON.stringify(data, "\t")
		
		# Write the JSON string into the file
		file.store_string(json_string)
		file.close()
## UTILITIES:
## Checks whether the specified target node exposes a property with the given property name
## (Utility Function)
func has_property(target_node: Variant, property_name: StringName) -> bool:
	# Retrieve the list of properties exposed by the target node
	for property in target_node.get_property_list():
		# Check whether the current property matches the specified name
		if property["name"] == property_name:
			return true
	
	# Return false if no matching property is found
	return false
## HELPER FUNCTIONS:
## Loads an audio file and converts it into a usable AudioStream resource.
## Supports MP3, OGG Vorbis, and WAV audio formats.
## (Helper Function)
func load_audio(file_path: String, looping: bool = false) -> Variant:
	# Extract the file extension and normalize its casing
	var extension = file_path.get_extension().to_lower()
	
	# Load the audio file according to its format
	match extension:
		"mp3":
			# Initialize a new MP3 audio stream
			var mp3_stream = AudioStreamMP3.new()
			var file = FileAccess.open(file_path, FileAccess.READ)
			
			if file:
				# Read the entire audio file into a byte buffer
				mp3_stream.data = file.get_buffer(file.get_length())
				if mp3_stream.data.is_empty():
					# Return null if the loading fails
					return null
				
				# Enable the stream's built-in looping functionality if requested
				if looping:
					mp3_stream.loop = looping
				
				file.close()
				return mp3_stream
		
		"ogg": 
			# Load the OGG Vorbis file into an audio stream
			var ogg_stream = AudioStreamOggVorbis.load_from_file(file_path)
			if ogg_stream == null:
				# Return null if the loading fails
				return null
			
			# Enable the stream's built-in looping functionality if requested
			if looping:
				ogg_stream.loop = looping
			
			return ogg_stream
		
		"wav":
			# Load the WAV file into an audio stream
			var wav_stream = AudioStreamWAV.load_from_file(file_path)
			if wav_stream == null:
				# Return null if the loading fails
				return null
			
			# Reject looping by default for .wav files
			if looping:
				push_warning("Unable to configure the looping mode directly on the provided .wav file.
				But don't worry! You can use AudioSystem's toggle_channel_loop()
				to change the looping mode of the audio channel instead!
				This also allows you to choose between the different AudioStreamWAV.LoopMode options!")
			
			return wav_stream
	
	# Return null if the format is unsupported
	return null
#endregion
# ==========================================
