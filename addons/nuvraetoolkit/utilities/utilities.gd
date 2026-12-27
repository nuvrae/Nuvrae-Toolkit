extends Node
class_name ToolkitUtilities

# ========= TABLE OF CONTENTS ============
## 1. OVERVIEW
## 2. USAGE
## 3. API REFERENCE
## 4. UTILITIES
# ========================================

# ========= OVERVIEW ============
## TOOLKIT UTILITIES:
## - This serves as the Toolkit's centralized collection of
## reusable utility functions, designed to simplify common operations and
## eliminate repetitive logic across the game.
## - It provides commonly used operations for file management, data handling,
## resource loading, and other general-purpose tasks, allowing game systems
## to easily perform routine operations without repeatedly implementing
## the same functionality.
# ===============================

# ========= USAGE ============
## USAGE:
## - All utility functions can be accessed globally through the
## Toolkit Utilities autoload.
##
## - This allows any game system to perform common operations
## without having to instantiate ToolkitUtilities manually.
##
## BASIC EXAMPLE:
## DIRECTORY MANAGEMENT:
## - Retrieve all files within a directory:
## var files = Toolkit.Utilities.get_files_on_dir("res://assets")
##
## - Retrieve PNG files recursively:
## var images = Toolkit.Utilities.get_files_on_dir_recursive(
##     "res://assets", ["png"])
##
## - Ensure a directory exists:
## Toolkit.Utilities.ensure_dir_exists("user://saves")
##
## DATA HANDLING:
## - Load a JSON file:
## var data = Toolkit.Utilities.load_json(
##     "user://settings.json", TYPE_DICTIONARY)
##
## - Retrieve JSON data from a URL:
## var data = await Toolkit.Utilities.load_json_from_url(
##     "https://example.com/data.json", TYPE_DICTIONARY)
##
## - Save data as JSON:
## Toolkit.Utilities.save_json(
##     {"volume": 0.5}, "user://settings.json")
##
## PROPERTY INSPECTION:
## - Check whether a node exposes a particular property:
## var has_modulate = Toolkit.Utilities.has_property(
##     target_node, "modulate")
##
## RESOURCE LOADING:
## - Load an audio file:
## var audio = Toolkit.Utilities.load_audio(
##     "res://audio/theme.ogg", true)
##
## - Load an image:
## var texture = Toolkit.Utilities.load_texture(
##     "res://images/background.png")
##
## - Load an image from a URL:
## var texture = await Toolkit.Utilities.load_texture_from_url(
##     "https://example.com/image.png")
##
## IMAGE MANIPULATION:
## - Resize a texture:
## var resized = Toolkit.Utilities.resize_texture(
##     texture, Vector2(256, 256), true)
##
## - Crop a texture:
## var cropped = Toolkit.Utilities.crop_texture(
##     texture, Rect2(0, 0, 128, 128))
##
## - Retrieve the approximate average color:
## var average = Toolkit.Utilities.get_average_color_on_texture(
##     texture)
##
## ARCHIVE MANAGEMENT:
## - Extract a ZIP archive:
## Toolkit.Utilities.extract_zip(
##     "user://archive.zip", "user://extracted")
##
## - Pack a directory into a ZIP archive:
## Toolkit.Utilities.pack_zip(
##     "user://assets", "user://archive.zip")
##
## NETWORK & FILE MANAGEMENT:
## - Download a file:
## var success = await Toolkit.Utilities.download_file_from_url(
##     "https://example.com/file.zip",
##     "user://file.zip",
##     "zip")
##
## - Validate a file's format:
## var is_valid = Toolkit.Utilities.validate_file_format(
##     "user://file.zip", "zip")
##
## IMPORTANT:
## - Functions that perform HTTP requests are asynchronous and must
## be awaited to retrieve their results.
##
## - This includes load_json_from_url(), load_audio_from_url(),
## load_texture_from_url(), and download_file_from_url().
##
## - Local resource loading and image manipulation functions
## operate directly on the supplied resources or file paths.
##
## - Functions returning resources may return null if the operation
## fails or the supplied data is invalid.
##
## - File paths should use Godot's supported path conventions,
## such as res:// and user://.
##
## - Functions that return a boolean indicate whether an operation
## succeeded or whether a specified condition was satisfied.
# ============================

