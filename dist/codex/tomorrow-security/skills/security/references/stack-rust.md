# Stack: Rust

Shared stack reference (ADR 0038): each hub that declares `rust` gets this file as
`references/stack-rust.md`. One section per hub; read the one for the hub you are in.

## Testing

Read when the project has a `Cargo.toml`.

Sources: The Rust Book ch. 11 "Writing automated tests" (doc.rust-lang.org/book, re-read 2026-12); The
Cargo Book `cargo test` (Rust 1.9x, 2026-12); cargo-nextest docs (nexte.st, 0.9, read 2026-12); proptest
book (proptest-rs.github.io, proptest 1.x); cargo-mutants (mutants.rs, 25.x, re-read 2026-12);
insta docs (insta.rs, 1.x); rstest docs (rstest 0.2x).

### Layout

- Unit tests in the same file: `#[cfg(test)] mod tests { use super::*; #[test] fn … }`. They can reach
  private items; prefer testing through the module's public functions anyway.
- Integration tests in `tests/*.rs`: each file is a crate that sees only the public API. Shared helpers
  in `tests/common/mod.rs`.
- Doc tests in `///` examples run with `cargo test --doc`; they keep docs honest.
- Async: `#[tokio::test]` (with `start_paused = true` to control time).

### Commands

- One test: `cargo test rejects_expired` (substring filter), one integration file: `cargo test --test api`.
- Full: `cargo test --all-targets --all-features` plus `cargo test --doc` (nextest does not run doc tests).
- `cargo nextest run`: one process per test, faster on large suites, retries reported as flaky
  (`--retries 2` to detect, not to hide).
- `#[should_panic(expected = "…")]` names the panic; without `expected` any panic passes.
- `#[ignore = "reason, #123"]`, never a bare `#[ignore]`; run them with `--ignored` in a separate job.

### Properties, tables, snapshots

- `proptest!` with strategies (`any::<T>()`, ranges, `prop_compose!`), `prop_assert_eq!`; commit
  `proptest-regressions/`. Round trip for every `Serialize`/`Deserialize` or `FromStr`/`Display` pair.
- Table cases with `rstest` (`#[rstest] #[case(…)]`).
- `insta` snapshots for wide outputs, reviewed with `cargo insta review`, never accepted blindly.

### Doubles

Traits at the boundaries you do not own (HTTP, clock, filesystem), a fake implementation in tests;
`mockall` only for those traits, not for your own logic. Databases: a real Postgres via `sqlx::test`
(creates and drops a database per test) or Testcontainers.

### Mutation

`cargo mutants --in-diff <(git diff <base>)` on the change; `cargo mutants -f src/pricing.rs` on a
critical file. Exit 0 means no surviving mutant; skip equivalent ones with `#[mutants::skip]` and a
comment saying why.

## Code quality

Read when the change is in `*.rs` files or a `Cargo.toml`, and you refactor, clean up, review or design a public
API.

Sources (read 2026-12): Rust API Guidelines checklist <https://rust-lang.github.io/api-guidelines/checklist.html>;
Clippy documentation <https://doc.rust-lang.org/clippy/> (stable Rust, 2026-12); rustfmt
<https://rust-lang.github.io/rustfmt/>; cargo-semver-checks <https://github.com/obi1kenobi/cargo-semver-checks>
(0.x, 2026-12); The Rust Reference on `#[non_exhaustive]`.

### The oracle first

| Check | Command | Bar |
|---|---|---|
| Format | `cargo fmt --all -- --check` | exit 0 |
| Lint | `cargo clippy --all-targets --all-features -- -D warnings` | exit 0; an `#[allow(clippy::…)]` carries a reason (`#[expect(…, reason = "…")]` on Rust 1.81+) |
| Docs | `RUSTDOCFLAGS="-D warnings" cargo doc --no-deps` | exit 0, no broken intra-doc link |
| Public API break | `cargo semver-checks` (library crates) | no unplanned major change |
| Unused deps | `cargo machete` or `cargo udeps` (optional) | nothing new |

Builds and Clippy on a large workspace are heavy: run them where the project says heavy builds run (a build host,
CI), not on a laptop that also runs the agent.

### Rust smells and their cure

