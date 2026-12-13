#!/usr/bin/env bash
set -euo pipefail

repo=$(git -C "$(dirname -- "$0")/.." rev-parse --show-toplevel)
revision=$(git -C "$repo" rev-parse HEAD)
destination=${1:-"$repo/backups"}
name="RPG-Master-Set-fonte-${revision:0:12}.zip"

if [[ -n $(git -C "$repo" status --porcelain) ]]; then
  printf 'O ZIP inclui o commit %s. Alterações locais ficam fora.\n' "$revision" >&2
fi

mkdir -p -- "$destination"
staging=$(mktemp -d "$destination/.rpg-backup.XXXXXX")
trap 'rm -rf -- "$staging"' EXIT
git -C "$repo" archive --format=zip --prefix=RPG-Master-Set/ "$revision" \
  -- . ':(exclude,top)downloads' > "$staging/$name"
(
  cd -- "$staging"
  sha256sum "$name" > "$name.sha256"
  sha256sum -c "$name.sha256"
)
mv -- "$staging/$name" "$staging/$name.sha256" "$destination/"
printf 'Backup salvo em %s/%s\n' "$destination" "$name"
