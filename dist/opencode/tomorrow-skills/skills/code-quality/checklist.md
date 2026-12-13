# Done: code-quality

- [ ] The project's checks pass after the last edit: see `verify`.
- [ ] The change is reviewable in size: `scripts/diff-size.sh <base>` exits 0, or the description justifies the size (mechanical, deletion).
- [ ] Untested code that changed behaviour got a characterization test first, seen passing on the old code: manual (legacy-seams.md, Checks).
- [ ] Refactoring commits change no test expectation: for each `git log --format=%h --grep='^refactor' <base>..HEAD`, `git show <sha> -- '*test*' '*spec*'` shows no changed assertion; manual.
- [ ] Each refactoring commit names its catalogue refactoring: `git log --format=%s <base>..HEAD | grep '^refactor' | grep -viE 'extract|inline|rename|move|split|introduce|replace|remove|encapsulate|combine|slide|decompose|parameteri[sz]e|pull|push|collapse|hide'` prints nothing.
- [ ] Structure and behaviour are in separate commits: see `commit`.
- [ ] No commented-out code added: `git diff <base> | grep -E '^\+\s*(//|#)\s*[a-zA-Z_.]+\(.*\);?\s*$'` prints nothing.
- [ ] The language's linter and formatter pass with warnings as errors (`stack-ts.md`, `stack-rust.md` oracle tables).
- [ ] A debt ratchet, when the project has one, holds: `tomorrow-skills ratchet check` exits 0.
- [ ] A review ran in a fresh context (reviewer subagent, the harness's review, or `tomorrow-skills review <base>`), not in the context that wrote the code: manual.
- [ ] Every review comment opens with a label: `grep -vE '^(praise|nitpick|nit|suggestion|issue|todo|question|thought|chore|note)( \([a-z, -]+\))?:'` over the comment subjects prints nothing.
- [ ] Every `issue`, `suggestion` and `todo` says blocking or non-blocking: `grep -E '^(issue|suggestion|todo)' | grep -vE '\((non-)?blocking'` over the subjects prints nothing.
- [ ] Every blocking finding cites a file and line and was checked against the code: manual.
- [ ] Nothing was blocked on style the linter does not enforce: manual.