# ========= API REFERENCE ============
## API REFERENCE:
##
## DIRECTORY MANAGEMENT:
##
## get_files_on_dir(dir_path, whitelist = [])
## - Retrieves files from the immediate contents of a directory.
## - Optionally filters results using a file extension whitelist.
## - Returns: Array.
##
## get_files_on_dir_recursive(dir_path, whitelist = [])
## - Recursively retrieves files from a directory and its
## nested subdirectories.
## - Optionally filters results using a file extension whitelist.
## - Returns: Array.
##
## ensure_dir_exists(dir_path)
## - Creates the specified directory and any missing parent
## directories.
## - Returns: void.
##
## DATA HANDLING:
##
## load_json(json_path, expected_type = TYPE_MAX)
## - Loads and parses a local JSON file.
## - Optionally validates the parsed result against a Variant.Type.
## - Returns: Variant or null.
##
## load_json_from_url(url, expected_type = TYPE_MAX)
## - Retrieves JSON data from a remote URL.
## - Optionally validates the parsed result against a Variant.Type.
## - Returns: Variant or null.
## - Asynchronous.
##
## save_json(data, save_path)
## - Serializes the supplied Variant into JSON format and saves it
## to the specified file path.
## - Creates or overwrites the destination file.
## - Returns: void.
##
## PROPERTY INSPECTION:
##
## has_property(target_node, property_name)
## - Checks whether the specified Node exposes a property
## with the supplied property name.
## - Returns: bool.
##
## RESOURCE LOADING:
##
## load_audio(file_path, looping = false)
## - Loads a local audio file into an AudioStream resource.
## - Supports MP3, OGG Vorbis, and WAV.
## - Returns: AudioStream or null.
##
## load_audio_from_url(url)
## - Downloads audio data from a remote URL and converts it
## into an AudioStream resource.
## - Supports MP3, WAV, and OGG Vorbis.
## - Returns: AudioStream or null.
## - Asynchronous.
##
## load_texture(image_path)
## - Loads a local image file into a Texture2D resource.
## - Supports Godot-loadable image resources and external image files.
## - Returns: Texture2D or null.
##
## load_texture_from_url(url)
## - Downloads image data from a remote URL and converts it
## into a Texture2D resource.
## - Supports PNG, JPG/JPEG, and WEBP.
## - Returns: Texture2D or null.
## - Asynchronous.
##
## IMAGE MANIPULATION:
##
## resize_texture(texture, max_size, preserve_aspect = false,
## size_interpolation = Image.INTERPOLATE_CUBIC)
## - Resizes a Texture2D resource to the specified maximum dimensions.
## - Optionally preserves the original aspect ratio.
## - Allows the interpolation method to be specified.
## - Returns: Texture2D or null.
##
## crop_texture(texture, crop_region)
## - Crops a Texture2D resource using the specified Rect2 region.
## - Returns: Texture2D or null.
##
## get_average_color_on_texture(texture)
## - Calculates an approximation of the texture's average color
## by reducing its image data to a single pixel.
## - Returns: Color.
##
## ARCHIVE MANAGEMENT:
##
## extract_zip(zip_path, extract_to)
## - Extracts the contents of a ZIP archive into the specified
## destination directory.
## - Automatically creates missing destination directories.
## - Returns: void.
##
## pack_zip(source_folder, destination_zip)
## - Packs the contents of a directory and its nested subdirectories
## into a ZIP archive.
## - Preserves the relative paths of files inside the archive.
## - Returns: void.
##
## NETWORK & FILE MANAGEMENT:
##
## download_file_from_url(url, save_path, expected_format = "")
## - Downloads a file from a remote URL and saves it to disk.
## - Optionally validates the downloaded file against an expected format.
## - Removes the downloaded file if format validation fails.
## - Returns: bool.
## - Asynchronous.
##
## validate_file_format(file_path, expected_format)
## - Validates whether a file matches the specified format.
## - Uses file signatures or native resource parsers depending
## on the requested format.
## - Supports JSON, ZIP, PNG, JPG/JPEG, WEBP, MP3, WAV, and OGG.
## - Returns: bool.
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
## (NOTE: Optionally accepts a whitelist of file extensions, restricting the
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
## (NOTE: Returns null if the file cannot be opened, parsing fails, or the
## resulting data type does not match the expected type.)
## (Utility Function)
func load_json(json_path: String, expected_type: Variant.Type = TYPE_MAX) -> Variant:
	# Open the specified JSON file for reading
	var file = FileAccess.open(json_path, FileAccess.READ)
	
	# Ensure the file was successfully opened
	if file:
		# Read the file contents as a string
		var json_string = file.get_as_text()
		
		# Parse the JSON string
		var parsed_json = JSON.parse_string(json_string)
		file.close()
		
		# Check if the parsing succeeded
		if parsed_json == null:
			push_error(("[Toolkit]: It appears we've failed to parse the JSON data from the specified path '%s'! " + 
			"It might not be a valid JSON file.") % json_path)
			return null
		
		# If no data type is specified, accept anything from the parsed json
		# Otherwise validate that the parsed data matches the expected type
		if expected_type != TYPE_MAX:
			if typeof(parsed_json) != expected_type:
				return null
		
		# Return the validated JSON data
		return parsed_json
	
	return null
