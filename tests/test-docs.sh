#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

REPO=$(dirname "$(dirname "$SM")")

# The reference of this repository names every skill, every agent and every command it has.
OUT=$(cat "$REPO/docs/reference/skills.md")
for md in "$REPO"/src/*/skills/*/SKILL.md; do
  name=$(basename "$(dirname "$md")")
  contains "skills.md lists $name" "### $name"
done
OUT=$(cat "$REPO/docs/reference/agents.md")
for md in "$REPO"/src/*/agents/*.md; do
  contains "agents.md lists $(basename "$md" .md)" "### $(basename "$md" .md)"
done
OUT=$(cat "$REPO/docs/reference/cli.md")
for cmd in $(sed -nE 's/^  ([a-z][a-z-]*)\) shift; .*/\1/p' "$SM") version; do
  contains "cli.md documents $cmd" "\`tomorrow-skills $cmd"
done

# A fixture: the reference comes from the sources, and a hand edit is drift.
sandbox
cp -R "$(dirname "$SM")" bin
mkdir -p src/tomorrow-skills/skills/frame src/tomorrow-skills/agents src/tomorrow-extra/skills/extra
printf '{"description": "The core."}\n' >src/tomorrow-skills/plugin.json
printf '{"description": "A module."}\n' >src/tomorrow-extra/plugin.json
cat >src/tomorrow-skills/skills/frame/SKILL.md <<'MD'
---
name: frame
description: Frame a change. Use on "cadrons".
invocation: explicit
---

# Frame

Framing is cheap thinking
that saves rework.

## Steps

Not in the reference.
MD
# A hub (ADR 0038): a checklist and evals, or build refuses it.
mkdir -p src/tomorrow-extra/skills/extra/evals
echo "- [ ] done: manual" >src/tomorrow-extra/skills/extra/checklist.md
echo '{"evals": [{"id": "a", "prompt": "p", "assertions": [{"name": "n", "type": "contains", "value": "v"}]}]}' \
  >src/tomorrow-extra/skills/extra/evals/evals.json
jq -n '{should_trigger: [range(8) | "x"], should_not_trigger: [range(8) | "y"]}' >src/tomorrow-extra/skills/extra/evals/triggers.json
cat >src/tomorrow-extra/skills/extra/SKILL.md <<'MD'
---
name: extra
description: Do the extra thing.
invocation: auto
---

Extra, because it helps.
MD
cat >src/tomorrow-skills/agents/reviewer.md <<'MD'
---
name: reviewer
description: Reviews a diff in a fresh context. Use for any review.
access: read
role: reviewer
---

You review a change you did not write.
MD

expect "build writes the reference" 0 bin/tomorrow-skills build
contains "and says so" "docs/reference"
OUT=$(cat docs/reference/skills.md)
contains "skills: counted" "ships 2 skills in 2 plugins"
contains "skills: the core comes first" "## tomorrow-skills"
contains "skills: name, invocation and what it does" "| [\`frame\`](#frame) | explicit | Frame a change. |"
if grep -q cadrons docs/reference/skills.md; then echo "FAIL  skills: trigger phrases leak"; FAILS=$((FAILS + 1)); else echo "ok    skills: trigger phrases are dropped"; fi
contains "skills: the first paragraph, on one line" "Framing is cheap thinking that saves rework."
if grep -q 'Not in the reference' docs/reference/skills.md; then echo "FAIL  skills: more than the first paragraph"; FAILS=$((FAILS + 1)); else echo "ok    skills: only the first paragraph"; fi
contains "skills: a module skill" "| [\`extra\`](#extra) | auto | Do the extra thing. |"
contains "skills: the source is linked" "(../../src/tomorrow-extra/skills/extra/SKILL.md)"
OUT=$(cat docs/reference/agents.md)
contains "agents: plugin, access, role" "| [\`reviewer\`](#reviewer) | \`tomorrow-skills\` | read | reviewer | Reviews a diff in a fresh context. |"
contains "agents: the first paragraph" "You review a change you did not write."
OUT=$(cat docs/reference/cli.md)
contains "cli: a command with its description" "- \`tomorrow-skills check\`: run the project's checks"
contains "cli: a wrapped description is joined" "on the change in a fresh headless session."
contains "cli: commands grouped by module" "Commands: \`audit\`, \`protected\`."
if grep -q '(ADR ' docs/reference/cli.md; then echo "FAIL  cli: internal ADR references leak"; FAILS=$((FAILS + 1)); else echo "ok    cli: no internal ADR references"; fi

expect "no drift right after a build" 0 bin/tomorrow-skills build --check
echo "edited" >>docs/reference/skills.md
expect "a hand edit of the reference is drift" 1 bin/tomorrow-skills build --check
contains "it names the reference" "drift: docs/reference"
bin/tomorrow-skills build >/dev/null
sed -i 's/^description: Do the extra thing.$/description: Do something else./' src/tomorrow-extra/skills/extra/SKILL.md
expect "a changed skill is drift until the build" 1 bin/tomorrow-skills build --check
expect "the build brings the reference back in line" 0 bin/tomorrow-skills build
expect "and the check passes again" 0 bin/tomorrow-skills build --check

done_testing
