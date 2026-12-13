#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

S=$(dirname "$SM")/../src/tomorrow-skills/skills/architecture/scripts
A=$S/adr-lint.sh
P=$S/api-lint.sh

adr() { # adr <file> <status> <alternatives section> <consequences section>
  printf -- '---\nstatus: %s\n---\n\n# Title\n\n## Context\n\nWhy.\n\n## Decision\n\nWe will.\n\n%s\n\n%s\n' "$2" "$3" "$4" >"$1"
}
ALTS=$'## Alternatives considered\n\n- **Postgres:** relational.\n- **DynamoDB:** managed. Against: lock-in.'
CONS=$'## Consequences\n\n- Easier joins.\n- Harder to scale writes past one node.'

# adr-lint
sandbox
git config user.email t@t && git config user.name t
expect "adr: --help exits 0" 0 "$A" --help
expect "adr: an unknown option is a usage error" 64 "$A" --nope
expect "adr: no ADR folder is a skip" 3 "$A"
contains "adr: and says so" "no ADR folder"
mkdir -p docs/adr
expect "adr: an empty folder is a skip" 3 "$A"
printf '# ADRs\n' >docs/adr/README.md
cp "$S/../references/adr-template.md" docs/adr/template.md
adr docs/adr/0001-use-postgres.md accepted "$ALTS" "$CONS"
adr docs/adr/0002-use-queues.md proposed "$ALTS" "$CONS"
expect "adr: sound ADRs pass" 0 "$A"
contains "adr: README and template are not ADRs" "2 ADRs checked, 0 finding(s)"
mkdir sub && (cd sub && expect "adr: runs from a subfolder" 0 "$A") && cd "$(git rev-parse --show-toplevel)" || exit 1
adr docs/adr/0002-use-cron.md proposed "$ALTS" "$CONS"
expect "adr: a duplicate number fails" 1 "$A"
contains "adr: and names both files" "number 0002 is also used by 0002-use-cron.md"
rm docs/adr/0002-use-cron.md
adr docs/adr/3-Bad_Name.md proposed "$ALTS" "$CONS"
expect "adr: a bad name fails" 1 "$A" docs/adr
contains "adr: and says the pattern" "NNNN-lowercase-slug.md"
rm docs/adr/3-Bad_Name.md
adr docs/adr/0003-one-option.md proposed $'## Alternatives considered\n\n- **Only this.**' "$CONS"
expect "adr: one alternative fails" 1 "$A"
contains "adr: and counts it" "1 alternative(s) listed"
rm docs/adr/0003-one-option.md
adr docs/adr/0003-madr.md accepted $'## Considered Options\n\n### Option A\n\n* Good, because fast\n\n### Option B\n\n* Bad, because slow' $'## Consequences\n\n* Good, because simple\n* Bad, because one more service'
expect "adr: MADR options as subheadings count" 0 "$A"
adr docs/adr/0004-rosy.md proposed "$ALTS" $'## Consequences\n\n- Everything gets easier.\n- Faster builds.'
expect "adr: no cost in the consequences fails" 1 "$A"
contains "adr: and says so" "names no cost"
adr docs/adr/0004-rosy.md proposed "$ALTS" ""
expect "adr: no consequences section fails" 1 "$A"
contains "adr: and says which" "no Consequences section"
adr docs/adr/0004-rosy.md maybe "$ALTS" "$CONS"
expect "adr: an unknown status fails" 1 "$A"
contains "adr: and names it" "unknown status 'maybe'"
adr docs/adr/0004-rosy.md superseded "$ALTS" "$CONS"
expect "adr: superseded without a successor fails" 1 "$A"
printf 'superseded-by: 0009\n' >>docs/adr/0004-rosy.md
expect "adr: a successor that does not exist fails" 1 "$A"
contains "adr: and names it" "superseded by 0009"
sed -i 's/0009/0002/' docs/adr/0004-rosy.md
expect "adr: superseded by an existing ADR passes" 0 "$A"
printf -- '# 5. Nygard style\n\n## Status\n\nAccepted\n\n## Context\n\nx\n\n%s\n\n%s\n' "$ALTS" "$CONS" >docs/adr/0005-nygard.md
expect "adr: a Status section is read" 0 "$A"
git add -A && git commit -q -m "docs: adrs" && git branch -M main
sed -i 's/^status: accepted/status: superseded\nsuperseded-by: 0002/' docs/adr/0001-use-postgres.md
expect "adr: changing only the status of an accepted ADR passes" 0 "$A" --base main
sed -i 's/Easier joins/Easier joins and reports/' docs/adr/0001-use-postgres.md
expect "adr: editing an accepted ADR fails" 1 "$A" --base main
contains "adr: and says to supersede it" "accepted ADR edited beyond its status"
git checkout -q -- docs/adr/0001-use-postgres.md && rm docs/adr/0003-madr.md
expect "adr: deleting an accepted ADR fails" 1 "$A" --base main
contains "adr: and says so" "accepted ADR deleted"
git checkout -q -- docs/adr
expect "adr: an unknown base is a usage error" 64 "$A" --base nope

