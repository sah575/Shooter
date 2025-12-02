# PARTICLE UP — Mini GDD

## Notes
- **Health on respawn:** Players respawn with a fixed health value.
- **Slide keeps momentum:** Sliding preserves horizontal speed.

---

## Core Concept
**Particle Up** is a fast, movement-driven 2D multiplayer platformer-shooter with two modes:
- **Roguelike climb (solo/coop):** Start on the ground floor and fight upward through a tower of hostile floors to reach the top.
- **PvP arena (last-one-standing):** Short rounds in compact arenas; pick up weapons, outplay friends, be the final survivor.

---

## Design Pillars
- **Precision:** Inputs and physics are tight and predictable.
- **Accessibility:** Easy to learn, hard to master; readable UI and simple default mappings.
- **Fast-Paced Flow:** Combat and traversal feel like a bullet train; minimal downtime.

---

## GAMEPLAY LOOP

### RogueLike
1. Spawn on the first floor with no weapons.  
2. Explore the floor, collect weapons.  
3. Engage enemies using movement-based combat.  
4. Proceed to next floor.  
5. If died respoawn at the floor.
6. Repeat until reaching the top or losing every respoawn point (run ends).  

Instead of restarting run right away when you die you lose a respoawn point and respoawn at floor.
When out of respoawn points you die.

In this gameplay loop we have 2 kind of upgrades split as weapon mastery and tech upgrades.

## Main Features & Mechanics

### Movement
- **Horizontal Move:** Classic left/right ground movement with responsive acceleration.
![Alt Text](./gifs/walk.gif)
- **Jump & Air Control:** Tuned airtime with controllable in-air drift.
![Alt Text](./gifs/jump.gif)
- **Crouch (Cover):** Stationary low profile; cannot shoot while crouched.
![Alt Text](./gifs/crouch.gif)
- **Slide:** Crouch while running to slide briefly; smaller hitbox, preserves momentum.
![Alt Text](./gifs/slide.gif)
- **Dive (Grapple Body):** Lunge forward; on contact, grab the first enemy and carry them to your landing point.
![Alt Text](./gifs/dive.gif)

### Combat

#### Movement-Based
- **Slide Tackle:** Sliding into an enemy deals impact damage/knockdown.
- **Dive Slam:** Dropping while holding an enemy stuns them on impact for a short duration.

#### Kick
- **Melee Kick:** Quick close-range hit that deals damage and knockback.

#### Ranged Weapons
- **Pistol:** Low damage, medium range.
- **Shotgun:** High close-range burst.
- **Autogun:** Medium range, high fire rate.
- **SMG:** Short range, very high fire rate.

| Weapon   | Ammo | Range | Damage | Speed | Recoil | F_Rate |
|----------|------|-------|--------|-------|--------|--------|
| Pistol   | ⭐⭐  | ⭐⭐   | ⭐      | ⭐⭐    | ⭐      | ⭐⭐     |
| Shotgun  | ⭐    | ⭐    | ⭐⭐⭐   | ⭐⭐    | ⭐⭐⭐    | ⭐      |
| Autogun  | ⭐⭐  | ⭐⭐   | ⭐⭐     | ⭐⭐    | ⭐⭐     | ⭐⭐     |
| SMG      | ⭐⭐  | ⭐    | ⭐      | ⭐⭐    | ⭐⭐⭐    | ⭐⭐⭐    |

#### Melee Weapons
- **Axe:** High damage, medium range, slower recovery.
- **Broom (Staff):** Low damage, long reach, medium recovery.
- **Knife:** High damage, short reach, fast recovery.

| Weapon | Range | Damage | Recover Rate |
|--------|-------|--------|--------------|
| Axe    | ⭐⭐   | ⭐⭐⭐    | ⭐            |
| Broom  | ⭐⭐⭐  | ⭐      | ⭐⭐           |
| Knife  | ⭐    | ⭐⭐     | ⭐⭐           |

#### Throwables
- **Grenade:** Timed AoE explosion after a short fuse.
- **Molotov:** Ignites an area on impact; lingering damage/zone denial.

#### Specials
- **Sniper:** High-velocity, very long range, fast projectile.
- **Chainsaw:** Devastating at point-blank.
- **RPG:** Long-range explosive; high splash damage.

### Weapon Mastery
Weapon mastery is a skill tree for each weaopn it reamins even if run ends the only way it restes is you upgrade another weapon. U can master only one weapon.
Player gain weapon mastery by killing people with the gun you want to master.

#### Genaral Masteries
- slide shooting
- faster reload
- less recoil
- faster reload
- slide reload

#### Pistol 
- richocet bullet 
- double hold
- reverse double hold
- precise shoot (headshot removes head armor)

#### Shotgun
- double load
- pushes player back
- piere enemies
- break doors

#### AutoGun
- aim (minimum recoil)
- sharp_eye (dots where you are aiming)
- damage gets higher more you shoot 

#### SMG
- doube hold
?

### Tech Upgarde 
Player gets tech upgrades before starting run and to get the the player must spend tech points gathered from runs.
Player gets tech points runs trough collecting them.

- More round lifes
- Throwed mele weapons damages(axe, knife)
- Slide tackles enemies
- Slide velocity boost
- Dive holds people
- Dive velocity boost
- Dive takes enemy gun automaticly if player has no gun
- Double jump
- Enemies explode
- Enmeies drop ammo
- Pick gun you start with
- Have some gun mastery at start
- Kick pushes enemeis further


---

## Environment
- **Breakable Glass (walls/floors):** Shatter via gunfire or dives to open new routes.
- **Mines:** Detonate on contact.
- **Turrets:** Auto-target players in line of sight.
- **Cover Objects:** Tables/crates that can be pushed or flipped into cover.
- **Physics Props:** Barrels, crates, etc., with standard physics interactions.

---

## PvP Mode (Last-One-Standing)
- Players spawn at randomized points without weapons; guns spawn around the arena.
- Eliminate opponents; last living player wins the round.
- Short round timer; optional shrinking safe zone or hazard escalation (tunable).

---

## Target Platform & Audience

### Target Platform
- PC (keyboard/mouse and controller support).

### Target Audience
- Players who enjoy fast movement shooters and co-op challenges with friends.

---

## Visual Style
- **Pixel Art:** Clean silhouettes for readability; VFX emphasize speed and impact.
- **Scale:** 1 meter = **16 px** (level design and animations aligned to this grid).

---

## Balancing Legend
- ⭐ = low / short / slow  
- ⭐⭐ = medium  
- ⭐⭐⭐ = high / long / fast
