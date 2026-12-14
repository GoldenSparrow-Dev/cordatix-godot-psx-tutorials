extends CharacterBody3D
## How to Make a Monster Reel from a Heavy Blow in Godot 4
## Cordatix Godot 4 PSX tutorials, MIT licensed: https://github.com/GoldenSparrow-Dev/cordatix-godot-psx-tutorials
## Written for: https://cordatix.itch.io/haunted-psx-monsters

## What a weapon's blow does to this body: a hit takes health and knocks a burst of the monster's own stuff off at the
## point it landed; a hit on the head box counts double; a blow at or above a threshold breaks an attack and pushes
## the monster back over its Hit clip. A weapon calls hit(amount, point), then stagger(amount) if the target has it.
signal hurt(amount: float)
signal staggered(amount: float)
signal died

@export var max_hp := 100.0
@export var stagger_threshold := 1.0   # a blow's stagger at or above this breaks an attack; below it a hit only flinches
@export var stagger_push := 0.35       # metres of push per unit of stagger, over the Hit clip (at most 1.2)
@export var flinch_gap := 0.9          # seconds between two flinches
@export var hit_effects := true        # off: no burst
@export var chip_colour := Color(0.64, 0.62, 0.57)   # what it is made of: dust, wax, plaster, glass...
@export var chip_size := 0.06          # metres, flat squares
@export var chips := 14
@export var chips_float := false       # dust drifts, plaster and glass fall
@export var chest := 1.1               # metres up: where a burst starts when the weapon gave no point
@export var head_hurtbox := true
@export var head_multiplier := 2.0
@export var head_bone := "Head"
@export var head_radius := 0.13
@export var head_offset := Vector3(0.0, 0.09, 0.02)   # in the bone's frame
@export_range(1, 32) var hurtbox_layer := 9
@export var hit_clip := "Hit"
@export var death_clip := "Death"

var hp := 0.0
var state := "idle"                    # idle, attack, hurt, dead
var _clock := 0.0
var _hurt_at := -100.0
var _stagger_at := -100.0
var _hurt_until := 0.0
var _attack_until := 0.0
var _push_dir := Vector3.ZERO
var _push_left := 0.0
var _push_speed := 0.0
var _anim: AnimationPlayer


## The head box: a weapon's blow that finds it hurts the monster head_multiplier times as much.
class Hurtbox extends Area3D:
	var monster: Node
	var multiplier := 2.0

	func hit(amount: float, at := Vector3.INF) -> void:
		if is_instance_valid(monster):
			monster.hit(amount * multiplier, at)

	func stagger(amount: float) -> void:
		if is_instance_valid(monster):
			monster.stagger(amount)       # the blow's stagger is not doubled


func _ready() -> void:
	hp = max_hp
	var players := find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		_anim = players[0] as AnimationPlayer
	if head_hurtbox:
		_make_hurtbox()


## A sphere on the head bone, on its own physics layer only: it collides with nothing and watches nothing, so only a
## weapon's ray or blow that looks for that layer finds it.
func _make_hurtbox() -> void:
	var skeletons := find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	var skeleton := skeletons[0] as Skeleton3D
	if skeleton.find_bone(head_bone) < 0:
		return
	var attach := BoneAttachment3D.new()
	attach.name = "HeadHurtbox"
	attach.bone_name = head_bone
	skeleton.add_child(attach)
	var box := Hurtbox.new()
	box.monster = self
	box.multiplier = head_multiplier
	box.collision_layer = 1 << (hurtbox_layer - 1)
	box.collision_mask = 0
	box.monitoring = false
	box.position = head_offset
	var shape := CollisionShape3D.new()
	var ball := SphereShape3D.new()
	ball.radius = head_radius
	shape.shape = ball
	box.add_child(shape)
	attach.add_child(box)


## Starts an attack that lasts `seconds` (your own attack code goes here: a clip, a lunge). Only a stagger breaks it.
func begin_attack(seconds: float) -> void:
	if state == "dead" or state == "hurt":
		return
	state = "attack"
	_attack_until = _clock + seconds


## A weapon's hit at a point: health, a burst where it landed, a flinch (never in the middle of an attack).
func hit(amount: float, at := Vector3.INF) -> void:
	if state == "dead":
		return
	hp -= amount
	hurt.emit(amount)
	_burst(at)
	if hp <= 0.0:
		state = "dead"
		_push_left = 0.0
		_play(death_clip)
		died.emit()
		return
	if state == "attack" or _clock - _hurt_at < flinch_gap:
		return
	_hurt_at = _clock
	state = "hurt"
	_hurt_until = _clock + _play(hit_clip)


## A heavy blow, after its hit: at or above stagger_threshold it breaks an attack, plays the Hit clip and pushes the
## body back, away from the player. At most one every 0.35 s, so a shotgun's pellets count as one blow.
func stagger(amount: float) -> void:
	if state == "dead" or amount < stagger_threshold or _clock - _stagger_at < 0.35:
		return
	_stagger_at = _clock
	_hurt_at = _clock
	state = "hurt"
	var length := _play(hit_clip)
	_hurt_until = _clock + length
	var away := Vector3.ZERO
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty() and players[0] is Node3D:
		away = global_position - (players[0] as Node3D).global_position
	away.y = 0.0
	if away.length() < 0.01:
		away = global_transform.basis.z           # its back: a body faces -Z
	_push_dir = away.normalized()
	_push_left = minf(stagger_push * amount, 1.2)
	_push_speed = _push_left / length
	staggered.emit(amount)


## Every physics frame: the push (a wall stops it), then back to idle when the clip or the attack is over.
func _physics_process(delta: float) -> void:
	_clock += delta
	if _push_left > 0.0:
		var step := minf(_push_speed * delta, _push_left)
		var blocked := move_and_collide(_push_dir * step) != null
		_push_left = 0.0 if blocked else _push_left - step
	if state == "hurt" and _clock >= _hurt_until:
		state = "idle"
	elif state == "attack" and _clock >= _attack_until:
		state = "idle"


## Plays a clip and returns its length (0.6 s when the model has no such clip).
func _play(clip: String) -> float:
	if _anim != null and _anim.has_animation(clip):
		_anim.play(clip, 0.05)
		return _anim.get_animation(clip).length
	return 0.6


## What the blow knocked off: flat unshaded squares with the nearest filter, one burst into the running scene so it stays
## where it was struck as the body moves on. Never blood.
func _burst(at: Vector3) -> void:
	if not hit_effects or not is_inside_tree():
		return
	var host: Node = get_tree().current_scene
	if host == null:
		host = get_tree().root
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 0.95
	p.amount = chips
	p.lifetime = 1.0 if chips_float else 0.7
	p.direction = Vector3(0.0, 0.5, 0.0)
	p.spread = 75.0
	p.initial_velocity_min = 0.5 if chips_float else 1.4
	p.initial_velocity_max = 1.3 if chips_float else 3.2
	p.gravity = Vector3(0.0, -0.6, 0.0) if chips_float else Vector3(0.0, -9.8, 0.0)
	var quad := QuadMesh.new()
	quad.size = Vector2(chip_size, chip_size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.albedo_color = chip_colour
	quad.material = mat
	p.mesh = quad
	host.add_child(p)
	p.global_position = at if at != Vector3.INF else global_position + Vector3.UP * chest
	p.emitting = true
	get_tree().create_timer(p.lifetime + 0.6, false).timeout.connect(p.queue_free)
