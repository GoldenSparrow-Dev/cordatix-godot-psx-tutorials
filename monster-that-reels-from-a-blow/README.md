# How to Make a Monster Reel from a Heavy Blow in Godot 4

![Boiler goes down, from the player's eyes in Godot 4 with the PSX look on: in a cellar-brick corridor of the rotting house it comes on after a heavy sledgehammer blow, the next blow drops it and it lies on its chest on the floor under the bulb](monster_reel.gif)

A monster that takes a hit should show it. One script on any monster knocks a burst of what it is made of off it where a weapon lands (flat unshaded squares, never blood), counts a hit on a head sphere twice, and lets a heavy blow, one at or above a stagger threshold, break whatever the monster was doing and push it back, away from the player, over exactly the length of its Hit clip. A hit alone only flinches it, and never in the middle of an attack.

**Script:** [`monster_reel.gd`](monster_reel.gd) · Godot 4.3 or newer

## How to use it

1. Make the monster a `CharacterBody3D` with its model under it (a `Skeleton3D` with a bone called `Head`, an `AnimationPlayer` with clips called `Hit` and `Death`) and a collision shape, and attach `monster_reel.gd` to the `CharacterBody3D`. Put your player in the group `player`.
2. A weapon calls `hit(amount, point)` on what it found, then `stagger(amount)` if the target has it. The head sphere sits on physics layer 9 (`hurtbox_layer`): a ray or blow that looks for areas on that layer and calls `hit()` on them counts double (`head_multiplier`).
3. Set `max_hp`, `stagger_threshold`, `stagger_push` (metres a unit), `chip_colour`, `chip_size`, `chips` and `chips_float` (dust drifts, plaster falls), or `hit_effects` off for no burst. Call `begin_attack(seconds)` where your own attack starts; connect `hurt`, `staggered` and `died`.

## What it needs

- Godot 4.3 or newer (the Compatibility renderer is enough).
- A rigged model with a Head bone and Hit and Death clips; without them the script still runs (the head box is left out, and the push takes 0.6 s).

## Try it free

The code needs no file of any pack. The Cordatix PSX Horror Free Sampler has Papered with every clip (Hit and Death among them) to put it on; the full pack's sixteen monsters do this through their enemy script, with the same names.

## Tested

In Godot 4.3 and 4.7.2, on a stand-in body in an empty project: a hit takes its amount and flinches; one burst of 14 flat unshaded squares of the monster's colour starts at the point given, or at the chest, and is freed after; none with hit_effects off; a ray that looks for layer 9 finds the head sphere, which doubles a hit and passes the stagger on undoubled; a hit in the middle of an attack does not break it; a stagger below the threshold does nothing; at it the attack breaks, Hit plays and the body is pushed back from the player, at most 1.2 m; two staggers at once are one blow; a wall stops the push; a dead body takes no more hits.

## The devlog and the pack

The step-by-step walkthrough comes as a devlog on itch.io on 20 December 2026; this README is the tutorial until then. It is written for [Cordatix PSX Horror Monsters](https://cordatix.itch.io/haunted-psx-monsters), a PS1-style asset pack by [Cordatix](https://cordatix.itch.io) for Godot 4, Unity, Unreal and Blender.

The code is MIT licensed ([LICENSE](../LICENSE)). The pictures show Cordatix asset packs and are not covered by the MIT license.
