#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

S=$(dirname "$SM")/../src/tomorrow-skills/skills/testing/scripts
R=$S/detect-test-runner.sh
L=$S/lint-test-smells.sh
M=$S/mutate-diff.sh

# detect-test-runner
sandbox
expect "detect: --help exits 0" 0 "$R" --help
expect "detect: a missing directory is a usage error" 64 "$R" /nonexistent
expect "detect: an empty project has no runner" 1 "$R" .
printf '{"devDependencies": {"vitest": "3.2.0", "@playwright/test": "1.55.0"}}\n' >package.json
touch pnpm-lock.yaml
expect "detect: vitest and playwright are found" 0 "$R"
contains "detect: vitest runs once, not in watch mode" "pnpm exec vitest run"
contains "detect: playwright with its one-file command" "pnpm exec playwright test <file>"
printf '[package]\nname = "x"\n' >Cargo.toml
mkdir -p supabase/tests
expect "detect: cargo and pgTAP are found" 0 "$R" .
contains "detect: cargo" "cargo"
contains "detect: pgTAP runs with the Supabase CLI" "supabase test db"

# lint-test-smells
sandbox
expect "lint: --help exits 0" 0 "$L" --help
expect "lint: a missing file is a usage error" 64 "$L" nope.test.ts
cat >clean.test.ts <<'EOF'
import { calc } from "./calc";
it("adds the shipping fee", () => {
  expect(calc(10)).toBe(15);
});
it.skip("waits for the tax rules, #412", () => {});
test("toast", async () => { await expect(page.getByRole("status")).toBeVisible(); });
EOF
expect "lint: a clean file passes" 0 "$L" clean.test.ts
cat >bad.test.ts <<'EOF'
vi.mock("./price-calculator");
vi.mock("stripe");
it.only("runs alone", () => {});
it.skip("broken", () => {});
test("toast", async () => {
  await page.waitForTimeout(2000);
  expect(await page.locator(".toast").isVisible()).toBe(true);
  expect(true).toBe(true);
  await page.waitForTimeout(500); // test-smell: allow, measuring the debounce on purpose
});
EOF
expect "lint: smells fail" 1 "$L" bad.test.ts
contains "lint: an own-module mock" "bad.test.ts:1: own-module-mock"
contains "lint: a focused test" "bad.test.ts:3: focused"
contains "lint: a skip without a ticket" "bad.test.ts:4: skip-no-reason"
contains "lint: a hard wait" "bad.test.ts:6: hard-wait"
contains "lint: a non-retrying assertion" "bad.test.ts:7: non-retrying-assert"
contains "lint: a tautology" "bad.test.ts:8: tautology"
contains "lint: counts the findings, not the allowed line nor the third-party mock" "FAIL: 6 test smell(s)"
printf '#[test]\n#[ignore]\nfn slow() {}\n#[ignore = "flaky, #9"]\nfn other() {}\n' >lib_test.rs
expect "lint: a bare #[ignore] fails" 1 "$L" lib_test.rs
contains "lint: names it" "lib_test.rs:2: skip-no-reason"
git add clean.test.ts && git config user.email t@t && git config user.name t && git commit -q -m "test: clean"
expect "lint: without files it reads the tracked test files" 0 "$L"
cd / && expect "lint: no file outside git is a usage error" 64 "$L"

# mutate-diff
sandbox
git config user.email t@t && git config user.name t
mkdir -p src && echo 'export const a = 1;' >src/a.ts && git add -A && git commit -q -m "chore: base"
base=$(git rev-parse HEAD)
expect "mutate: --help exits 0" 0 "$M" --help
expect "mutate: no base is a usage error" 64 "$M"
expect "mutate: an unknown base is a usage error" 64 "$M" nope
expect "mutate: no change is skipped" 3 "$M" "$base" --dry-run
echo 'export const b = 2;' >src/b.ts
echo 'it("b", () => {});' >src/b.test.ts
expect "mutate: JS without Stryker is skipped" 3 "$M" "$base" --dry-run
contains "mutate: and says why" "StrykerJS is not set up"
printf '{"devDependencies": {"@stryker-mutator/core": "9.0.0"}}\n' >package.json
expect "mutate: with Stryker, a dry run prints the command" 0 "$M" "$base" --dry-run
contains "mutate: mutates the changed source file" "stryker run --incremental --mutate src/b.ts"
if printf '%s' "$OUT" | grep -q 'b.test.ts'; then
  echo "FAIL  mutate: the test file is mutated"; FAILS=$((FAILS + 1))
else
  echo "ok    mutate: the test file is left out"
fi
echo 'fn main() {}' >src/main.rs
expect "mutate: Rust changes go to cargo-mutants on the diff" 0 "$M" "$base" --dry-run
contains "mutate: with --in-diff" "cargo mutants --in-diff"
cd / && expect "mutate: outside git is a usage error" 64 "$M" HEAD

done_testing
