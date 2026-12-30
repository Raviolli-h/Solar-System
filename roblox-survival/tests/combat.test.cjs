const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { spawnSync } = require("node:child_process");

const source = fs.readFileSync(path.join(__dirname, "../src/server/SurvivalServer.server.lua"), "utf8");
const start = source.indexOf("local function attack(player, isPunch)");
const router = source.indexOf("action.OnServerEvent:Connect", start);
const end = source.indexOf("\nPlayers.PlayerRemoving:Connect", router);
if (start < 0 || router < 0 || end < 0) {
  throw new Error("Could not locate the server combat handler");
}

const harness = fs.readFileSync(path.join(__dirname, "combat.test.luau"), "utf8")
  .replace("-- ATTACK_CODE", source.slice(start, router))
  .replace("-- ROUTER_CODE", source.slice(router, end));
const directory = fs.mkdtempSync(path.join(os.tmpdir(), "network-survival-test-"));
const testFile = path.join(directory, "combat.luau");
try {
  fs.writeFileSync(testFile, harness);
  const result = spawnSync(process.env.LUAU || "luau", [testFile], { stdio: "inherit" });
  if (result.error) throw result.error;
  process.exitCode = result.status ?? 1;
} finally {
  if (fs.existsSync(testFile)) fs.unlinkSync(testFile);
  fs.rmdirSync(directory);
}