## UTILITIES:
## Loads and parses the JSON file from a specified URL and returns the parsed content.
## (NOTE: Returns a null if the operation fails or if the
## resulting data type does not match the expected type.)
func load_json_from_url(url: String, expected_type: Variant.Type = TYPE_MAX) -> Variant:
	# Create a new HTTPrequest node
	var httprequest = HTTPRequest.new()
	# Ensure that the HTTPrequest won't hang forever if the URL is unresponsive
	httprequest.timeout = 10.0
	# Add the new HTTPrequest node to the scene tree so it can function properly
	add_child(httprequest)
	
	# Send the request and verify it started properly
	var request_error = httprequest.request(url)
	if request_error != OK:
		push_error(("[Toolkit]: We weren't able to request the JSON file from the specified URL. '%s'" + 
		"Either the URL is invalid or we failed to start a request.") % url)
		httprequest.queue_free()
		return null
	
	# Pause the operation here and wait for the httprequest to give us a response
	var response = await httprequest.request_completed
	
	# Clean up the httprequest node right away after it finishes
	httprequest.queue_free()
	
	# Unpact the signal arguments
	var result: int = response[0]
	var response_code: int = response[1]
	var headers: PackedStringArray = response[2]
	var body: PackedByteArray = response[3]
	
	# Ensure a file actually exists in the specified URL before proceeding
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_error(("[Toolkit]: It appears we weren't able to load the JSON data from the specified URL '%s'! " +
		"Please ensure you provided a valid URL that contains a valid JSON data. Response Code: '%s'") 
		% [url, response_code])
		return null
	
	# Convert the raw bytes of the received body into a UTF8 String
	var utf8_string: String = body.get_string_from_utf8()
	# Parse the converted UTF8 String into a valid JSON data
	var parsed_json = JSON.parse_string(utf8_string)
	
	# Check if the parsing succeeded
	if parsed_json == null:
		push_error(("[Toolkit]: It appears we've failed to parse the JSON data from the specified URL '%s'! " + 
		"It might not be a valid JSON file.") % url)
		return null
	
	# If no data type is specified, accept anything from the parsed json
	# Otherwise validate that the parsed data matches the expected type
	if expected_type != TYPE_MAX:
		if typeof(parsed_json) != expected_type:
			return null
	
	# Return the parsed json
	return parsed_json
## UTILITIES:
## Saves the provided data as a JSON file and writes it to the specified file path.
## (NOTE: Creates a new file if one does not exist, or overwrites it if it does)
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
func has_property(target_node: Node, property_name: StringName) -> bool:
	# Check whether the specified property exists within the target node
	if property_name in target_node:
		return true
	# Return false if no matching property is found
	return false
## UTILITIES:
## Loads an audio file and converts it into a usable AudioStream resource.
## Supports MP3, OGG Vorbis, and WAV audio formats.
## (Utility Function)
func load_audio(file_path: String, looping: bool = false) -> AudioStream:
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
				push_warning("[Toolkit]: Unable to configure the looping mode directly on the provided .wav file. " +
				"But don't worry! You can use ToolkitAudio's toggle_channel_loop() " +
				"to change the looping mode of the audio channel instead! " +
				"This also allows you to choose between the different AudioStreamWAV.LoopMode options!")
			
			return wav_stream
	
	# Return null if the format is unsupported
	return null