# api-lint
sandbox
expect "api: --help exits 0" 0 "$P" --help
expect "api: an unknown option is a usage error" 64 "$P" --nope
expect "api: a missing spec file is a usage error" 64 "$P" nope.yaml
expect "api: without Spectral it skips" 3 env PATH=/usr/bin:/bin SPECTRAL= "$P"
contains "api: and says the API is unchecked" "Spectral not installed"
SP=${SPECTRAL:-$(command -v spectral || true)}
if [ -z "$SP" ]; then
  echo "skip  api: Spectral not installed, ruleset tests not run (set SPECTRAL to run them)"
  done_testing
  exit
fi
expect "api: no spec found is a skip" 3 env SPECTRAL="$SP" "$P"
contains "api: and says so" "no OpenAPI document"
cat >bad.openapi.yaml <<'EOF'
openapi: 3.1.0
info: {title: T, version: 1.0.0, description: d, contact: {name: a}}
servers: [{url: https://api.example.com}]
tags: [{name: orders, description: o}]
paths:
  /getOrders:
    get:
      operationId: getOrders
      description: d
      tags: [orders]
      responses:
        '200': {description: ok}
  /order_items/{id}:
    get:
      operationId: getItem
      description: d
      tags: [orders]
      parameters: [{name: id, in: path, required: true, schema: {type: string}}]
      responses:
        '200': {description: ok}
        '404':
          description: nf
          content:
            application/json:
              schema:
                type: object
                properties:
                  message: {type: string}
                  stackTrace: {type: string}
EOF
expect "api: a bad spec fails" 1 env SPECTRAL="$SP" "$P"
contains "api: verbs in paths" "paths-no-verbs"
contains "api: snake_case paths" "paths-kebab-case"
contains "api: no 4xx documented" "operation-4xx-response"
contains "api: errors without Problem JSON" "error-response-problem-json"
contains "api: stack trace fields" "no-stack-trace-field"
rm bad.openapi.yaml
cat >openapi.yaml <<'EOF'
openapi: 3.1.0
info: {title: T, version: 1.0.0, description: d, contact: {name: a}}
servers: [{url: https://api.example.com}]
tags: [{name: orders, description: o}]
paths:
  /order-items/{id}:
    get:
      operationId: getItem
      description: d
      tags: [orders]
      parameters: [{name: id, in: path, required: true, schema: {type: string}}]
      responses:
        '200': {description: ok}
        '404':
          description: nf
          content:
            application/problem+json:
              schema:
                type: object
                properties:
                  type: {type: string}
                  title: {type: string}
                  status: {type: integer}
                  detail: {type: string}
EOF
expect "api: a sound spec passes" 0 env SPECTRAL="$SP" "$P"
printf 'extends: [[spectral:oas, off]]\n' >.spectral.yaml
expect "api: the project ruleset wins" 0 env SPECTRAL="$SP" "$P"
contains "api: and is named" "ruleset .spectral.yaml"

done_testing
