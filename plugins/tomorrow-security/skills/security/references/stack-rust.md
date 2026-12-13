# Rust

The shared Rust reference (ADR 0038): each hub that declares `stacks: [rust]` gets this whole file; read
the section of the hub you are in.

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