## UTILITIES:
## Loads an audio file from a specified URL and converts it into a usable audio stream.
## (NOTE: This function will work for ~95% of MP3 files, there may some unexpected edge cases.
## it also returns a null value for failed operations.)
## (Utility Function)
func load_audio_from_url(url: String) -> AudioStream:
	# Create a new HTTPrequest node
	var httprequest = HTTPRequest.new()
	# Ensure that the HTTPrequest won't hang forever if the URL is unresponsive
	httprequest.timeout = 10.0
	# Add the new HTTPrequest node to the scene tree so it can function properly
	add_child(httprequest)
	
	# Send the request and verify it started properly
	var request_error = httprequest.request(url)
	if request_error != OK:
		push_error(("[Toolkit]: We weren't able to request the audio file from the specified URL. '%s'" + 
		"Either the URL is invalid or we failed to start a request.") % url)
		httprequest.queue_free()
		return null
	
	# Pause the operation here and wait for the httprequest to give us a response
	var response = await httprequest.request_completed
	
	# Clean up the httprequest node right away after it finishes
	httprequest.queue_free()
	
	# Unpack the signal arguments
	var result: int = response[0]
	var response_code: int = response[1]
	var headers: PackedStringArray = response[2]
	var body: PackedByteArray = response[3]
	
	# Ensure a file actually exists in the specified URL before proceeding
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_error(("[Toolkit]: It appears we weren't able to load the audio from the specified URL '%s'! " +
		"Please ensure you provided a valid audio URL. Response Code: '%s'") % [url, response_code])
		return null
	
	# Store the resulting audio stream loaded from the URL
	var loaded_stream: AudioStream
	
	# Retrieve the first 12 bytes from the downloaded file
	var magic_bytes = body.slice(0, 12)
	
	# Check the magic bytes to differentiate between file formats
	# Checking for MP3: (ID3 tag 0x49, 0x44, 0x33 or MPEG frame sync 0xFF 0xFB/0xF3/0xF2)
	# (NOTE: This will work with ~95% of MP3 files, there may be some edge cases)
	if magic_bytes.slice(0, 3) == PackedByteArray([0x49, 0x44, 0x33]) or magic_bytes[0] == 0xFF and magic_bytes[1] in [0xFB, 0xF3, 0xF2]:
		# Create a new empty audio stream MP3 container
		var mp3_stream = AudioStreamMP3.new()
		# Assign the received file body to the mp3 stream
		mp3_stream.data = body
		# And give the resulting mp3 stream to the loaded_stream
		loaded_stream = mp3_stream
	# Checking for WAV: (RIFF 0x52, 0x49, 0x46, 0x46 AND WAVE 0x57, 0x41, 0x56, 0x45)
	elif magic_bytes.slice(0, 4) == PackedByteArray([0x52, 0x49, 0x46, 0x46]) and magic_bytes.slice(8, 12) == PackedByteArray([0x57, 0x41, 0x56, 0x45]):
		loaded_stream = AudioStreamWAV.load_from_buffer(body)
	# Checking for OGG Vorbis: (0x4F, 0x67, 0x67, 0x53)
	elif magic_bytes.slice(0, 4) == PackedByteArray([0x4F, 0x67, 0x67, 0x53]):
		loaded_stream = AudioStreamOggVorbis.load_from_buffer(body)
	
	# Handle unsupported formats or corrupted files
	if loaded_stream == null:
		push_error(("[Toolkit]: The audio URL link you provided '%s' contained an unsupported format or a corrupted file! " + 
		"Either the function mistook it or the URL wasn't pointing to an audio file." + 
		"For now please provide a different one.") % url)
		return null
	
	# Return the loaded audio stream
	return loaded_stream