| Smell | Cure |
|---|---|
| `unwrap()` / `expect()` outside tests and proven invariants | Return `Result` and use `?`; an `expect` that stays says why it cannot fail |
| `clone()` to quiet the borrow checker | Borrow (`&T`, `&str`, `&[T]`), restructure ownership, or `Cow` when sometimes owned |
| `String` / `Vec<T>` parameters that are only read | `&str`, `&[T]`, or `impl AsRef<str>` (C-CALLER-CONTROL) |
| `Box<dyn Error>` or `String` as a library's error | A dedicated error enum implementing `std::error::Error` (C-GOOD-ERR); `thiserror` in libraries, `anyhow` only in binaries |
| `bool` and `u32` arguments with meaning | Newtypes and enums (C-NEWTYPE, C-CUSTOM-TYPE) |
| A public struct with public fields | Private fields plus constructors and getters (C-STRUCT-PRIVATE), or `#[non_exhaustive]` |
| A long `match` repeated over the same enum in many places | A method on the enum, or a trait |
| `unsafe` without a `// SAFETY:` comment | State the invariant that makes it sound, next to the block |

### API guidelines checklist (C-*)

The full checklist of the Rust API Guidelines, by area. In a review of a library's public API, cite the code
(`C-GOOD-ERR`) with the finding; the codes are what Rust reviewers search for.

- **Naming:** C-CASE (RFC 430 casing), C-CONV (`as_` free, `to_` expensive, `into_` consuming), C-GETTER (no `get_`
  prefix), C-ITER (`iter`, `iter_mut`, `into_iter`), C-ITER-TY (iterator type names match their method),
  C-FEATURE (feature names without `use-` or `with-`), C-WORD-ORDER (consistent word order).
- **Interoperability:** C-COMMON-TRAITS (derive `Debug`, `Clone`, `Copy`, `PartialEq`, `Eq`, `Hash`, `PartialOrd`,
  `Ord`, `Default`, `Display` where they make sense), C-CONV-TRAITS (`From`, `TryFrom`, `AsRef`, `AsMut`),
  C-COLLECT (`FromIterator`, `Extend`), C-SERDE (`Serialize`/`Deserialize` behind a `serde` feature), C-SEND-SYNC
  (types are `Send` and `Sync` where possible; test it), C-GOOD-ERR (error types implement `Error`, `Send`, `Sync`,
  meaningful `Display`), C-NUM-FMT (binary number types implement `Binary`, `Octal`, `LowerHex`, `UpperHex`),
  C-RW-VALUE (generic `R: Read` and `W: Write` taken by value).
- **Macros:** C-EVOCATIVE, C-MACRO-ATTR, C-ANYWHERE, C-MACRO-VIS, C-MACRO-TY.
- **Documentation:** C-CRATE-DOC, C-EXAMPLE (every public item has an example), C-QUESTION-MARK (examples use `?`),
  C-FAILURE (document `# Errors`, `# Panics`, `# Safety`), C-LINK, C-METADATA (`Cargo.toml` fields), C-RELNOTES,
  C-HIDDEN (no unhelpful implementation details in rustdoc).
- **Predictability:** C-SMART-PTR (no inherent methods on smart pointers), C-CONV-SPECIFIC (conversions live on the
  more specific type), C-METHOD (functions with a clear receiver are methods), C-NO-OUT (no out-parameters),
  C-OVERLOAD (operator overloads are unsurprising), C-DEREF (only smart pointers implement `Deref`), C-CTOR
  (constructors are static inherent methods, `new`).
- **Flexibility:** C-INTERMEDIATE (expose intermediate results), C-CALLER-CONTROL (the caller decides where to copy
  and place data), C-GENERIC (minimise assumptions with generics), C-OBJECT (traits are object-safe when useful as
  trait objects).
- **Type safety:** C-NEWTYPE, C-CUSTOM-TYPE (arguments convey meaning through types, not `bool` or `Option`),
  C-BITFLAG (`bitflags`, not enums, for sets of flags), C-BUILDER (builders for complex values).
- **Dependability:** C-VALIDATE (functions validate their arguments), C-DTOR-FAIL (destructors never fail),
  C-DTOR-BLOCK (a blocking destructor has a non-blocking alternative).
- **Debuggability:** C-DEBUG (all public types implement `Debug`), C-DEBUG-NONEMPTY (never an empty `Debug`).
- **Future proofing:** C-SEALED (sealed traits protect against downstream impls), C-STRUCT-PRIVATE (private
  fields), C-NEWTYPE-HIDE (newtypes hide implementation details), C-STRUCT-BOUNDS (no duplicated derived trait
  bounds on data structures).
- **Necessities:** C-STABLE (public dependencies of a stable crate are stable), C-PERMISSIVE (a permissive license
  compatible with the ecosystem).

### Refactoring tools

- Rename, extract function, inline, move item: rust-analyzer assists; `cargo check` after each step.
- Characterization in Rust: `insta` snapshots (`cargo insta test`, then `cargo insta review`) on the current
  output; `proptest` once the behaviour is pinned.

## Security

