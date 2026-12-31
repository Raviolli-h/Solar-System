# Brain Quest: Zombie Escape

A cooperative Roblox zombie game with subject-based quizzes. Explore a large maze of streets and houses to discover the hidden trophy (or big red button); there is no beacon showing where it is. Reaching it drops every zombie in town and unlocks the next of five levels, each bigger than the last.

## Play

Open `LearnZombieLearn.rbxl` in Roblox Studio and press **Play**. Set the published experience's server size above 1 to play with others.

You start in an office lobby. Walk up to a door to choose your topic:

- **Networking** (blue door): 100 questions.
- **FPGA / VHDL** (green door): VHDL, flip-flops, LUTs, timing and state machines.
- **Maths**: KS2-style arithmetic, fractions, measures, geometry and reasoning.
- **English**: grammar, punctuation, vocabulary, reading and inference.
- **Our World**: geography, flags, capitals, space, animals and the human body.
- **Science**: KS2-style plants, magnets, forces, materials, circuits and living things.
- **Coding**: sequences, logic, basic programming and online safety.
- **GCSEs Core**: walk through the opening on the right of the office to reach separate GCSE Maths, Science and English doors.

Each player chooses a topic independently. Players choosing the same topic join the same world and share its level and answer progress; different topics run separately. Each topic has its own hint posters and scenery; coding levels have slightly smaller mazes. Sit on the desk chairs or sofas, and use the coffee machine's prompt to drink a coffee in the lobby. Press **L** twice or tap **Back to office** twice to return independently. Finishing level 5 returns everyone in that world to the lobby.

## Controls

| Action | Control |
| --- | --- |
| Move and jump | Standard Roblox controls |
| Attack | **Q**, left click, or the Attack button |
| Hold a weapon | **1** or **2** (**0** for fists) |
| Use a medkit | **H** |
| Shockwave (once unlocked) | **E** |
| Dash (once unlocked) | **R** |
| Invisibility (once unlocked) | **F** |
| Teleport (once unlocked) | **T** |

On touch devices, move and jump with Roblox's standard controls. The circular controls on the right let you tap **ATTACK**, **ABILITY** or **MEDKIT**, and **SWITCH** cycles through fists and acquired weapons. Passive powers are marked **AUTO**; double jump uses the jump control twice. Tap a quiz answer; long explanations can be scrolled before tapping **Continue**. Attacks assist aim toward nearby zombies but still cannot hit through walls or beyond the weapon's reach.

## Audio

The office and levels have quiet instrumental music, which is lowered further while a question or explanation is open. Use the **MUSIC** and **SFX** buttons at the top to control them independently; settings last for the current session. Effects accompany attacks, hits, damage, questions, powers, healing and level outcomes.

The music is [Lo-fi Bossa A](https://create.roblox.com/store/asset/9043989807/Lofi-Bossa-A) and [Chill](https://create.roblox.com/store/asset/1837780120/Chill), both from Roblox's Creator Store. Sounds are also Creator Store audio. Audio availability and permissions can change; if a track or effect does not play in a published experience, check its Creator Store listing and the experience's audio permissions.

## Questions and rewards

Answer with keys **1**, **2** or **3**, or click a choice.

Each player gets a weapon question when they enter a level. Glowing crates in the maze ask more: **orange** for a weapon, **purple** for a superpower, and **white with a red cross** for a medkit, which restores 60 health. Only the answering player pauses and cannot be hit; other players and zombies keep moving. You have 16 seconds. Whether you are right, wrong or too slow, the correct answer and why stay on screen until you press a key or click. After a correct answer, zombies flee from that player for a short time, but can still pursue other players.

You need several correct answers in a level to unlock its trophy or button: **3** on level 1, then **4, 5, 6 and 7**. There are always exactly four crates in the maze: one medkit and three reward crates, including at least one weapon and one power. A used crate disappears and one of the same kind appears at a random spot before the question opens. Questions are drawn at random from the chosen topic, with no repeats until all have been asked, and their choices are shuffled. The count of correct answers resets when a level restarts.

A new weapon goes straight into your hand. Each player carries their own **two weapons** and **one power**: a third weapon pushes out the oldest one (the other moves to slot 1 and the new one takes slot 2), and a new power replaces the current one. Clearing a level removes everyone's weapons, powers and medkits. A defeated player loses their own items and respawns in the same level; other players keep playing.

**Weapons:** Baseball Bat, Sword, Battle Axe, Spear, War Hammer, Katana, Scythe, Laser Saber, Blaster.

**Powers:** Double Jump, Super Speed, Super Jump, Shield, Regeneration, Super Strength, Frost Touch, Shockwave, Vitality, Dash, Invisibility (5 seconds), Teleport (up to two streets ahead, through walls).

**Zombies:** walkers, fast runners (level 2+) and tough brutes (level 3+). Fallen zombies are replaced on random streets away from you, so their numbers stay steady. Each level gives them more health, speed and damage.

## How zombies move

They work like the Pac-Man ghosts, choosing a street at each block and never turning back except at a dead end. Eye colour shows the behaviour:

| Eyes | Behaviour when hunting |
| --- | --- |
| Red | Heads straight for you |
| Pink | Aims two blocks ahead of where you face |
| Cyan | Works with a red-eyed zombie to close in from the other side |
| Orange | Hunts from far away, but backs off to its corner when close |

They alternate between scattering to their corners (7 seconds) and hunting (20 seconds), turning round at each switch. They target the nearest visible player and lock on within 3 blocks (measured along the streets), following until more than 5 blocks away. Invisible players and players answering a question are ignored. After a correct answer, a nearby zombie flees from that player and cannot bite them: 7 seconds on level 1, down to 3 on level 5. Zombies can still chase and bite other players.

Unlike the ghosts, they measure distance along the streets rather than in a straight line, because these mazes have dead ends.

## Editing

Balance and levels are in `src/shared/Config.lua`; questions are in `src/server/Questions.lua`, `src/server/FpgaQuestions.lua`, `src/server/SchoolQuestions.lua` and `src/server/GCSEQuestions.lua`, and posters are in `src/server/Posters.lua`. Rebuild with [Rojo](https://rojo.space/):

```sh
rojo build default.project.json -o LearnZombieLearn.rbxl
```

Run the logic checks with the [Luau CLI](https://github.com/luau-lang/luau) from this folder:

```sh
luau tests/game.test.luau
```