## UTILITIES:
## Loads an image file and converts it into a usable Texture2D resource.
## (NOTE: Returns null if it failed to load the image file)
## (Utility Function)
func load_texture(
	image_path: String,
) -> Texture2D:
	# Ensure the requested image file exists before attempting to load it
	if not FileAccess.file_exists(image_path):
		push_error(("[Toolkit]: It appears that you tried loading a nonexistent image! " +
		"We found no image file inside the path '%s'.") % image_path)
		return null
	
	# Store the loaded image as a Texture2D
	var loaded_texture: Texture2D
	
	# If the specified image path begins with "res://", simply use load()
	if image_path.begins_with("res://"):
		loaded_texture = load(image_path)
	else:
		# Load the image file into an Image resource
		var source_image = Image.load_from_file(image_path)
		# Convert the image into an ImageTexture
		loaded_texture = ImageTexture.create_from_image(source_image)
	
	# Return the resulting texture
	return loaded_texture
## UTILITIES:
## Loads an image file from a specified URL and creates a usable Texture2D resource from it.
## (NOTE: Returns a null value for failed operations)
## (Utility Function)
func load_texture_from_url(url: String) -> Texture2D:
	# Create a new HTTPrequest node
	var httprequest = HTTPRequest.new()
	# Ensure that the HTTPrequest won't hang forever if the URL is unresponsive
	httprequest.timeout = 10.0
	# Add the new HTTPrequest node to the scene tree so it can function properly
	add_child(httprequest)
	
	# Send the request and verify it started properly
	var request_error = httprequest.request(url)
	if request_error != OK:
		push_error(("[Toolkit]: We weren't able to request the image file from the specified URL. '%s'" + 
		"Either the URL is invalid or we failed to start a request.") % url)
		httprequest.queue_free()
		return null
	
	# Pause the operation here and wait for the httprequest to give us a response
	var response = await httprequest.request_completed
	
	# Clean up the httprequest node right away after it finishes
	httprequest.queue_free()
	
	# Unpact the signal arguments
	var result: int = response[0]
	var response_code: int = response[1]
	var headers: PackedStringArray = response[2]
	var body: PackedByteArray = response[3]
	
	# Ensure a file actually exists in the specified URL before proceeding
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_error(("[Toolkit]: It appears we weren't able to load the image from the specified URL '%s'! " +
		"Please ensure you provided a valid image URL. Response Code: '%s'") % [url, response_code])
		return null
	
	# Store the resulting image loaded from the URL
	var loaded_image = Image.new()
	# Store the resulting error result
	var error: Error = ERR_FILE_UNRECOGNIZED
	
	# Retrieve the first 12 bytes from the downloaded file
	var magic_bytes = body.slice(0, 12)
	
	# Check the magic bytes to differentiate between file formats
	# Checking for PNG: (0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)
	if magic_bytes.slice(0, 8) == PackedByteArray([
		0x89, 0x50, 0x4E, 0x47,
		0x0D, 0x0A, 0x1A, 0x0A
	]):
		error = loaded_image.load_png_from_buffer(body)
	# Checking for JPG/JPEG: (0xFF, 0xD8, 0xFF)
	elif magic_bytes.slice(0, 3) == PackedByteArray([0xFF, 0xD8, 0xFF]):
		error = loaded_image.load_jpg_from_buffer(body)
	# Checking for WEBP: (RIFF 0x52, 0x49, 0x46, 0x46 AND WEBP 0x57, 0x45, 0x42, 0x50)
	elif magic_bytes.slice(0, 4) == PackedByteArray([0x52, 0x49, 0x46, 0x46]) and magic_bytes.slice(8, 12) == PackedByteArray([0x57, 0x45, 0x42, 0x50]):
		error = loaded_image.load_webp_from_buffer(body)
	
	if error != OK:
		push_error(("[Toolkit]: The image URL link you provided '%s' contained an unsupported format or a corrupted file! " + 
		"Please provide a different one.") % url)
		return null
	
	# Convert the resulting loaded image into a usable Texture2D resource
	var loaded_texture = ImageTexture.create_from_image(loaded_image)
	
	# Return the converted texture
	return loaded_texture
