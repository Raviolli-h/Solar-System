# Network Survival

A Roblox Studio free-for-all that also supports solo practice. When at least one player is present, a 10-second countdown starts. Everyone begins with fists and can jump. Three networking questions appear: at the start and after each of two 45-second fighting periods. Each question has a visible 8-second countdown; a correct answer grants a weapon. Incorrect answers show the right answer and an explanation; incorrect or missed answers grant nothing. The review closes after 10 seconds or when the player presses Continue; combat continues during the review.

Players respawn and keep earned weapons until all three questions are complete. In multiplayer, sudden death then begins: eliminated players spectate, and the last surviving participant wins. Players who join during a match wait in the lobby for the next one.

A solo match adds a stationary **Practice Dummy** that takes damage and respawns. After the third question, knock it out to win.

## Open in Roblox Studio

Open `NetworkSurvival-Arena.rbxl` in Roblox Studio and click **Play** to try solo practice. For multiplayer, select **Server & Clients** with at least two clients in the **Test** tab, then start the test. Publish the experience when ready. The older place files are previous versions.

The server creates the arena, lobby, remotes, and tools at runtime. The included place is not a published Roblox experience.

## Editing the source

To rebuild the included place after editing the scripts, install [Rojo](https://rojo.space/) and run `rojo build default.project.json -o NetworkSurvival-Arena.rbxl` from this folder. Alternatively, use the Rojo Studio plugin to sync the project, or set it up manually:

1. Create a new **Baseplate** experience in Roblox Studio.
2. In Explorer, create a **Folder** named `NetworkSurvival` inside `ServerScriptService`.
3. Add a **ModuleScript** named `Questions` inside that folder and replace its contents with `src/server/Questions.lua`.
4. Add a **Script** named `SurvivalServer` inside the same folder and replace its contents with `src/server/SurvivalServer.server.lua`.
5. Add a **LocalScript** named `SurvivalClient` inside `StarterPlayer > StarterPlayerScripts` and replace its contents with `src/client/SurvivalClient.client.lua`.
6. Start from a new Baseplate to avoid conflicts with existing game scripts.

## Controls

- Move and jump using Roblox's standard controls.
- Press **Q** (or the **Attack** button) to attack with whatever you are holding: your fists, or an equipped weapon.
- Press **1**, **2**, or **3** to equip an earned weapon. Clicking/tapping also attacks while something is equipped. The bottom buttons can also be used to select fists or weapons.
- Your health appears under the match status; other players' health appears above their characters.
- Choose an answer using the on-screen buttons. Questions are timed independently for each round.

Answers and combat damage are checked on the server. Adjust the round timings and weapon values in `SurvivalServer.server.lua`, and edit the question bank in `Questions.lua`.

To check the question bank with the [Luau CLI](https://github.com/luau-lang/luau), run `luau tests/questions.test.luau` from this folder.
To test server combat with mocked Roblox objects, install Node.js and the Luau CLI, then run `node tests/combat.test.cjs`.
