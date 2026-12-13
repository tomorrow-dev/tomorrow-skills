# Stack: Rust

The shared Rust reference (ADR 0038). Each hub reads the section titled with its name.

## Code quality (`code-quality`)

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
