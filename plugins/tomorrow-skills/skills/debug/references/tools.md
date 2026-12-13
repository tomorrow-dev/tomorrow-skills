# Tools

Read when you need to see inside a running program: a debugger, a fuller stack trace, history search,
system calls. Versions pinned as read in 2026-12.

Sources: Node.js 22 "Debugging guide" (nodejs.org/en/learn, read 2026-12); Python 3.13 `pdb`,
`faulthandler`, `traceback` documentation; The Rust Book and `std::backtrace` (Rust 1.83); Go 1.23
Delve documentation; Git `git-log(1)` pickaxe options and `git-blame(1)` (Git 2.47); Chrome DevTools
documentation (developer.chrome.com/docs/devtools, read 2026-12).

## History

- `git log -S'<string>'` finds the commits that added or removed a string; `-G'<regex>'` the commits
  whose diff matches; add `-p` and a path.
- `git blame -w -C -C <file> -L <a>,<b>` shows who changed those lines, ignoring moves and whitespace;
  `git log -L <a>,<b>:<file>` follows a range through history.
- `git diff <good>..<bad> -- package-lock.json Cargo.lock` lists the dependency versions that moved.

## Stack traces and crashes

- Node: `node --stack-trace-limit=100`, `--enable-source-maps` for TypeScript, `--trace-uncaught`,
  `--unhandled-rejections=strict`.
- Python: `python -X faulthandler` for hard crashes, `python -X dev`, `traceback.print_stack()`.
- Rust: `RUST_BACKTRACE=1` (or `full`), `RUST_LOG=debug` with `tracing`/`env_logger`.
- Go: `GOTRACEBACK=all`; `go test -race` for data races.
- Shell: `bash -x script.sh` or `set -x`; `set -euo pipefail` to stop at the first error.

## Debuggers

- Node and browsers: `node --inspect-brk`, then Chrome DevTools or the editor; conditional breakpoints
  and logpoints avoid editing code. Vitest: `vitest --inspect-brk --no-file-parallelism`.
- Python: `breakpoint()` (pdb), `python -m pdb -c continue script.py` for post-mortem.
- Rust and C: `rust-gdb`, `rust-lldb`, `lldb`; Go: `dlv test`.
- A watchpoint (`watch x` in gdb or lldb) stops on the write that changes a value.

## Outside the program

- `strace -f -e trace=file,network <cmd>` (Linux) or `dtruss` (macOS): which files and sockets it
  really touches; finds "wrong config file loaded".
- The network panel or `curl -v` for the exact request and response; `tcpdump` as a last resort.
- `env | sort` diffed between the working and broken environments.

## Logging during a hunt

Temporary logs go to stderr with a marker (`DEBUG-<topic>`) so they are easy to find and remove. They
come out before the commit; the checklist greps for the common forms. Durable logging belongs to the
`observe` hub.
