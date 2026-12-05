# shellcheck shell=bash
# migrate: move a repository set up under senior-mode, the name before 2.0.0 (ADR 0037), to Tomorrow Skills.
# Changes are left uncommitted:
#   .senior-mode/                        renamed .tomorrow-skills/ (git mv when tracked)
#   the git hooks of `senior-mode setup` written again by `setup`
#   `senior-mode: allow-secret` markers  renamed in the tracked files
# The old CI workflow and ruleset of `devops apply` are named, not changed: `devops apply` writes the new ones.

MIGRATE_OLD=senior-mode

# migrate_needed: refuse a command that reads the project folder while it still has its old name, since its
# settings (checks, protected zones, tracker, ratchet, product) would be silently ignored.
migrate_needed() {
  local root
  root=$(repo_root)
  if [ -d "$root/.$MIGRATE_OLD" ] && [ ! -e "$root/.tomorrow-skills" ]; then
    die ".$MIGRATE_OLD/ is the old name of .tomorrow-skills/: run \`tomorrow-skills migrate\` first"
  fi
  return 0
}

migrate_run() {
  [ $# -eq 0 ] || die "usage: tomorrow-skills migrate"
  local root dir name file done=0 old_hooks=0
  root=$(repo_root)
  cd "$root" || die "migrate: cannot enter $root"

  if [ -d ".$MIGRATE_OLD" ]; then
    [ -e .tomorrow-skills ] && die "migrate: both .$MIGRATE_OLD/ and .tomorrow-skills/ exist: merge them by hand"
    if [ -n "$(git ls-files ".$MIGRATE_OLD" 2>/dev/null)" ]; then
      git mv ".$MIGRATE_OLD" .tomorrow-skills
    else
      mv ".$MIGRATE_OLD" .tomorrow-skills
    fi
    echo "move  .$MIGRATE_OLD/ -> .tomorrow-skills/"
    done=1
  fi

  if git rev-parse --git-dir >/dev/null 2>&1; then
    dir=$(git rev-parse --git-path hooks)
    for name in commit-msg pre-commit pre-push; do
      file=$dir/$name
      grep -q "^# $MIGRATE_OLD hook" "$file" 2>/dev/null && rm "$file" && old_hooks=1
    done
    [ "$old_hooks" -eq 1 ] && setup_hooks && done=1

    while IFS= read -r file; do
      [ -n "$file" ] || continue
      sed -i "s/$MIGRATE_OLD: allow-secret/tomorrow-skills: allow-secret/g" "$file"
      echo "edit  $file (allow-secret marker)"
      done=1
    done < <(git grep -l -F "$MIGRATE_OLD: allow-secret" 2>/dev/null || true)
  fi

  if [ -f ".github/workflows/$MIGRATE_OLD.yml" ]; then
    echo "note  .github/workflows/$MIGRATE_OLD.yml: run \`tomorrow-skills devops apply\`, then delete it and the $MIGRATE_OLD ruleset"
    done=1
  fi
  [ "$done" -eq 1 ] || echo "nothing to migrate"
  return 0
}