## UTILITIES:
## Resizes a texture to fit a specified maximum size
## (NOTE: Returns null for invalid values)
## (Utility Function)
func resize_texture(
	texture: Texture2D,
	max_size: Vector2,
	preserve_aspect: bool = false,
	size_interpolation: Image.Interpolation = Image.INTERPOLATE_CUBIC
) -> Texture2D:
	# Ensure the specified texture is actually valid
	if texture == null or not is_instance_valid(texture):
		push_error("[Toolkit]: It appears that you gave us a nonexistent Texture2D! " + 
		"Please provide a valid Texture2D resource!")
		return null
	
	# Retrieve the original image resource from the specified texture
	var source_image = texture.get_image()
	
	# Retrieve the original image dimensions
	var image_size = source_image.get_size()
	
	# Store the resulting resized width and height
	var resized_width: int
	var resized_height: int
	
	# Preserve the aspect ratio of the image if requested
	if preserve_aspect:
		# Calculate ratio between the maximum size and the original size
		var width_ratio = max_size.x / image_size.x
		var height_ratio = max_size.y / image_size.y
		
		# Pick the smaller ratio
		var scale_ratio = min(width_ratio, height_ratio)
		
		# Calculate the final resized width and height
		resized_width = int(image_size.x * scale_ratio)
		resized_height = int(image_size.y * scale_ratio)
	# Otherwise forcefully clamp and resize the image to the specified maximum size
	else:
		resized_width = int( clamp(image_size.x, 0, max_size.x) )
		resized_height = int( clamp(image_size.y, 0, max_size.y) )
	
	# Resize the image using the specified interpolation
	source_image.resize(
		resized_width, resized_height, size_interpolation)
	
	# Convert the resized image back into usable Texture2D resource
	var resized_texture: Texture2D = ImageTexture.create_from_image(source_image)
	
	# Return the resized texture
	return resized_texture
## UTILITIES:
## Crops a texture into a specified crop region.
## (Utility Function)
func crop_texture(texture: Texture2D, crop_region: Rect2) -> Texture2D:
	# Ensure the specified texture is actually valid
	if texture == null or not is_instance_valid(texture):
		push_error("[Toolkit]: It appears that you gave us a nonexistent Texture2D! " + 
		"Please provide a valid Texture2D resource!")
		return null
	
	# Retrieve the original image resource from the specified texture
	var source_image = texture.get_image()
	
	# Crop the original image resource into the specified crop region
	var cropped_image = source_image.get_region(crop_region)
	
	# Convert it back into a usable Texture2D resource
	var cropped_texture = ImageTexture.create_from_image(cropped_image)
	
	# Return the cropped texture
	return cropped_texture
## UTILITIES:
## Takes an image and retrieves an approximation of its average color.
## (Utility Function)
func get_average_color_on_texture(texture: Texture2D) -> Color:
	# Ensure that the specified texture is actually valid
	if texture == null:
		push_warning("[Toolkit]: Whoopsie Daisy! You provided texture that isn't valid! " + 
		"That's not quite how this should work. Silly. We gave you black one for now. Fix it!")
		return Color.BLACK
	
	# Retrieve and extract the image resource from the specified texture
	var image = texture.get_image()
	
	# Ensure that the extracted image is actually valid
	if image == null or image.is_empty():
		push_warning("[Toolkit]: Whoopsie Daisy! You provided an empty image! " + 
		"That's not quite how this should work. Silly. We gave you black one for now. Fix it!")
		return Color.BLACK
	
	# Resize the image down to one pixel to get the approximated average color
	image.resize(1, 1, Image.INTERPOLATE_LANCZOS)
	
	# Retrieve and return the resulting pixel color
	return image.get_pixel(0, 0)
