extends Camera2D

@export var allow_camera_controls:bool = true

@export var zoom_sensitivity:float = 0.2
var zoom_enabled:bool = true

# panning variables
var _rmb_clicked_pos:Vector2
var _rmb_clicked_pos_local:Vector2
var _pan_start_pos:Vector2
var _is_panning:bool = false
var _handle_rmb_release:bool = true
var _panning_touch_mode:bool = false

# client camera
var client_camera_slew_speed = 0.5

# pinch zooming variables
var _is_pinch_zooming:bool = false
var _pinch_zoom_start_zoom:float = 0
var _pinch_zoom_start_pos:Vector2 = Vector2()

# zooming variables
@export var _zoom:float = 1.0:
	get():
		return _zoom
	set(val):
		if val != 0:
			_zoom = val
			zoom = Vector2(_zoom, _zoom)
			# signal that zoom changed
			zoomed.emit(_zoom)

signal zoomed(z:float)

# convert screen coordinates to world coordinates
func screen_to_world(screen_pos) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_pos

# convert world coordinates to screen coordinates
func world_to_screen(world_pos) -> Vector2:
	#return get_global_transform_with_canvas() * world_pos
	return get_canvas_transform() * world_pos

func _ready():
	# ensure that this camera is the current camera
	make_current()

func _unhandled_input(event):
	
	if !allow_camera_controls: return
	
	# MOUSE BUTTON
	if event is InputEventMouseButton:
		
		# LEFT MOUSE BUTTON
		if event.button_index == MOUSE_BUTTON_LEFT:
			
			# PRESSED
			if event.pressed:
				pass
			# RELEASED
			else:
				pass
		
		# RIGHT MOUSE BUTTON
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			
			# PRESSED
			if event.pressed:
				
				# start panning
				_panning_touch_mode = false
				_handle_rmb_release = false
				_is_panning = true
				_rmb_clicked_pos = event.global_position
				_rmb_clicked_pos_local = event.position
				_pan_start_pos = global_position
				get_viewport().set_input_as_handled()
			
			# RELEASED
			else:
				# stop panning
				_is_panning = false
				if _handle_rmb_release:
					get_viewport().set_input_as_handled()
		
		# WHEEL UP	
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed and !Input.is_key_pressed(KEY_SHIFT):
			_set_camera_zoom(_zoom * (1.0 + zoom_sensitivity), event.position)
			
		# WHEEL DOWN
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed and !Input.is_key_pressed(KEY_SHIFT):
			_set_camera_zoom(_zoom * (1.0 - zoom_sensitivity), event.position)
	
	# MOUSE MOTION
	elif event is InputEventMouseMotion:
		# if panning
		if _is_panning and !_panning_touch_mode:
			# if RMB was held and moved enough to be considered a "pan" or "drag", consume the RMB release event
			if event.position.distance_to(_rmb_clicked_pos_local) > 2:
				_handle_rmb_release = true
			global_position = _pan_start_pos - ((event.global_position - _rmb_clicked_pos)/_zoom)
	# TOUCH SCREEN
	elif event is InputEventScreenTouch or InputEventScreenDrag:
		if event is InputEventScreenTouch:
			if event.double_tap:
				var world_pos = screen_to_world(event.position)
				global_position = world_pos
			
			# PRESSED
			if event.pressed:
				# start panning
				_handle_rmb_release = false
				_is_panning = true
				_rmb_clicked_pos = screen_to_world(event.position)
				_rmb_clicked_pos_local = event.position
				_pan_start_pos = global_position
				_panning_touch_mode = true
				get_viewport().set_input_as_handled()
			
			# RELEASED
			else:
				if _panning_touch_mode:
					# stop panning
					_is_panning = false
					if _handle_rmb_release:
						get_viewport().set_input_as_handled()
		# drag mode
		elif event is InputEventScreenDrag:
			# if panning in touch mode
			if _is_panning and _panning_touch_mode:
					global_position = _pan_start_pos - ((event.position - _rmb_clicked_pos_local) / _zoom)
		if _is_pinch_zooming:
			print("pinch zooming not impl")
			#_set_camera_zoom(Touchscreen.get_pinching_scale() * _pinch_zoom_start_zoom, Vector2(0,0), false)
			#global_position = screen_to_world(Touchscreen._pinching_current_midpoint - Touchscreen._pinching_start_midpoint)
			
	
	# TRACKPAD GESTURES
	elif event is InputEventGesture:
		if event is InputEventMagnifyGesture:
			_zoom = _zoom * event.factor
		elif event is InputEventPanGesture:
			global_position += event.delta

func _set_camera_zoom(z:float,screen_pos:Vector2, adjust_position:bool = true):
	
	if !zoom_enabled:
		return
	
	# position before zoom
	var prev_pos = screen_to_world(screen_pos)
	# update zoom
	_zoom = z
	# position after zoom
	if adjust_position:
		global_position -= screen_to_world(screen_pos) - prev_pos
