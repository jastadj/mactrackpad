extends Node2D

func log_msg(msg:String):
	# prefix with timestamp (ms)
	msg = str(Time.get_ticks_msec(), ": ", msg)
	# terminate string
	msg += "\n"
	# append message to text label
	%event_log.text += msg
	# wait 1 processing frame (to allow ui to update) then scroll to end
	await get_tree().process_frame
	%ScrollContainer.scroll_vertical = 0xffff

func _input(event: InputEvent) -> void:
	
	###########
	# Log Events
	
	# MOUSE
	if event is InputEventMouseButton:
		log_msg(str("MouseButton: btn:", event.button_index, ", pressed:", event.pressed, ", pos:", event.global_position))
	
	# GESTURE EVENTS
	elif event is InputEventPanGesture:
		log_msg(str("PanGesture: delta:", event.delta, ", pos:", event.position))
	elif event is InputEventMagnifyGesture:
		log_msg(str("MagnifyGesture: factor:", event.factor, ", pos:", event.position))
	
	# TOUCHSCREEN
	elif event is InputEventScreenTouch:
		log_msg(str("Touch: index ", event.index, ", pos:", event.position, ", canceled:", event.canceled, ", double-tap:", event.double_tap, ", pressed:", event.pressed))

func _on_button_clear_log_pressed() -> void:
	%event_log.text = ""
