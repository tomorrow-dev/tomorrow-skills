# Stack: TypeScript

The shared TypeScript reference (ADR 0038). Each hub reads the section titled with its name.

## Code quality (`code-quality`)

Read when the change is in `*.ts` or `*.tsx` files and you refactor, clean up, review or measure them.

Sources (read 2026-12): TypeScript handbook and `tsconfig` reference <https://www.typescriptlang.org/tsconfig/>
(TypeScript 5.9 and later); typescript-eslint, "Linting with type information" and the `strict-type-checked` config
<https://typescript-eslint.io/users/configs> (v8 and later); Knip documentation <https://knip.dev> (v5 and later); Google
TypeScript style guide <https://google.github.io/styleguide/tsguide.html>.

### The oracle first

The compiler and the linter settle what they can, so a review never argues about it.

| Check | Command | Bar |
|---|---|---|
| Types | `npx tsc --noEmit` (or the project's `typecheck` script) | exit 0 |
| Lint | `npx eslint .` with `typescript-eslint` `strict-type-checked` or the project's config | exit 0, no new `eslint-disable` without a reason on the line |
| Format | `npx prettier --check .` or `npx biome check .` | exit 0; never hand-review formatting |
| Dead code | `npx knip` | no new unused file, export or dependency |
| Duplication | `npx jscpd src` (optional) | no new clone above the project's threshold |

`tsconfig` worth keeping on: `strict`, `noUncheckedIndexedAccess`, `noImplicitOverride`,
`exactOptionalPropertyTypes` when the codebase allows it, `noFallthroughCasesInSwitch`. Turning one off to make
a change compile is a finding.

### TypeScript smells and their cure

| Smell | Why it hurts | Cure |
|---|---|---|
| `any`, `as` casts, `!` non-null assertions | The checker stops checking exactly where the bug is | `unknown` plus a type guard or a schema parse (zod, valibot) at the boundary |
| A boolean flag parameter (`render(true)`) | The call site does not say what it does | Two functions, or an options object with a named field |
| A bag of optional fields standing for several states | Impossible states are representable | A discriminated union on a `kind` or `status` field, with an exhaustive `switch` and a `never` check |
| Strings standing in for ids, money, units | Two `string`s swap silently | Branded types (`type UserId = string & { __brand: 'UserId' }`); money in integer minor units |
| `enum` | Emits runtime code, numeric enums accept any number | A union of string literals, or an `as const` object |
| Barrel files (`index.ts` re-exporting a folder) | Cycles, slow builds and tests, accidental public surface | Import from the module itself; keep a barrel only at a package's public entry |
| Deep `../../..` imports across features | Features coupled through internals | A path alias plus an explicit public module per feature |
| `export default` | Renames drift across imports, grep finds nothing | Named exports |
| Utility types stacked five deep | Unreadable errors and hover types | Name the intermediate types |
| A `utils.ts` that keeps growing | Low cohesion, everything depends on it | Move each helper next to its only caller, or into a named module |

### Refactoring tools

- Rename, move file, extract function or type: the editor's TypeScript language server (it updates imports);
  check with `tsc --noEmit` after each step.
- Codemods across many files: `ts-morph` or `jscodeshift`, run on a clean tree, then review the diff as a
  `refactor:` commit of its own.
- Characterization in TypeScript: Vitest or Jest `toMatchSnapshot()` / `toMatchInlineSnapshot()` on the current
  output, reviewed as code; `vi.useFakeTimers()` and a fixed seed for anything time or random based.
