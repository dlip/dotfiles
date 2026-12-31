import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

// Resolve by file so an unrelated /skill:team cannot intercept /dlip:team.
export default function dlip(pi) {
  for (const name of ["project", "design", "pm", "team"]) {
    const path = fileURLToPath(new URL(`../skills/${name}/SKILL.md`, import.meta.url));
    const skill = readFileSync(path, "utf8");
    const description = skill.match(/^description: "(.*)"$/m)?.[1];
    pi.registerCommand(`dlip:${name}`, {
      description: description?.replaceAll("$dlip:", "/dlip:") ?? `Run /dlip:${name}`,
      handler: async (args) => {
        const invocation = args ? `/dlip:${name} ${args}` : `/dlip:${name}`;
        pi.sendUserMessage(
          `<skill name="dlip:${name}" location="${path}">\n${skill}</skill>\n\n${invocation}`,
          { deliverAs: "followUp" },
        );
      },
    });
  }
}
