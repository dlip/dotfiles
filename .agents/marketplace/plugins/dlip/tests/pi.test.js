import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { fileURLToPath } from "node:url";
import dlip from "../extensions/dlip.js";

test("Pi routes namespaced commands to their own skill and preserves arguments", async () => {
  const commands = new Map();
  const messages = [];
  dlip({
    registerCommand: (name, command) => commands.set(name, command),
    sendUserMessage: (text, options) => messages.push({ text, options }),
  });

  const args = { project: "check", design: "new map $1", pm: "status", team: "" };
  assert.equal(commands.size, Object.keys(args).length);
  for (const [name, input] of Object.entries(args)) {
    const command = commands.get(`dlip:${name}`);
    await command.handler(input);
    const { text, options } = messages.shift();
    const path = fileURLToPath(new URL(`../skills/${name}/SKILL.md`, import.meta.url));
    assert.ok(text.includes(`location="${path}"`));
    assert.ok(text.includes(readFileSync(path, "utf8")));
    assert.ok(text.endsWith(`/dlip:${name} ${input}`.trimEnd()));
    assert.equal(options.deliverAs, "followUp");
  }
  assert.equal(messages.length, 0);
});
