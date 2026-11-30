class_name Layers
## Physics layer bits. Names match [layer_names] in project.godot.

const WORLD := 1 << 0 ## tiles, solid props (barrels)
const PLAYER := 1 << 1
const DEBRIS := 1 << 2 ## shells: collide with the world only, never stop bullets
const PICKUP := 1 << 3 ## guns and bombs lying on the ground
const ONE_WAY := 1 << 4 ## one-way platforms
const HURTBOX := 1 << 5 ## areas that take bullet damage (turret)

## What bullets and hitscan shots test against.
const SHOT_MASK := WORLD | PLAYER | PICKUP | HURTBOX