Versions: Rust 1.9x stable, `cargo-audit` 0.21, `cargo-deny` 0.18, `sqlx` 0.8, checked 2026-12-13.
Sources: RustSec advisory database <https://rustsec.org/>; cargo-deny book
<https://embarkstudios.github.io/cargo-deny/>; ANSSI "Secure Rust Guidelines"
<https://anssi-fr.github.io/rust-guide/>; the Rustonomicon on `unsafe`; research `skills-veille-2026-12.md`
§3.2.

### Dependencies

- `cargo audit` (RustSec) in `tomorrow-skills audit`; `cargo deny check` for advisories, licences, banned
  crates and allowed sources (no git dependencies from unknown hosts).
- `cargo build --locked` in CI; `Cargo.lock` committed for binaries.
- `build.rs` and proc macros run code at build time: review them in a new dependency like an install
  script.

### `unsafe`

- `#![forbid(unsafe_code)]` in crates that do not need it. Where it is needed: a `// SAFETY:` comment per
  block stating the invariant, kept small, wrapped in a safe API; run tests under Miri.
- Memory-safety findings are in scope only inside `unsafe`, FFI and their callers.

### Injection and input

- SQL: `sqlx::query!`/`query_as!` or `.bind()`; `format!` into a query string is SQL injection (CWE-89).
- Processes: `std::process::Command::new(prog).arg(x)`, never `sh -c` with interpolated input (CWE-78).
- Paths: join under a root, then `canonicalize` and check `starts_with(root)` (CWE-22).
- Deserialization: `serde` with `#[serde(deny_unknown_fields)]` on input types; cap body sizes in the
  web framework (axum `DefaultBodyLimit`, actix `PayloadConfig`) before parsing.

### Panics and arithmetic

- `unwrap()`, `expect()`, indexing and `as` casts on input are a denial of service waiting: return errors
  on request paths.
- Integer overflow wraps silently in release builds: `checked_*`/`saturating_*` for amounts, sizes and
  lengths from input, or `overflow-checks = true` in the release profile.

### Secrets and crypto

- Wrap secrets in `secrecy::SecretString` (redacted `Debug`, zeroised on drop); never derive `Debug` on a
  struct holding a key.
- Constant-time comparison with `subtle::ConstantTimeEq`; randomness from `rand::rngs::OsRng` or
  `getrandom`; passwords with the `argon2` crate (Argon2id); TLS via `rustls` with verification on
  (`danger_accept_invalid_certs(true)` is a finding outside tests).

## Architecture

Read when shaping a Rust workspace, a crate's public API, its error types, or deciding whether a trait is
warranted.

Versions: Rust stable (1.9x), edition 2024, checked 2026-12-13. Sources: Rust API Guidelines
<https://rust-lang.github.io/api-guidelines/> (C-* items, read 2026-12); The Cargo Book, "Workspaces" and
"Features" (read 2026-12); cargo-semver-checks <https://github.com/obi1kenobi/cargo-semver-checks>;
`thiserror` 2.x and `anyhow` 1.x docs; research `skills-veille-2026-12.md` §4.3 and §4.4.

### Crates and visibility

- Start with one crate and modules; split into a workspace when a part needs its own compile unit,
  release cadence or dependency set (a CLI and a library, a proc macro, a heavy optional backend). Every
  crate boundary is a public API to maintain.
- Default to `pub(crate)`; `pub` only for what the crate promises. Re-export the public surface from
  `lib.rs` so internal moves are not breaking.
- Dependencies point inward: the domain crate does not depend on `axum`, `sqlx` or `tokio`; adapters do.

### Traits and generics

- A trait at the second implementation, or at an external boundary a test must fake (clock, HTTP, store).
  One implementation behind a trait is indirection without a payoff.
- Generics over `dyn Trait` when the set of types is known at compile time; `dyn` for plugin-like sets or
  to cut compile times.
- Newtypes for domain values (`struct OrderId(Uuid)`, `struct Cents(i64)`): illegal states unrepresentable,
  no mixed-up arguments.

### Errors

- Libraries: one error `enum` per crate (or per module boundary) with `thiserror`, `#[non_exhaustive]`,
  implementing `std::error::Error + Send + Sync + 'static` (C-GOOD-ERR). Applications: `anyhow` (or
  `eyre`) at the top, with context.
- An API error enum maps to Problem JSON in one `IntoResponse` impl, never per handler.

### Compatibility

- Semver: a public type, function, trait method or enum variant removed or changed is a major bump;
  `#[non_exhaustive]` on public enums and structs that will grow. Check with `cargo semver-checks` in the
  project check for library crates.
- Features are additive: enabling one never removes API or changes behaviour of another (Cargo Book).
