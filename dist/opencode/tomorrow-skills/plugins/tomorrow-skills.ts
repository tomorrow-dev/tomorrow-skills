// Tomorrow Skills guards for opencode: refuse --no-verify and a direct push to the default branch before
// the bash tool runs them. The git hooks of `tomorrow-skills setup` hold the same guards at commit and push.
import type { Plugin } from "@opencode-ai/plugin"
import fs from "fs"
import path from "path"
import { fileURLToPath } from "url"

// Installed as a symlink into dist/opencode/<plugin>/plugins/: the CLI is bin/ of the same checkout.
const here = path.dirname(fs.realpathSync(fileURLToPath(import.meta.url)))
const local = path.resolve(here, "../../../../bin/tomorrow-skills")
const cli = fs.existsSync(local) ? local : "tomorrow-skills"

export const TomorrowSkills: Plugin = async (ctx) => ({
  "tool.execute.before": async (input, output) => {
    if (input.tool !== "bash") return
    const command: unknown = output.args?.command
    if (typeof command !== "string") return
    const proc = Bun.spawn([cli, "guard", "bash", "--command", command], {
      cwd: ctx.directory,
      stdout: "ignore",
      stderr: "pipe",
    })
    if ((await proc.exited) === 2) throw new Error((await new Response(proc.stderr).text()).trim())
  },
})
