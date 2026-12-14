class_name BadgeDoor
extends Node3D
## How to Open a Lab Door with an ID Badge in Godot 4
## Cordatix Godot 4 PSX tutorials, MIT licensed: https://github.com/GoldenSparrow-Dev/cordatix-godot-psx-tutorials
## Written for: https://cordatix.itch.io/cordatix-psx-facility-kit
## A badge reader for any door, in Godot 4.3+. Put this script on an empty Node3D beside your door (the reader),
## point `door` at the node that moves (a leaf whose origin is its hinge, or a sliding door), and put your player in
## the group "player". It builds its own reader: a plate with a lamp that is red until it lets you in.
## A player that carries the badge walks up: the lamp goes green and the door opens; it shuts again `stay_open`
## seconds after you leave. Without the badge the lamp blinks red and `denied` fires (hang a buzz on it).
## Give the badge with BadgeDoor.give(player) when the player picks it up; take it with BadgeDoor.take(player).

signal granted
signal denied
signal opened
signal closed

@export var door: Node3D
@export var badge_id := "lab"
@export var open_degrees := -95.0          ## a swinging door turns this far about its own origin (its hinge)
@export var open_slide := Vector3.ZERO     ## a sliding door moves this far (its own units); use either or both
@export var reach := 1.6                   ## metres from the reader, along the floor
@export var open_time := 0.6
@export var stay_open := 3.0
@export var blink_time := 0.8

var is_open := false
var lamp_material := StandardMaterial3D.new()
var player: Node3D
var _t := 0.0          # how open the door is, 0 shut to 1 open
var _hold := 0.0
var _cool := 0.0
var _blink := 0.0
var _rest := Transform3D.IDENTITY


static func give(who: Node, id := "lab") -> void:
	var held: Array = who.get_meta("badges", [])
	if not held.has(id):
		held.append(id)
	who.set_meta("badges", held)


static func take(who: Node, id := "lab") -> void:
	var held: Array = who.get_meta("badges", [])
	held.erase(id)
	who.set_meta("badges", held)


func _ready() -> void:
	if door:
		_rest = door.transform
	var plate := MeshInstance3D.new()
	plate.mesh = BoxMesh.new()
	(plate.mesh as BoxMesh).size = Vector3(0.16, 0.24, 0.04)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.12, 0.13, 0.14)
	plate.material_override = dark
	add_child(plate)
	var lamp := MeshInstance3D.new()
	lamp.mesh = BoxMesh.new()
	(lamp.mesh as BoxMesh).size = Vector3(0.09, 0.06, 0.01)
	lamp.position = Vector3(0, 0.06, 0.022)
	lamp_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lamp.material_override = lamp_material
	add_child(lamp)


func _physics_process(delta: float) -> void:
	if door == null:
		return
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node3D
	var a := global_position
	var near := false
	if player:
		var b := player.global_position
		near = Vector2(a.x - b.x, a.z - b.z).length() < reach
	_cool -= delta
	if near and not is_open and _cool <= 0.0:
		if (player.get_meta("badges", []) as Array).has(badge_id):
			is_open = true
			granted.emit()
		else:
			_cool = blink_time + 0.4        # no badge: blink, buzz, and wait a moment before the next try
			_blink = blink_time
			denied.emit()
	if is_open:
		_hold = stay_open if near else _hold - delta     # it waits while you stand in reach
		if _hold <= 0.0:
			is_open = false
	var before := _t
	_t = move_toward(_t, 1.0 if is_open else 0.0, delta / open_time)
	if before < 1.0 and _t >= 1.0:
		opened.emit()
	if before > 0.0 and _t <= 0.0:
		closed.emit()
	door.transform = _rest * Transform3D(Basis(Vector3.UP, deg_to_rad(open_degrees * _t)), open_slide * _t)
	_blink = maxf(_blink - delta, 0.0)
	var dark := _blink > 0.0 and int(_blink / 0.2) % 2 == 1      # blinks at 2.5 a second, never more
	lamp_material.albedo_color = Color(0.2, 1.0, 0.3) if is_open else (Color(0.2, 0.0, 0.0) if dark else Color(1.0, 0.1, 0.1))