## UTILITIES:
## Extracts a zip file to a specified destination path
## (Utility Function)
func extract_zip(zip_path: String, extract_to: String):
	# Ensure the zip file actually exists in the specified file path
	if not FileAccess.file_exists(zip_path):
		push_error("[Toolkit]: It appears you tried extracting the contents of a zip file but provided an " +
		"invalid file path '%s'. Please give us a valid one for it to work silly!" % zip_path)
		return
	
	# We need to ensure that the destination path actually exists
	ensure_dir_exists(extract_to)
	
	# Create a new ZIPReader that'll allow us to go through the contents of the zip file
	var zip_reader = ZIPReader.new()
	# Open the specified zip file
	var error = zip_reader.open(zip_path)
	
	# Push an error if the zip_reader failed to open it
	if error != OK:
		push_error(("[Toolkit]: It appears that we've failed to open the zip file on the specified path " + 
		"you provided us with '%s'. Ensure there isn't any typos and that a zip file actually " + 
		"lives in that path! ") % zip_path)
		return
	
	# Open the destination folder (Where the contents of the zip file will be extracted to)
	var destination_folder = DirAccess.open(extract_to)
	
	# Loop through the paths of every single files and directories found inside the zip archive
	for file_path in zip_reader.get_files():
		# If the path is a directory, create it and move on to the next path
		if file_path.ends_with("/"):
			destination_folder.make_dir_recursive(file_path)
		
		# Construct the full extracted path for this file
		var extraction_file_path = extract_to.path_join(file_path)
		
		# Ensure the parent folder exists in the destination folder
		# for files nested in subfolders inside the zip archive
		destination_folder.make_dir_recursive(extraction_file_path.get_base_dir())
		
		# Read and extract the bytes data of the file
		var file_bytes = zip_reader.read_file(file_path)
		# And then write it to storage inside the destination folder
		var file = FileAccess.open(extraction_file_path, FileAccess.WRITE)
		file.store_buffer(file_bytes)
		file.close()
	
	zip_reader.close()
## UTILITIES:
## Packs the contents of a specified folder into a ZIP archive
## and saves it to the specified destination path.
## (Utility Function)
func pack_zip(source_folder: String, destination_zip: String):
	# Ensure the specified folder actually exists
	if not DirAccess.dir_exists_absolute(source_folder):
		push_error("[Toolkit]: It appears you tried packing a folder that's actually nonexistent! " + 
		"You gave us a path, '%s', and it points to absolutely nothing! " % source_folder)
		return
	
	# Create a new ZIPPacker that'll be responsible for packing and storing the contents of the
	# specified folder into a ZIP archive
	var zip_packer = ZIPPacker.new()
	# Open the destination path the ZIP archive will be written to
	var error = zip_packer.open(destination_zip)
	
	# Push an error if it failed to open the destination path
	if error != OK:
		push_error(("[Toolkit]: It appears we failed to pack the specified folder '%s' into a zip file at " + 
		"%s!") % [source_folder, destination_zip])
		return
	
	# Retrieve all the paths of every single files inside the specified folder
	var files = get_files_on_dir_recursive(source_folder)
	
	# Loop through all the paths of every single files retrieved inside the specified folder
	for file_path in files:
		# Extract the relative path of the current file inside the specified folder
		var relative_path = file_path.trim_prefix(source_folder.trim_suffix("/") + "/")
		
		# Retrieve the bytes data of the current file
		var file_bytes = FileAccess.get_file_as_bytes(file_path)
		
		# Writing the current file into the zip archive
		zip_packer.start_file(relative_path)
		zip_packer.write_file(file_bytes)
		zip_packer.close_file()
	
	zip_packer.close()
## UTILITIES:
## Downloads a file through a URL and saves it to the specified path in storage.
## (NOTE: If an expected format is specified and the downloaded file doesn't match that format, it simply
## removes it from storage and pushes an arror. Otherwise if no expected format is specified, 
## it simply saves it to storage as is.
## Returns a bool value that dictates whether the operation was successful or not.)
## (Utility Function)
func download_file_from_url(url: String, save_path: String, expected_format: String = "") -> bool:
	# Create a new HTTPrequest node
	var httprequest = HTTPRequest.new()
	
	# Ensure that the HTTPrequest won't hang forever if the URL is unresponsive
	httprequest.timeout = 10.0
	
	# Set the save path of the downloaded file
	httprequest.download_file = save_path
	
	# Add the new HTTPrequest node to the scene tree so it can function properly
	add_child(httprequest)
	
	# Send the request and verify it started properly
	var request_error = httprequest.request(url)
	if request_error != OK:
		push_error(("[Toolkit]: We weren't able to download the file from the specified URL. '%s'" + 
		"Either the URL is invalid or we failed to start a request.") % url)
		httprequest.queue_free()
		return false
	
	# Pause the operation here and wait for the httprequest to give us a response
	var response = await httprequest.request_completed
	
	# Clean up the httprequest node right away after it finishes
	httprequest.queue_free()
	
	# Unpact the signal arguments
	var result: int = response[0]
	var response_code: int = response[1]
	var headers: PackedStringArray = response[2]
	var body: PackedByteArray = response[3]
	
	# Ensure a file actually exists in the specified URL before proceeding
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_error(("[Toolkit]: It appears we weren't able to download the file from the specified URL '%s'! " +
		"Please ensure you provided a valid URL that points to a downloadable file. Response Code: '%s'") 
		% [url, response_code])
		return false
	
	# If no expected format is specified, simply return early
	if expected_format.is_empty():
		return true
	
	# Ensure the downloaded file matches the expected format and is completely valid
	var is_file_valid = validate_file_format(save_path, expected_format)
	
	# If the downloaded file isn't valid, simply remove it from storage and push and error
	if not is_file_valid:
		DirAccess.remove_absolute(save_path)
		push_error("[Toolkit]: It appears the downloaded file isn't valid or supported from the expected format! " + 
		"You could redo the operation and simply save the file as is or ensure that the URL points to " + 
		"a downloadable file that's supported natively in Godot! '%s'" % url)
		return false
	
	# Otherwise accept it as a successful operation
	return true
