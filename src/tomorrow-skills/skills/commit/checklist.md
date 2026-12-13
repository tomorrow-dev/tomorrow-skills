# Done: commit

- [ ] Every subject is Conventional: with `TYPES` set to the project's accepted types joined by `|`, `git log --format=%s <base>..HEAD | grep -vE "^($TYPES)(\([A-Za-z0-9._/-]+\))?!?: .+"` prints nothing.
- [ ] Every subject fits 72 characters: `git log --format=%s <base>..HEAD | grep -vE '^.{1,72}$'` prints nothing.
- [ ] Every commit passes the project's check command: `scripts/bisect-check.sh <base>` exits 0.
- [ ] No fixup or wip left: `git log --format=%s <base>..HEAD | grep -iE '^(fixup|squash|amend)!|wip'` prints nothing.
- [ ] Structure and behaviour are in separate commits; no `refactor:` changes a test expectation: manual, read `git log -p <base>..HEAD`.
- [ ] Every `feat` and `fix` has a body that says why: manual, `git log --format='%s%n%b' <base>..HEAD`.
- [ ] The hooks accepted every commit, none skipped with `--no-verify`: manual.
