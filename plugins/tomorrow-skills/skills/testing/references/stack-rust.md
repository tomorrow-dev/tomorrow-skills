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
