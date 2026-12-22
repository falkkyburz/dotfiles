#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

for script in bootstrap.sh scripts/*.sh home/.local/bin/{bluetooth-doctor,install-minibar-gpu}; do
  bash -n "$script"
done

# Exercise mise's real symlink rules without reloading the user's services.
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp"/{user,repo/scripts}
cp mise.toml "$tmp/repo/"
ln -s "$PWD/home" "$tmp/repo/home"
printf 'exit 0\n' > "$tmp/repo/scripts/post-dotfiles.sh"
cd "$tmp/repo"
isolated_mise() {
  env -i HOME="$tmp/user" PATH=/usr/bin mise "$@"
}
isolated_mise trust "$PWD/mise.toml"
isolated_mise bootstrap dotfiles apply --yes "$tmp/user/.local/bin"
doctor="$tmp/user/.local/bin/bluetooth-doctor"
[[ -L $doctor && -x $doctor && $doctor -ef home/.local/bin/bluetooth-doctor ]]
echo 'Bootstrap checks passed'
