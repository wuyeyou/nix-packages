#!/usr/bin/env bash
set -euo pipefail

[[ "${GITHUB_REF:-}" == refs/heads/* ]] || { echo 'Expected a branch ref.' >&2; exit 1; }
git check-ref-format --branch "${GITHUB_REF#refs/heads/}" >/dev/null
[[ -z "$(git status --porcelain --untracked-files=all)" ]] || { echo 'Checkout is not clean.' >&2; exit 1; }
git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'

failed=()
packages=$(./update --list)
while IFS= read -r package; do
  echo "::group::$package"
  status=0
  if ! candidate=$(mktemp -d "${RUNNER_TEMP:-/tmp}/package-update.${package}.XXXXXX"); then
    status=1
  elif ! git worktree add --quiet --detach "$candidate" HEAD; then
    rmdir "$candidate" || :
    status=1
  else
    file="packages/$package.nix"
    if ! version=$(cd "$candidate" && nix develop --no-update-lock-file --no-write-lock-file -c ./update "$package"); then
      status=1
    elif ! changes=$(git -C "$candidate" status --porcelain --untracked-files=all); then
      status=1
    elif [[ -z "$version" ]]; then
      if [[ -n "$changes" ]]; then
        echo "Unexpected changes without a verified update: $package" >&2
        status=1
      fi
    elif [[ "$changes" != " M $file" ]]; then
      echo "Unexpected candidate changes: $package" >&2
      status=1
    elif ! git -C "$candidate" diff --check -- "$file"; then
      status=1
    else
      # ./update builds the changed Flake output before it returns successfully.
      if ! cp -- "$candidate/$file" "$file" ||
         ! git add -- "$file" ||
         ! git diff --cached --check ||
         ! git commit -m "$package: update to $version"; then
        git restore --staged --worktree -- "$file"
        status=1
      elif ! git push origin "HEAD:$GITHUB_REF"; then
        echo "Push failed for verified update: $package" >&2
        status=1
      fi
    fi
    if ! git worktree remove --force "$candidate"; then
      echo "Could not remove temporary worktree: $candidate" >&2
      status=1
    fi
  fi
  echo '::endgroup::'
  if (( status != 0 )); then
    echo "::error::$package update failed"
    failed+=("$package")
  fi
done <<< "$packages"

if (( ${#failed[@]} )); then
  printf 'Failed packages: %s\n' "${failed[*]}" >&2
  exit 1
fi
