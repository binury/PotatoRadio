extends Control

signal play_url(url)

signal stop
signal set_volume(volume)
signal set_name(name)
signal set_current_time(time)
signal set_duration(time)

func show():
	visible = true

func hide():
	visible = false


func set_owner_name(name: String):
	$Panel / OwnerLabel.text = "%s's Radio" % name

var current_thumbnail = null

func set_thumbnail_default():
	if current_thumbnail == "": return
	current_thumbnail = ""
	$Panel / TextureRect.texture = preload("res://mods/PotatoRadio/Prop/prop_potato_radio.png")



func set_current_time(time: float):
	$Panel / PlaybackSlider.value = time

func set_current_time_label(seconds: int):
	var hours = seconds / 3600
	var minutes = (seconds / 60) % 60
	var sec = seconds % 60

	var formated = ""
	if hours > 0:
		formated = "%d:%02d:%02d" % [hours, minutes, sec]
	else:
		formated = "%d:%02d" % [minutes, sec]

	$Panel / CurrentTime.text = formated

func set_unowned_radio():
	$Panel / HBoxContainer / stop.text = "Stop Listening"
	$Panel / HBoxContainer / play.visible = false

func set_thumbnail(url: String):
	if current_thumbnail == url: return
	current_thumbnail = url
	print("setting thumbnail")

	var http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.connect("request_completed", self, "_http_request_completed")


	var error = http_request.request(url)
	if error != OK:
		push_error("An error occurred in the HTTP request.")

func _http_request_completed(result, response_code, headers, body):
	print("*".repeat(100))
	print("REQUEST COMPLETED")
	print("*".repeat(100))
	var image = Image.new()
	var content_type = ""


	for header in headers:
		if header.begins_with("Content-Type:"):
			content_type = header.strip_edges().split(":")[1].strip_edges()
			break
	print(content_type)
	var error = ERR_UNAVAILABLE


	match content_type:
		"image/png":
			error = image.load_png_from_buffer(body)
		"image/jpeg", "image/jpg":
			error = image.load_jpg_from_buffer(body)
		"image/bmp":
			error = image.load_bmp_from_buffer(body)
		"image/tga":
			error = image.load_tga_from_buffer(body)
		"image/webp":
			error = image.load_webp_from_buffer(body)
		_:
			push_error("Unsupported image format or Content-Type not found.")
			return

	if error != OK:
		push_error("Couldn't load the image from the buffer.")
		return

	var texture = ImageTexture.new()
	texture.create_from_image(image)
	$Panel / TextureRect.texture = texture


func set_title(name: String):
	$Panel / SongName.text = name

func _on_play_pressed():
	var url = $Panel / URL.text
	var regex = RegEx.new()
	# We need to remove lists here (or fix this thru yt-dlp)
	# TODO remove pp, si, ...
	regex.compile("(?<=(\\?|&))list=\\w+")
	url = regex.sub(url, "")
	url = url.trim_suffix("?")

	emit_signal("play_url", url)
	# TODO: Don't hide?
	# hide()
	var button = $Panel/HBoxContainer/stop
	button["text"] = "pause"

func set_url(url: String):
	var text_box = $Panel / URL
	if text_box:
		text_box.text = url

func _on_URL_text_changed(new_text):
	accept_event()

func _on_close_pressed():
	hide()


func _on_stop_pressed():
	var Chat = get_node_or_null("/root/ToesSocks/Chat")
	var Players = get_node_or_null("/root/ToesSocks/Players")
	var button: Button = $Panel/HBoxContainer/stop
	var current_text = button["text"]
	if current_text == "pause":
		button["text"] = "unpause"
		Chat.emote_as(Players.get_username(Players.local_player), "paused the radio", "Grey", true)
	emit_signal("stop")
	else:
		button["text"] = "pause"
		Chat.emote_as(Players.get_username(Players.local_player), "resumed the radio", "Grey", true)
		_on_play_pressed()



func _on_music_vol_value_changed(value):
	var music_label = $Panel / muc_vol / VBoxContainer / music_label
	emit_signal("set_volume", value)
	music_label.text = str(value * 100.0) + "%"


func _on_PlaybackSlider_value_changed(value: float) -> void:
	pass # Replace with function body.
	set_current_time(value)
