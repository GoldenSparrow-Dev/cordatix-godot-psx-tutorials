# How to Open a Lab Door with an ID Badge in Godot 4

![In a pale tiled lab, a keycard reader beside a blue steel door blinks red as you walk up and the door stays shut; you take an ID badge from a crate across the room and come back, the reader's lamp turns green, and the door swings open onto the lab, where you walk in](badge_door.gif)

A locked door is the oldest trick in a facility, and the easiest to get wrong: a reader that opens for anyone, or for no one. One script on any door: a reader that opens it only for a player who carries the badge, its lamp green for them and blinking red for anyone else, with signals to hang a buzz and a latch click on.

**Script:** [`badge_door.gd`](badge_door.gd) · Godot 4.3 or newer

## How to use it

1. Put `badge_door.gd` on an empty `Node3D` beside your door: that node is the reader. It builds a small plate and lamp of its own.
2. Set `door` to the node that moves: a leaf whose origin is its hinge (`open_degrees` turns it about its up axis) or a sliding door (`open_slide`).
3. Put your player in the group "player". Call `BadgeDoor.give(player)` when it picks the badge up and `BadgeDoor.take(player)` when it is used up; badges are kept on the player as metadata, so nothing about your inventory is assumed. `badge_id` names the badge, for several doors.
4. Set `reach`, `open_time` and `stay_open`; connect `granted`, `denied`, `opened` and `closed`.

## What it needs

- Godot 4.3 or newer (the Compatibility renderer is enough).
- A door of your own that moves as one node, and a player node in the group "player".

## Try it free

The code needs no file of any pack. [Cordatix PSX Facility Free Sampler](https://cordatix.itch.io/cordatix-psx-facility-free) has the lab room from the GIF, with its door and the ID badge, to walk through; the sampler has no reader model (the reader in the GIF is the script's own plate), and the keycard readers are in the Facility Kit.

## Tested

In Godot 4.3 and 4.7.2, on stand-in nodes in an empty project: far away it stays shut and quiet; without the badge the lamp blinks and denied fires once; a badge for another door does not open it; with the badge granted fires, the lamp turns green and the door opens; it waits while you stand there and shuts after the delay; take the badge and it denies again.

## The devlog and the pack

The step-by-step walkthrough comes as a devlog on itch.io on 14 December 2026; this README is the tutorial until then. It is written for [Cordatix PSX Facility Kit](https://cordatix.itch.io/cordatix-psx-facility-kit), a PS1-style asset pack by [Cordatix](https://cordatix.itch.io) for Godot 4, Unity, Unreal and Blender.

The code is MIT licensed ([LICENSE](../LICENSE)). The pictures show Cordatix asset packs and are not covered by the MIT license.
