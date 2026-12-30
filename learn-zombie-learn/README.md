# Learn Zombie Learn

A single-player Roblox zombie game that teaches networking. Fight through a maze of streets and houses to reach the trophy (or big red button). Reaching it drops every zombie in town and unlocks the next of five levels.

## Play

Open `LearnZombieLearn.rbxl` in Roblox Studio and press **Play**. If you publish it, set the server size to 1; only the first player controls the game.

## Controls

| Action | Control |
| --- | --- |
| Move and jump | Standard Roblox controls |
| Attack | **Q**, left click, or the Attack button |
| Hold a weapon | **1** to **9** (**0** for fists) |
| Use a medkit | **H** |
| Shockwave (once unlocked) | **E** |
| Dash (once unlocked) | **R** |
| Invisibility (once unlocked) | **F** |
| Teleport (once unlocked) | **T** |

## Questions and rewards

Each level starts with a question for a weapon. Glowing crates in the maze ask more: **orange** for a weapon, **purple** for a superpower, and **white with a red cross** for a medkit, which restores 60 health when you press **H**. Zombies freeze while you answer. You have 16 seconds. Whether you are right, wrong or too slow, the correct answer and why stay on screen until you press a key or click.

You need **3 correct answers** in a level to unlock its trophy or button. A used crate disappears and a new one appears at a random spot, so there is always another question to find. Questions are drawn at random from 100, with no repeats until all have been asked, and their choices are shuffled. The count of correct answers resets when a level restarts.

A new weapon goes straight into your hand, and your weapons and powers are listed at the bottom of the screen. Clearing a level removes all weapons, powers and medkits, so each level starts from scratch. After being defeated you keep them, and the current level restarts with a new maze.

**Weapons:** Baseball Bat, Sword, Battle Axe, Spear, War Hammer, Katana, Scythe, Laser Saber, Blaster.

**Powers:** Double Jump, Super Speed, Super Jump, Shield, Regeneration, Super Strength, Frost Touch, Shockwave, Vitality, Dash, Invisibility (5 seconds), Teleport (up to two streets ahead, through walls).

**Zombies:** walkers, fast runners (level 2+) and tough brutes (level 3+).

## Editing

Balance and levels are in `src/shared/Config.lua`; questions are in `src/server/Questions.lua`. Rebuild with [Rojo](https://rojo.space/):

```sh
rojo build default.project.json -o LearnZombieLearn.rbxl
```

Run the logic checks with the [Luau CLI](https://github.com/luau-lang/luau) from this folder:

```sh
luau tests/game.test.luau
```