## UTILITIES:
## Checks whether a file matches an expected format.
## (NOTE: The expected format are case insensitive and current supports
## json, zip, png, jpg/jpeg, webp, mp3, wav, and ogg vorbis files)
## (Utility Function)
func validate_file_format(file_path: String, expected_format: String) -> bool:
	# Retrieve the downloaded file from storage
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		push_error("[Toolkit]: It appears we've failed to open and check whether the file matches the expected format! " + 
		"Please ensure the file is natively supported in the function and in Godot! '%s'" % file_path)
		return false
	
	# Retrieve the first 12 bytes from the downloaded file
	var magic_bytes = file.get_buffer(12)
	file.close()
	# Store the resulting validation
	var is_file_valid: bool = false
	
	# Ensure the downloaded file matches the expected format, if it doesn't, remove the downloaded file
	match expected_format.to_lower().replace(" ", "").replace(".", ""):
		"png":
			is_file_valid = magic_bytes.slice(0, 8) == PackedByteArray([
				0x89, 0x50, 0x4E, 0x47,
				0x0D, 0x0A, 0x1A, 0x0A
			])
		"jpg", "jpeg":
			is_file_valid = magic_bytes.slice(0, 3) == PackedByteArray([0xFF, 0xD8, 0xFF])
		"webp": 
			var is_riff = magic_bytes.slice(0, 4) == PackedByteArray([0x52, 0x49, 0x46, 0x46])
			var is_webp = magic_bytes.slice(8, 12) == PackedByteArray([0x57, 0x45, 0x42, 0x50])
			is_file_valid = is_riff and is_webp
		"mp3":
			# Attempt to load the audio file, if it fails, confirm its not a valid MP3 file
			var mp3_stream = AudioStreamMP3.load_from_file(file_path)
			is_file_valid = mp3_stream != null and mp3_stream.get_length() > 0.0
		"wav":
			# Check if the WAV file is riff and wave
			var is_riff = magic_bytes.slice(0, 4) == PackedByteArray([0x52, 0x49, 0x46, 0x46])
			var is_wave = magic_bytes.slice(8, 12) == PackedByteArray([0x57, 0x41, 0x56, 0x45])
			is_file_valid = is_riff and is_wave
		"ogg":
			is_file_valid = magic_bytes.slice(0, 4) == PackedByteArray([0x4F, 0x67, 0x67, 0x53])
		"json":
			# Retrieve the json string from the downloaded file
			var json_string = FileAccess.get_file_as_string(file_path)
			var parsed_json = JSON.parse_string(json_string)
			
			if parsed_json == null:
				is_file_valid = false
			else:
				is_file_valid = true
		"zip": 
			# Create a new zip reader that attempts to open the downloaded zip file
			var zip_reader = ZIPReader.new()
			var error = zip_reader.open(file_path)
			
			# If it fails to open it, the file isn't a valid zip file
			is_file_valid = error == OK
			zip_reader.close()
	
	# Return the resulting validation
	return is_file_valid
#endregion
# ==========================================
